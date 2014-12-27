
DROP TABLE IF EXISTS `movie_previews`;
CREATE TABLE `movie_previews` (
  id int NOT NULL AUTO_INCREMENT,
  enabled tinyint NOT NULL DEFAULT 0,
  image_id BIGINT NOT NULL DEFAULT 0,
  title varchar(150) NOT NULL,
  lang varchar(20) NOT NULL DEFAULT '',
  date_from varchar(50) NOT NULL DEFAULT '',
  description varchar(300) NOT NULL DEFAULT '',
  PRIMARY KEY(id),
  FOREIGN KEY fk_preview_image (image_id) REFERENCES cms_image (id)
  ON DELETE CASCADE ON UPDATE CASCADE
) DEFAULT CHARSET=utf8;
