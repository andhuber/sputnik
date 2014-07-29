CREATE TABLE `sputnik`.`news` (
  `id` BIGINT NOT NULL,
  `created_time` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `modified_time` DATETIME NULL,
  `title` VARCHAR(255) NOT NULL,
  `author` VARCHAR(45) NOT NULL,
  `body` MEDIUMTEXT NOT NULL,
  PRIMARY KEY (`id`));
