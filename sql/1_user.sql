DROP TABLE IF EXISTS site_users;
CREATE TABLE IF NOT EXISTS site_users (
  user_id int NOT NULL AUTO_INCREMENT,
  login varchar(255) NOT NULL,
  fullname text NOT NULL,
  password char(128) NOT NULL,
  is_author tinyint(1) NOT NULL DEFAULT 0,
  is_admin tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id),
  UNIQUE KEY unq_users_login (login)
) DEFAULT CHARSET=utf8;
