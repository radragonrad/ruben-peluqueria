<?php
require_once __DIR__ . '/../../../private/config/db.php';
require_once __DIR__ . '/../../../vendor/autoload.php';
require_once 'admin_check.php';
require_once __DIR__ . '/../../../private/includes/functions.php';
require_once __DIR__ . '/lib_productos_reserva.php'; // productos de la reserva (validación, email, calendario)
require_once __DIR__ . '/lib_colores_calendar.php';  // getColorIdPorServicio()

// Importamos PHPMailer (ajusta las rutas si es necesario)
require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/Exception.php';
require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/PHPMailer.php';
require_once __DIR__ . '/../../addons/php/PHPMailer-master/src/SMTP.php';

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;
use Google\Client;
use Google\Service\Calendar;

/**
 * FUNCIÓN REUTILIZADA DE confirmar_reserva.php
 */
function agendarEnGoogleCalendar($datos, $pdo) {
    try {
        $client = new Google\Client();
        $client->setAuthConfig(__DIR__ . '/../../../private/credentials.json');
        $client->addScope(Google\Service\Calendar::CALENDAR);

        $service = new Google\Service\Calendar($client);

        $fecha = trim($datos['fecha']);
        $hora = substr(trim($datos['hora']), 0, 5); 
        
        $start_time = $fecha . 'T' . $hora . ':00';
        $duracion = intval($datos['duracion']); // intval por seguridad
        $end_time = date('Y-m-d\TH:i:s', strtotime($start_time . ' +' . $duracion . ' minutes'));        

        $colorId = getColorIdPorServicio($datos['servicio_id'], $datos['servicio_nombre'] ?? '', $datos['peluquero_nombre'] ?? '');

        $event = new Google\Service\Calendar\Event([
            'summary'     => 'Cita Peluquería: ' . $datos['servicio_nombre'],
            'location'    => 'C. San Jose, 9, 41808 Villanueva del Ariscal, Sevilla',
            'description' => "Cliente: " . $datos['cliente_nombre'] . " (" . $datos['cliente_email'] . ") | Peluquero: " . $datos['peluquero_nombre']
                . textoProductosCalendario(isset($datos['productos']) ? $datos['productos'] : []),
            'colorId'     => $colorId,
            'start'       => ['dateTime' => $start_time, 'timeZone' => 'Europe/Madrid'],
            'end'         => ['dateTime' => $end_time, 'timeZone' => 'Europe/Madrid'],
            'reminders'   => [
                'useDefault' => FALSE,
                'overrides'  => [['method' => 'popup', 'minutes' => 30]],
            ],
        ]);

        $calendarId = '74408619d033cb1f21fa67fc786412a08171ce2a3510512e075bd3b862a2d9e1@group.calendar.google.com'; 
        
        // --- CAMBIO AQUÍ: Capturamos la respuesta de Google ---
        $eventCreated = $service->events->insert($calendarId, $event);
        
        // Devolvemos el ID del evento creado
        return $eventCreated->getId();

    } catch (\Throwable $e) {
        // \Throwable (no Exception): el `use PHPMailer\PHPMailer\Exception;`
        // de arriba hace que un `catch (Exception)` a secas NO capture las
        // excepciones de Google (Google\Service\Exception), y el fallo
        // acababa reventando sin control en vez de solo loguearse.
        error_log("Error Google Calendar: " . $e->getMessage());
        return null;
    }
}

