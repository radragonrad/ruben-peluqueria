<?php
// Datos diarios para el informe de evolución (ganancia, ventas, usuarios registrados).
// Devuelve filas por día (y por peluquero en servicios); el agrupado por día/mes
// y la comparación entre meses/peluqueros se hace en el frontend.
require_once __DIR__ . '/../../../private/config/db.php';
require_once 'admin_check.php';
requerirAdmin(); // dinero: solo el administrador (los empleados usan caja_empleado.php)
header('Content-Type: application/json');

try {
    $desde = $_GET['desde'] ?? '';
    $hasta = $_GET['hasta'] ?? '';

    $fechaValida = function ($f) {
        $d = DateTime::createFromFormat('Y-m-d', $f);
        return $d && $d->format('Y-m-d') === $f;
    };

    if (!$fechaValida($desde) || !$fechaValida($hasta) || $desde > $hasta) {
        http_response_code(400);
        echo json_encode(['success' => false, 'error' => 'Rango de fechas no válido']);
        exit;
    }

    // Límite de seguridad: máximo ~3 años por consulta
    if ((new DateTime($desde))->diff(new DateTime($hasta))->days > 1100) {
        http_response_code(400);
        echo json_encode(['success' => false, 'error' => 'El rango máximo es de 3 años']);
        exit;
    }

    // Peluqueros (incluye inactivos: pueden tener histórico)
    $peluqueros = $pdo->query("
        SELECT p.id, u.nombre
        FROM peluqueros p
        JOIN usuarios u ON u.id = p.usuario_id
        ORDER BY u.nombre ASC
    ")->fetchAll(PDO::FETCH_ASSOC);

    // Con el check activado (por defecto) los usuarios eliminados dejan de contar
    // a partir de su fecha de eliminación; lo anterior a esa fecha sigue contando.
    $excluirEliminados = ($_GET['excluir_eliminados'] ?? '1') !== '0';

    $filtroEliminados = $excluirEliminados
        ? " AND NOT (uc.eliminado = 1 AND (uc.fecha_eliminacion IS NULL OR r.fecha >= DATE(uc.fecha_eliminacion)))"
        : "";

    // Servicios completados por día y peluquero.
    // Mismo criterio que la caja: lo cobrado como 'deuda' no cuenta como ingreso.
    $stmt = $pdo->prepare("
        SELECT r.fecha,
               COALESCE(r.peluquero_id, 0) AS peluquero_id,
               COUNT(*) AS ventas,
               SUM(CASE WHEN LOWER(COALESCE(r.metodo_pago, '')) = 'deuda' THEN 0 ELSE s.precio END) AS ingresos
        FROM reservas r
        JOIN servicios s ON s.id = r.servicio_id
        JOIN usuarios uc ON uc.id = r.user_id
        WHERE r.estado = 'COMPLETADA' AND r.fecha BETWEEN ? AND ?
        $filtroEliminados
        GROUP BY r.fecha, COALESCE(r.peluquero_id, 0)
    ");
    $stmt->execute([$desde, $hasta]);
    $servicios = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Productos vendidos con las citas completadas, por día y peluquero de la cita.
    // Igual que los servicios: lo cobrado como 'deuda' no cuenta, y con el check activo
    // se excluyen las citas de usuarios eliminados desde su fecha de eliminación.
    // Si las tablas de productos aún no existen, el informe sigue funcionando sin ellos.
    $productos = [];
    try {
        $stmt = $pdo->prepare("
            SELECT r.fecha,
                   COALESCE(r.peluquero_id, 0) AS peluquero_id,
                   SUM(CASE WHEN LOWER(COALESCE(r.metodo_pago, '')) = 'deuda' THEN 0 ELSE rp.cantidad * rp.precio_unitario END) AS ingresos
            FROM reserva_productos rp
            JOIN reservas r ON r.id = rp.reserva_id
            JOIN usuarios uc ON uc.id = r.user_id
            WHERE r.estado = 'COMPLETADA' AND r.fecha BETWEEN ? AND ?
            $filtroEliminados
            GROUP BY r.fecha, COALESCE(r.peluquero_id, 0)
        ");
        $stmt->execute([$desde, $hasta]);
        $productos = $stmt->fetchAll(PDO::FETCH_ASSOC);
    } catch (PDOException $e) {
        error_log("get_evolucion: productos no disponibles - " . $e->getMessage());
    }

    // Pedidos de la tienda online entregados y cobrados, por día de entrega. No se asocian a un peluquero.
    // Con el check activo se excluyen los de usuarios eliminados desde su fecha de eliminación.
    $tienda = [];
    try {
        $filtroEliminadosTienda = $excluirEliminados
            ? " AND NOT (uc.eliminado = 1 AND (uc.fecha_eliminacion IS NULL OR DATE(pe.entregado_en) >= DATE(uc.fecha_eliminacion)))"
            : "";
        $stmt = $pdo->prepare("
            SELECT DATE(pe.entregado_en) AS fecha, SUM(pe.total) AS ingresos
            FROM pedidos pe
            JOIN usuarios uc ON uc.id = pe.usuario_id
            WHERE pe.estado = 'ENTREGADO'
              AND pe.entregado_en >= ? AND pe.entregado_en < DATE_ADD(?, INTERVAL 1 DAY)
              $filtroEliminadosTienda
            GROUP BY DATE(pe.entregado_en)
        ");
        $stmt->execute([$desde, $hasta]);
        $tienda = $stmt->fetchAll(PDO::FETCH_ASSOC);
    } catch (PDOException $e) {
        error_log("get_evolucion: pedidos de tienda no disponibles - " . $e->getMessage());
    }

    // Movimientos manuales de caja por día (no se asocian a un peluquero)
    $stmt = $pdo->prepare("
        SELECT DATE(fecha) AS fecha,
               SUM(CASE WHEN tipo = 'INGRESO' AND LOWER(COALESCE(metodo_pago, '')) <> 'deuda' THEN importe ELSE 0 END) AS ingresos_extra,
               SUM(CASE WHEN tipo = 'GASTO' THEN importe ELSE 0 END) AS gastos
        FROM movimientos_caja
        WHERE fecha >= ? AND fecha < DATE_ADD(?, INTERVAL 1 DAY)
        GROUP BY DATE(fecha)
    ");
    $stmt->execute([$desde, $hasta]);
    $caja = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Clientes registrados por día
    $stmt = $pdo->prepare("
        SELECT DATE(created_at) AS fecha, COUNT(*) AS nuevos
        FROM usuarios
        WHERE rol = 'usuario' AND created_at >= ? AND created_at < DATE_ADD(?, INTERVAL 1 DAY)
        GROUP BY DATE(created_at)
    ");
    $stmt->execute([$desde, $hasta]);
    $usuarios = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Bajas: clientes eliminados en el rango, se descuentan el día de su eliminación
    $bajas = [];
    if ($excluirEliminados) {
        $stmt = $pdo->prepare("
            SELECT DATE(fecha_eliminacion) AS fecha, COUNT(*) AS bajas
            FROM usuarios
            WHERE rol = 'usuario' AND eliminado = 1
              AND fecha_eliminacion >= ? AND fecha_eliminacion < DATE_ADD(?, INTERVAL 1 DAY)
            GROUP BY DATE(fecha_eliminacion)
        ");
        $stmt->execute([$desde, $hasta]);
        $bajas = $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    echo json_encode([
        'success'    => true,
        'peluqueros' => $peluqueros,
        'servicios'  => $servicios,
        'productos'  => $productos,
        'tienda'     => $tienda,
        'caja'       => $caja,
        'usuarios'   => $usuarios,
        'bajas'      => $bajas,
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
