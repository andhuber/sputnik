ALTER TABLE movie_previews
ADD COLUMN link_url varchar(250) DEFAULT '';

DROP TABLE IF EXISTS `movies_for_event`;
CREATE TABLE `movies_for_event` (
  movie_id INT(11) NOT NULL,
  event_id INT(11) NOT NULL,
  PRIMARY KEY(event_id, movie_id),
  FOREIGN KEY fk_mfe_to_movie (movie_id) REFERENCES `movie` (id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY fk_mfe_to_event (event_id) REFERENCES `event` (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

ALTER TABLE `event` 
CHANGE COLUMN `title` `title` VARCHAR(150) NOT NULL ,
CHANGE COLUMN `description` `description` VARCHAR(300) NULL DEFAULT NULL ;
