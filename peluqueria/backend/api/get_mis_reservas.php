<?php
// 1. Cargamos la configuración centralizada (CORS, Conexión PDO y Headers)
// __DIR__ asegura que la ruta sea relativa a la ubicación de este archivo
require_once __DIR__ . '/../../../private/config/db.php'; 

try {
   

    $user_id = isset($_GET['user_id']) ? intval($_GET['user_id']) : 0;

    if ($user_id === 0) {
        echo json_encode([]); exit;
    }

    // Definimos la fecha límite (hace 21 días)
    $fecha_limite = date('Y-m-d', strtotime('-21 days'));

    // Consultamos las reservas uniendo con servicios y peluqueros
    $sql = "SELECT r.id, r.fecha, r.hora, r.estado, s.nombre as servicio, s.precio, u.nombre as peluquero
            FROM reservas r
            JOIN servicios s ON r.servicio_id = s.id
            JOIN peluqueros p ON r.peluquero_id = p.id
            JOIN usuarios u ON p.usuario_id = u.id
            WHERE r.user_id = ? 
              -- AND r.estado = 'PENDIENTE' 
              AND r.fecha >= ?
            ORDER BY r.fecha ASC, r.hora ASC";
            
    $stmt = $pdo->prepare($sql);
    // Pasamos el user_id y la fecha calculada
    $stmt->execute([$user_id, $fecha_limite]);
    $reservas = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Productos que el cliente contrató con cada cita (precio de reserva guardado en su momento).
    // Si las tablas de productos aún no existen, las citas se devuelven igualmente sin productos.
    $productosPorReserva = [];
    if (!empty($reservas)) {
        try {
            $ids = array_column($reservas, 'id');
            $marcas = implode(',', array_fill(0, count($ids), '?'));
            $stmt_prod = $pdo->prepare("
                SELECT rp.reserva_id, pr.nombre, rp.cantidad, rp.precio_unitario
                FROM reserva_productos rp
                JOIN productos pr ON pr.id = rp.producto_id
                WHERE rp.reserva_id IN ($marcas)
                ORDER BY pr.nombre ASC
            ");
            $stmt_prod->execute($ids);
            foreach ($stmt_prod->fetchAll(PDO::FETCH_ASSOC) as $p) {
                $productosPorReserva[$p['reserva_id']][] = [
                    'nombre'          => $p['nombre'],
                    'cantidad'        => (int)$p['cantidad'],
                    'precio_unitario' => (float)$p['precio_unitario'],
                ];
            }
        } catch (PDOException $e) {
            error_log("get_mis_reservas: productos no disponibles - " . $e->getMessage());
        }
    }

    foreach ($reservas as $i => $r) {
        $lineas = isset($productosPorReserva[$r['id']]) ? $productosPorReserva[$r['id']] : [];
        $total = 0;
        foreach ($lineas as $l) {
            $total += $l['cantidad'] * $l['precio_unitario'];
        }
        $reservas[$i]['productos'] = $lineas;
        $reservas[$i]['productos_total'] = round($total, 2);
    }

    echo json_encode($reservas);

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => $e->getMessage()]);
}