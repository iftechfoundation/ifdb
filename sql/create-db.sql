CREATE DATABASE IF NOT EXISTS ifdb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS ifdb;
USE ifdb;


CREATE TABLE `stopwords` (
  `value` varchar(30) NOT NULL,
  PRIMARY KEY (`value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
INSERT INTO `stopwords` VALUES ('a'), ('an'), ('and'), ('of'), ('the');
