<?php
// "Mi caja" del peluquero: lo que ha cobrado HOY con sus propias citas y los INGRESOS (ventas extra)
// que ha registrado él. Es lo único de dinero que ve un empleado; la caja completa (get_caja.php) es
// solo para el administrador.
//
//   GET     -> resumen de hoy (citas completadas, por cobrar, ventas extra y desglose por método de pago)
//   POST    -> registrar un INGRESO / venta extra (un empleado nunca puede registrar gastos)
//   DELETE  -> borrar un ingreso propio registrado hoy (para corregir un error)
//
// Un empleado siempre actúa sobre SU perfil de peluquero. El administrador, que puede "gestionar como"
// otro peluquero desde el panel, indica cuál con ?peluquero_id=.
require_once __DIR__ . '/../../../private/config/db.php';
require_once 'admin_check.php';   // admin o empleado
header('Content-Type: application/json');

function responder($codigo, $datos) {
    http_response_code($codigo);
    if (ob_get_length()) ob_clean();
    echo json_encode($datos);
    exit;
}

try {
    $rol = $_SESSION['rol'] ?? '';
    $uid = (int)($_SESSION['user_id'] ?? 0);

    // ── ¿De qué peluquero hablamos? ────────────────────────────────────────────────
    if ($rol === 'empleado') {
        $stmt = $pdo->prepare("SELECT id, usuario_id FROM peluqueros WHERE usuario_id = ?");
        $stmt->execute([$uid]);
    } else {
        $pid_param = (int)($_GET['peluquero_id'] ?? 0);
        if (!$pid_param) responder(400, ['success' => false, 'message' => 'Falta el peluquero.']);
        $stmt = $pdo->prepare("SELECT id, usuario_id FROM peluqueros WHERE id = ?");
        $stmt->execute([$pid_param]);
    }
    $peluquero = $stmt->fetch(PDO::FETCH_ASSOC);
    if (!$peluquero) {
        responder(403, ['success' => false, 'message' => 'No tienes un perfil de peluquero asociado.']);
    }
    $peluquero_id = (int)$peluquero['id'];
    // Los ingresos se atribuyen al usuario del peluquero (aunque los registre el admin gestionando como él)
    $autor_id = (int)$peluquero['usuario_id'];

    $metodo = $_SERVER['REQUEST_METHOD'];

    // ── Registrar un ingreso (venta extra) ─────────────────────────────────────────
    if ($metodo === 'POST') {
        $data = json_decode(file_get_contents('php://input'), true);
        $concepto = trim((string)($data['concepto'] ?? ''));
        $importe  = isset($data['importe']) ? str_replace(',', '.', trim((string)$data['importe'])) : null;  // admite "4,5"
        $metodo_pago = strtolower(trim((string)($data['metodo_pago'] ?? 'efectivo')));

        if ($concepto === '' || mb_strlen($concepto) > 255) {
            responder(400, ['success' => false, 'message' => 'Indica el concepto del ingreso (máximo 255 caracteres).']);
        }
        if (!is_numeric($importe) || (float)$importe <= 0 || (float)$importe > 100000) {
            responder(400, ['success' => false, 'message' => 'El importe debe ser un número mayor que 0.']);
        }
        if (!in_array($metodo_pago, ['efectivo', 'tarjeta', 'bizzum'], true)) {
            responder(400, ['success' => false, 'message' => 'Método de pago no válido.']);
        }

        // Tipo y categoría los fija el servidor: el empleado solo puede registrar ingresos
        $stmt = $pdo->prepare("
            INSERT INTO movimientos_caja (tipo, concepto, importe, metodo_pago, categoria, creado_por)
            VALUES ('INGRESO', ?, ?, ?, 'Venta Extra', ?)
        ");
        $stmt->execute([$concepto, round((float)$importe, 2), $metodo_pago, $autor_id]);

        responder(200, ['success' => true, 'id' => (int)$pdo->lastInsertId()]);
    }

    // ── Borrar un ingreso propio de hoy ────────────────────────────────────────────
    if ($metodo === 'DELETE') {
        $id = (int)($_GET['id'] ?? 0);
        $stmt = $pdo->prepare("
            DELETE FROM movimientos_caja
            WHERE id = ? AND tipo = 'INGRESO' AND creado_por = ? AND DATE(fecha) = CURDATE()
        ");
        $stmt->execute([$id, $autor_id]);
        if ($stmt->rowCount() === 0) {
            responder(404, ['success' => false, 'message' => 'Solo puedes borrar ingresos que hayas registrado hoy.']);
        }
        responder(200, ['success' => true]);
    }

    if ($metodo !== 'GET') {
        responder(405, ['success' => false, 'message' => 'Método no permitido.']);
    }

    // ── Resumen de hoy ─────────────────────────────────────────────────────────────
    // Citas completadas hoy de este peluquero (servicio + productos reservados con la cita)
    $stmt = $pdo->prepare("
        SELECT r.id, r.hora, r.metodo_pago,
               u.nombre AS cliente, s.nombre AS servicio, s.precio AS precio_servicio,
               (SELECT COALESCE(SUM(rp.cantidad * rp.precio_unitario), 0)
                  FROM reserva_productos rp WHERE rp.reserva_id = r.id) AS precio_productos,
               (SELECT GROUP_CONCAT(CONCAT(pr.nombre, ' x', rp.cantidad) ORDER BY pr.nombre SEPARATOR ', ')
                  FROM reserva_productos rp JOIN productos pr ON pr.id = rp.producto_id
                 WHERE rp.reserva_id = r.id) AS productos
        FROM reservas r
        JOIN usuarios u  ON u.id = r.user_id
        JOIN servicios s ON s.id = r.servicio_id
        WHERE r.peluquero_id = ? AND r.fecha = CURDATE() AND r.estado = 'COMPLETADA'
        ORDER BY r.hora ASC
    ");
    $stmt->execute([$peluquero_id]);
    $citas = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $porMetodo = ['efectivo' => 0.0, 'tarjeta' => 0.0, 'bizum' => 0.0, 'deuda' => 0.0];
    $total_citas = 0.0;
    foreach ($citas as &$c) {
        $c['importe'] = round((float)$c['precio_servicio'] + (float)$c['precio_productos'], 2);
        $clave = strtolower(trim((string)$c['metodo_pago']));
        if ($clave === 'bizzum') $clave = 'bizum';           // en la base conviven las dos grafías
        if (!isset($porMetodo[$clave])) $clave = 'efectivo';  // método desconocido: se cuenta como efectivo
        $porMetodo[$clave] += $c['importe'];
        if ($clave !== 'deuda') $total_citas += $c['importe']; // la deuda no es dinero cobrado todavía
    }
    unset($c);

    // Citas pendientes de hoy: lo que le queda por cobrar
    $stmt = $pdo->prepare("
        SELECT COUNT(*) AS n,
               COALESCE(SUM(s.precio), 0)
               + COALESCE(SUM((SELECT COALESCE(SUM(rp.cantidad * rp.precio_unitario), 0)
                                 FROM reserva_productos rp WHERE rp.reserva_id = r.id)), 0) AS importe
        FROM reservas r JOIN servicios s ON s.id = r.servicio_id
        WHERE r.peluquero_id = ? AND r.fecha = CURDATE() AND r.estado = 'PENDIENTE'
    ");
    $stmt->execute([$peluquero_id]);
    $pend = $stmt->fetch(PDO::FETCH_ASSOC);

    // Ingresos (ventas extra) que ha registrado él hoy
    $stmt = $pdo->prepare("
        SELECT id, concepto, importe, metodo_pago, fecha
        FROM movimientos_caja
        WHERE tipo = 'INGRESO' AND creado_por = ? AND DATE(fecha) = CURDATE()
        ORDER BY id DESC
    ");
    $stmt->execute([$autor_id]);
    $ingresos = $stmt->fetchAll(PDO::FETCH_ASSOC);
    $total_extras = 0.0;
    foreach ($ingresos as $i) {
        $importe_i = (float)$i['importe'];
        $total_extras += $importe_i;
        $clave = strtolower(trim((string)$i['metodo_pago']));
        if ($clave === 'bizzum') $clave = 'bizum';
        if (!isset($porMetodo[$clave]) || $clave === 'deuda') $clave = 'efectivo';
        $porMetodo[$clave] += $importe_i;                     // las ventas extra también cuentan en su método
    }

    // Pedidos de la tienda online que ha entregado y cobrado él hoy (el dinero lo ha manejado él)
    $tienda = [];
    $total_tienda = 0.0;
    try {
        $stmt = $pdo->prepare("
            SELECT pe.id, pe.total, pe.metodo_pago, pe.entregado_en, u.nombre AS cliente,
                   (SELECT GROUP_CONCAT(CONCAT(pr.nombre, ' x', pp.cantidad) ORDER BY pr.nombre SEPARATOR ', ')
                      FROM pedido_productos pp JOIN productos pr ON pr.id = pp.producto_id
                     WHERE pp.pedido_id = pe.id) AS productos
            FROM pedidos pe
            JOIN usuarios u ON u.id = pe.usuario_id
            WHERE pe.estado = 'ENTREGADO' AND pe.entregado_por = ? AND DATE(pe.entregado_en) = CURDATE()
            ORDER BY pe.entregado_en ASC
        ");
        $stmt->execute([$autor_id]);
        $tienda = $stmt->fetchAll(PDO::FETCH_ASSOC);
        foreach ($tienda as $t) {
            $imp = (float)$t['total'];
            $total_tienda += $imp;
            $clave = strtolower(trim((string)$t['metodo_pago']));
            if ($clave === 'bizzum') $clave = 'bizum';
            if (!isset($porMetodo[$clave]) || $clave === 'deuda') $clave = 'efectivo';
            $porMetodo[$clave] += $imp;
        }
    } catch (PDOException $e) {
        error_log("caja_empleado: pedidos de tienda no disponibles - " . $e->getMessage());
    }

    responder(200, [
        'success'       => true,
        'fecha'         => date('Y-m-d'),
        'citas'         => $citas,
        'total_citas'   => round($total_citas, 2),
        'ingresos'      => $ingresos,
        'total_extras'  => round($total_extras, 2),
        'tienda'        => $tienda,
        'total_tienda'  => round($total_tienda, 2),
        'total_cobrado' => round($total_citas + $total_extras + $total_tienda, 2),   // citas + ventas extra + tienda
        'por_metodo'    => array_map(function ($v) { return round($v, 2); }, $porMetodo),
        'pendientes'    => ['n' => (int)$pend['n'], 'importe' => round((float)$pend['importe'], 2)],
    ]);

} catch (PDOException $e) {
    responder(500, ['success' => false, 'message' => 'Error al consultar la caja: ' . $e->getMessage()]);
}
