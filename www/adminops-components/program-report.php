<?php

if (isset($_REQUEST['programreport'])) {
    $lastFullMonth = date('Y-m', strtotime('first day of last month'));
    $month = $_REQUEST['month'] ?? '';
    if (!is_string($month) || !preg_match('/^\d{4}-(0[1-9]|1[0-2])\z/', $month) || $month > $lastFullMonth)
        $month = $lastFullMonth;
    $monthStart = new DateTimeImmutable("$month-01");
    $end = $monthStart->modify('+1 month')->format('Y-m-d');
    $historyStart = $monthStart->modify('-23 months');

    $months = [];
    for ($m = $historyStart; $m <= $monthStart; $m = $m->modify('+1 month'))
        $months[] = $m->format('Y-m');

    $sources = [
        ['games', 'created', '1', ['count(*)' => 'game listings']],
        ['reviews', 'greatest(createdate, ifnull(embargodate, createdate))', 'special is null', [
            'count(review)' => 'member reviews',
            'count(if(review is null, rating, null))' => 'member ratings',
        ]],
        ['users', 'created', "acctstatus = 'A'", ['count(*)' => 'registered members']],
        ['reclists', 'createdate', '1', ['count(*)' => 'recommended lists']],
        ['polls', 'created', '1', ['count(*)' => 'polls']],
        ['competitions', 'created', '1', ['count(*)' => 'competition listings']],
    ];

    $stats = [];
    foreach ($sources as [$table, $date, $where, $counts]) {
        $cols = implode(", ", array_keys($counts));
        $rows = mysqli_fetch_all(mysqli_execute_query($db,
            "select if($date >= ?, date_format($date, '%Y-%m'), '') as month, $cols
            from $table
            where ($date < ? or $date is null) and $where
            group by month",
            [$historyStart->format('Y-m-d'), $end]), MYSQLI_NUM);
        $byMonth = [];
        foreach ($rows as $row)
            $byMonth[array_shift($row)] = $row;
        foreach (array_values($counts) as $i => $label) {
            $total = (int)($byMonth[''][$i] ?? 0);
            foreach ($months as $m) {
                $added = (int)($byMonth[$m][$i] ?? 0);
                $total += $added;
                $stats[$label][$m] = [$added, $total];
            }
        }
    }

    $fmt = fn($added, $total) => number_format($total) . " (+" . number_format($added) . ")";

    pageHeader("Program report");
    echo "<h1>Program report</h1>";
    [$firstMonth] = mysqli_fetch_row(mysqli_execute_query($db,
        "select date_format(min(created), '%Y-%m-01') from games where created > '1990-01-01'"));
    echo "<form action='/adminops'><input type=hidden name=programreport>
        <label>Month: <select name=month>";
    for ($m = new DateTimeImmutable("$lastFullMonth-01"); $m->format('Y-m-d') >= $firstMonth; $m = $m->modify('-1 month')) {
        $value = $m->format('Y-m');
        echo "<option value='$value'" . ($value == $month ? " selected" : "") . ">" . $m->format('F Y') . "</option>";
    }
    echo "</select></label>
        <button>Show</button></form>";
    echo "<p>Totals are rebuilt from current data, so deleted items and inactive accounts are left out of past months.</p>";

    echo "<h2>" . $monthStart->format('F Y') . "</h2>";
    echo "<table border=1 cellpadding=4><tr><th></th><th>Added</th><th>Total at month end</th></tr>";
    foreach ($stats as $label => $byMonth) {
        [$added, $total] = $byMonth[$month];
        echo "<tr><td>" . ucfirst($label) . "</td><td>" . number_format($added)
            . "</td><td>" . number_format($total) . "</td></tr>";
    }
    echo "</table>";

    echo "<h2>Previous months</h2>";
    echo "<table border=1 cellpadding=4><tr><th>Month</th>";
    foreach (array_keys($stats) as $label)
        echo "<th>" . ucfirst($label) . "</th>";
    echo "</tr>";
    foreach (array_reverse($months) as $m) {
        echo "<tr><td><a href='/adminops?programreport&month=$m'>$m</a></td>";
        foreach ($stats as $byMonth)
            echo "<td>" . $fmt(...$byMonth[$m]) . "</td>";
        echo "</tr>";
    }
    echo "</table>";

    echo "<h2>Copy and paste</h2>";
    $lines = [];
    foreach ($stats as $label => $byMonth) {
        [$added, $total] = $byMonth[$month];
        $lines[] = "• " . number_format($total) . " $label (+" . number_format($added) . ")";
    }
    echo "<textarea readonly rows=" . count($lines) . " cols=50>"
        . htmlspecialchars(implode("\n", $lines)) . "</textarea>";

    echo '<p><a href="/adminops">Return to the System Maintenance Panel</a></p>';
    pageFooter();
    exit();
}
