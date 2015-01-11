/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;



--
-- Table structure for table `events`
--

DROP TABLE IF EXISTS `program_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `program_events` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `description` varchar(300) DEFAULT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime DEFAULT NULL,
  `duration_minutes` int(11) NOT NULL DEFAULT 0,
  `public` tinyint(1) NOT NULL DEFAULT 1,
  `updatable` tinyint(1) NOT NULL DEFAULT 1,
  `price_id` int(11) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  `version` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  KEY `fk_events_price1` (`price_id`),
  CONSTRAINT `fk_events_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `movies`
--

DROP TABLE IF EXISTS `movies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movies` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `updatable` tinyint(2) NOT NULL DEFAULT 1,
  `external_id` int(11) DEFAULT NULL,
  `flag3D` tinyint(1) DEFAULT 0,
  `flagDigital` tinyint(1) DEFAULT NULL,
  `original_title` varchar(100) NOT NULL DEFAULT '',
  `description_short` varchar(250) DEFAULT NULL,
  `description` varchar(3000) DEFAULT NULL,
  `title` varchar(100) NOT NULL DEFAULT '',
  `rating` varchar(45) DEFAULT NULL,
  `duration_minutes` int(11) NOT NULL,
  `year` int(11) DEFAULT NULL,
  `genre` varchar(45) DEFAULT NULL,
  `country` varchar(60) DEFAULT NULL,
  `producer` varchar(45) DEFAULT NULL,
  `distributor` varchar(100) DEFAULT NULL,
  `director` varchar(45) NOT NULL DEFAULT '',
  `cast` varchar(200) DEFAULT NULL,
  `trailer_link` varchar(100) DEFAULT NULL,
  `website` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`)
) DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `movie_versions`
--

DROP TABLE IF EXISTS `movie_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movie_versions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `movie_id` bigint NOT NULL,
  `updatable` tinyint(2) NOT NULL DEFAULT 1,
  `flag3D` tinyint(1) DEFAULT 0,
  `flagDigital` tinyint(1) DEFAULT 0,
  `duration_minutes` int(11) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  `title` varchar(100) NOT NULL DEFAULT '',
  `description_short` varchar(250) DEFAULT NULL,
  `description` varchar(3000) DEFAULT NULL,
  `language` varchar(30) DEFAULT NULL,
  `version` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  FOREIGN KEY `fk_movieversion_movie`(movie_id) REFERENCES `movies` (id) ON DELETE CASCADE ON UPDATE CASCADE
) DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `movie_versions`
--

DROP TABLE IF EXISTS `program_festivals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `program_festivals` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `show_id` bigint DEFAULT NULL,
  `updatable` tinyint(2) NOT NULL DEFAULT 1,
  `public` tinyint(1) DEFAULT 0,
  `start_time` datetime DEFAULT NULL,
  `end_time` datetime NOT NULL,
  `title` varchar(100) NOT NULL DEFAULT '',
  `description` varchar(1000) DEFAULT NULL,
  `image_url` varchar(250) DEFAULT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY `fk_festival_show`(show_id) REFERENCES `shows` (id) ON DELETE SET NULL ON UPDATE CASCADE
) DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `shows`
--

DROP TABLE IF EXISTS `shows`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `shows` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `start_time` datetime NOT NULL,
  `visitors` int(11) DEFAULT NULL,
  `movie_id` bigint DEFAULT NULL,
  `event_id` bigint DEFAULT NULL,
  `festival_id` bigint DEFAULT NULL,
  `auditorium_id` int(11) DEFAULT NULL,
  `free_visitors` int(11) DEFAULT NULL,
  `extratime_minutes` int(11) DEFAULT NULL,
  `bookable` tinyint(1) DEFAULT NULL,
  `cancelled` tinyint(1) DEFAULT NULL,
  `price_id` int(11) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  CONSTRAINT `fk_auditorium2` FOREIGN KEY (`auditorium_id`) REFERENCES `auditorium` (`id`) ON DELETE SET NULL ON UPDATE SET NULL,
  CONSTRAINT `fk_shows_event1` FOREIGN KEY (`event_id`) REFERENCES `program_events` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shows_movie1` FOREIGN KEY (`movie_id`) REFERENCES `movie_versions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shows_festival1` FOREIGN KEY (`festival_id`) REFERENCES `program_festivals` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shows_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `movie_events`
--