function enviarEmailConfirmacionCita($datos) {
    $fecha_formato = date('Ymd', strtotime($datos['fecha']));
    $hora_inicio = date('His', strtotime($datos['hora']));
    $hora_fin = date('His', strtotime($datos['hora'] . ' +45 minutes'));
    
    $enlace_cal = "https://www.google.com/calendar/render?action=TEMPLATE" .
        "&text=" . urlencode("Cita: " . $datos['servicio_nombre']) .
        "&dates=" . $fecha_formato . "T" . $hora_inicio . "/" . $fecha_formato . "T" . $hora_fin .
        "&details=" . urlencode("Peluquero: " . $datos['peluquero_nombre'] . "\nServicio: " . $datos['servicio_nombre']) .
        "&location=" . urlencode("C. San Jose, 9, 41808 Villanueva del Ariscal, Sevilla") .
        "&sf=true&output=xml";

    $mensaje_html = "
    <div style='font-family: sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e0e0e0; border-radius: 8px; overflow: hidden;'>
        <div style='background-color: #1a1a1a; color: #ffffff; padding: 20px; text-align: center;'>
            <h1 style='margin: 0; font-size: 24px;'>Essencia Barber Study</h1>
        </div>
        <div style='padding: 30px; line-height: 1.6; color: #333;'>
            <p style='font-size: 18px;'>Hola <strong>{$datos['cliente_nombre']}</strong>,</p>
            <p>Tu cita ha sido confirmada con éxito.</p>
            <div style='background-color: #fcf8f3; border-left: 4px solid #bc9667; padding: 15px; margin: 20px 0;'>
                <p><strong>Servicio:</strong> {$datos['servicio_nombre']}</p>
                <p><strong>Fecha:</strong> " . date('d/m/Y', strtotime($datos['fecha'])) . "</p>
                <p><strong>Hora:</strong> " . substr($datos['hora'], 0, 5) . "h</p>
                " . htmlProductosEmail(isset($datos['productos']) ? $datos['productos'] : [], isset($datos['servicio_precio']) ? $datos['servicio_precio'] : 0) . "
            </div>
            <div style='text-align: center; margin: 30px 0;'>
                <a href='$enlace_cal' style='background-color: #bc9667; color: #ffffff; padding: 15px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;'>Añadir a mi Calendario</a>
            </div>
        </div>
    </div>";

    $mail = new PHPMailer(true);
    try {
        $mail->isSMTP();
        $mail->Host       = 'smtp.servidor-correo.net'; 
        $mail->SMTPAuth   = true;
        $mail->Username   = 'no-reply@rgutierrezhairstudio.com';
        $mail->Password   = '3K796Xy*8#5_s34@'; 
        $mail->SMTPSecure = 'tls';
        $mail->Port       = 587;
        $mail->CharSet    = 'UTF-8';
        $mail->setFrom('no-reply@rgutierrezhairstudio.com', 'Essencia Barber Study');
        $mail->addAddress($datos['cliente_email'], $datos['cliente_nombre']);
        $mail->isHTML(true);
        $mail->Subject = 'Confirmación de tu cita - Essencia Barber Study';
        $mail->Body    = $mensaje_html;
        $mail->send();
        return true;
    } catch (Exception $e) { return false; }
}

