<?php
// Lógica común de los pedidos de la tienda online (recoger y pagar en el local).
// Solo define funciones: no responde a ninguna petición.

// Dirección del negocio que ya recibe los mensajes del formulario de contacto (contac.php).
// Aquí llega el aviso de cada pedido nuevo. Cámbiala si el gerente quiere otro buzón.
if (!defined('EMAIL_NEGOCIO_PEDIDOS')) define('EMAIL_NEGOCIO_PEDIDOS', 'aqbarberbeauty@gmail.com');
if (!defined('DIRECCION_TIENDA')) define('DIRECCION_TIENDA', 'C. San Jose, 9, 41808 Villanueva del Ariscal, Sevilla');
if (!defined('MAX_PEDIDOS_PENDIENTES')) define('MAX_PEDIDOS_PENDIENTES', 3);

/**
 * Un pedido caduca al acabar el día en que se hizo: los PENDIENTES de días anteriores pasan a CADUCADO
 * y dejan de apartar stock. Se llama al principio de cada endpoint que toca pedidos o stock (no hace
 * falta ninguna tarea programada).
 */
function expirarPedidos(PDO $pdo)
{
    $pdo->exec("UPDATE pedidos SET estado = 'CADUCADO' WHERE estado = 'PENDIENTE' AND DATE(created_at) < CURDATE()");
}

/**
 * Envía un correo con la misma configuración que el resto de la web.
 * Con la constante NO_ENVIAR_CORREOS definida (pruebas) no envía nada y devuelve false.
 */
function enviarCorreoPedido($para_email, $para_nombre, $asunto, $html)
{
    if (defined('NO_ENVIAR_CORREOS') && NO_ENVIAR_CORREOS) return false;
    if (empty($para_email)) return false;

    require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/Exception.php';
    require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/PHPMailer.php';
    require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/SMTP.php';

    try {
        $mail = new \PHPMailer\PHPMailer\PHPMailer(true);
        $mail->isSMTP();
        $mail->Host       = 'smtp.servidor-correo.net';
        $mail->SMTPAuth   = true;
        $mail->Username   = 'no-reply@rgutierrezhairstudio.com';
        $mail->Password   = '3K796Xy*8#5_s34@';
        $mail->SMTPSecure = 'tls';
        $mail->Port       = 587;
        $mail->CharSet    = 'UTF-8';
        $mail->setFrom('no-reply@rgutierrezhairstudio.com', 'Essencia Barber Study');
        $mail->addAddress($para_email, $para_nombre);
        $mail->isHTML(true);
        $mail->Subject = $asunto;
        $mail->Body    = $html;
        $mail->AltBody = trim(strip_tags(str_replace(['</p>', '<br>', '</div>'], "\n", $html)));
        return $mail->send();
    } catch (\Throwable $e) {
        error_log("Pedidos: error enviando correo - " . $e->getMessage());
        return false;
    }
}

/**
 * Subconsulta con las unidades apartadas por producto: citas PENDIENTES + pedidos PENDIENTES de hoy.
 * Devuelve filas (producto_id, reservado). El stock disponible es stock - reservado.
 */
function sqlUnidadesReservadas()
{
    return "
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
        GROUP BY t.producto_id";
}

/** Responde en JSON y termina. */
function responderJson($codigo, $datos)
{
    http_response_code($codigo);
    if (ob_get_length()) ob_clean();
    header('Content-Type: application/json');
    echo json_encode($datos);
    exit;
}

function eurosPedido($v)
{
    return number_format((float)$v, 2, ',', '.') . ' €';
}

function filasPedidoHtml(array $lineas)
{
    $filas = '';
    foreach ($lineas as $l) {
        $subtotal = $l['cantidad'] * $l['precio_unitario'];
        $filas .= "<p style='margin: 4px 0;'>" . htmlspecialchars($l['nombre']) . " × " . intval($l['cantidad'])
                . " — " . eurosPedido($subtotal) . "</p>";
    }
    return $filas;
}

/** Correo de confirmación para el cliente. */
function htmlPedidoCliente($nombre_cliente, $pedido_id, array $lineas, $total)
{
    $nombre = htmlspecialchars($nombre_cliente);
    return "
    <div style='font-family: sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e0e0e0; border-radius: 8px; overflow: hidden;'>
        <div style='background-color: #1a1a1a; color: #ffffff; padding: 20px; text-align: center;'>
            <h1 style='margin: 0; font-size: 24px;'>Essencia Barber Study</h1>
        </div>
        <div style='padding: 30px; line-height: 1.6; color: #333;'>
            <p style='font-size: 18px;'>Hola <strong>$nombre</strong>,</p>
            <p>Hemos reservado tu pedido <strong>#" . intval($pedido_id) . "</strong>. Te lo guardamos para que lo recojas y lo pagues en la tienda.</p>
            <div style='background-color: #fcf8f3; border-left: 4px solid #bc9667; padding: 15px; margin: 20px 0;'>
                <p style='margin: 0 0 8px;'><strong>Tu pedido:</strong></p>
                " . filasPedidoHtml($lineas) . "
                <p style='margin: 12px 0 0; padding-top: 10px; border-top: 1px solid #e6dccd; font-size: 16px;'>
                    <strong>Total a pagar en la tienda:</strong> " . eurosPedido($total) . "
                </p>
            </div>
            <p><strong>Recógelo hoy.</strong> Si no pasas a recogerlo hoy, el pedido se anula automáticamente y los productos vuelven a estar disponibles.</p>
            <p style='margin: 4px 0;'><strong>Dónde:</strong> " . htmlspecialchars(DIRECCION_TIENDA) . "</p>
            <p style='font-size: 13px; color: #777;'>Puedes cancelarlo cuando quieras desde «Mis reservas» en nuestra web.</p>
        </div>
    </div>";
}

/** Aviso para el negocio. */
function htmlPedidoNegocio($pedido_id, $nombre_cliente, $email_cliente, $telefono_cliente, array $lineas, $total)
{
    return "
    <div style='font-family: sans-serif; max-width: 560px; color: #333; line-height: 1.5;'>
        <h2 style='margin: 0 0 12px;'>Nuevo pedido de tienda #" . intval($pedido_id) . "</h2>
        <p style='margin: 4px 0;'><strong>Cliente:</strong> " . htmlspecialchars($nombre_cliente) . "</p>
        <p style='margin: 4px 0;'><strong>Email:</strong> " . htmlspecialchars($email_cliente) . "</p>
        <p style='margin: 4px 0;'><strong>Teléfono:</strong> " . htmlspecialchars($telefono_cliente) . "</p>
        <div style='background: #fcf8f3; border-left: 4px solid #bc9667; padding: 12px 15px; margin: 14px 0;'>
            " . filasPedidoHtml($lineas) . "
            <p style='margin: 10px 0 0;'><strong>Total:</strong> " . eurosPedido($total) . "</p>
        </div>
        <p>Lo recoge y paga en la tienda <strong>hoy</strong>; si no, caduca al acabar el día.
        Puedes gestionarlo en el panel, en el apartado «Pedidos».</p>
    </div>";
}
