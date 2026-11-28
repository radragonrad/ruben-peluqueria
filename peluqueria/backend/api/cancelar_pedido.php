<?php
// El cliente cancela un pedido suyo que siga PENDIENTE. Al cancelarlo, el stock vuelve a estar disponible.
require_once __DIR__ . '/../../../private/config/db.php';
require_once __DIR__ . '/../../../private/includes/functions.php';
require_once __DIR__ . '/lib_pedidos.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    responderJson(405, ['success' => false, 'message' => 'Método no permitido.']);
}

$usuario_id = (int)($_SESSION['user_id'] ?? 0);
if (!$usuario_id) {
    responderJson(401, ['success' => false, 'message' => 'Inicia sesión para cancelar tu pedido.']);
}

$data = json_decode(file_get_contents('php://input'), true);
$pedido_id = (int)($data['pedido_id'] ?? 0);

try {
    expirarPedidos($pdo);

    // El WHERE exige que sea del cliente y siga pendiente: no se puede cancelar el pedido de otro,
    // ni uno ya entregado, caducado o cancelado.
    $stmt = $pdo->prepare("
        UPDATE pedidos SET estado = 'CANCELADO', cancelado_por = 'cliente'
        WHERE id = ? AND usuario_id = ? AND estado = 'PENDIENTE'
    ");
    $stmt->execute([$pedido_id, $usuario_id]);

    if ($stmt->rowCount() === 0) {
        responderJson(400, ['success' => false, 'message' => 'No se puede cancelar este pedido: ya no está pendiente.']);
    }

    registrarLog($pdo, $usuario_id, 'CANCELACION_PEDIDO_TIENDA', ['pedido_id' => $pedido_id], 0);
    responderJson(200, ['success' => true, 'message' => 'Pedido cancelado.']);
} catch (PDOException $e) {
    responderJson(500, ['success' => false, 'message' => 'No se pudo cancelar el pedido.']);
}
