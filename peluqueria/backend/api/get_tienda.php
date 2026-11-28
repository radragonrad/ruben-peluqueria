<?php
// Productos de la tienda online (endpoint público).
// Salen los productos activos, marcados como «visibles en la tienda», con precio web y con unidades
// libres (stock menos lo apartado por citas y pedidos pendientes). El precio que se muestra es el precio web.
require_once __DIR__ . '/../../../private/config/db.php';
require_once __DIR__ . '/lib_pedidos.php';

try {
    expirarPedidos($pdo);

    $stmt = $pdo->query("
        SELECT p.id, p.nombre, p.descripcion, p.imagen, p.precio_web AS precio,
               CASE WHEN p.stock IS NULL THEN NULL
                    ELSE GREATEST(p.stock - COALESCE(res.reservado, 0), 0)
               END AS disponible
        FROM productos p
        LEFT JOIN (" . sqlUnidadesReservadas() . ") res ON res.producto_id = p.id
        WHERE p.activo = 1 AND p.en_tienda = 1 AND p.precio_web IS NOT NULL AND p.precio_web > 0
        HAVING disponible IS NULL OR disponible > 0
        ORDER BY p.nombre ASC
    ");
    echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Error al cargar la tienda']);
}
