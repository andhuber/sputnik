CREATE TABLE `sputnik`.`news` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `created_time` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `modified_time` DATETIME NULL,
  `published` TINYINT DEFAULT 0,
  `title` VARCHAR(255) NOT NULL,
  `author` VARCHAR(45) NOT NULL,
  `body` TEXT NOT NULL,
  `body_markdown` TEXT NOT NULL,
  PRIMARY KEY (`id`));
