-- Cada servicio pasa a pertenecer a un único peluquero (catálogo independiente
-- por empleado, en vez de un catálogo global compartido). Sigue el mismo
-- criterio que horarios_peluquero.sql: FK a peluqueros(id).

ALTER TABLE `servicios`
  ADD COLUMN `peluquero_id` INT NULL AFTER `id`;

-- Backfill: todos los servicios existentes quedan asignados al peluquero que
-- ya los ofrecía (hoy solo existe un peluquero con reservas: id 8).
UPDATE `servicios` SET `peluquero_id` = 8 WHERE `peluquero_id` IS NULL;

ALTER TABLE `servicios`
  MODIFY `peluquero_id` INT NOT NULL,
  ADD CONSTRAINT `fk_servicios_peluquero` FOREIGN KEY (`peluquero_id`) REFERENCES `peluqueros` (`id`);
