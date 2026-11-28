<?php
// Gestión de productos adicionales (panel de administración).
// GET  -> lista todos los productos (activos e inactivos).
// POST -> FormData: crea (sin id) o actualiza (con id) solo los campos recibidos,
//         así el interruptor de estado puede mandar únicamente id + activo.
// Los productos no se borran: se desactivan (activo = 0).
require_once __DIR__ . '/../../../private/config/db.php';
require_once 'admin_check.php';

const IMG_MAX_BYTES = 3 * 1024 * 1024;

function responderError($codigo, $mensaje) {
    http_response_code($codigo);
    if (ob_get_length()) ob_clean();
    echo json_encode(["success" => false, "error" => $mensaje]);
    exit;
}

try {
    $metodo = $_SERVER['REQUEST_METHOD'];

    if ($metodo === 'GET') {
        // Incluye los servicios relacionados y las estadísticas de ofrecimientos. Si esas
        // tablas aún no existen, se devuelve el listado básico para no romper el panel.
        try {
            $stmt = $pdo->query("
                SELECT p.*,
                       (SELECT GROUP_CONCAT(ps.servicio_nombre ORDER BY ps.servicio_nombre SEPARATOR '||')
                          FROM producto_servicios ps WHERE ps.producto_id = p.id) AS servicios_txt,
                       (SELECT COALESCE(SUM(o.veces_ofrecido), 0)
                          FROM producto_ofrecimientos o WHERE o.producto_id = p.id) AS veces_ofrecido,
                       (SELECT COALESCE(SUM(o.contratado_veces), 0)
                          FROM producto_ofrecimientos o WHERE o.producto_id = p.id) AS veces_contratado
                FROM productos p
                ORDER BY p.activo DESC, p.nombre ASC
            ");
            $productos = $stmt->fetchAll(PDO::FETCH_ASSOC);
            foreach ($productos as &$p) {
                $p['servicios_relacionados'] = ($p['servicios_txt'] !== null && $p['servicios_txt'] !== '')
                    ? explode('||', $p['servicios_txt']) : [];
                unset($p['servicios_txt']);
            }
            unset($p);
        } catch (PDOException $e) {
            error_log("gestion_productos: listado sin sugerencias - " . $e->getMessage());
            $productos = $pdo->query("SELECT * FROM productos ORDER BY activo DESC, nombre ASC")->fetchAll(PDO::FETCH_ASSOC);
            foreach ($productos as &$p) {
                $p['servicios_relacionados'] = [];
                $p['veces_ofrecido'] = 0;
                $p['veces_contratado'] = 0;
            }
            unset($p);
        }
        echo json_encode($productos);
        exit;
    }

    if ($metodo !== 'POST') {
        responderError(405, "Método no permitido");
    }

    // Crear o modificar productos es cosa del administrador
    if (($_SESSION['rol'] ?? '') !== 'admin') {
        responderError(403, "Solo el administrador puede gestionar productos");
    }

    $data = $_POST;
    $id = (isset($data['id']) && $data['id'] !== '' && $data['id'] !== 'undefined') ? (int)$data['id'] : null;

    // --- Validación de los campos recibidos ---
    $campos = [];   // columna => valor
    if (array_key_exists('nombre', $data)) {
        $nombre = trim($data['nombre']);
        if ($nombre === '') responderError(400, "El nombre es obligatorio");
        $campos['nombre'] = $nombre;
    }
    if (array_key_exists('descripcion', $data)) {
        $campos['descripcion'] = trim($data['descripcion']) === '' ? null : trim($data['descripcion']);
    }
    if (array_key_exists('precio', $data)) {
        if (!is_numeric($data['precio']) || (float)$data['precio'] < 0) {
            responderError(400, "El precio no es válido");
        }
        $campos['precio'] = round((float)$data['precio'], 2);
    }
    // Precio en la web (opcional): vacío = sin precio de referencia (NULL)
    if (array_key_exists('precio_web', $data)) {
        if (trim((string)$data['precio_web']) === '') {
            $campos['precio_web'] = null;
        } elseif (!is_numeric($data['precio_web']) || (float)$data['precio_web'] < 0) {
            responderError(400, "El precio en la web no es válido");
        } else {
            $campos['precio_web'] = round((float)$data['precio_web'], 2);
        }
    }
    if (array_key_exists('stock', $data)) {
        // Vacío = ilimitado (NULL)
        if (trim((string)$data['stock']) === '') {
            $campos['stock'] = null;
        } elseif (filter_var($data['stock'], FILTER_VALIDATE_INT) === false || (int)$data['stock'] < 0) {
            responderError(400, "El stock debe ser un número entero igual o mayor que 0");
        } else {
            $campos['stock'] = (int)$data['stock'];
        }
    }
    if (array_key_exists('activo', $data)) {
        $campos['activo'] = ((int)$data['activo'] === 1) ? 1 : 0;
    }
    if (array_key_exists('en_tienda', $data)) {
        $campos['en_tienda'] = ((int)$data['en_tienda'] === 1) ? 1 : 0;
    }

    // Solo se puede vender en la tienda un producto con precio web. Se comprueba con los valores
    // resultantes (los que llegan más los que ya tiene), para que ni quitar el precio web a un producto
    // de la tienda ni marcar uno sin precio dejen la tienda con un producto sin precio.
    if (array_key_exists('en_tienda', $campos) || array_key_exists('precio_web', $campos)) {
        $actual = ['en_tienda' => 0, 'precio_web' => null];
        if ($id) {
            $stmtAct = $pdo->prepare("SELECT en_tienda, precio_web FROM productos WHERE id = ?");
            $stmtAct->execute([$id]);
            $actual = $stmtAct->fetch(PDO::FETCH_ASSOC) ?: $actual;
        }
        $enTiendaFinal = array_key_exists('en_tienda', $campos) ? (int)$campos['en_tienda'] : (int)$actual['en_tienda'];
        $precioWebFinal = array_key_exists('precio_web', $campos) ? $campos['precio_web'] : $actual['precio_web'];
        if ($enTiendaFinal === 1 && ($precioWebFinal === null || (float)$precioWebFinal <= 0)) {
            responderError(400, "Para que un producto salga en la tienda hay que ponerle precio web.");
        }
    }

    if (!$id) {
        if (!isset($campos['nombre']) || !isset($campos['precio'])) {
            responderError(400, "Nombre y precio son obligatorios");
        }
    }

    // Servicios relacionados (JSON con nombres de servicio). Solo se toca si viene en la petición,
    // así el interruptor de estado no borra las relaciones.
    $serviciosRelacionados = null;
    if (array_key_exists('servicios_relacionados', $data)) {
        $lista = json_decode($data['servicios_relacionados'], true);
        if (!is_array($lista)) responderError(400, "Los servicios relacionados no son válidos");
        $serviciosRelacionados = [];
        foreach (array_slice($lista, 0, 50) as $nombreServicio) {
            $nombreServicio = trim((string)$nombreServicio);
            if ($nombreServicio !== '' && mb_strlen($nombreServicio) <= 100) {
                $serviciosRelacionados[mb_strtolower($nombreServicio)] = $nombreServicio; // sin duplicados
            }
        }
        $serviciosRelacionados = array_values($serviciosRelacionados);
    }

    $pdo->beginTransaction();

    if ($id) {
        $existe = $pdo->prepare("SELECT imagen FROM productos WHERE id = ?");
        $existe->execute([$id]);
        $fila = $existe->fetch(PDO::FETCH_ASSOC);
        if (!$fila) {
            $pdo->rollBack();
            responderError(404, "Producto no encontrado");
        }
        $imagenAnterior = $fila['imagen'];

        if (!empty($campos)) {
            $sets = implode(', ', array_map(function ($c) { return "$c = ?"; }, array_keys($campos)));
            $pdo->prepare("UPDATE productos SET $sets WHERE id = ?")
                ->execute(array_merge(array_values($campos), [$id]));
        }
        $accion = 'update';
    } else {
        $campos['activo'] = $campos['activo'] ?? 1;
        $cols = implode(', ', array_keys($campos));
        $marcas = implode(', ', array_fill(0, count($campos), '?'));
        $pdo->prepare("INSERT INTO productos ($cols) VALUES ($marcas)")->execute(array_values($campos));
        $id = (int)$pdo->lastInsertId();
        $imagenAnterior = null;
        $accion = 'insert';
    }

    // --- Servicios relacionados: se reemplazan por la lista recibida ---
    if ($serviciosRelacionados !== null) {
        $pdo->prepare("DELETE FROM producto_servicios WHERE producto_id = ?")->execute([$id]);
        $insRel = $pdo->prepare("INSERT INTO producto_servicios (producto_id, servicio_nombre) VALUES (?, ?)");
        foreach ($serviciosRelacionados as $nombreServicio) {
            $insRel->execute([$id, $nombreServicio]);
        }
    }

    // --- Imagen (opcional) ---
    if (isset($_FILES['imagen']) && $_FILES['imagen']['error'] !== UPLOAD_ERR_NO_FILE) {
        $f = $_FILES['imagen'];
        if ($f['error'] !== UPLOAD_ERR_OK) {
            $pdo->rollBack();
            responderError(400, "No se pudo subir la imagen");
        }
        $ext = strtolower(pathinfo($f['name'], PATHINFO_EXTENSION));
        if (!in_array($ext, ['jpg', 'jpeg', 'png', 'gif', 'webp'], true) || getimagesize($f['tmp_name']) === false) {
            $pdo->rollBack();
            responderError(400, "La imagen debe ser JPG, PNG, GIF o WEBP");
        }
        if ($f['size'] > IMG_MAX_BYTES) {
            $pdo->rollBack();
            responderError(400, "La imagen no puede superar 3 MB");
        }

        $dir = __DIR__ . '/../../uploads/productos';
        if (!is_dir($dir) && !mkdir($dir, 0755, true)) {
            $pdo->rollBack();
            responderError(500, "No se pudo crear la carpeta de imágenes");
        }

        $nombreArchivo = 'prod_' . $id . '_' . time() . '.' . $ext;
        if (!move_uploaded_file($f['tmp_name'], $dir . '/' . $nombreArchivo)) {
            $pdo->rollBack();
            responderError(500, "No se pudo guardar la imagen");
        }
        $pdo->prepare("UPDATE productos SET imagen = ? WHERE id = ?")->execute([$nombreArchivo, $id]);

        // Se elimina la foto anterior para no acumular archivos huérfanos
        if ($imagenAnterior) {
            $viejo = $dir . '/' . basename($imagenAnterior);
            if (is_file($viejo)) @unlink($viejo);
        }
    }

    $pdo->commit();

    $stmt = $pdo->prepare("SELECT * FROM productos WHERE id = ?");
    $stmt->execute([$id]);
    echo json_encode(["success" => true, "action" => $accion, "producto" => $stmt->fetch(PDO::FETCH_ASSOC)]);

} catch (\Throwable $e) {
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    responderError(500, $e->getMessage());
}
