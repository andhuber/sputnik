CREATE TABLE IF NOT EXISTS dbix_versions (
  id int NOT NULL AUTO_INCREMENT,
  version varchar(50) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY dbix_versions (version)
);
