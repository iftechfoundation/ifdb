-- migrate:up
ALTER TABLE `users` DROP COLUMN IF EXISTS `mirrorid`;

-- migrate:down
ALTER TABLE `users`
  ADD COLUMN IF NOT EXISTS `mirrorid` int(11) unsigned NOT NULL DEFAULT 100 AFTER `publiclists`;
