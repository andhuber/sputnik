CREATE TABLE `sputnik`.`pages` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `url` VARCHAR(255) NOT NULL,
  `published` TINYINT NOT NULL DEFAULT 0,
  `title` VARCHAR(255) NOT NULL,
  `body` MEDIUMTEXT NOT NULL,
  `body_markdown` MEDIUMTEXT,
  `editable` TINYINT NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`));
  CREATE UNIQUE INDEX uq_url ON `pages`(`url`);

CREATE TABLE `sputnik`.`displayorder` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `page_id` INT,
  `displayorder` INT NOT NULL,
  PRIMARY KEY (`id`));

ALTER TABLE `sputnik`.`displayorder` 
ADD CONSTRAINT `page`
  FOREIGN KEY (`page_id`)
  REFERENCES `sputnik`.`pages` (`id`)
  ON DELETE CASCADE
  ON UPDATE CASCADE;

DROP TABLE IF EXISTS `cms_image`;
CREATE TABLE `cms_image` (
  id BIGINT AUTO_INCREMENT,
  image MEDIUMBLOB,
  mimetype VARCHAR(50),
  etag CHAR(16) DEFAULT null,
  modified_time DATETIME NULL,
  PRIMARY KEY(id)
);


DROP TABLE IF EXISTS `movie_previews`;
CREATE TABLE `movie_previews` (
  id BIGINT NOT NULL AUTO_INCREMENT,
  enabled TINYINT NOT NULL DEFAULT 0,
  image_id BIGINT NOT NULL DEFAULT 0,
  title varchar(150) NOT NULL,
  lang varchar(20) NOT NULL DEFAULT '',
  date_from varchar(50) NOT NULL DEFAULT '',
  description varchar(300) NOT NULL DEFAULT '',
  PRIMARY KEY(id),
  FOREIGN KEY fk_preview_image (image_id) REFERENCES cms_image (id) ON DELETE CASCADE ON UPDATE CASCADE
);


insert into pages (id,url,published,title,editable) values (1,'/program',1,'Aktuell',0);
insert into pages (id,url,published,title,editable) values (2,'/news',1,'News',0);
insert into pages (id,url,published,title,editable) values (3,'/program/coming-soon',1,'Demnächst',0);
insert into pages (id,url,published,title,editable) values (4,'/program/movies',1,'Filme',0);
-- insert into displayorder (page_id,order_main) values (1,1);
insert into displayorder (page_id,order_main) values (2,2);
insert into displayorder (page_id,order_main) values (3,3);
insert into displayorder (page_id,order_main) values (4,1);

