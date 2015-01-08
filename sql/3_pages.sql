DROP TABLE IF EXISTS `pages`;
CREATE TABLE `pages` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `url` VARCHAR(255) NOT NULL,
  `published` TINYINT NOT NULL DEFAULT 0,
  `title` VARCHAR(255) NOT NULL,
  `body` MEDIUMTEXT NOT NULL,
  `body_markdown` MEDIUMTEXT,
  `editable` TINYINT NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) DEFAULT CHARSET=utf8;
CREATE UNIQUE INDEX uq_url ON `pages`(`url`);

DROP TABLE IF EXISTS `displayorder`;
CREATE TABLE `displayorder` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `page_id` BIGINT,
  `order_main` INT NOT NULL,
  `order_footer` INT NOT NULL,
  PRIMARY KEY (`id`)
) DEFAULT CHARSET=utf8;

ALTER TABLE `displayorder` 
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
) DEFAULT CHARSET=utf8;


insert into pages (id,url,published,title,body,editable) values (1,'/program',1,'Aktuell','',0);
insert into pages (id,url,published,title,body,editable) values (2,'/news',1,'News','',0);
insert into pages (id,url,published,title,body,editable) values (3,'/program/coming-soon',1,'Demnächst','',0);
insert into pages (id,url,published,title,body,editable) values (4,'/program/movies',1,'Filme','',0);
insert into pages (id,url,published,title,body,editable) values (5,'/program/featured',1,'Film-Highlights','',0);
-- insert into displayorder (page_id,order_main) values (1,1);
insert into displayorder (page_id,order_main) values (2,2);
insert into displayorder (page_id,order_main) values (3,3);
insert into displayorder (page_id,order_main) values (4,1);

