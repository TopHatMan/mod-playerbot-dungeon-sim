CREATE TABLE IF NOT EXISTS `playerbot_guild_mission` (
  `id` BIGINT UNSIGNED NOT NULL,
  `owner_guid` INT UNSIGNED NOT NULL,
  `guild_id` INT UNSIGNED NOT NULL,
  `dungeon_template_id` INT UNSIGNED NOT NULL,
  `dungeon_name` VARCHAR(100) NOT NULL,
  `state` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 active, 1 completed, 2 cancelled',
  `started_at` INT UNSIGNED NOT NULL,
  `ends_at` INT UNSIGNED NOT NULL,
  `completed_at` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_guild_state` (`guild_id`,`state`),
  KEY `idx_ends` (`state`,`ends_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `playerbot_guild_mission_member` (
  `mission_id` BIGINT UNSIGNED NOT NULL,
  `guid` INT UNSIGNED NOT NULL,
  `role` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `rewarded` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`mission_id`,`guid`),
  KEY `idx_guid_rewarded` (`guid`,`rewarded`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
