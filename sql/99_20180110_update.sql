ALTER TABLE `sputnik`.`movie_versions`
ADD COLUMN   `version_image_id` BIGINT(20) NOT NULL DEFAULT '0' AFTER 'external_id';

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
