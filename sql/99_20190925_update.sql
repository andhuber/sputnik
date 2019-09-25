ALTER TABLE `movies` MODIFY COLUMN `external_id` bigint DEFAULT NULL;
ALTER TABLE `movie_versions` MODIFY COLUMN `external_id` bigint NOT NULL;
ALTER TABLE `movie_images` MODIFY COLUMN `external_id` bigint DEFAULT NULL;
ALTER TABLE `program_events` MODIFY COLUMN `external_id` bigint NOT NULL;
ALTER TABLE `shows` MODIFY COLUMN `external_id` bigint NOT NULL;
