<?php
// Lógica común para los productos que lleva una reserva. La usan la reserva web
// (confirmar_reserva.php) y el panel de administración (guardar_reserva_admin.php),
// así la validación de stock y precios es la misma en los dos sitios.
// Este archivo solo define funciones: no responde a ninguna petición.

if (!defined('MAX_UNIDADES_PRODUCTO')) define('MAX_UNIDADES_PRODUCTO', 5);

/**
 * Normaliza la lista que llega del navegador: solo id y cantidad (nombre y precio se leen
 * siempre de la BD), sin duplicados y con un máximo de unidades por producto.
 * @return array [producto_id => cantidad]
 */
function parseProductosSolicitados($lista)
{
    $resultado = [];
    if (!empty($lista) && is_array($lista)) {
        foreach (array_slice($lista, 0, 20) as $item) {
            $pid  = intval(isset($item['id']) ? $item['id'] : 0);
            $cant = intval(isset($item['cantidad']) ? $item['cantidad'] : 0);
            if ($pid > 0 && $cant > 0) {
                $previo = isset($resultado[$pid]) ? $resultado[$pid] : 0;
                $resultado[$pid] = min(MAX_UNIDADES_PRODUCTO, $previo + $cant);
            }
        }
    }
    return $resultado;
}

/**
 * Guarda los productos de una reserva dentro de la transacción que ya esté abierta.
 *
 * Disponible = stock − unidades comprometidas en OTRAS citas PENDIENTES (el stock real
 * baja al completar la cita). Cada producto se bloquea con FOR UPDATE para que dos
 * reservas simultáneas no se repartan las mismas unidades.
 *
 * $modificando = true: la reserva ya tenía productos. Se reemplazan por la lista nueva,
 * conservando el precio de los que ya llevaba, y un producto desactivado que ya estaba
 * en la cita puede mantenerse (pero no aumentar).
 *
 * @return array ['ok' => bool, 'message' => string, 'lineas' => [...]]
 */
