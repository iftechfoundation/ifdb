-- migrate:up
DELETE FROM `ucomments`
  WHERE `userid` NOT IN (SELECT `id` FROM `users`)
     OR `private` NOT IN (SELECT `id` FROM `users`);

DELETE FROM `reclistitems` WHERE `listid` IN
  (SELECT `id` FROM `reclists` WHERE `userid` NOT IN (SELECT `id` FROM `users`));
DELETE FROM `reclists` WHERE `userid` NOT IN (SELECT `id` FROM `users`);

DELETE FROM `pollvotes` WHERE `pollid` IN
  (SELECT `pollid` FROM `polls` WHERE `userid` NOT IN (SELECT `id` FROM `users`));
DELETE FROM `pollcomments` WHERE `pollid` IN
  (SELECT `pollid` FROM `polls` WHERE `userid` NOT IN (SELECT `id` FROM `users`));
DELETE FROM `polls` WHERE `userid` NOT IN (SELECT `id` FROM `users`);

CREATE TEMPORARY TABLE `orphanreviews` (PRIMARY KEY (`id`))
  SELECT `id` FROM `reviews`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `reviewtags` WHERE `reviewid` IN (SELECT `id` FROM `orphanreviews`);
DELETE FROM `reviewvotes` WHERE `reviewid` IN (SELECT `id` FROM `orphanreviews`);
DELETE FROM `reviewflags` WHERE `reviewid` IN (SELECT `id` FROM `orphanreviews`);
DELETE FROM `extreviews` WHERE `reviewid` IN (SELECT `id` FROM `orphanreviews`);
DELETE FROM `reviews` WHERE `id` IN (SELECT `id` FROM `orphanreviews`);
DROP TEMPORARY TABLE `orphanreviews`;

DELETE FROM `ucomments`
  WHERE `source` NOT IN ('R', 'L', 'P', 'U')
     OR `source` = 'R' AND (`sourceid` NOT REGEXP '^[0-9]+$'
       OR NOT EXISTS (SELECT 1 FROM `reviews` r WHERE r.`id` = `sourceid`))
     OR `source` = 'L' AND NOT EXISTS (SELECT 1 FROM `reclists` l WHERE l.`id` = `sourceid`)
     OR `source` = 'P' AND NOT EXISTS (SELECT 1 FROM `polls` p WHERE p.`pollid` = `sourceid`)
     OR `source` = 'U' AND NOT EXISTS (SELECT 1 FROM `users` u WHERE u.`id` = `sourceid`);
UPDATE `ucomments` SET `parent` = NULL
  WHERE `parent` NOT IN (SELECT `commentid` FROM `ucomments`);

