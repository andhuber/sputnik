CREATE TABLE `sputnik`.`pages` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `url` VARCHAR(255) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `display_order` BIGINT NOT NULL,
  `body` MEDIUMTEXT NOT NULL,
  `body_markup` MEDIUMTEXT,
  PRIMARY KEY (`id`));
