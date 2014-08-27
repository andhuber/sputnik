CREATE TABLE `sputnik`.`pages` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `url` VARCHAR(255) NOT NULL,
  `published` TINYINT NOT NULL DEFAULT 0,
  `title` VARCHAR(255) NOT NULL,
  `body` MEDIUMTEXT NOT NULL,
  `body_markup` MEDIUMTEXT,
  `editable` TINYINT NOT NULL DEFAULT 1,
  `displayorder` INT NOT NULL,
  PRIMARY KEY (`id`));
