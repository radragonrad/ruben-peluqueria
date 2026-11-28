-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: PMYSQL196.dns-servicio.com:3306
-- Tiempo de generación: 08-05-2026 a las 21:33:20
-- Versión del servidor: 8.4.8
-- Versión de PHP: 8.4.19

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `11281494_peluqueria`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `configuracion`
--

CREATE TABLE `configuracion` (
  `id` int NOT NULL DEFAULT '1',
  `horario_lunes_a_viernes` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '9:30 - 20:00',
  `horario_sabado` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '9:30 - 14:00',
  `horario_domingo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'Cerrado'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cupones_usuario`
--

CREATE TABLE `cupones_usuario` (
  `id` int NOT NULL,
  `usuario_id` int DEFAULT NULL,
  `promocion_id` int DEFAULT NULL,
  `cupones_actuales` int DEFAULT '0',
  `total_historico` int DEFAULT '0',
  `premios_canjeados` int DEFAULT '0',
  `ultima_actualizacion` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `etiquetas`
--

CREATE TABLE `etiquetas` (
  `id` int NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `color` varchar(7) DEFAULT '#3498db',
  `creado_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

--
-- Volcado de datos para la tabla `etiquetas`
--

INSERT INTO `etiquetas` (`id`, `nombre`, `color`, `creado_at`) VALUES
(4, 'SEMANAL', '#3498db', '2026-05-04 11:45:54');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `horarios`
--

CREATE TABLE `horarios` (
  `id_dia` int NOT NULL,
  `dia_semana` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `abierto` tinyint(1) DEFAULT '1',
  `h_apertura_1` time DEFAULT '09:30:00',
  `h_cierre_1` time DEFAULT '14:00:00',
  `h_apertura_2` time DEFAULT '16:00:00',
  `h_cierre_2` time DEFAULT '20:00:00'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `horarios`
--

INSERT INTO `horarios` (`id_dia`, `dia_semana`, `abierto`, `h_apertura_1`, `h_cierre_1`, `h_apertura_2`, `h_cierre_2`) VALUES
(1, 'Lunes', 1, '10:30:00', '14:00:00', '16:30:00', '21:00:00'),
(2, 'Martes', 1, '10:30:00', '14:00:00', '16:30:00', '21:00:00'),
(3, 'Miércoles', 1, '10:30:00', '14:00:00', '16:30:00', '21:00:00'),
(4, 'Jueves', 1, '10:30:00', '14:00:00', '16:00:00', '21:00:00'),
(5, 'Viernes', 1, '10:30:00', '14:00:00', '16:00:00', '21:00:00'),
(6, 'Sábado', 1, '10:30:00', '14:30:00', NULL, NULL),
(7, 'Domingo', 0, NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `horario_excepciones`
--

CREATE TABLE `horario_excepciones` (
  `id` int NOT NULL,
  `fecha` date NOT NULL,
  `descripcion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `cerrado` tinyint(1) DEFAULT '1',
  `solo_tramo` tinyint(1) DEFAULT '0',
  `h_inicio` time DEFAULT NULL,
  `h_fin` time DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `logs_promociones`
--

CREATE TABLE `logs_promociones` (
  `id` int NOT NULL,
  `reserva_id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `promocion_id` int NOT NULL,
  `tipo_movimiento` enum('SUMA','REVERSION') NOT NULL,
  `tipo_promo` varchar(50) DEFAULT NULL,
  `detalles` text,
  `fecha` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `logs_sistema`
--

CREATE TABLE `logs_sistema` (
  `id` int NOT NULL,
  `usuario_id` int DEFAULT NULL,
  `accion` varchar(100) DEFAULT NULL,
  `archivo` varchar(150) DEFAULT NULL,
  `detalle` text,
  `email_enviado` tinyint(1) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `fecha_registro` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

--
-- Volcado de datos para la tabla `logs_sistema`
--

INSERT INTO `logs_sistema` (`id`, `usuario_id`, `accion`, `archivo`, `detalle`, `email_enviado`, `ip_address`, `fecha_registro`) VALUES
(1, 83, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"107\",\"cliente_nombre\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-27\",\"hora\":\"10:30:00\",\"duracion_min\":45,\"google_event_id\":\"hevbngu6fe1321iu643j8pp3nc\"}', 1, '185.13.202.154', '2026-04-25 19:50:19'),
(2, 83, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":107,\"cliente_nombre\":\"Nuria gil \",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-27\",\"hora\":\"10:30:00\",\"google_event_id\":\"hevbngu6fe1321iu643j8pp3nc\",\"google_borrado\":true}', 0, '185.13.202.154', '2026-04-25 19:53:41'),
(3, 83, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"108\",\"cliente_nombre\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-27\",\"hora\":\"10:30:00\",\"duracion_min\":30,\"google_event_id\":\"vjpjle9onuddm7r64sajjglhoo\"}', 1, '185.13.202.154', '2026-04-25 19:54:14'),
(4, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"84\",\"nombre_cliente\":\"Ivan Gutiérrez\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@ivan.gutiérrez\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.100.43', '2026-04-25 20:31:45'),
(5, 43, 'ALTA_CLIENTE_ERROR', 'registrar_cliente_admin.php', '{\"nombre_intentado\":\"Ivan Gutiérrez \",\"correo_intentado\":\"\",\"error_mensaje\":\"SQLSTATE[23000]: Integrity constraint violation: 1062 Duplicate entry \'sinemail@ivan.gutiérrez\' for key \'usuarios.email\'\"}', 0, '79.117.100.43', '2026-04-25 20:33:07'),
(6, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"86\",\"nombre_cliente\":\"Ivan Gutiérrez ibañez\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@ivan.gutiérrez.ibañez\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.100.43', '2026-04-25 20:33:19'),
(7, 83, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"112\",\"cliente_nombre\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Arreglo de Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-27\",\"hora\":\"11:30:00\",\"duracion_min\":15,\"google_event_id\":\"qsc9vojutokhnp9ol6sk4v25mo\"}', 1, '86.106.2.183', '2026-04-25 23:46:42'),
(8, 83, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":108,\"cliente_nombre\":\"Nuria gil \",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"10:30:00\",\"google_event_id\":\"vjpjle9onuddm7r64sajjglhoo\",\"google_borrado\":true}', 0, '86.106.2.183', '2026-04-25 23:47:04'),
(9, 83, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":112,\"cliente_nombre\":\"Nuria gil \",\"servicio\":\"Arreglo de Barba\",\"fecha\":\"2026-04-27\",\"hora\":\"11:30:00\",\"google_event_id\":\"qsc9vojutokhnp9ol6sk4v25mo\",\"google_borrado\":true}', 0, '86.106.2.183', '2026-04-25 23:47:14'),
(10, 87, 'REGISTRO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"nombre\":\"Rad Usuario\",\"telefono\":\"677377938\",\"email_enviado\":\"sí\"}', 1, '213.194.150.225', '2026-04-26 10:11:12'),
(11, 88, 'REGISTRO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"nombre\":\"Rad Usuario\",\"telefono\":\"677377938\",\"email_enviado\":\"sí\"}', 1, '213.194.150.225', '2026-04-26 10:13:05'),
(12, 88, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"213.194.150.225\"}', 0, '213.194.150.225', '2026-04-26 10:13:23'),
(13, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.100.43', '2026-04-26 11:19:45'),
(14, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"89\",\"nombre_cliente\":\"Tomás entrénate\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@tomás.entrénate\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.100.43', '2026-04-26 11:21:20'),
(15, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"90\",\"nombre_cliente\":\"Aleman\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@aleman\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.100.43', '2026-04-26 11:22:07'),
(16, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"91\",\"nombre_cliente\":\"Tristancho\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@tristancho\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.100.43', '2026-04-26 11:23:08'),
(17, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"92\",\"nombre_cliente\":\"Juan Diego\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@juan.diego\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.100.43', '2026-04-26 11:24:07'),
(18, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"93\",\"nombre_cliente\":\"Esther Samuel baloncesto\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@esther.samuel.baloncesto\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.100.43', '2026-04-26 11:25:06'),
(19, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"94\",\"nombre_cliente\":\"Queso\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@queso\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.100.43', '2026-04-26 11:29:02'),
(20, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.100.43', '2026-04-26 11:56:44'),
(21, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.225', '2026-04-26 11:57:42'),
(22, 56, 'LOGIN', 'auth.php', '{\"email\":\"Jperezfernandez981@gmail.com\",\"usuario\":\"jperezfernandez981\",\"rol\":\"usuario\"}', 0, '31.4.220.43', '2026-04-26 13:10:25'),
(23, 56, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"126\",\"cliente_nombre\":\"Joaquin Perez Fernandez \",\"cliente_email\":\"Jperezfernandez981@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-04\",\"hora\":\"19:00:00\",\"duracion_min\":30,\"google_event_id\":\"c6oil1ssn1675jjrvec34nd9h4\"}', 1, '31.4.220.43', '2026-04-26 13:28:35'),
(24, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"aarongarfillol@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.181.59', '2026-04-26 14:15:51'),
(25, 95, 'REGISTRO', 'auth.php', '{\"email\":\"aarongarfillol@gmail.com\",\"nombre\":\"Aaron Garcia Fillol\",\"telefono\":\"610905272\",\"email_enviado\":\"sí\"}', 1, '46.6.181.59', '2026-04-26 14:16:19'),
(26, 95, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"46.6.181.59\"}', 0, '46.6.181.59', '2026-04-26 14:16:37'),
(27, 95, 'LOGIN', 'auth.php', '{\"email\":\"aarongarfillol@gmail.com\",\"usuario\":\"aarongarfillol\",\"rol\":\"usuario\"}', 0, '46.6.181.59', '2026-04-26 14:16:50'),
(28, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivnagutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:35:49'),
(29, 96, 'REGISTRO', 'auth.php', '{\"email\":\"ivnagutierrezfga24@gmail.com\",\"nombre\":\"Ivan Gutierrez\",\"telefono\":\"645325730\",\"email_enviado\":\"sí\"}', 1, '79.116.246.218', '2026-04-26 14:36:22'),
(30, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:48'),
(31, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:50'),
(32, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:50'),
(33, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:50'),
(34, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:51'),
(35, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:51'),
(36, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:51'),
(37, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:51'),
(38, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:51'),
(39, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:52'),
(40, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:52'),
(41, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:52'),
(42, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:52'),
(43, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:52'),
(44, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:53'),
(45, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:53'),
(46, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:53'),
(47, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:53'),
(48, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:53'),
(49, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:54'),
(50, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:54'),
(51, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:54'),
(52, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:55'),
(53, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:56'),
(54, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:36:57'),
(55, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:37:08'),
(56, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:37:16'),
(57, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:37:17'),
(58, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:37:17'),
(59, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.246.218', '2026-04-26 14:37:17'),
(60, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-26 15:10:55'),
(61, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-26 16:17:19'),
(62, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ulisesholgado59@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '194.220.58.43', '2026-04-26 16:17:43'),
(63, 97, 'REGISTRO', 'auth.php', '{\"email\":\"ulisesholgado20@gmail.com\",\"nombre\":\"Ulises Holgado Rodriguez \",\"telefono\":\"615611783\",\"email_enviado\":\"sí\"}', 1, '194.220.58.43', '2026-04-26 16:18:39'),
(64, 98, 'REGISTRO', 'auth.php', '{\"email\":\"holgadito20@gmail.com\",\"nombre\":\"ulises holgado rodriguez \",\"telefono\":\"615611783\",\"email_enviado\":\"sí\"}', 1, '194.220.58.43', '2026-04-26 16:19:45'),
(65, 98, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"194.220.58.43\"}', 0, '194.220.58.43', '2026-04-26 16:20:01'),
(66, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"658a6d02...\"}', 0, '142.250.32.8', '2026-04-26 16:20:02'),
(67, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"658a6d02...\"}', 0, '74.125.210.173', '2026-04-26 16:20:02'),
(68, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"658a6d02...\"}', 0, '74.125.210.171', '2026-04-26 16:20:02'),
(69, 98, 'LOGIN', 'auth.php', '{\"email\":\"holgadito20@gmail.com\",\"usuario\":\"holgadito20\",\"rol\":\"usuario\"}', 0, '194.220.58.43', '2026-04-26 16:20:15'),
(70, 99, 'REGISTRO', 'auth.php', '{\"email\":\"malalemadrid@gmail.com\",\"nombre\":\"Manuel Ruiz\",\"telefono\":\"623018914\",\"email_enviado\":\"sí\"}', 1, '37.26.251.83', '2026-04-26 17:31:31'),
(71, 99, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"37.26.251.83\"}', 0, '37.26.251.83', '2026-04-26 17:31:58'),
(72, 99, 'LOGIN', 'auth.php', '{\"email\":\"malalemadrid@gmail.com\",\"usuario\":\"malalemadrid\",\"rol\":\"usuario\"}', 0, '37.26.251.83', '2026-04-26 17:32:09'),
(73, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-26 17:38:12'),
(74, 100, 'REGISTRO', 'auth.php', '{\"email\":\"joseantoniotriscas@gmail.com\",\"nombre\":\"Jose Antonio Tristancho Castillo \",\"telefono\":\"600011218\",\"email_enviado\":\"sí\"}', 1, '47.63.248.70', '2026-04-26 19:33:42'),
(75, 100, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"47.63.248.70\"}', 0, '47.63.248.70', '2026-04-26 19:33:53'),
(76, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"joseantoniotriscas@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '47.63.248.70', '2026-04-26 19:34:24'),
(77, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"joseantoniotriscas@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '47.63.248.70', '2026-04-26 19:34:32'),
(78, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"joseantoniotriscas@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '47.63.248.70', '2026-04-26 19:34:36'),
(79, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"joseantoniotriscas@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '47.63.248.70', '2026-04-26 19:34:43'),
(80, 100, 'LOGIN', 'auth.php', '{\"email\":\"joseantoniotriscas@gmail.com\",\"usuario\":\"joseantoniotriscas\",\"rol\":\"usuario\"}', 0, '47.63.248.70', '2026-04-26 19:34:49'),
(81, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-26 20:34:37'),
(82, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"andreszamoranomartin@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '85.52.163.241', '2026-04-26 20:38:21'),
(83, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"andreszamoranomartin@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '85.52.163.241', '2026-04-26 20:38:42'),
(84, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"andreszamoranomartin@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '85.52.163.241', '2026-04-26 20:38:43'),
(85, 101, 'REGISTRO', 'auth.php', '{\"email\":\"andreszamoranomartin@gmail.com\",\"nombre\":\"Andrés Zamorano \",\"telefono\":\"678418789\",\"email_enviado\":\"sí\"}', 1, '85.52.163.241', '2026-04-26 20:39:30'),
(86, 101, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"andreszamoranomartin@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '85.52.163.241', '2026-04-26 20:40:05'),
(87, 101, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"85.52.163.241\"}', 0, '85.52.163.241', '2026-04-26 20:40:23'),
(88, 102, 'REGISTRO', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"nombre\":\"Fernando Galan Gelo\",\"telefono\":\"640118796\",\"email_enviado\":\"sí\"}', 1, '86.127.226.30', '2026-04-26 20:40:24'),
(89, 101, 'LOGIN', 'auth.php', '{\"email\":\"andreszamoranomartin@gmail.com\",\"usuario\":\"andreszamoranomartin\",\"rol\":\"usuario\"}', 0, '85.52.163.241', '2026-04-26 20:40:33'),
(90, 102, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '86.127.226.30', '2026-04-26 20:40:36'),
(91, 102, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '86.127.226.30', '2026-04-26 20:40:47'),
(92, 102, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '86.127.226.30', '2026-04-26 20:40:56'),
(93, 102, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"86.127.226.30\"}', 0, '86.127.226.30', '2026-04-26 20:41:05'),
(94, 102, 'LOGIN', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"usuario\":\"fernandogalangelo\",\"rol\":\"usuario\"}', 0, '86.127.226.30', '2026-04-26 20:41:13'),
(95, 101, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"127\",\"cliente_nombre\":\"Andrés Zamorano \",\"cliente_email\":\"andreszamoranomartin@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-30\",\"hora\":\"19:45:00\",\"duracion_min\":30,\"google_event_id\":\"ckkmmkfgkp3tadjoai73m8p6jk\"}', 1, '85.52.163.241', '2026-04-26 20:42:50'),
(96, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.225', '2026-04-26 20:50:28'),
(97, 102, 'LOGIN', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"usuario\":\"fernandogalangelo\",\"rol\":\"usuario\"}', 0, '79.117.67.203', '2026-04-26 20:50:39'),
(98, 102, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"128\",\"cliente_nombre\":\"Fernando Galan Gelo\",\"cliente_email\":\"fernandogalangelo@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-27\",\"hora\":\"12:00:00\",\"duracion_min\":30,\"google_event_id\":\"dicuniqcbn4e9dhdcdrg4o514s\"}', 1, '79.117.67.203', '2026-04-26 20:51:37'),
(99, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-26 20:52:56'),
(100, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.225', '2026-04-26 21:04:42'),
(101, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.225', '2026-04-26 21:04:54'),
(102, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.225', '2026-04-26 21:24:50'),
(103, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-26 22:02:15'),
(104, 99, 'LOGIN', 'auth.php', '{\"email\":\"malalemadrid@gmail.com\",\"usuario\":\"malalemadrid\",\"rol\":\"usuario\"}', 0, '37.26.251.83', '2026-04-26 22:12:51'),
(105, 58, 'RECUPERAR_PASSWORD', 'auth.php', '{\"email\":\"miguelestevez039@gmail.com\",\"email_enviado\":\"sí\"}', 1, '31.4.221.49', '2026-04-26 22:14:57'),
(106, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"miguelestevez039@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '31.4.221.49', '2026-04-26 22:16:18'),
(107, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-26 22:50:48'),
(108, 103, 'REGISTRO', 'auth.php', '{\"email\":\"daviddelgadofernandezsev2001@gmail.com\",\"nombre\":\"David Delgado Fernández\",\"telefono\":\"633750230\",\"email_enviado\":\"sí\"}', 1, '95.18.50.22', '2026-04-26 23:31:21'),
(109, 103, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"95.18.50.22\"}', 0, '95.18.50.22', '2026-04-26 23:31:36'),
(110, 103, 'LOGIN', 'auth.php', '{\"email\":\"daviddelgadofernandezsev2001@gmail.com\",\"usuario\":\"daviddelgadofernandezsev2001\",\"rol\":\"usuario\"}', 0, '95.18.50.22', '2026-04-26 23:31:51'),
(111, 103, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"129\",\"cliente_nombre\":\"David Delgado Fernández\",\"cliente_email\":\"daviddelgadofernandezsev2001@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"16:30:00\",\"duracion_min\":30,\"google_event_id\":\"r5a4dabct9ijvnjtdnlp45h70s\"}', 1, '95.18.50.22', '2026-04-26 23:32:36'),
(112, 104, 'REGISTRO', 'auth.php', '{\"email\":\"alvarocaro93@gmail.com\",\"nombre\":\"Álvaro caro pineda\",\"telefono\":\"691606974\",\"email_enviado\":\"sí\"}', 1, '46.6.206.253', '2026-04-27 07:34:01'),
(113, 104, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alvarocaro93@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '46.6.206.253', '2026-04-27 07:34:12'),
(114, 104, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alvarocaro93@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '46.6.206.253', '2026-04-27 07:34:28'),
(115, 104, 'REGISTRO', 'auth.php', '{\"email\":\"alvarocaro93@gmail.com\",\"nombre\":\"Alvaro caro\",\"telefono\":\"691606974\",\"email_enviado\":\"sí\"}', 1, '46.6.206.253', '2026-04-27 08:35:04'),
(116, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"62968e52...\"}', 0, '46.6.206.253', '2026-04-27 08:35:43'),
(117, 104, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"46.6.206.253\"}', 0, '46.6.206.253', '2026-04-27 08:36:10'),
(118, 104, 'LOGIN', 'auth.php', '{\"email\":\"alvarocaro93@gmail.com\",\"usuario\":\"alvarocaro93\",\"rol\":\"usuario\"}', 0, '46.6.206.253', '2026-04-27 08:36:24'),
(119, 63, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"130\",\"cliente_nombre\":\"Adrián Perejón Torres \",\"cliente_email\":\"adrianpere05@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-30\",\"hora\":\"19:15:00\",\"duracion_min\":30,\"google_event_id\":\"jpu14igbdffbnp60stj6a9sjh8\"}', 1, '79.117.92.252', '2026-04-27 09:11:45'),
(120, 56, 'LOGIN', 'auth.php', '{\"email\":\"Jperezfernandez981@gmail.com\",\"usuario\":\"jperezfernandez981\",\"rol\":\"usuario\"}', 0, '31.4.220.43', '2026-04-27 10:10:57'),
(121, 56, 'LOGIN', 'auth.php', '{\"email\":\"Jperezfernandez981@gmail.com\",\"usuario\":\"jperezfernandez981\",\"rol\":\"usuario\"}', 0, '31.4.220.43', '2026-04-27 10:11:39'),
(122, 58, 'RECUPERAR_PASSWORD', 'auth.php', '{\"email\":\"miguelestevez039@gmail.com\",\"email_enviado\":\"sí\"}', 1, '79.117.227.229', '2026-04-27 10:28:24'),
(123, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"miguelestevez039@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.227.229', '2026-04-27 10:28:53'),
(124, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 10:29:13'),
(125, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":116,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Tristancho\",\"cliente_email\":\"sinemail@tristancho\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"18:00:00\",\"metodo_pago\":null,\"motivo\":\"a\",\"google_borrado\":\"sí\"}', 0, '79.117.227.229', '2026-04-27 10:30:56'),
(126, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 10:33:16'),
(127, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 10:47:23'),
(128, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":113,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"CORREA\",\"cliente_email\":\"sinemail@correa\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"10:30:00\",\"metodo_pago\":null,\"motivo\":\"-\",\"google_borrado\":\"sí\"}', 0, '79.117.227.229', '2026-04-27 11:05:37'),
(129, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":113,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"CORREA\",\"cliente_email\":\"sinemail@correa\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"10:30:00\",\"metodo_pago\":null,\"motivo\":\"-\",\"google_borrado\":\"sí\"}', 0, '79.117.227.229', '2026-04-27 11:05:38'),
(130, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":132,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Jose Antonio Tristancho Castillo \",\"cliente_email\":\"joseantoniotriscas@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-28\",\"hora\":\"19:45:00\",\"metodo_pago\":null,\"motivo\":\"mas tarde\",\"google_borrado\":\"sí\"}', 0, '79.117.227.229', '2026-04-27 11:19:36'),
(131, 102, 'LOGIN', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"usuario\":\"fernandogalangelo\",\"rol\":\"usuario\"}', 0, '79.117.67.203', '2026-04-27 12:26:22'),
(132, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 13:01:02'),
(133, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":114,\"cliente\":\"Tomás entrénate \",\"antes_fecha\":\"2026-04-27\",\"antes_hora\":\"13:30:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-27\",\"nueva_hora\":\"17:30\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.229', '2026-04-27 13:01:21'),
(134, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":128,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Fernando Galan Gelo\",\"cliente_email\":\"fernandogalangelo@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"12:00:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-27 13:12:52'),
(135, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":115,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Aleman\",\"cliente_email\":\"sinemail@aleman\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"12:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-27 13:13:03'),
(136, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-04-27 13:46:27'),
(137, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.197', '2026-04-27 13:46:41'),
(138, 105, 'REGISTRO', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"nombre\":\"Francisco Javier Garcia\",\"telefono\":\"605259591\",\"email_enviado\":\"sí\"}', 1, '37.26.251.60', '2026-04-27 14:03:07'),
(139, 105, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '37.26.251.60', '2026-04-27 14:03:17'),
(140, 88, 'RECUPERAR_PASSWORD', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"email_enviado\":\"sí\"}', 1, '213.194.150.197', '2026-04-27 14:03:24'),
(141, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.227.253', '2026-04-27 14:12:14'),
(142, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"62968e52...\"}', 0, '46.6.206.253', '2026-04-27 14:14:31'),
(143, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.227.253', '2026-04-27 14:14:46'),
(144, 105, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '37.26.251.60', '2026-04-27 14:19:27'),
(145, 105, 'REGISTRO', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"nombre\":\"Javier García \",\"telefono\":\"605259591\",\"email_enviado\":\"sí\"}', 1, '37.26.251.60', '2026-04-27 14:21:05'),
(146, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"9f40c82f...\"}', 0, '37.26.251.60', '2026-04-27 14:25:55'),
(147, 105, 'REGISTRO', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"nombre\":\"Javier Garcia\",\"telefono\":\"605259591\",\"email_enviado\":\"sí\"}', 1, '37.26.251.60', '2026-04-27 14:26:39'),
(148, 56, 'LOGIN', 'auth.php', '{\"email\":\"Jperezfernandez981@gmail.com\",\"usuario\":\"jperezfernandez981\",\"rol\":\"usuario\"}', 0, '31.4.220.43', '2026-04-27 14:27:25'),
(149, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"6aae4043...\"}', 0, '37.26.251.60', '2026-04-27 14:29:24'),
(150, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"6aae4043...\"}', 0, '37.26.251.60', '2026-04-27 14:29:30'),
(151, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"9f40c82f...\"}', 0, '37.26.251.60', '2026-04-27 14:29:34'),
(152, 105, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '37.26.251.60', '2026-04-27 14:29:49'),
(153, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"6aae4043...\"}', 0, '37.26.251.60', '2026-04-27 14:30:13'),
(154, 105, 'REGISTRO', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"nombre\":\"Javier Garcia\",\"telefono\":\"605259591\",\"email_enviado\":\"sí\"}', 1, '37.26.251.60', '2026-04-27 14:30:48'),
(155, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"2948f503...\"}', 0, '37.26.251.60', '2026-04-27 14:35:32'),
(156, 105, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"37.26.251.60\"}', 0, '37.26.251.60', '2026-04-27 14:35:44'),
(157, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-27 14:35:49'),
(158, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-27 14:35:55'),
(159, 105, 'LOGIN', 'auth.php', '{\"email\":\"javier6p@gmail.com\",\"usuario\":\"javier6p\",\"rol\":\"usuario\"}', 0, '37.26.251.60', '2026-04-27 14:35:56'),
(160, 105, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"133\",\"cliente_nombre\":\"Francisco Javier Garcia\",\"cliente_email\":\"javier6p@gmail.com\",\"servicio\":\"Arreglo de Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-30\",\"hora\":\"16:45:00\",\"duracion_min\":15,\"google_event_id\":\"r3vpnmutov1cmmrqeo58u18vh4\"}', 1, '90.167.166.30', '2026-04-27 14:41:04'),
(161, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-04-27 15:06:35'),
(162, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-04-27 15:06:44'),
(163, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-04-27 15:06:53'),
(164, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-04-27 15:08:41'),
(165, 86, 'LOGIN', 'auth.php', '{\"email\":\"ivangutierrezfga24@gmail.com\",\"usuario\":\"ivan.gutiérrez.ibañez\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-04-27 15:11:29'),
(166, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 16:09:22'),
(167, 88, 'RECUPERAR_PASSWORD', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"email_enviado\":\"sí\"}', 1, '213.194.150.197', '2026-04-27 16:29:31'),
(168, 88, 'RESET_PASSWORD', 'auth.php', '{\"motivo\":\"Contraseña restablecida con éxito\"}', 0, '213.194.150.197', '2026-04-27 16:30:05'),
(169, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-04-27 16:30:14'),
(170, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-04-27 16:31:43'),
(171, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-04-27 16:34:25'),
(172, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-04-27 16:39:27'),
(173, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-04-27 16:39:34'),
(174, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '80.27.23.56', '2026-04-27 17:18:32'),
(175, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '80.27.23.56', '2026-04-27 17:18:39'),
(176, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '80.27.23.56', '2026-04-27 17:18:41'),
(177, 106, 'REGISTRO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"nombre\":\"Ivan Macías Alonso \",\"telefono\":\"624823603\",\"email_enviado\":\"sí\"}', 1, '31.4.223.35', '2026-04-27 17:23:04'),
(178, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '31.4.223.35', '2026-04-27 17:23:18'),
(179, 106, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '31.4.223.35', '2026-04-27 17:23:26'),
(180, 106, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '31.4.223.35', '2026-04-27 17:23:39'),
(181, 106, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"31.4.223.35\"}', 0, '31.4.223.35', '2026-04-27 17:23:55'),
(182, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"3f28c3b6...\"}', 0, '142.250.32.7', '2026-04-27 17:23:57'),
(183, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"3f28c3b6...\"}', 0, '74.125.210.173', '2026-04-27 17:23:58'),
(184, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"3f28c3b6...\"}', 0, '66.249.88.228', '2026-04-27 17:23:59'),
(185, 106, 'LOGIN', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"usuario\":\"ivanmafutbol2012\",\"rol\":\"usuario\"}', 0, '31.4.223.35', '2026-04-27 17:24:10'),
(186, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 17:54:33'),
(187, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '80.27.23.56', '2026-04-27 17:57:55'),
(188, 106, 'LOGIN', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"usuario\":\"ivanmafutbol2012\",\"rol\":\"usuario\"}', 0, '80.27.23.56', '2026-04-27 17:58:07'),
(189, 106, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"134\",\"cliente_nombre\":\"Ivan Macías Alonso \",\"cliente_email\":\"ivanmafutbol2012@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-28\",\"hora\":\"17:00:00\",\"duracion_min\":30,\"google_event_id\":\"3hvkgstqge1971843f2itg7fo8\"}', 1, '80.27.23.56', '2026-04-27 17:59:22'),
(190, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":114,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Tomás entrénate \",\"cliente_email\":\"sinemail@tomás.entrénate\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"17:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-27 18:27:11'),
(191, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.197', '2026-04-27 18:34:12'),
(192, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.197', '2026-04-27 18:38:32'),
(193, 107, 'REGISTRO', 'auth.php', '{\"email\":\"josemanuelvicentev4@gmail.com\",\"nombre\":\"Jose manuel vicente\",\"telefono\":\"695843543\",\"email_enviado\":\"sí\"}', 1, '90.165.36.185', '2026-04-27 19:30:24'),
(194, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"josemanuelvicentevelasco4@gmail\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.165.36.185', '2026-04-27 19:30:55'),
(195, 107, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"90.165.36.185\"}', 0, '90.165.36.185', '2026-04-27 19:31:13'),
(196, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"josemanuelvicentevelasco4@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.165.36.185', '2026-04-27 19:31:41'),
(197, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"josemanuelvicentevelasco4@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.165.36.185', '2026-04-27 19:31:59'),
(198, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"josemanuelvicentevelasco4@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.165.36.185', '2026-04-27 19:32:16'),
(199, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"josemanuelvicentevelasco4@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.165.36.185', '2026-04-27 19:32:21'),
(200, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"josemanuelvicentevelasco4@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.165.36.185', '2026-04-27 19:32:24'),
(201, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"josemanuelvicentevelasco4@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.165.36.185', '2026-04-27 19:32:33'),
(202, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"7a391e6a...\"}', 0, '84.78.245.152', '2026-04-27 19:36:31'),
(203, 108, 'REGISTRO', 'auth.php', '{\"email\":\"rociodelarosacalderon@gmail.com\",\"nombre\":\"Rocio rosa\",\"telefono\":\"695843543\",\"email_enviado\":\"sí\"}', 1, '90.165.36.185', '2026-04-27 19:37:27'),
(204, 108, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"90.165.36.185\"}', 0, '90.165.36.185', '2026-04-27 19:37:43'),
(205, 108, 'LOGIN', 'auth.php', '{\"email\":\"rociodelarosacalderon@gmail.com\",\"usuario\":\"rociodelarosacalderon\",\"rol\":\"usuario\"}', 0, '90.165.36.185', '2026-04-27 19:38:04'),
(206, 108, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"135\",\"cliente_nombre\":\"Rocio rosa\",\"cliente_email\":\"rociodelarosacalderon@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-30\",\"hora\":\"20:15:00\",\"duracion_min\":30,\"google_event_id\":\"120cps48nsfklqphvgjeaf7n8k\"}', 1, '90.165.36.185', '2026-04-27 19:38:52'),
(207, 109, 'REGISTRO', 'auth.php', '{\"email\":\"pablitord16@gmail.com\",\"nombre\":\"pablo Rodríguez diaz\",\"telefono\":\"656430306\",\"email_enviado\":\"sí\"}', 1, '86.127.226.141', '2026-04-27 20:20:22'),
(208, 109, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"pablitord16@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '86.127.226.141', '2026-04-27 20:20:36'),
(209, 109, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"86.127.226.141\"}', 0, '86.127.226.141', '2026-04-27 20:20:49'),
(210, 109, 'LOGIN', 'auth.php', '{\"email\":\"pablitord16@gmail.com\",\"usuario\":\"pablitord16\",\"rol\":\"usuario\"}', 0, '86.127.226.141', '2026-04-27 20:21:02'),
(211, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 20:22:45'),
(212, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":117,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Juan Diego \",\"cliente_email\":\"sinemail@juan.diego\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"19:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-27 20:23:14'),
(213, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":118,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Esther Samuel baloncesto \",\"cliente_email\":\"sinemail@esther.samuel.baloncesto\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-27\",\"hora\":\"20:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-27 20:23:18'),
(214, 58, 'RECUPERAR_PASSWORD', 'auth.php', '{\"email\":\"miguelestevez039@gmail.com\",\"email_enviado\":\"sí\"}', 1, '31.4.221.219', '2026-04-27 20:24:46'),
(215, NULL, 'RESET_PASSWORD_FALLIDO', 'auth.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"e22f21c5...\"}', 0, '31.4.221.219', '2026-04-27 20:25:08'),
(216, NULL, 'RESET_PASSWORD_FALLIDO', 'auth.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"e22f21c5...\"}', 0, '31.4.221.219', '2026-04-27 20:25:10'),
(217, 58, 'RESET_PASSWORD', 'auth.php', '{\"motivo\":\"Contraseña restablecida con éxito\"}', 0, '31.4.221.219', '2026-04-27 20:25:26'),
(218, 58, 'LOGIN', 'auth.php', '{\"email\":\"miguelestevez039@gmail.com\",\"usuario\":\"miguelestevez039\",\"rol\":\"usuario\"}', 0, '31.4.221.219', '2026-04-27 20:26:03'),
(219, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":133,\"cliente\":\"Francisco Javier Garcia\",\"antes_fecha\":\"2026-04-30\",\"antes_hora\":\"16:45:00\",\"antes_servicio\":\"Arreglo de Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-30\",\"nueva_hora\":\"17:00\",\"nuevo_servicio\":\"Arreglo de Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.229', '2026-04-27 20:28:35'),
(220, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 20:31:18'),
(221, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":121,\"cliente\":\"Carlos Parreño\",\"antes_fecha\":\"2026-04-29\",\"antes_hora\":\"18:15:00\",\"antes_servicio\":\"Corte + Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-28\",\"nueva_hora\":\"19:45\",\"nuevo_servicio\":\"Corte + Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.229', '2026-04-27 20:33:05'),
(222, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 20:35:35'),
(223, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-27 20:37:25'),
(224, 106, 'LOGIN', 'auth.php', '{\"email\":\"ivanmafutbol2012@gmail.com\",\"usuario\":\"ivanmafutbol2012\",\"rol\":\"usuario\"}', 0, '47.63.45.117', '2026-04-27 22:39:09'),
(225, 106, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":134,\"cliente_nombre\":\"Ivan Macías Alonso \",\"servicio\":\"Corte\",\"fecha\":\"2026-04-28\",\"hora\":\"17:00:00\",\"google_event_id\":\"3hvkgstqge1971843f2itg7fo8\",\"google_borrado\":true}', 0, '47.63.45.117', '2026-04-27 22:39:23'),
(226, 106, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"136\",\"cliente_nombre\":\"Ivan Macías Alonso \",\"cliente_email\":\"ivanmafutbol2012@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-28\",\"hora\":\"18:00:00\",\"duracion_min\":30,\"google_event_id\":\"qbc2crphvqni9l7d4b32mlbeb0\"}', 1, '47.63.45.117', '2026-04-27 22:40:55'),
(227, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-27 23:33:15'),
(228, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"110\",\"nombre_cliente\":\"Sergio Fernánde\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@sergio.fernánde\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.253', '2026-04-27 23:33:47'),
(229, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-04-27 23:37:54'),
(230, 111, 'REGISTRO', 'auth.php', '{\"email\":\"sergiofdezsj2001@gmail.com\",\"nombre\":\"Sergio Fdez\",\"telefono\":\"627710725\",\"email_enviado\":\"sí\"}', 1, '2.140.192.48', '2026-04-28 06:56:47'),
(231, 111, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"2.140.192.48\"}', 0, '2.140.192.48', '2026-04-28 06:56:59'),
(232, 111, 'LOGIN', 'auth.php', '{\"email\":\"sergiofdezsj2001@gmail.com\",\"usuario\":\"sergiofdezsj2001\",\"rol\":\"usuario\"}', 0, '2.140.192.48', '2026-04-28 06:57:12'),
(233, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-28 10:51:05'),
(234, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javimerida497@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '178.139.170.64', '2026-04-28 12:03:49'),
(235, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '46.6.165.96', '2026-04-28 12:40:05'),
(236, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-28 12:47:47'),
(237, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"112\",\"nombre_cliente\":\"lobera\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@lobera\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.227.229', '2026-04-28 12:48:03'),
(238, 113, 'REGISTRO', 'auth.php', '{\"email\":\"jorgelf10@icloud.com\",\"nombre\":\"Jorge Lobera Fernandez\",\"telefono\":\"608224708\",\"email_enviado\":\"sí\"}', 1, '31.4.192.93', '2026-04-28 12:52:58'),
(239, 113, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"jorgelf10@icloud.com\",\"motivo\":\"Cuenta no activada\"}', 0, '31.4.192.93', '2026-04-28 12:53:23'),
(240, 113, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"104.28.88.142\"}', 0, '104.28.88.142', '2026-04-28 12:54:52'),
(241, 113, 'LOGIN', 'auth.php', '{\"email\":\"jorgelf10@icloud.com\",\"usuario\":\"jorgelf10\",\"rol\":\"usuario\"}', 0, '104.28.88.142', '2026-04-28 12:55:09'),
(242, 113, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"138\",\"cliente_nombre\":\"Jorge Lobera Fernandez\",\"cliente_email\":\"jorgelf10@icloud.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-06\",\"hora\":\"18:00:00\",\"duracion_min\":45,\"google_event_id\":\"3incm3ttqr9uff4l6b7sqjnq7o\"}', 1, '104.28.88.142', '2026-04-28 12:55:27'),
(243, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ricardo.delacasalimon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '31.4.219.62', '2026-04-28 13:00:15'),
(244, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ricardo.delacasalimon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '31.4.219.62', '2026-04-28 13:00:24'),
(245, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ricardo.delacasalimon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '31.4.219.62', '2026-04-28 13:00:25'),
(246, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ricardo.delacasalimon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '31.4.219.62', '2026-04-28 13:00:49'),
(247, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-28 13:05:36');
INSERT INTO `logs_sistema` (`id`, `usuario_id`, `accion`, `archivo`, `detalle`, `email_enviado`, `ip_address`, `fecha_registro`) VALUES
(248, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"114\",\"nombre_cliente\":\"primo jesus\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@primo.jesus\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.229', '2026-04-28 13:05:52'),
(249, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"115\",\"nombre_cliente\":\"javi amigode queso\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@javi.amigode.queso\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.229', '2026-04-28 13:10:27'),
(250, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-28 14:06:24'),
(251, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"116\",\"nombre_cliente\":\"Ricardo castilla\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@ricardo.castilla\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.229', '2026-04-28 14:06:39'),
(252, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-28 15:09:37'),
(253, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"117\",\"nombre_cliente\":\"Agustín Perejon\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@agustín.perejon\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.253', '2026-04-28 15:10:07'),
(254, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-28 15:13:06'),
(255, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":141,\"cliente\":\"Ricardo castilla\",\"antes_fecha\":\"2026-04-30\",\"antes_hora\":\"12:45:00\",\"antes_servicio\":\"Arreglo de Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-30\",\"nueva_hora\":\"14:00\",\"nuevo_servicio\":\"Arreglo de Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-04-28 15:13:22'),
(256, 118, 'REGISTRO', 'auth.php', '{\"email\":\"pepecapmany9@gmail.com\",\"nombre\":\"Pepe Capmany mayorga\",\"telefono\":\"645192579\",\"email_enviado\":\"sí\"}', 1, '90.165.36.58', '2026-04-28 15:54:19'),
(257, 118, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"pepecapmany9@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '90.165.36.58', '2026-04-28 15:54:33'),
(258, 118, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"90.165.36.58\"}', 0, '90.165.36.58', '2026-04-28 15:54:43'),
(259, 118, 'LOGIN', 'auth.php', '{\"email\":\"pepecapmany9@gmail.com\",\"usuario\":\"pepecapmany9\",\"rol\":\"usuario\"}', 0, '90.165.36.58', '2026-04-28 15:54:54'),
(260, 118, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"143\",\"cliente_nombre\":\"Pepe Capmany mayorga\",\"cliente_email\":\"pepecapmany9@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-28\",\"hora\":\"16:30:00\",\"duracion_min\":30,\"google_event_id\":\"r2hqbao9pm8v9halkoq7l0v1uc\"}', 1, '90.165.36.58', '2026-04-28 15:55:43'),
(261, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-28 18:51:05'),
(262, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":143,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Pepe Capmany mayorga\",\"cliente_email\":\"pepecapmany9@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-28\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-28 18:51:17'),
(263, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":136,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Ivan Macías Alonso \",\"cliente_email\":\"ivanmafutbol2012@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-28\",\"hora\":\"18:00:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-28 18:51:23'),
(264, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":142,\"cliente\":\"Agustín Perejon \",\"antes_fecha\":\"2026-04-29\",\"antes_hora\":\"19:45:00\",\"antes_servicio\":\"Corte + Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-30\",\"nueva_hora\":\"15:45\",\"nuevo_servicio\":\"Corte + Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.229', '2026-04-28 18:55:59'),
(265, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"119\",\"nombre_cliente\":\"jose antonio\",\"telefono\":\"663318155\",\"correo_usado\":\"sinemail@jose.antonio\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.229', '2026-04-28 19:34:25'),
(266, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.229', '2026-04-28 21:23:49'),
(267, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"120\",\"nombre_cliente\":\"fernando carranco\",\"telefono\":\"647252496\",\"correo_usado\":\"sinemail@fernando.carranco\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.229', '2026-04-28 21:24:38'),
(268, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"121\",\"nombre_cliente\":\"miguel\",\"telefono\":\"660625240\",\"correo_usado\":\"sinemail@miguel\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.227.229', '2026-04-28 21:25:43'),
(269, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":121,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Carlos Parreño\",\"cliente_email\":\"carlosparrenoferrete@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-28\",\"hora\":\"19:45:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-28 21:26:41'),
(270, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":144,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Jose Antonio Tristancho Castillo \",\"cliente_email\":\"joseantoniotriscas@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-28\",\"hora\":\"21:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.229', '2026-04-28 21:26:46'),
(271, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-28 22:32:05'),
(272, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:33:58'),
(273, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:08'),
(274, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:10'),
(275, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:12'),
(276, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:19'),
(277, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:20'),
(278, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:27'),
(279, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javisanchezmoreno@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:28'),
(280, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:58'),
(281, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:34:59'),
(282, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:35:13'),
(283, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:35:50'),
(284, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:35:51'),
(285, 122, 'REGISTRO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"nombre\":\"Francisco Javier Sanchez Moreno\",\"telefono\":\"622678812\",\"email_enviado\":\"sí\"}', 1, '77.230.18.8', '2026-04-28 22:37:26'),
(286, 122, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '77.230.18.8', '2026-04-28 22:37:37'),
(287, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:37:47'),
(288, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:37:53'),
(289, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javielpro2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:38:11'),
(290, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:38:37'),
(291, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '77.230.18.8', '2026-04-28 22:38:38'),
(292, 123, 'REGISTRO', 'auth.php', '{\"email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"nombre\":\"Francisco Javier\",\"telefono\":\"622678812\",\"email_enviado\":\"sí\"}', 1, '77.230.18.8', '2026-04-28 22:39:18'),
(293, 123, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"142.250.32.9\"}', 0, '142.250.32.9', '2026-04-28 22:39:39'),
(294, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"608ffbb5...\"}', 0, '77.230.18.8', '2026-04-28 22:39:39'),
(295, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"608ffbb5...\"}', 0, '74.125.210.173', '2026-04-28 22:39:39'),
(296, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"608ffbb5...\"}', 0, '192.178.15.9', '2026-04-28 22:39:39'),
(297, 123, 'LOGIN', 'auth.php', '{\"email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"usuario\":\"franciscojaviersanchezmoreno\",\"rol\":\"usuario\"}', 0, '77.230.18.8', '2026-04-28 22:40:35'),
(298, 123, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"148\",\"cliente_nombre\":\"Francisco Javier\",\"cliente_email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-04-29\",\"hora\":\"20:30:00\",\"duracion_min\":30,\"google_event_id\":\"94e22khnb53npr3rla4gutslh0\"}', 1, '77.230.18.8', '2026-04-28 22:41:38'),
(299, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.67.30', '2026-04-28 22:56:19'),
(300, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.67.30', '2026-04-28 22:56:32'),
(301, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.67.30', '2026-04-28 22:56:33'),
(302, 124, 'REGISTRO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"nombre\":\"Marcos pedrosa garcia\",\"telefono\":\"632108753\",\"email_enviado\":\"sí\"}', 1, '95.18.67.30', '2026-04-28 22:57:14'),
(303, 124, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"motivo\":\"Cuenta no activada\"}', 0, '95.18.67.30', '2026-04-28 22:57:38'),
(304, 124, 'REGISTRO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"nombre\":\"Marcos pedrosa garcia\",\"telefono\":\"632108753\",\"email_enviado\":\"sí\"}', 1, '95.18.67.30', '2026-04-28 22:58:33'),
(305, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"7bc8ab04...\"}', 0, '95.18.67.30', '2026-04-28 22:58:51'),
(306, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"5MD1ke02...\"}', 0, '212.89.24.6', '2026-04-28 22:58:56'),
(307, 124, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"motivo\":\"Cuenta no activada\"}', 0, '95.18.67.30', '2026-04-28 22:59:05'),
(308, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"7bc8ab04...\"}', 0, '95.18.67.30', '2026-04-28 23:01:10'),
(309, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"7bc8ab04...\"}', 0, '95.18.67.30', '2026-04-28 23:01:19'),
(310, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.67.30', '2026-04-28 23:02:01'),
(311, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.67.30', '2026-04-28 23:02:21'),
(312, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '46.6.181.83', '2026-04-28 23:03:29'),
(313, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"samuelaragon52@icloud.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.180.145', '2026-04-28 23:05:58'),
(314, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"samuelaragonponce@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.180.145', '2026-04-28 23:06:15'),
(315, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"samuelaragonponce@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.180.145', '2026-04-28 23:06:16'),
(316, 125, 'REGISTRO', 'auth.php', '{\"email\":\"samuelaragonponce@gmail.com\",\"nombre\":\"Samuel Aragon ponce \",\"telefono\":\"600480255\",\"email_enviado\":\"sí\"}', 1, '46.6.180.145', '2026-04-28 23:07:11'),
(317, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"samuelaragonponce@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.180.145', '2026-04-28 23:08:09'),
(318, 125, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"46.6.180.145\"}', 0, '46.6.180.145', '2026-04-28 23:09:13'),
(319, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"samuelaragonponce@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.180.145', '2026-04-28 23:09:37'),
(320, 125, 'LOGIN', 'auth.php', '{\"email\":\"samuelaragonponce@gmail.com\",\"usuario\":\"samuelaragonponce\",\"rol\":\"usuario\"}', 0, '46.6.180.145', '2026-04-28 23:09:44'),
(321, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-29 10:46:22'),
(322, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":139,\"cliente\":\"primo jesus\",\"antes_fecha\":\"2026-04-29\",\"antes_hora\":\"11:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-29\",\"nueva_hora\":\"12:15\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-04-29 10:46:46'),
(323, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"7bc8ab04...\"}', 0, '95.18.67.30', '2026-04-29 11:02:31'),
(324, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-29 11:08:00'),
(325, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":146,\"cliente\":\"fernando carranco\",\"antes_fecha\":\"2026-04-29\",\"antes_hora\":\"12:00:00\",\"antes_servicio\":\"Arreglo de Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-29\",\"nueva_hora\":\"17:45\",\"nuevo_servicio\":\"Arreglo de Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-04-29 11:09:24'),
(326, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":146,\"cliente\":\"fernando carranco\",\"antes_fecha\":\"2026-04-29\",\"antes_hora\":\"17:45:00\",\"antes_servicio\":\"Arreglo de Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-29\",\"nueva_hora\":\"18:45\",\"nuevo_servicio\":\"Arreglo de Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-04-29 11:09:39'),
(327, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":146,\"cliente\":\"fernando carranco\",\"antes_fecha\":\"2026-04-29\",\"antes_hora\":\"18:45:00\",\"antes_servicio\":\"Arreglo de Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-29\",\"nueva_hora\":\"18:30\",\"nuevo_servicio\":\"Arreglo de Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-04-29 11:09:53'),
(328, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-29 11:54:37'),
(329, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manuelhomeramos@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '87.218.208.95', '2026-04-29 14:04:08'),
(330, 126, 'REGISTRO', 'auth.php', '{\"email\":\"manuelhomeramos@gmail.com\",\"nombre\":\"Manuel Suárez Reina\",\"telefono\":\"633402208\",\"email_enviado\":\"sí\"}', 1, '87.218.208.95', '2026-04-29 14:05:06'),
(331, 126, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manuelhomeramos@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '87.218.208.95', '2026-04-29 14:05:19'),
(332, 126, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manuelhomeramos@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '87.218.208.95', '2026-04-29 14:05:26'),
(333, 126, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"87.218.208.95\"}', 0, '87.218.208.95', '2026-04-29 14:05:48'),
(334, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"912e2e1e...\"}', 0, '142.250.32.9', '2026-04-29 14:05:50'),
(335, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"912e2e1e...\"}', 0, '142.250.32.9', '2026-04-29 14:05:50'),
(336, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"912e2e1e...\"}', 0, '74.125.210.172', '2026-04-29 14:05:51'),
(337, 126, 'LOGIN', 'auth.php', '{\"email\":\"manuelhomeramos@gmail.com\",\"usuario\":\"manuelhomeramos\",\"rol\":\"usuario\"}', 0, '87.218.208.95', '2026-04-29 14:06:06'),
(338, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-29 14:20:54'),
(339, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-04-29 14:21:00'),
(340, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ortizgalan2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.163.233.43', '2026-04-29 15:55:25'),
(341, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ortizgalan2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.163.233.43', '2026-04-29 15:55:36'),
(342, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ortizgalan2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.163.233.43', '2026-04-29 15:55:38'),
(343, 127, 'REGISTRO', 'auth.php', '{\"email\":\"ortizgalan2008@gmail.com\",\"nombre\":\"Aaron Ortiz\",\"telefono\":\"608292684\",\"email_enviado\":\"sí\"}', 1, '90.163.233.43', '2026-04-29 15:56:25'),
(344, 127, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ortizgalan2008@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '90.163.233.43', '2026-04-29 15:56:50'),
(345, 127, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"90.163.233.43\"}', 0, '90.163.233.43', '2026-04-29 15:56:59'),
(346, 127, 'LOGIN', 'auth.php', '{\"email\":\"ortizgalan2008@gmail.com\",\"usuario\":\"ortizgalan2008\",\"rol\":\"usuario\"}', 0, '90.163.233.43', '2026-04-29 15:59:03'),
(347, 127, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"151\",\"cliente_nombre\":\"Aaron Ortiz\",\"cliente_email\":\"ortizgalan2008@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"18:30:00\",\"duracion_min\":30,\"google_event_id\":\"gio0v3br7fgvifhs7hg27p37sk\"}', 1, '90.163.233.43', '2026-04-29 16:04:39'),
(348, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-29 16:31:17'),
(349, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":139,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"primo jesus\",\"cliente_email\":\"sinemail@primo.jesus\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-29\",\"hora\":\"12:15:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-29 16:32:16'),
(350, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-29 18:52:25'),
(351, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":119,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Marco lobera \",\"cliente_email\":\"fernandezlobera10@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-29\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-29 18:54:49'),
(352, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":120,\"cliente\":\"Marco lobera \",\"antes_fecha\":\"2026-04-29\",\"antes_hora\":\"17:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-04-29\",\"nueva_hora\":\"17:00\",\"nuevo_servicio\":\"Corte + Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-04-29 18:54:57'),
(353, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":120,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Marco lobera \",\"cliente_email\":\"fernandezlobera10@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-29\",\"hora\":\"17:00:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-29 18:55:01'),
(354, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":147,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"miguel \",\"cliente_email\":\"sinemail@miguel\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-29\",\"hora\":\"18:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-29 18:55:07'),
(355, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":146,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"fernando carranco\",\"cliente_email\":\"sinemail@fernando.carranco\",\"servicio\":\"Arreglo de Barba\",\"fecha\":\"2026-04-29\",\"hora\":\"18:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-29 18:55:18'),
(356, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-29 20:15:39'),
(357, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":145,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"NU jose antonio \",\"cliente_email\":\"sinemail@jose.antonio\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-29\",\"hora\":\"19:30:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-29 20:15:47'),
(358, 128, 'REGISTRO', 'auth.php', '{\"email\":\"mateo_1905@hotmail.es\",\"nombre\":\"Mateo Suarez\",\"telefono\":\"664708333\",\"email_enviado\":\"sí\"}', 1, '83.47.180.92', '2026-04-30 02:11:17'),
(359, 128, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"mateo_1905@hotmail.es\",\"motivo\":\"Cuenta no activada\"}', 0, '83.47.180.92', '2026-04-30 02:11:28'),
(360, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"mateo_1905@hotmail.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.180.92', '2026-04-30 02:11:32'),
(361, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"mateo_1905@hotmail.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.180.92', '2026-04-30 02:11:42'),
(362, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-04-30 08:27:30'),
(363, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"129\",\"nombre_cliente\":\"Onio\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@onio\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.116.116.101', '2026-04-30 08:27:41'),
(364, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-30 10:08:06'),
(365, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"130\",\"nombre_cliente\":\"paco\",\"telefono\":\"66891806\",\"correo_usado\":\"sinemail@paco\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.227.249', '2026-04-30 10:08:40'),
(366, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":148,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Francisco Javier\",\"cliente_email\":\"franciscojaviersanchezmoreno@iesaliscar.es\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-29\",\"hora\":\"20:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 10:11:41'),
(367, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-30 11:26:50'),
(368, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":158,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"paco\",\"cliente_email\":\"sinemail@paco\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-30\",\"hora\":\"10:30:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 11:27:01'),
(369, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.124.24', '2026-04-30 11:31:47'),
(370, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.124.24', '2026-04-30 11:34:17'),
(371, 131, 'REGISTRO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"nombre\":\"alfonso font \",\"telefono\":\"656825808\",\"email_enviado\":\"sí\"}', 1, '79.116.124.24', '2026-04-30 11:35:10'),
(372, 131, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '79.116.124.24', '2026-04-30 11:35:24'),
(373, 131, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '79.116.124.24', '2026-04-30 11:35:35'),
(374, 131, 'REGISTRO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"nombre\":\"alfonso font\",\"telefono\":\"656825808\",\"email_enviado\":\"sí\"}', 1, '79.116.124.24', '2026-04-30 11:36:13'),
(375, 131, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '79.116.124.24', '2026-04-30 11:37:11'),
(376, 131, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alfonsofont2008@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '79.116.124.24', '2026-04-30 11:38:22'),
(377, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":149,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Marcos pedrosa garcia\",\"cliente_email\":\"marcospedrosagarcia@iesaliscar.es\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"11:30:00\",\"metodo_pago\":null,\"motivo\":\".\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-04-30 11:56:14'),
(378, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-30 12:46:11'),
(379, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":157,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Onio\",\"cliente_email\":\"sinemail@onio\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-30\",\"hora\":\"12:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 12:46:18'),
(380, 132, 'REGISTRO', 'auth.php', '{\"email\":\"jdominguezbegines@gmail.com\",\"nombre\":\"jose dominguez\",\"telefono\":\"610085822\",\"email_enviado\":\"sí\"}', 1, '79.117.64.239', '2026-04-30 12:53:04'),
(381, 132, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"79.117.64.239\"}', 0, '79.117.64.239', '2026-04-30 12:53:22'),
(382, 132, 'LOGIN', 'auth.php', '{\"email\":\"jdominguezbegines@gmail.com\",\"usuario\":\"jdominguezbegines\",\"rol\":\"usuario\"}', 0, '79.117.64.239', '2026-04-30 12:54:03'),
(383, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"pedrocalero080@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.106.247', '2026-04-30 13:39:22'),
(384, 133, 'REGISTRO', 'auth.php', '{\"email\":\"pedrocalero080@gmail.com\",\"nombre\":\"Pedro Calero\",\"telefono\":\"635843520\",\"email_enviado\":\"sí\"}', 1, '79.117.106.247', '2026-04-30 13:40:32'),
(385, 133, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"79.117.106.247\"}', 0, '79.117.106.247', '2026-04-30 13:40:47'),
(386, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"r83N2002...\"}', 0, '212.142.160.100', '2026-04-30 13:40:50'),
(387, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"pedrocalero080@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.106.247', '2026-04-30 13:40:56'),
(388, 133, 'LOGIN', 'auth.php', '{\"email\":\"pedrocalero080@gmail.com\",\"usuario\":\"pedrocalero080\",\"rol\":\"usuario\"}', 0, '79.117.106.247', '2026-04-30 13:41:08'),
(389, 133, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"161\",\"cliente_nombre\":\"Pedro Calero\",\"cliente_email\":\"pedrocalero080@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"20:00:00\",\"duracion_min\":30,\"google_event_id\":\"08htb098q12f2m4heqemu4ocpo\"}', 1, '79.117.106.247', '2026-04-30 13:43:52'),
(390, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-30 14:42:49'),
(391, 134, 'REGISTRO', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"nombre\":\"José Luis Cuevas Romero\",\"telefono\":\"635082543\",\"email_enviado\":\"sí\"}', 1, '79.117.100.88', '2026-04-30 14:53:31'),
(392, 134, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"79.117.100.88\"}', 0, '79.117.100.88', '2026-04-30 14:55:06'),
(393, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.100.88', '2026-04-30 14:55:35'),
(394, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.100.88', '2026-04-30 14:55:54'),
(395, 134, 'LOGIN', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"usuario\":\"jlcuevas96\",\"rol\":\"usuario\"}', 0, '79.117.100.88', '2026-04-30 14:55:59'),
(396, 133, 'LOGIN', 'auth.php', '{\"email\":\"pedrocalero080@gmail.com\",\"usuario\":\"pedrocalero080\",\"rol\":\"usuario\"}', 0, '79.117.227.236', '2026-04-30 15:03:38'),
(397, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-30 15:44:07'),
(398, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":125,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Alejandro perejon torres\",\"cliente_email\":\"alex.perejon52@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"13:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 15:44:30'),
(399, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":131,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Miguel Estévez galan\",\"cliente_email\":\"miguelestevez039@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"13:30:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 15:44:35'),
(400, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":141,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Ricardo castilla\",\"cliente_email\":\"ricardo.delacasalimon@gmail.com\",\"servicio\":\"Arreglo de Barba\",\"fecha\":\"2026-04-30\",\"hora\":\"14:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 15:44:39'),
(401, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":160,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Mateo Suarez\",\"cliente_email\":\"mateo_1905@hotmail.es\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"14:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 15:44:46'),
(402, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":142,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Agustín Perejon \",\"cliente_email\":\"sinemail@agustín.perejon\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-30\",\"hora\":\"15:45:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 15:44:55'),
(403, 104, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"163\",\"cliente_nombre\":\"Álvaro caro pineda\",\"cliente_email\":\"alvarocaro93@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-14\",\"hora\":\"18:00:00\",\"duracion_min\":45,\"google_event_id\":\"vdg9cvg1epgsbs90c2g95moiho\"}', 1, '46.6.229.71', '2026-04-30 17:30:57'),
(404, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-30 17:33:16'),
(405, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"scastillolikon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.65.214', '2026-04-30 21:50:21'),
(406, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"scastillolikon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.65.214', '2026-04-30 21:50:24'),
(407, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"scastillolikon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.65.214', '2026-04-30 21:50:32'),
(408, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"scastillolikon@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.65.214', '2026-04-30 21:50:46'),
(409, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-04-30 21:55:12'),
(410, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":124,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Javier barba naranjo\",\"cliente_email\":\"javibetico2004@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-30\",\"hora\":\"18:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:57:44'),
(411, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":123,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Santiago Cabeza Alonso\",\"cliente_email\":\"santiagocabezaalonso@iesaliscar.es\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"18:00:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:57:50'),
(412, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":122,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Queso\",\"cliente_email\":\"sinemail@queso\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-04-30\",\"hora\":\"17:15:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:58:01'),
(413, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":133,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Francisco Javier Garcia\",\"cliente_email\":\"javier6p@gmail.com\",\"servicio\":\"Arreglo de Barba\",\"fecha\":\"2026-04-30\",\"hora\":\"17:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:58:11'),
(414, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":137,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Sergio Fernánde\",\"cliente_email\":\"sinemail@sergio.fernánde\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:58:18'),
(415, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":130,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Adrián Perejón Torres \",\"cliente_email\":\"adrianpere05@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"19:15:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:58:23'),
(416, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":127,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Andrés Zamorano \",\"cliente_email\":\"andreszamoranomartin@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"19:45:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:58:28'),
(417, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":135,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Rocio rosa\",\"cliente_email\":\"rociodelarosacalderon@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-04-30\",\"hora\":\"20:15:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-04-30 21:58:46'),
(418, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"135\",\"nombre_cliente\":\"Santi huevo\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@santi.huevo\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-04-30 21:59:56'),
(419, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-01 09:34:10'),
(420, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-05-01 09:34:14'),
(421, 88, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"165\",\"cliente_nombre\":\"Rad Usuario\",\"cliente_email\":\"hadesinfer@gmail.com\",\"servicio\":\"Arreglo de Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-08-03\",\"hora\":\"10:30:00\",\"duracion_min\":15,\"google_event_id\":\"nri1lbri81srt61g0tfdd40c28\"}', 1, '213.194.150.197', '2026-05-01 09:35:56'),
(422, 88, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":165,\"cliente_nombre\":\"Rad Usuario\",\"servicio\":\"Arreglo de Barba\",\"fecha\":\"2026-08-03\",\"hora\":\"10:30:00\",\"google_event_id\":\"nri1lbri81srt61g0tfdd40c28\",\"google_borrado\":true}', 0, '213.194.150.197', '2026-05-01 09:36:32'),
(423, 136, 'REGISTRO', 'auth.php', '{\"email\":\"alejandroperejonsilva@iesaliscar.es\",\"nombre\":\"Alejandro Perejón Silva\",\"telefono\":\"698965226\",\"email_enviado\":\"sí\"}', 1, '37.29.186.225', '2026-05-01 14:39:44'),
(424, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alejandroperejonsilva@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '37.29.186.225', '2026-05-01 14:40:13'),
(425, 136, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alejandroperejonsilva@iesaliscar.es\",\"motivo\":\"Cuenta no activada\"}', 0, '37.29.186.225', '2026-05-01 14:40:20'),
(426, 137, 'REGISTRO', 'auth.php', '{\"email\":\"alejandroperejonsilva@gmail.com\",\"nombre\":\"Alejandro Perejón Silva\",\"telefono\":\"698965226\",\"email_enviado\":\"sí\"}', 1, '37.26.251.46', '2026-05-01 15:26:06'),
(427, 137, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"alejandroperejonsilva@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '37.26.251.46', '2026-05-01 15:27:52'),
(428, 137, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"37.26.251.46\"}', 0, '37.26.251.46', '2026-05-01 15:28:08'),
(429, 137, 'LOGIN', 'auth.php', '{\"email\":\"alejandroperejonsilva@gmail.com\",\"usuario\":\"alejandroperejonsilva65\",\"rol\":\"usuario\"}', 0, '37.26.251.46', '2026-05-01 15:28:23'),
(430, 137, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"166\",\"cliente_nombre\":\"Alejandro Perejón Silva\",\"cliente_email\":\"alejandroperejonsilva@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-04\",\"hora\":\"18:15:00\",\"duracion_min\":30,\"google_event_id\":\"p56pjskcvb37fitsn587t9rna0\"}', 1, '37.26.251.46', '2026-05-01 15:30:55'),
(431, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-01 15:31:03'),
(432, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"138\",\"nombre_cliente\":\"Gavi sexy\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@gavi.sexy\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.116.116.101', '2026-05-01 15:37:03'),
(433, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"139\",\"nombre_cliente\":\"Esnaider\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@esnaider\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.116.116.101', '2026-05-01 15:38:25'),
(434, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"sonia.ca1976@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.167.167.155', '2026-05-02 10:38:46'),
(435, 140, 'REGISTRO', 'auth.php', '{\"email\":\"sonia.ca1976@gmail.com\",\"nombre\":\"Sonia Castro Gil \",\"telefono\":\"625239280\",\"email_enviado\":\"sí\"}', 1, '90.167.167.155', '2026-05-02 10:40:19'),
(436, 140, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"sonia.ca1976@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '90.167.167.155', '2026-05-02 10:40:54'),
(437, 140, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"sonia.ca1976@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '90.167.167.155', '2026-05-02 10:40:59'),
(438, 140, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"sonia.ca1976@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '90.167.167.155', '2026-05-02 10:41:12'),
(439, 140, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"90.167.167.155\"}', 0, '90.167.167.155', '2026-05-02 10:41:49'),
(440, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"sonia.ca1976@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.167.167.155', '2026-05-02 10:42:20'),
(441, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"sonia.ca1976@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '90.167.167.155', '2026-05-02 10:42:21'),
(442, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-02 11:16:33'),
(443, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"f7b52231...\"}', 0, '95.18.50.60', '2026-05-02 11:39:38'),
(444, 95, 'LOGIN', 'auth.php', '{\"email\":\"aarongarfillol@gmail.com\",\"usuario\":\"aarongarfillol\",\"rol\":\"usuario\"}', 0, '46.6.249.34', '2026-05-02 14:19:09'),
(445, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '47.61.114.153', '2026-05-02 14:37:11'),
(446, 95, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"170\",\"cliente_nombre\":\"Aaron Garcia Fillol\",\"cliente_email\":\"aarongarfillol@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-05\",\"hora\":\"20:00:00\",\"duracion_min\":30,\"google_event_id\":\"s9gpk38o9n3h1a5vskqchka4u0\"}', 1, '46.6.249.34', '2026-05-02 14:38:16'),
(447, 141, 'REGISTRO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"nombre\":\"Mauro Colchero Álvarez\",\"telefono\":\"644975355\",\"email_enviado\":\"sí\"}', 1, '47.61.114.153', '2026-05-02 14:38:27'),
(448, 141, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '47.61.114.153', '2026-05-02 14:38:35'),
(449, 141, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '47.61.114.153', '2026-05-02 14:38:41'),
(450, 141, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '47.61.114.153', '2026-05-02 14:38:49'),
(451, 141, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '47.61.114.153', '2026-05-02 14:39:00'),
(452, 141, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '47.61.114.153', '2026-05-02 14:39:42'),
(453, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-02 14:39:43'),
(454, 141, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '47.61.114.153', '2026-05-02 14:39:44'),
(455, 141, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"47.61.114.153\"}', 0, '47.61.114.153', '2026-05-02 14:40:17'),
(456, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"9cbbacb2...\"}', 0, '142.250.32.9', '2026-05-02 14:40:18'),
(457, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"9cbbacb2...\"}', 0, '142.250.32.7', '2026-05-02 14:40:19'),
(458, NULL, 'ACTIVACION_FALLIDA', 'activar.php', '{\"motivo\":\"Token inválido o expirado\",\"token\":\"9cbbacb2...\"}', 0, '74.125.210.171', '2026-05-02 14:40:19'),
(459, 141, 'LOGIN', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"usuario\":\"maurocolchero11\",\"rol\":\"usuario\"}', 0, '47.61.114.153', '2026-05-02 14:40:30'),
(460, 142, 'REGISTRO', 'auth.php', '{\"email\":\"raulverat@gmail.com\",\"nombre\":\"Raúl Vera\",\"telefono\":\"644616842\",\"email_enviado\":\"sí\"}', 1, '90.167.51.250', '2026-05-02 14:41:48'),
(461, 142, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"raulverat@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '90.167.51.250', '2026-05-02 14:42:12'),
(462, 142, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"90.167.51.250\"}', 0, '90.167.51.250', '2026-05-02 14:42:26'),
(463, 142, 'LOGIN', 'auth.php', '{\"email\":\"raulverat@gmail.com\",\"usuario\":\"raulverat\",\"rol\":\"usuario\"}', 0, '90.167.51.250', '2026-05-02 14:42:43'),
(464, 142, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"171\",\"cliente_nombre\":\"Raúl Vera\",\"cliente_email\":\"raulverat@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-05\",\"hora\":\"20:30:00\",\"duracion_min\":30,\"google_event_id\":\"gtap73ekr0gtk0fqabk5de17m4\"}', 1, '90.167.51.250', '2026-05-02 14:43:54'),
(465, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '47.61.114.153', '2026-05-02 14:48:05'),
(466, 141, 'LOGIN', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"usuario\":\"maurocolchero11\",\"rol\":\"usuario\"}', 0, '47.61.114.153', '2026-05-02 14:48:10'),
(467, 141, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"172\",\"cliente_nombre\":\"Mauro Colchero Álvarez\",\"cliente_email\":\"maurocolchero11@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"13:00:00\",\"duracion_min\":45,\"google_event_id\":\"qqeuamebps7rlg7jhd3t6rtigc\"}', 1, '47.61.114.153', '2026-05-02 14:51:52'),
(468, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-02 16:22:32'),
(469, 143, 'REGISTRO', 'auth.php', '{\"email\":\"sarvita2003@gmail.com\",\"nombre\":\"Salvador Morales Álvarez\",\"telefono\":\"640053921\",\"email_enviado\":\"sí\"}', 1, '176.87.102.255', '2026-05-02 16:54:41'),
(470, 143, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"sarvita2003@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '176.87.102.255', '2026-05-02 16:56:51'),
(471, 144, 'REGISTRO', 'auth.php', '{\"email\":\"davidnb8@gmail.com\",\"nombre\":\"David Navarro De Baldomero\",\"telefono\":\"621214746\",\"email_enviado\":\"sí\"}', 1, '45.13.202.9', '2026-05-02 19:29:34'),
(472, 144, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"davidnb8@gmail.com\",\"motivo\":\"Cuenta no activada\"}', 0, '45.13.202.9', '2026-05-02 19:29:43');
INSERT INTO `logs_sistema` (`id`, `usuario_id`, `accion`, `archivo`, `detalle`, `email_enviado`, `ip_address`, `fecha_registro`) VALUES
(473, 144, 'ACTIVACION_CUENTA', 'activar.php', '{\"motivo\":\"Cuenta activada mediante enlace de correo\",\"ip\":\"45.13.202.9\"}', 0, '45.13.202.9', '2026-05-02 19:32:48'),
(474, 144, 'LOGIN', 'auth.php', '{\"email\":\"davidnb8@gmail.com\",\"usuario\":\"davidnb8\",\"rol\":\"usuario\"}', 0, '45.13.202.9', '2026-05-02 19:32:57'),
(475, 144, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"173\",\"cliente_nombre\":\"David Navarro De Baldomero\",\"cliente_email\":\"davidnb8@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"16:30:00\",\"duracion_min\":30,\"google_event_id\":\"usr1e5ihj9us0d7lq5jclr85k0\"}', 1, '45.13.202.9', '2026-05-02 19:41:45'),
(476, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-02 22:58:34'),
(477, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.197', '2026-05-02 23:03:19'),
(478, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":175,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-11\",\"hora\":\"18:00:00\",\"metodo_pago\":null,\"motivo\":\"A\",\"google_borrado\":\"sí\"}', 0, '79.116.116.101', '2026-05-02 23:04:13'),
(479, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":177,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-11\",\"hora\":\"18:00:00\",\"metodo_pago\":null,\"motivo\":\"1\",\"google_borrado\":\"sí\"}', 0, '79.116.116.101', '2026-05-02 23:07:56'),
(480, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-03 00:42:55'),
(481, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":176,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-11\",\"hora\":\"16:30:00\",\"metodo_pago\":null,\"motivo\":\"S\",\"google_borrado\":\"sí\"}', 0, '79.116.116.101', '2026-05-03 00:43:10'),
(482, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":178,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-11\",\"hora\":\"18:00:00\",\"metodo_pago\":null,\"motivo\":\"J\",\"google_borrado\":\"sí\"}', 0, '79.116.116.101', '2026-05-03 00:43:17'),
(483, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":178,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-11\",\"hora\":\"18:00:00\",\"metodo_pago\":null,\"motivo\":\"J\",\"google_borrado\":\"sí\"}', 0, '79.116.116.101', '2026-05-03 00:43:17'),
(484, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":174,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Nuria gil \",\"cliente_email\":\"cuestacng@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-11\",\"hora\":\"18:45:00\",\"metodo_pago\":null,\"motivo\":\"H\",\"google_borrado\":\"sí\"}', 0, '79.116.116.101', '2026-05-03 00:43:22'),
(485, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"memoriasergiogarrido@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.92.155', '2026-05-03 09:35:44'),
(486, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"memoriasergiogarrido@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.92.155', '2026-05-03 09:35:53'),
(487, 145, 'REGISTRO', 'auth.php', '{\"email\":\"memoriasergiogarrido@gmail.com\",\"nombre\":\"Sergio Garrido\",\"telefono\":\"665232787\",\"email_enviado\":\"no\"}', 0, '79.117.92.155', '2026-05-03 09:36:42'),
(488, 145, 'LOGIN', 'auth.php', '{\"email\":\"memoriasergiogarrido@gmail.com\",\"usuario\":\"memoriasergiogarrido\",\"rol\":\"usuario\"}', 0, '79.117.92.155', '2026-05-03 09:39:44'),
(489, 145, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"179\",\"cliente_nombre\":\"Sergio Garrido\",\"cliente_email\":\"memoriasergiogarrido@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"17:15:00\",\"duracion_min\":45,\"google_event_id\":\"s28uk666b7tsh4ne4u418g7p00\"}', 1, '79.117.92.155', '2026-05-03 09:41:30'),
(490, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-03 09:44:04'),
(491, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":155,\"cliente\":\"Javier barba naranjo\",\"antes_fecha\":\"2026-05-07\",\"antes_hora\":\"18:45:00\",\"antes_servicio\":\"Corte + Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-07\",\"nueva_hora\":\"18:00\",\"nuevo_servicio\":\"Corte + Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.116.116.101', '2026-05-03 09:45:42'),
(492, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-03 09:47:25'),
(493, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.116.116.101', '2026-05-03 09:55:20'),
(494, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.197', '2026-05-03 10:01:05'),
(495, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-03 10:04:40'),
(496, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-03 10:04:43'),
(497, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-03 10:04:47'),
(498, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-03 10:04:52'),
(499, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-05-03 10:04:59'),
(500, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.92.177', '2026-05-03 15:38:51'),
(501, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.92.177', '2026-05-03 15:39:14'),
(502, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"146\",\"nombre_cliente\":\"Angel Manuel padre\",\"telefono\":\"645572012\",\"correo_usado\":\"silviaplazamatoso@gmail.com\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.92.177', '2026-05-03 15:40:07'),
(503, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-03 15:41:12'),
(504, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:01'),
(505, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:19'),
(506, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:19'),
(507, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:20'),
(508, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:38'),
(509, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:39'),
(510, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:39'),
(511, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:48:40'),
(512, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:50:10'),
(513, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:50:11'),
(514, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:50:27'),
(515, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"carlospiedrapineda54@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:50:52'),
(516, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"carlospiedrapineda54@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:50:54'),
(517, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"carlospiedrapineda1@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '83.47.177.219', '2026-05-03 15:51:44'),
(518, 147, 'REGISTRO', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"nombre\":\"Carlos Piedra \",\"telefono\":\"622415243\",\"email_enviado\":\"no\"}', 0, '83.47.177.219', '2026-05-03 15:53:33'),
(519, 147, 'LOGIN', 'auth.php', '{\"email\":\"cpiedrapineda24@gmail.com\",\"usuario\":\"cpiedrapineda24\",\"rol\":\"usuario\"}', 0, '83.47.177.219', '2026-05-03 15:54:21'),
(520, 147, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"182\",\"cliente_nombre\":\"Carlos Piedra \",\"cliente_email\":\"cpiedrapineda24@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"18:45:00\",\"duracion_min\":30,\"google_event_id\":\"oa218ivl6gkfld1d5a8fu0dst8\"}', 1, '83.47.177.219', '2026-05-03 15:55:09'),
(521, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-03 16:01:20'),
(522, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-03 16:59:26'),
(523, 148, 'REGISTRO', 'auth.php', '{\"email\":\"carlito88888@gmail.com\",\"nombre\":\"carlos montero ruiz\",\"telefono\":\"674102326\",\"email_enviado\":\"no\"}', 0, '84.78.25.125', '2026-05-03 20:02:12'),
(524, 148, 'LOGIN', 'auth.php', '{\"email\":\"carlito88888@gmail.com\",\"usuario\":\"carlito88888\",\"rol\":\"usuario\"}', 0, '84.78.25.125', '2026-05-03 20:02:23'),
(525, 148, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"184\",\"cliente_nombre\":\"carlos montero ruiz\",\"cliente_email\":\"carlito88888@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-05\",\"hora\":\"11:30:00\",\"duracion_min\":30,\"google_event_id\":\"rmoa5d42cndoob4aiunpavtda4\"}', 1, '84.78.25.125', '2026-05-03 20:03:32'),
(526, 149, 'REGISTRO', 'auth.php', '{\"email\":\"manuvg963@gmail.com\",\"nombre\":\"Manuel Vázquez García \",\"telefono\":\"658181764\",\"email_enviado\":\"no\"}', 0, '31.4.219.144', '2026-05-03 22:31:42'),
(527, 149, 'LOGIN', 'auth.php', '{\"email\":\"manuvg963@gmail.com\",\"usuario\":\"manuvg963\",\"rol\":\"usuario\"}', 0, '31.4.219.144', '2026-05-03 22:31:53'),
(528, 149, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"185\",\"cliente_nombre\":\"Manuel Vázquez García \",\"cliente_email\":\"manuvg963@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-05\",\"hora\":\"16:30:00\",\"duracion_min\":30,\"google_event_id\":\"oce4lj8t0c67ea7o05o39s1914\"}', 1, '31.4.219.144', '2026-05-03 22:32:28'),
(529, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-03 22:38:12'),
(530, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-03 22:38:16'),
(531, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-05-03 22:38:23'),
(532, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-03 22:51:57'),
(533, 43, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"186\",\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"cliente_email\":\"rubeng123455@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-25\",\"hora\":\"18:30:00\",\"duracion_min\":30,\"google_event_id\":\"truki39mv67l4jl33ihe4mmjus\"}', 1, '79.117.227.253', '2026-05-03 22:52:30'),
(534, 43, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"187\",\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"cliente_email\":\"rubeng123455@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-25\",\"hora\":\"16:30:00\",\"duracion_min\":45,\"google_event_id\":\"nukfm3fmct1u6e41eo95qtleqs\"}', 1, '79.117.227.253', '2026-05-03 22:52:55'),
(535, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-03 22:58:58'),
(536, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.197', '2026-05-03 22:59:33'),
(537, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-03 23:11:41'),
(538, 150, 'REGISTRO', 'auth.php', '{\"email\":\"jesuz12p@gmail.com\",\"nombre\":\"Jesús González\",\"telefono\":\"644013171\",\"email_enviado\":\"no\"}', 0, '194.224.249.140', '2026-05-04 08:22:54'),
(539, 150, 'LOGIN', 'auth.php', '{\"email\":\"jesuz12p@gmail.com\",\"usuario\":\"jesuz12p\",\"rol\":\"usuario\"}', 0, '194.224.249.140', '2026-05-04 08:23:26'),
(540, 150, 'LOGIN', 'auth.php', '{\"email\":\"jesuz12p@gmail.com\",\"usuario\":\"jesuz12p\",\"rol\":\"usuario\"}', 0, '90.167.99.163', '2026-05-04 08:50:23'),
(541, 150, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"188\",\"cliente_nombre\":\"Jesús González\",\"cliente_email\":\"jesuz12p@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-05\",\"hora\":\"19:00:00\",\"duracion_min\":30,\"google_event_id\":\"t35bkdodtmjcofhs0adj9h5fr4\"}', 1, '90.167.99.163', '2026-05-04 08:51:22'),
(542, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-04 10:51:00'),
(543, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"151\",\"nombre_cliente\":\"javi chaval de coche\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@javi.chaval.de.coche\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-04 11:04:23'),
(544, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"152\",\"nombre_cliente\":\"marialuisa flama\",\"telefono\":\"652395829\",\"correo_usado\":\"sinemail@marialuisa.flama\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-04 11:07:37'),
(545, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":190,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"marialuisa flama\",\"cliente_email\":\"sinemail@marialuisa.flama\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"12:00:00\",\"metodo_pago\":null,\"motivo\":\"a\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-04 11:55:48'),
(546, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"153\",\"nombre_cliente\":\"fernando\",\"telefono\":\"665862134\",\"correo_usado\":\"sinemail@fernando\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.227.249', '2026-05-04 11:58:53'),
(547, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-04 12:51:53'),
(548, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":168,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Esnaider\",\"cliente_email\":\"sinemail@esnaider\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-04\",\"hora\":\"11:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-04 12:52:13'),
(549, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":164,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Santi huevo\",\"cliente_email\":\"sinemail@santi.huevo\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-04\",\"hora\":\"12:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-04 12:52:17'),
(550, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":189,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"javi chaval de coche\",\"cliente_email\":\"sinemail@javi.chaval.de.coche\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-04\",\"hora\":\"12:45:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-04 13:52:03'),
(551, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":191,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"fernando\",\"cliente_email\":\"sinemail@fernando\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-04\",\"hora\":\"13:15:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-04 13:52:07'),
(552, 154, 'REGISTRO', 'auth.php', '{\"email\":\"gabrielespinosaiglesias@gmail.com\",\"nombre\":\"Gabriel espinosa iglesias\",\"telefono\":\"672663855\",\"email_enviado\":\"no\"}', 0, '81.36.201.167', '2026-05-04 13:56:04'),
(553, 154, 'LOGIN', 'auth.php', '{\"email\":\"gabrielespinosaiglesias@gmail.com\",\"usuario\":\"gabrielespinosaiglesias\",\"rol\":\"usuario\"}', 0, '81.36.201.167', '2026-05-04 13:56:26'),
(554, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-04 13:59:04'),
(555, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":167,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Gavi sexy\",\"cliente_email\":\"sinemail@gavi.sexy\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"11:30:00\",\"metodo_pago\":null,\"motivo\":\"A\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-04 13:59:20'),
(556, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.113', '2026-05-04 14:34:28'),
(557, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.113', '2026-05-04 14:34:30'),
(558, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.113', '2026-05-04 14:34:31'),
(559, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.113', '2026-05-04 14:34:32'),
(560, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.113', '2026-05-04 14:34:32'),
(561, 155, 'REGISTRO', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"nombre\":\"Manuel  nuñez barbecho\",\"telefono\":\"624187830\",\"email_enviado\":\"no\"}', 0, '79.116.131.113', '2026-05-04 14:35:29'),
(562, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"nunezbarbechom@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.113', '2026-05-04 14:35:43'),
(563, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"nunezbarbechom@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.113', '2026-05-04 14:35:44'),
(564, 155, 'LOGIN', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"usuario\":\"nunezbarbechomanuel\",\"rol\":\"usuario\"}', 0, '79.116.131.113', '2026-05-04 14:35:58'),
(565, 155, 'LOGIN', 'auth.php', '{\"email\":\"nunezbarbechomanuel@gmail.com\",\"usuario\":\"nunezbarbechomanuel\",\"rol\":\"usuario\"}', 0, '79.116.131.113', '2026-05-04 14:37:20'),
(566, 155, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"193\",\"cliente_nombre\":\"Manuel  nuñez barbecho\",\"cliente_email\":\"nunezbarbechomanuel@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"19:30:00\",\"duracion_min\":30,\"google_event_id\":\"5e7643mi756tkfg9o0pu949vd4\"}', 1, '79.116.131.113', '2026-05-04 14:38:09'),
(567, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-04 14:48:56'),
(568, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"156\",\"nombre_cliente\":\"Adrián umbrete\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@adrián.umbrete\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.253', '2026-05-04 14:49:26'),
(569, 56, 'LOGIN', 'auth.php', '{\"email\":\"Jperezfernandez981@gmail.com\",\"usuario\":\"jperezfernandez981\",\"rol\":\"usuario\"}', 0, '31.4.220.223', '2026-05-04 15:36:18'),
(570, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-04 17:32:31'),
(571, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"157\",\"nombre_cliente\":\"jose londra\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@jose.londra\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-04 17:33:31'),
(572, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"158\",\"nombre_cliente\":\"victor gaitan\",\"telefono\":\"650549811\",\"correo_usado\":\"victormanuelgaitan@gmail.com\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-04 17:35:34'),
(573, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":150,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Manuel Suárez Reina\",\"cliente_email\":\"manuelhomeramos@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-04\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-04 17:49:29'),
(574, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-04 20:09:57'),
(575, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":166,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Alejandro Perejón Silva\",\"cliente_email\":\"alejandroperejonsilva@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-04\",\"hora\":\"18:15:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-04 20:10:15'),
(576, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":126,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Joaquin Perez Fernandez \",\"cliente_email\":\"Jperezfernandez981@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-04\",\"hora\":\"19:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-04 20:10:20'),
(577, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"isaac_acevedo06@yahoo.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.107.254', '2026-05-04 20:16:10'),
(578, 61, 'LOGIN', 'auth.php', '{\"email\":\"isaac_acevedo06@yahoo.com\",\"usuario\":\"isaac_acevedo06\",\"rol\":\"usuario\"}', 0, '79.117.107.254', '2026-05-04 20:16:14'),
(579, 61, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"197\",\"cliente_nombre\":\"Isaac Acevedo \",\"cliente_email\":\"isaac_acevedo06@yahoo.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"19:45:00\",\"duracion_min\":30,\"google_event_id\":\"kitujvijsj54r8v3rgft39t860\"}', 1, '79.117.107.254', '2026-05-04 20:16:39'),
(580, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"prodriguezlopez08@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '87.223.199.205', '2026-05-04 20:30:20'),
(581, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.92.177', '2026-05-04 21:33:34'),
(582, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"prodriguezlopez08@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '87.223.199.205', '2026-05-04 21:44:29'),
(583, 159, 'REGISTRO', 'auth.php', '{\"email\":\"prodriguezlopez08@gmail.com\",\"nombre\":\"Pablo Rodríguez López\",\"telefono\":\"640946837\",\"email_enviado\":\"no\"}', 0, '87.223.199.205', '2026-05-04 21:46:26'),
(584, 159, 'LOGIN', 'auth.php', '{\"email\":\"prodriguezlopez08@gmail.com\",\"usuario\":\"prodriguezlopez08\",\"rol\":\"usuario\"}', 0, '87.223.199.205', '2026-05-04 21:46:42'),
(585, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.92.177', '2026-05-04 21:50:07'),
(586, 159, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"198\",\"cliente_nombre\":\"Pablo Rodríguez López\",\"cliente_email\":\"prodriguezlopez08@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-06\",\"hora\":\"17:30:00\",\"duracion_min\":30,\"google_event_id\":\"7d3mitthbtjersu0nucukpf2sc\"}', 1, '87.223.199.205', '2026-05-04 21:52:37'),
(587, 58, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"199\",\"cliente_nombre\":\"Miguel Estévez galan\",\"cliente_email\":\"miguelestevez039@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"16:00:00\",\"duracion_min\":30,\"google_event_id\":\"7dksbgsg0v9mc9aksslupljg6g\"}', 1, '31.4.216.106', '2026-05-04 21:54:34'),
(588, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-05 01:20:51'),
(589, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":162,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Mateo Suarez\",\"cliente_email\":\"mateo_1905@hotmail.es\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"10:30:00\",\"metodo_pago\":null,\"motivo\":\"A\",\"google_borrado\":\"sí\"}', 0, '79.117.227.253', '2026-05-05 01:21:04'),
(590, 154, 'LOGIN', 'auth.php', '{\"email\":\"gabrielespinosaiglesias@gmail.com\",\"usuario\":\"gabrielespinosaiglesias\",\"rol\":\"usuario\"}', 0, '31.4.216.68', '2026-05-05 02:00:36'),
(591, 154, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"200\",\"cliente_nombre\":\"Gabriel espinosa iglesias\",\"cliente_email\":\"gabrielespinosaiglesias@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"12:00:00\",\"duracion_min\":30,\"google_event_id\":\"hjbigdecbh2ssfn69670mvl7ak\"}', 1, '31.4.216.68', '2026-05-05 02:01:12'),
(592, 154, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":192,\"cliente_nombre\":\"Gabriel espinosa iglesias\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"11:30:00\",\"google_event_id\":\"val8493s23h22c0u1c5fvfup6g\",\"google_borrado\":true}', 0, '31.4.216.68', '2026-05-05 02:07:28'),
(593, 113, 'LOGIN', 'auth.php', '{\"email\":\"jorgelf10@icloud.com\",\"usuario\":\"jorgelf10\",\"rol\":\"usuario\"}', 0, '159.147.201.23', '2026-05-05 11:16:31'),
(594, 160, 'REGISTRO', 'auth.php', '{\"email\":\"plunard27@gmail.com\",\"nombre\":\"Pedro Lunar\",\"telefono\":\"679808891\",\"email_enviado\":\"no\"}', 0, '95.18.64.110', '2026-05-05 11:20:06'),
(595, 160, 'LOGIN', 'auth.php', '{\"email\":\"plunard27@gmail.com\",\"usuario\":\"plunard27\",\"rol\":\"usuario\"}', 0, '95.18.64.110', '2026-05-05 11:20:15'),
(596, 160, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"201\",\"cliente_nombre\":\"Pedro Lunar\",\"cliente_email\":\"plunard27@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"11:30:00\",\"duracion_min\":30,\"google_event_id\":\"0ickbeuo8rqoek5uf75vgdlbqo\"}', 1, '95.18.64.110', '2026-05-05 11:25:34'),
(597, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ruben2008madrid@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.117', '2026-05-05 11:27:42'),
(598, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"ruben2008madrid@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.131.117', '2026-05-05 11:27:45'),
(599, 161, 'REGISTRO', 'auth.php', '{\"email\":\"ruben2008madrid@gmail.com\",\"nombre\":\"Ruben madrid calero \",\"telefono\":\"722446940\",\"email_enviado\":\"no\"}', 0, '79.116.131.117', '2026-05-05 11:28:40'),
(600, 161, 'LOGIN', 'auth.php', '{\"email\":\"ruben2008madrid@gmail.com\",\"usuario\":\"ruben2008madrid\",\"rol\":\"usuario\"}', 0, '79.116.131.117', '2026-05-05 11:28:56'),
(601, 161, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"202\",\"cliente_nombre\":\"Ruben madrid calero \",\"cliente_email\":\"ruben2008madrid@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-05\",\"hora\":\"12:00:00\",\"duracion_min\":30,\"google_event_id\":\"k6t3snd8o0s757328q33pr54mc\"}', 1, '79.116.131.117', '2026-05-05 11:31:37'),
(602, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-05 13:11:57'),
(603, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"162\",\"nombre_cliente\":\"Juan jamonero\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@juan.jamonero\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-05 13:12:55'),
(604, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-05 13:16:22'),
(605, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-05 14:02:00'),
(606, 159, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":198,\"cliente_nombre\":\"Pablo Rodríguez López\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"17:30:00\",\"google_event_id\":\"7d3mitthbtjersu0nucukpf2sc\",\"google_borrado\":true}', 0, '90.167.99.232', '2026-05-05 15:00:29'),
(607, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-05 15:57:06'),
(608, 43, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":187,\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-25\",\"hora\":\"16:30:00\",\"google_event_id\":\"nukfm3fmct1u6e41eo95qtleqs\",\"google_borrado\":true}', 0, '79.117.227.249', '2026-05-05 16:17:44'),
(609, 43, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":186,\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-25\",\"hora\":\"18:30:00\",\"google_event_id\":\"truki39mv67l4jl33ihe4mmjus\",\"google_borrado\":true}', 0, '79.117.227.249', '2026-05-05 16:17:50'),
(610, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-05 16:18:46'),
(611, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":184,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"carlos montero ruiz\",\"cliente_email\":\"carlito88888@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"11:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 16:19:39'),
(612, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":202,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Ruben madrid calero \",\"cliente_email\":\"ruben2008madrid@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"12:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 16:19:46'),
(613, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":196,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"victor gaitan\",\"cliente_email\":\"victormanuelgaitan@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"12:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 16:19:50'),
(614, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":203,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Juan jamonero\",\"cliente_email\":\"sinemail@juan.jamonero\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-05\",\"hora\":\"14:00:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 16:19:55'),
(615, 159, 'LOGIN', 'auth.php', '{\"email\":\"prodriguezlopez08@gmail.com\",\"usuario\":\"prodriguezlopez08\",\"rol\":\"usuario\"}', 0, '90.167.99.232', '2026-05-05 16:41:50'),
(616, 159, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"205\",\"cliente_nombre\":\"Pablo Rodríguez López\",\"cliente_email\":\"prodriguezlopez08@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-05\",\"hora\":\"18:30:00\",\"duracion_min\":30,\"google_event_id\":\"kf28iro8if15fktjh5hhm49bj0\"}', 1, '90.167.99.232', '2026-05-05 16:42:19'),
(617, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-05 17:56:41'),
(618, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":185,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Manuel Vázquez García \",\"cliente_email\":\"manuvg963@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 17:56:54'),
(619, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":194,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Adrián umbrete\",\"cliente_email\":\"sinemail@adrián.umbrete\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-05\",\"hora\":\"17:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 17:56:57'),
(620, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":195,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"jose londra\",\"cliente_email\":\"sinemail@jose.londra\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-05\",\"hora\":\"17:45:00\",\"metodo_pago\":null,\"motivo\":\"pr\\n\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-05 17:57:30'),
(621, 163, 'REGISTRO', 'auth.php', '{\"email\":\"morenoromeroandrea@gmail.com\",\"nombre\":\"Antonio Jose asian \",\"telefono\":\"617164420\",\"email_enviado\":\"no\"}', 0, '83.47.179.111', '2026-05-05 20:17:29'),
(622, 163, 'LOGIN', 'auth.php', '{\"email\":\"morenoromeroandrea@gmail.com\",\"usuario\":\"morenoromeroandrea\",\"rol\":\"usuario\"}', 0, '83.47.179.111', '2026-05-05 20:17:50'),
(623, 163, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"206\",\"cliente_nombre\":\"Antonio Jose asian \",\"cliente_email\":\"morenoromeroandrea@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-11\",\"hora\":\"18:30:00\",\"duracion_min\":30,\"google_event_id\":\"eui6drp9evbp3mprd83nvpr9vk\"}', 1, '83.47.179.111', '2026-05-05 20:20:10'),
(624, 163, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"207\",\"cliente_nombre\":\"Antonio Jose asian \",\"cliente_email\":\"morenoromeroandrea@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-11\",\"hora\":\"19:00:00\",\"duracion_min\":30,\"google_event_id\":\"eak0ava8haeqc6m4d2il8da8j4\"}', 1, '83.47.179.111', '2026-05-05 20:21:08'),
(625, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-05 21:42:06'),
(626, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"164\",\"nombre_cliente\":\"carlos airenuevo\",\"telefono\":\"670324259\",\"correo_usado\":\"sinemail@carlos.airenuevo\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-05 21:43:33'),
(627, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"165\",\"nombre_cliente\":\"luis argentino\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@luis.argentino\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-05 21:46:49'),
(628, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":205,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Pablo Rodríguez López\",\"cliente_email\":\"prodriguezlopez08@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"18:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 21:47:28'),
(629, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":188,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Jesús González\",\"cliente_email\":\"jesuz12p@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"19:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 21:47:31'),
(630, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":169,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Sonia Castro Gil \",\"cliente_email\":\"sonia.ca1976@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"19:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 21:47:35'),
(631, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":170,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Aaron Garcia Fillol\",\"cliente_email\":\"aarongarfillol@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"20:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 21:47:38'),
(632, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":171,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Raúl Vera\",\"cliente_email\":\"raulverat@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-05\",\"hora\":\"20:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-05 21:47:44'),
(633, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-05 22:31:39'),
(634, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":210,\"cliente\":\"luis argentino\",\"antes_fecha\":\"2026-05-07\",\"antes_hora\":\"19:15:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-06\",\"nueva_hora\":\"20:45\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-05 22:32:08'),
(635, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":210,\"cliente\":\"luis argentino\",\"antes_fecha\":\"2026-05-06\",\"antes_hora\":\"20:45:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-08\",\"nueva_hora\":\"21:00\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-05 22:42:05'),
(636, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javhidnav11@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '86.127.226.171', '2026-05-05 23:01:03'),
(637, 166, 'REGISTRO', 'auth.php', '{\"email\":\"javhidnav2010@gmail.com\",\"nombre\":\"Javier Hidalgo \",\"telefono\":\"611674539\",\"email_enviado\":\"no\"}', 0, '86.127.226.171', '2026-05-05 23:04:08'),
(638, 166, 'LOGIN', 'auth.php', '{\"email\":\"javhidnav2010@gmail.com\",\"usuario\":\"javhidnav2010\",\"rol\":\"usuario\"}', 0, '86.127.226.171', '2026-05-05 23:04:19'),
(639, 166, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"211\",\"cliente_nombre\":\"Javier Hidalgo \",\"cliente_email\":\"javhidnav2010@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-13\",\"hora\":\"19:15:00\",\"duracion_min\":30,\"google_event_id\":\"s1e8phgs17gbqhhogbgt36astc\"}', 1, '86.127.226.171', '2026-05-05 23:08:54'),
(640, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"tonirolanhuelva@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.135.168', '2026-05-05 23:18:46'),
(641, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"tonirolanhuelva@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.135.168', '2026-05-05 23:18:48'),
(642, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"tonirolanhuelva@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.135.168', '2026-05-05 23:19:08'),
(643, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"tonirolanhuelva@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '46.6.135.168', '2026-05-05 23:19:10'),
(644, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-05 23:29:45'),
(645, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-05 23:29:51'),
(646, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"167\",\"nombre_cliente\":\"Ruina\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@ruina\",\"fecha_nac\":\"1900-01-01\"}', 0, '79.117.227.253', '2026-05-05 23:30:15'),
(647, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-05 23:32:18'),
(648, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":212,\"cliente\":\"Ruina\",\"antes_fecha\":\"2026-05-06\",\"antes_hora\":\"17:30:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-06\",\"nueva_hora\":\"20:45\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-05 23:33:00'),
(649, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-05 23:41:13'),
(650, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":183,\"cliente\":\"Andrés Zamorano \",\"antes_fecha\":\"2026-05-06\",\"antes_hora\":\"13:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-06\",\"nueva_hora\":\"14:00\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-05 23:42:35'),
(651, 163, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":206,\"cliente_nombre\":\"Antonio Jose asian \",\"servicio\":\"Corte\",\"fecha\":\"2026-05-11\",\"hora\":\"18:30:00\",\"google_event_id\":\"eui6drp9evbp3mprd83nvpr9vk\",\"google_borrado\":true}', 0, '88.28.2.150', '2026-05-06 02:14:54'),
(652, 163, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":207,\"cliente_nombre\":\"Antonio Jose asian \",\"servicio\":\"Corte\",\"fecha\":\"2026-05-11\",\"hora\":\"19:00:00\",\"google_event_id\":\"eak0ava8haeqc6m4d2il8da8j4\",\"google_borrado\":true}', 0, '88.28.2.150', '2026-05-06 02:14:58'),
(653, 163, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"213\",\"cliente_nombre\":\"Antonio Jose asian \",\"cliente_email\":\"morenoromeroandrea@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-09\",\"hora\":\"10:30:00\",\"duracion_min\":30,\"google_event_id\":\"p9ftmdccajvpqgofijpiispku8\"}', 1, '88.28.2.150', '2026-05-06 02:16:03'),
(654, 168, 'REGISTRO', 'auth.php', '{\"email\":\"j.l.barba92@gmail.com\",\"nombre\":\"José Lorenzo Barba\",\"telefono\":\"670766674\",\"email_enviado\":\"no\"}', 0, '85.62.132.100', '2026-05-06 06:23:25'),
(655, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"j.l.barba92@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '85.62.132.100', '2026-05-06 06:23:45'),
(656, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"j.l.barba92@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '85.62.132.100', '2026-05-06 06:23:52'),
(657, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"j.l.barba92@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '85.62.132.100', '2026-05-06 06:23:57'),
(658, 168, 'LOGIN', 'auth.php', '{\"email\":\"j.l.barba92@gmail.com\",\"usuario\":\"j.l.barba92\",\"rol\":\"usuario\"}', 0, '85.62.132.100', '2026-05-06 06:24:10'),
(659, 168, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"214\",\"cliente_nombre\":\"José Lorenzo Barba\",\"cliente_email\":\"j.l.barba92@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-15\",\"hora\":\"16:00:00\",\"duracion_min\":45,\"google_event_id\":\"vi0li9vsv4jaun6a02s3lklikk\"}', 1, '85.62.132.100', '2026-05-06 06:25:57'),
(660, 169, 'REGISTRO', 'auth.php', '{\"email\":\"jantmorales98@gmail.com\",\"nombre\":\"Jose Morales\",\"telefono\":\"645850207\",\"email_enviado\":\"no\"}', 0, '104.28.87.118', '2026-05-06 08:42:50'),
(661, 169, 'LOGIN', 'auth.php', '{\"email\":\"jantmorales98@gmail.com\",\"usuario\":\"jantmorales98\",\"rol\":\"usuario\"}', 0, '104.28.87.118', '2026-05-06 08:43:08'),
(662, 169, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"215\",\"cliente_nombre\":\"Jose Morales\",\"cliente_email\":\"jantmorales98@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"20:15:00\",\"duracion_min\":45,\"google_event_id\":\"n74ca67pkajis4v8f41c2lrcmc\"}', 1, '104.28.87.118', '2026-05-06 08:43:51'),
(663, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-06 09:15:49'),
(664, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":213,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Antonio Jose asian \",\"cliente_email\":\"morenoromeroandrea@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-09\",\"hora\":\"10:30:00\",\"metodo_pago\":null,\"motivo\":\"No\",\"google_borrado\":\"sí\"}', 0, '79.117.227.253', '2026-05-06 09:16:09'),
(665, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-06 09:51:17'),
(666, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":216,\"cliente\":\"Antonio Jose asian \",\"antes_fecha\":\"2026-05-11\",\"antes_hora\":\"18:30:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-09\",\"nueva_hora\":\"10:30\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-06 09:51:54'),
(667, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":217,\"cliente\":\"Antonio Jose asian \",\"antes_fecha\":\"2026-05-11\",\"antes_hora\":\"19:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-09\",\"nueva_hora\":\"11:00\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-06 09:52:08'),
(668, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-06 09:56:19'),
(669, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"170\",\"nombre_cliente\":\"Adrián Acevedo\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@adrián.acevedo\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.253', '2026-05-06 09:57:01'),
(670, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 10:50:18'),
(671, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":152,\"cliente\":\"Carlos Parreño\",\"antes_fecha\":\"2026-05-06\",\"antes_hora\":\"19:30:00\",\"antes_servicio\":\"Corte + Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-07\",\"nueva_hora\":\"19:30\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-06 10:55:07'),
(672, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":152,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Carlos Parreño\",\"cliente_email\":\"carlosparrenoferrete@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"19:30:00\",\"metodo_pago\":null,\"motivo\":\"a\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-06 10:55:31');
INSERT INTO `logs_sistema` (`id`, `usuario_id`, `accion`, `archivo`, `detalle`, `email_enviado`, `ip_address`, `fecha_registro`) VALUES
(673, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":212,\"cliente\":\"Ruina\",\"antes_fecha\":\"2026-05-06\",\"antes_hora\":\"20:45:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-06\",\"nueva_hora\":\"19:30\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-06 10:56:43'),
(674, 43, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"227\",\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"cliente_email\":\"rubeng123455@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-14\",\"hora\":\"17:20:00\",\"duracion_min\":40,\"google_event_id\":\"3hdg885jo5vlg1m3kh5trnne3g\"}', 1, '79.117.227.249', '2026-05-06 11:21:58'),
(675, 43, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"228\",\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"cliente_email\":\"rubeng123455@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-13\",\"hora\":\"17:20:00\",\"duracion_min\":40,\"google_event_id\":\"2oafe24bbra8bn8odcmt46lo70\"}', 1, '79.117.227.249', '2026-05-06 11:22:52'),
(676, 43, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":227,\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-14\",\"hora\":\"17:20:00\",\"google_event_id\":\"3hdg885jo5vlg1m3kh5trnne3g\",\"google_borrado\":true}', 0, '79.117.227.249', '2026-05-06 11:23:25'),
(677, 43, 'CANCELACION_RESERVA', 'cancelar_reserva.php', '{\"reserva_id\":228,\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-13\",\"hora\":\"17:20:00\",\"google_event_id\":\"2oafe24bbra8bn8odcmt46lo70\",\"google_borrado\":true}', 0, '79.117.227.249', '2026-05-06 11:23:30'),
(678, 56, 'LOGIN', 'auth.php', '{\"email\":\"Jperezfernandez981@gmail.com\",\"usuario\":\"jperezfernandez981\",\"rol\":\"usuario\"}', 0, '31.4.221.138', '2026-05-06 11:35:38'),
(679, 56, 'LOGIN', 'auth.php', '{\"email\":\"Jperezfernandez981@gmail.com\",\"usuario\":\"jperezfernandez981\",\"rol\":\"usuario\"}', 0, '31.4.221.138', '2026-05-06 11:35:45'),
(680, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manueldelarosamacias24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '37.26.251.77', '2026-05-06 11:37:36'),
(681, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manueldelarosamacias24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '37.26.251.77', '2026-05-06 11:37:48'),
(682, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manueldelarosamacias24@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '37.26.251.77', '2026-05-06 11:37:49'),
(683, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manueldelarosa3377@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '37.26.251.77', '2026-05-06 11:38:16'),
(684, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manueldelarosa3377@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '37.26.251.77', '2026-05-06 11:38:17'),
(685, 171, 'REGISTRO', 'auth.php', '{\"email\":\"manueldelarosa3377@gmail.com\",\"nombre\":\"Manuel De la rosa Macías\",\"telefono\":\"643277935\",\"email_enviado\":\"no\"}', 0, '37.26.251.77', '2026-05-06 11:39:31'),
(686, 171, 'LOGIN', 'auth.php', '{\"email\":\"manueldelarosa3377@gmail.com\",\"usuario\":\"manueldelarosa3377\",\"rol\":\"usuario\"}', 0, '37.26.251.77', '2026-05-06 11:39:57'),
(687, 171, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"229\",\"cliente_nombre\":\"Manuel De la rosa Macías\",\"cliente_email\":\"manueldelarosa3377@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-06\",\"hora\":\"12:30:00\",\"duracion_min\":40,\"google_event_id\":\"qlhpk1vq3tam979d1sgh0u38ls\"}', 1, '37.26.251.77', '2026-05-06 11:42:48'),
(688, 172, 'REGISTRO', 'auth.php', '{\"email\":\"santyyy24b@gmail.com\",\"nombre\":\"santi de la Rosa Macias\",\"telefono\":\"643277932\",\"email_enviado\":\"no\"}', 0, '37.26.251.77', '2026-05-06 11:43:14'),
(689, 172, 'LOGIN', 'auth.php', '{\"email\":\"santyyy24b@gmail.com\",\"usuario\":\"santyyy24b\",\"rol\":\"usuario\"}', 0, '37.26.251.77', '2026-05-06 11:43:38'),
(690, 43, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"230\",\"cliente_nombre\":\"Ruben gutierrez ibañez\",\"cliente_email\":\"rubeng123455@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-06\",\"hora\":\"13:10:00\",\"duracion_min\":40,\"google_event_id\":\"4dv80r92ko73nou4bsid0be04k\"}', 1, '79.117.227.249', '2026-05-06 11:44:04'),
(691, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":230,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Ruben gutierrez ibañez\",\"cliente_email\":\"rubeng123455@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-06\",\"hora\":\"13:10:00\",\"metodo_pago\":null,\"motivo\":\"no\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-06 11:44:57'),
(692, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":212,\"cliente\":\"Ruina\",\"antes_fecha\":\"2026-05-06\",\"antes_hora\":\"19:30:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-06\",\"nueva_hora\":\"20:45\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-06 11:48:30'),
(693, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 11:48:45'),
(694, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 14:04:45'),
(695, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":212,\"cliente\":\"Ruina\",\"antes_fecha\":\"2026-05-06\",\"antes_hora\":\"20:45:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-06\",\"nueva_hora\":\"17:00\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-06 14:05:01'),
(696, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"dayronrodriguezotero777@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.116.100.117', '2026-05-06 16:31:02'),
(697, 173, 'REGISTRO', 'auth.php', '{\"email\":\"ramirezzpulidoo@gmail.com\",\"nombre\":\"ANDRES RAMÍREZ\",\"telefono\":\"667281885\",\"email_enviado\":\"no\"}', 0, '139.47.69.193', '2026-05-06 17:17:17'),
(698, 173, 'LOGIN', 'auth.php', '{\"email\":\"ramirezzpulidoo@gmail.com\",\"usuario\":\"ramirezzpulidoo\",\"rol\":\"usuario\"}', 0, '139.47.69.193', '2026-05-06 17:17:57'),
(699, 173, 'LOGIN', 'auth.php', '{\"email\":\"ramirezzpulidoo@gmail.com\",\"usuario\":\"ramirezzpulidoo\",\"rol\":\"usuario\"}', 0, '139.47.69.193', '2026-05-06 17:20:20'),
(700, 173, 'LOGIN', 'auth.php', '{\"email\":\"ramirezzpulidoo@gmail.com\",\"usuario\":\"ramirezzpulidoo\",\"rol\":\"usuario\"}', 0, '139.47.69.193', '2026-05-06 17:20:41'),
(701, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 17:28:22'),
(702, 173, 'LOGIN', 'auth.php', '{\"email\":\"ramirezzpulidoo@gmail.com\",\"usuario\":\"ramirezzpulidoo\",\"rol\":\"usuario\"}', 0, '139.47.69.193', '2026-05-06 17:34:01'),
(703, 173, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"231\",\"cliente_nombre\":\"ANDRES RAMÍREZ\",\"cliente_email\":\"ramirezzpulidoo@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-06\",\"hora\":\"19:25:00\",\"duracion_min\":30,\"google_event_id\":\"nr1pt7kmev5tjg53fs6vq1i6i8\"}', 1, '139.47.69.193', '2026-05-06 17:34:17'),
(704, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"javimerida497@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '31.4.150.47', '2026-05-06 18:50:18'),
(705, 174, 'REGISTRO', 'auth.php', '{\"email\":\"javimerida497@gmail.com\",\"nombre\":\"Javier Mérida Valladolid \",\"telefono\":\"698905263\",\"email_enviado\":\"no\"}', 0, '31.4.150.47', '2026-05-06 18:53:05'),
(706, 174, 'LOGIN', 'auth.php', '{\"email\":\"javimerida497@gmail.com\",\"usuario\":\"javimerida497\",\"rol\":\"usuario\"}', 0, '31.4.150.47', '2026-05-06 18:54:18'),
(707, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 19:31:00'),
(708, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"175\",\"nombre_cliente\":\"prieto fer\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@prieto.fer\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-06 19:31:25'),
(709, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 20:15:06'),
(710, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":208,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Antonio Jose asian \",\"cliente_email\":\"morenoromeroandrea@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 20:15:22'),
(711, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":212,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Ruina\",\"cliente_email\":\"sinemail@ruina\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"17:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 20:15:26'),
(712, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":218,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Adrián Acevedo \",\"cliente_email\":\"sinemail@adrián.acevedo\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"17:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 20:15:29'),
(713, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":138,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Jorge Lobera Fernandez\",\"cliente_email\":\"jorgelf10@icloud.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-06\",\"hora\":\"18:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 20:15:32'),
(714, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":140,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"javi amigo de queso\",\"cliente_email\":\"sinemail@javi.amigode.queso\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-06\",\"hora\":\"18:45:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 20:15:36'),
(715, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":231,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"ANDRES RAMÍREZ\",\"cliente_email\":\"ramirezzpulidoo@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"19:25:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 20:15:39'),
(716, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 21:35:38'),
(717, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 21:37:29'),
(718, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"176\",\"nombre_cliente\":\"Padre de gavi sexy\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@padre.de.gavi.sexy\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-06 21:37:48'),
(719, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-06 21:38:54'),
(720, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":209,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"carlos airenuevo\",\"cliente_email\":\"sinemail@carlos.airenuevo\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"20:15:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 21:48:07'),
(721, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":232,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"prieto fer\",\"cliente_email\":\"sinemail@prieto.fer\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-06\",\"hora\":\"20:45:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 21:48:21'),
(722, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":183,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Andrés Zamorano \",\"cliente_email\":\"andreszamoranomartin@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"14:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 21:51:01'),
(723, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":183,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Andrés Zamorano \",\"cliente_email\":\"andreszamoranomartin@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"14:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 21:51:01'),
(724, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":229,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Manuel De la rosa Macías\",\"cliente_email\":\"manueldelarosa3377@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-06\",\"hora\":\"12:30:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 21:51:16'),
(725, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":204,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"marialuisa flama\",\"cliente_email\":\"sinemail@marialuisa.flama\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-06\",\"hora\":\"12:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-06 21:51:20'),
(726, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manuelantunez78@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '84.78.244.243', '2026-05-06 23:01:06'),
(727, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manuelantunez78@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '84.78.244.243', '2026-05-06 23:01:08'),
(728, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-06 23:12:42'),
(729, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manuelantunez78@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '84.78.244.243', '2026-05-06 23:17:49'),
(730, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"manuelantunez78@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '84.78.244.243', '2026-05-06 23:18:15'),
(731, 177, 'REGISTRO', 'auth.php', '{\"email\":\"manuelantunez78@gmail.com\",\"nombre\":\"Manuel Antunez\",\"telefono\":\"640878428\",\"email_enviado\":\"no\"}', 0, '84.78.244.243', '2026-05-06 23:21:15'),
(732, 177, 'LOGIN', 'auth.php', '{\"email\":\"manuelantunez78@gmail.com\",\"usuario\":\"manuelantunez78\",\"rol\":\"usuario\"}', 0, '84.78.244.243', '2026-05-06 23:21:27'),
(733, 177, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"236\",\"cliente_nombre\":\"Manuel Antunez\",\"cliente_email\":\"manuelantunez78@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-07\",\"hora\":\"10:30:00\",\"duracion_min\":30,\"google_event_id\":\"f94p5d4b1g8ducabklt48u78m0\"}', 1, '84.78.244.243', '2026-05-06 23:22:31'),
(734, 141, 'LOGIN', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"usuario\":\"maurocolchero11\",\"rol\":\"usuario\"}', 0, '84.78.245.126', '2026-05-07 06:44:49'),
(735, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '84.78.245.126', '2026-05-07 06:45:15'),
(736, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '84.78.245.126', '2026-05-07 06:45:22'),
(737, 141, 'LOGIN', 'auth.php', '{\"email\":\"maurocolchero11@gmail.com\",\"usuario\":\"maurocolchero11\",\"rol\":\"usuario\"}', 0, '84.78.245.126', '2026-05-07 06:45:28'),
(738, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-07 09:03:55'),
(739, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":172,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Mauro Colchero Álvarez\",\"cliente_email\":\"maurocolchero11@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-07\",\"hora\":\"13:00:00\",\"metodo_pago\":null,\"motivo\":\"N\",\"google_borrado\":\"sí\"}', 0, '79.117.227.253', '2026-05-07 09:04:23'),
(740, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":159,\"cliente\":\"Alejandro Malvar Rodríguez\",\"antes_fecha\":\"2026-05-08\",\"antes_hora\":\"17:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-09\",\"nueva_hora\":\"12:00\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-07 09:04:46'),
(741, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-07 11:14:02'),
(742, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":236,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Manuel Antunez\",\"cliente_email\":\"manuelantunez78@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"10:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 11:14:16'),
(743, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"178\",\"nombre_cliente\":\"maria jose niño 12 años\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@maria.jose.niño.12.años\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-07 11:15:33'),
(744, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"179\",\"nombre_cliente\":\"alejandro niño rubio\",\"telefono\":\"635026452\",\"correo_usado\":\"sinemail@alejandro.niño.rubio\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-07 11:23:34'),
(745, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-07 12:09:30'),
(746, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":239,\"cliente\":\"Marcos pedrosa garcia\",\"antes_fecha\":\"2026-05-08\",\"antes_hora\":\"17:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-08\",\"nueva_hora\":\"12:30\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-07 12:09:49'),
(747, 180, 'REGISTRO', 'auth.php', '{\"email\":\"vazquezmurillomario@gmail.com\",\"nombre\":\"Mario Vazquez Murillo\",\"telefono\":\"622314897\",\"email_enviado\":\"no\"}', 0, '79.116.104.174', '2026-05-07 12:33:29'),
(748, 180, 'LOGIN', 'auth.php', '{\"email\":\"vazquezmurillomario@gmail.com\",\"usuario\":\"vazquezmurillomario\",\"rol\":\"usuario\"}', 0, '79.116.104.174', '2026-05-07 12:33:48'),
(749, 180, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"240\",\"cliente_nombre\":\"Mario Vazquez Murillo\",\"cliente_email\":\"vazquezmurillomario@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-09\",\"hora\":\"13:00:00\",\"duracion_min\":30,\"google_event_id\":\"ds6hjvc5jce83qq0g66mel2rm8\"}', 1, '79.116.104.174', '2026-05-07 12:36:03'),
(750, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.227.228', '2026-05-07 12:51:09'),
(751, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.227.228', '2026-05-07 12:51:21'),
(752, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '79.117.227.228', '2026-05-07 12:51:36'),
(753, 134, 'RECUPERAR_PASSWORD', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"email_enviado\":\"sí\"}', 1, '79.117.227.228', '2026-05-07 12:51:45'),
(754, 180, 'LOGIN', 'auth.php', '{\"email\":\"vazquezmurillomario@gmail.com\",\"usuario\":\"vazquezmurillomario\",\"rol\":\"usuario\"}', 0, '79.116.104.174', '2026-05-07 13:00:16'),
(755, 134, 'RESET_PASSWORD', 'auth.php', '{\"motivo\":\"Contraseña restablecida con éxito\"}', 0, '79.117.227.228', '2026-05-07 15:29:25'),
(756, 134, 'LOGIN', 'auth.php', '{\"email\":\"jlcuevas96@gmail.com\",\"usuario\":\"jlcuevas96\",\"rol\":\"usuario\"}', 0, '79.117.227.228', '2026-05-07 15:29:46'),
(757, 166, 'LOGIN', 'auth.php', '{\"email\":\"javhidnav2010@gmail.com\",\"usuario\":\"javhidnav2010\",\"rol\":\"usuario\"}', 0, '86.127.226.171', '2026-05-07 15:53:32'),
(758, 181, 'REGISTRO', 'auth.php', '{\"email\":\"isidrocastilla1@gmail.com\",\"nombre\":\"Isidro Castilla Gonzalez \",\"telefono\":\"648007651\",\"email_enviado\":\"no\"}', 0, '79.116.247.43', '2026-05-07 16:36:32'),
(759, 181, 'LOGIN', 'auth.php', '{\"email\":\"isidrocastilla1@gmail.com\",\"usuario\":\"isidrocastilla1\",\"rol\":\"usuario\"}', 0, '79.116.247.43', '2026-05-07 16:36:54'),
(760, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:15'),
(761, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:22'),
(762, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:30'),
(763, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:33'),
(764, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:34'),
(765, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:34'),
(766, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:54'),
(767, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:23:54'),
(768, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:24:05'),
(769, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:24:06'),
(770, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"Santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:25:23'),
(771, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"Santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:25:26'),
(772, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"Santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:25:26'),
(773, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"Santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:25:26'),
(774, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"Santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:25:27'),
(775, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"Santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:25:27'),
(776, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:27:56'),
(777, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:17'),
(778, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:18'),
(779, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:30'),
(780, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:31'),
(781, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:31'),
(782, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:31'),
(783, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:32'),
(784, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:33'),
(785, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:34'),
(786, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:34'),
(787, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:34'),
(788, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:34'),
(789, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:34'),
(790, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:28:35'),
(791, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:21'),
(792, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:24'),
(793, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:25'),
(794, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:25'),
(795, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:25'),
(796, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:25'),
(797, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:25'),
(798, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:26'),
(799, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:26'),
(800, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:26'),
(801, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:26'),
(802, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:27'),
(803, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:27'),
(804, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:27'),
(805, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:29:27'),
(806, 109, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"241\",\"cliente_nombre\":\"pablo Rodríguez diaz\",\"cliente_email\":\"pablitord16@gmail.com\",\"servicio\":\"Corte + Barba\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-14\",\"hora\":\"20:10:00\",\"duracion_min\":40,\"google_event_id\":\"ocnrs9r4hri79leqm7jldbmbm8\"}', 1, '86.127.226.141', '2026-05-07 17:30:24'),
(807, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:55'),
(808, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:58'),
(809, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:58'),
(810, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:59'),
(811, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:59'),
(812, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:59'),
(813, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:59'),
(814, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopezgranadossantiago@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:30:59'),
(815, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:34'),
(816, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:35'),
(817, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:35'),
(818, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:35'),
(819, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:35'),
(820, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:35'),
(821, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:36'),
(822, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:36'),
(823, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:36'),
(824, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:36'),
(825, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:36'),
(826, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:36'),
(827, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:37'),
(828, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:37'),
(829, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:37'),
(830, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"lopegra12@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:31:37'),
(831, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:33:20'),
(832, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:33:21'),
(833, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:33:21'),
(834, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:33:21'),
(835, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:33:21'),
(836, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:33:21'),
(837, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"santiagolopezgranados@iesaliscar.es\",\"motivo\":\"Credenciales incorrectas\"}', 0, '95.18.50.98', '2026-05-07 17:33:21'),
(838, 182, 'REGISTRO', 'auth.php', '{\"email\":\"santicerpa64@gmail.com\",\"nombre\":\"Santiago Limón Cerpa\",\"telefono\":\"605385791\",\"email_enviado\":\"no\"}', 0, '213.194.148.214', '2026-05-07 19:13:20'),
(839, 182, 'LOGIN', 'auth.php', '{\"email\":\"santicerpa64@gmail.com\",\"usuario\":\"santicerpa64\",\"rol\":\"usuario\"}', 0, '213.194.148.214', '2026-05-07 19:13:33'),
(840, 182, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"242\",\"cliente_nombre\":\"Santiago Limón Cerpa\",\"cliente_email\":\"santicerpa64@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"12:00:00\",\"duracion_min\":30,\"google_event_id\":\"v82thbl353r9bpcqjdo5mlgf84\"}', 1, '213.194.148.214', '2026-05-07 19:14:13'),
(841, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-07 19:48:30'),
(842, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":220,\"cliente\":\"Carlos Parreño\",\"antes_fecha\":\"2026-05-14\",\"antes_hora\":\"18:45:00\",\"antes_servicio\":\"Corte + Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-13\",\"nueva_hora\":\"18:45\",\"nuevo_servicio\":\"Corte + Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-07 19:49:54'),
(843, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":220,\"cliente\":\"Carlos Parreño\",\"antes_fecha\":\"2026-05-13\",\"antes_hora\":\"18:45:00\",\"antes_servicio\":\"Corte + Barba\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-13\",\"nueva_hora\":\"19:45\",\"nuevo_servicio\":\"Corte + Barba\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-07 19:51:19'),
(844, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":199,\"cliente\":\"Miguel Estévez galan\",\"antes_fecha\":\"2026-05-08\",\"antes_hora\":\"16:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-08\",\"nueva_hora\":\"10:30\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-07 20:24:38'),
(845, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"183\",\"nombre_cliente\":\"juan espinosa\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@juan.espinosa\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-07 20:25:20'),
(846, 181, 'LOGIN', 'auth.php', '{\"email\":\"isidrocastilla1@gmail.com\",\"usuario\":\"isidrocastilla1\",\"rol\":\"usuario\"}', 0, '79.117.227.238', '2026-05-07 20:31:54'),
(847, 181, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"244\",\"cliente_nombre\":\"Isidro Castilla Gonzalez \",\"cliente_email\":\"isidrocastilla1@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"13:00:00\",\"duracion_min\":30,\"google_event_id\":\"f4q7c0367guncirdq5rhfpjf3c\"}', 1, '79.117.227.238', '2026-05-07 20:32:22'),
(848, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-07 21:49:00'),
(849, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-07 21:51:45'),
(850, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"184\",\"nombre_cliente\":\"Santi primo de Andrés vecino\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@santi.primo.de.andrés.vecino\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-07 21:52:02'),
(851, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-07 22:00:50'),
(852, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":201,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Pedro Lunar\",\"cliente_email\":\"plunard27@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"11:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:01'),
(853, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":200,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Gabriel espinosa iglesias\",\"cliente_email\":\"gabrielespinosaiglesias@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"12:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:04'),
(854, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":156,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Alejandro perejon torres\",\"cliente_email\":\"alex.perejon52@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"12:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:07'),
(855, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":173,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"David Navarro De Baldomero\",\"cliente_email\":\"davidnb8@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:11'),
(856, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":179,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Sergio Garrido\",\"cliente_email\":\"memoriasergiogarrido@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-07\",\"hora\":\"17:15:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:15'),
(857, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":155,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Javier barba naranjo\",\"cliente_email\":\"javibetico2004@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-07\",\"hora\":\"18:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:18'),
(858, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":182,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Carlos Piedra \",\"cliente_email\":\"cpiedrapineda24@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"18:45:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:36'),
(859, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":219,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Carlos Parreño\",\"cliente_email\":\"carlosparrenoferrete@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"19:15:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:40'),
(860, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":197,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Isaac Acevedo \",\"cliente_email\":\"isaac_acevedo06@yahoo.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-07\",\"hora\":\"19:45:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:43'),
(861, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":215,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Jose Morales\",\"cliente_email\":\"jantmorales98@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-07\",\"hora\":\"20:15:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-07 22:01:49'),
(862, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-07 23:11:35'),
(863, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"185\",\"nombre_cliente\":\"Javi amigo de sxmu\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@javi.amigo.de.sxmu\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.253', '2026-05-07 23:11:50'),
(864, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.253', '2026-05-07 23:26:59'),
(865, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":199,\"cliente\":\"Miguel Estévez galan\",\"antes_fecha\":\"2026-05-08\",\"antes_hora\":\"10:30:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-08\",\"nueva_hora\":\"11:00\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.253', '2026-05-07 23:27:48'),
(866, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-08 10:36:53'),
(867, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-08 10:37:24'),
(868, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":154,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Sergio Fdez\",\"cliente_email\":\"sergiofdezsj2001@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"19:00:00\",\"metodo_pago\":null,\"motivo\":\"j\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-08 10:37:42'),
(869, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":248,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"CORREA\",\"cliente_email\":\"sinemail@correa\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"10:30:00\",\"metodo_pago\":null,\"motivo\":\"10:30\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-08 10:42:58'),
(870, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":248,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"CORREA\",\"cliente_email\":\"sinemail@correa\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"10:30:00\",\"metodo_pago\":null,\"motivo\":\"10:30\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-08 10:42:59'),
(871, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-08 11:52:25'),
(872, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":181,\"cliente\":\"Angel Manuel padre \",\"antes_fecha\":\"2026-05-08\",\"antes_hora\":\"20:30:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-08\",\"nueva_hora\":\"19:00\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-08 11:52:44'),
(873, 43, 'MODIFICACION_RESERVA', 'guardar_reserva_admin.php', '{\"reserva_id\":210,\"cliente\":\"luis argentino\",\"antes_fecha\":\"2026-05-08\",\"antes_hora\":\"21:00:00\",\"antes_servicio\":\"Corte\",\"antes_peluquero\":\"Ruben gutierrez ibañez\",\"nueva_fecha\":\"2026-05-08\",\"nueva_hora\":\"20:30\",\"nuevo_servicio\":\"Corte\",\"nuevo_peluquero\":\"Ruben gutierrez ibañez\"}', 0, '79.117.227.249', '2026-05-08 11:53:29'),
(874, 124, 'LOGIN', 'auth.php', '{\"email\":\"marcospedrosagarcia@iesaliscar.es\",\"usuario\":\"marcospedrosagarcia\",\"rol\":\"usuario\"}', 0, '84.78.245.4', '2026-05-08 12:27:04'),
(875, 102, 'LOGIN', 'auth.php', '{\"email\":\"fernandogalangelo@gmail.com\",\"usuario\":\"fernandogalangelo\",\"rol\":\"usuario\"}', 0, '79.117.87.128', '2026-05-08 12:31:24'),
(876, 102, 'NUEVA_RESERVA', 'confirmar_reserva.php', '{\"id_reserva\":\"249\",\"cliente_nombre\":\"Fernando Galan Gelo\",\"cliente_email\":\"fernandogalangelo@gmail.com\",\"servicio\":\"Corte\",\"peluquero\":\"Ruben gutierrez ibañez\",\"fecha\":\"2026-05-08\",\"hora\":\"13:30:00\",\"duracion_min\":30,\"google_event_id\":\"c0nduopg1vc9puulk50mou3nq8\"}', 1, '79.117.87.128', '2026-05-08 12:31:58'),
(877, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":199,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Miguel Estévez galan\",\"cliente_email\":\"miguelestevez039@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"11:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 12:52:14'),
(878, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":243,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"juan espinosa\",\"cliente_email\":\"sinemail@juan.espinosa\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"11:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 12:52:46'),
(879, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":243,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"juan espinosa\",\"cliente_email\":\"sinemail@juan.espinosa\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"11:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 12:52:46'),
(880, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":242,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Santiago Limón Cerpa\",\"cliente_email\":\"santicerpa64@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"12:00:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 12:53:14'),
(881, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":239,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Marcos pedrosa garcia\",\"cliente_email\":\"marcospedrosagarcia@iesaliscar.es\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"12:30:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 12:53:21'),
(882, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-08 13:13:41'),
(883, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":244,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Isidro Castilla Gonzalez \",\"cliente_email\":\"isidrocastilla1@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"13:00:00\",\"metodo_pago\":null,\"motivo\":\"13:00\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-08 13:14:04');
INSERT INTO `logs_sistema` (`id`, `usuario_id`, `accion`, `archivo`, `detalle`, `email_enviado`, `ip_address`, `fecha_registro`) VALUES
(884, 186, 'REGISTRO', 'auth.php', '{\"email\":\"carlosromemar7@gmail.com\",\"nombre\":\"Carlos romero\",\"telefono\":\"663194050\",\"email_enviado\":\"no\"}', 0, '84.78.25.24', '2026-05-08 16:37:40'),
(885, 186, 'LOGIN', 'auth.php', '{\"email\":\"carlosromemar7@gmail.com\",\"usuario\":\"carlosromemar7\",\"rol\":\"usuario\"}', 0, '84.78.25.24', '2026-05-08 16:37:53'),
(886, 181, 'LOGIN', 'auth.php', '{\"email\":\"isidrocastilla1@gmail.com\",\"usuario\":\"isidrocastilla1\",\"rol\":\"usuario\"}', 0, '86.127.226.154', '2026-05-08 18:59:16'),
(887, 43, 'LOGIN', 'auth.php', '{\"email\":\"rubeng123455@gmail.com\",\"usuario\":\"rubeng123455\",\"rol\":\"admin\"}', 0, '79.117.227.249', '2026-05-08 21:00:24'),
(888, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":249,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Fernando Galan Gelo\",\"cliente_email\":\"fernandogalangelo@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"13:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:00:42'),
(889, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":246,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Santi primo de Andrés vecino\",\"cliente_email\":\"sinemail@santi.primo.de.andrés.vecino\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"16:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:00:49'),
(890, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":129,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"David Delgado Fernández\",\"cliente_email\":\"daviddelgadofernandezsev2001@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"16:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:00:53'),
(891, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":245,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Ivan Gutierrez\",\"cliente_email\":\"ivnagutierrezfga24@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"17:00:00\",\"metodo_pago\":null,\"motivo\":\"aa\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-08 21:00:59'),
(892, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":245,\"nuevo_estado\":\"ANULADA LOCAL\",\"cliente\":\"Ivan Gutierrez\",\"cliente_email\":\"ivnagutierrezfga24@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"17:00:00\",\"metodo_pago\":null,\"motivo\":\"aa\",\"google_borrado\":\"sí\"}', 0, '79.117.227.249', '2026-05-08 21:01:00'),
(893, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":153,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Ricardo castilla\",\"cliente_email\":\"ricardo.delacasalimon@gmail.com\",\"servicio\":\"Corte + Barba\",\"fecha\":\"2026-05-08\",\"hora\":\"17:45:00\",\"metodo_pago\":\"Tarjeta\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:01:11'),
(894, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":151,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Aaron Ortiz\",\"cliente_email\":\"ortizgalan2008@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"18:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:01:15'),
(895, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":181,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Angel Manuel padre \",\"cliente_email\":\"silviaplazamatoso@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"19:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:01:18'),
(896, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":193,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Manuel  nuñez barbecho\",\"cliente_email\":\"nunezbarbechomanuel@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"19:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:01:22'),
(897, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":161,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"Pedro Calero\",\"cliente_email\":\"pedrocalero080@gmail.com\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"20:00:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:01:26'),
(898, 43, 'CAMBIO_ESTADO_RESERVA', 'gestion_reservas.php', '{\"reserva_id\":210,\"nuevo_estado\":\"COMPLETADA\",\"cliente\":\"luis argentino\",\"cliente_email\":\"sinemail@luis.argentino\",\"servicio\":\"Corte\",\"fecha\":\"2026-05-08\",\"hora\":\"20:30:00\",\"metodo_pago\":\"Efectivo\",\"motivo\":null,\"google_borrado\":\"no\"}', 1, '79.117.227.249', '2026-05-08 21:01:29'),
(899, 43, 'ALTA_CLIENTE_ADMIN', 'registrar_cliente_admin.php', '{\"cliente_creado_id\":\"187\",\"nombre_cliente\":\"paco herrero\",\"telefono\":\"999999999\",\"correo_usado\":\"sinemail@paco.herrero\",\"fecha_nac\":\"1900-01-01\"}', 1, '79.117.227.249', '2026-05-08 21:02:53'),
(900, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-08 21:22:40'),
(901, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-08 21:22:47'),
(902, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-08 21:22:58'),
(903, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-08 21:23:07'),
(904, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-08 21:23:18'),
(905, NULL, 'LOGIN_FALLIDO', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"motivo\":\"Credenciales incorrectas\"}', 0, '213.194.150.197', '2026-05-08 21:23:30'),
(906, 88, 'LOGIN', 'auth.php', '{\"email\":\"hadesinfer@gmail.com\",\"usuario\":\"hadesinfer\",\"rol\":\"usuario\"}', 0, '213.194.150.197', '2026-05-08 21:23:42'),
(907, 40, 'LOGIN', 'auth.php', '{\"email\":\"radragon.rad@gmail.com\",\"usuario\":\"radragon.rad\",\"rol\":\"admin\"}', 0, '213.194.150.197', '2026-05-08 21:31:13');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimientos_caja`
--

CREATE TABLE `movimientos_caja` (
  `id` int NOT NULL,
  `tipo` enum('INGRESO','GASTO') NOT NULL,
  `concepto` varchar(255) NOT NULL,
  `importe` decimal(10,2) NOT NULL,
  `metodo_pago` varchar(50) DEFAULT 'efectivo',
  `categoria` varchar(50) DEFAULT NULL,
  `fecha` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `creado_por` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

--
-- Volcado de datos para la tabla `movimientos_caja`
--

INSERT INTO `movimientos_caja` (`id`, `tipo`, `concepto`, `importe`, `metodo_pago`, `categoria`, `fecha`, `creado_por`) VALUES
(7, 'INGRESO', 'agua', 1.00, 'efectivo', 'Venta Extra', '2026-05-04 15:49:40', 43),
(8, 'INGRESO', 'energ', 0.80, 'tarjeta', 'Venta Extra', '2026-05-04 18:10:45', 43),
(9, 'INGRESO', 'energ', 1.00, 'efectivo', 'Venta Extra', '2026-05-05 16:20:15', 43),
(10, 'GASTO', 'velas', 18.00, 'efectivo', 'Gasto Local', '2026-05-06 08:52:39', 43);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `peluqueros`
--

CREATE TABLE `peluqueros` (
  `id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `especialidad` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) DEFAULT '1',
  `avatar` varchar(100) CHARACTER SET utf16 COLLATE utf16_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `peluqueros`
--

INSERT INTO `peluqueros` (`id`, `usuario_id`, `especialidad`, `activo`, `avatar`) VALUES
(8, 43, 'Barbería y estilo masculino', 1, 'raul.PNG');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `promociones`
--

CREATE TABLE `promociones` (
  `id` int NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` text,
  `cupones_necesarios` int DEFAULT '5',
  `valor_descuento` decimal(5,2) DEFAULT NULL,
  `etiqueta_id` int DEFAULT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date DEFAULT NULL,
  `tipo` enum('VISITAS','ETIQUETA','PORCENTAJE','RECOMENDADO') CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL DEFAULT 'VISITAS',
  `activa` tinyint(1) DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `reservas`
--

CREATE TABLE `reservas` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `servicio_id` int NOT NULL,
  `peluquero_id` int DEFAULT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` enum('ANULADA LOCAL','ANULADA WEB','COMPLETADA','PENDIENTE') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `metodo_pago` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `motivo_cancelacion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `google_event_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pagado_deuda` tinyint(1) DEFAULT '0',
  `fecha_pago_deuda` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `reservas`
--

INSERT INTO `reservas` (`id`, `user_id`, `servicio_id`, `peluquero_id`, `fecha`, `hora`, `created_at`, `estado`, `metodo_pago`, `motivo_cancelacion`, `google_event_id`, `pagado_deuda`, `fecha_pago_deuda`) VALUES
(92, 43, 1, 8, '2026-04-27', '10:30:00', '2026-04-23 14:19:19', 'ANULADA WEB', NULL, NULL, '1uqvug2o4uehig72vpu543sums', 0, NULL),
(93, 43, 1, 8, '2026-04-27', '11:00:00', '2026-04-23 14:23:39', 'ANULADA LOCAL', NULL, NULL, 'gfr2uhlmp2iuioo02itvoqq2n4', 0, NULL),
(94, 43, 1, 8, '2026-04-27', '11:30:00', '2026-04-23 14:28:08', 'ANULADA LOCAL', NULL, NULL, '6q5qucgvsbld2ri3vhrf1a1j90', 0, NULL),
(95, 43, 1, 8, '2026-04-28', '10:30:00', '2026-04-23 17:25:12', 'ANULADA LOCAL', NULL, NULL, 'i1m73arep5lg70fptc3b8u17dk', 0, NULL),
(97, 43, 1, 8, '2026-04-27', '11:30:00', '2026-04-24 08:50:47', 'ANULADA WEB', NULL, NULL, 'vqhv1mhkmqr2r0vi301aikunog', 0, NULL),
(98, 43, 1, 8, '2026-04-27', '11:30:00', '2026-04-24 08:52:31', 'ANULADA LOCAL', NULL, 's', 'dj7c5vunp5j2tcctf939nvlmho', 0, NULL),
(99, 43, 1, 8, '2026-04-27', '10:30:00', '2026-04-24 08:53:20', 'ANULADA LOCAL', NULL, 'x', 'getlbu23odhtaqnbmnke3k8qg8', 0, NULL),
(100, 65, 1, 8, '2026-04-27', '10:30:00', '2026-04-24 08:59:35', 'ANULADA LOCAL', NULL, 'A', NULL, 0, NULL),
(101, 43, 1, 8, '2026-04-27', '11:00:00', '2026-04-24 09:06:33', 'ANULADA LOCAL', NULL, 'F', '3qgvftr1n80dh4mmhhnfa0iks8', 0, NULL),
(102, 76, 2, 8, '2026-05-13', '18:00:00', '2026-04-24 17:03:49', 'PENDIENTE', NULL, NULL, 'c23tkpesghsuuc36kkhjpoco64', 0, NULL),
(103, 78, 2, 8, '2026-04-30', '18:45:00', '2026-04-24 19:39:38', 'ANULADA LOCAL', NULL, 'Fallo técnico guapo', '3bre5aq1iitaf4k13ef6acu884', 0, NULL),
(104, 79, 1, 8, '2026-04-30', '18:00:00', '2026-04-24 20:34:56', 'ANULADA LOCAL', NULL, 'Cambio', 'd16610djlbh794ltv1e54qmul0', 0, NULL),
(105, 81, 1, 8, '2026-04-29', '16:30:00', '2026-04-24 21:05:31', 'ANULADA LOCAL', NULL, 'A', NULL, 0, NULL),
(106, 81, 1, 8, '2026-04-29', '17:10:00', '2026-04-24 21:07:09', 'ANULADA LOCAL', NULL, 'A', NULL, 0, NULL),
(107, 83, 2, 8, '2026-04-27', '10:30:00', '2026-04-25 17:50:19', 'ANULADA WEB', NULL, NULL, 'hevbngu6fe1321iu643j8pp3nc', 0, NULL),
(108, 83, 1, 8, '2026-04-27', '10:30:00', '2026-04-25 17:54:14', 'ANULADA WEB', NULL, NULL, 'vjpjle9onuddm7r64sajjglhoo', 0, NULL),
(109, 65, 1, 8, '2026-04-27', '11:00:00', '2026-04-25 18:31:00', 'ANULADA LOCAL', NULL, 'A', '11022j6cq9f1bos6914kd5f24o', 0, NULL),
(110, 65, 2, 8, '2026-04-27', '12:00:00', '2026-04-25 18:32:52', 'ANULADA LOCAL', NULL, 'A', 'to40qmrhpejncvif3ial3otn5o', 0, NULL),
(111, 84, 1, 8, '2026-04-27', '12:45:00', '2026-04-25 21:38:32', 'ANULADA LOCAL', NULL, 'A', '5mlnmief5k84qtnnldd8ul11pg', 0, NULL),
(112, 83, 3, 8, '2026-04-27', '11:30:00', '2026-04-25 21:46:41', 'ANULADA WEB', NULL, NULL, 'qsc9vojutokhnp9ol6sk4v25mo', 0, NULL),
(113, 65, 1, 8, '2026-04-27', '10:30:00', '2026-04-26 09:20:57', 'ANULADA LOCAL', NULL, '-', '3klatn57dgottnbicb06e5sllk', 0, NULL),
(114, 89, 1, 8, '2026-04-27', '17:30:00', '2026-04-26 09:21:40', 'COMPLETADA', 'Efectivo', NULL, 'f2t13d6p4e9s0bbfsbl1kogql0', 0, NULL),
(115, 90, 1, 8, '2026-04-27', '12:30:00', '2026-04-26 09:22:27', 'COMPLETADA', 'Efectivo', NULL, 'a5sodf10olr8nacp45d01t1t3g', 0, NULL),
(116, 91, 1, 8, '2026-04-27', '18:00:00', '2026-04-26 09:23:47', 'ANULADA LOCAL', NULL, 'a', 'a509g1j47eql9mgeamlcdgbnlc', 0, NULL),
(117, 92, 1, 8, '2026-04-27', '19:00:00', '2026-04-26 09:24:34', 'COMPLETADA', 'Efectivo', NULL, '308bnf3k39gk5nv32cee02i030', 0, NULL),
(118, 93, 1, 8, '2026-04-27', '20:00:00', '2026-04-26 09:25:39', 'COMPLETADA', 'Efectivo', NULL, 'ntnv61339fmdg0dt1sn8oa9bjk', 0, NULL),
(119, 81, 1, 8, '2026-04-29', '16:30:00', '2026-04-26 09:26:34', 'COMPLETADA', 'Tarjeta', NULL, 'vhs564g01dhma7g21frtomg5jo', 0, NULL),
(120, 81, 2, 8, '2026-04-29', '17:00:00', '2026-04-26 09:26:56', 'COMPLETADA', 'Tarjeta', NULL, 'b1cqej4vffohn8clfmssrjv9d0', 0, NULL),
(121, 60, 2, 8, '2026-04-28', '19:45:00', '2026-04-26 09:27:37', 'COMPLETADA', 'Efectivo', NULL, 'u5ab8r6m7lv7heg10kh5m5ivvo', 0, NULL),
(122, 94, 2, 8, '2026-04-30', '17:15:00', '2026-04-26 09:29:35', 'COMPLETADA', 'Tarjeta', NULL, 'b4jesejt4ffvv289dqv82jbd4s', 0, NULL),
(123, 79, 1, 8, '2026-04-30', '18:00:00', '2026-04-26 09:30:12', 'COMPLETADA', 'Tarjeta', NULL, 'ldi2qh5doedm346pi7sk58gvg0', 0, NULL),
(124, 78, 2, 8, '2026-04-30', '18:30:00', '2026-04-26 09:30:42', 'COMPLETADA', 'Efectivo', NULL, 'ok6nolc799psku15llsai5rp5k', 0, NULL),
(125, 55, 1, 8, '2026-04-30', '13:00:00', '2026-04-26 09:31:37', 'COMPLETADA', 'Efectivo', NULL, 'vs6ma69kbifmii825l5v4epjd0', 0, NULL),
(126, 56, 1, 8, '2026-05-04', '19:00:00', '2026-04-26 11:28:34', 'COMPLETADA', 'Efectivo', NULL, 'c6oil1ssn1675jjrvec34nd9h4', 0, NULL),
(127, 101, 1, 8, '2026-04-30', '19:45:00', '2026-04-26 18:42:49', 'COMPLETADA', 'Efectivo', NULL, 'ckkmmkfgkp3tadjoai73m8p6jk', 0, NULL),
(128, 102, 1, 8, '2026-04-27', '12:00:00', '2026-04-26 18:51:36', 'COMPLETADA', 'Tarjeta', NULL, 'dicuniqcbn4e9dhdcdrg4o514s', 0, NULL),
(129, 103, 1, 8, '2026-05-08', '16:30:00', '2026-04-26 21:32:35', 'COMPLETADA', 'Efectivo', NULL, 'r5a4dabct9ijvnjtdnlp45h70s', 0, NULL),
(130, 63, 1, 8, '2026-04-30', '19:15:00', '2026-04-27 07:11:44', 'COMPLETADA', 'Efectivo', NULL, 'jpu14igbdffbnp60stj6a9sjh8', 0, NULL),
(131, 58, 1, 8, '2026-04-30', '13:30:00', '2026-04-27 08:32:01', 'COMPLETADA', 'Tarjeta', NULL, '7k54b27jucjlvrlejrq5jd1mf0', 0, NULL),
(132, 100, 2, 8, '2026-04-28', '19:45:00', '2026-04-27 09:04:18', 'ANULADA LOCAL', NULL, 'mas tarde', 'lgo6e6t9d569gpnnj45q46p5k4', 0, NULL),
(133, 105, 3, 8, '2026-04-30', '17:00:00', '2026-04-27 12:41:02', 'COMPLETADA', 'Efectivo', NULL, 'r3vpnmutov1cmmrqeo58u18vh4', 0, NULL),
(134, 106, 1, 8, '2026-04-28', '17:00:00', '2026-04-27 15:59:21', 'ANULADA WEB', NULL, NULL, '3hvkgstqge1971843f2itg7fo8', 0, NULL),
(135, 108, 1, 8, '2026-04-30', '20:15:00', '2026-04-27 17:38:51', 'COMPLETADA', 'Tarjeta', NULL, '120cps48nsfklqphvgjeaf7n8k', 0, NULL),
(136, 106, 1, 8, '2026-04-28', '18:00:00', '2026-04-27 20:40:54', 'COMPLETADA', 'Tarjeta', NULL, 'qbc2crphvqni9l7d4b32mlbeb0', 0, NULL),
(137, 110, 1, 8, '2026-04-30', '16:30:00', '2026-04-27 21:34:04', 'COMPLETADA', 'Efectivo', NULL, '0tqpkpu7u8m445u7qr80b33cfs', 0, NULL),
(138, 113, 2, 8, '2026-05-06', '18:00:00', '2026-04-28 10:55:26', 'COMPLETADA', 'Efectivo', NULL, '3incm3ttqr9uff4l6b7sqjnq7o', 0, NULL),
(139, 114, 1, 8, '2026-04-29', '12:15:00', '2026-04-28 11:06:17', 'COMPLETADA', 'Efectivo', NULL, 'qb2j89iokpkis9e98shjsvvu70', 0, NULL),
(140, 115, 2, 8, '2026-05-06', '18:45:00', '2026-04-28 11:11:46', 'COMPLETADA', 'Efectivo', NULL, 'l0kiohhn684de18fvdk33980kc', 0, NULL),
(141, 116, 3, 8, '2026-04-30', '14:00:00', '2026-04-28 12:07:49', 'COMPLETADA', 'Efectivo', NULL, 'ft36o9ee64q67v6e6f8o283f9c', 0, NULL),
(142, 117, 2, 8, '2026-04-30', '15:45:00', '2026-04-28 13:12:34', 'COMPLETADA', 'Efectivo', NULL, 'k0p81kc76ckamiepqkmk4li94c', 0, NULL),
(143, 118, 1, 8, '2026-04-28', '16:30:00', '2026-04-28 13:55:42', 'COMPLETADA', 'Efectivo', NULL, 'r2hqbao9pm8v9halkoq7l0v1uc', 0, NULL),
(144, 100, 2, 8, '2026-04-28', '21:00:00', '2026-04-28 16:53:40', 'COMPLETADA', 'Efectivo', NULL, 'adoq2ov07a7snojvsbtpitsibk', 0, NULL),
(145, 119, 1, 8, '2026-04-29', '19:30:00', '2026-04-28 17:34:53', 'COMPLETADA', 'Tarjeta', NULL, '4267cg5cqooes9eda14i5msj3s', 0, NULL),
(146, 120, 3, 8, '2026-04-29', '18:30:00', '2026-04-28 19:24:55', 'COMPLETADA', 'Efectivo', NULL, '2964rrl9docs5qpo0pfdsvuo24', 0, NULL),
(147, 121, 1, 8, '2026-04-29', '18:00:00', '2026-04-28 19:26:08', 'COMPLETADA', 'Efectivo', NULL, 'uko3oubs7b508opntppg0k7qd0', 0, NULL),
(148, 123, 1, 8, '2026-04-29', '20:30:00', '2026-04-28 20:41:37', 'COMPLETADA', 'Efectivo', NULL, '94e22khnb53npr3rla4gutslh0', 0, NULL),
(149, 124, 1, 8, '2026-04-30', '11:30:00', '2026-04-28 21:07:23', 'ANULADA LOCAL', NULL, '.', 'tgab69p3nj23m2a3ims3el61v8', 0, NULL),
(150, 126, 2, 8, '2026-05-04', '16:30:00', '2026-04-29 12:21:40', 'COMPLETADA', 'Efectivo', NULL, '2or8bul91sd35ld9m8kv2cb6ug', 0, NULL),
(151, 127, 1, 8, '2026-05-08', '18:30:00', '2026-04-29 14:04:38', 'COMPLETADA', 'Efectivo', NULL, 'gio0v3br7fgvifhs7hg27p37sk', 0, NULL),
(152, 60, 1, 8, '2026-05-07', '19:30:00', '2026-04-29 18:18:03', 'ANULADA LOCAL', NULL, 'a', 'vpc2pcijgrgva2gavmm6ps3qhc', 0, NULL),
(153, 116, 2, 8, '2026-05-08', '17:45:00', '2026-04-29 18:20:18', 'COMPLETADA', 'Tarjeta', NULL, 'a52tmn3augh47o3sin87cvfvqk', 0, NULL),
(154, 111, 1, 8, '2026-05-08', '19:00:00', '2026-04-29 18:21:18', 'ANULADA LOCAL', NULL, 'j', 'ehfb6050jli77mo2ujsgm5l48g', 0, NULL),
(155, 78, 2, 8, '2026-05-07', '18:00:00', '2026-04-29 18:22:13', 'COMPLETADA', 'Efectivo', NULL, '9p7or8913629td6153gos0daoc', 0, NULL),
(156, 55, 1, 8, '2026-05-07', '12:30:00', '2026-04-29 18:22:54', 'COMPLETADA', 'Efectivo', NULL, 'n3b5mv4361tdv9rgsouuc3ss40', 0, NULL),
(157, 129, 2, 8, '2026-04-30', '12:00:00', '2026-04-30 06:28:03', 'COMPLETADA', 'Efectivo', NULL, 'v4n24hpn7h8qbnctv6kn9boa38', 0, NULL),
(158, 130, 2, 8, '2026-04-30', '10:30:00', '2026-04-30 08:08:58', 'COMPLETADA', 'Tarjeta', NULL, '4k7ac25tt1ora8kmneveglck1s', 0, NULL),
(159, 75, 1, 8, '2026-05-09', '12:00:00', '2026-04-30 08:13:09', 'PENDIENTE', NULL, NULL, 'l0pigmdmb05brsffq99ttqlidk', 0, NULL),
(160, 128, 1, 8, '2026-04-30', '14:30:00', '2026-04-30 09:31:18', 'COMPLETADA', 'Efectivo', NULL, 'n2nrq190dlpoup2nvdi3bsrqu8', 0, NULL),
(161, 133, 1, 8, '2026-05-08', '20:00:00', '2026-04-30 11:43:51', 'COMPLETADA', 'Efectivo', NULL, '08htb098q12f2m4heqemu4ocpo', 0, NULL),
(162, 128, 1, 8, '2026-05-05', '10:30:00', '2026-04-30 12:43:25', 'ANULADA LOCAL', NULL, 'A', 'adapkrql69euma7pe1bec1cjog', 0, NULL),
(163, 104, 2, 8, '2026-05-14', '18:00:00', '2026-04-30 15:30:56', 'PENDIENTE', NULL, NULL, 'vdg9cvg1epgsbs90c2g95moiho', 0, NULL),
(164, 135, 2, 8, '2026-05-04', '12:00:00', '2026-04-30 20:01:19', 'COMPLETADA', 'Efectivo', NULL, '0pkj6dhd52ds99t5r07gvruacg', 0, NULL),
(165, 88, 3, 8, '2026-08-03', '10:30:00', '2026-05-01 07:35:55', 'ANULADA WEB', NULL, NULL, 'nri1lbri81srt61g0tfdd40c28', 0, NULL),
(166, 137, 1, 8, '2026-05-04', '18:15:00', '2026-05-01 13:30:54', 'COMPLETADA', 'Tarjeta', NULL, 'p56pjskcvb37fitsn587t9rna0', 0, NULL),
(167, 138, 1, 8, '2026-05-06', '11:30:00', '2026-05-01 13:37:47', 'ANULADA LOCAL', NULL, 'A', 's23leib8dmv4qlvsm41h17rmuc', 0, NULL),
(168, 139, 1, 8, '2026-05-04', '11:00:00', '2026-05-01 13:38:57', 'COMPLETADA', 'Efectivo', NULL, 'n6mmo13u3rlbadt5lnmvemkg1s', 0, NULL),
(169, 140, 1, 8, '2026-05-05', '19:30:00', '2026-05-02 09:27:54', 'COMPLETADA', 'Efectivo', NULL, '92241opip866h2nj74nid2i0mo', 0, NULL),
(170, 95, 1, 8, '2026-05-05', '20:00:00', '2026-05-02 12:38:15', 'COMPLETADA', 'Efectivo', NULL, 's9gpk38o9n3h1a5vskqchka4u0', 0, NULL),
(171, 142, 1, 8, '2026-05-05', '20:30:00', '2026-05-02 12:43:53', 'COMPLETADA', 'Efectivo', NULL, 'gtap73ekr0gtk0fqabk5de17m4', 0, NULL),
(172, 141, 2, 8, '2026-05-07', '13:00:00', '2026-05-02 12:51:51', 'ANULADA LOCAL', NULL, 'N', 'qqeuamebps7rlg7jhd3t6rtigc', 0, NULL),
(173, 144, 1, 8, '2026-05-07', '16:30:00', '2026-05-02 17:41:44', 'COMPLETADA', 'Efectivo', NULL, 'usr1e5ihj9us0d7lq5jclr85k0', 0, NULL),
(174, 83, 2, 8, '2026-05-11', '18:45:00', '2026-05-02 20:59:36', 'ANULADA LOCAL', NULL, 'H', 'a2vim2chab0ceppcst6jdffsn4', 0, NULL),
(175, 83, 1, 8, '2026-05-11', '18:00:00', '2026-05-02 21:01:23', 'ANULADA LOCAL', NULL, 'A', 'q60jr8dheufcqmkh1fqj1okfjo', 0, NULL),
(176, 83, 1, 8, '2026-05-11', '16:30:00', '2026-05-02 21:04:42', 'ANULADA LOCAL', NULL, 'S', 'si0m6c3i1ve86koftj3peau46g', 0, NULL),
(177, 83, 2, 8, '2026-05-11', '18:00:00', '2026-05-02 21:07:45', 'ANULADA LOCAL', NULL, '1', 'ef6tjhm0t01224uvic1pk7bg98', 0, NULL),
(178, 83, 1, 8, '2026-05-11', '18:00:00', '2026-05-02 21:08:13', 'ANULADA LOCAL', NULL, 'J', 'k6niui5c8j4pupspi2qjkcnm1o', 0, NULL),
(179, 145, 2, 8, '2026-05-07', '17:15:00', '2026-05-03 07:41:29', 'COMPLETADA', 'Efectivo', NULL, 's28uk666b7tsh4ne4u418g7p00', 0, NULL),
(181, 146, 1, 8, '2026-05-08', '19:00:00', '2026-05-03 13:41:49', 'COMPLETADA', 'Efectivo', NULL, 'k1t6890nd8mhfrms1urbmlf3c0', 0, NULL),
(182, 147, 1, 8, '2026-05-07', '18:45:00', '2026-05-03 13:55:08', 'COMPLETADA', 'Tarjeta', NULL, 'oa218ivl6gkfld1d5a8fu0dst8', 0, NULL),
(183, 101, 1, 8, '2026-05-06', '14:00:00', '2026-05-03 15:01:43', 'COMPLETADA', 'Efectivo', NULL, 't7jas2pahionebqkhufr5ra9o4', 0, NULL),
(184, 148, 1, 8, '2026-05-05', '11:30:00', '2026-05-03 18:03:31', 'COMPLETADA', 'Efectivo', NULL, 'rmoa5d42cndoob4aiunpavtda4', 0, NULL),
(185, 149, 1, 8, '2026-05-05', '16:30:00', '2026-05-03 20:32:27', 'COMPLETADA', 'Efectivo', NULL, 'oce4lj8t0c67ea7o05o39s1914', 0, NULL),
(186, 43, 1, 8, '2026-05-25', '18:30:00', '2026-05-03 20:52:29', 'ANULADA WEB', NULL, NULL, 'truki39mv67l4jl33ihe4mmjus', 0, NULL),
(187, 43, 2, 8, '2026-05-25', '16:30:00', '2026-05-03 20:52:54', 'ANULADA WEB', NULL, NULL, 'nukfm3fmct1u6e41eo95qtleqs', 0, NULL),
(188, 150, 1, 8, '2026-05-05', '19:00:00', '2026-05-04 06:51:21', 'COMPLETADA', 'Efectivo', NULL, 't35bkdodtmjcofhs0adj9h5fr4', 0, NULL),
(189, 151, 1, 8, '2026-05-04', '12:45:00', '2026-05-04 09:04:47', 'COMPLETADA', 'Efectivo', NULL, 'hviogqsv33ppvdm2o3u56bfj4o', 0, NULL),
(190, 152, 1, 8, '2026-05-05', '12:00:00', '2026-05-04 09:08:01', 'ANULADA LOCAL', NULL, 'a', '78c1ej8qda4hl1m1bbmpo4v7go', 0, NULL),
(191, 153, 1, 8, '2026-05-04', '13:15:00', '2026-05-04 09:59:42', 'COMPLETADA', 'Efectivo', NULL, 'e6vhgitlr8cvaop98fjnm3jee0', 0, NULL),
(192, 154, 1, 8, '2026-05-06', '11:30:00', '2026-05-04 11:59:48', 'ANULADA WEB', NULL, NULL, 'val8493s23h22c0u1c5fvfup6g', 0, NULL),
(193, 155, 1, 8, '2026-05-08', '19:30:00', '2026-05-04 12:38:08', 'COMPLETADA', 'Efectivo', NULL, '5e7643mi756tkfg9o0pu949vd4', 0, NULL),
(194, 156, 2, 8, '2026-05-05', '17:00:00', '2026-05-04 12:51:38', 'COMPLETADA', 'Efectivo', NULL, '0dubaa24d8h51q1jk37t8j16p0', 0, NULL),
(195, 157, 2, 8, '2026-05-05', '17:45:00', '2026-05-04 15:34:02', 'ANULADA LOCAL', NULL, 'pr\n', 'pa46p98kvn8hi1789b92032r14', 0, NULL),
(196, 158, 1, 8, '2026-05-05', '12:30:00', '2026-05-04 15:36:05', 'COMPLETADA', 'Efectivo', NULL, 'hlgk254suqgq924hcd9k166klk', 0, NULL),
(197, 61, 1, 8, '2026-05-07', '19:45:00', '2026-05-04 18:16:38', 'COMPLETADA', 'Efectivo', NULL, 'kitujvijsj54r8v3rgft39t860', 0, NULL),
(198, 159, 1, 8, '2026-05-06', '17:30:00', '2026-05-04 19:52:36', 'ANULADA WEB', NULL, NULL, '7d3mitthbtjersu0nucukpf2sc', 0, NULL),
(199, 58, 1, 8, '2026-05-08', '11:00:00', '2026-05-04 19:54:32', 'COMPLETADA', 'Efectivo', NULL, '7dksbgsg0v9mc9aksslupljg6g', 0, NULL),
(200, 154, 1, 8, '2026-05-07', '12:00:00', '2026-05-05 00:01:10', 'COMPLETADA', 'Efectivo', NULL, 'hjbigdecbh2ssfn69670mvl7ak', 0, NULL),
(201, 160, 1, 8, '2026-05-07', '11:30:00', '2026-05-05 09:25:33', 'COMPLETADA', 'Efectivo', NULL, '0ickbeuo8rqoek5uf75vgdlbqo', 0, NULL),
(202, 161, 1, 8, '2026-05-05', '12:00:00', '2026-05-05 09:31:36', 'COMPLETADA', 'Efectivo', NULL, 'k6t3snd8o0s757328q33pr54mc', 0, NULL),
(203, 162, 2, 8, '2026-05-05', '14:00:00', '2026-05-05 11:13:21', 'COMPLETADA', 'Tarjeta', NULL, 'cj1t48g8i6v9d921d96nmsk55s', 0, NULL),
(204, 152, 1, 8, '2026-05-06', '12:00:00', '2026-05-05 11:16:49', 'COMPLETADA', 'Efectivo', NULL, 'nnnj9l25qfuuqkev6pt99a4iio', 0, NULL),
(205, 159, 1, 8, '2026-05-05', '18:30:00', '2026-05-05 14:42:18', 'COMPLETADA', 'Efectivo', NULL, 'kf28iro8if15fktjh5hhm49bj0', 0, NULL),
(206, 163, 1, 8, '2026-05-11', '18:30:00', '2026-05-05 18:20:09', 'ANULADA WEB', NULL, NULL, 'eui6drp9evbp3mprd83nvpr9vk', 0, NULL),
(207, 163, 1, 8, '2026-05-11', '19:00:00', '2026-05-05 18:21:07', 'ANULADA WEB', NULL, NULL, 'eak0ava8haeqc6m4d2il8da8j4', 0, NULL),
(208, 163, 1, 8, '2026-05-06', '16:30:00', '2026-05-05 19:42:50', 'COMPLETADA', 'Tarjeta', NULL, 'ks3mg3km3rehhqaa8ogg5vmb2k', 0, NULL),
(209, 164, 1, 8, '2026-05-06', '20:15:00', '2026-05-05 19:44:03', 'COMPLETADA', 'Tarjeta', NULL, 'sbntac03k5tsp7b7tj568q8ukk', 0, NULL),
(210, 165, 1, 8, '2026-05-08', '20:30:00', '2026-05-05 19:47:14', 'COMPLETADA', 'Efectivo', NULL, 'u3tmpfd2tcjafndfh4ivbja314', 0, NULL),
(211, 166, 1, 8, '2026-05-13', '19:15:00', '2026-05-05 21:08:53', 'PENDIENTE', NULL, NULL, 's1e8phgs17gbqhhogbgt36astc', 0, NULL),
(212, 167, 1, 8, '2026-05-06', '17:00:00', '2026-05-05 21:30:33', 'COMPLETADA', 'Efectivo', NULL, 't36g2dd5qt0u4auqp55gnkudio', 0, NULL),
(213, 163, 1, 8, '2026-05-09', '10:30:00', '2026-05-06 00:16:02', 'ANULADA LOCAL', NULL, 'No', 'p9ftmdccajvpqgofijpiispku8', 0, NULL),
(214, 168, 2, 8, '2026-05-15', '16:00:00', '2026-05-06 04:25:56', 'PENDIENTE', NULL, NULL, 'vi0li9vsv4jaun6a02s3lklikk', 0, NULL),
(215, 169, 2, 8, '2026-05-07', '20:15:00', '2026-05-06 06:43:50', 'COMPLETADA', 'Efectivo', NULL, 'n74ca67pkajis4v8f41c2lrcmc', 0, NULL),
(216, 163, 1, 8, '2026-05-09', '10:30:00', '2026-05-06 07:16:54', 'PENDIENTE', NULL, NULL, 'm5dupvi1ladim2rh0otu16bf74', 0, NULL),
(217, 163, 1, 8, '2026-05-09', '11:00:00', '2026-05-06 07:17:13', 'PENDIENTE', NULL, NULL, '9qrrvinppd1324tu9k63a3ujis', 0, NULL),
(218, 170, 1, 8, '2026-05-06', '17:30:00', '2026-05-06 07:57:33', 'COMPLETADA', 'Efectivo', NULL, 'nj1ga3tbq9ngria56mkh0hcvt4', 0, NULL),
(219, 60, 1, 8, '2026-05-07', '19:15:00', '2026-05-06 08:55:48', 'COMPLETADA', 'Efectivo', NULL, 'n7d2l1lut88ec601kkck96d9b4', 0, NULL),
(220, 60, 2, 8, '2026-05-13', '19:45:00', '2026-05-06 09:00:15', 'PENDIENTE', NULL, NULL, 'a3a2ahtfk6fnc9abgv65cqghac', 0, NULL),
(221, 111, 1, 8, '2026-05-15', '18:15:00', '2026-05-06 09:01:48', 'PENDIENTE', NULL, NULL, '42odduat7ij2f0n2if0j0icacs', 0, NULL),
(222, 116, 3, 8, '2026-05-15', '18:00:00', '2026-05-06 09:02:20', 'PENDIENTE', NULL, NULL, 'aqrp7ce618b7l0pu92a5qu3ctg', 0, NULL),
(223, 75, 1, 8, '2026-05-15', '16:45:00', '2026-05-06 09:03:48', 'PENDIENTE', NULL, NULL, 'g7ofkutu8pfbq5vdfpit87jgi8', 0, NULL),
(224, 55, 1, 8, '2026-05-14', '12:30:00', '2026-05-06 09:04:59', 'PENDIENTE', NULL, NULL, 'r6ivbng7phmk2h85mvp5h0l7b0', 0, NULL),
(225, 56, 1, 8, '2026-05-11', '19:00:00', '2026-05-06 09:11:49', 'PENDIENTE', NULL, NULL, 'ohu367l72j47kipkhu7lrbpb0c', 0, NULL),
(226, 78, 2, 8, '2026-05-14', '19:30:00', '2026-05-06 09:12:43', 'PENDIENTE', NULL, NULL, 't0n0i8en52eehtk62054j8kjmo', 0, NULL),
(227, 43, 2, 8, '2026-05-14', '17:20:00', '2026-05-06 09:21:57', 'ANULADA WEB', NULL, NULL, '3hdg885jo5vlg1m3kh5trnne3g', 0, NULL),
(228, 43, 2, 8, '2026-05-13', '17:20:00', '2026-05-06 09:22:51', 'ANULADA WEB', NULL, NULL, '2oafe24bbra8bn8odcmt46lo70', 0, NULL),
(229, 171, 2, 8, '2026-05-06', '12:30:00', '2026-05-06 09:42:47', 'COMPLETADA', 'Tarjeta', NULL, 'qlhpk1vq3tam979d1sgh0u38ls', 0, NULL),
(230, 43, 2, 8, '2026-05-06', '13:10:00', '2026-05-06 09:44:03', 'ANULADA LOCAL', NULL, 'no', '4dv80r92ko73nou4bsid0be04k', 0, NULL),
(231, 173, 1, 8, '2026-05-06', '19:25:00', '2026-05-06 15:34:15', 'COMPLETADA', 'Efectivo', NULL, 'nr1pt7kmev5tjg53fs6vq1i6i8', 0, NULL),
(232, 175, 2, 8, '2026-05-06', '20:45:00', '2026-05-06 17:31:46', 'COMPLETADA', 'Efectivo', NULL, 'ld6grbmos29fpn40hesd6pptgk', 0, NULL),
(233, 175, 2, 8, '2026-05-15', '20:00:00', '2026-05-06 19:36:05', 'PENDIENTE', NULL, NULL, '4ibcmfnfbuf8t14d77li7e06fs', 0, NULL),
(234, 176, 1, 8, '2026-05-18', '10:30:00', '2026-05-06 19:38:09', 'PENDIENTE', NULL, NULL, '4q3dj5sl463qrsm21td0jftfos', 0, NULL),
(235, 154, 1, 8, '2026-05-19', '11:30:00', '2026-05-06 19:40:21', 'PENDIENTE', NULL, NULL, '9b9hj87t9nhn723i0ol2j4vc5k', 0, NULL),
(236, 177, 1, 8, '2026-05-07', '10:30:00', '2026-05-06 21:22:30', 'COMPLETADA', 'Efectivo', NULL, 'f94p5d4b1g8ducabklt48u78m0', 0, NULL),
(237, 178, 1, 8, '2026-05-09', '12:30:00', '2026-05-07 09:15:58', 'PENDIENTE', NULL, NULL, '64ok6t32oummm0jgb5p5hnc7mo', 0, NULL),
(238, 179, 1, 8, '2026-05-09', '11:30:00', '2026-05-07 09:24:23', 'PENDIENTE', NULL, NULL, 'ulh8odfh8pfrkereocf4outh88', 0, NULL),
(239, 124, 1, 8, '2026-05-08', '12:30:00', '2026-05-07 09:24:47', 'COMPLETADA', 'Tarjeta', NULL, '8ri704qt63tr5qcictllpepo5s', 0, NULL),
(240, 180, 1, 8, '2026-05-09', '13:00:00', '2026-05-07 10:36:02', 'PENDIENTE', NULL, NULL, 'ds6hjvc5jce83qq0g66mel2rm8', 0, NULL),
(241, 109, 2, 8, '2026-05-14', '20:10:00', '2026-05-07 15:30:23', 'PENDIENTE', NULL, NULL, 'ocnrs9r4hri79leqm7jldbmbm8', 0, NULL),
(242, 182, 1, 8, '2026-05-08', '12:00:00', '2026-05-07 17:14:12', 'COMPLETADA', 'Tarjeta', NULL, 'v82thbl353r9bpcqjdo5mlgf84', 0, NULL),
(243, 183, 1, 8, '2026-05-08', '11:30:00', '2026-05-07 18:25:35', 'COMPLETADA', 'Efectivo', NULL, '6clia34dunkn287vh3umpm1kqg', 0, NULL),
(244, 181, 1, 8, '2026-05-08', '13:00:00', '2026-05-07 18:32:21', 'ANULADA LOCAL', NULL, '13:00', 'f4q7c0367guncirdq5rhfpjf3c', 0, NULL),
(245, 96, 1, 8, '2026-05-08', '17:00:00', '2026-05-07 19:49:21', 'ANULADA LOCAL', NULL, 'aa', 'i1oc56gkldo5i38qi0pc4f12po', 0, NULL),
(246, 184, 1, 8, '2026-05-08', '16:00:00', '2026-05-07 19:52:51', 'COMPLETADA', 'Efectivo', NULL, 'rlliq06854hgp4r1kg8kpfjj0o', 0, NULL),
(247, 185, 1, 8, '2026-05-09', '14:00:00', '2026-05-07 21:12:23', 'PENDIENTE', NULL, NULL, '7lc3meueinatedvco2japq3umo', 0, NULL),
(248, 65, 1, 8, '2026-05-08', '10:30:00', '2026-05-07 21:28:05', 'ANULADA LOCAL', NULL, '10:30', '4v6o51kubkpbm42b3hmr6ne2ig', 0, NULL),
(249, 102, 1, 8, '2026-05-08', '13:30:00', '2026-05-08 10:31:57', 'COMPLETADA', 'Efectivo', NULL, 'c0nduopg1vc9puulk50mou3nq8', 0, NULL),
(250, 187, 1, 8, '2026-05-09', '14:30:00', '2026-05-08 19:03:20', 'PENDIENTE', NULL, NULL, 'csltbmufhb440qgprjg7t4u8d4', 0, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `servicios`
--

CREATE TABLE `servicios` (
  `id` int NOT NULL,
  `nombre` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `icono` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `precio` decimal(10,2) NOT NULL,
  `duracion_min` int NOT NULL,
  `activo` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `servicios`
--

INSERT INTO `servicios` (`id`, `nombre`, `descripcion`, `icono`, `precio`, `duracion_min`, `activo`) VALUES
(1, 'Corte', 'Corte limpio y preciso para hombre o niño. Ideal para el día a día: rápido, ordenado y adaptado a tu estilo.', 'corte_clasico.svg', 10.00, 30, 1),
(2, 'Corte + Barba', 'Corte de pelo + perfilado de barba con cuchilla. Todo en una sola cita: pelo impecable y barba definida, con acabado profesional.', 'corte_barba.svg', 14.00, 45, 1),
(3, 'Arreglo de Barba', 'Perfilado completo de barba con cuchilla. Definimos contornos.', 'arreglo_barba.svg', 6.00, 15, 1),
(5, 'Decoloración', 'Aclarado suave del vello facial o corporal. Ideal para cejas, patillas o vellos finos. Resultado natural y sin irritación.', 'decoloracion.svg', 70.00, 90, 0),
(6, 'Mechas', 'Mechas naturales o de contraste. Iluminamos tu look con reflejos personalizados: californianas, babylights o mechas marcadas.', 'mechas.svg', 40.00, 200, 0),
(7, 'Servicio VIP', 'Reserva este servicio y disfruta de una experiencia premium: corte o color personalizado, masaje capilar relajante, tratamiento hidratante y atención 100% dedicada. Ideal para regalarte un rato de relax o prepararte para una ocasión especial.', 'servicio_vip.svg', 35.00, 50, 0),
(11, 'corte niño', 'Corte para menores de 10 años', 'arreglo_barba.svg', 10.00, 30, 0),
(129, 'Corte rapido', 'Corte limpio y preciso para hombre', 'corte.svg', 8.00, 15, 0),
(130, 'Corte rapido', 'Corte limpio y preciso para hombre', 'corte.svg', 8.00, 15, 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int NOT NULL,
  `usuario` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `activo` tinyint(1) NOT NULL DEFAULT '0',
  `token_activacion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_activacion` datetime DEFAULT NULL,
  `rol` enum('usuario','empleado','admin') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'usuario',
  `telefono` varchar(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_nacimiento` date NOT NULL,
  `generado` enum('local','web') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'web'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `usuario`, `nombre`, `email`, `password_hash`, `ip_address`, `created_at`, `activo`, `token_activacion`, `fecha_activacion`, `rol`, `telefono`, `fecha_nacimiento`, `generado`) VALUES
(40, 'radragon.rad', 'rafa', 'radragon.rad@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$ZjdrLjdqYkVVaWxUQjZyUw$05sxw24FNYXmW7+jqSh5QGW7uiB/FSRfOKIvxvRmKS8', '213.194.148.52', '2026-02-25 10:35:14', 1, NULL, NULL, 'admin', '677377938', '1977-11-14', 'web'),
(43, 'rubeng123455', 'Ruben gutierrez ibañez', 'rubeng123455@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$L09SU3pLWVFzd1JQWHVpVA$a6JJ3RH1JeaDAWQibkKGpbEiHK/Aa7x92MatX84N0JM', '79.116.150.166', '2026-02-26 17:06:59', 1, NULL, NULL, 'admin', '657553377', '1999-02-21', 'web'),
(55, 'alex.perejon52', 'Alejandro perejon torres', 'alex.perejon52@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$bER5cHBUTVBRWmNDVm0wLw$NLalGJoRCiHrfrVS8bMmgMtecAoD8DaIPDIitgORjiE', '46.6.203.19', '2026-04-05 18:38:29', 1, NULL, '2026-04-05 20:39:30', 'usuario', '603191178', '1999-01-06', 'web'),
(56, 'jperezfernandez981', 'Joaquin Perez Fernandez ', 'Jperezfernandez981@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$SUt4NXlmZTRMUndqL0huWA$mE91tVZQjfHTERkufTIpObhHtULJzRZfcvfVv34F9SI', '31.4.223.160', '2026-04-05 18:43:05', 1, NULL, '2026-04-05 20:43:42', 'usuario', '666125383', '1999-01-17', 'web'),
(58, 'miguelestevez039', 'Miguel Estévez galan', 'miguelestevez039@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$RnFFZDVRUldqcmpVMlplYw$RAtYy0o/RXQK25b8hGu1JxiT8iGpvfjRt22OsjE1T4w', '31.4.199.37', '2026-04-06 09:51:49', 1, NULL, NULL, 'usuario', '692322164', '2005-12-03', 'web'),
(59, 'mcoskar2018', 'Oscar gregorio carmona ponce', 'mcoskar2018@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$eXRvdWNWVk1xMUNZMnlSZg$uChhdfwFFWhv7orP7UdY0EadNE+aO50iVY5x3juQfMY', '79.117.227.238', '2026-04-06 12:21:53', 1, NULL, '2026-04-06 14:22:09', 'usuario', '625353530', '2005-11-26', 'web'),
(60, 'carlosparrenoferrete', 'Carlos Parreño', 'carlosparrenoferrete@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$UzZoSlovOEo5Nlp0RGFZaQ$ac4Wf2mk04ZYfuEr7a5jjRoELx494WII/owMUmQpvVA', '213.143.60.229', '2026-04-09 15:59:33', 1, NULL, '2026-04-09 18:09:48', 'usuario', '615221923', '1997-07-29', 'web'),
(61, 'isaac_acevedo06', 'Isaac Acevedo ', 'isaac_acevedo06@yahoo.com', '$argon2id$v=19$m=65536,t=4,p=1$VFlpMFlORWpROU9hSFhxRw$EMV7OzVjrHozJ5r3pQJqd05dzrjUkpq1zJ2c6IjOqnU', '79.116.164.146', '2026-04-09 18:30:37', 1, NULL, '2026-05-02 20:25:22', 'usuario', '656359665', '2000-02-07', 'web'),
(62, 'riejos', 'Emilio Ruiz', 'riejos@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$RFZaSHJrS1EuTkJsVVVRVg$7hlAfFSndXrL6l9MeXbqbiz1bRwJtrrN76lHrI4EWL4', '83.47.181.86', '2026-04-11 17:02:28', 1, NULL, '2026-04-11 19:04:33', 'usuario', '600950589', '1982-09-11', 'web'),
(63, 'adrianpere05', 'Adrián Perejón Torres ', 'adrianpere05@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$S2ZMdWtUQlJ2MDZBNC9zdw$3xOq064GSDmmp0QFrIu4jZezFoIaVfjr3EMP625JgqE', '81.36.198.164', '2026-04-12 10:28:32', 1, NULL, '2026-04-12 12:29:13', 'usuario', '611461981', '2005-02-18', 'web'),
(65, 'correa', 'CORREA', 'sinemail@correa', '$argon2id$v=19$m=65536,t=4,p=1$eVNvMjhiV1gvN3ZaZ3d6Zg$YoEmgVViRZVLsSGzAGRXHeQl9z47Yw61fYVEwyldCe8', '79.117.227.229', '2026-04-24 08:59:12', 1, NULL, '2026-04-24 10:59:12', 'usuario', '644789261', '2004-02-12', 'local'),
(75, 'alejandromalvar2002', 'Alejandro Malvar Rodríguez', 'alejandromalvar2002@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$SWprcUE0WjE4L0FTc2FsWg$f0h0c/N/DsJgdazPaxGOxxN3LyJGfk7fr3xuZMnEhtg', '79.117.227.241', '2026-04-24 10:37:13', 1, NULL, '2026-05-02 20:25:22', 'usuario', '627898291', '2002-10-04', 'web'),
(76, 'ruizdnieto', 'david ruiz', 'ruizdnieto@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$dWE5ZS5xeVBLU0VFUGxqQw$rfJANa2YzbkPBdqm4NhtRdD1kdNAnh2zr6NgfMJWR3M', '2.140.194.231', '2026-04-24 16:49:51', 1, NULL, '2026-04-24 19:01:50', 'usuario', '669360757', '1999-05-21', 'web'),
(78, 'javibetico2004', 'Javier barba naranjo', 'javibetico2004@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$WDh2dWMyWmFTTkdsN2Myaw$jPkcS147YtPCSLrxVCgYUwYqIG36OlJChJ9ntdxwFAE', '83.47.179.229', '2026-04-24 18:04:59', 1, NULL, '2026-04-24 21:29:58', 'usuario', '621034351', '2004-02-29', 'web'),
(79, 'santiagocabezaalonso', 'Santiago Cabeza Alonso', 'santiagocabezaalonso@iesaliscar.es', '$argon2id$v=19$m=65536,t=4,p=1$MmtJMXFMY2c0T01HRy83UQ$fkbMlDER+VKDF1pKUHgW5CAWpuK1MC/kP0IQQ2X+cyo', '85.62.149.128', '2026-04-24 20:31:30', 1, NULL, '2026-04-24 22:33:02', 'usuario', '635933210', '2011-08-24', 'web'),
(81, 'marco.lobera', 'Marco lobera ', 'fernandezlobera10@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$V2QxM0ZQaVpaWm5HbVppUA$QeX3q1z2FhsuXdFSb+4nA909j3td2STUrj7UVqIqftE', '79.117.227.253', '2026-04-24 21:05:03', 1, NULL, '2026-04-24 23:05:03', 'usuario', '608321875', '2002-12-25', 'local'),
(82, 'r.tororafa030', 'Rafa toro', 'r.tororafa030@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$cjRvdk41a2pFb3pXMUZ1RA$kH02+u+zl7jH37ZTAxq2UXTSsAfqeAXgCqn0efB4qu8', '46.6.192.112', '2026-04-25 08:50:32', 1, NULL, '2026-04-25 10:50:47', 'usuario', '633181560', '1995-05-13', 'web'),
(83, 'cuestacng', 'Nuria gil ', 'cuestacng@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$V1czVldJZWpXcHZmZHpZYg$1YNs08f0uadWAsZhaaXxYluP/Oa2kgFAOwHIOpHkXJ0', '185.13.202.154', '2026-04-25 17:49:02', 1, NULL, '2026-04-25 19:49:20', 'usuario', '664830039', '1999-01-24', 'web'),
(84, 'ivan.gutiérrez', 'Ivan Gutiérrez ', 'sinemail@ivan.gutiérrez', '$argon2id$v=19$m=65536,t=4,p=1$cVE2WUhCRUhnNndNU3FaWg$wiQp51sJOD3/OMMhAzth1bsK8mEKX52Gj5uX4cDnsJc', '79.117.100.43', '2026-04-25 18:31:45', 1, NULL, '2026-04-25 20:31:45', 'usuario', '999999999', '1900-01-01', 'local'),
(86, 'ivan.gutiérrez.ibañez', 'Ivan Gutiérrez ibañez', 'ivangutierrezfga24@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$TmxobnI5cmV5eDAzZ0ZYVA$PZUe44kZ4c5r8bkXfi2zIJdHorWCBGrXnf7ZUstETwI', '79.117.100.43', '2026-04-25 18:33:19', 1, NULL, '2026-04-25 20:33:19', 'usuario', '999999999', '1900-01-01', 'local'),
(88, 'hadesinfer', 'Rad Usuario', 'hadesinfer@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$c1lIeVJyNlpmeC9MUnJKaQ$1EXt0ZrfWUyZbW54MROJSBpPfYp1O8pbc0fSJHJuCJ4', '213.194.150.225', '2026-04-26 08:13:05', 1, NULL, '2026-04-26 10:13:23', 'usuario', '677377938', '1977-11-14', 'web'),
(89, 'tomás.entrénate', 'Tomás entrénate ', 'sinemail@tomás.entrénate', '$argon2id$v=19$m=65536,t=4,p=1$TzdMUFJUdkdhQ0x6MlZwVQ$MQEx8IZa8MhNMU/nQwDHriAMnSy89/Dk+b9y53RF2eM', '79.117.100.43', '2026-04-26 09:21:19', 1, NULL, '2026-04-26 11:21:19', 'usuario', '999999999', '1900-01-01', 'local'),
(90, 'aleman', 'Aleman', 'sinemail@aleman', '$argon2id$v=19$m=65536,t=4,p=1$cC9Na2tLdkR1ZE05OHJ5VQ$siANJzw+93MxMVAnrSPvW4WcYSwExlPqB+3NchcRM4k', '79.117.100.43', '2026-04-26 09:22:07', 1, NULL, '2026-04-26 11:22:07', 'usuario', '999999999', '1900-01-01', 'local'),
(91, 'tristancho', 'Tristancho', 'sinemail@tristancho', '$argon2id$v=19$m=65536,t=4,p=1$akRnQ0xaQkc1L0wyNEx2TA$bF5NwDWZjjploOOZP7iDMc77eA6fu1FjjkA/1Bc88Eg', '79.117.100.43', '2026-04-26 09:23:08', 1, NULL, '2026-04-26 11:23:08', 'usuario', '999999999', '1900-01-01', 'local'),
(92, 'juan.diego', 'Juan Diego ', 'sinemail@juan.diego', '$argon2id$v=19$m=65536,t=4,p=1$MEg2ZXBMRHJxQnhnV2Z6Wg$XYg/UcfiVhO+OeBHG2VL38Y4mflG3Fad7v6W5AqTQkA', '79.117.100.43', '2026-04-26 09:24:06', 1, NULL, '2026-04-26 11:24:06', 'usuario', '999999999', '1900-01-01', 'local'),
(93, 'esther.samuel.baloncesto', 'Esther Samuel baloncesto ', 'sinemail@esther.samuel.baloncesto', '$argon2id$v=19$m=65536,t=4,p=1$L0pGdjlOL0tKbmhzL3h1Nw$XgeGS1pb9ezl60mO8NUHHDZPJYdM6LNBQBnRI6MxOKg', '79.117.100.43', '2026-04-26 09:25:06', 1, NULL, '2026-04-26 11:25:06', 'usuario', '999999999', '1900-01-01', 'local'),
(94, 'queso', 'Queso', 'sinemail@queso', '$argon2id$v=19$m=65536,t=4,p=1$TFEweXpCNHM3cWFUV2ZUSA$R2nLEbKmvwmo8HKJTc0CuRowsrTuoZNQtHb8oaoIblg', '79.117.100.43', '2026-04-26 09:29:02', 1, NULL, '2026-04-26 11:29:02', 'usuario', '999999999', '1900-01-01', 'local'),
(95, 'aarongarfillol', 'Aaron Garcia Fillol', 'aarongarfillol@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$OThFdE9hNU9HQ05XZHpteg$3HMSbwwKsupRQaIvh29DP96JxlgRCkjRs5UDwfBqh+M', '46.6.181.59', '2026-04-26 12:16:18', 1, NULL, '2026-04-26 14:16:37', 'usuario', '610905272', '2005-08-25', 'web'),
(96, 'ivnagutierrezfga24', 'Ivan Gutierrez', 'ivnagutierrezfga24@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$Qjlpa3Q4OXAxaWRHaVl2UA$7zdjornTR66pID5RZrz2J1GC8Tu7Q43FA7lRuNvxS5g', '79.116.246.218', '2026-04-26 12:36:22', 1, NULL, '2026-05-02 20:25:22', 'usuario', '645325730', '2004-05-04', 'web'),
(97, 'ulisesholgado20', 'Ulises Holgado Rodriguez ', 'ulisesholgado20@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$M2VKcE81T0RSb0pCOGo4eA$xmeORgF2WxChjZ7xl6MGS/Xx52fwxLeyRFW89m7E5bg', '194.220.58.43', '2026-04-26 14:18:39', 1, NULL, '2026-05-02 20:25:22', 'usuario', '615611783', '2001-06-20', 'web'),
(98, 'holgadito20', 'ulises holgado rodriguez ', 'holgadito20@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$bnpySWtQRzlCTlhSVG1vSg$EtNeNFxORTBZkS8mD05JEcMJhM3uRmKDfP5ftZhONOo', '194.220.58.43', '2026-04-26 14:19:45', 1, NULL, '2026-04-26 16:20:01', 'usuario', '615611783', '2001-06-20', 'web'),
(99, 'malalemadrid', 'Manuel Ruiz', 'malalemadrid@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$YnhQckx3MWswRlNwLk9oWQ$wyIecYPhWgWJ3GcQ3z081th5QOzw64UuFvMtQEIRkvY', '37.26.251.83', '2026-04-26 15:31:31', 1, NULL, '2026-04-26 17:31:58', 'usuario', '623018914', '2010-10-27', 'web'),
(100, 'joseantoniotriscas', 'Jose Antonio Tristancho Castillo ', 'joseantoniotriscas@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$d1NrRVF6dlJ4L0RsR2VQMA$/npPDwbGr33SB336uUBMUesW4DXc2byNCqBf52XbmmI', '47.63.248.70', '2026-04-26 17:33:42', 1, NULL, '2026-04-26 19:33:53', 'usuario', '600011218', '2000-12-23', 'web'),
(101, 'andreszamoranomartin', 'Andrés Zamorano ', 'andreszamoranomartin@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$RmlpTWZpY3N0TmkwLm4uSg$8Kg6As7L6fQy5M0cCHuzm1y16mD3lYTfpoIR+7JtNuY', '85.52.163.241', '2026-04-26 18:39:30', 1, NULL, '2026-04-26 20:40:23', 'usuario', '678418789', '2005-08-05', 'web'),
(102, 'fernandogalangelo', 'Fernando Galan Gelo', 'fernandogalangelo@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$ODMwRXdGM1hpRWNpclBXZA$i5q1DT3qGQJSs5rEAtAKCBSHF9xjmgYHI8x3sj/VqJM', '86.127.226.30', '2026-04-26 18:40:24', 1, NULL, '2026-04-26 20:41:05', 'usuario', '640118796', '2001-03-22', 'web'),
(103, 'daviddelgadofernandezsev2001', 'David Delgado Fernández', 'daviddelgadofernandezsev2001@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$U2g1by9pOEdKejVJalB4SQ$hwCsSp548+pDx+2N20dOLSu0yTHex1WSQF27LRryXXE', '95.18.50.22', '2026-04-26 21:31:21', 1, NULL, '2026-04-26 23:31:36', 'usuario', '633750230', '2001-02-08', 'web'),
(104, 'alvarocaro93', 'Álvaro caro pineda', 'alvarocaro93@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$U2RyaVM4b1RzNGxsRUVxVA$emcQ7OUWkEBiXCAvJdqBC1UMZkJGAadGW1bJyfdXU8A', '46.6.206.253', '2026-04-27 05:34:01', 1, NULL, '2026-04-27 08:36:10', 'usuario', '691606974', '2026-04-09', 'web'),
(105, 'javier6p', 'Francisco Javier Garcia', 'javier6p@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$RDhiNjVIR1A1NXNLMi5JOQ$fmtJFBiEdpqRfX+6IZyJ3z3c1NzAB4Rm3oJA2KCuPNc', '37.26.251.60', '2026-04-27 12:03:07', 1, NULL, '2026-04-27 14:35:44', 'usuario', '605259591', '1989-08-09', 'web'),
(106, 'ivanmafutbol2012', 'Ivan Macías Alonso ', 'ivanmafutbol2012@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$Z2tNZWxnMmYwOXVKbmc4Qw$UsztxKhqVlAyKdC7l6tnu3w1Fw/R1v1ALnOJ6EBQpPc', '31.4.223.35', '2026-04-27 15:23:03', 1, NULL, '2026-04-27 17:23:55', 'usuario', '624823603', '2012-11-23', 'web'),
(107, 'josemanuelvicentev4', 'Jose manuel vicente', 'josemanuelvicentev4@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$eW9TSEx6ZlQwSFl0bURKNA$o0+T3BAjxf3VSolcP7/mebVpQZlKmVDLj2waf0FP5/U', '90.165.36.185', '2026-04-27 17:30:23', 1, NULL, '2026-04-27 19:31:13', 'usuario', '695843543', '1991-06-04', 'web'),
(108, 'rociodelarosacalderon', 'Rocio rosa', 'rociodelarosacalderon@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$dkI0MTlXQ2lySk5wVFZ0eQ$d08f9Z/j/Myfee8c1f/aAsyI5IjbQsbqa7cOBEDjyec', '90.165.36.185', '2026-04-27 17:37:27', 1, NULL, '2026-04-27 19:37:43', 'usuario', '695843543', '2005-04-27', 'web'),
(109, 'pablitord16', 'pablo Rodríguez diaz', 'pablitord16@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$UlBYaGg3TzRiNTZFSTVoRA$oeAFnbVSqY8MdpAOOz9zpuWiXa9OIB7smqgvakpm+34', '86.127.226.141', '2026-04-27 18:20:22', 1, NULL, '2026-04-27 20:20:49', 'usuario', '656430306', '1999-05-11', 'web'),
(110, 'sergio.fernánde', 'Sergio Fernánde', 'sinemail@sergio.fernánde', '$argon2id$v=19$m=65536,t=4,p=1$T1YwZS4zT3RPT0dRS25IYg$T9XxlvbjwqG7+TKx0hEX4S+kYD3C2bc5mnUgGEljVgM', '79.117.227.253', '2026-04-27 21:33:46', 1, NULL, '2026-04-27 23:33:46', 'usuario', '999999999', '1900-01-01', 'local'),
(111, 'sergiofdezsj2001', 'Sergio Fdez', 'sergiofdezsj2001@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$aHdPVXZYa1ZqUWZmLld2bQ$TCgbofR/aYmp+evQx+ubuZGgLGbl6nDyqn7Ze4N6Vz4', '2.140.192.48', '2026-04-28 04:56:47', 1, NULL, '2026-04-28 06:56:59', 'usuario', '627710725', '2001-10-29', 'web'),
(112, 'lobera', 'lobera', 'sinemail@lobera', '$argon2id$v=19$m=65536,t=4,p=1$RnRTc2FmN3hRZTRna084RQ$QIV3c5k9r+QpHEkGh8u87eT01gqsMbf3+GtepO/oc64', '79.117.227.229', '2026-04-28 10:48:03', 1, NULL, '2026-04-28 12:48:03', 'usuario', '999999999', '1900-01-01', 'local'),
(113, 'jorgelf10', 'Jorge Lobera Fernandez', 'jorgelf10@icloud.com', '$argon2id$v=19$m=65536,t=4,p=1$UjhGNTJONWVZMDRtcHBqdg$4MKsqVlBcBpQyHNxQWJYRbDhp9jvKI/30TieGAJWArQ', '31.4.192.93', '2026-04-28 10:52:57', 1, NULL, '2026-04-28 12:54:52', 'usuario', '608224708', '2000-09-01', 'web'),
(114, 'primo.jesus', 'primo jesus', 'sinemail@primo.jesus', '$argon2id$v=19$m=65536,t=4,p=1$YkQudDR5UjQvbzgwL1VqNw$q6vV1vFP780Tw9muG5jMV+8A6k4DjqnE3/HnNENr9h8', '79.117.227.229', '2026-04-28 11:05:52', 1, NULL, '2026-04-28 13:05:52', 'usuario', '999999999', '1900-01-01', 'local'),
(115, 'javi.amigode.queso', 'javi amigo de queso', 'sinemail@javi.amigode.queso', '$argon2id$v=19$m=65536,t=4,p=1$MnhLc20zSklwS0dYUC5aMQ$h3x8J4ndGS6Qoff9UrMz/x9ngAG/xykXzl5FZ1+sVak', '79.117.227.229', '2026-04-28 11:10:26', 1, NULL, '2026-04-28 13:10:26', 'usuario', '999999999', '1900-01-01', 'local'),
(116, 'ricardo.castilla', 'Ricardo castilla', 'ricardo.delacasalimon@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$cDdWaW1MaGZWdTZtd3BSSw$P+859uFwOmEiMAbwpbOaw4DjAPF15p7ko9hGwcq31xw', '79.117.227.229', '2026-04-28 12:06:38', 1, NULL, '2026-04-28 14:06:38', 'usuario', '999999999', '1900-01-01', 'local'),
(117, 'agustín.perejon', 'Agustín Perejon ', 'sinemail@agustín.perejon', '$argon2id$v=19$m=65536,t=4,p=1$aFBpSEQ3MkJ5NzdwU2VLeg$paZvVsm2AATrdxRxOcDKvmDcMCoMTzZcjNGgHNRbHI4', '79.117.227.253', '2026-04-28 13:10:07', 1, NULL, '2026-04-28 15:10:07', 'usuario', '999999999', '1900-01-01', 'local'),
(118, 'pepecapmany9', 'Pepe Capmany mayorga', 'pepecapmany9@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$STBaUTdYTVoydWp5YVQ5Zg$DSFrXHSVOR2YuPVxXHjtRtLilALbB2feyL/f+za5WcQ', '90.165.36.58', '2026-04-28 13:54:19', 1, NULL, '2026-04-28 15:54:43', 'usuario', '645192579', '2003-12-15', 'web'),
(119, 'jose.antonio', 'NU jose antonio ', 'sinemail@jose.antonio', '$argon2id$v=19$m=65536,t=4,p=1$U0pnclIyYm1KMFRJSEQ5Lg$l/WIWp96/FMrzWSN5ldKLrVh+7CoXZZ9dklu5J3qkaE', '79.117.227.229', '2026-04-28 17:34:25', 1, NULL, '2026-04-28 19:34:25', 'usuario', '663318155', '1900-01-01', 'local'),
(120, 'fernando.carranco', 'fernando carranco', 'sinemail@fernando.carranco', '$argon2id$v=19$m=65536,t=4,p=1$ajhpZ1RVbVRsY0g5ck51Mg$v7E1Ti1+pNKaOCQHIeB+ZMLwrkbBwiAgSYfEVPtRZeo', '79.117.227.229', '2026-04-28 19:24:37', 1, NULL, '2026-04-28 21:24:37', 'usuario', '647252496', '1900-01-01', 'local'),
(121, 'miguel', 'miguel ', 'sinemail@miguel', '$argon2id$v=19$m=65536,t=4,p=1$Tm5wR2RoMWwwdk1jYk53SQ$lKEUZAZxTTxbSkzx8wOBWrETG2ALx/XQw6bzlGw+Rrg', '79.117.227.229', '2026-04-28 19:25:43', 1, NULL, '2026-04-28 21:25:43', 'usuario', '660625240', '1900-01-01', 'local'),
(122, 'javielpro2008', 'Francisco Javier Sanchez Moreno', 'javielpro2008@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$QWJuMk1hZENmWVUydENuUw$m7OTlFl5eNeGIz5pykSR0sAqRTm2cqVNekO2zLVfcsY', '77.230.18.8', '2026-04-28 20:37:26', 1, NULL, '2026-05-02 20:25:22', 'usuario', '622678812', '2008-11-03', 'web'),
(123, 'franciscojaviersanchezmoreno', 'Francisco Javier', 'franciscojaviersanchezmoreno@iesaliscar.es', '$argon2id$v=19$m=65536,t=4,p=1$U0dPZHFkYk9XckpuN0syTA$VYuTfOFyN5RFdVjskKgcqOK7juRQHJ1hogjN3ODzJIA', '77.230.18.8', '2026-04-28 20:39:18', 1, NULL, '2026-04-28 22:39:39', 'usuario', '622678812', '2008-11-03', 'web'),
(124, 'marcospedrosagarcia', 'Marcos pedrosa garcia', 'marcospedrosagarcia@iesaliscar.es', '$argon2id$v=19$m=65536,t=4,p=1$YUdELmlVTHhaWURtV0pYSw$ENCMSiOifa1yhpI3ZndJbXg8dlM7oF1ZWzWVoDVRbDc', '95.18.67.30', '2026-04-28 20:57:14', 1, NULL, '2026-04-29 07:41:19', 'usuario', '632108753', '2009-09-28', 'web'),
(125, 'samuelaragonponce', 'Samuel Aragon ponce ', 'samuelaragonponce@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$TXA2VlVPc05LWk9ZaGk0eg$fsghMenW/Gt6zgxxZnOHumNQedCXpzbJ0b1zLadBZxw', '46.6.180.145', '2026-04-28 21:07:11', 1, NULL, '2026-04-28 23:09:13', 'usuario', '600480255', '2008-08-27', 'web'),
(126, 'manuelhomeramos', 'Manuel Suárez Reina', 'manuelhomeramos@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$QVcyS3REZy5BcjM0Nno3cA$hem78Id0bs8FdkTqFNBbIlaxgIO0p2p8ErEjnN46iQY', '87.218.208.95', '2026-04-29 12:05:06', 1, NULL, '2026-04-29 14:05:48', 'usuario', '633402208', '2005-05-04', 'web'),
(127, 'ortizgalan2008', 'Aaron Ortiz', 'ortizgalan2008@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$cWRZeDRsV0NMd1dLZVBsSg$8FWuJE5xc0yeEAJo6YF7VssF8jAniOdzUukWYjWxz8A', '90.163.233.43', '2026-04-29 13:56:25', 1, NULL, '2026-04-29 15:56:59', 'usuario', '608292684', '2008-12-20', 'web'),
(128, 'mateo_1905', 'Mateo Suarez', 'mateo_1905@hotmail.es', '$argon2id$v=19$m=65536,t=4,p=1$M3JqZy9KUUh1T2xMZTM2VA$b1drO/PCRGCMlhWEAnsL1O6+K5pmTrwuUmrdDEUBNrA', '83.47.180.92', '2026-04-30 00:11:17', 1, NULL, '2026-04-30 15:22:06', 'usuario', '664708333', '1994-04-05', 'web'),
(129, 'onio', 'Onio', 'sinemail@onio', '$argon2id$v=19$m=65536,t=4,p=1$MzdHcUl6VnhaRFNRRS90eg$m1khM01mD4KUOP2nmGKjm6aaSjUV8evHX1f04yTN++U', '79.116.116.101', '2026-04-30 06:27:41', 1, NULL, '2026-04-30 08:27:41', 'usuario', '999999999', '1900-01-01', 'local'),
(130, 'paco', 'paco hombre vva', 'sinemail@paco', '$argon2id$v=19$m=65536,t=4,p=1$ZG5oc0pxVjJ2VUtScUcueQ$EfCkARmzd8dq55HaYE4b4ZiOAIcQwutLMJAb9/R28OE', '79.117.227.249', '2026-04-30 08:08:40', 1, NULL, '2026-04-30 10:08:40', 'usuario', '66891806', '1900-01-01', 'local'),
(131, 'alfonsofont2008', 'alfonso font ', 'alfonsofont2008@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$NnY1UUVzbUJzMEpTOGgudg$VhcASTnQp5gXYdIxieDjpa2EPqpYJaq8xue+xNNYHDg', '79.116.124.24', '2026-04-30 09:35:10', 1, NULL, '2026-04-30 15:22:02', 'usuario', '656825808', '2008-01-21', 'web'),
(132, 'jdominguezbegines', 'jose dominguez', 'jdominguezbegines@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$VFcubkEwVE1PRmh6NUo5TQ$6vBGoOqK4YhymzP3ad4LJWfTKO2SfRW7t38tcx6XYa0', '79.117.64.239', '2026-04-30 10:53:03', 1, NULL, '2026-04-30 12:53:23', 'usuario', '610085822', '2005-11-01', 'web'),
(133, 'pedrocalero080', 'Pedro Calero', 'pedrocalero080@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$UWtDY3pxeFNuUG53SWNqag$lwN585aAtX9paPT7bwMIXBTmtggf2p8AY2FIvT4h44s', '79.117.106.247', '2026-04-30 11:40:32', 1, NULL, '2026-04-30 13:40:47', 'usuario', '635843520', '2004-01-29', 'web'),
(134, 'jlcuevas96', 'José Luis Cuevas Romero', 'jlcuevas96@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$bkhpSGRoN1Y0dEg4ZTFwSw$jNaxA/9Kq0pxmHFIejgO1ahXaeLcUo5295jndQx73JE', '79.117.100.88', '2026-04-30 12:53:31', 1, NULL, '2026-04-30 14:55:06', 'usuario', '635082543', '1996-10-03', 'web'),
(135, 'santi.huevo', 'Santi huevo', 'sinemail@santi.huevo', '$argon2id$v=19$m=65536,t=4,p=1$Nm5mTWR4Vm81YnhnVlRBTQ$QzU+5frU6WJ0O3TsC0d7TrF3h+6aZaPVMyEkiE6O49U', '79.117.227.249', '2026-04-30 19:59:56', 1, NULL, '2026-04-30 21:59:56', 'usuario', '999999999', '1900-01-01', 'local'),
(136, 'alejandroperejonsilva', 'Alejandro Perejón Silva', 'alejandroperejonsilva@iesaliscar.es', '$argon2id$v=19$m=65536,t=4,p=1$ckhXQ0xFd3RNajJZaTlWMg$Ntd3IG/nWV19sqQcAyxD405qtdhjTsHLubP+HjEIWr4', '37.29.186.225', '2026-05-01 12:39:44', 1, NULL, '2026-05-02 20:25:22', 'usuario', '698965226', '2011-04-29', 'web'),
(137, 'alejandroperejonsilva65', 'Alejandro Perejón Silva', 'alejandroperejonsilva@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$VFdNVjZpR2o2S3B4OVJ5RQ$Tm0mjW4B+Irpe37NPPzkoPAQNvGDHDuB/0rcUabOBkc', '37.26.251.46', '2026-05-01 13:26:06', 1, NULL, '2026-05-01 15:28:08', 'usuario', '698965226', '2011-04-29', 'web'),
(138, 'gavi.sexy', 'Gavi sexy', 'sinemail@gavi.sexy', '$argon2id$v=19$m=65536,t=4,p=1$SS5yUGpZWmlXL3VvQWFMbQ$R75QoEEpMIG8hWhXZ6QWAIF0E+Wyw6z1yhe5W8Kwnx8', '79.116.116.101', '2026-05-01 13:37:03', 1, NULL, '2026-05-01 15:37:03', 'usuario', '999999999', '1900-01-01', 'local'),
(139, 'esnaider', 'Esnaider', 'sinemail@esnaider', '$argon2id$v=19$m=65536,t=4,p=1$ZXkvMGs2OTdPWEdJOXpBRg$6b5KKKIO6tvRXIr7vn1dqSUrpbUcwcbtvQdfq0G8ODo', '79.116.116.101', '2026-05-01 13:38:25', 1, NULL, '2026-05-01 15:38:25', 'usuario', '999999999', '1900-01-01', 'local'),
(140, 'sonia.ca1976', 'Sonia Castro Gil ', 'sonia.ca1976@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$WmYuOFEzVWhaZ1V6VnZCNA$Au5Bep1yCzlP6NId7NetvnIlOLFipP/EGQg755jhCp4', '90.167.167.155', '2026-05-02 08:40:19', 1, NULL, '2026-05-02 10:41:49', 'usuario', '625239280', '1976-01-16', 'web'),
(141, 'maurocolchero11', 'Mauro Colchero Álvarez', 'maurocolchero11@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$ZVlxUkFtVUYzcjJMcVNVQg$RCZUDL0knwW2qJQiLvTURRjUUnuzVAqUdxHehCDEhiI', '47.61.114.153', '2026-05-02 12:38:27', 1, NULL, '2026-05-02 14:40:17', 'usuario', '644975355', '2004-06-11', 'web'),
(142, 'raulverat', 'Raúl Vera', 'raulverat@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$ZFJtY3RYYkw4YzIyVndYTA$ALj/iJ7CD2TTrKd8rzfcSNs0ZQ/o45q1Att2sICKJwc', '90.167.51.250', '2026-05-02 12:41:48', 1, NULL, '2026-05-02 14:42:26', 'usuario', '644616842', '2002-08-02', 'web'),
(143, 'sarvita2003', 'Salvador Morales Álvarez', 'sarvita2003@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$RTZkV2pGTjRmY0JLb3FjNQ$DePImz1r+HF27y6pefRD/1CukLX8rPoZ+kD0Q8glxTs', '176.87.102.255', '2026-05-02 14:54:41', 1, NULL, '2026-05-02 20:25:22', 'usuario', '640053921', '2003-06-21', 'web'),
(144, 'davidnb8', 'David Navarro De Baldomero', 'davidnb8@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$dHAxVU5IV0tjQmlscU0yVQ$e0oW0RFyiDEW708X4wSvCilJ5OjrnEkWODqTF/N1HrI', '45.13.202.9', '2026-05-02 17:29:34', 1, NULL, '2026-05-02 19:32:48', 'usuario', '621214746', '2006-10-13', 'web'),
(145, 'memoriasergiogarrido', 'Sergio Garrido', 'memoriasergiogarrido@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$LjlMYkpIZDAvaU5OZDM2cw$oAWbekq6f2k7VFmOYFXvtY9FlLIkE7fTGWorfyiLiSM', '79.117.92.155', '2026-05-03 07:36:42', 1, NULL, NULL, 'usuario', '665232787', '1995-03-19', 'web'),
(146, 'angel.manuel.padre', 'Angel Manuel padre ', 'silviaplazamatoso@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$S1FZenRhaVFxYWNUTGdraA$YK+tbVvbfvwlgc7+WCXtBGqJCklts0VvOeLKHcS1/AE', '79.117.92.177', '2026-05-03 13:40:07', 1, NULL, '2026-05-03 15:40:07', 'usuario', '645572012', '1900-01-01', 'local'),
(147, 'cpiedrapineda24', 'Carlos Piedra ', 'cpiedrapineda24@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$TlR3dDV2ZG42Z0doaXlBbw$2DlzICLgjI6ul20YQcd1lxfqQA4Ra9MFH0NZ1NSxNsM', '83.47.177.219', '2026-05-03 13:53:33', 1, NULL, NULL, 'usuario', '622415243', '2007-06-09', 'web'),
(148, 'carlito88888', 'carlos montero ruiz', 'carlito88888@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$MWlBbGR4dGtXOUVmR0QyLw$ZgU5cQ0iK+SK2Xtgm85Ng9lObxN45QPU5MgB5fwFonA', '84.78.25.125', '2026-05-03 18:02:12', 1, NULL, NULL, 'usuario', '674102326', '1987-02-09', 'web'),
(149, 'manuvg963', 'Manuel Vázquez García ', 'manuvg963@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$akpUMk5HaU91YWUvQkt5RQ$k50Hu3TnCphasH0yhNxvLzCBKOV/jWLH7Qv98BIztGk', '31.4.219.144', '2026-05-03 20:31:42', 1, NULL, NULL, 'usuario', '658181764', '2007-10-23', 'web'),
(150, 'jesuz12p', 'Jesús González', 'jesuz12p@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$RFc5NVJtVzFnL0suRWQ1dw$YkAwkGWFvx3kz/seBbX/gwI25OkyMLtttgiwK013+KM', '194.224.249.140', '2026-05-04 06:22:54', 1, NULL, NULL, 'usuario', '644013171', '2005-03-21', 'web'),
(151, 'javi.chaval.de.coche', 'javi chaval de coche', 'sinemail@javi.chaval.de.coche', '$argon2id$v=19$m=65536,t=4,p=1$NzM2Lk9GVUF6aFZIYVpISQ$OC9W2FN7P97JZHuEJ7vK1U+P9VokJKnB1lK75XB5tQU', '79.117.227.249', '2026-05-04 09:04:23', 1, NULL, '2026-05-04 11:04:23', 'usuario', '999999999', '1900-01-01', 'local'),
(152, 'marialuisa.flama', 'marialuisa flama', 'sinemail@marialuisa.flama', '$argon2id$v=19$m=65536,t=4,p=1$RGFHME1PdzlPUGtTcThFTA$T9gmV+cddcJic1X4/jDkLHMEh0B4d0VpHINB87MlQR8', '79.117.227.249', '2026-05-04 09:07:37', 1, NULL, '2026-05-04 11:07:37', 'usuario', '652395829', '1900-01-01', 'local'),
(153, 'fernando', 'fernando', 'sinemail@fernando', '$argon2id$v=19$m=65536,t=4,p=1$VExoMkk0QmF2eFluVVl6Vg$WrWecAft+F9ZhBzU6PbvUWBM9dGoT9PSCwlcLY/pDYk', '79.117.227.249', '2026-05-04 09:58:53', 1, NULL, '2026-05-04 11:58:53', 'usuario', '665862134', '1900-01-01', 'local'),
(154, 'gabrielespinosaiglesias', 'Gabriel espinosa iglesias', 'gabrielespinosaiglesias@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$NGtrOVp2OXZFUy41V2IwWA$FXD3fPBtV6NHk9s9bewvlQivd/uHFILmwgVPz1OwT2Y', '81.36.201.167', '2026-05-04 11:56:04', 1, NULL, NULL, 'usuario', '672663855', '2006-10-01', 'web'),
(155, 'nunezbarbechomanuel', 'Manuel  nuñez barbecho', 'nunezbarbechomanuel@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$cm1nQWY5QlZwZnU2S01Qdg$WhuFs5Gsb1ReNE/xKti9B8XiyT6JTQuAjy8phGcTXIA', '79.116.131.113', '2026-05-04 12:35:29', 1, NULL, NULL, 'usuario', '624187830', '2012-05-13', 'web'),
(156, 'adrián.umbrete', 'Adrián umbrete', 'sinemail@adrián.umbrete', '$argon2id$v=19$m=65536,t=4,p=1$WUNwU0NGaGkzTjIyWmh4dQ$1j6r96GbaXIkjA9VoMrbZmrBxmGPB3ST5Z0xe6U4pHA', '79.117.227.253', '2026-05-04 12:49:26', 1, NULL, '2026-05-04 14:49:26', 'usuario', '999999999', '1900-01-01', 'local'),
(157, 'jose.londra', 'jose londra', 'sinemail@jose.londra', '$argon2id$v=19$m=65536,t=4,p=1$N1gvWG5LRExGU0liYVRiWQ$UJYNMzgJut3KFK4RVbUewBQfVNd7f9/kf1fIdAZaVJ4', '79.117.227.249', '2026-05-04 15:33:31', 1, NULL, '2026-05-04 17:33:31', 'usuario', '999999999', '1900-01-01', 'local'),
(158, 'victor.gaitan', 'victor gaitan', 'victormanuelgaitan@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$aE91WU5BcU5VMnJXVXpwWg$fvENVMlmFinNVuSjz2E6G+nJl93anGvAm0GhT/MFDGw', '79.117.227.249', '2026-05-04 15:35:34', 1, NULL, '2026-05-04 17:35:34', 'usuario', '650549811', '1900-01-01', 'local'),
(159, 'prodriguezlopez08', 'Pablo Rodríguez López', 'prodriguezlopez08@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$TnBjbVBqT1M2Z0Y1bEhLcA$md+zBsORNWUUJXBoYYT2RGwisx15ZsyntonJPrCWyg0', '87.223.199.205', '2026-05-04 19:46:26', 1, NULL, NULL, 'usuario', '640946837', '2004-12-30', 'web'),
(160, 'plunard27', 'Pedro Lunar', 'plunard27@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$ckNNM0Raa2FSLlZ3a3VucQ$7JVwgUlWOxbxYIY7nqIxmoKGZUATjuiQPEhfS4WLFNw', '95.18.64.110', '2026-05-05 09:20:06', 1, NULL, NULL, 'usuario', '679808891', '2001-08-27', 'web'),
(161, 'ruben2008madrid', 'Ruben madrid calero ', 'ruben2008madrid@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$M1VhdGY3SU03Tk4wc1VReg$uco3hUsKYIQtXUa48Klkj3+u1X/3JgG8KPqCHOEp/AU', '79.116.131.117', '2026-05-05 09:28:40', 1, NULL, NULL, 'usuario', '722446940', '2008-06-17', 'web'),
(162, 'juan.jamonero', 'Juan jamonero', 'sinemail@juan.jamonero', '$argon2id$v=19$m=65536,t=4,p=1$cnhob0pmcldKVU5KZDBMTA$zxldtf6C0YW62cwx3BVmXHa/dQSvCnI/jfsLl5CQYIA', '79.117.227.249', '2026-05-05 11:12:55', 1, NULL, '2026-05-05 13:12:55', 'usuario', '999999999', '1900-01-01', 'local'),
(163, 'morenoromeroandrea', 'Antonio Jose asian ', 'morenoromeroandrea@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$TW5PcVhybGRkZXNkQjBiRg$ZKV4ysy+03+uEopU1J6SnNKrDj/jwyd4gKOnDLu3yBE', '83.47.179.111', '2026-05-05 18:17:29', 1, NULL, NULL, 'usuario', '617164420', '1988-12-03', 'web'),
(164, 'carlos.airenuevo', 'carlos airenuevo', 'sinemail@carlos.airenuevo', '$argon2id$v=19$m=65536,t=4,p=1$eXExWnBkc29waVIxUFlwMA$VnKmpQ1FyUJDZy7jWzlp4x0HjlSSXcDXV8nqut5FuEM', '79.117.227.249', '2026-05-05 19:43:33', 1, NULL, '2026-05-05 21:43:33', 'usuario', '670324259', '1900-01-01', 'local'),
(165, 'luis.argentino', 'luis argentino', 'sinemail@luis.argentino', '$argon2id$v=19$m=65536,t=4,p=1$aWRVLlRSLjVPbTZKdnJZMA$dSlAk5cC3ncACvA5idCP7vRXnaa9aB+rBQYxby0Y85Y', '79.117.227.249', '2026-05-05 19:46:49', 1, NULL, '2026-05-05 21:46:49', 'usuario', '999999999', '1900-01-01', 'local'),
(166, 'javhidnav2010', 'Javier Hidalgo ', 'javhidnav2010@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$NHk2NVp5cGg5N21LN3lqNg$WaxwcTuV9lZyCBCr8bC79ZtWoJ2fg2JgX8TnJbRyZfE', '86.127.226.171', '2026-05-05 21:04:08', 1, NULL, NULL, 'usuario', '611674539', '2010-03-11', 'web'),
(167, 'ruina', 'Ruina', 'sinemail@ruina', '$argon2id$v=19$m=65536,t=4,p=1$LzNDTXJtVHpSbi9EMlFLTg$B3AFVUKqTQcacZAnXxpB7Gia5gXqmboYCmQVjMCyrss', '79.117.227.253', '2026-05-05 21:30:15', 1, NULL, '2026-05-05 23:30:15', 'usuario', '999999999', '1900-01-01', 'local'),
(168, 'j.l.barba92', 'José Lorenzo Barba', 'j.l.barba92@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$WlAvb1IxU1JOd1lBOVg0cQ$FUHgEuQa15ElUqOE7oTYfZW3qxjjYr784LOM/4bf+hY', '85.62.132.100', '2026-05-06 04:23:25', 1, NULL, NULL, 'usuario', '670766674', '1992-10-08', 'web'),
(169, 'jantmorales98', 'Jose Morales', 'jantmorales98@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$a0VLcG5NSEIuU2ZPMWxCOQ$wkQh5AkKHF+MFIj8uiHbKxFXQxk1/6/oBeJpF/AQo3g', '104.28.87.118', '2026-05-06 06:42:50', 1, NULL, NULL, 'usuario', '645850207', '1998-03-15', 'web'),
(170, 'adrián.acevedo', 'Adrián Acevedo ', 'sinemail@adrián.acevedo', '$argon2id$v=19$m=65536,t=4,p=1$WHJBUkttNE1XN2Nlak1zaw$O5MlqYAHHoK1hgmR5jTWHizwfWN1s79+FomyzgPuI3c', '79.117.227.253', '2026-05-06 07:57:01', 1, NULL, '2026-05-06 09:57:01', 'usuario', '999999999', '1900-01-01', 'local'),
(171, 'manueldelarosa3377', 'Manuel De la rosa Macías', 'manueldelarosa3377@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$aXlBMVBjQVl1NHAyQy5CdQ$KVpRa/0dA29G48FVhHvKGBdoLBSdDPLT9ffaRRaFM3Q', '37.26.251.77', '2026-05-06 09:39:31', 1, NULL, NULL, 'usuario', '643277935', '2005-03-03', 'web'),
(172, 'santyyy24b', 'santi de la Rosa Macias', 'santyyy24b@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$ZUZqRm1sbWNydXJ6ZENQZw$JNUEaG1evcIvuU7a6JCjnqvyP7+Qwax1VF7ttd/eqtM', '37.26.251.77', '2026-05-06 09:43:14', 1, NULL, NULL, 'usuario', '643277932', '2005-03-03', 'web'),
(173, 'ramirezzpulidoo', 'ANDRES RAMÍREZ', 'ramirezzpulidoo@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$NkRPQ0hiZ2VYOUpoUTVtZQ$CZDffSQR9nWFM0aWnIe7Q+q+rA/asM81cgDxgM6Papg', '139.47.69.193', '2026-05-06 15:17:17', 1, NULL, NULL, 'usuario', '667281885', '2004-09-14', 'web'),
(174, 'javimerida497', 'Javier Mérida Valladolid ', 'javimerida497@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$elNpMy5hcjZvWkczZEswUg$Cdm4j9jio+jLSQ1AuxRQmOeWkcZG+PXNj1UasA8pHZY', '31.4.150.47', '2026-05-06 16:53:05', 1, NULL, NULL, 'usuario', '698905263', '1987-08-11', 'web'),
(175, 'prieto.fer', 'prieto fer', 'sinemail@prieto.fer', '$argon2id$v=19$m=65536,t=4,p=1$NU5FQlg2ZlhTYkxiQU85aQ$7TKzqF+mGE0HMz9hIzSqYnsiHmpbWaJwLxMsfc8EcTg', '79.117.227.249', '2026-05-06 17:31:25', 1, NULL, '2026-05-06 19:31:25', 'usuario', '999999999', '1900-01-01', 'local'),
(176, 'padre.de.gavi.sexy', 'Padre de gavi sexy', 'sinemail@padre.de.gavi.sexy', '$argon2id$v=19$m=65536,t=4,p=1$TktsRlhPTDBkR3ZnUk54aw$fJNbVUqM4a2ziqslDY5g+4DNOUHiVmnwp8emXtr3cF8', '79.117.227.249', '2026-05-06 19:37:48', 1, NULL, '2026-05-06 21:37:48', 'usuario', '999999999', '1900-01-01', 'local'),
(177, 'manuelantunez78', 'Manuel Antunez', 'manuelantunez78@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$Q01Ca3RCOUNPbHlHaWdSMQ$v8ibcieiopAEZxMNmnRiLd5s/AhFHPHbTQhU6Zoo5o4', '84.78.244.243', '2026-05-06 21:21:15', 1, NULL, NULL, 'usuario', '640878428', '2011-05-26', 'web'),
(178, 'maria.jose.niño.12.años', 'maria jose niño 12 años', 'sinemail@maria.jose.niño.12.años', '$argon2id$v=19$m=65536,t=4,p=1$SS5jWnlqeFA3cklQckl4VQ$+88nsUJ+16FbMqJeESniq5y8iWCd+b/LmoH2deJXJc0', '79.117.227.249', '2026-05-07 09:15:33', 1, NULL, '2026-05-07 11:15:33', 'usuario', '999999999', '1900-01-01', 'local'),
(179, 'alejandro.niño.rubio', 'alejandro niño rubio', 'sinemail@alejandro.niño.rubio', '$argon2id$v=19$m=65536,t=4,p=1$N1Fzd05EUDRKRTZjT2tnWA$XK1FmyNWh7FM3LQgQJFqQIHpNYm5Q2UoYugtTqzANiQ', '79.117.227.249', '2026-05-07 09:23:34', 1, NULL, '2026-05-07 11:23:34', 'usuario', '635026452', '1900-01-01', 'local'),
(180, 'vazquezmurillomario', 'Mario Vazquez Murillo', 'vazquezmurillomario@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$RkhpakxLUWR1SXpxMTZoMA$afywzXYz4Vhq10vyCzOO53+IQEsdXhdQttDI7uQLCfI', '79.116.104.174', '2026-05-07 10:33:29', 1, NULL, NULL, 'usuario', '622314897', '2009-06-02', 'web'),
(181, 'isidrocastilla1', 'Isidro Castilla Gonzalez ', 'isidrocastilla1@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$TTcvZkF2QXdadGhkWmpQOQ$a1BTt2IXlNPg4aVzM8B0yEOnp9hOp4e5e6kQZBqo7wg', '79.116.247.43', '2026-05-07 14:36:32', 1, NULL, NULL, 'usuario', '648007651', '2002-07-26', 'web'),
(182, 'santicerpa64', 'Santiago Limón Cerpa', 'santicerpa64@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$MXVmb0o5QThmZE1ZSDVNQQ$Tbz2kj7QR34ciAP8vWfNdtzPw4Crl4G+/UeJIzWWBJ4', '213.194.148.214', '2026-05-07 17:13:20', 1, NULL, NULL, 'usuario', '605385791', '1996-06-12', 'web'),
(183, 'juan.espinosa', 'juan espinosa', 'sinemail@juan.espinosa', '$argon2id$v=19$m=65536,t=4,p=1$UEdqNDVUYkszakFETHB1TA$pzqu7/skzNBu6c3cXLYTMorer20UVneJy0nAKc3ADoE', '79.117.227.249', '2026-05-07 18:25:20', 1, NULL, '2026-05-07 20:25:20', 'usuario', '999999999', '1900-01-01', 'local'),
(184, 'santi.primo.de.andrés.vecino', 'Santi primo de Andrés vecino', 'sinemail@santi.primo.de.andrés.vecino', '$argon2id$v=19$m=65536,t=4,p=1$UjlNbUZodDBKZEFmTFB0Rw$H0m/YpkbbacBCb/LGcVvJ35vMIMBbGOfNxmDqWC1fVU', '79.117.227.249', '2026-05-07 19:52:02', 1, NULL, '2026-05-07 21:52:02', 'usuario', '999999999', '1900-01-01', 'local'),
(185, 'javi.amigo.de.sxmu', 'Javi amigo de sxmu', 'sinemail@javi.amigo.de.sxmu', '$argon2id$v=19$m=65536,t=4,p=1$SjF1N0VGZWJhakZqeEs3Zw$0VeixmPvMryzBHepMw9GD+53jbM7OAt/ZckGeK16JC8', '79.117.227.253', '2026-05-07 21:11:50', 1, NULL, '2026-05-07 23:11:50', 'usuario', '999999999', '1900-01-01', 'local'),
(186, 'carlosromemar7', 'Carlos romero', 'carlosromemar7@gmail.com', '$argon2id$v=19$m=65536,t=4,p=1$aFV5U1M1Ry5pUjV6d1BwOQ$cjK6hw1oY0e4M6nz/iyHvqfEmWZSW1Yn7XoeADKo5vU', '84.78.25.24', '2026-05-08 14:37:40', 1, NULL, NULL, 'usuario', '663194050', '2000-10-08', 'web'),
(187, 'paco.herrero', 'paco herrero', 'sinemail@paco.herrero', '$argon2id$v=19$m=65536,t=4,p=1$djY1Mmh4TDQwTC5pcUdGeg$9l9/e6XnetTonWeCDmglzxnaFlqtNEqwIzlyGQnI0KE', '79.117.227.249', '2026-05-08 19:02:53', 1, NULL, '2026-05-08 21:02:53', 'usuario', '999999999', '1900-01-01', 'local');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios_etiquetas`
--

CREATE TABLE `usuarios_etiquetas` (
  `usuario_id` int NOT NULL,
  `etiqueta_id` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

--
-- Volcado de datos para la tabla `usuarios_etiquetas`
--

INSERT INTO `usuarios_etiquetas` (`usuario_id`, `etiqueta_id`) VALUES
(55, 4),
(56, 4),
(60, 4),
(75, 4),
(78, 4),
(111, 4),
(116, 4);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `configuracion`
--
ALTER TABLE `configuracion`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `cupones_usuario`
--
ALTER TABLE `cupones_usuario`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_promo` (`usuario_id`,`promocion_id`),
  ADD KEY `promocion_id` (`promocion_id`);

--
-- Indices de la tabla `etiquetas`
--
ALTER TABLE `etiquetas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `horarios`
--
ALTER TABLE `horarios`
  ADD PRIMARY KEY (`id_dia`);

--
-- Indices de la tabla `horario_excepciones`
--
ALTER TABLE `horario_excepciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `idx_fecha` (`fecha`);

--
-- Indices de la tabla `logs_promociones`
--
ALTER TABLE `logs_promociones`
  ADD PRIMARY KEY (`id`),
  ADD KEY `reserva_id` (`reserva_id`);

--
-- Indices de la tabla `logs_sistema`
--
ALTER TABLE `logs_sistema`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `movimientos_caja`
--
ALTER TABLE `movimientos_caja`
  ADD PRIMARY KEY (`id`),
  ADD KEY `creado_por` (`creado_por`);

--
-- Indices de la tabla `peluqueros`
--
ALTER TABLE `peluqueros`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `usuario_id` (`usuario_id`),
  ADD KEY `usuario_id_2` (`usuario_id`),
  ADD KEY `activo` (`activo`);

--
-- Indices de la tabla `promociones`
--
ALTER TABLE `promociones`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_promo_etiqueta` (`etiqueta_id`);

--
-- Indices de la tabla `reservas`
--
ALTER TABLE `reservas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `servicio_id` (`servicio_id`),
  ADD KEY `idx_fecha_hora` (`fecha`,`hora`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `peluquero_id` (`peluquero_id`);

--
-- Indices de la tabla `servicios`
--
ALTER TABLE `servicios`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `username` (`usuario`),
  ADD KEY `activo` (`activo`);

--
-- Indices de la tabla `usuarios_etiquetas`
--
ALTER TABLE `usuarios_etiquetas`
  ADD PRIMARY KEY (`usuario_id`,`etiqueta_id`),
  ADD KEY `etiqueta_id` (`etiqueta_id`) USING BTREE;

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `cupones_usuario`
--
ALTER TABLE `cupones_usuario`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `etiquetas`
--
ALTER TABLE `etiquetas`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `horario_excepciones`
--
ALTER TABLE `horario_excepciones`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT de la tabla `logs_promociones`
--
ALTER TABLE `logs_promociones`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `logs_sistema`
--
ALTER TABLE `logs_sistema`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=908;

--
-- AUTO_INCREMENT de la tabla `movimientos_caja`
--
ALTER TABLE `movimientos_caja`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `peluqueros`
--
ALTER TABLE `peluqueros`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `promociones`
--
ALTER TABLE `promociones`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `reservas`
--
ALTER TABLE `reservas`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=251;

--
-- AUTO_INCREMENT de la tabla `servicios`
--
ALTER TABLE `servicios`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=131;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=188;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `logs_promociones`
--
ALTER TABLE `logs_promociones`
  ADD CONSTRAINT `logs_promociones_ibfk_1` FOREIGN KEY (`reserva_id`) REFERENCES `reservas` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `movimientos_caja`
--
ALTER TABLE `movimientos_caja`
  ADD CONSTRAINT `movimientos_caja_ibfk_1` FOREIGN KEY (`creado_por`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `peluqueros`
--
ALTER TABLE `peluqueros`
  ADD CONSTRAINT `peluqueros_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `promociones`
--
ALTER TABLE `promociones`
  ADD CONSTRAINT `fk_promo_etiqueta` FOREIGN KEY (`etiqueta_id`) REFERENCES `etiquetas` (`id`) ON DELETE SET NULL;

--
-- Filtros para la tabla `usuarios_etiquetas`
--
ALTER TABLE `usuarios_etiquetas`
  ADD CONSTRAINT `usuarios_etiquetas_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `usuarios_etiquetas_ibfk_2` FOREIGN KEY (`etiqueta_id`) REFERENCES `etiquetas` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
