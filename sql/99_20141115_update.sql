ALTER TABLE `sputnik`.`displayorder` 
CHANGE COLUMN `displayorder` `order_main` INT(11) NULL DEFAULT 0 ,
ADD COLUMN `order_footer` INT NULL DEFAULT 0 AFTER `order_main`;
