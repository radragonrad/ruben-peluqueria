<?php
// Productos que se le ofrecen al cliente al reservar (máximo 4), según el servicio
// que ha elegido y lo que ya se le ha ofrecido antes.
//
//  - Primera vez (sin historial): hasta 4 productos relacionados con su servicio
//    (si no hay suficientes, se completa con otros).
//  - Siguientes veces: 2 relacionados con su servicio + 2 que nunca se le han
//    ofrecido. Los relacionados rotan: salen primero los menos ofrecidos.
//  - Si faltan productos para llegar a 4, se completa con los menos ofrecidos.
//
// Parámetros: servicio_id (obligatorio), user_id (si no hay sesión), registrar=0 (no apunta
// el ofrecimiento; útil para pruebas).
require_once __DIR__ . '/../../../private/config/db.php';

if (!defined('NUM_SUGERIDOS')) define('NUM_SUGERIDOS', 4);
if (!defined('NUM_RELACIONADOS_REPETICION')) define('NUM_RELACIONADOS_REPETICION', 2);

if (!function_exists('ordenarPorMenosOfrecidos')) {
    /** Baraja y ordena por veces ofrecido ascendente (los empates quedan al azar). */
    function ordenarPorMenosOfrecidos(array $productos, array $veces) {
        shuffle($productos);
        usort($productos, function ($a, $b) use ($veces) {
            $va = isset($veces[$a['id']]) ? $veces[$a['id']] : 0;
            $vb = isset($veces[$b['id']]) ? $veces[$b['id']] : 0;
            return $va - $vb;
        });
        return $productos;
    }
}

if (!function_exists('sinElegidos')) {
    /** Quita de $lista los productos ya elegidos. */
    function sinElegidos(array $lista, array $elegidosIds) {
        return array_values(array_filter($lista, function ($p) use ($elegidosIds) {
            return !in_array($p['id'], $elegidosIds, true);
        }));
    }
}

try {
    $servicio_id = intval($_GET['servicio_id'] ?? 0);
    $user_id     = intval($_SESSION['user_id'] ?? 0);
    if (!$user_id) $user_id = intval($_GET['user_id'] ?? 0);
    $registrar   = ($_GET['registrar'] ?? '1') !== '0';

    // Nombre del servicio elegido: la relación se hace por nombre
    $nombre_servicio = '';
    if ($servicio_id) {
        $stmt = $pdo->prepare("SELECT nombre FROM servicios WHERE id = ?");
        $stmt->execute([$servicio_id]);
        $nombre_servicio = (string)$stmt->fetchColumn();
    }

    // Productos activos con unidades libres (stock menos lo comprometido en citas y pedidos pendientes)
    $stmt = $pdo->prepare("
        SELECT p.id, p.nombre, p.descripcion, p.imagen, p.precio, p.precio_web,
               CASE WHEN p.stock IS NULL THEN NULL
                    ELSE GREATEST(p.stock - COALESCE(res.reservado, 0), 0)
               END AS disponible,
               EXISTS (
                   SELECT 1 FROM producto_servicios ps
                   WHERE ps.producto_id = p.id AND ps.servicio_nombre = ?
               ) AS relacionado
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
    ");
    $stmt->execute([$nombre_servicio]);
    $disponibles = $stmt->fetchAll(PDO::FETCH_ASSOC);

    if (empty($disponibles)) {
        echo json_encode([]);
        exit;
    }

    // Historial de ofrecimientos de este cliente
    $veces = [];
    if ($user_id) {
        $stmt = $pdo->prepare("SELECT producto_id, veces_ofrecido FROM producto_ofrecimientos WHERE usuario_id = ?");
        $stmt->execute([$user_id]);
        foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $f) {
            $veces[(int)$f['producto_id']] = (int)$f['veces_ofrecido'];
        }
    }
    $tieneHistorial = array_sum($veces) > 0;

    $relacionados = [];
    foreach ($disponibles as $p) {
        if ((int)$p['relacionado'] === 1) $relacionados[] = $p;
    }

    $elegidos = [];

    if (!$tieneHistorial) {
        // Primera vez: lo más relacionado con su servicio
        shuffle($relacionados);
        $elegidos = array_slice($relacionados, 0, NUM_SUGERIDOS);
    } else {
        // 1) Relacionados con su servicio, rotando los menos ofrecidos
        $relOrdenados = ordenarPorMenosOfrecidos($relacionados, $veces);
        $elegidos = array_slice($relOrdenados, 0, NUM_RELACIONADOS_REPETICION);

        // 2) Productos que nunca se le han ofrecido
        $ids = array_column($elegidos, 'id');
        $nuncaOfrecidos = array_values(array_filter(sinElegidos($disponibles, $ids), function ($p) use ($veces) {
            return empty($veces[(int)$p['id']]);
        }));
        shuffle($nuncaOfrecidos);
        $elegidos = array_merge($elegidos, array_slice($nuncaOfrecidos, 0, NUM_SUGERIDOS - count($elegidos)));
    }

    // Completar hasta 4: primero relacionados restantes, luego el resto; siempre los menos ofrecidos
    if (count($elegidos) < NUM_SUGERIDOS) {
        $ids = array_column($elegidos, 'id');
        $restoRel = ordenarPorMenosOfrecidos(sinElegidos($relacionados, $ids), $veces);
        $elegidos = array_merge($elegidos, array_slice($restoRel, 0, NUM_SUGERIDOS - count($elegidos)));
    }
    if (count($elegidos) < NUM_SUGERIDOS) {
        $ids = array_column($elegidos, 'id');
        $resto = ordenarPorMenosOfrecidos(sinElegidos($disponibles, $ids), $veces);
        $elegidos = array_merge($elegidos, array_slice($resto, 0, NUM_SUGERIDOS - count($elegidos)));
    }

    // Apuntar el ofrecimiento (un fallo aquí nunca debe impedir mostrar los productos)
    if ($registrar && $user_id && !empty($elegidos)) {
        try {
            $upsert = $pdo->prepare("
                INSERT INTO producto_ofrecimientos (usuario_id, producto_id, veces_ofrecido, ultima_oferta)
                VALUES (?, ?, 1, NOW())
                ON DUPLICATE KEY UPDATE veces_ofrecido = veces_ofrecido + 1, ultima_oferta = NOW()
            ");
            foreach ($elegidos as $p) {
                $upsert->execute([$user_id, $p['id']]);
            }
        } catch (PDOException $e) {
            error_log("get_productos_sugeridos: no se pudo registrar el ofrecimiento - " . $e->getMessage());
        }
    }

    // Orden aleatorio de presentación y salida limpia
    shuffle($elegidos);
    foreach ($elegidos as &$p) {
        $p['relacionado'] = (int)$p['relacionado'] === 1;
    }
    unset($p);

    echo json_encode(array_values($elegidos));
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Error al cargar los productos sugeridos']);
}