try {
    $metodo = $_SERVER['REQUEST_METHOD'];

    if ($metodo === 'POST') {
        $raw_data = file_get_contents("php://input");
        $data = json_decode($raw_data, true);

        // ── ACCIÓN: MODIFICAR RESERVA EXISTENTE ──────────────────────────────
        if (!empty($data['accion']) && $data['accion'] === 'modificar') {

            if (empty($data['id']) || empty($data['servicio_id']) || empty($data['fecha']) || empty($data['hora'])) {
                echo json_encode(['success' => false, 'error' => 'Datos incompletos para modificar']);
                exit;
            }

            $id          = intval($data['id']);
            $servicio_id = intval($data['servicio_id']);
            $fecha       = $data['fecha'];
            $hora        = $data['hora'];

            $pdo->beginTransaction();

            // Datos actuales antes de modificar (para log y Google)
            $stmtOld = $pdo->prepare("
                SELECT r.google_event_id, r.fecha AS fecha_old, r.hora AS hora_old, r.user_id, r.estado AS estado_actual,
                       u.nombre AS cliente_nombre, u.email AS cliente_email,
                       s.nombre AS servicio_old, up.nombre AS peluquero_old
                FROM reservas r
                JOIN usuarios u   ON r.user_id      = u.id
                JOIN servicios s  ON r.servicio_id   = s.id
                JOIN peluqueros p ON r.peluquero_id  = p.id
                JOIN usuarios up  ON p.usuario_id    = up.id
                WHERE r.id = ?
            ");
            $stmtOld->execute([$id]);
            $old = $stmtOld->fetch(PDO::FETCH_ASSOC);

            if (!$old) {
                $pdo->rollBack();
                echo json_encode(['success' => false, 'error' => 'Reserva no encontrada']);
                exit;
            }

            // Datos del nuevo servicio. El peluquero_id se deriva SIEMPRE del
            // servicio elegido (cada servicio pertenece a un único empleado).
            $stmtNew = $pdo->prepare("
                SELECT s.nombre AS servicio_nombre, s.duracion_min AS duracion,
                       s.peluquero_id, up.nombre AS peluquero_nombre
                FROM servicios s
                JOIN peluqueros p ON p.id = s.peluquero_id
                JOIN usuarios up  ON up.id = p.usuario_id
                WHERE s.id = ?
            ");
            $stmtNew->execute([$servicio_id]);
            $new = $stmtNew->fetch(PDO::FETCH_ASSOC);

            if (!$new) {
                $pdo->rollBack();
                echo json_encode(['success' => false, 'error' => 'El servicio seleccionado no existe']);
                exit;
            }

            $peluquero_id = intval($new['peluquero_id']);

            // Solo se pueden modificar citas PENDIENTES. Se comprueba el estado aparte, porque
            // rowCount() cuenta solo las filas que cambian: si se modifican únicamente los
            // productos (mismo servicio, fecha y hora) devolvería 0 aunque todo sea correcto.
            if ($old['estado_actual'] !== 'PENDIENTE') {
                $pdo->rollBack();
                echo json_encode(['success' => false, 'error' => 'No se pudo modificar. La cita puede haber cambiado de estado.']);
                exit;
            }

            // Actualizar reserva — el WHERE vuelve a exigir PENDIENTE por si cambió entre medias
            $stmtUpd = $pdo->prepare("UPDATE reservas SET peluquero_id = ?, servicio_id = ?, fecha = ?, hora = ? WHERE id = ? AND estado = 'PENDIENTE'");
            $stmtUpd->execute([$peluquero_id, $servicio_id, $fecha, $hora, $id]);

            // Productos: si el panel los envía, la lista recibida sustituye a la que tenía la cita.
            // Si no vienen (cliente antiguo), los productos actuales no se tocan.
            if (array_key_exists('productos', $data)) {
                $res_prod = guardarProductosReserva(
                    $pdo, $id, intval($old['user_id']),
                    parseProductosSolicitados($data['productos']), true
                );
                if (!$res_prod['ok']) {
                    $pdo->rollBack();
                    echo json_encode(['success' => false, 'error' => $res_prod['message']]);
                    exit;
                }
                $lineas_cita = $res_prod['lineas'];
            } else {
                $lineas_cita = [];
                try {
                    $stmtL = $pdo->prepare("
                        SELECT pr.nombre, rp.cantidad, rp.precio_unitario
                        FROM reserva_productos rp JOIN productos pr ON pr.id = rp.producto_id
                        WHERE rp.reserva_id = ?
                    ");
                    $stmtL->execute([$id]);
                    $lineas_cita = $stmtL->fetchAll(PDO::FETCH_ASSOC);
                } catch (PDOException $e_l) {
                    error_log("guardar_reserva_admin: no se pudieron leer los productos de la cita - " . $e_l->getMessage());
                }
            }

            // Actualizar Google Calendar si existe evento
            if (!empty($old['google_event_id']) && $new) {
                try {
                    $client = new Google\Client();
                    $client->setAuthConfig(__DIR__ . '/../../../private/credentials.json');
                    $client->addScope(Google\Service\Calendar::CALENDAR);
                    $service = new Google\Service\Calendar($client);
                    $calendarId = '74408619d033cb1f21fa67fc786412a08171ce2a3510512e075bd3b862a2d9e1@group.calendar.google.com';

                    $start_time = $fecha . 'T' . substr($hora, 0, 5) . ':00';
                    $end_time   = date('Y-m-d\TH:i:s', strtotime($start_time . ' +' . intval($new['duracion']) . ' minutes'));

                    $event = $service->events->get($calendarId, $old['google_event_id']);
                    $event->setSummary('Cita Peluquería: ' . $new['servicio_nombre']);
                    $event->setDescription("Cliente: {$old['cliente_nombre']} | Peluquero: {$new['peluquero_nombre']}" . textoProductosCalendario($lineas_cita));
                    $event->setColorId(getColorIdPorServicio($servicio_id, $new['servicio_nombre'], $new['peluquero_nombre']));
                    $event->setStart(new Google\Service\Calendar\EventDateTime(['dateTime' => $start_time, 'timeZone' => 'Europe/Madrid']));
                    $event->setEnd(new Google\Service\Calendar\EventDateTime(['dateTime' => $end_time,   'timeZone' => 'Europe/Madrid']));
                    $service->events->update($calendarId, $old['google_event_id'], $event);
                } catch (\Throwable $ge) {
                    error_log("Error actualizando Google Calendar: " . $ge->getMessage());
                    // No bloqueamos si falla Google
                }
            }

            registrarLog($pdo, $_SESSION['user_id'] ?? null, 'MODIFICACION_RESERVA', [
                'reserva_id'      => $id,
                'cliente'         => $old['cliente_nombre'],
                'antes_fecha'     => $old['fecha_old'],
                'antes_hora'      => $old['hora_old'],
                'antes_servicio'  => $old['servicio_old'],
                'antes_peluquero' => $old['peluquero_old'],
                'nueva_fecha'     => $fecha,
                'nueva_hora'      => $hora,
                'nuevo_servicio'  => $new['servicio_nombre'] ?? null,
                'nuevo_peluquero' => $new['peluquero_nombre'] ?? null,
            ]);

            $pdo->commit();
            echo json_encode(['success' => true, 'message' => 'Cita modificada correctamente']);
            exit;
        }

        // ── ACCIÓN: CREAR RESERVA NUEVA ────────────────────────────────────────
        if (!$data || empty($data['cliente_id']) || empty($data['servicio_id']) || empty($data['fecha']) || empty($data['hora'])) {
            echo json_encode(["success" => false, "error" => "Datos incompletos"]);
            exit;
        }

        $user_id = intval($data['cliente_id']);
        $servicio_id = intval($data['servicio_id']);
        $fecha = $data['fecha'];
        $hora = $data['hora'];
        $productos_solicitados = parseProductosSolicitados(isset($data['productos']) ? $data['productos'] : []);

        // El peluquero_id se deriva SIEMPRE del servicio elegido.
        $stmt_serv = $pdo->prepare("SELECT peluquero_id FROM servicios WHERE id = ?");
        $stmt_serv->execute([$servicio_id]);
        $peluquero_id = intval($stmt_serv->fetchColumn());

        if (!$peluquero_id) {
            echo json_encode(["success" => false, "error" => "El servicio seleccionado no existe"]);
            exit;
        }

        try {
            $pdo->beginTransaction();

            // BLOQUEO PESIMISTA: verificamos que el hueco sigue libre
            $stmt_check = $pdo->prepare("
                SELECT COUNT(*) FROM reservas
                WHERE peluquero_id = ?
                  AND fecha = ?
                  AND hora = ?
                  AND estado IN ('PENDIENTE', 'COMPLETADA')
                FOR UPDATE
            ");
            $stmt_check->execute([$peluquero_id, $fecha, $hora]);
            $ocupado = $stmt_check->fetchColumn();

            if ($ocupado > 0) {
                $pdo->rollBack();
                echo json_encode(['success' => false, 'error' => 'Esa hora acaba de ser reservada. Por favor, elige otra hora.']);
                exit;
            }

            // 1. Insertar reserva básica en DB
            $sql = "INSERT INTO reservas (user_id, servicio_id, peluquero_id, fecha, hora) VALUES (?, ?, ?, ?, ?)";
            $stmt_insert = $pdo->prepare($sql);
            
            if ($stmt_insert->execute([$user_id, $servicio_id, $peluquero_id, $fecha, $hora])) {
                $id_reserva_local = $pdo->lastInsertId(); // El ID que acaba de crear MySQL

                // 1b. Productos de la cita (opcional): se validan stock y precios en la BD
                $lineas_productos = [];
                if (!empty($productos_solicitados)) {
                    $res_prod = guardarProductosReserva($pdo, $id_reserva_local, $user_id, $productos_solicitados);
                    if (!$res_prod['ok']) {
                        $pdo->rollBack();
                        echo json_encode(['success' => false, 'error' => $res_prod['message']]);
                        exit;
                    }
                    $lineas_productos = $res_prod['lineas'];
                }

                // 2. Obtener datos para Google y Email
                $stmt_info = $pdo->prepare("
                    SELECT u_cliente.nombre AS cliente_nombre, u_cliente.email AS cliente_email,
                        s.nombre AS servicio_nombre, s.precio AS servicio_precio,
                        u_peluquero.nombre AS peluquero_nombre, s.duracion_min AS duracion
                    FROM usuarios u_cliente
                    CROSS JOIN servicios s
                    JOIN peluqueros p ON p.id = ?
                    JOIN usuarios u_peluquero ON p.usuario_id = u_peluquero.id 
                    WHERE u_cliente.id = ? AND s.id = ?
                ");
                $stmt_info->execute([$peluquero_id, $user_id, $servicio_id]);
                $info = $stmt_info->fetch(PDO::FETCH_ASSOC);

                if ($info) {
                    $datos_cal = [
                        'fecha'            => $fecha,
                        'hora'             => $hora,
                        'cliente_nombre'   => $info['cliente_nombre'],
                        'cliente_email'    => $info['cliente_email'],
                        'servicio_nombre'  => $info['servicio_nombre'],
                        'servicio_precio'  => $info['servicio_precio'],
                        'peluquero_nombre' => $info['peluquero_nombre'],
                        'duracion'         => $info['duracion'],
                        'servicio_id'      => $servicio_id,
                        'productos'        => $lineas_productos,
                    ];

                    // 3. MANDAR A GOOGLE Y OBTENER EL ID DEL EVENTO
                    $google_event_id = agendarEnGoogleCalendar($datos_cal, $pdo);

                    if ($google_event_id) {
                        // 4. ACTUALIZAR LA RESERVA CON EL ID DE GOOGLE
                        $stmt_upd = $pdo->prepare("UPDATE reservas SET google_event_id = ? WHERE id = ?");
                        $stmt_upd->execute([$google_event_id, $id_reserva_local]);
                    }

                    enviarEmailConfirmacionCita($datos_cal);
                    $pdo->commit();
                    echo json_encode(["success" => true, "message" => "Cita agendada correctamente."]);
                }
            }
        } catch (PDOException $e) {
            echo json_encode(['success' => false, 'message' => $e->getMessage()]);
        }

    }
} catch (\Throwable $e) {
    // \Throwable para que esto actúe de verdad como red de seguridad final,
    // sin depender de qué clase "Exception" quede aliasada por los `use` de arriba.
    echo json_encode(["success" => false, "error" => $e->getMessage()]);
}