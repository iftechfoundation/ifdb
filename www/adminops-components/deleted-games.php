<?php

if (isset($_REQUEST['deletedgames'])) {
    include_once "editgame-util.php";

    pageHeader("Deleted game listings");

    if (isset($_GET['confirmpurge'])) {
        $result = mysqli_execute_query($db,
            "select deletionid, title from game_deletions
             where deletionid = ?", [(int)$_GET['confirmpurge']]);
        $deletion = mysql_fetch_array($result, MYSQLI_ASSOC);
        if (!$deletion) {
            echo "<p><span class=errmsg>That deletion wasn't found.</span>";
        } else {
            echo "<h1>Purge " . htmlspecialchars($deletion['title']) . "?</h1>"
                . "<p>This permanently erases the saved copy of this "
                . "listing. It can't be restored afterward."
                . "<form method=post action=\"adminops?deletedgames\">"
                . "<p><button name=purge value=\"$deletion[deletionid]\">"
                . "Yes, purge it</button></p></form>";
        }
        echo "<p><a href=\"adminops?deletedgames\">Cancel</a>";
        pageFooter();
        exit();
    }

    echo "<h1>Deleted game listings</h1>";

    if (isset($_POST['restore'])) {
        $err = restoreGameDeletion($db, (int)$_POST['restore'], $skipped);
        if ($err) {
            echo "<p><span class=errmsg>" . htmlspecialchars($err)
                . "</span></p>";
        } else {
            echo "<p><span class=success>The listing was restored.</span>";
            if ($skipped == 1)
                echo " 1 saved item wasn't restored, because it referred "
                    . "to something that has since been deleted.";
            else if ($skipped)
                echo " $skipped saved items weren't restored, because they "
                    . "referred to things that have since been deleted.";
            echo "</p>";
        }
    } else if (isset($_POST['purge'])) {
        if (!mysqli_execute_query($db,
                "delete from game_deletions
                 where deletionid = ? and restored is null",
                [(int)$_POST['purge']]))
            echo "<p><span class=errmsg>The deletion couldn't be purged: "
                . htmlspecialchars(mysql_error($db)) . "</span></p>";
        else if (mysqli_affected_rows($db))
            echo "<p><span class=success>Purged.</span></p>";
        else
            echo "<p><span class=errmsg>This listing was already restored "
                . "or purged.</span></p>";
    }

    $perPage = 50;
    $before = (int)get_req_data('before');
    $result = mysqli_execute_query($db,
        "select d.deletionid, d.gameid, d.title, d.author,
           d.deletedby, du.name as deletedbyname, d.deleted,
           d.restoredby, ru.name as restoredbyname, d.restored
         from game_deletions as d
           left join users as du on du.id = d.deletedby
           left join users as ru on ru.id = d.restoredby
         where ? = 0 or d.deletionid < ?
         order by d.deletionid desc
         limit " . ($perPage + 1), [$before, $before]);
    $rows = $result ? mysqli_fetch_all($result, MYSQLI_ASSOC) : [];

    $userLink = fn($id, $name) => $id === null ? "a deleted user"
        : "<a href=\"showuser?id=" . urlencode($id) . "\">"
            . htmlspecialchars($name) . "</a>";

    if (!$rows) {
        echo "<p>No deleted listings found.</p>";
    } else {
        echo "<ul>";
        foreach (array_slice($rows, 0, $perPage) as $d) {
            $title = htmlspecialchars($d['title']);
            if ($d['restored'])
                $title = "<a href=\"viewgame?id=" . urlencode($d['gameid'])
                    . "\">$title</a>";
            echo "<li><b>$title</b>, by " . htmlspecialchars($d['author'])
                . " <span class=details>("
                . htmlspecialchars($d['gameid']) . ")</span>"
                . "<br>Deleted by "
                . $userLink($d['deletedby'], $d['deletedbyname'])
                . " on " . date("F j, Y", strtotime($d['deleted']));
            if ($d['restored']) {
                echo "; restored by "
                    . $userLink($d['restoredby'], $d['restoredbyname'])
                    . " on " . date("F j, Y", strtotime($d['restored']));
            } else {
                echo "<form method=post action=\"adminops?deletedgames\">"
                    . "<button name=restore value=\"$d[deletionid]\">"
                    . "Restore</button> "
                    . "<a href=\"adminops?deletedgames&confirmpurge="
                    . "$d[deletionid]\">Purge</a></form>";
            }
            echo "</li>";
        }
        echo "</ul>";
        if (count($rows) > $perPage) {
            $last = $rows[$perPage - 1]['deletionid'];
            echo "<p><a href=\"adminops?deletedgames&before=$last\">"
                . "Older deletions</a></p>";
        }
    }

    echo '<p><a href="/adminops">Return to the Administrator Operations panel</a></p>';
    pageFooter();
    exit();
}
