-- Tienda online: pedidos para recoger y pagar en el local.
--
-- Un pedido NO es una cita: no ocupa horas, no cuenta para el límite de citas ni para los sellos.
-- Se reserva el stock hasta que caduca (al acabar el día del pedido) o se entrega.
--   PENDIENTE  reservado, a la espera de que el cliente lo recoja y pague en la tienda
--   ENTREGADO  recogido y cobrado (entra en caja e informes y baja el stock)
--   CANCELADO  anulado por el cliente o por la tienda
--   CADUCADO   no se recogió el mismo día: se anula solo y libera el stock

-- Productos que salen en la tienda de la web (además de tener precio web).
ALTER TABLE `productos`
  ADD COLUMN `en_tienda` TINYINT(1) NOT NULL DEFAULT 0 AFTER `activo`;

CREATE TABLE `pedidos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `usuario_id` INT NOT NULL,
  `estado` ENUM('PENDIENTE','ENTREGADO','CANCELADO','CADUCADO') NOT NULL DEFAULT 'PENDIENTE',
  `total` DECIMAL(10,2) NOT NULL,
  `metodo_pago` VARCHAR(20) NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `entregado_en` DATETIME NULL DEFAULT NULL,
  `entregado_por` INT NULL DEFAULT NULL,
  `cancelado_por` VARCHAR(20) NULL DEFAULT NULL,
  `email_enviado` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_pedidos_usuario` (`usuario_id`),
  KEY `idx_pedidos_estado_fecha` (`estado`, `created_at`),
  CONSTRAINT `fk_pedidos_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `fk_pedidos_entregado_por` FOREIGN KEY (`entregado_por`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Líneas del pedido, con el precio web de ese momento.
CREATE TABLE `pedido_productos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `pedido_id` INT NOT NULL,
  `producto_id` INT NOT NULL,
  `cantidad` INT NOT NULL DEFAULT 1,
  `precio_unitario` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pedido_productos_pedido` (`pedido_id`),
  KEY `idx_pedido_productos_producto` (`producto_id`),
  CONSTRAINT `fk_pedido_productos_pedido` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pedido_productos_producto` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
