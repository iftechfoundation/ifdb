-- migrate:up transaction:false
CREATE OR REPLACE PROCEDURE refresh_gameRatingsSandbox0_mv (
    IN new_gameid varchar(32)
)
BEGIN
SET @gameid = NULL;
select *
from gameRatingsSandbox0
where gameid = new_gameid into @gameid,
    @rated1,
    @rated2,
    @rated3,
    @rated4,
    @rated5,
    @numRatingsInAvg,
    @numRatingsTotal,
    @numMemberReviews,
    @lastReviewDate,
    @avgRating,
    @stdDevRating,
    @starsort;
if @gameid is null then
    delete from gameRatingsSandbox0_mv where gameid = new_gameid;
else
insert into gameRatingsSandbox0_mv
values (
        @gameid,
        @rated1,
        @rated2,
        @rated3,
        @rated4,
        @rated5,
        @numRatingsInAvg,
        @numRatingsTotal,
        @numMemberReviews,
        @lastReviewDate,
        @avgRating,
        @stdDevRating,
        @starsort,
        now()
    ) on duplicate key
update gameid = @gameid,
    rated1 = @rated1,
    rated2 = @rated2,
    rated3 = @rated3,
    rated4 = @rated4,
    rated5 = @rated5,
    numRatingsInAvg = @numRatingsInAvg,
    numRatingsTotal = @numRatingsTotal,
    numMemberReviews = @numMemberReviews,
    lastReviewDate = @lastReviewDate,
    avgRating = @avgRating,
    stdDevRating = @stdDevRating,
    starsort = @starsort,
    updated = now();
END IF;
END;

CREATE OR REPLACE PROCEDURE refresh_gametimes_mv (
    IN new_gameid varchar(32)
)
BEGIN
SET @gameid = NULL;
select *
from gametimes
where gameid = new_gameid
into @gameid,
    @rounded_median_time_in_minutes;
if @gameid is null then
    delete from gametimes_mv where gameid = new_gameid;
else
insert into gametimes_mv
values (
        @gameid,
        @rounded_median_time_in_minutes
    ) on duplicate key
update gameid = @gameid,
    rounded_median_time_in_minutes = @rounded_median_time_in_minutes;
END IF;
END;

-- migrate:down transaction:false
CREATE OR REPLACE PROCEDURE refresh_gameRatingsSandbox0_mv (
    IN new_gameid varchar(32)
)
BEGIN
select *
from gameRatingsSandbox0
where gameid = new_gameid into @gameid,
    @rated1,
    @rated2,
    @rated3,
    @rated4,
    @rated5,
    @numRatingsInAvg,
    @numRatingsTotal,
    @numMemberReviews,
    @lastReviewDate,
    @avgRating,
    @stdDevRating,
    @starsort;
if @gameid is null then
    delete from gameRatingsSandbox0_mv where gameid = new_gameid;
else
insert into gameRatingsSandbox0_mv
values (
        @gameid,
        @rated1,
        @rated2,
        @rated3,
        @rated4,
        @rated5,
        @numRatingsInAvg,
        @numRatingsTotal,
        @numMemberReviews,
        @lastReviewDate,
        @avgRating,
        @stdDevRating,
        @starsort,
        now()
    ) on duplicate key
update gameid = @gameid,
    rated1 = @rated1,
    rated2 = @rated2,
    rated3 = @rated3,
    rated4 = @rated4,
    rated5 = @rated5,
    numRatingsInAvg = @numRatingsInAvg,
    numRatingsTotal = @numRatingsTotal,
    numMemberReviews = @numMemberReviews,
    lastReviewDate = @lastReviewDate,
    avgRating = @avgRating,
    stdDevRating = @stdDevRating,
    starsort = @starsort,
    updated = now();
END IF;
END;

CREATE OR REPLACE PROCEDURE refresh_gametimes_mv (
    IN new_gameid varchar(32)
)
BEGIN
select *
from gametimes
where gameid = new_gameid
into @gameid,
    @rounded_median_time_in_minutes;
if @gameid is null then
    delete from gametimes_mv where gameid = new_gameid;
else
insert into gametimes_mv
values (
        @gameid,
        @rounded_median_time_in_minutes
    ) on duplicate key
update gameid = @gameid,
    rounded_median_time_in_minutes = @rounded_median_time_in_minutes;
END IF;
END;
