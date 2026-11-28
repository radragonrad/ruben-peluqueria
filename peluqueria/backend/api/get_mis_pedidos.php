<?php
// Pedidos de tienda del cliente con sesión iniciada (de los últimos 14 días), con sus productos.
require_once __DIR__ . '/../../../private/config/db.php';
require_once __DIR__ . '/lib_pedidos.php';

$usuario_id = (int)($_SESSION['user_id'] ?? 0);
if (!$usuario_id) {
    responderJson(200, []);   // sin sesión no hay pedidos que mostrar
}

try {
    expirarPedidos($pdo);

    $stmt = $pdo->prepare("
        SELECT id, estado, total, metodo_pago, created_at, entregado_en
        FROM pedidos
        WHERE usuario_id = ? AND created_at >= (NOW() - INTERVAL 14 DAY)
        ORDER BY created_at DESC, id DESC
    ");
    $stmt->execute([$usuario_id]);
    $pedidos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $lineasPorPedido = [];
    if (!empty($pedidos)) {
        $ids = array_column($pedidos, 'id');
        $marcas = implode(',', array_fill(0, count($ids), '?'));
        $stmt = $pdo->prepare("
            SELECT pp.pedido_id, pr.nombre, pp.cantidad, pp.precio_unitario
            FROM pedido_productos pp JOIN productos pr ON pr.id = pp.producto_id
            WHERE pp.pedido_id IN ($marcas)
            ORDER BY pr.nombre ASC
        ");
        $stmt->execute($ids);
        foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $l) {
            $lineasPorPedido[$l['pedido_id']][] = [
                'nombre'          => $l['nombre'],
                'cantidad'        => (int)$l['cantidad'],
                'precio_unitario' => (float)$l['precio_unitario'],
            ];
        }
    }
    foreach ($pedidos as $i => $p) {
        $pedidos[$i]['total'] = (float)$p['total'];
        $pedidos[$i]['productos'] = isset($lineasPorPedido[$p['id']]) ? $lineasPorPedido[$p['id']] : [];
    }

    responderJson(200, $pedidos);
} catch (PDOException $e) {
    responderJson(500, ['error' => 'Error al cargar tus pedidos']);
}
