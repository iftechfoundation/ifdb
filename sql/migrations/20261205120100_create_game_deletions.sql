-- migrate:up
CREATE TABLE IF NOT EXISTS `game_deletions` (
  `deletionid` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `gameid` varchar(32) NOT NULL,
  `title` longtext NOT NULL,
  `author` longtext NOT NULL,
  `deletedby` varchar(32) DEFAULT NULL,
  `deleted` datetime NOT NULL,
  `restoredby` varchar(32) DEFAULT NULL,
  `restored` datetime DEFAULT NULL,
  PRIMARY KEY (`deletionid`),
  KEY `gameid` (`gameid`),
  KEY `deletedby` (`deletedby`),
  KEY `restoredby` (`restoredby`),
  CONSTRAINT `fk_game_deletions_deletedby` FOREIGN KEY (`deletedby`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_game_deletions_restoredby` FOREIGN KEY (`restoredby`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `game_deletion_rows` (
  `deletionrowid` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `deletionid` bigint(20) unsigned NOT NULL,
  `step` int(11) NOT NULL,
  `tablename` varchar(64) NOT NULL,
  `userid` varchar(32) DEFAULT NULL,
  `data` longtext NOT NULL CHECK (json_valid(`data`)),
  PRIMARY KEY (`deletionrowid`),
  KEY `deletionid` (`deletionid`, `step`),
  KEY `userid` (`userid`),
  CONSTRAINT `fk_game_deletion_rows_deletionid` FOREIGN KEY (`deletionid`) REFERENCES `game_deletions` (`deletionid`) ON DELETE CASCADE,
  CONSTRAINT `fk_game_deletion_rows_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- migrate:down
DROP TABLE IF EXISTS `game_deletion_rows`;
DROP TABLE IF EXISTS `game_deletions`;
