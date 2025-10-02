-- This file marks the completion of database initialization
-- It will be executed after lidium.sql
CREATE TABLE IF NOT EXISTS `init_status` (
  `id` int NOT NULL AUTO_INCREMENT,
  `init_complete` tinyint(1) DEFAULT '1',
  `init_timestamp` timestamp DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `init_status` (`init_complete`) VALUES (1);
