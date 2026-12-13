<?php

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

require_once 'util.php';

final class FixDescTest extends TestCase
{
    public static function descriptions(): array
    {
        return [
            # Do nothing
            ["hello world", "hello world"],
            ["hello <I>world</I>", "hello <I>world</I>"],
            ["hello <I>world</I> <I>bla</i> bla", "hello <I>world</I> <I>bla</i> bla"],
            ["hello <b><I>world</I></b> <I>bla</i> bla", "hello <b><I>world</I></b> <I>bla</i> bla"],
            ["hello <b><I><u>world</u></I></b> <I>bla</i> bla", "hello <b><I><u>world</u></I></b> <I>bla</i> bla"],
            ["hello <p>world</p>", "hello <p>world</p>"],

            # Add tags at the end
            ["hello <I>world bla bla", "hello <I>world bla bla</i>"],
            ["hello <I><b>world</b> bla bla", "hello <I><b>world</b> bla bla</i>"],
            ["hello <I><u><b>world</b> bla bla", "hello <I><u><b>world</b> bla bla</u></i>"],

            # Tags in the wrong order -- this is just documenting the current behavior. I don't know if it's desired.
            # It's probably not this function's job to fix bad HTML
            ["hello <I><B>world</I></B>", "hello <I><B>world</b></I></B>"],

            # Unknown tag
            ["hello <unknown><I>world</I>", "hello &lt;unknown&gt;<I>world</I>"],

            # Removed spoiler tag (in regular mode)
            ["hello <spoiler>secret</spoiler> <I>world</I>", "hello  <I>world</I>"],

            # Replaced spoiler tag (in RSS mode)
            ["hello <spoiler>secret</spoiler> <I>world</I>", "hello [spoilers] <I>world</I>", FixDescRSS],

            # Stray spoiler close tags are dropped
            ["<p>a</spoiler> b</p>", "<p>a b</p>", FixDescSpoiler],
            ["<b></spoiler            >xyz</b>", "<b>xyz</b>", FixDescSpoiler],
            ["a </spoiler>b", "a b"],
            ["a </spoiler>b", "a b", FixDescRSS],

            # Strip newlines
            ["\nhello world\n", "hello world"],
            ["\r\nhello world\r\n", "hello world"],

            # Attributes are dropped from allowed tags
            ["<b onmouseover=\"alert(1)\">x</b>", "<b>x</b>"],
            ["<I ONCLICK='alert(1)'>x</I>", "<i>x</I>"],
            ["<p style=\"position:fixed\">x</p>", "<p>x</p>"],
            ["<p class=x id=y>x", "<p>x</p>"],
            ["<b onclick=alert(1)/>x", "<b/>x"],
            ["<br onclick=alert(1)>x", "<br>x"],
            ["<hr style=\"display:none\">", "<hr></hr>"],
            ["<b>x</b onclick=alert(1)>", "<b>x</b>"],
            ["<b title=\"a>b\" onclick=alert(1)>x</b>", "<b>b&quot; onclick=alert(1)&gt;x</b>"],
            ["<code class=\"language-php\">x</code>", "<code>x</code>"],
            ["<ol start=\"3\"><li>x</ol>", "<ol start=\"3\"><li>x</ol>"],
            ["<ol start=\"3\" onclick=\"alert(1)\"><li>x</ol>", "<ol><li>x</ol>"],
            ["<ol start=\"javascript:alert(1)\"><li>x</ol>", "<ol><li>x</ol>"],
            ["<ol start=1000000><li>x</ol>", "<ol start=\"1000000\"><li>x</ol>"],
            ["<ol title=\"x start=7\"><li>x</ol>", "<ol><li>x</ol>"],
            ["<ul type=disc><li>x</ul>", "<ul><li>x</ul>"],
            ["<b\n>x</b>", "<b>x</b>"],
            ["<b/\0>x", "<b/>x"],
            ["<b >x</b >", "<b>x</b>"],
            ["<h1 class=\"x\">t</h1>", "<h1>t</h1>"],
            ["<h1 class=\"x\">t</h1>", "<h4>t</h4>", FixDescDemoteHeadings],
            ["<h1 class=\"aaaaaaaaaaaaaaaaaaaaaaaa\"><img src=x onerror=alert(1)>", "<h4>&lt;img src=x onerror=alert(1)&gt;</h4>", FixDescDemoteHeadings],
            ["<h2>a</h2><h3>b", "<h5>a</h5><h6>b</h6>", FixDescDemoteHeadings],
            ["<spoiler onclick=alert(1)>x</spoiler>y", "y"],

            # Tags with junk after the name aren't allowed
            ["<b/onclick=alert(1)>x", "&lt;b/onclick=alert(1)&gt;x"],
            ["<b\tonclick=alert(1)>x", "&lt;b onclick=alert(1)&gt;x"],
            ["<img src=x onerror=alert(1)>", "&lt;img src=x onerror=alert(1)&gt;"],
            ["<script>alert(1)</script>", "&lt;script&gt;alert(1)&lt;/script&gt;"],
            ["<svg onload=alert(1)>", "&lt;svg onload=alert(1)&gt;"],

            # Links
            ["<a href=\"https://ifdb.org/\">x</a>", "<a href=\"https://ifdb.org/\">x</a>"],
            ["<a href='http://ifdb.org/'>x</a>", "<a href='http://ifdb.org/'>x</a>"],
            ["<a game=\"abc123\">x</a>", "<a href=\"viewgame?id=abc123\">x</a>"],
            ["<a href=\"/help-formatting\">x</a>", "<a href=\"/help-formatting\">x</a>"],
            ["<a href='viewgame?id=abc123'>x</a>", "<a href='viewgame?id=abc123'>x</a>"],
            ["<a href=\"#top\">x</a>", "<a href=\"#top\">x</a>"],
            ["<a href=\"news\">x</a>", "<a href=\"news\">x</a>"],
            ["<a href=\"my%20file(1)/x\">x</a>", "<a href=\"my%20file(1)/x\">x</a>"],
            ["<a href=\"http://\">x</a>", "&lt;a href=&quot;http://&quot;&gt;x&lt;/a&gt;"],
            ["<a href=\"&#106;avascript:alert(1)\">x</a>", "&lt;a href=&quot;&amp;#106;avascript:alert(1)&quot;&gt;x&lt;/a&gt;"],
            ["<a href=\"java\tscript:alert(1)\">x</a>", "&lt;a href=&quot;java script:alert(1)&quot;&gt;x&lt;/a&gt;"],
            ["<a href=\"javascript:alert(1)\">x</a>", "&lt;a href=&quot;javascript:alert(1)&quot;&gt;x&lt;/a&gt;"],
            ["<a href=\" javascript:alert(1)\">x</a>", "&lt;a href=&quot; javascript:alert(1)&quot;&gt;x&lt;/a&gt;"],
            ["<a href=\"data:text/html,x\">x</a>", "&lt;a href=&quot;data:text/html,x&quot;&gt;x&lt;/a&gt;"],
            ["<a href=javascript:alert(1)>x</a>", "&lt;a href=javascript:alert(1)&gt;x&lt;/a&gt;"],
            ["<a href=\"https://ifdb.org/\" onclick=\"alert(1)\">x</a>", "&lt;a href=&quot;https://ifdb.org/&quot; onclick=&quot;alert(1)&quot;&gt;x&lt;/a&gt;"],
            ["<a href=\"https://ifdb.org/\" style=\"position:fixed\">x</a>", "&lt;a href=&quot;https://ifdb.org/&quot; style=&quot;position:fixed&quot;&gt;x&lt;/a&gt;"],
            ["<a onclick=\"alert(1)\" href=\"https://ifdb.org/\">x</a>", "&lt;a onclick=&quot;alert(1)&quot; href=&quot;https://ifdb.org/&quot;&gt;x&lt;/a&gt;"],
            ["<a href=\"https://example.com/?a=1&b=2\">x</a>", "<a href=\"https://example.com/?a=1&b=2\" rel=\"ugc nofollow\">x</a>"],
            ["<A HREF='ftp://example.com/'>x</A>", "<A HREF='ftp://example.com/' rel=\"ugc nofollow\">x</A>"],
            ["<a href=\"//example.com/\">x</a>", "<a href=\"//example.com/\" rel=\"ugc nofollow\">x</a>"],
            ["<a href=\"https://ifdb.org.example.com/\">x</a>", "<a href=\"https://ifdb.org.example.com/\" rel=\"ugc nofollow\">x</a>"],
            ["<a href=\"https://ifdb.org@example.com/\">x</a>", "<a href=\"https://ifdb.org@example.com/\" rel=\"ugc nofollow\">x</a>"],
            ["<a href=\"https://www.ifarchive.org/x\">x</a>", "<a href=\"https://www.ifarchive.org/x\">x</a>"],
            ["<a href=\"https://example.com@ifdb.org:x@example.com/\">x</a>", "<a href=\"https://example.com@ifdb.org:x@example.com/\" rel=\"ugc nofollow\">x</a>"],
            ["<a href=\"/&#47example.com/\">x</a>", "<a href=\"/&#47example.com/\" rel=\"ugc nofollow\">x</a>"],
            ["<a href=\"https://example.com/\" />x", "<a href=\"https://example.com/\" rel=\"ugc nofollow\" />x"],
            ["<a href=\"https://ifdb.org\n.example.com/\">x</a>", "<a href=\"https://ifdb.org.example.com/\" rel=\"ugc nofollow\">x</a>"],

            # Line breaks
            ["a\nb", "a<br>b"],
            ["<p>a\nb", "<p>a\nb</p>"],
        ];
    }

