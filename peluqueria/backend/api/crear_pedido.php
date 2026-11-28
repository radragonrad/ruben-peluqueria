<?php
// El cliente (con sesión iniciada) reserva productos de la tienda para recogerlos y pagarlos en el local.
// No es una cita: no ocupa horas. El pedido caduca al acabar el día si no se recoge.
// Precios y nombres se leen SIEMPRE de la base de datos (precio web); del navegador solo se aceptan id y cantidad.
require_once __DIR__ . '/../../../private/config/db.php';
require_once __DIR__ . '/../../../private/includes/functions.php';
require_once __DIR__ . '/lib_pedidos.php';
require_once __DIR__ . '/lib_productos_reserva.php';   // parseProductosSolicitados()

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    responderJson(405, ['success' => false, 'message' => 'Método no permitido.']);
}

// La identidad sale de la sesión, nunca de lo que mande el navegador
$usuario_id = (int)($_SESSION['user_id'] ?? 0);
if (!$usuario_id) {
    responderJson(401, ['success' => false, 'message' => 'Inicia sesión para reservar productos.']);
}

$data = json_decode(file_get_contents('php://input'), true);
$solicitados = parseProductosSolicitados($data['productos'] ?? []);
if (empty($solicitados)) {
    responderJson(400, ['success' => false, 'message' => 'Elige al menos un producto.']);
}
ksort($solicitados);   // se bloquean siempre en el mismo orden para evitar bloqueos cruzados

try {
    expirarPedidos($pdo);

    // Límite de pedidos pendientes por cliente
    $stmt = $pdo->prepare("SELECT COUNT(*) FROM pedidos WHERE usuario_id = ? AND estado = 'PENDIENTE'");
    $stmt->execute([$usuario_id]);
    if ((int)$stmt->fetchColumn() >= MAX_PEDIDOS_PENDIENTES) {
        responderJson(400, ['success' => false, 'message' => 'Ya tienes ' . MAX_PEDIDOS_PENDIENTES . ' pedidos pendientes de recoger. Recógelos o cancélalos antes de hacer otro.']);
    }

    $pdo->beginTransaction();

    $stmt_prod = $pdo->prepare("SELECT id, nombre, precio_web, stock, activo, en_tienda FROM productos WHERE id = ? FOR UPDATE");
    $stmt_apartado = $pdo->prepare("
        SELECT
          (SELECT COALESCE(SUM(rp.cantidad), 0)
             FROM reserva_productos rp JOIN reservas r ON r.id = rp.reserva_id
            WHERE rp.producto_id = ? AND r.estado = 'PENDIENTE')
          +
          (SELECT COALESCE(SUM(pp.cantidad), 0)
             FROM pedido_productos pp JOIN pedidos pe ON pe.id = pp.pedido_id
            WHERE pp.producto_id = ? AND pe.estado = 'PENDIENTE' AND DATE(pe.created_at) = CURDATE())
    ");

    $lineas = [];
    $total = 0.0;
    foreach ($solicitados as $pid => $cant) {
        $stmt_prod->execute([$pid]);
        $prod = $stmt_prod->fetch(PDO::FETCH_ASSOC);

        if (!$prod || (int)$prod['activo'] !== 1 || (int)$prod['en_tienda'] !== 1
            || $prod['precio_web'] === null || (float)$prod['precio_web'] <= 0) {
            $pdo->rollBack();
            responderJson(400, ['success' => false, 'message' => 'Uno de los productos ya no está disponible en la tienda. Revisa tu selección.']);
        }

        if ($prod['stock'] !== null) {
            $stmt_apartado->execute([$pid, $pid]);
            $libres = intval($prod['stock']) - intval($stmt_apartado->fetchColumn());
            if ($cant > $libres) {
                $pdo->rollBack();
                $msg = $libres > 0
                    ? "Solo quedan $libres unidades de \"{$prod['nombre']}\". Ajusta la cantidad."
                    : "\"{$prod['nombre']}\" se ha agotado. Quítalo de tu pedido.";
                responderJson(400, ['success' => false, 'message' => $msg]);
            }
        }

        $precio = (float)$prod['precio_web'];
        $total += $precio * $cant;
        $lineas[] = ['producto_id' => $pid, 'nombre' => $prod['nombre'], 'cantidad' => $cant, 'precio_unitario' => $precio];
    }
    $total = round($total, 2);

    $pdo->prepare("INSERT INTO pedidos (usuario_id, total) VALUES (?, ?)")->execute([$usuario_id, $total]);
    $pedido_id = (int)$pdo->lastInsertId();

    $ins = $pdo->prepare("INSERT INTO pedido_productos (pedido_id, producto_id, cantidad, precio_unitario) VALUES (?, ?, ?, ?)");
    foreach ($lineas as $l) {
        $ins->execute([$pedido_id, $l['producto_id'], $l['cantidad'], $l['precio_unitario']]);
    }

    $pdo->commit();

    // ── Correos (fuera de la transacción: un fallo de envío no deshace el pedido) ──
    $stmt = $pdo->prepare("SELECT nombre, email, telefono FROM usuarios WHERE id = ?");
    $stmt->execute([$usuario_id]);
    $cliente = $stmt->fetch(PDO::FETCH_ASSOC) ?: ['nombre' => '', 'email' => '', 'telefono' => ''];

    $email_cliente_ok = enviarCorreoPedido(
        $cliente['email'], $cliente['nombre'],
        "Tu pedido #$pedido_id está reservado - Essencia Barber Study",
        htmlPedidoCliente($cliente['nombre'], $pedido_id, $lineas, $total)
    );
    enviarCorreoPedido(
        EMAIL_NEGOCIO_PEDIDOS, 'Essencia Barber Study',
        "Nuevo pedido de tienda #$pedido_id - " . $cliente['nombre'],
        htmlPedidoNegocio($pedido_id, $cliente['nombre'], $cliente['email'], $cliente['telefono'], $lineas, $total)
    );

    $pdo->prepare("UPDATE pedidos SET email_enviado = ? WHERE id = ?")->execute([$email_cliente_ok ? 1 : 0, $pedido_id]);

    registrarLog($pdo, $usuario_id, 'NUEVO_PEDIDO_TIENDA', [
        'pedido_id' => $pedido_id,
        'cliente'   => $cliente['nombre'],
        'total'     => $total,
        'productos' => $lineas,
    ], $email_cliente_ok ? 1 : 0);

    responderJson(200, [
        'success'        => true,
        'pedido_id'      => $pedido_id,
        'total'          => $total,
        'email_enviado'  => $email_cliente_ok,
        'message'        => 'Pedido reservado. Recógelo y págalo hoy en la tienda.',
    ]);

} catch (PDOException $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    registrarLog($pdo, $usuario_id, 'ERROR_PEDIDO_TIENDA', ['error' => $e->getMessage()], 0);
    responderJson(500, ['success' => false, 'message' => 'No se pudo registrar el pedido. Inténtalo de nuevo.']);
}
