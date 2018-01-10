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
-- Table structure for table `address`
--

DROP TABLE IF EXISTS `address`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `address` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `street` varchar(45) NOT NULL,
  `number` varchar(45) NOT NULL,
  `postcode` varchar(5) NOT NULL,
  `city` varchar(45) DEFAULT NULL,
  `latitude` varchar(45) NOT NULL,
  `longitude` varchar(45) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `cinema`
--

DROP TABLE IF EXISTS `cinema`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cinema` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(45) DEFAULT NULL,
  `cinemaImageMediumLink` varchar(45) DEFAULT NULL,
  `description` varchar(200) DEFAULT NULL,
  `address_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_cinema_address` (`address_id`),
  CONSTRAINT `fk_cinema_address` FOREIGN KEY (`address_id`) REFERENCES `address` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `auditorium`
--

DROP TABLE IF EXISTS `auditorium`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auditorium` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(45) DEFAULT NULL,
  `soundSystem` varchar(45) DEFAULT NULL,
  `numberOfSeats` int(11) NOT NULL DEFAULT '0',
  `cinema_id` int(11) NOT NULL,
  `external_id` varchar(13) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  UNIQUE KEY `uniqueEntry` (`name`,`cinema_id`),
  KEY `fk_auditorium_cinema1` (`cinema_id`),
  CONSTRAINT `fk_auditorium_cinema1` FOREIGN KEY (`cinema_id`) REFERENCES `cinema` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `discount`
--

DROP TABLE IF EXISTS `discount`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `discount` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `amount` double NOT NULL,
  `comment` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `extracharge`
--

DROP TABLE IF EXISTS `extracharge`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `extracharge` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `amount` double NOT NULL,
  `extraTimeMinutes` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `price`
--

DROP TABLE IF EXISTS `price`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `price` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `normal` double NOT NULL,
  `reduced` double NOT NULL,
  `seatCategory` varchar(45) DEFAULT NULL,
  `title` varchar(45) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `ticketsale`
--

DROP TABLE IF EXISTS `ticketsale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ticketsale` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `discount_id` int(11) DEFAULT NULL,
  `extraCharge_id` int(11) DEFAULT NULL,
  `price_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_ticketSale_discount1` (`discount_id`),
  KEY `fk_ticketSale_extraCharge1` (`extraCharge_id`),
  KEY `fk_ticketSale_price1` (`price_id`),
  CONSTRAINT `fk_ticketSale_discount1` FOREIGN KEY (`discount_id`) REFERENCES `discount` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_ticketSale_extraCharge1` FOREIGN KEY (`extraCharge_id`) REFERENCES `extracharge` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_ticketSale_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie_previews`
--

DROP TABLE IF EXISTS `movie_previews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movie_previews` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `published` tinyint(4) DEFAULT '0',
  `image_id` bigint(20) DEFAULT NULL,
  `title` varchar(150) NOT NULL,
  `lang` varchar(20) NOT NULL DEFAULT '',
  `date_from` varchar(50) NOT NULL DEFAULT '',
  `description` varchar(1000) NOT NULL DEFAULT '',
  `image_url` varchar(250) DEFAULT NULL,
  `link_url` varchar(250) DEFAULT '',
  `view_order` smallint(6) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fk_preview_image` (`image_id`),
  KEY `idx_movie_preview_order` (`view_order`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;




--
-- Table structure for table `booking`
--

DROP TABLE IF EXISTS `booking`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `booking` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `datetime` datetime NOT NULL,
  `bookable` tinyint(1) NOT NULL,
  `cancelled` tinyint(1) DEFAULT NULL,
  `visitors` int(11) DEFAULT NULL,
  `show_id` bigint(20) DEFAULT NULL,
  `price_id` int(11) DEFAULT NULL,
  `title` varchar(45) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_bookings_shows1` (`show_id`),
  KEY `fk_bookings_price1` (`price_id`),
  CONSTRAINT `booking_ibfk_1` FOREIGN KEY (`show_id`) REFERENCES `shows` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `booking_ibfk_2` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;