    #[DataProvider('descriptions')]
    public function testFixDesc(string $input, string $expected, int $specials = 0): void
    {
        $this->assertSame($expected, fixDesc($input, $specials));
    }

    public function testUgcRelReadsHrefLikeBrowser(): void
    {
        $this->assertSame(" rel=\"ugc nofollow\"", ugcRel("https://example.com\".ifdb.org/"));
        $this->assertSame("", ugcRel("https:example.com/"));
        $this->assertSame(" rel=\"ugc nofollow\"", ugcRel("&#104ttps://example.com/"));
        $this->assertSame(" rel=\"ugc nofollow\"", ugcRel("https://example.com/\" x="));
        $this->assertSame("", ugcRel("news://NEWS.IFARCHIVE.ORG/x"));
        $this->assertSame("", ugcRel("https://intfiction.org/t/1"));
        $this->assertSame("", ugcRel("https://www.iplayif.com/?story=x"));
        $this->assertSame(" rel=\"ugc nofollow\"", ugcRel("https://notintfiction.org/"));
    }

    public function testSpoilerHoldingBlocksUsesDiv(): void
    {
        $this->assertStringContainsString('<span class="hiddenSpoiler"', fixDesc("<p>a <spoiler>b</spoiler></p>", FixDescSpoiler));
        $this->assertStringContainsString('<div class="hiddenSpoiler"', fixDesc("<p>a <spoiler>b</p><p>c</spoiler></p>", FixDescSpoiler));
        $this->assertStringContainsString('<div class="hiddenSpoiler"', fixDesc("<p>a <spoiler>b <br x/> c</spoiler></p>", FixDescSpoiler));
        $this->assertStringContainsString('hidden>b  c</span>', fixDesc("<p>a <spoiler>b </i> c</spoiler></p>", FixDescSpoiler));
    }

