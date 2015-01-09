ALTER TABLE `sputnik`.`image` 
ADD COLUMN `isDeleted` TINYINT(1) NULL DEFAULT 0 AFTER `isFeatured`;
