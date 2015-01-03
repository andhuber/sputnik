
DROP TABLE IF EXISTS `movie_previews`;
CREATE TABLE `movie_previews` (
  id int NOT NULL AUTO_INCREMENT,
  published tinyint NOT NULL DEFAULT 0,
  image_id BIGINT NOT NULL DEFAULT 0,
  image_id varchar(250) NOT NULL DEFAULT '',
  title varchar(150) NOT NULL,
  lang varchar(20) NOT NULL DEFAULT '',
  date_from varchar(50) NOT NULL DEFAULT '',
  description varchar(300) NOT NULL DEFAULT '',
  PRIMARY KEY(id)
) DEFAULT CHARSET=utf8;
