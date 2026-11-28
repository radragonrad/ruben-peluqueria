<?php
// Color de los eventos de Google Calendar. Lo comparten las reservas de clientes
// (confirmar_reserva.php) y las del panel (guardar_reserva_admin.php), para que salgan igual.

/**
 * Devuelve el colorId de Google Calendar según el servicio y el peluquero.
 *
 * IDs disponibles (la API solo admite del 1 al 11):
 *   1  Lavanda   · 2  Salvia     · 3  Uva        · 4  Flamingo
 *   5  Plátano   · 6  Mandarina  · 7  Pavo real  · 8  Grafito
 *   9  Arándano  · 10 Albahaca   · 11 Tomate
 */
function getColorIdPorServicio($servicio_id, $servicio_nombre = '', $peluquero_nombre = '')
{
    // Cada peluquero tiene su propio catálogo (ids distintos), así que el color
    // se decide por el nombre del servicio. El mapa por id queda como respaldo.
    $n = mb_strtolower((string)$servicio_nombre, 'UTF-8');

    // Álvaro usa otra paleta para distinguir sus citas de las de Rubén en el mismo calendario.
    // Wisteria y Abedul (nuevos en la app) no existen en la API, se usa lo más cercano.
    $p = mb_strtolower((string)$peluquero_nombre, 'UTF-8');
    if ($n !== '' && (strpos($p, 'alvaro') !== false || strpos($p, 'álvaro') !== false)) {
        if (strpos($n, 'mecha') !== false)                                  return '11'; // Mechas → Tomate
        if (strpos($n, 'barba') !== false && strpos($n, 'corte') !== false) return '1';  // Corte + Barba → Lavanda (≈ Wisteria)
        if (strpos($n, 'barba') !== false)                                  return '4';  // Arreglo de barba → Flamingo (Abedul no existe en la API)
        if (strpos($n, 'corte') !== false)                                  return '8';  // Corte → Grafito (negro)
    }

    if ($n !== '') {
        if (strpos($n, 'mecha') !== false)                                  return '5'; // Mechas
        if (strpos($n, 'barba') !== false && strpos($n, 'corte') !== false) return '6'; // Corte + Barba
        if (strpos($n, 'barba') !== false)                                  return '7'; // Arreglo de barba
        if (strpos($n, 'corte') !== false)                                  return '2'; // Corte
    }

    // Respaldo por ID de servicio (catálogo original)
    $mapa = [
        1 => '7',   // Arreglo de barba → Pavo real (azul)
        2 => '2',   // Corte            → Salvia (verde)
        3 => '6',   // Corte + Barba    → Mandarina (naranja)
        4 => '5',   // Mechas           → Plátano (amarillo)
    ];

    return $mapa[$servicio_id] ?? '8'; // Grafito por defecto
}
