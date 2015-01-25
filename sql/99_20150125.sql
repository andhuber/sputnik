ALTER TABLE `sputnik`.`movie_previews` 
CHANGE COLUMN `description` `description` VARCHAR(1000) NOT NULL DEFAULT '';

ALTER TABLE `sputnik`.`movie_versions` 
CHANGE COLUMN `is_featured` `is_featured` TINYINT(2) NULL DEFAULT '0' ;