--
-- Table structure for table `movies`
--

DROP TABLE IF EXISTS `movies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movies` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `updatable` tinyint(2) NOT NULL DEFAULT '1',
  `external_id` int(11) DEFAULT NULL,
  `flag3D` tinyint(1) DEFAULT '0',
  `flagDigital` tinyint(1) DEFAULT NULL,
  `original_title` varchar(100) NOT NULL DEFAULT '',
  `description_short` varchar(500) DEFAULT NULL,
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie_versions`
--

DROP TABLE IF EXISTS `movie_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movie_versions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `movie_id` bigint(20) NOT NULL,
  `updatable` tinyint(2) NOT NULL DEFAULT '1',
  `is_featured` tinyint(2) DEFAULT '0',
  `flag3D` tinyint(1) DEFAULT '0',
  `flagDigital` tinyint(1) DEFAULT '0',
  `duration_minutes` int(11) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  `version_image_id` BIGINT(20) NOT NULL DEFAULT '0',
  `title` varchar(100) NOT NULL DEFAULT '',
  `description_short` varchar(500) DEFAULT NULL,
  `description` varchar(3000) DEFAULT NULL,
  `language` varchar(30) DEFAULT NULL,
  `version` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  KEY `fk_movieversion_movie` (`movie_id`),
  KEY `idx_movie_version_featured` (`is_featured`),
  CONSTRAINT `movie_versions_ibfk_1` FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie_images`
--

DROP TABLE IF EXISTS `movie_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movie_images` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `is_artwork` tinyint(1) NOT NULL DEFAULT '0',
  `is_featured` tinyint(1) NOT NULL DEFAULT '0',
  `is_deleted` tinyint(1) DEFAULT '0',
  `is_imported` tinyint(1) DEFAULT '0',
  `image` mediumblob,
  `link_url` varchar(250) DEFAULT NULL,
  `movie_id` bigint(20) NOT NULL,
  `external_id` int(11) DEFAULT NULL,
  `mimetype` varchar(50) DEFAULT NULL,
  `original_name` varchar(100) DEFAULT NULL,
  `etag` char(16) DEFAULT NULL,
  `modified_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unq_movie_images_external` (`external_id`),
  KEY `idx_movie_images__url` (`link_url`),
  KEY `fk_image_movie2` (`movie_id` ASC, `is_deleted` ASC),
  KEY `fk_image_events_idx` (`event_id` ASC, `is_deleted` ASC),
  CONSTRAINT `fk_image_movie2` FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=87251 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;


--
-- Table structure for table `program_events`
--

DROP TABLE IF EXISTS `program_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `program_events` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `description` varchar(300) DEFAULT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime DEFAULT NULL,
  `duration_minutes` int(11) NOT NULL DEFAULT '0',
  `public` tinyint(1) NOT NULL DEFAULT '1',
  `updatable` tinyint(1) NOT NULL DEFAULT '1',
  `price_id` int(11) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  `version` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  KEY `fk_events_price1` (`price_id`),
  KEY `idx_events_times` (`start_time` DESC, `end_time` DESC, `public` ASC),
  CONSTRAINT `fk_events_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movies_for_event`
--

