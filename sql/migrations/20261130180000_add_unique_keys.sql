-- migrate:up
CREATE TEMPORARY TABLE `dupreviews` (PRIMARY KEY (`id`))
  SELECT DISTINCT a.`id` FROM `reviews` a JOIN `reviews` b
    ON b.`gameid` = a.`gameid` AND b.`userid` = a.`userid`
   AND a.`special` IS NULL AND b.`special` IS NULL
   AND ((b.`review` IS NOT NULL) > (a.`review` IS NOT NULL)
     OR (b.`review` IS NOT NULL) = (a.`review` IS NOT NULL) AND b.`id` > a.`id`);
DELETE FROM `ucomments` WHERE `reviewid` IN (SELECT `id` FROM `dupreviews`);
DELETE FROM `reviewtags` WHERE `reviewid` IN (SELECT `id` FROM `dupreviews`);
DELETE FROM `reviewvotes` WHERE `reviewid` IN (SELECT `id` FROM `dupreviews`);
DELETE FROM `reviewflags` WHERE `reviewid` IN (SELECT `id` FROM `dupreviews`);
DELETE FROM `reviews` WHERE `id` IN (SELECT `id` FROM `dupreviews`);
DROP TEMPORARY TABLE `dupreviews`;

UPDATE `reclistitems` a JOIN (
    SELECT `listid`, `gameid`, MIN(`displayorder`) AS `displayorder`,
      GROUP_CONCAT(NULLIF(`comments`, '') ORDER BY `displayorder` SEPARATOR '\n\n') AS `comments`
    FROM `reclistitems` GROUP BY `listid`, `gameid`
    HAVING COUNT(*) > 1 AND COUNT(DISTINCT `comments`) > 1) b
  ON b.`listid` = a.`listid` AND b.`gameid` = a.`gameid` AND b.`displayorder` = a.`displayorder`
SET a.`comments` = b.`comments`;
DELETE a FROM `reclistitems` a JOIN `reclistitems` b
  ON b.`listid` = a.`listid` AND b.`gameid` = a.`gameid`
 AND (b.`displayorder` < a.`displayorder`
   OR b.`displayorder` = a.`displayorder` AND b.`reclistitemid` < a.`reclistitemid`);

DELETE a FROM `clubmembers` a JOIN `clubmembers` b
  ON b.`clubid` = a.`clubid` AND b.`userid` = a.`userid`
 AND b.`clubmemberid` < a.`clubmemberid`;
DELETE a FROM `comps_history` a JOIN `comps_history` b
  ON b.`compid` = a.`compid` AND b.`pagevsn` = a.`pagevsn`
 AND b.`comphistoryid` < a.`comphistoryid`;
DELETE a FROM `compprofilelinks` a JOIN `compprofilelinks` b
  ON b.`compid` = a.`compid` AND b.`userid` = a.`userid` AND b.`role` = a.`role`
 AND b.`compprofilelinkid` < a.`compprofilelinkid`;
DELETE a FROM `crossrecs` a JOIN `crossrecs` b
  ON b.`fromgame` = a.`fromgame` AND b.`togame` = a.`togame` AND b.`userid` = a.`userid`
 AND b.`id` < a.`id`;
DELETE a FROM `extreviews` a JOIN `extreviews` b
  ON b.`reviewid` = a.`reviewid`
 AND b.`extreviewid` < a.`extreviewid`;
DELETE a FROM `formatprivs` a JOIN `formatprivs` b
  ON b.`userid` = a.`userid` AND b.`fmtid` = a.`fmtid`
 AND b.`formatprivid` < a.`formatprivid`;
DELETE a FROM `gameprofilelinks` a JOIN `gameprofilelinks` b
  ON b.`gameid` = a.`gameid` AND b.`userid` = a.`userid`
 AND b.`gameprofilelinkid` < a.`gameprofilelinkid`;
DELETE a FROM `games_history` a JOIN `games_history` b
  ON b.`id` = a.`id` AND b.`pagevsn` = a.`pagevsn`
 AND b.`gamehistoryid` < a.`gamehistoryid`;