function guardarProductosReserva(PDO $pdo, $reserva_id, $user_id, array $solicitados, $modificando = false)
{
    // Líneas que ya tenía la reserva (solo al modificar)
    $existentes = [];
    if ($modificando) {
        $stmt = $pdo->prepare("SELECT producto_id, cantidad, precio_unitario FROM reserva_productos WHERE reserva_id = ?");
        $stmt->execute([$reserva_id]);
        foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $f) {
            $existentes[(int)$f['producto_id']] = $f;
        }
    }

    $stmt_prod = $pdo->prepare("SELECT id, nombre, precio, stock, activo FROM productos WHERE id = ? FOR UPDATE");
    // Unidades comprometidas: otras citas PENDIENTES + pedidos de la tienda PENDIENTES de hoy
    $stmt_comprometido = $pdo->prepare("
        SELECT
          (SELECT COALESCE(SUM(rp.cantidad), 0)
             FROM reserva_productos rp
             JOIN reservas r ON r.id = rp.reserva_id
            WHERE rp.producto_id = ? AND r.estado = 'PENDIENTE' AND r.id <> ?)
          +
          (SELECT COALESCE(SUM(pp.cantidad), 0)
             FROM pedido_productos pp
             JOIN pedidos pe ON pe.id = pp.pedido_id
            WHERE pp.producto_id = ? AND pe.estado = 'PENDIENTE' AND DATE(pe.created_at) = CURDATE())
    ");

    $lineas = [];
    foreach ($solicitados as $pid => $cant) {
        $stmt_prod->execute([$pid]);
        $prod = $stmt_prod->fetch(PDO::FETCH_ASSOC);
        $yaLoTenia = isset($existentes[$pid]);

        if (!$prod) {
            return ['ok' => false, 'lineas' => [], 'message' => 'Uno de los productos seleccionados ya no está disponible. Revisa tu selección.'];
        }

        $activo = (int)$prod['activo'] === 1;
        // Desactivado: solo se admite si ya estaba en la cita y no se pide más cantidad
        $mantieneSinAumentar = $yaLoTenia && $cant <= (int)$existentes[$pid]['cantidad'];
        if (!$activo && !$mantieneSinAumentar) {
            return ['ok' => false, 'lineas' => [], 'message' => 'Uno de los productos seleccionados ya no está disponible. Revisa tu selección.'];
        }

        if ($prod['stock'] !== null && !(!$activo && $mantieneSinAumentar)) {
            $stmt_comprometido->execute([$pid, $reserva_id, $pid]);
            $libres = intval($prod['stock']) - intval($stmt_comprometido->fetchColumn());
            if ($cant > $libres) {
                $msg = $libres > 0
                    ? "Solo quedan $libres unidades de \"{$prod['nombre']}\". Ajusta la cantidad."
                    : "\"{$prod['nombre']}\" se ha agotado. Quítalo de la selección.";
                return ['ok' => false, 'lineas' => [], 'message' => $msg];
            }
        }

        // Si ya lo llevaba, se respeta el precio con el que se reservó
        $precio = $yaLoTenia ? (float)$existentes[$pid]['precio_unitario'] : (float)$prod['precio'];
        $lineas[] = [
            'producto_id'     => $pid,
            'nombre'          => $prod['nombre'],
            'cantidad'        => $cant,
            'precio_unitario' => $precio,
            'nuevo'           => !$yaLoTenia,
        ];
    }

    // Todo validado: se reemplazan las líneas anteriores por las nuevas
    if ($modificando) {
        $pdo->prepare("DELETE FROM reserva_productos WHERE reserva_id = ?")->execute([$reserva_id]);
    }
    $stmt_ins = $pdo->prepare("INSERT INTO reserva_productos (reserva_id, producto_id, cantidad, precio_unitario) VALUES (?, ?, ?, ?)");
    foreach ($lineas as $l) {
        $stmt_ins->execute([$reserva_id, $l['producto_id'], $l['cantidad'], $l['precio_unitario']]);

        // Control de ofrecimientos: apunta que el cliente ha contratado el producto (solo si es nuevo en la
        // cita). Es solo estadística: si falla, la reserva sigue adelante.
        if ($l['nuevo']) {
            try {
                $pdo->prepare("
                    INSERT INTO producto_ofrecimientos (usuario_id, producto_id, veces_ofrecido, contratado_veces, ultima_oferta)
                    VALUES (?, ?, 0, 1, NOW())
                    ON DUPLICATE KEY UPDATE contratado_veces = contratado_veces + 1
                ")->execute([$user_id, $l['producto_id']]);
            } catch (PDOException $e) {
                error_log("productos_reserva: no se pudo registrar el producto contratado - " . $e->getMessage());
            }
        }
    }

    return ['ok' => true, 'message' => '', 'lineas' => $lineas];
}

/** Texto para la descripción del evento de Google Calendar. */
function textoProductosCalendario($productos)
{
    if (empty($productos)) return '';
    $partes = [];
    foreach ($productos as $p) {
        $partes[] = $p['nombre'] . ' x' . $p['cantidad'];
    }
    return " | Productos (se cobran en el local): " . implode(', ', $partes);
}

/** Bloque HTML con los productos y el total de la cita para el email de confirmación. */
function htmlProductosEmail($productos, $precio_servicio = 0)
{
    if (empty($productos)) return '';

    $filas = '';
    $total = 0;
    foreach ($productos as $p) {
        $subtotal = $p['cantidad'] * $p['precio_unitario'];
        $total   += $subtotal;
        $filas   .= "<p style='margin: 4px 0;'>" . htmlspecialchars($p['nombre']) . " × " . intval($p['cantidad'])
                  . " — " . number_format($subtotal, 2, ',', '.') . " €</p>";
    }

    $total_cita = (float)$precio_servicio + $total;

    return "<p style='margin-top: 14px;'><strong>Productos reservados:</strong></p>"
         . $filas
         . "<p style='margin: 8px 0 0;'><strong>Total productos:</strong> " . number_format($total, 2, ',', '.') . " €</p>"
         . "<p style='margin: 12px 0 0; padding-top: 10px; border-top: 1px solid #e6dccd; font-size: 16px;'>"
         . "<strong>Total de tu cita:</strong> " . number_format($total_cita, 2, ',', '.') . " €"
         . "<span style='display: block; font-size: 13px; color: #777;'>Servicio "
         . number_format((float)$precio_servicio, 2, ',', '.') . " € + productos "
         . number_format($total, 2, ',', '.') . " €</span></p>"
         . "<p style='margin: 8px 0 0; font-size: 13px; color: #777;'>Los productos se abonan en el local el día de tu cita.</p>";
}
