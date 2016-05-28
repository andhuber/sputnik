ALTER TABLE `sputnik`.`movie_images` 
ADD COLUMN `event_id` VARCHAR(45) NULL AFTER `modified_time`;
ALTER TABLE `sputnik`.`movie_images` 
CHANGE COLUMN `movie_id` `movie_id` BIGINT(20) NULL ;