    public function testMarkdownInsideSpoiler(): void
    {
        $this->assertSame("<p><spoiler><em>a</em></spoiler></p>\n", markdownMultilineText("<spoiler>*a*</spoiler>"));
        $this->assertSame("<p><code>&lt;spoiler&gt;a&lt;/spoiler&gt;</code></p>\n", markdownMultilineText("`<spoiler>a</spoiler>`"));
        $this->assertSame("<ul>\n<li>\n<p>a</p>\n<spoiler>\n<p><em>b</em></p>\n</spoiler>\n</li>\n</ul>\n", markdownMultilineText("- a\n  <spoiler>\n  *b*\n  </spoiler>"));
        $this->assertSame("<blockquote>\n<spoiler>\n<p><em>b</em></p>\n</spoiler>\n</blockquote>\n", markdownMultilineText("> <spoiler>\n> *b*\n> </spoiler>"));
        $this->assertSame("<pre><code>&lt;spoiler&gt;\nb\n</code></pre>\n", markdownMultilineText("    <spoiler>\n    b"));
    }

    public function testMarkdownAfterIfictionBreak(): void
    {
        $this->assertSame("<p>a<br/><em>b</em></p>\n", markdownMultilineText("a\n<br/>\n*b*"));
        $this->assertSame("<p>a</p>\n<p><br/><em>b</em></p>\n", markdownMultilineText("a\n\n<br/>\n*b*"));
        $this->assertSame("<blockquote>\n<p>a<br/><em>b</em></p>\n</blockquote>\n", markdownMultilineText("> a\n> <br/>\n> *b*"));
        $this->assertSame("<pre><code>&lt;br/&gt;x\n</code></pre>\n", markdownMultilineText("~~~\n<br/>x\n~~~"));
        $this->assertSame("<p>a<br/><br>\nb</p>\n", markdownMultilineText("a<br/>\\\nb"));
    }

    public function testMarkdownImageSyntaxIsLiteral(): void
    {
        $this->assertSame("<p>![favicon](/favicons/favicon-32x32.png)</p>\n", markdownMultilineText("![favicon](/favicons/favicon-32x32.png)"));
    }

    public function testMarkdownImageAltTextIsLiteral(): void
    {
        $this->assertSame("<p>![*a*](/x.png)</p>\n", markdownMultilineText("![*a*](/x.png)"));
    }

    public function testMarkdownLine(): void
    {
        $this->assertSame("Title <em>a</em> b c", markdownLine("# Title\n\n*a*\nb  \n<H1>c</H1>"));
    }

    public function testFormatDesc(): void
    {
        $this->assertSame("*a*<br>b", formatDesc("*a*\nb", false));
        $this->assertSame("<p><em>a</em><br>\nb</p>", formatDesc("*a*\nb", true));
        $this->assertSame("<h4>a</h4>", formatDesc("# a", true));
        $this->assertSame("", formatDesc(null, true));
        $this->assertSame("<p><a href=\"https://example.com\" rel=\"ugc nofollow\">https://example.com</a></p>", formatDesc("https://example.com", true));
    }

    public function testFormatInlineDesc(): void
    {
        $this->assertSame("<em>a</em>", formatInlineDesc("*a*", true));
        $this->assertSame("<p>a</p>\n<p>b</p>", formatInlineDesc("a\n\nb", true));
        $this->assertSame("<p>a</p>", formatInlineDesc("<p>a</p>", false));
    }

    public function testSummarizeDesc(): void
    {
        $this->assertSame(["<em>a</em> b", 3, false], summarizeDesc("# *a*\n\nb", true, 10));
        $this->assertSame(["*a*", 3, false], summarizeDesc("*a*", false, 10));
        $this->assertSame(["", 0, false], summarizeDesc(null, true, 10));
    }
}