DELETE FROM `reviewtags` WHERE `reviewid` NOT IN (SELECT `id` FROM `reviews`);
DELETE FROM `reviewvotes`
  WHERE `reviewid` NOT IN (SELECT `id` FROM `reviews`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `reviewflags`
  WHERE `reviewid` NOT IN (SELECT `id` FROM `reviews`)
     OR `flagger` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `extreviews`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `reviewid` NOT IN (SELECT `id` FROM `reviews`);

DELETE FROM `compgames` WHERE `gameid` NOT IN (SELECT `id` FROM `games`);
DELETE FROM `crossrecs`
  WHERE `fromgame` NOT IN (SELECT `id` FROM `games`)
     OR `togame` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `gamefwds` WHERE `fwdgameid` NOT IN (SELECT `id` FROM `games`);
DELETE FROM `gamelinks` WHERE `gameid` NOT IN (SELECT `id` FROM `games`);
DELETE FROM `gameprofilelinks`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `games_history` WHERE `id` NOT IN (SELECT `id` FROM `games`);
DELETE FROM `gametags`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `gamexrefs`
  WHERE `fromid` NOT IN (SELECT `id` FROM `games`)
     OR `toid` NOT IN (SELECT `id` FROM `games`)
     OR `reftype` NOT IN (SELECT `reftype` FROM `gamexreftypes`);
DELETE FROM `ifids` WHERE `gameid` NOT IN (SELECT `id` FROM `games`);
DELETE FROM `playedgames`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `playertimes`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `pollcomments`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `pollid` NOT IN (SELECT `pollid` FROM `polls`);
DELETE FROM `pollvotes`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `pollid` NOT IN (SELECT `pollid` FROM `polls`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `reclistitems`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `listid` NOT IN (SELECT `id` FROM `reclists`);
DELETE FROM `unwishlists`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `wishlists`
  WHERE `gameid` NOT IN (SELECT `id` FROM `games`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);

DELETE FROM `compdivs` WHERE `compid` NOT IN (SELECT `compid` FROM `competitions`);
DELETE FROM `compgames`
  WHERE `compid` NOT IN (SELECT `compid` FROM `competitions`)
     OR `divid` NOT IN (SELECT `divid` FROM `compdivs`);
DELETE FROM `compprofilelinks`
  WHERE `compid` NOT IN (SELECT `compid` FROM `competitions`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `comps_history` WHERE `compid` NOT IN (SELECT `compid` FROM `competitions`);

DELETE FROM `clubmembers`
  WHERE `clubid` NOT IN (SELECT `clubid` FROM `clubs`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);

DELETE FROM `news`
  WHERE `source` NOT IN ('G', 'C', 'U')
     OR `source` = 'G' AND `sourceid` NOT IN (SELECT `id` FROM `games`)
     OR `source` = 'C' AND `sourceid` NOT IN (SELECT `compid` FROM `competitions`)
     OR `source` = 'U' AND `sourceid` NOT IN (SELECT `clubid` FROM `clubs`)
     OR `userid` NOT IN (SELECT `id` FROM `users`);
UPDATE `news` SET `supersedes` = NULL
  WHERE `supersedes` NOT IN (SELECT `newsid` FROM `news`);
UPDATE `news` SET `original` = NULL
  WHERE `original` NOT IN (SELECT `newsid` FROM `news`);

DELETE FROM `logins` WHERE `uid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `persistentsessions` WHERE `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `throttle` WHERE `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `userfilters`
  WHERE `userid` NOT IN (SELECT `id` FROM `users`)
     OR `targetuserid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `formatprivs`
  WHERE `userid` NOT IN (SELECT `id` FROM `users`)
     OR `fmtid` NOT IN (SELECT `id` FROM `filetypes`);
DELETE FROM `osprivs`
  WHERE `userid` NOT IN (SELECT `id` FROM `users`)
     OR `osid` NOT IN (SELECT `id` FROM `operatingsystems`);
UPDATE `users` SET `stylesheetid` = NULL WHERE `stylesheetid` IN
  (SELECT `stylesheetid` FROM `stylesheets` WHERE `userid` NOT IN (SELECT `id` FROM `users`));
DELETE FROM `stylesheets` WHERE `userid` NOT IN (SELECT `id` FROM `users`);
DELETE FROM `stylepics` WHERE `userid` NOT IN (SELECT `id` FROM `users`);

UPDATE `gamelinks` SET `fmtid` = 35
  WHERE `fmtid` NOT IN (SELECT `id` FROM `filetypes`);
UPDATE `gamelinks` SET `compression` = NULL
  WHERE `compression` NOT IN (SELECT `id` FROM `filetypes`);
UPDATE `gamelinks` SET `osvsn` = NULL
  WHERE `osvsn` NOT IN (SELECT `vsnid` FROM `osversions`
                        WHERE `osid` IN (SELECT `id` FROM `operatingsystems`));
UPDATE `gamelinks` SET `osid` = NULL
  WHERE `osid` NOT IN (SELECT `id` FROM `operatingsystems`);
UPDATE `users` SET `defaultosvsn` = NULL
  WHERE `defaultosvsn` NOT IN (SELECT `vsnid` FROM `osversions`
                               WHERE `osid` IN (SELECT `id` FROM `operatingsystems`));
UPDATE `users` SET `defaultos` = NULL
  WHERE `defaultos` NOT IN (SELECT `id` FROM `operatingsystems`);
DELETE FROM `osversions` WHERE `osid` NOT IN (SELECT `id` FROM `operatingsystems`);
UPDATE `reviews` SET `special` = NULL
  WHERE `special` NOT IN (SELECT `id` FROM `specialreviewers`);

DELETE FROM `gameRatingsSandbox0_mv` WHERE `gameid` NOT IN (SELECT `id` FROM `games`);
DELETE FROM `gametimes_mv` WHERE `gameid` NOT IN (SELECT `id` FROM `games`);
DELETE FROM `recentgamenews_mv` WHERE `news_id` NOT IN (SELECT `newsid` FROM `news`);
DELETE FROM `userScores_mv` WHERE `userid` NOT IN (SELECT `id` FROM `users`);

-- migrate:down
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Irreversible: the orphaned rows are gone';
