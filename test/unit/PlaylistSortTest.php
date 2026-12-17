<?php

use PHPUnit\Framework\TestCase;

// The playlist page can't be run here (it needs a database and has side
// effects), so these tests check its source: the average-rating sorts order
// by the ratings view's starsort, the same measure search and browse use,
// the page joins that view, and the view and its helper exist where the
// page expects them.
final class PlaylistSortTest extends TestCase
{
    private static function root(): string
    {
        return dirname(__DIR__, 2);
    }

    private static function read(string $rel): string
    {
        $src = file_get_contents(self::root() . '/' . $rel);
        self::assertNotFalse($src, "could not read $rel");
        return $src;
    }

    public function testAverageRatingSortUsesStarsort(): void
    {
        $src = self::read('www/playlist');

        $this->assertSame(1,
            preg_match("/'hi' => \['gr\.starsort desc'/", $src),
            "playlist sorts Highest Average Rating by raw avg, not starsort");
        $this->assertSame(1,
            preg_match("/'lo' => \['gr\.starsort'/", $src),
            "playlist sorts Lowest Average Rating by raw avg, not starsort");
    }

    public function testPageJoinsRatingsViewOnGameId(): void
    {
        $src = self::read('www/playlist');

        $this->assertSame(1,
            preg_match('/left outer join " \. getGameRatingsView\(\$db\) \. " as gr\s+on gr\.gameid = games\.id/', $src),
            "playlist does not left-join the ratings view as gr on gr.gameid = games.id");
    }

    public function testPageIncludesRatingsViewHelper(): void
    {
        $src = self::read('www/playlist');
        $this->assertSame(1,
            preg_match('/include(_once)?\s+"util\.php"/', $src),
            "playlist does not include util.php");

        $util = self::read('www/util.php');
        $this->assertSame(1,
            preg_match('/function getGameRatingsView\(\$db\)/', $util),
            "getGameRatingsView is not defined in util.php");
    }

    public function testRatingsViewTableHasStarsort(): void
    {
        $sql = self::read('sql/unscrub-ifarchive.sql');

        $this->assertSame(1,
            preg_match('/create table gameRatingsSandbox0_mv \(.*?`gameid`[^\n]*\n.*?`starsort` double/is', $sql),
            "gameRatingsSandbox0_mv does not define gameid and starsort");
    }

    public function testPlaylistPageHasValidSyntax(): void
    {
        $out = [];
        $code = 0;
        exec(escapeshellarg(PHP_BINARY) . ' -l ' . escapeshellarg(self::root() . '/www/playlist') . ' 2>&1', $out, $code);
        $this->assertSame(0, $code, "php -l www/playlist failed: " . implode("\n", $out));
    }
}