DROP TABLE IF EXISTS `movies_for_event`;
CREATE TABLE `movies_for_event` (
  movie_id bigint NOT NULL,
  event_id bigint NOT NULL,
  PRIMARY KEY(event_id, movie_id),
  FOREIGN KEY fk_mfe_to_movie_version (movie_id) REFERENCES `movie_versions` (id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY fk_mfe_to_program_event (event_id) REFERENCES `program_events` (id) ON DELETE CASCADE ON UPDATE CASCADE
) DEFAULT CHARSET=utf8;


--
-- Table structure for table `movie_images`
--

DROP TABLE IF EXISTS `movie_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movie_images` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `is_artwork` tinyint(1) NOT NULL DEFAULT 0,
  `is_featured` tinyint(1) NOT NULL DEFAULT 0,
  `is_deleted` tinyint(1) NULL DEFAULT 0,
  `is_imported` tinyint(1) NULL DEFAULT 0,
  `image` mediumblob,
  `link_url` varchar(250) DEFAULT NULL,
  `movie_id` bigint NOT NULL,
  `external_id` int(11) DEFAULT NULL,
  `mimetype` varchar(50) DEFAULT NULL,
  `original_name` varchar(100) DEFAULT NULL,
  `etag` char(16) default null,
  `modified_time` DATETIME NULL,
  PRIMARY KEY (`id`),
  INDEX `idx_movie_images__url` (`link_url`),
  UNIQUE KEY `unq_movie_images_external` (`external_id`),
  KEY `fk_image_movie2` (`movie_id`),
  CONSTRAINT `fk_image_movie2` FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `booking`
--

DROP TABLE IF EXISTS `booking`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `booking` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `datetime` datetime NOT NULL,
  `bookable` tinyint(1) NOT NULL,
  `cancelled` tinyint(1) DEFAULT NULL,
  `visitors` int(11) DEFAULT NULL,
  `show_id` bigint DEFAULT NULL,
  `price_id` int(11) DEFAULT NULL,
  `title` varchar(45) NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY `fk_bookings_shows1` (`show_id`) REFERENCES `shows` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  FOREIGN KEY `fk_bookings_price1` (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

DROP VIEW IF EXISTS `view_movies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE VIEW `view_movies` AS 
	SELECT m.id AS "movies__id", m.updatable AS "movies__updatable", m.flag3D AS "movies__flag3D",
		m.flagDigital AS "movies__flagDigital", m.duration_minutes AS "movies__duration_minutes",
		m.external_id AS "movies__external_id", m.title AS "movies__title", m.description_short AS "movies__description_short",
		m.description AS "movies__description", m.original_title AS "movies__original_title", m.year AS "movies__year",
		m.rating AS "movies__rating", m.genre AS "movies__genre", m.country AS "movies__country",
		m.producer AS "movies__producer", m.distributor AS "movies__distributor", m.director AS "movies__director",
		m.cast AS "movies__cast", m.trailer_link AS "movies__trailer_link", m.website AS "movies__website",
		mv.id AS "movie_versions__id", mv.updatable AS "movie_versions__updatable",  mv.flag3D AS "movie_versions__flag3D",
		mv.flagDigital AS "movie_versions__flagDigital", mv.duration_minutes AS "movie_versions__duration_minutes",
		mv.external_id AS "movie_versions__external_id", mv.title AS "movie_versions__title",
		mv.description_short AS "movie_versions__description_short", mv.description AS "movie_versions__description",
		mv.language AS "movie_versions__language", mv.version AS "movie_versions__version"
	FROM movies m INNER JOIN movie_versions mv ON mv.movie_id=m.id;
/*!40101 SET character_set_client = @saved_cs_client */;


/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


INSERT INTO movies (updatable,external_id,flag3D,flagDigital,original_title,description,
description_short,title,rating,duration_minutes,year,genre,country,producer,distributor,director,
cast,trailer_link,website)
SELECT updatable,external_id,flag3D,flagDigital,originalTitle,descriptionLong,
descriptionShort,title,rating,durationMinutes,year,genre,country,producer,distributor,director,
cast,trailerLink,website from movie;

INSERT INTO program_events(title,description,start_time,end_time,duration_minutes,public,
updatable,external_id,version)
SELECT e.title,e.description,e.startTime,e.endTime,e.durationMinutes,e.public,e.updatable,
e.external_id,s.version FROM `event` e inner join `show` s on e.id=s.event_id;

INSERT INTO movie_images(is_artwork,image,link_url,external_id,mimetype,original_name,
etag,modified_time,is_deleted,is_featured,movie_id)
SELECT i.isLogo,i.image,i.linkUrl,i.external_id,i.mimetype,i.original_name,
i.etag,i.modified_time,i.isDeleted,i.isFeatured,m.id
FROM image i join movie mo on mo.id=i.movie_id
join movies m on mo.external_id=m.external_id;

UPDATE movie_images set is_imported=1 where link_url like 'https://restservice.cinetixx%';
UPDATE movie_images set link_url=concat('/m-image/',id) where link_url like '/m-image%';
UPDATE program_events set updatable=0;
