-- migrate:up
ALTER TABLE `specialreviewers` MODIFY `id` int(10) unsigned NOT NULL DEFAULT 0;
ALTER TABLE `audit`
  ADD CONSTRAINT `fk_audit_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `clubmembers`
  ADD CONSTRAINT `fk_clubmembers_clubid` FOREIGN KEY (`clubid`) REFERENCES `clubs` (`clubid`),
  ADD CONSTRAINT `fk_clubmembers_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `compdivs`
  ADD CONSTRAINT `fk_compdivs_compid` FOREIGN KEY (`compid`) REFERENCES `competitions` (`compid`);
ALTER TABLE `compgames`
  MODIFY `divid` bigint(20) unsigned NOT NULL,
  ADD CONSTRAINT `fk_compgames_compid` FOREIGN KEY (`compid`) REFERENCES `competitions` (`compid`),
  ADD CONSTRAINT `fk_compgames_divid` FOREIGN KEY (`divid`) REFERENCES `compdivs` (`divid`),
  ADD CONSTRAINT `fk_compgames_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`);
ALTER TABLE `competitions`
  ADD CONSTRAINT `fk_competitions_editedby` FOREIGN KEY (`editedby`) REFERENCES `users` (`id`);
ALTER TABLE `compprofilelinks`
  ADD CONSTRAINT `fk_compprofilelinks_compid` FOREIGN KEY (`compid`) REFERENCES `competitions` (`compid`),
  ADD CONSTRAINT `fk_compprofilelinks_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `comps_history`
  ADD CONSTRAINT `fk_comps_history_compid` FOREIGN KEY (`compid`) REFERENCES `competitions` (`compid`),
  ADD CONSTRAINT `fk_comps_history_editedby` FOREIGN KEY (`editedby`) REFERENCES `users` (`id`);
ALTER TABLE `crossrecs`
  ADD KEY IF NOT EXISTS `fromgame` (`fromgame`),
  ADD KEY IF NOT EXISTS `togame` (`togame`),
  ADD CONSTRAINT `fk_crossrecs_fromgame` FOREIGN KEY (`fromgame`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_crossrecs_togame` FOREIGN KEY (`togame`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_crossrecs_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `extreviews`
  ADD CONSTRAINT `fk_extreviews_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_extreviews_reviewid` FOREIGN KEY (`reviewid`) REFERENCES `reviews` (`id`);
ALTER TABLE `formatprivs`
  ADD CONSTRAINT `fk_formatprivs_fmtid` FOREIGN KEY (`fmtid`) REFERENCES `filetypes` (`id`),
  ADD CONSTRAINT `fk_formatprivs_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `gamefwds`
  ADD KEY IF NOT EXISTS `fwdgameid` (`fwdgameid`),
  ADD CONSTRAINT `fk_gamefwds_fwdgameid` FOREIGN KEY (`fwdgameid`) REFERENCES `games` (`id`);
ALTER TABLE `gamelinks`
  ADD CONSTRAINT `fk_gamelinks_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_gamelinks_fmtid` FOREIGN KEY (`fmtid`) REFERENCES `filetypes` (`id`),
  ADD CONSTRAINT `fk_gamelinks_compression` FOREIGN KEY (`compression`) REFERENCES `filetypes` (`id`),
  ADD CONSTRAINT `fk_gamelinks_osid` FOREIGN KEY (`osid`) REFERENCES `operatingsystems` (`id`),
  ADD CONSTRAINT `fk_gamelinks_osvsn` FOREIGN KEY (`osvsn`) REFERENCES `osversions` (`vsnid`);
ALTER TABLE `gameprofilelinks`
  ADD CONSTRAINT `fk_gameprofilelinks_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_gameprofilelinks_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `games`
  ADD CONSTRAINT `fk_games_editedby` FOREIGN KEY (`editedby`) REFERENCES `users` (`id`);
ALTER TABLE `games_history`
  ADD KEY IF NOT EXISTS `editedby` (`editedby`),
  ADD CONSTRAINT `fk_games_history_id` FOREIGN KEY (`id`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_games_history_editedby` FOREIGN KEY (`editedby`) REFERENCES `users` (`id`);
ALTER TABLE `gametags`
  ADD CONSTRAINT `fk_gametags_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_gametags_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `gamexrefs`
  ADD CONSTRAINT `fk_gamexrefs_fromid` FOREIGN KEY (`fromid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_gamexrefs_toid` FOREIGN KEY (`toid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_gamexrefs_reftype` FOREIGN KEY (`reftype`) REFERENCES `gamexreftypes` (`reftype`);
ALTER TABLE `ifids`
  ADD CONSTRAINT `fk_ifids_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`);
ALTER TABLE `logins`
  ADD CONSTRAINT `fk_logins_uid` FOREIGN KEY (`uid`) REFERENCES `users` (`id`);
ALTER TABLE `news`
  MODIFY `supersedes` bigint(20) unsigned DEFAULT NULL,
  MODIFY `original` bigint(20) unsigned DEFAULT NULL,
  ADD COLUMN `gameid` varchar(32) AS (IF(`source` = 'G', `sourceid`, NULL)) STORED,
  ADD COLUMN `compid` varchar(32) AS (IF(`source` = 'C', `sourceid`, NULL)) STORED,
  ADD COLUMN `clubid` varchar(32) AS (IF(`source` = 'U', `sourceid`, NULL)) STORED,
  ADD CONSTRAINT `news_source` CHECK (`source` IN ('G', 'C', 'U')),
  ADD CONSTRAINT `fk_news_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_news_supersedes` FOREIGN KEY (`supersedes`) REFERENCES `news` (`newsid`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_news_original` FOREIGN KEY (`original`) REFERENCES `news` (`newsid`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_news_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_news_compid` FOREIGN KEY (`compid`) REFERENCES `competitions` (`compid`),
  ADD CONSTRAINT `fk_news_clubid` FOREIGN KEY (`clubid`) REFERENCES `clubs` (`clubid`);
ALTER TABLE `osprivs`
  ADD CONSTRAINT `fk_osprivs_osid` FOREIGN KEY (`osid`) REFERENCES `operatingsystems` (`id`),
  ADD CONSTRAINT `fk_osprivs_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `osversions`
  ADD CONSTRAINT `fk_osversions_osid` FOREIGN KEY (`osid`) REFERENCES `operatingsystems` (`id`);
ALTER TABLE `persistentsessions`
  ADD CONSTRAINT `fk_persistentsessions_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `playedgames`
  ADD CONSTRAINT `fk_playedgames_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_playedgames_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `playertimes`
  ADD CONSTRAINT `fk_playertimes_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_playertimes_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `pollcomments`
  ADD CONSTRAINT `fk_pollcomments_pollid` FOREIGN KEY (`pollid`) REFERENCES `polls` (`pollid`),
  ADD CONSTRAINT `fk_pollcomments_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`);
ALTER TABLE `polls`
  ADD CONSTRAINT `fk_polls_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `pollvotes`
  ADD CONSTRAINT `fk_pollvotes_pollid` FOREIGN KEY (`pollid`) REFERENCES `polls` (`pollid`),
  ADD CONSTRAINT `fk_pollvotes_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_pollvotes_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `reclistitems`
  ADD CONSTRAINT `fk_reclistitems_listid` FOREIGN KEY (`listid`) REFERENCES `reclists` (`id`),
  ADD CONSTRAINT `fk_reclistitems_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`);
ALTER TABLE `reclists`
  ADD CONSTRAINT `fk_reclists_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `reviewflags`
  MODIFY `reviewid` bigint(20) unsigned NOT NULL,
  ADD CONSTRAINT `fk_reviewflags_reviewid` FOREIGN KEY (`reviewid`) REFERENCES `reviews` (`id`),
  ADD CONSTRAINT `fk_reviewflags_flagger` FOREIGN KEY (`flagger`) REFERENCES `users` (`id`);
ALTER TABLE `reviews`
  ADD CONSTRAINT `fk_reviews_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_reviews_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_reviews_special` FOREIGN KEY (`special`) REFERENCES `specialreviewers` (`id`);
ALTER TABLE `reviewtags`
  ADD CONSTRAINT `fk_reviewtags_reviewid` FOREIGN KEY (`reviewid`) REFERENCES `reviews` (`id`);
ALTER TABLE `reviewvotes`
  MODIFY `reviewid` bigint(20) unsigned NOT NULL DEFAULT 0,
  ADD CONSTRAINT `fk_reviewvotes_reviewid` FOREIGN KEY (`reviewid`) REFERENCES `reviews` (`id`),
  ADD CONSTRAINT `fk_reviewvotes_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `stylepics`
  ADD CONSTRAINT `fk_stylepics_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `stylesheets`
  ADD CONSTRAINT `fk_stylesheets_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `throttle`
  ADD CONSTRAINT `fk_throttle_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `ucomments`
  ADD COLUMN `reviewid` bigint(20) unsigned AS (IF(`source` = 'R', `sourceid`, NULL)) STORED,
  ADD COLUMN `listid` varchar(32) AS (IF(`source` = 'L', `sourceid`, NULL)) STORED,
  ADD COLUMN `pollid` varchar(32) AS (IF(`source` = 'P', `sourceid`, NULL)) STORED,
  ADD COLUMN `profileid` varchar(32) AS (IF(`source` = 'U', `sourceid`, NULL)) STORED,
  ADD CONSTRAINT `ucomments_source` CHECK (`source` IN ('R', 'L', 'P', 'U')),
  ADD CONSTRAINT `fk_ucomments_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_ucomments_private` FOREIGN KEY (`private`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_ucomments_parent` FOREIGN KEY (`parent`) REFERENCES `ucomments` (`commentid`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ucomments_reviewid` FOREIGN KEY (`reviewid`) REFERENCES `reviews` (`id`),
  ADD CONSTRAINT `fk_ucomments_listid` FOREIGN KEY (`listid`) REFERENCES `reclists` (`id`),
  ADD CONSTRAINT `fk_ucomments_pollid` FOREIGN KEY (`pollid`) REFERENCES `polls` (`pollid`),
  ADD CONSTRAINT `fk_ucomments_profileid` FOREIGN KEY (`profileid`) REFERENCES `users` (`id`);
ALTER TABLE `unwishlists`
  ADD CONSTRAINT `fk_unwishlists_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_unwishlists_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);
ALTER TABLE `userfilters`
  ADD CONSTRAINT `fk_userfilters_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_userfilters_targetuserid` FOREIGN KEY (`targetuserid`) REFERENCES `users` (`id`);
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_defaultos` FOREIGN KEY (`defaultos`) REFERENCES `operatingsystems` (`id`),
  ADD CONSTRAINT `fk_users_defaultosvsn` FOREIGN KEY (`defaultosvsn`) REFERENCES `osversions` (`vsnid`),
  ADD CONSTRAINT `fk_users_stylesheetid` FOREIGN KEY (`stylesheetid`) REFERENCES `stylesheets` (`stylesheetid`);
ALTER TABLE `wishlists`
  ADD CONSTRAINT `fk_wishlists_gameid` FOREIGN KEY (`gameid`) REFERENCES `games` (`id`),
  ADD CONSTRAINT `fk_wishlists_userid` FOREIGN KEY (`userid`) REFERENCES `users` (`id`);

-- migrate:down
ALTER TABLE `audit`
  DROP FOREIGN KEY `fk_audit_userid`;
ALTER TABLE `clubmembers`
  DROP FOREIGN KEY `fk_clubmembers_clubid`,
  DROP FOREIGN KEY `fk_clubmembers_userid`;
ALTER TABLE `compdivs`
  DROP FOREIGN KEY `fk_compdivs_compid`;
ALTER TABLE `compgames`
  DROP FOREIGN KEY `fk_compgames_compid`,
  DROP FOREIGN KEY `fk_compgames_divid`,
  DROP FOREIGN KEY `fk_compgames_gameid`;
ALTER TABLE `competitions`
  DROP FOREIGN KEY `fk_competitions_editedby`;
ALTER TABLE `compprofilelinks`
  DROP FOREIGN KEY `fk_compprofilelinks_compid`,
  DROP FOREIGN KEY `fk_compprofilelinks_userid`;
ALTER TABLE `comps_history`
  DROP FOREIGN KEY `fk_comps_history_compid`,
  DROP FOREIGN KEY `fk_comps_history_editedby`;
ALTER TABLE `crossrecs`
  DROP FOREIGN KEY `fk_crossrecs_fromgame`,
  DROP FOREIGN KEY `fk_crossrecs_togame`,
  DROP FOREIGN KEY `fk_crossrecs_userid`;
ALTER TABLE `extreviews`
  DROP FOREIGN KEY `fk_extreviews_gameid`,
  DROP FOREIGN KEY `fk_extreviews_reviewid`;
ALTER TABLE `formatprivs`
  DROP FOREIGN KEY `fk_formatprivs_fmtid`,
  DROP FOREIGN KEY `fk_formatprivs_userid`;
ALTER TABLE `gamefwds`
  DROP FOREIGN KEY `fk_gamefwds_fwdgameid`;
ALTER TABLE `gamelinks`
  DROP FOREIGN KEY `fk_gamelinks_gameid`,
  DROP FOREIGN KEY `fk_gamelinks_fmtid`,
  DROP FOREIGN KEY `fk_gamelinks_compression`,
  DROP FOREIGN KEY `fk_gamelinks_osid`,
  DROP FOREIGN KEY `fk_gamelinks_osvsn`;
ALTER TABLE `gameprofilelinks`
  DROP FOREIGN KEY `fk_gameprofilelinks_gameid`,
  DROP FOREIGN KEY `fk_gameprofilelinks_userid`;
ALTER TABLE `games`
  DROP FOREIGN KEY `fk_games_editedby`;
ALTER TABLE `games_history`
  DROP FOREIGN KEY `fk_games_history_id`,
  DROP FOREIGN KEY `fk_games_history_editedby`;
ALTER TABLE `gametags`
  DROP FOREIGN KEY `fk_gametags_gameid`,
  DROP FOREIGN KEY `fk_gametags_userid`;
ALTER TABLE `gamexrefs`
  DROP FOREIGN KEY `fk_gamexrefs_fromid`,
  DROP FOREIGN KEY `fk_gamexrefs_toid`,
  DROP FOREIGN KEY `fk_gamexrefs_reftype`;
ALTER TABLE `ifids`
  DROP FOREIGN KEY `fk_ifids_gameid`;
ALTER TABLE `logins`
  DROP FOREIGN KEY `fk_logins_uid`;
ALTER TABLE `news`
  DROP FOREIGN KEY `fk_news_userid`,
  DROP FOREIGN KEY `fk_news_supersedes`,
  DROP FOREIGN KEY `fk_news_original`,
  DROP FOREIGN KEY `fk_news_gameid`,
  DROP FOREIGN KEY `fk_news_compid`,
  DROP FOREIGN KEY `fk_news_clubid`;
ALTER TABLE `osprivs`
  DROP FOREIGN KEY `fk_osprivs_osid`,
  DROP FOREIGN KEY `fk_osprivs_userid`;
ALTER TABLE `osversions`
  DROP FOREIGN KEY `fk_osversions_osid`;
ALTER TABLE `persistentsessions`
  DROP FOREIGN KEY `fk_persistentsessions_userid`;
ALTER TABLE `playedgames`
  DROP FOREIGN KEY `fk_playedgames_gameid`,
  DROP FOREIGN KEY `fk_playedgames_userid`;
ALTER TABLE `playertimes`
  DROP FOREIGN KEY `fk_playertimes_gameid`,
  DROP FOREIGN KEY `fk_playertimes_userid`;
ALTER TABLE `pollcomments`
  DROP FOREIGN KEY `fk_pollcomments_pollid`,
  DROP FOREIGN KEY `fk_pollcomments_gameid`;
ALTER TABLE `polls`
  DROP FOREIGN KEY `fk_polls_userid`;
ALTER TABLE `pollvotes`
  DROP FOREIGN KEY `fk_pollvotes_pollid`,
  DROP FOREIGN KEY `fk_pollvotes_gameid`,
  DROP FOREIGN KEY `fk_pollvotes_userid`;
ALTER TABLE `reclistitems`
  DROP FOREIGN KEY `fk_reclistitems_listid`,
  DROP FOREIGN KEY `fk_reclistitems_gameid`;
ALTER TABLE `reclists`
  DROP FOREIGN KEY `fk_reclists_userid`;
ALTER TABLE `reviewflags`
  DROP FOREIGN KEY `fk_reviewflags_reviewid`,
  DROP FOREIGN KEY `fk_reviewflags_flagger`;
ALTER TABLE `reviews`
  DROP FOREIGN KEY `fk_reviews_gameid`,
  DROP FOREIGN KEY `fk_reviews_userid`,
  DROP FOREIGN KEY `fk_reviews_special`;
ALTER TABLE `reviewtags`
  DROP FOREIGN KEY `fk_reviewtags_reviewid`;
ALTER TABLE `reviewvotes`
  DROP FOREIGN KEY `fk_reviewvotes_reviewid`,
  DROP FOREIGN KEY `fk_reviewvotes_userid`;
ALTER TABLE `stylepics`
  DROP FOREIGN KEY `fk_stylepics_userid`;
ALTER TABLE `stylesheets`
  DROP FOREIGN KEY `fk_stylesheets_userid`;
ALTER TABLE `throttle`
  DROP FOREIGN KEY `fk_throttle_userid`;
ALTER TABLE `ucomments`
  DROP FOREIGN KEY `fk_ucomments_userid`,
  DROP FOREIGN KEY `fk_ucomments_private`,
  DROP FOREIGN KEY `fk_ucomments_parent`,
  DROP FOREIGN KEY `fk_ucomments_reviewid`,
  DROP FOREIGN KEY `fk_ucomments_listid`,
  DROP FOREIGN KEY `fk_ucomments_pollid`,
  DROP FOREIGN KEY `fk_ucomments_profileid`;
ALTER TABLE `unwishlists`
  DROP FOREIGN KEY `fk_unwishlists_gameid`,
  DROP FOREIGN KEY `fk_unwishlists_userid`;
ALTER TABLE `userfilters`
  DROP FOREIGN KEY `fk_userfilters_userid`,
  DROP FOREIGN KEY `fk_userfilters_targetuserid`;
ALTER TABLE `users`
  DROP FOREIGN KEY `fk_users_defaultos`,
  DROP FOREIGN KEY `fk_users_defaultosvsn`,
  DROP FOREIGN KEY `fk_users_stylesheetid`;
ALTER TABLE `wishlists`
  DROP FOREIGN KEY `fk_wishlists_gameid`,
  DROP FOREIGN KEY `fk_wishlists_userid`;
ALTER TABLE `audit`
  DROP KEY IF EXISTS `fk_audit_userid`;
ALTER TABLE `clubmembers`
  DROP KEY IF EXISTS `fk_clubmembers_clubid`,
  DROP KEY IF EXISTS `fk_clubmembers_userid`;
ALTER TABLE `compdivs`
  DROP KEY IF EXISTS `fk_compdivs_compid`;
ALTER TABLE `compgames`
  DROP KEY IF EXISTS `fk_compgames_compid`,
  DROP KEY IF EXISTS `fk_compgames_divid`,
  DROP KEY IF EXISTS `fk_compgames_gameid`,
  MODIFY `divid` bigint(20) NOT NULL;
ALTER TABLE `competitions`
  DROP KEY IF EXISTS `fk_competitions_editedby`;
ALTER TABLE `compprofilelinks`
  DROP KEY IF EXISTS `fk_compprofilelinks_compid`,
  DROP KEY IF EXISTS `fk_compprofilelinks_userid`;
ALTER TABLE `comps_history`
  DROP KEY IF EXISTS `fk_comps_history_compid`,
  DROP KEY IF EXISTS `fk_comps_history_editedby`;
ALTER TABLE `crossrecs`
  DROP KEY IF EXISTS `fk_crossrecs_fromgame`,
  DROP KEY IF EXISTS `fk_crossrecs_togame`,
  DROP KEY IF EXISTS `fk_crossrecs_userid`;
ALTER TABLE `extreviews`
  DROP KEY IF EXISTS `fk_extreviews_gameid`,
  DROP KEY IF EXISTS `fk_extreviews_reviewid`;
ALTER TABLE `formatprivs`
  DROP KEY IF EXISTS `fk_formatprivs_fmtid`,
  DROP KEY IF EXISTS `fk_formatprivs_userid`;
ALTER TABLE `gamefwds`
  DROP KEY IF EXISTS `fk_gamefwds_fwdgameid`;
ALTER TABLE `gamelinks`
  DROP KEY IF EXISTS `fk_gamelinks_gameid`,
  DROP KEY IF EXISTS `fk_gamelinks_fmtid`,
  DROP KEY IF EXISTS `fk_gamelinks_compression`,
  DROP KEY IF EXISTS `fk_gamelinks_osid`,
  DROP KEY IF EXISTS `fk_gamelinks_osvsn`;
ALTER TABLE `gameprofilelinks`
  DROP KEY IF EXISTS `fk_gameprofilelinks_gameid`,
  DROP KEY IF EXISTS `fk_gameprofilelinks_userid`;
ALTER TABLE `games`
  DROP KEY IF EXISTS `fk_games_editedby`;
ALTER TABLE `games_history`
  DROP KEY IF EXISTS `fk_games_history_id`,
  DROP KEY IF EXISTS `fk_games_history_editedby`;
ALTER TABLE `gametags`
  DROP KEY IF EXISTS `fk_gametags_gameid`,
  DROP KEY IF EXISTS `fk_gametags_userid`;
ALTER TABLE `gamexrefs`
  DROP KEY IF EXISTS `fk_gamexrefs_fromid`,
  DROP KEY IF EXISTS `fk_gamexrefs_toid`,
  DROP KEY IF EXISTS `fk_gamexrefs_reftype`;
ALTER TABLE `ifids`
  DROP KEY IF EXISTS `fk_ifids_gameid`;
ALTER TABLE `logins`
  DROP KEY IF EXISTS `fk_logins_uid`;
ALTER TABLE `news`
  DROP KEY IF EXISTS `fk_news_userid`,
  DROP KEY IF EXISTS `fk_news_supersedes`,
  DROP KEY IF EXISTS `fk_news_original`,
  DROP KEY IF EXISTS `fk_news_gameid`,
  DROP KEY IF EXISTS `fk_news_compid`,
  DROP KEY IF EXISTS `fk_news_clubid`,
  DROP CONSTRAINT `news_source`,
  DROP COLUMN `gameid`,
  DROP COLUMN `compid`,
  DROP COLUMN `clubid`,
  MODIFY `supersedes` bigint(20) DEFAULT NULL,
  MODIFY `original` bigint(20) DEFAULT NULL;
ALTER TABLE `osprivs`
  DROP KEY IF EXISTS `fk_osprivs_osid`,
  DROP KEY IF EXISTS `fk_osprivs_userid`;
ALTER TABLE `osversions`
  DROP KEY IF EXISTS `fk_osversions_osid`;
ALTER TABLE `persistentsessions`
  DROP KEY IF EXISTS `fk_persistentsessions_userid`;
ALTER TABLE `playedgames`
  DROP KEY IF EXISTS `fk_playedgames_gameid`,
  DROP KEY IF EXISTS `fk_playedgames_userid`;
ALTER TABLE `playertimes`
  DROP KEY IF EXISTS `fk_playertimes_gameid`,
  DROP KEY IF EXISTS `fk_playertimes_userid`;
ALTER TABLE `pollcomments`
  DROP KEY IF EXISTS `fk_pollcomments_pollid`,
  DROP KEY IF EXISTS `fk_pollcomments_gameid`;
ALTER TABLE `polls`
  DROP KEY IF EXISTS `fk_polls_userid`;
ALTER TABLE `pollvotes`
  DROP KEY IF EXISTS `fk_pollvotes_pollid`,
  DROP KEY IF EXISTS `fk_pollvotes_gameid`,
  DROP KEY IF EXISTS `fk_pollvotes_userid`;
ALTER TABLE `reclistitems`
  DROP KEY IF EXISTS `fk_reclistitems_listid`,
  DROP KEY IF EXISTS `fk_reclistitems_gameid`;
ALTER TABLE `reclists`
  DROP KEY IF EXISTS `fk_reclists_userid`;
ALTER TABLE `reviewflags`
  DROP KEY IF EXISTS `fk_reviewflags_reviewid`,
  DROP KEY IF EXISTS `fk_reviewflags_flagger`,
  MODIFY `reviewid` bigint(20) NOT NULL;
ALTER TABLE `reviews`
  DROP KEY IF EXISTS `fk_reviews_gameid`,
  DROP KEY IF EXISTS `fk_reviews_userid`,
  DROP KEY IF EXISTS `fk_reviews_special`;
ALTER TABLE `reviewtags`
  DROP KEY IF EXISTS `fk_reviewtags_reviewid`;
ALTER TABLE `reviewvotes`
  DROP KEY IF EXISTS `fk_reviewvotes_reviewid`,
  DROP KEY IF EXISTS `fk_reviewvotes_userid`,
  MODIFY `reviewid` bigint(20) NOT NULL DEFAULT 0;
ALTER TABLE `stylepics`
  DROP KEY IF EXISTS `fk_stylepics_userid`;
ALTER TABLE `stylesheets`
  DROP KEY IF EXISTS `fk_stylesheets_userid`;
ALTER TABLE `throttle`
  DROP KEY IF EXISTS `fk_throttle_userid`;
ALTER TABLE `ucomments`
  DROP KEY IF EXISTS `fk_ucomments_userid`,
  DROP KEY IF EXISTS `fk_ucomments_private`,
  DROP KEY IF EXISTS `fk_ucomments_parent`,
  DROP KEY IF EXISTS `fk_ucomments_reviewid`,
  DROP KEY IF EXISTS `fk_ucomments_listid`,
  DROP KEY IF EXISTS `fk_ucomments_pollid`,
  DROP KEY IF EXISTS `fk_ucomments_profileid`,
  DROP CONSTRAINT `ucomments_source`,
  DROP COLUMN `reviewid`,
  DROP COLUMN `listid`,
  DROP COLUMN `pollid`,
  DROP COLUMN `profileid`;
ALTER TABLE `unwishlists`
  DROP KEY IF EXISTS `fk_unwishlists_gameid`,
  DROP KEY IF EXISTS `fk_unwishlists_userid`;
ALTER TABLE `userfilters`
  DROP KEY IF EXISTS `fk_userfilters_userid`,
  DROP KEY IF EXISTS `fk_userfilters_targetuserid`;
ALTER TABLE `users`
  DROP KEY IF EXISTS `fk_users_defaultos`,
  DROP KEY IF EXISTS `fk_users_defaultosvsn`,
  DROP KEY IF EXISTS `fk_users_stylesheetid`;
ALTER TABLE `wishlists`
  DROP KEY IF EXISTS `fk_wishlists_gameid`,
  DROP KEY IF EXISTS `fk_wishlists_userid`;
ALTER TABLE `specialreviewers` MODIFY `id` int(11) NOT NULL DEFAULT 0;
