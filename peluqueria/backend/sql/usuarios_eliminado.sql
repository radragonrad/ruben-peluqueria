-- Borrado lógico de usuarios: no se eliminan filas (hay reservas, pagos y
-- logs que las referencian), se marcan como ocultas y desaparecen del panel.
-- fecha_eliminacion guarda cuándo se ocultó el usuario.

ALTER TABLE `usuarios`
  ADD COLUMN `eliminado` TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN `fecha_eliminacion` DATETIME NULL DEFAULT NULL;
