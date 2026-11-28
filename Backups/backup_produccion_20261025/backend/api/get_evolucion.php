<?php
// Datos diarios para el informe de evolución (ganancia, ventas, usuarios registrados).
// Devuelve filas por día (y por peluquero en servicios); el agrupado por día/mes
// y la comparación entre meses/peluqueros se hace en el frontend.
require_once __DIR__ . '/../../../private/config/db.php';
require_once 'admin_check.php';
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
        'caja'       => $caja,
        'usuarios'   => $usuarios,
        'bajas'      => $bajas,
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
