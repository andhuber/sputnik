ALTER TABLE `sputnik`.`displayorder` 
DROP INDEX `page` ,
ADD INDEX `fk_page` (`page_id` ASC, `order_footer` ASC);

ALTER TABLE `sputnik`.`shows` 
ADD INDEX `idx_shows_start_time` (`start_time` ASC, `cancelled` ASC);

ALTER TABLE `sputnik`.`movie_images` 
DROP INDEX `fk_image_movie2` ,
ADD INDEX `fk_image_movie2` (`movie_id` ASC, `is_deleted` ASC),
ADD INDEX `fk_image_events_idx` (`event_id` ASC, `is_deleted` ASC);

ALTER TABLE `sputnik`.`program_events` 
ADD INDEX `idx_events_times` (`start_time` ASC, `end_time` ASC, `public` ASC);
