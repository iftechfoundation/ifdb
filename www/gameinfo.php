<?php


// -------------------------------------------------------------------------
// comparison callback for sorting an array of links by the display order
// element
//
function sortByDisplayOrder($a, $b)
{
    return $a['displayorder'] - $b['displayorder'];
}

// -------------------------------------------------------------------------
// fix a URL to ensure proper formatting in an HTML page
function fixUrl($url) {
    return str_replace(["\""], ["%22"], $url);
}

const AI_CATEGORIES = ["text" => "Text", "code" => "Code",
                       "graphics" => "Graphics", "sound" => "Sound"];

// --------------------------------------------------------------------------
//
// Retrieve the game information
//
function getGameInfo($db, $id, $curuser, $requestVersion, &$errMsg, &$errCode)
{
    if ($requestVersion && isSpamGameVersion($db, $id, $requestVersion)
        && !check_admin_privileges($db, $curuser)) {
        $errMsg = "This version of this game listing is no longer available.
            It was marked as spam by IFDB moderators.
            <a href=\"viewgame?id=" . urlencode($id) . "\">Click here
            to view the current listing</a>.";
        $errCode = "versionGone";
        return;
    }

    // look up the game
    $result = mysqli_execute_query($db,
       "select
            title, author, authorExt, published,
            version, license, `system`, `desc`, length(coverart) hasart, cover_art_description, 
            genre, language, seriesname, seriesnumber, forgiveness, ai_disclosure, ai_disclosure_notes, bafsid, website,
            downloadnotes, editedby,
            concat(date_format(moddate, '%e %M %Y at %l:%i'),
               lower(date_format(moddate, '%p'))) as moddate,
            date_format(moddate, '%d-%b-%Y %H:%i') as moddate2,
            pagevsn, flags
        from games
        where id = ?", [$id]);
    if (mysql_num_rows($result) == 0) {
        $errMsg = "This game was not found in the database. If you reached
          this page through a link, you might want to notify the maintainer
          of the referencing site of the broken link.";
        $errCode = "notFound";
        return;
    }

    // retrieve the result
    $rec = mysql_fetch_array($result, MYSQL_ASSOC);

    // build the list of downloads
    $result = mysqli_execute_query($db,
        "select
          url, title, `desc`, fmtid, osid, osvsn,
          compression, compressedprimary, attrs, displayorder
        from
          gamelinks
        where
          gameid = ?", [$id]);
    $links = mysqli_fetch_all($result, MYSQL_ASSOC);

    // build the list of IFIDS
    $result = mysqli_execute_query($db, "select ifid from ifids where gameid = ? order by ifidid", [$id]);
    $ifids = [];
    while ([$ifid] = mysql_fetch_row($result))
        $ifids[] = $ifid;

    // get the display rank of the external reviews
    $result = mysqli_execute_query($db,
        "select displayrank from specialreviewers where code='external'");
    $extRevDisplayRank = mysql_result($result, 0, "displayrank");

    // fetch the external reviews
    $result = mysqli_execute_query($db,
        "select
           x.url as url, r.rating as rating, r.summary as headline,
           r.review as summary, r.moddate as moddate,
           x.sourcename as sourcename, x.sourceurl as sourceurl,
           sr.name as specialname, sr.code as code
         from
           reviews as r
           join extreviews as x on x.reviewid = r.id
           join specialreviewers as sr on sr.id = r.special
         where
           r.gameid = ?
           and ifnull(now() >= r.embargodate, 1)
         order by
           x.displayorder", [$id]);
    $extrevs = mysqli_fetch_all($result, MYSQL_ASSOC);

    // fetch the OUTGOING cross-references; arrange in display order
    $result = mysqli_execute_query($db,
        "select reftype, toid as toID
         from gamexrefs
         where fromid = ?
         order by displayorder", [$id]);

    $xrefs = mysqli_fetch_all($result, MYSQL_ASSOC);

    // Fetch the INCOMING cross-references.  Since these can come from
    // multiple sources each with their own different display ordering,
    // the display order isn't meaningful when they're combined.  Instead,
    // group them by reference type so that we show all of the translations
    // together, all of the ports together, etc.
    $result = mysqli_execute_query($db,
        "select
           x.reftype as reftype, t.toname as toname, t.tonames as tonames,
           x.fromid as fromid,
           ifnull(g.title, 'Not Found') as title,
           ifnull(g.author, 'Unknown') as author,
           g.system as `system`,
           (select name from iso639x as iso
            where g.language like iso.id2
              or g.language like iso.id3
              or g.language like concat(iso.id2, '-%')
              or g.language like concat(iso.id3, '-%')
              limit 0, 1) as language
         from
           gamexrefs as x
           join gamexreftypes as t on t.reftype = x.reftype
           left outer join games as g
              on g.id = x.fromid
         where
           x.toid = ?
         order by
           x.reftype, g.title, g.author", [$id]);
    echo mysql_error($db);

    $inrefs = mysqli_fetch_all($result, MYSQL_ASSOC);

    // Add the downloads, external reviews, IFIDs, and outbound cross-
    // references to the current record under construction as arrays,
    // so that they can participate in the reverse-delta versioning
    // mechanism.  Note that the inbound xrefs DON'T get versioned with
    // this game, since they're links pointing in from other games.
    $rec["links"] = $links;
    $rec["ifids"] = $ifids;
    $rec["extreviews"] = $extrevs;
    $rec["xrefs"] = $xrefs;

    // Copy the modification date before replacing it for the requested version
    $rec["moddatelatest"] = $rec["moddate2"];

    $markdownVsn = $requestVersion ? (int)$requestVersion : $rec['pagevsn'];
    $descMarkdown = isMarkdownGameDesc($db, $id, $markdownVsn);
    $dlnotesMarkdown = isMarkdownGameDesc($db, $id, $markdownVsn, "downloadnotes");

    // if we want to go back in time, apply the history
    $historyView = false;
    if ($requestVersion && (int)$requestVersion != $rec['pagevsn']) {
        [$foundvsn, $rec] = applyGameHistoryDeltas(
            $db, $id, $rec, $requestVersion,
            function (&$rec, $vrec, $deltas) {
                // keep the version timestamp from the history row
                $rec["moddate"] = $vrec["moddate"];
                $rec["moddate2"] = $vrec["moddate2"];

                // if Cover Art changed, note the new 'hasart' status
                if (array_key_exists("coverart", $deltas)) {
                    $colval = $deltas["coverart"];
                    $rec['hasart'] = (is_null($colval) || strlen($colval) == 0)
                                     ? null : true;
                }
            });

        // if we didn't find our target version, it's an error
        if (!$foundvsn) {
            $errMsg = "The requested version of this game wasn't found in
                the database. <a href=\"viewgame?id=$id\">Click here
                to view the main page for this game</a>.";
            $errCode = "versionNotFound";
            return;
        }

        // note that we're viewing an old version
        $historyView = true;
    }

    $title = $rec["title"];
    $author = $rec["author"];
    $authorExt = $rec["authorExt"];
    $rawDesc = $rec["desc"];
    $desc = formatDesc($rawDesc, $descMarkdown);
    $published = $rec["published"];
    $version = $rec["version"];
    $license = $rec["license"];
    $language = $rec["language"];
    $system = $rec["system"];
    $hasart = !is_null($rec["hasart"]);
    $cover_art_description = $rec["cover_art_description"];
    $genre = $rec["genre"];
    $seriesname = $rec["seriesname"];
    $seriesnum = $rec["seriesnumber"];
    $forgiveness = $rec["forgiveness"];
    $aiDisclosure = $rec["ai_disclosure"];
    $aiCategories = array_intersect_key(AI_CATEGORIES,
        array_flip(explode(",", $aiDisclosure ?? "")));
    $aiNotes = $rec["ai_disclosure_notes"];
    $bafsid = $rec["bafsid"];
    $website = fixUrl($rec["website"]);
    $dlnotes = formatInlineDesc($rec["downloadnotes"], $dlnotesMarkdown);
    $editedbyid = $rec["editedby"];
    $moddate = $rec["moddate"];
    $moddate2 = $rec["moddate2"];
    $moddatelatest = $rec["moddatelatest"];
    $pagevsn = $rec["pagevsn"];
    $ifids = is_array($rec["ifids"] ?? null) ? $rec["ifids"] : [];
    $links = is_array($rec["links"] ?? null) ? $rec["links"] : [];
    $extReviews = is_array($rec["extreviews"] ?? null) ? $rec["extreviews"] : [];
    $xrefs = is_array($rec["xrefs"] ?? null) ? $rec["xrefs"] : [];
    $flags = $rec["flags"];

    // make sure that the special name and code are set for the external
    // reviews - historical reviews won't have these elements set
    foreach ($extReviews as $i => $r) {
        $extReviews[$i]['specialname'] = "External";
        $extReviews[$i]['code'] = 'external';
    }

    // delete links that are marked "pending"
    $links = array_filter($links, function($link) {
        return !($link['attrs'] & GAMELINK_PENDING);
    });

    // Get the format and OS descriptions for the link formats.  Note that
    // we didn't just fetch these with a SQL join in the first place
    // because we might have needed to apply history deltas, and the history
    // rows don't have the ancillary data for the join.  So we have to wait
    // until we have the final rows, *then* go and manually do the join.
    foreach ($links as &$link) {
        $fmtid = $link['fmtid'];
        $fmtos = $link['osid'];
        $fmtosvsn = $link['osvsn'];
        $result = mysqli_execute_query($db, "select
              externid, fmtname, `desc`, fmtclass,
              (icon is not null) as hasicon
            from filetypes
            where id = ?", [$fmtid]);
        if (mysql_num_rows($result) > 0) {
            $link['fmtexternid'] = mysql_result($result, 0, "externid");
            $link['fmtname'] = mysql_result($result, 0, "fmtname");
            $link['fmtdesc'] = mysql_result($result, 0, "desc");
            $link['fmticon'] = mysql_result($result, 0, "hasicon");
            $link['fmtclass'] = mysql_result($result, 0, "fmtclass");
        } else {
            $link['fmtexternid'] = '';
            $link['fmtname'] = '';
            $link['fmtdesc'] = '';
            $link['fmticon'] = false;
            $link['fmtclass'] = '';
        }

        if ($fmtos) {
            $params = [$fmtos, $fmtos];
            if ($fmtosvsn) {
                $vsnWhere = "osversions.vsnid = ?";
                $params[] = $fmtosvsn;
            } else {
                $vsnWhere = "osversions.name = '*'";
            }
            $result = mysqli_execute_query($db,
                "select
                   operatingsystems.name as osname,
                   operatingsystems.externid as osext,
                   if (osversions.name = '*',
                       operatingsystems.name, osversions.name) as osvsnname,
                   if (osversions.name = '*',
                       operatingsystems.name, osversions.externid) as osvsnext,
                   (icon is not null) as hasicon
                from
                   operatingsystems, osversions
                where
                   operatingsystems.id = ?
                   and osversions.osid = ?
                   and $vsnWhere", $params);

            if (mysql_num_rows($result) > 0) {
                $link['osname'] = mysql_result($result, 0, "osname");
                $link['osext'] = mysql_result($result, 0, "osext");
                $link['osvsnname'] = mysql_result($result, 0, "osvsnname");
                $link['osvsnext'] = mysql_result($result, 0, "osvsnext");
                $link['osicon'] = mysql_result($result, 0, "hasicon");
            }
        }

        // pull out the 'is a game file' flag from the attributes
        $link['isgame'] = $link['attrs'] & GAMELINK_IS_GAME;
    }

    // sort the links by display order
    usort($links, "sortByDisplayOrder");

    // Fill in the outbound xrefs with the game titles and authors,
    // and the reference type names.  We can't just select this up
    // front because of versioning - old versions won't have this
    // extra data stashed, so for uniformity we simply reconstruct
    // it now for all versions.
    foreach ($xrefs as &$xref) {

        // look up the game and reference type
        $result = mysqli_execute_query($db,
            "select
               g.title as toTitle, g.author as author,
               t.fromname as fromname
             from
               games as g
               join gamexreftypes as t
             where
               g.id = ?
               and t.reftype = ?", [$xref['toID'], $xref['reftype']]);

        [$xref['toTitle'],
            $xref['author'],
            $xref['fromname']]
            = mysql_fetch_row($result);
    }

    // expand the language code into a descriptive name
    $languageNameOnly = null;
    if (!isEmpty($language))
    {
        // Look up the language name(s).  There might be more than one -
        // this can be a comma-separated list.
        $langarr = explode(",", $language);
        $langnames = [];
        foreach ($langarr as $curlang)
        {
            $curlang = trim($curlang);
            if ($curlang)
            {
                // look up the language as an ISO-639 code - just look up the part up
                // to the hyphen; ignore anything after that
                $qlang = $curlang;
                if (($hpos = strpos($qlang, "-")) !== false)
                    $qlang = substr($qlang, 0, $hpos);
                $result = mysqli_execute_query($db,
                    "select name from iso639x where id2=? or id3=?", [$qlang, $qlang]);
                if (mysql_num_rows($result)) {
                    $langnames[] = mysql_result($result, 0, "name");
                }
            }
        }

        if (count($langnames)) {
            $languageNameOnly = implode(", ", $langnames);
            $language = "$languageNameOnly ($language)";
        }
    }

    // look up the name of the editor
    $result = mysqli_execute_query($db, "select name from users
        where id = ?", [$editedbyid]);
    $editedbyname = ($result && mysql_num_rows($result))
                    ? htmlspecialchars(mysql_result($result, 0, "name"))
                    : "";

    // get the ratings view for the current user's sandbox
    $gameRatingsView = getGameRatingsView($db);

    // get the rating statistics
    $result = mysqli_execute_query($db,
        "select
           rated1, rated2, rated3, rated4, rated5,
           numRatingsInAvg, numRatingsTotal, avgRating, numMemberReviews
         from
           $gameRatingsView
         where
           gameid = ?", [$id]);
    [$rated1, $rated2, $rated3, $rated4, $rated5,
        $ratingAvgCnt, $ratingTotCnt, $ratingAvg, $memberReviewCnt] =
        mysql_fetch_row($result);

    $ratingHisto = [0, 0, 0, 0, 0, 0];
    $ratingHisto[1] = $rated1;
    $ratingHisto[2] = $rated2;
    $ratingHisto[3] = $rated3;
    $ratingHisto[4] = $rated4;
    $ratingHisto[5] = $rated5;

    // determine if the logged-in user (if any) has reviewed it
    $currentUserRating = 0;
    $currentUserReview = "";
    if ($curuser) {
        $result = mysqli_execute_query($db, "select rating, review from reviews
            where userid = ? and gameid = ?", [$curuser, $id]);
        if (mysql_num_rows($result) > 0) {
            $currentUserRating = mysql_result($result, 0, "rating");
            $currentUserReview = mysql_result($result, 0, "review");
        }
    }

    // Pull out the publication year and the full date.  If the date is
    // January 1 at midnight, it means that only the year is meaningful.
    // We fill in a non-midnight time portion to indicate that the full
    // date is meaningful.
    $pubYear = $published ? substr($published, 0, 4) : null;
    if (!$published || preg_match("/^\d{4}-01-01( 00:00:00)?$/", $published))
        $pubFull = null;
    else
        $pubFull = date("F j, Y", strtotime($published));

    // build the information into a giant array
    return [$ifids, $title, $author, $authorExt,
                 $pubYear, $pubFull, $license,
                 $system, $desc, $rawDesc,
                 $hasart, $genre, $seriesname, $seriesnum,
                 $forgiveness, $bafsid, $version,
                 $language, $languageNameOnly,
                 $website, $links,
                 $ratingAvgCnt, $ratingTotCnt, $ratingAvg, $memberReviewCnt,
                 $currentUserRating, $currentUserReview,
                 $editedbyid, $editedbyname, $moddate, $moddate2, $pagevsn,
                 $moddatelatest,
                 $historyView,
                 $dlnotes, $extReviews, $extRevDisplayRank,
                 $ratingHisto, $xrefs, $inrefs, $flags, $cover_art_description,
                 $descMarkdown, $aiDisclosure, $aiCategories, $aiNotes];
}

// Whether the description in a version of a game was last changed on or
// after the Markdown cutoff
function isMarkdownGameDesc($db, $id, $pagevsn, $field = "desc")
{
    $result = mysqli_execute_query($db,
        "select h.deltas, ifnull(next.moddate, g.moddate)
         from games as g
           join games_history as h on h.id = g.id
           left join games_history as next
             on next.id = h.id and next.pagevsn = h.pagevsn + 1
         where g.id = ? and h.pagevsn < ? and h.deltas like ?
         order by h.pagevsn desc", [$id, $pagevsn, '%s:' . strlen($field) . ':"' . $field . '";%']);
    $date = null;
    while ($row = mysql_fetch_row($result)) {
        if (array_key_exists($field, unserializeGameDeltas($row[0]))) {
            $date = $row[1];
            break;
        }
    }
    if ($date === null) {
        $result = mysqli_execute_query($db, "select created from games where id = ?", [$id]);
        $date = mysql_fetch_row($result)[0] ?? null;
    }
    return isMarkdownDate($date);
}

function isSpamGameVersion($db, $id, $version)
{
    $result = mysqli_execute_query($db,
        "select spam from games_history where id = ? and pagevsn = ?",
        [$id, (int)$version]);
    return $result && mysql_num_rows($result) > 0
        && mysql_result($result, 0, "spam");
}

// Non-admins get 410 Gone for a spam version's cover art
function checkSpamCoverArtVersion($db, $id, $version)
{
    if (!$version || !isSpamGameVersion($db, $id, $version))
        return false;
    include_once "current-user.php";
    header("Cache-Control: private, no-cache");
    if (!check_admin_privileges($db, current_user_id())) {
        http_response_code(410);
        exit("This version of the art image was marked as spam");
    }
    return true;
}

// ----------------------------------------------------------------------------
//
// Apply reverse deltas from games_history onto a current-version record
// until the history row for $targetVersion has been applied.  History is
// walked newest to oldest.  Returns [found, updatedRecord].
//
// $afterRow, if provided, is called as (&$rec, $historyRow, $deltas) after
// each history row's deltas are merged — e.g. to copy moddate or update
// derived fields like hasart.
//
function applyGameHistoryDeltas($db, $id, array $rec, $targetVersion,
                                $afterRow = null)
{
    $targetVersion = (int)$targetVersion;
    $result = mysqli_execute_query($db,
        "select
            pagevsn, deltas,
            concat(date_format(moddate, '%e %M %Y at %l:%i'),
                   lower(date_format(moddate, '%p'))) as moddate,
            date_format(moddate, '%d-%b-%Y %H:%i') as moddate2
         from games_history
         where id = ?
         order by pagevsn desc", [$id]);
    if (!$result)
        return [false, $rec];

    $found = false;
    while ($vrec = mysql_fetch_array($result, MYSQL_ASSOC)) {
        $deltas = unserializeGameDeltas($vrec['deltas']);
        foreach ($deltas as $colname => $colval)
            $rec[$colname] = $colval;

        if ($afterRow)
            $afterRow($rec, $vrec, $deltas);

        if ((int)$vrec['pagevsn'] == $targetVersion) {
            $found = true;
            break;
        }
    }

    return [$found, $rec];
}

// ----------------------------------------------------------------------------
//
// given a deserialized 'deltas' list from a games_history record,
// get a description of the changes made as a comma-separated list of
// column names
//
function unserializeGameDeltas($deltas)
{
    if (!is_string($deltas) || $deltas === '') {
        return [];
    }
    $parsed = @unserialize($deltas);
    return is_array($parsed) ? $parsed : [];
}

function getDeltaDesc($deltas)
{
    if (!is_array($deltas)) {
        return "";
    }

    // columns -> descriptions
    $deltaDesc = ["title" => "title",
        "author" => "author",
        "authorExt" => "author",
        "published" => "publication date",
        "version" => "version number",
        "license" => "license type",
        "system" => "development system",
        "language" => "language",
        "desc" => "description",
        "coverart" => "cover art",
        "cover_art_description" => "cover art description",
        "genre" => "genre",
        "seriesname" => "series name",
        "seriesnumber" => "episode number",
        "forgiveness" => "forgiveness",
        "ai_disclosure" => "generative AI",
        "ai_disclosure_notes" => "generative AI",
        "bafsid" => "Baf's Guide ID",
        "website" => "Web site URL",
        "nodownloadreason" => "no-download explanation",
        "ifids" => "IFIDs",
        "links" => "download links",
        "xrefs" => "cross-references",
        "extreviews" => "external review links"];

    // build an array keyed by the descriptive names of the columns
    $changeList = [];
    foreach ($deltas as $colname => $colval) {
        if (isset($deltaDesc[$colname]) && $deltaDesc[$colname] != "")
            $changeList[$deltaDesc[$colname]] = true;
    }

    // return it as a comma-separated list of column descriptions
    return implode(", ", array_keys($changeList));
}


?>
