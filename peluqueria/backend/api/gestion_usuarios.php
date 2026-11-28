<?php
// 1. Configuración y PHPMailer
require_once __DIR__ . '/../../../private/config/db.php';
require_once 'admin_check.php';

require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/Exception.php';
require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/PHPMailer.php';
require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/SMTP.php';

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

// --- FUNCIÓN DE ENVÍO DE CORREO (Formato Premium) ---
function enviar_notificacion_acceso($desde, $mensaje, $asunto, $para = array()) {
    $mail = new PHPMailer(true);
    try {
        $mail->isSMTP();
        $mail->Host       = 'smtp.servidor-correo.net'; 
        $mail->SMTPAuth   = true;
        $mail->Username   = 'no-reply@rgutierrezhairstudio.com';
        $mail->Password   = '3K796Xy*8#5_s34@'; 
        $mail->SMTPSecure = 'tls';
        $mail->Port       = 587;
        $mail->Hostname   = 'rgutierrezhairstudio.com';
        $mail->CharSet    = 'UTF-8';

        $mail->SMTPOptions = array(
            'ssl' => array(
                'verify_peer' => false,
                'verify_peer_name' => false,
                'allow_self_signed' => true
            )
        );

        $mail->setFrom('no-reply@rgutierrezhairstudio.com', $desde);
        foreach ($para as $email) { 
            $email = trim($email);
            if (!empty($email)) { $mail->addAddress($email); }
        }

        $mail->isHTML(true);
        $mail->Subject = $asunto;
        $mail->Body    = $mensaje;
        $mail->AltBody = strip_tags($mensaje);

        return $mail->send();
    } catch (Exception $e) {
        error_log("Error PHPMailer: " . $mail->ErrorInfo); 
        return false;
    }
}

