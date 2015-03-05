ALTER TABLE `movie_previews` 
ADD COLUMN `view_order` SMALLINT NOT NULL DEFAULT 0 AFTER `link_url`;

ALTER TABLE `movie_previews` 
ADD INDEX `idx_movie_preview_order` (`view_order` ASC, `id` ASC);

ALTER TABLE `sputnik`.`movies` 
CHANGE COLUMN `description_short` `description_short` VARCHAR(500) NULL DEFAULT NULL ;

ALTER TABLE `sputnik`.`movie_versions` 
CHANGE COLUMN `description_short` `description_short` VARCHAR(500) NULL DEFAULT NULL ;
