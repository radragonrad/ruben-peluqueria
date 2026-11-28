-- Dos precios por producto:
--   precio      = PRECIO EN RESERVA: lo que paga el cliente si lo añade a su cita.
--                 Es el que se guarda en la reserva y el que cuenta en caja e informes.
--   precio_web  = PRECIO EN LA WEB: precio de venta habitual. Solo informativo: se muestra
--                 tachado al cliente cuando es mayor que el de reserva.
--                 NULL = no se muestra (el producto no tiene otro precio de referencia).

ALTER TABLE `productos`
  ADD COLUMN `precio_web` DECIMAL(10,2) NULL DEFAULT NULL AFTER `precio`;