try {
    $metodo = $_SERVER['REQUEST_METHOD'];

    // --- MODO LECTURA (GET) ---
    if ($metodo === 'GET') {
        // Por defecto solo los usuarios visibles; con ?eliminados=1 solo los eliminados (borrado lógico)
        $flagEliminado = (($_GET['eliminados'] ?? '') === '1') ? 1 : 0;

        $sql = "SELECT u.*, p.especialidad, p.avatar,
                (SELECT GROUP_CONCAT(CONCAT(e.nombre, ':', e.color, ':', e.id)) 
                 FROM usuarios_etiquetas ce 
                 JOIN etiquetas e ON ce.etiqueta_id = e.id 
                 WHERE ce.usuario_id = u.id) as etiquetas_info
                FROM usuarios u
                LEFT JOIN peluqueros p ON u.id = p.usuario_id
                WHERE u.eliminado = $flagEliminado
                ORDER BY " . ($flagEliminado ? "u.fecha_eliminacion DESC, u.id DESC" : "u.id DESC");
        
        $stmt = $pdo->query($sql);
        $usuarios = $stmt->fetchAll(PDO::FETCH_ASSOC);

        foreach ($usuarios as &$user) {
            $user['etiquetas'] = [];
            if (!empty($user['etiquetas_info'])) {
                $tagsRaw = explode(',', $user['etiquetas_info']);
                foreach ($tagsRaw as $tag) {
                    list($nom, $col, $tid) = explode(':', $tag);
                    $user['etiquetas'][] = ['id' => $tid, 'nombre' => $nom, 'color' => $col];
                }
            }
            unset($user['etiquetas_info']);
        }
        ob_clean();
        echo json_encode($usuarios);
        exit;
    }

    // --- MODO CREACIÓN / EDICIÓN (POST) ---
    if ($metodo === 'POST') {
        $data = $_POST; // FormData enviado desde Vue
        $id = (isset($data['id']) && $data['id'] !== 'undefined' && !empty($data['id'])) ? $data['id'] : null;

        // --- RESTAURAR: el usuario vuelve a ser visible y queda activo ---
        if (($data['accion'] ?? '') === 'restaurar') {
            if (!$id) {
                http_response_code(400);
                ob_clean();
                echo json_encode(["success" => false, "error" => "Falta el id del usuario"]);
                exit;
            }
            $pdo->beginTransaction();
            $pdo->prepare("UPDATE usuarios SET eliminado = 0, fecha_eliminacion = NULL, activo = 1 WHERE id = ?")->execute([$id]);
            // Si es staff, su perfil de peluquero vuelve a estar activo (el borrado lo desactivó)
            $pdo->prepare("
                UPDATE peluqueros p
                JOIN usuarios u ON u.id = p.usuario_id
                SET p.activo = 1
                WHERE p.usuario_id = ? AND u.rol IN ('admin', 'empleado')
            ")->execute([$id]);
            $pdo->commit();
            ob_clean();
            echo json_encode(["success" => true, "mensaje" => "Usuario reactivado"]);
            exit;
        }

        // --- BORRADO LÓGICO: se oculta el usuario, no se elimina la fila ---
        if (($data['accion'] ?? '') === 'eliminar') {
            if (!$id) {
                http_response_code(400);
                ob_clean();
                echo json_encode(["success" => false, "error" => "Falta el id del usuario"]);
                exit;
            }
            if ((int)$id === (int)($_SESSION['user_id'] ?? 0)) {
                http_response_code(400);
                ob_clean();
                echo json_encode(["success" => false, "error" => "No puedes eliminar tu propio usuario"]);
                exit;
            }
            $pdo->beginTransaction();
            // activo = 0 también impide el login y que aparezca como peluquero en reservas
            $pdo->prepare("UPDATE usuarios SET eliminado = 1, activo = 0, fecha_eliminacion = NOW() WHERE id = ?")->execute([$id]);
            $pdo->prepare("UPDATE peluqueros SET activo = 0 WHERE usuario_id = ?")->execute([$id]);
            $pdo->commit();
            ob_clean();
            echo json_encode(["success" => true, "mensaje" => "Usuario eliminado"]);
            exit;
        }

        // Procesar etiquetas (vienen como string separado por comas)
        $etiquetas_ids = !empty($data['etiquetas_ids']) ? explode(',', $data['etiquetas_ids']) : [];

        $pdo->beginTransaction();

        if ($id) {
            // EDICIÓN: actualizamos SOLO los campos recibidos. El interruptor de
            // estado de la tabla manda un payload parcial (id, activo, nombre,
            // email, rol) y no debe machacar telefono/fecha_nacimiento, que son
            // NOT NULL en la tabla.
            $campos = [];
            $valores = [];
            foreach (['nombre', 'email', 'telefono', 'fecha_nacimiento', 'rol', 'activo'] as $campo) {
                if (isset($data[$campo]) && $data[$campo] !== '') {
                    $campos[] = "$campo = ?";
                    $valores[] = $data[$campo];
                }
            }
            if (!empty($campos)) {
                $valores[] = $id;
                $sql = "UPDATE usuarios SET " . implode(', ', $campos) . " WHERE id = ?";
                $pdo->prepare($sql)->execute($valores);
            }
            $usuario_id = $id;
            $usuario_final = $data['usuario'] ?? '';
            $es_nuevo = false;
        } else {
            // NUEVO REGISTRO
            $nombre_limpio = strtolower(trim($data['nombre']));
            $usuario_base = str_replace(' ', '.', $nombre_limpio); 
            $usuario_final = $usuario_base;
            
            $checkUser = $pdo->prepare("SELECT COUNT(*) FROM usuarios WHERE usuario = ?");
            $checkUser->execute([$usuario_final]);
            if ($checkUser->fetchColumn() > 0) { $usuario_final = $usuario_base . rand(10, 99); }

            $password_plano = substr(str_shuffle("0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"), 0, 8);
            $passHash = password_hash($password_plano, PASSWORD_ARGON2ID);

            $sql = "INSERT INTO usuarios (usuario, nombre, email, password_hash, ip_address, activo, rol, telefono, fecha_nacimiento, fecha_activacion, generado) 
                    VALUES (?, ?, ?, ?, ?, 1, ?, ?, ?, NOW(), 'local')";
            $pdo->prepare($sql)->execute([
                $usuario_final, $data['nombre'], $data['email'], $passHash, 
                $_SERVER['REMOTE_ADDR'], $data['rol'], $data['telefono'], $data['fecha_nacimiento']
            ]);
            $usuario_id = $pdo->lastInsertId();
            $es_nuevo = true;
        }

        // --- GESTIÓN DE ETIQUETAS (ELIMINAR Y VOLVER A INSERTAR) ---
        // $pdo->prepare("DELETE FROM usuarios_etiquetas WHERE usuario_id = ?")->execute([$usuario_id]);
        // if (!empty($etiquetas_ids)) {
        //     $stmtEt = $pdo->prepare("INSERT INTO usuarios_etiquetas (usuario_id, etiqueta_id) VALUES (?, ?)");
        //     foreach ($etiquetas_ids as $et_id) {
        //         if (!empty($et_id)) $stmtEt->execute([$usuario_id, (int)$et_id]);
        //     }
        // }

        // --- GESTIÓN DE PELUQUEROS (Avatar) ---
        // El rol y el estado pueden no venir en un guardado parcial: los leemos de BD.
        $stmtActual = $pdo->prepare("SELECT rol, activo FROM usuarios WHERE id = ?");
        $stmtActual->execute([$usuario_id]);
        $usuarioActual = $stmtActual->fetch(PDO::FETCH_ASSOC) ?: ['rol' => 'usuario', 'activo' => 1];
        $rol = $data['rol'] ?? $usuarioActual['rol'];

        if ($rol === 'admin' || $rol === 'empleado') {
            // Caso: Es Staff. Aseguramos que exista y esté activo.

            // Si se ha subido una foto nueva, la validamos y la movemos a uploads/avatares.
            $avatar_name = null;
            if (isset($_FILES['avatar']) && $_FILES['avatar']['error'] === UPLOAD_ERR_OK) {
                $ext = strtolower(pathinfo($_FILES['avatar']['name'], PATHINFO_EXTENSION));
                $extensionesPermitidas = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
                if (in_array($ext, $extensionesPermitidas, true) && getimagesize($_FILES['avatar']['tmp_name']) !== false) {
                    $nuevoNombre = 'user_' . $usuario_id . '_' . time() . '.' . $ext;
                    $destino = __DIR__ . '/../../uploads/avatares/' . $nuevoNombre;
                    if (move_uploaded_file($_FILES['avatar']['tmp_name'], $destino)) {
                        $avatar_name = $nuevoNombre;
                    }
                }
            }

            // Sin foto nueva: en edición mantenemos la actual, en alta usamos la de por defecto.
            if ($avatar_name === null) {
                if ($id) {
                    $stmtAv = $pdo->prepare("SELECT avatar FROM peluqueros WHERE usuario_id = ?");
                    $stmtAv->execute([$usuario_id]);
                    $avatar_name = $stmtAv->fetchColumn() ?: 'default-avatar-local.png';
                } else {
                    $avatar_name = 'default-avatar-local.png';
                }
            }

            // Sin especialidad nueva: en edición mantenemos la actual.
            $especialidad = $data['especialidad'] ?? null;
            if ($especialidad === null && $id) {
                $stmtEsp = $pdo->prepare("SELECT especialidad FROM peluqueros WHERE usuario_id = ?");
                $stmtEsp->execute([$usuario_id]);
                $especialidad = $stmtEsp->fetchColumn() ?: '';
            }

            // Usamos el campo 'activo' del usuario para sincronizar al peluquero también
            $estado_peluquero = (int)($data['activo'] ?? $usuarioActual['activo']);

            $sqlP = "INSERT INTO peluqueros (usuario_id, especialidad, activo, avatar)
                    VALUES (?, ?, ?, ?)
                    ON DUPLICATE KEY UPDATE
                        especialidad = VALUES(especialidad),
                        activo = VALUES(activo),
                        avatar = VALUES(avatar)";
            $pdo->prepare($sqlP)->execute([
                $usuario_id,
                $especialidad ?? '',
                $estado_peluquero,
                $avatar_name
            ]);
        } else {
            // Caso: El rol es 'usuario' (Cliente). 
            // Si antes era empleado, debemos desactivar su perfil de peluquero para que no aparezca en las reservas.
            $sqlDesactivar = "UPDATE peluqueros SET activo = 0 WHERE usuario_id = ?";
            $pdo->prepare($sqlDesactivar)->execute([$usuario_id]);
        }

        $pdo->commit();

        // --- ENVÍO DE EMAIL SI ES NUEVO ---
        $email_enviado = false;
        if ($es_nuevo && !empty($data['email'])) {
            $nombre_cliente = htmlspecialchars($data['nombre']);
            $mensajeHtml = "
            <div style='font-family: sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e0e0e0; border-radius: 8px; overflow: hidden;'>
                <div style='background-color: #1a1a1a; color: #ffffff; padding: 20px; text-align: center;'>
                    <h1 style='margin: 0; font-size: 24px; letter-spacing: 1px;'>Essencia Barber Study</h1>
                </div>
                <div style='padding: 30px; line-height: 1.6; color: #333;'>
                    <p style='font-size: 18px;'>Hola <strong>$nombre_cliente</strong>,</p>
                    <p>Bienvenido/a a nuestro estudio. Hemos habilitado tu acceso para que gestiones tus citas y servicios.</p>
                    <div style='background-color: #f3f4f6; border-radius: 8px; padding: 20px; margin: 25px 0; border-left: 4px solid #bc9667;'>
                        <p style='margin: 0 0 10px 0; font-weight: bold; color: #1a1a1a;'>Tus credenciales:</p>
                        <p style='margin: 5px 0;'><strong>Usuario:</strong> <span style='color: #bc9667;'>$usuario_final</span></p>
                        <p style='margin: 5px 0;'><strong>Contraseña temporal:</strong> <span style='color: #bc9667;'>$password_plano</span></p>
                    </div>
                    <div style='text-align: center; margin: 30px 0;'>
                        <a href='https://rgutierrezhairstudio.com/login' style='background-color: #bc9667; color: #ffffff; padding: 15px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;'>Acceder ahora</a>
                    </div>
                </div>
            </div>";

            $email_enviado = enviar_notificacion_acceso(
                'Essencia Barber Study', 
                $mensajeHtml, 
                'Tus datos de acceso - Essencia Barber Study', 
                [$data['email']]
            );
        }

        ob_clean();
        echo json_encode([
            "success" => true, 
            "email_enviado" => $email_enviado,
            "mensaje" => $es_nuevo ? "Usuario creado y email enviado" : "Actualizado correctamente"
        ]);
    }

} catch (\Throwable $e) {
    // OJO: 'Exception' a secas apunta aquí a PHPMailer\PHPMailer\Exception por
    // el 'use' de arriba, así que los errores de PDO se escapaban sin capturar.
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    ob_clean();
    http_response_code(500);
    echo json_encode(["success" => false, "error" => $e->getMessage()]);
}