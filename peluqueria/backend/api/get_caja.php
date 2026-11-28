<?php
require_once __DIR__ . '/../../../private/config/db.php'; 
require_once 'admin_check.php';
requerirAdmin(); // dinero: solo el administrador (los empleados usan caja_empleado.php)

header('Content-Type: application/json');

$periodo = $_GET['periodo'] ?? 'hoy';
$fecha_custom = $_GET['fecha'] ?? null;
$mes_custom = $_GET['mes'] ?? null;   // YYYY-MM: cualquier mes, no solo el actual y el anterior

// Las fechas se interpolan en el SQL más abajo, así que solo se aceptan con formato estricto
if (!empty($fecha_custom)) {
    $d = DateTime::createFromFormat('Y-m-d', $fecha_custom);
    if (!$d || $d->format('Y-m-d') !== $fecha_custom) {
        http_response_code(400);
        echo json_encode(['error' => 'Fecha no válida']);
        exit;
    }
}
if (!empty($mes_custom) && !preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $mes_custom)) {
    http_response_code(400);
    echo json_encode(['error' => 'Mes no válido']);
    exit;
}

// --- 1. CONFIGURACIÓN DE FILTROS DE FECHA (Lógica Mejorada) ---
$date_filter_reservas = "";
$date_filter_movimientos = "";

if (!empty($fecha_custom)) {
    // Filtro por día específico (Calendario)
    $date_filter_reservas = " AND r.fecha = '$fecha_custom'";
    $date_filter_movimientos = " AND DATE(fecha) = '$fecha_custom'";
} elseif (!empty($mes_custom)) {
    // Filtro por un mes concreto, de su primer al último día
    $primer_dia_mes = $mes_custom . '-01';
    $ultimo_dia_mes = date('Y-m-t', strtotime($primer_dia_mes));
    $date_filter_reservas = " AND r.fecha BETWEEN '$primer_dia_mes' AND '$ultimo_dia_mes'";
    $date_filter_movimientos = " AND DATE(fecha) BETWEEN '$primer_dia_mes' AND '$ultimo_dia_mes'";
} else {
    switch ($periodo) {
        case 'hoy':
            $date_filter_reservas = " AND r.fecha = CURDATE()";
            $date_filter_movimientos = " AND DATE(fecha) = CURDATE()";
            break;
        case 'semana':
            $date_filter_reservas = " AND YEARWEEK(r.fecha, 1) = YEARWEEK(CURDATE(), 1)";
            $date_filter_movimientos = " AND YEARWEEK(fecha, 1) = YEARWEEK(CURDATE(), 1)";
            break;
        case 'mes':
            $date_filter_reservas = " AND MONTH(r.fecha) = MONTH(CURDATE()) AND YEAR(r.fecha) = YEAR(CURDATE())";
            $date_filter_movimientos = " AND MONTH(fecha) = MONTH(CURDATE()) AND YEAR(fecha) = YEAR(CURDATE())";
            break;
        case 'mes_pasado':
            // Lógica para el mes anterior
            $primer_dia_pasado = date('Y-m-01', strtotime('first day of last month'));
            $ultimo_dia_pasado = date('Y-m-t', strtotime('last day of last month'));
            
            $date_filter_reservas = " AND r.fecha BETWEEN '$primer_dia_pasado' AND '$ultimo_dia_pasado'";
            $date_filter_movimientos = " AND DATE(fecha) BETWEEN '$primer_dia_pasado' AND '$ultimo_dia_pasado'";
            break;
    }
}

// --- 2. INGRESOS REALES (RESERVAS COMPLETADAS) ---
$query_reservas = "SELECT SUM(s.precio) as total 
                   FROM reservas r 
                   JOIN servicios s ON r.servicio_id = s.id 
                   WHERE r.estado = 'COMPLETADA' $date_filter_reservas";
$ingresos_reservas = (float)($pdo->query($query_reservas)->fetch()['total'] ?? 0);

