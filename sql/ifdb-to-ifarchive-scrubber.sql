create database if not exists ifarchive;
drop database ifarchive;
create database ifarchive CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
use ifarchive;

source ifdb.sql

drop table audit;
drop table formatprivs;
drop table game_deletion_rows;
drop table game_deletions;
drop table games2;
drop table logins;
drop table nonces;
drop table osprivs;
drop table persistentsessions;
drop table privileges;
drop table reviews2;
drop table reviewflags;
drop table userfilters;
drop table stylepics;
drop table throttle;

update users
  set picture = concat('https://ifdb.org/showuser?pic&id=', id)
  where picture is not null;

update users
  set profile = null
  where profilestatus = 'R';

update users
  set publicemail = null
  where (emailflags & 1) != 0;

update users set game_filter = '';

/* drop the sandbox views */
drop view gameRatingsSandbox0;
drop view gameRatingsSandbox01;

drop table gameRatingsSandbox0_mv;
drop trigger reviews_insert;
drop trigger reviews_update;
drop trigger reviews_delete;

/* delete troll reviews and comments */
delete from ucomments
  where userid in (select id from users where sandbox = 1)
  or source = 'U' and sourceid in (select id from users where sandbox = 1)
  or source = 'R' and sourceid in (select id from reviews where userid in (select id from users where sandbox = 1))
  or source = 'L' and sourceid in (select id from reclists where userid in (select id from users where sandbox = 1))
  or source = 'P' and sourceid in (select pollid from polls where userid in (select id from users where sandbox = 1))
;
delete from reviewtags
  where reviewid in (select id from reviews where userid in (select id from users where sandbox = 1));
delete from reviewvotes
  where reviewid in (select id from reviews where userid in (select id from users where sandbox = 1));
delete from reviews where userid in (select id from users where sandbox = 1);

delete from reviewvotes where userid in (select id from users where sandbox = 1);
delete from crossrecs where userid in (select id from users where sandbox = 1);
delete from wishlists where userid in (select id from users where sandbox = 1);
delete from playedgames where userid in (select id from users where sandbox = 1);
delete from unwishlists where userid in (select id from users where sandbox = 1);
delete from news where userid in (select id from users where sandbox = 1);
update users set stylesheetid = null
  where stylesheetid in (select stylesheetid from stylesheets where userid in (select id from users where sandbox = 1));
delete from stylesheets where userid in (select id from users where sandbox = 1);

delete from reclistitems
  where listid in (select id from reclists where userid in (select id from users where sandbox = 1));
delete from reclists where userid in (select id from users where sandbox = 1);

delete from pollvotes
  where pollid in (select pollid from polls where userid in (select id from users where sandbox = 1));
delete from pollcomments
  where pollid in (select pollid from polls where userid in (select id from users where sandbox = 1));
delete from polls where userid in (select id from users where sandbox = 1);

delete from pollvotes where userid in (select id from users where sandbox = 1);

delete from ucomments
  where source = 'R' and sourceid in (select id from reviews where now() < embargodate);
delete from reviewtags
  where reviewid in (select id from reviews where now() < embargodate);
delete from reviewvotes
  where reviewid in (select id from reviews where now() < embargodate);
delete from reviews
  where now() < embargodate;

update games
  set coverart = concat('https://ifdb.org/coverart&id=', id)
  where coverart is not null;

delete from playedgames
  where (select locate('P', publiclists) from users
         where users.id = playedgames.userid) = 0;

delete from unwishlists
  where (select locate('U', publiclists) from users
         where users.id = unwishlists.userid) = 0;

delete from wishlists
  where (select locate('W', publiclists) from users
         where users.id = wishlists.userid) = 0;

alter table users
  drop column publiclists;

delete from ucomments
  where private is not null;

alter table ucomments
  drop foreign key fk_ucomments_private;
alter table ucomments
  drop column private;

alter table reviewvotes
  drop foreign key fk_reviewvotes_userid;
alter table reviewvotes
  drop column userid;

/* drop table userscoreitems; */
/* drop table userscores; */
/* drop table visreviews; */

drop view gamelinkstats;
drop view gameratings;
drop view gameRatings;
drop view userScores;
drop view userscoreitems;
drop view visreviews;

drop table userScores_mv;

drop view gametimes;
drop table gametimes_mv;
drop trigger playertime_insert;
drop trigger playertime_update;
drop trigger playertime_delete;

-- delete users with acctstatus D (pending activation) R (pending review) B (banned)
create temporary table scrubbedusers (primary key (id))
  select id from users where acctstatus != 'A';

delete from ucomments
  where userid in (select id from scrubbedusers)
  or source = 'U' and sourceid in (select id from scrubbedusers)
  or source = 'R' and sourceid in (select id from reviews where userid in (select id from scrubbedusers))
  or source = 'L' and sourceid in (select id from reclists where userid in (select id from scrubbedusers))
  or source = 'P' and sourceid in (select pollid from polls where userid in (select id from scrubbedusers));
delete from reviewtags
  where reviewid in (select id from reviews where userid in (select id from scrubbedusers));
delete from reviewvotes
  where reviewid in (select id from reviews where userid in (select id from scrubbedusers));
delete from reviews where userid in (select id from scrubbedusers);
delete from reclistitems
  where listid in (select id from reclists where userid in (select id from scrubbedusers));
delete from reclists where userid in (select id from scrubbedusers);
delete from pollvotes
  where pollid in (select pollid from polls where userid in (select id from scrubbedusers));
delete from pollcomments
  where pollid in (select pollid from polls where userid in (select id from scrubbedusers));
delete from polls where userid in (select id from scrubbedusers);
update users set stylesheetid = null
  where stylesheetid in (select stylesheetid from stylesheets where userid in (select id from scrubbedusers));
delete from stylesheets where userid in (select id from scrubbedusers);
delete from pollvotes where userid in (select id from scrubbedusers);
delete from crossrecs where userid in (select id from scrubbedusers);
delete from wishlists where userid in (select id from scrubbedusers);
delete from playedgames where userid in (select id from scrubbedusers);
delete from unwishlists where userid in (select id from scrubbedusers);
delete from gametags where userid in (select id from scrubbedusers);
delete from playertimes where userid in (select id from scrubbedusers);
delete from gameprofilelinks where userid in (select id from scrubbedusers);
delete from compprofilelinks where userid in (select id from scrubbedusers);
delete from clubmembers where userid in (select id from scrubbedusers);
delete from news where userid in (select id from scrubbedusers);
update games set editedby = null where editedby in (select id from scrubbedusers);
update games_history set editedby = null where editedby in (select id from scrubbedusers);
update competitions set editedby = null where editedby in (select id from scrubbedusers);
update comps_history set editedby = null where editedby in (select id from scrubbedusers);

delete from users where id in (select id from scrubbedusers);
drop temporary table scrubbedusers;

alter table users
  drop foreign key fk_users_defaultos,
  drop foreign key fk_users_defaultosvsn,
  drop foreign key fk_users_stylesheetid;

alter table users
  drop column email,
  drop column emailflags,
  drop column profilestatus,
  drop column password,
  drop column pswsalt,
  drop column activationcode,
  drop column if exists resetexpires,
  drop column acctstatus,
  drop column privileges,
  drop column defaultos,
  drop column defaultosvsn,
  drop column noexedownloads,
  drop column stylesheetid,
  drop column offsite_display,
  drop column accessibility,
  drop column caughtupdate,
  drop column remarks,
  drop column tosversion,
  drop column lastlogin,
  drop column sandbox
;
-- we delete users last so we can delete any sandboxed content before deleting the user
