CREATE TABLE `sputnik`.`pages` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `url` VARCHAR(255) NOT NULL,
  `published` TINYINT NOT NULL DEFAULT 0,
  `title` VARCHAR(255) NOT NULL,
  `body` MEDIUMTEXT NOT NULL,
  `body_markdown` MEDIUMTEXT,
  `editable` TINYINT NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`));
  CREATE UNIQUE INDEX uq_url ON `pages`(`url`);
