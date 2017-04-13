--
-- Table structure for table `pages`
--

DROP TABLE IF EXISTS `pages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `url` varchar(255) NOT NULL,
  `published` tinyint(4) NOT NULL DEFAULT '0',
  `title` varchar(255) NOT NULL,
  `body` mediumtext NOT NULL,
  `body_markdown` mediumtext,
  `editable` tinyint(4) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_url` (`url`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `displayorder`
--

DROP TABLE IF EXISTS `displayorder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `displayorder` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `page_id` int(11) DEFAULT NULL,
  `order_main` int(11) DEFAULT '0',
  `order_footer` int(11) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fk_page` (`page_id` ASC, `order_footer` ASC),
  CONSTRAINT `fk_page` FOREIGN KEY (`page_id`) REFERENCES `pages` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `cms_image`
--

DROP TABLE IF EXISTS `cms_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cms_image` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `image` mediumblob,
  `mimetype` varchar(50) DEFAULT NULL,
  `etag` char(16) DEFAULT NULL,
  `modified_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


insert into pages (id,url,published,title,body,editable) values (1,'/program',1,'Aktuell','',0);
insert into pages (id,url,published,title,body,editable) values (2,'/news',1,'News','',0);
insert into pages (id,url,published,title,body,editable) values (3,'/program/coming-soon',1,'Demnächst','',0);
insert into pages (id,url,published,title,body,editable) values (4,'/program/movies',1,'Filme','',0);
insert into pages (id,url,published,title,body,editable) values (5,'/program/featured',1,'Film-Highlights','',0);
-- insert into displayorder (page_id,order_main) values (1,1);
insert into displayorder (page_id,order_main) values (2,2);
insert into displayorder (page_id,order_main) values (3,3);
insert into displayorder (page_id,order_main) values (4,1);