CREATE TEMPORARY TABLE `duptaggames` (PRIMARY KEY (`gameid`))
  SELECT DISTINCT a.`gameid` FROM `gametags` a JOIN `gametags` b
    ON b.`gameid` = a.`gameid` AND b.`userid` = a.`userid` AND b.`tag` = a.`tag`
   AND b.`gametagid` < a.`gametagid`;
DELETE a FROM `gametags` a JOIN `gametags` b
  ON b.`gameid` = a.`gameid` AND b.`userid` = a.`userid` AND b.`tag` = a.`tag`
 AND b.`gametagid` < a.`gametagid`;
UPDATE `games` SET `tags` =
    (SELECT GROUP_CONCAT(`tag` SEPARATOR ',') FROM `gametags` WHERE `gameid` = `games`.`id`)
  WHERE `id` IN (SELECT `gameid` FROM `duptaggames`);
DROP TEMPORARY TABLE `duptaggames`;
DELETE a FROM `gamexrefs` a JOIN `gamexrefs` b
  ON b.`fromid` = a.`fromid` AND b.`toid` = a.`toid` AND b.`reftype` = a.`reftype`
 AND b.`gamexrefid` < a.`gamexrefid`;
DELETE a FROM `osprivs` a JOIN `osprivs` b
  ON b.`userid` = a.`userid` AND b.`osid` = a.`osid`
 AND b.`osprivid` < a.`osprivid`;
DELETE a FROM `playedgames` a JOIN `playedgames` b
  ON b.`userid` = a.`userid` AND b.`gameid` = a.`gameid`
 AND b.`playedgameid` < a.`playedgameid`;
DELETE a FROM `pollcomments` a JOIN `pollcomments` b
  ON b.`pollid` = a.`pollid` AND b.`gameid` = a.`gameid`
 AND b.`pollcommentid` < a.`pollcommentid`;
DELETE a FROM `pollvotes` a JOIN `pollvotes` b
  ON b.`pollid` = a.`pollid` AND b.`gameid` = a.`gameid` AND b.`userid` = a.`userid`
 AND b.`pollvoteid` < a.`pollvoteid`;
DELETE a FROM `reviewflags` a JOIN `reviewflags` b
  ON b.`reviewid` = a.`reviewid` AND b.`flagger` = a.`flagger` AND b.`flagtype` = a.`flagtype`
 AND b.`reviewflagid` < a.`reviewflagid`;
DELETE a FROM `reviewtags` a JOIN `reviewtags` b
  ON b.`reviewid` = a.`reviewid` AND b.`tag` = a.`tag`
 AND b.`reviewtagid` < a.`reviewtagid`;
DELETE a FROM `unwishlists` a JOIN `unwishlists` b
  ON b.`userid` = a.`userid` AND b.`gameid` = a.`gameid`
 AND b.`unwishlistid` < a.`unwishlistid`;
DELETE a FROM `userfilters` a JOIN `userfilters` b
  ON b.`userid` = a.`userid` AND b.`targetuserid` = a.`targetuserid`
 AND b.`userfilterid` < a.`userfilterid`;
DELETE a FROM `wishlists` a JOIN `wishlists` b
  ON b.`userid` = a.`userid` AND b.`gameid` = a.`gameid`
 AND b.`wishlistid` < a.`wishlistid`;

ALTER TABLE `clubmembers`
  ADD UNIQUE KEY `uk_clubmembers` (`clubid`, `userid`);
ALTER TABLE `comps_history`
  ADD UNIQUE KEY `uk_comps_history` (`compid`, `pagevsn`);
ALTER TABLE `compprofilelinks`
  ADD UNIQUE KEY `uk_compprofilelinks` (`compid`, `userid`, `role`);
ALTER TABLE `crossrecs`
  ADD UNIQUE KEY `uk_crossrecs` (`fromgame`, `togame`, `userid`);
ALTER TABLE `extreviews`
  ADD UNIQUE KEY `uk_extreviews` (`reviewid`);
ALTER TABLE `formatprivs`
  ADD UNIQUE KEY `uk_formatprivs` (`userid`, `fmtid`);
