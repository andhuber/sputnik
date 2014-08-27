CREATE TABLE `sputnik`.`displayorder` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `pages_id` INT,
  `displayorder` INT NOT NULL,
  PRIMARY KEY (`id`));

ALTER TABLE `sputnik`.`displayorder` 
ADD CONSTRAINT `page`
  FOREIGN KEY (`pages_id`)
  REFERENCES `sputnik`.`pages` (`id`)
  ON DELETE CASCADE
  ON UPDATE CASCADE;
