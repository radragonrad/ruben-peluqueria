-- Sugerencias de productos al reservar: relación producto <-> servicio y control de ofrecimientos.

-- Servicios con los que se relaciona cada producto. Se enlaza por NOMBRE de servicio
-- (no por id) porque cada peluquero tiene su propio catálogo: "Arreglo de barba" existe
-- con un id distinto para cada uno, y el producto debe valer para todos.
CREATE TABLE `producto_servicios` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `producto_id` INT NOT NULL,
  `servicio_nombre` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_producto_servicio` (`producto_id`, `servicio_nombre`),
  CONSTRAINT `fk_producto_servicios_producto` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Cuántas veces se ha ofrecido cada producto a cada cliente y cuántas lo ha contratado.
-- Sirve para no repetir siempre lo mismo y ofrecer también productos que aún no ha visto.
CREATE TABLE `producto_ofrecimientos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `usuario_id` INT NOT NULL,
  `producto_id` INT NOT NULL,
  `veces_ofrecido` INT NOT NULL DEFAULT 0,
  `contratado_veces` INT NOT NULL DEFAULT 0,
  `ultima_oferta` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ofrecimiento` (`usuario_id`, `producto_id`),
  KEY `idx_ofrecimientos_producto` (`producto_id`),
  CONSTRAINT `fk_ofrecimientos_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ofrecimientos_producto` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
