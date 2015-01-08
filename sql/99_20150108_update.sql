insert into pages (id,url,published,title,body,editable) values (5,'/program/featured',1,'Film-Highlights','',0);

ALTER TABLE `sputnik`.`image` 
ADD COLUMN `etag` DATETIME DEFAULT NULL AFTER `original_name`;
ALTER TABLE `sputnik`.`image` 
ADD COLUMN `modified_time` DATETIME DEFAULT NULL AFTER `etag`;
ALTER TABLE `sputnik`.`image` 
ADD COLUMN `isFeatured` TINYINT(1) NULL DEFAULT 0 AFTER `isLogo`;
