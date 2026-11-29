-- migrate:up
ALTER TABLE `reviews` MODIFY `userid` varchar(32) DEFAULT NULL;
ALTER TABLE `gametags` MODIFY `userid` varchar(32) DEFAULT NULL;
ALTER TABLE `games` MODIFY `editedby` varchar(32) DEFAULT NULL;
ALTER TABLE `games_history` MODIFY `editedby` varchar(32) DEFAULT NULL;
ALTER TABLE `competitions` MODIFY `editedby` varchar(32) DEFAULT NULL;
ALTER TABLE `comps_history` MODIFY `editedby` varchar(32) DEFAULT NULL;
ALTER TABLE `audit` MODIFY `userid` varchar(32) DEFAULT NULL;

UPDATE `reviews` SET `userid` = NULL WHERE `userid` IN ('', '$system');
UPDATE `gametags` SET `userid` = NULL WHERE `userid` = '$system';
UPDATE `games` SET `editedby` = NULL
  WHERE `editedby` NOT IN (SELECT `id` FROM `users`);
UPDATE `games_history` SET `editedby` = NULL
  WHERE `editedby` NOT IN (SELECT `id` FROM `users`);
UPDATE `competitions` SET `editedby` = NULL
  WHERE `editedby` NOT IN (SELECT `id` FROM `users`);
UPDATE `comps_history` SET `editedby` = NULL
  WHERE `editedby` NOT IN (SELECT `id` FROM `users`);
UPDATE `audit` SET `userid` = NULL
  WHERE `userid` NOT IN (SELECT `id` FROM `users`);
UPDATE `users` SET `stylesheetid` = NULL
  WHERE `stylesheetid` NOT IN (SELECT `stylesheetid` FROM `stylesheets`);

-- migrate:down
UPDATE `reviews` SET `userid` = IF(`special` = 4, '$system', '')
  WHERE `userid` IS NULL;
UPDATE `gametags` SET `userid` = '$system' WHERE `userid` IS NULL;
UPDATE `games` SET `editedby` = '' WHERE `editedby` IS NULL;
UPDATE `games_history` SET `editedby` = '' WHERE `editedby` IS NULL;
UPDATE `competitions` SET `editedby` = '' WHERE `editedby` IS NULL;
UPDATE `comps_history` SET `editedby` = '' WHERE `editedby` IS NULL;
UPDATE `audit` SET `userid` = '' WHERE `userid` IS NULL;

ALTER TABLE `reviews` MODIFY `userid` varchar(32) NOT NULL DEFAULT '';
ALTER TABLE `gametags` MODIFY `userid` varchar(32) NOT NULL DEFAULT '';
ALTER TABLE `games` MODIFY `editedby` varchar(32) NOT NULL DEFAULT '';
ALTER TABLE `games_history` MODIFY `editedby` varchar(32) NOT NULL DEFAULT '';
ALTER TABLE `competitions` MODIFY `editedby` varchar(32) NOT NULL;
ALTER TABLE `comps_history` MODIFY `editedby` varchar(32) NOT NULL;
ALTER TABLE `audit` MODIFY `userid` varchar(32) NOT NULL DEFAULT '';