// --- 2b. INGRESOS POR PRODUCTOS (de las citas completadas) ---
// Si las tablas de productos aún no existen, la caja sigue funcionando sin ellos.
$ingresos_productos = 0.0;
$res_productos = [];
$pendientes_productos = 0.0;
try {
    $ingresos_productos = (float)$pdo->query("
        SELECT COALESCE(SUM(rp.cantidad * rp.precio_unitario), 0)
        FROM reserva_productos rp
        JOIN reservas r ON r.id = rp.reserva_id
        WHERE r.estado = 'COMPLETADA' $date_filter_reservas
    ")->fetchColumn();

    $res_productos = $pdo->query("
        SELECT r.metodo_pago, SUM(rp.cantidad * rp.precio_unitario)
        FROM reserva_productos rp
        JOIN reservas r ON r.id = rp.reserva_id
        WHERE r.estado = 'COMPLETADA' $date_filter_reservas
        GROUP BY r.metodo_pago
    ")->fetchAll(PDO::FETCH_KEY_PAIR);

    $pendientes_productos = (float)$pdo->query("
        SELECT COALESCE(SUM(rp.cantidad * rp.precio_unitario), 0)
        FROM reserva_productos rp
        JOIN reservas r ON r.id = rp.reserva_id
        WHERE r.estado = 'PENDIENTE' $date_filter_reservas
    ")->fetchColumn();
} catch (PDOException $e) {
    error_log("get_caja: productos no disponibles - " . $e->getMessage());
}

// --- 2c. PEDIDOS DE LA TIENDA ONLINE (recogidos y cobrados en el local) ---
// Entran en el día en que se entregan. Se reutiliza el mismo filtro de fechas de los movimientos,
// cambiando la columna `fecha` por la de entrega.
$ingresos_tienda = 0.0;
$res_tienda = [];
try {
    $filtro_tienda = preg_replace('/\bfecha\b/', 'pe.entregado_en', $date_filter_movimientos);
    $ingresos_tienda = (float)$pdo->query("
        SELECT COALESCE(SUM(pe.total), 0)
        FROM pedidos pe
        WHERE pe.estado = 'ENTREGADO' $filtro_tienda
    ")->fetchColumn();

    $res_tienda = $pdo->query("
        SELECT pe.metodo_pago, SUM(pe.total)
        FROM pedidos pe
        WHERE pe.estado = 'ENTREGADO' $filtro_tienda
        GROUP BY pe.metodo_pago
    ")->fetchAll(PDO::FETCH_KEY_PAIR);
} catch (PDOException $e) {
    error_log("get_caja: pedidos de tienda no disponibles - " . $e->getMessage());
}

// --- 3. INGRESOS PREVISTOS (PRÓXIMAS CITAS) ---
$query_pendientes = "SELECT SUM(s.precio) as total
                     FROM reservas r
                     JOIN servicios s ON r.servicio_id = s.id
                     WHERE r.estado = 'PENDIENTE' $date_filter_reservas";
$ingresos_pendientes = (float)($pdo->query($query_pendientes)->fetch()['total'] ?? 0) + $pendientes_productos;

// --- 4. MOVIMIENTOS MANUALES (LISTADO) ---
// registrado_por: nombre de quien lo anotó (peluquero o administrador); NULL si no consta
$query_movs = "SELECT m.*, u.nombre AS registrado_por
               FROM movimientos_caja m
               LEFT JOIN usuarios u ON u.id = m.creado_por
               WHERE 1=1 $date_filter_movimientos
               ORDER BY m.fecha DESC";
$movimientos = $pdo->query($query_movs)->fetchAll(PDO::FETCH_ASSOC);

// --- 5. TOTALES DE MOVIMIENTOS MANUALES ---
$query_manuales = "SELECT 
    SUM(CASE WHEN tipo = 'INGRESO' THEN importe ELSE 0 END) as ingresos_manuales,
    SUM(CASE WHEN tipo = 'GASTO' THEN importe ELSE 0 END) as gastos_manuales
    FROM movimientos_caja WHERE 1=1 $date_filter_movimientos";
$totales_manuales = $pdo->query($query_manuales)->fetch();

$ingresos_manuales = (float)($totales_manuales['ingresos_manuales'] ?? 0);
$gastos_totales = (float)($totales_manuales['gastos_manuales'] ?? 0);

// --- 6. DESGLOSE POR MÉTODO DE PAGO ---
// Reservas
$query_metodos_res = "SELECT r.metodo_pago, SUM(s.precio) as total 
                      FROM reservas r JOIN servicios s ON r.servicio_id = s.id 
                      WHERE r.estado = 'COMPLETADA' $date_filter_reservas 
                      GROUP BY r.metodo_pago";
$res_reservas = $pdo->query($query_metodos_res)->fetchAll(PDO::FETCH_KEY_PAIR);

// Manuales
$query_metodos_man = "SELECT metodo_pago, SUM(importe) as total 
                      FROM movimientos_caja 
                      WHERE tipo = 'INGRESO' $date_filter_movimientos 
                      GROUP BY metodo_pago";
$res_manuales = $pdo->query($query_metodos_man)->fetchAll(PDO::FETCH_KEY_PAIR);

// Unificar métodos (aseguramos minúsculas para coincidir con el CSS)
$metodos_validos = ['efectivo', 'tarjeta', 'bizzum', 'deuda'];
$desglose_pagos = [];

foreach ($metodos_validos as $m) {
    // Sumamos lo de reservas + manuales buscando la clave en cualquier combinación de mayúsculas
    // En la base conviven «bizum» (citas, tienda) y «bizzum» (panel de reservas, caja): se unifican en «bizzum»
    $norm = function ($key) {
        $k = strtolower(trim((string)$key));
        return $k === 'bizum' ? 'bizzum' : $k;
    };
    $suma = 0;
    foreach($res_reservas as $key => $val) { if($norm($key) == $m) $suma += $val; }
    foreach($res_manuales as $key => $val) { if($norm($key) == $m) $suma += $val; }
    foreach($res_productos as $key => $val) { if($norm($key) == $m) $suma += $val; }
    foreach($res_tienda as $key => $val) { if($norm($key) == $m) $suma += $val; }
    
    $desglose_pagos[$m] = (float)$suma;
}

// --- 7. CÁLCULOS FINALES PARA EL FRONTEND ---
// El frontend espera recibir la deuda por separado para restarla del "Ingreso Real"
$monto_deuda = $desglose_pagos['deuda'] ?? 0;
$ingresos_reales_totales = ($ingresos_reservas + $ingresos_productos + $ingresos_tienda + $ingresos_manuales) - $monto_deuda;

echo json_encode([
    'ingresos_reservas'   => $ingresos_reservas,
    'ingresos_productos'  => $ingresos_productos,
    'ingresos_tienda'     => $ingresos_tienda,
    'ingresos_pendientes' => $ingresos_pendientes,
    'ingresos_manuales'   => $ingresos_manuales,
    'gastos_totales'      => $gastos_totales,
    'desglose_pagos'      => $desglose_pagos,
    'movimientos'         => $movimientos,
    'balance_neto'        => $ingresos_reales_totales - $gastos_totales
]);