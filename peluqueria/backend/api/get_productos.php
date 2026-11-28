<?php
// Productos que el cliente puede añadir a su cita (endpoint público).
// Solo activos y con unidades libres. `disponible` descuenta las unidades ya comprometidas en
// citas PENDIENTES y en pedidos de la tienda PENDIENTES de hoy; NULL significa stock ilimitado.
require_once __DIR__ . '/../../../private/config/db.php';
require_once __DIR__ . '/lib_pedidos.php';

try {
    expirarPedidos($pdo);
    $stmt = $pdo->query("
        SELECT p.id, p.nombre, p.descripcion, p.imagen, p.precio, p.precio_web,
               CASE WHEN p.stock IS NULL THEN NULL
                    ELSE GREATEST(p.stock - COALESCE(res.reservado, 0), 0)
               END AS disponible
        FROM productos p
        LEFT JOIN (
            SELECT t.producto_id, SUM(t.cantidad) AS reservado
            FROM (
                SELECT rp.producto_id, rp.cantidad
                FROM reserva_productos rp
                JOIN reservas r ON r.id = rp.reserva_id
                WHERE r.estado = 'PENDIENTE'
                UNION ALL
                SELECT pp.producto_id, pp.cantidad
                FROM pedido_productos pp
                JOIN pedidos pe ON pe.id = pp.pedido_id
                WHERE pe.estado = 'PENDIENTE' AND DATE(pe.created_at) = CURDATE()
            ) t
            GROUP BY t.producto_id
        ) res ON res.producto_id = p.id
        WHERE p.activo = 1
        HAVING disponible IS NULL OR disponible > 0
        ORDER BY p.nombre ASC
    ");
    echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Error al cargar los productos']);
}
