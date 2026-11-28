<?php
// 1. Cargamos la configuración centralizada (CORS, Conexión PDO y Headers)
// __DIR__ asegura que la ruta sea relativa a la ubicación de este archivo
require_once __DIR__ . '/../../../private/config/db.php'; 

// 2. Verificación de sesión de administrador
// require_once 'admin_check.php';


try {
   
    
    $stmt = $pdo->query("
        SELECT s.id, s.nombre, s.precio, s.duracion_min, s.descripcion, s.icono,
               s.peluquero_id, u.nombre AS peluquero_nombre, p.avatar AS peluquero_avatar
        FROM servicios s
        JOIN peluqueros p ON p.id = s.peluquero_id
        JOIN usuarios u   ON u.id = p.usuario_id
        WHERE s.activo = 1 AND p.activo = 1 AND u.activo = 1
        ORDER BY u.nombre, s.nombre
    ");
    echo json_encode($stmt->fetchAll());
    
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Error al cargar servicios']);
}