DROP TABLE IF EXISTS `movies_for_event`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movies_for_event` (
  `movie_id` bigint(20) NOT NULL,
  `event_id` bigint(20) NOT NULL,
  PRIMARY KEY (`event_id`,`movie_id`),
  KEY `fk_mfe_to_movie_version` (`movie_id`),
  CONSTRAINT `movies_for_event_ibfk_1` FOREIGN KEY (`movie_id`) REFERENCES `movie_versions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `movies_for_event_ibfk_2` FOREIGN KEY (`event_id`) REFERENCES `program_events` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shows`
--

DROP TABLE IF EXISTS `shows`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `shows` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `start_time` datetime NOT NULL,
  `visitors` int(11) DEFAULT NULL,
  `movie_id` bigint(20) DEFAULT NULL,
  `event_id` bigint(20) DEFAULT NULL,
  `festival_id` bigint(20) DEFAULT NULL,
  `auditorium_id` int(11) DEFAULT NULL,
  `free_visitors` int(11) DEFAULT NULL,
  `extratime_minutes` int(11) DEFAULT NULL,
  `bookable` tinyint(1) DEFAULT NULL,
  `cancelled` tinyint(1) DEFAULT NULL,
  `price_id` int(11) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  KEY `fk_auditorium2` (`auditorium_id`),
  KEY `fk_shows_event1` (`event_id`),
  KEY `fk_shows_movie1` (`movie_id`),
  KEY `fk_shows_festival1` (`festival_id`),
  KEY `fk_shows_price1` (`price_id`),
  KEY `idx_shows_start_time` (`start_time` ASC, `cancelled` ASC),
  CONSTRAINT `fk_auditorium2` FOREIGN KEY (`auditorium_id`) REFERENCES `auditorium` (`id`) ON DELETE SET NULL ON UPDATE SET NULL,
  CONSTRAINT `fk_shows_event1` FOREIGN KEY (`event_id`) REFERENCES `program_events` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shows_festival1` FOREIGN KEY (`festival_id`) REFERENCES `program_festivals` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shows_movie1` FOREIGN KEY (`movie_id`) REFERENCES `movie_versions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shows_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `program_festivals`
--

DROP TABLE IF EXISTS `program_festivals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `program_festivals` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `show_id` bigint(20) DEFAULT NULL,
  `updatable` tinyint(2) NOT NULL DEFAULT '1',
  `public` tinyint(1) DEFAULT '0',
  `start_time` datetime DEFAULT NULL,
  `end_time` datetime NOT NULL,
  `title` varchar(100) NOT NULL DEFAULT '',
  `description` varchar(1000) DEFAULT NULL,
  `image_url` varchar(250) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_festival_show` (`show_id`),
  CONSTRAINT `program_festivals_ibfk_1` FOREIGN KEY (`show_id`) REFERENCES `shows` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `seat`
--

DROP TABLE IF EXISTS `seat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `seat` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `category` varchar(45) DEFAULT NULL,
  `row` int(11) NOT NULL,
  `number` int(11) NOT NULL,
  `auditorium_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_seat_auditorium1` (`auditorium_id`),
  CONSTRAINT `fk_seat_auditorium1` FOREIGN KEY (`auditorium_id`) REFERENCES `auditorium` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `reservation`
--

DROP TABLE IF EXISTS `reservation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `reservation` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(45) NOT NULL,
  `email` varchar(45) NOT NULL,
  `phone` varchar(45) DEFAULT NULL,
  `ticketCount` int(11) NOT NULL,
  `collected` tinyint(1) DEFAULT NULL,
  `show_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_reservation_show1` (`show_id`),
  CONSTRAINT `fk_reservation_show1` FOREIGN KEY (`show_id`) REFERENCES `shows` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `reservationforseat`
--

DROP TABLE IF EXISTS `reservationforseat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `reservationforseat` (
  `reservation_id` bigint(20) NOT NULL,
  `seat_id` int(11) NOT NULL,
  KEY `fk_reservationForSeat_reservation1` (`reservation_id`),
  KEY `fk_reservationForSeat_seat1` (`seat_id`),
  CONSTRAINT `fk_reservationForSeat_reservation1` FOREIGN KEY (`reservation_id`) REFERENCES `reservation` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_reservationForSeat_seat1` FOREIGN KEY (`seat_id`) REFERENCES `seat` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- View movies and versions together
--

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
         mv.external_id AS "movie_versions__external_id", mv.version_image_id AS "movie_versions__version_image_id",
         mv.title AS "movie_versions__title",
         mv.description_short AS "movie_versions__description_short", mv.description AS "movie_versions__description",
         mv.language AS "movie_versions__language", mv.version AS "movie_versions__version",
         mv.is_featured AS "movie_versions__is_featured"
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
