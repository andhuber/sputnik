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
-- Table structure for table `image`
--

DROP TABLE IF EXISTS `image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `image` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `isLogo` tinyint(1) NOT NULL DEFAULT '0',
  `isFeatured` tinyint(1) NOT NULL DEFAULT '0',
  `isDeleted` tinyint(1) NULL DEFAULT 0,
  `image` mediumblob,
  `linkUrl` varchar(250) DEFAULT NULL,
  `movie_id` bigint NOT NULL,
  `external_id` int(11) DEFAULT NULL,
  `mimetype` varchar(50) DEFAULT NULL,
  `original_name` varchar(100) DEFAULT NULL,
  `etag` char(16) default null,
  `modified_time` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `url` (`linkUrl`),
  UNIQUE KEY `external` (`external_id`),
  KEY `fk_image_movie1` (`movie_id`),
  CONSTRAINT `fk_image_movie1` FOREIGN KEY (`movie_id`) REFERENCES `movie` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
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
-- Table structure for table `reservationforseat`
--

DROP TABLE IF EXISTS `reservationforseat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `reservationforseat` (
  `reservation_id` bigint NOT NULL,
  `seat_id` int(11) NOT NULL,
  KEY `fk_reservationForSeat_reservation1` (`reservation_id`),
  KEY `fk_reservationForSeat_seat1` (`seat_id`),
  CONSTRAINT `fk_reservationForSeat_reservation1` FOREIGN KEY (`reservation_id`) REFERENCES `reservation` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_reservationForSeat_seat1` FOREIGN KEY (`seat_id`) REFERENCES `seat` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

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
-- Table structure for table `event`
--

DROP TABLE IF EXISTS `event`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `event` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `description` varchar(300) DEFAULT NULL,
  `startTime` datetime NOT NULL,
  `durationMinutes` int(11) NOT NULL,
  `public` tinyint(1) NOT NULL DEFAULT '1',
  `price_id` int(11) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  KEY `fk_event_price1` (`price_id`),
  CONSTRAINT `fk_event_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `ticketsale`
--

DROP TABLE IF EXISTS `ticketsale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ticketsale` (
  `id` bigint NOT NULL AUTO_INCREMENT,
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
-- Table structure for table `show`
--

DROP TABLE IF EXISTS `show`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `show` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `startTime` datetime NOT NULL,
  `visitors` int(11) DEFAULT NULL,
  `movie_id` bigint NOT NULL,
  `auditorium_id` int(11) DEFAULT NULL,
  `freeVisitors` int(11) DEFAULT NULL,
  `extraTimeMinutes` int(11) DEFAULT NULL,
  `bookable` tinyint(1) DEFAULT NULL,
  `cancelled` tinyint(1) DEFAULT NULL,
  `event_id` bigint DEFAULT NULL,
  `price_id` int(11) DEFAULT NULL,
  `version` varchar(30) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`),
  KEY `fk_show_movie1` (`movie_id`),
  KEY `fk_show_event1` (`event_id`),
  KEY `fk_show_price1` (`price_id`),
  KEY `fk_auditorium1` (`auditorium_id`),
  CONSTRAINT `fk_auditorium1` FOREIGN KEY (`auditorium_id`) REFERENCES `auditorium` (`id`) ON DELETE SET NULL ON UPDATE SET NULL,
  CONSTRAINT `fk_show_event1` FOREIGN KEY (`event_id`) REFERENCES `event` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_show_movie1` FOREIGN KEY (`movie_id`) REFERENCES `movie` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_show_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `reservation`
--

DROP TABLE IF EXISTS `reservation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `reservation` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(45) NOT NULL,
  `email` varchar(45) NOT NULL,
  `phone` varchar(45) DEFAULT NULL,
  `ticketCount` int(11) NOT NULL,
  `collected` tinyint(1) DEFAULT NULL,
  `show_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_reservation_show1` (`show_id`),
  CONSTRAINT `fk_reservation_show1` FOREIGN KEY (`show_id`) REFERENCES `show` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movie`
--

DROP TABLE IF EXISTS `movie`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `movie` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `originalTitle` varchar(100) NOT NULL DEFAULT '',
  `descriptionShort` varchar(100) DEFAULT NULL,
  `descriptionLong` varchar(3000) DEFAULT NULL,
  `title` varchar(45) NOT NULL DEFAULT '',
  `rating` varchar(45) DEFAULT NULL,
  `durationMinutes` int(11) NOT NULL,
  `genre` varchar(45) DEFAULT NULL,
  `country` varchar(60) DEFAULT NULL,
  `year` int(11) DEFAULT NULL,
  `producer` varchar(45) DEFAULT NULL,
  `distributor` varchar(100) DEFAULT NULL,
  `director` varchar(45) NOT NULL DEFAULT '',
  `cast` varchar(200) DEFAULT NULL,
  `flag3D` tinyint(1) DEFAULT NULL,
  `flagDigital` tinyint(1) DEFAULT NULL,
  `trailerLink` varchar(100) DEFAULT NULL,
  `website` varchar(100) DEFAULT NULL,
  `external_id` int(11) NOT NULL,
  `updatable` tinyint(4) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `external` (`external_id`)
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
-- Table structure for table `booking`
--

DROP TABLE IF EXISTS `booking`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `booking` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `dateTime` datetime NOT NULL,
  `title` varchar(45) NOT NULL,
  `durationMinutes` int(11) NOT NULL,
  `bookable` tinyint(1) NOT NULL,
  `cancelled` tinyint(1) DEFAULT NULL,
  `visitors` varchar(45) DEFAULT NULL,
  `auditorium_id` int(11) NOT NULL,
  `event_id` bigint DEFAULT NULL,
  `price_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_booking_auditorium1` (`auditorium_id`),
  KEY `fk_booking_event1` (`event_id`),
  KEY `fk_booking_price1` (`price_id`),
  CONSTRAINT `fk_booking_auditorium1` FOREIGN KEY (`auditorium_id`) REFERENCES `auditorium` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_booking_event1` FOREIGN KEY (`event_id`) REFERENCES `event` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_booking_price1` FOREIGN KEY (`price_id`) REFERENCES `price` (`id`) ON DELETE NO ACTION ON UPDATE NO ACTION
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


DROP TABLE IF EXISTS `movie_previews`;
CREATE TABLE `movie_previews` (
  id bigint NOT NULL AUTO_INCREMENT,
  published tinyint NOT NULL DEFAULT 0,
  image_id bigint NOT NULL DEFAULT 0,
  image_url varchar(250) NOT NULL DEFAULT '',
  link_url varchar(250) DEFAULT '',
  title varchar(150) NOT NULL,
  lang varchar(20) NOT NULL DEFAULT '',
  date_from varchar(50) NOT NULL DEFAULT '',
  description varchar(1000) NOT NULL DEFAULT '',
  PRIMARY KEY(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;


DROP TABLE IF EXISTS `movies_for_event`;
CREATE TABLE `movies_for_event` (
  movie_id bigint NOT NULL,
  event_id bigint NOT NULL,
  PRIMARY KEY(event_id, movie_id),
  FOREIGN KEY fk_mfe_to_movie (movie_id) REFERENCES `movie` (id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY fk_mfe_to_event (event_id) REFERENCES `event` (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;



/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2014-09-03 10:27:52
