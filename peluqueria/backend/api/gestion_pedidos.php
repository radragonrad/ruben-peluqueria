<?php
// Pedidos de la tienda online en el panel (administrador y empleados: la entrega se hace en la tienda).
//   GET  ?contador=1            -> { pendientes: N } para el aviso del menú
//   GET  ?estado=PENDIENTE|ENTREGADO|CANCELADO|CADUCADO|TODOS   -> listado con cliente y productos
//   POST { accion: 'entregar', id, metodo_pago }   -> recogido y cobrado: baja el stock y entra en caja
//   POST { accion: 'cancelar', id }                -> anulado por la tienda
require_once __DIR__ . '/../../../private/config/db.php';
require_once 'admin_check.php';
require_once __DIR__ . '/../../../private/includes/functions.php';
require_once __DIR__ . '/lib_pedidos.php';

header('Content-Type: application/json');

try {
    expirarPedidos($pdo);
    $metodo = $_SERVER['REQUEST_METHOD'];

    // ── Listado y contador ─────────────────────────────────────────────────────────
    if ($metodo === 'GET') {
        if (isset($_GET['contador'])) {
            $n = (int)$pdo->query("SELECT COUNT(*) FROM pedidos WHERE estado = 'PENDIENTE'")->fetchColumn();
            responderJson(200, ['pendientes' => $n]);
        }

        $estado = strtoupper($_GET['estado'] ?? 'PENDIENTE');
        $validos = ['PENDIENTE', 'ENTREGADO', 'CANCELADO', 'CADUCADO', 'TODOS'];
        if (!in_array($estado, $validos, true)) $estado = 'PENDIENTE';

        $where = ($estado === 'TODOS') ? '1=1' : 'pe.estado = ?';
        $params = ($estado === 'TODOS') ? [] : [$estado];

        $stmt = $pdo->prepare("
            SELECT pe.id, pe.estado, pe.total, pe.metodo_pago, pe.created_at, pe.entregado_en, pe.cancelado_por,
                   u.id AS cliente_id, u.nombre AS cliente_nombre, u.email AS cliente_email, u.telefono AS cliente_telefono,
                   ue.nombre AS entregado_por_nombre
            FROM pedidos pe
            JOIN usuarios u ON u.id = pe.usuario_id
            LEFT JOIN usuarios ue ON ue.id = pe.entregado_por
            WHERE $where AND pe.created_at >= (NOW() - INTERVAL 60 DAY)
            ORDER BY pe.created_at DESC, pe.id DESC
            LIMIT 200
        ");
        $stmt->execute($params);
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
    }

    if ($metodo !== 'POST') {
        responderJson(405, ['success' => false, 'message' => 'Método no permitido.']);
    }

    // ── Acciones ───────────────────────────────────────────────────────────────────
    $data = json_decode(file_get_contents('php://input'), true);
    $accion = $data['accion'] ?? '';
    $id = (int)($data['id'] ?? 0);
    $quien = (int)($_SESSION['user_id'] ?? 0);
    if (!$id) responderJson(400, ['success' => false, 'message' => 'Falta el pedido.']);

    $pdo->beginTransaction();
    $stmt = $pdo->prepare("SELECT id, estado, total, usuario_id FROM pedidos WHERE id = ? FOR UPDATE");
    $stmt->execute([$id]);
    $pedido = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$pedido) {
        $pdo->rollBack();
        responderJson(404, ['success' => false, 'message' => 'Pedido no encontrado.']);
    }
    if ($pedido['estado'] !== 'PENDIENTE') {
        $pdo->rollBack();
        $txt = $pedido['estado'] === 'CADUCADO'
            ? 'Este pedido ya caducó (no se recogió el mismo día) y sus productos volvieron a estar disponibles.'
            : 'Este pedido ya no está pendiente (' . strtolower($pedido['estado']) . ').';
        responderJson(409, ['success' => false, 'message' => $txt]);
    }

    if ($accion === 'entregar') {
        $metodo_pago = strtolower(trim((string)($data['metodo_pago'] ?? '')));
        if (!in_array($metodo_pago, ['efectivo', 'tarjeta', 'bizum'], true)) {
            $pdo->rollBack();
            responderJson(400, ['success' => false, 'message' => 'Elige cómo ha pagado el cliente.']);
        }

        // Baja el stock real (los productos sin control de stock no se tocan)
        $pdo->prepare("
            UPDATE productos p
            JOIN pedido_productos pp ON pp.producto_id = p.id
            SET p.stock = GREATEST(p.stock - pp.cantidad, 0)
            WHERE pp.pedido_id = ? AND p.stock IS NOT NULL
        ")->execute([$id]);

        $pdo->prepare("
            UPDATE pedidos SET estado = 'ENTREGADO', metodo_pago = ?, entregado_en = NOW(), entregado_por = ?
            WHERE id = ?
        ")->execute([$metodo_pago, $quien ?: null, $id]);

        $pdo->commit();
        registrarLog($pdo, $quien ?: null, 'PEDIDO_TIENDA_ENTREGADO', [
            'pedido_id' => $id, 'total' => (float)$pedido['total'], 'metodo_pago' => $metodo_pago,
        ], 0);
        responderJson(200, ['success' => true, 'message' => 'Pedido entregado y cobrado.']);
    }

    if ($accion === 'cancelar') {
        $pdo->prepare("UPDATE pedidos SET estado = 'CANCELADO', cancelado_por = 'tienda' WHERE id = ?")->execute([$id]);
        $pdo->commit();
        registrarLog($pdo, $quien ?: null, 'PEDIDO_TIENDA_CANCELADO', ['pedido_id' => $id], 0);
        responderJson(200, ['success' => true, 'message' => 'Pedido cancelado.']);
    }

    $pdo->rollBack();
    responderJson(400, ['success' => false, 'message' => 'Acción no válida.']);

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    responderJson(500, ['success' => false, 'message' => 'Error en el servidor: ' . $e->getMessage()]);
}