ALTER TABLE `gameprofilelinks`
  ADD UNIQUE KEY `uk_gameprofilelinks` (`gameid`, `userid`);
ALTER TABLE `games_history`
  ADD UNIQUE KEY `uk_games_history` (`id`, `pagevsn`);
ALTER TABLE `gametags`
  ADD UNIQUE KEY `uk_gametags` (`gameid`, `userid`, `tag`);
ALTER TABLE `gamexrefs`
  ADD UNIQUE KEY `uk_gamexrefs` (`fromid`, `toid`, `reftype`);
ALTER TABLE `osprivs`
  ADD UNIQUE KEY `uk_osprivs` (`userid`, `osid`);
ALTER TABLE `playedgames`
  ADD UNIQUE KEY `uk_playedgames` (`userid`, `gameid`);
ALTER TABLE `pollcomments`
  ADD UNIQUE KEY `uk_pollcomments` (`pollid`, `gameid`);
ALTER TABLE `pollvotes`
  ADD UNIQUE KEY `uk_pollvotes` (`pollid`, `gameid`, `userid`);
ALTER TABLE `reclistitems`
  ADD UNIQUE KEY `uk_reclistitems` (`listid`, `gameid`);
ALTER TABLE `reviews`
  ADD COLUMN `memberuserid` varchar(32) AS (IF(`special` IS NULL, `userid`, NULL)) STORED,
  ADD UNIQUE KEY `uk_reviews` (`gameid`, `memberuserid`);
ALTER TABLE `reviewflags`
  ADD UNIQUE KEY `uk_reviewflags` (`reviewid`, `flagger`, `flagtype`);
ALTER TABLE `reviewtags`
  ADD UNIQUE KEY `uk_reviewtags` (`reviewid`, `tag`);
ALTER TABLE `unwishlists`
  ADD UNIQUE KEY `uk_unwishlists` (`userid`, `gameid`);
ALTER TABLE `userfilters`
  ADD UNIQUE KEY `uk_userfilters` (`userid`, `targetuserid`);
ALTER TABLE `wishlists`
  ADD UNIQUE KEY `uk_wishlists` (`userid`, `gameid`);

-- migrate:down
ALTER TABLE `clubmembers` DROP KEY `uk_clubmembers`;
ALTER TABLE `comps_history` DROP KEY `uk_comps_history`;
ALTER TABLE `compprofilelinks` DROP KEY `uk_compprofilelinks`;
ALTER TABLE `crossrecs` DROP KEY `uk_crossrecs`;
ALTER TABLE `extreviews` DROP KEY `uk_extreviews`;
ALTER TABLE `formatprivs`
  ADD KEY IF NOT EXISTS `fk_formatprivs_userid` (`userid`),
  DROP KEY `uk_formatprivs`;
ALTER TABLE `gameprofilelinks` DROP KEY `uk_gameprofilelinks`;
ALTER TABLE `games_history` DROP KEY `uk_games_history`;
ALTER TABLE `gametags` DROP KEY `uk_gametags`;
ALTER TABLE `gamexrefs` DROP KEY `uk_gamexrefs`;
ALTER TABLE `osprivs`
  ADD KEY IF NOT EXISTS `fk_osprivs_userid` (`userid`),
  DROP KEY `uk_osprivs`;
ALTER TABLE `playedgames` DROP KEY `uk_playedgames`;
ALTER TABLE `pollcomments` DROP KEY `uk_pollcomments`;
ALTER TABLE `pollvotes` DROP KEY `uk_pollvotes`;
ALTER TABLE `reclistitems` DROP KEY `uk_reclistitems`;
ALTER TABLE `reviews`
  DROP KEY `uk_reviews`,
  DROP COLUMN `memberuserid`;
ALTER TABLE `reviewflags` DROP KEY `uk_reviewflags`;
ALTER TABLE `reviewtags` DROP KEY `uk_reviewtags`;
ALTER TABLE `unwishlists` DROP KEY `uk_unwishlists`;
ALTER TABLE `userfilters` DROP KEY `uk_userfilters`;
ALTER TABLE `wishlists` DROP KEY `uk_wishlists`;
