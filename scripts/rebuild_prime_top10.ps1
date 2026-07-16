# Rebuild prime TOP10 from TSV exports (ASCII-only source)
$ErrorActionPreference = 'Stop'
$root = $PWD.Path
$HH = [char]0xC720 + [char]0xB8CC + [char]0xAC00 + [char]0xAD6C  # yuryogagu
$P2049 = [char]0xAC1C + [char]0xC778 + '2049'
$CAPITAL = [char]0xC218 + [char]0xB3C4 + [char]0xAD8C  # sudo gwon
$START = [char]0xC2DC + [char]0xC791 + [char]0xC2DC + [char]0xAC04  # sijaksigan
$CH = [char]0xCC44 + [char]0xB110  # channel
$DAYALL = [char]0xD558 + [char]0xB8E8 + ' ' + [char]0xC804 + [char]0xCCB4
$BON = '<' + [char]0xBCF8 + '>'
$AVG = [char]0xC77C + [char]0xD3C9 + [char]0xADE0 + '(no slot)'

function Read-TsvRows([string]$path) {
  $lines = [System.IO.File]::ReadAllLines($path, [System.Text.Encoding]::UTF8)
  $rows = New-Object System.Collections.Generic.List[object]
  foreach ($line in $lines) { [void]$rows.Add(($line -split "`t")) }
  return $rows
}

function Cell($row, $i) {
  if ($null -eq $row -or $i -ge $row.Count) { return '' }
  return [string]$row[$i]
}

function Norm-Channel([string]$name) {
  $n = $name.Trim()
  switch ($n) {
    'ENA DRAMA' { return 'ENA Drama' }
    'ENA PLAY' { return 'ENA Play' }
    'ENA STORY' { return 'ENA Story' }
    'Channel A' { return ([char]0xCC44 + [char]0xB110 + 'A') }
    default { return $n }
  }
}

function Serial-ToHms([double]$v) {
  $totalSec = [int][Math]::Round($v * 86400)
  if ($totalSec -lt 0) { $totalSec = 0 }
  $h = [int][Math]::Floor($totalSec / 3600)
  $m = [int][Math]::Floor(($totalSec % 3600) / 60)
  $s = $totalSec % 60
  return ('{0:D2}:{1:D2}:{2:D2}' -f $h, $m, $s)
}

function Time-ToMinutes([string]$t) {
  $p = $t.Split(':') | ForEach-Object { [int]$_ }
  return $p[0] * 60 + $p[1]
}

function Overlaps-HalfHour([string]$start, [string]$end, [string]$slot) {
  $s = Time-ToMinutes $start
  $e = Time-ToMinutes $end
  if ($e -le $s) { $e += 24 * 60 }
  $slotM = Time-ToMinutes $slot
  $slotEnd = $slotM + 30
  return ($s -lt $slotEnd) -and ($e -gt $slotM)
}

function Parse-Top10($rows, [bool]$prefer2049) {
  $headerIdx = -1
  for ($i = 0; $i -lt $rows.Count; $i++) {
    if ((Cell $rows[$i] 0) -eq 'No.' -and ((Cell $rows[$i] 1) -like "*$CH*")) { $headerIdx = $i; break }
  }
  if ($headerIdx -lt 0) { return @() }
  $seg = if ($headerIdx -gt 0) { $rows[$headerIdx - 1] } else { @() }
  $block = 0
  foreach ($bs in @(0, 7, 14, 21)) {
    $label = "$(Cell $seg $bs) $(Cell $seg ($bs+1))"
    if ($prefer2049 -and $label -match '2049') { $block = $bs; break }
    if (-not $prefer2049 -and $label -like "*$CAPITAL*" -and $label -like "*$HH*") { $block = $bs; break }
  }
  $list = New-Object System.Collections.Generic.List[object]
  for ($i = $headerIdx + 1; $i -lt $rows.Count -and $list.Count -lt 10; $i++) {
    $rank = 0.0
    if (-not [double]::TryParse((Cell $rows[$i] $block), [ref]$rank)) { continue }
    $ch = Norm-Channel (Cell $rows[$i] ($block + 1))
    if (-not $ch -or $rank -le 0) { continue }
    $dup = $false
    foreach ($x in $list) { if ($x.channel -eq $ch) { $dup = $true; break } }
    if ($dup) { continue }
    $rating = 0.0
    [void][double]::TryParse((Cell $rows[$i] ($block + 2)), [ref]$rating)
    [void]$list.Add([pscustomobject]@{ channel = $ch; channelRank = [int]$rank; rating = $rating })
  }
  return $list.ToArray()
}

function Parse-CompetitorPrograms($rows) {
  $programs = New-Object System.Collections.Generic.List[object]
  for ($i = 0; $i -lt $rows.Count - 2; $i++) {
    if ((Cell $rows[$i + 1] 0) -ne $START) { continue }
    $leftCh = Norm-Channel (Cell $rows[$i] 0)
    $rightCh = Norm-Channel (Cell $rows[$i] 10)
    if (-not $leftCh) { continue }
    $metricRow = $rows[$i + 2]
    $leftMetrics = @((Cell $metricRow 3), (Cell $metricRow 4), (Cell $metricRow 5))
    $rightMetrics = @((Cell $metricRow 13), (Cell $metricRow 14), (Cell $metricRow 15))
    $hasRight = $false
    foreach ($m in $rightMetrics) { if ($m) { $hasRight = $true; break } }
    if (-not $hasRight) { $rightMetrics = $leftMetrics }

    for ($j = $i + 3; $j -lt $rows.Count; $j++) {
      $rr = $rows[$j]
      $a0 = Cell $rr 0
      if ($a0 -eq $START) { break }
      $sides = @(
        @{ ch = $leftCh; off = 0; metrics = $leftMetrics },
        @{ ch = $rightCh; off = 10; metrics = $rightMetrics }
      )
      foreach ($side in $sides) {
        if (-not $side.ch) { continue }
        $stRaw = Cell $rr $side.off
        $prog = Cell $rr ($side.off + 2)
        $isTotal = $stRaw.Trim() -eq $DAYALL
        if (-not $prog -and -not $isTotal) { continue }
        $vals = @(0.0, 0.0, 0.0)
        for ($k = 0; $k -lt 3; $k++) {
          $tmp = 0.0
          [void][double]::TryParse((Cell $rr ($side.off + 3 + $k)), [ref]$tmp)
          $vals[$k] = $tmp
        }
        $idx2049 = -1; $idxHh = -1
        for ($k = 0; $k -lt 3; $k++) {
          if ($side.metrics[$k] -match '2049') { $idx2049 = $k }
          if ($side.metrics[$k] -like "*$HH*") { $idxHh = $k }
        }
        $rating2049 = if ($idx2049 -ge 0) { $vals[$idx2049] } else { $vals[0] }
        $ratingHh = if ($idxHh -ge 0) { $vals[$idxHh] } else { $vals[0] }
        if ($isTotal) { continue }
        $stNum = 0.0
        if (-not [double]::TryParse($stRaw, [ref]$stNum)) { continue }
        $enNum = 0.0
        [void][double]::TryParse((Cell $rr ($side.off + 1)), [ref]$enNum)
        $start = Serial-ToHms $stNum
        $end = if ($enNum -gt 0) { Serial-ToHms $enNum } else { $start }
        [void]$programs.Add([pscustomobject]@{
          channel = $side.ch; start = $start; end = $end; program = $prog
          rating2049 = $rating2049; ratingHh = $ratingHh
        })
      }
      if ($a0 -eq $DAYALL -or (Cell $rr 10) -eq $DAYALL) { break }
    }
  }
  return $programs
}

function Is-EnaFamily($ch) {
  return @('ENA','ENA Play','ENA Drama','ENA Story','OLIFE','ONCE') -contains $ch
}

function Build-Prime($programs, $top2049, $topHh) {
  $hours = @('21:00','21:30','22:00','22:30','23:00')
  $prime = New-Object System.Collections.Generic.List[object]
  foreach ($metric in @($P2049, $HH)) {
    $focus = New-Object 'System.Collections.Generic.HashSet[string]'
    if ($metric -eq $HH) {
      foreach ($c in @('OLIFE','ONCE')) { [void]$focus.Add($c) }
      foreach ($t in $topHh) { [void]$focus.Add($t.channel) }
      $daily = $topHh
    } else {
      foreach ($c in @('ENA','ENA Play','ENA Drama','ENA Story')) { [void]$focus.Add($c) }
      foreach ($t in $top2049) { [void]$focus.Add($t.channel) }
      $daily = $top2049
    }
    foreach ($h in $hours) {
      $by = @{}
      foreach ($p in $programs) {
        if (-not $focus.Contains($p.channel)) { continue }
        if (-not (Overlaps-HalfHour $p.start $p.end $h)) { continue }
        $rating = if ($metric -eq $HH) { [double]$p.ratingHh } else { [double]$p.rating2049 }
        $prev = $by[$p.channel]
        $bon = $p.program -like "*$BON*"
        if (-not $prev -or $rating -gt $prev.rating -or ($bon -and $prev.program -notlike "*$BON*" -and $rating -ge $prev.rating * 0.9)) {
          $by[$p.channel] = [pscustomobject]@{
            time_slot = $h; channel = $p.channel; program = $p.program
            rating = [math]::Round($rating, 5)
            group_type = $(if (Is-EnaFamily $p.channel) { 'ENA' } else { ([char]0xACBD + [char]0xC7C1) })
            metric = $metric
          }
        }
      }
      foreach ($t in $daily) {
        if ($by.ContainsKey($t.channel)) { continue }
        if (-not $focus.Contains($t.channel)) { continue }
        $by[$t.channel] = [pscustomobject]@{
          time_slot = $h; channel = $t.channel; program = $AVG
          rating = [math]::Round([double]$t.rating, 5)
          group_type = $(if (Is-EnaFamily $t.channel) { 'ENA' } else { ([char]0xACBD + [char]0xC7C1) })
          metric = $metric
        }
      }
      $rows = @($by.Values | Sort-Object rating -Descending)
      $ena = @($rows | Where-Object { $_.group_type -eq 'ENA' })
      $rivals = @($rows | Where-Object { $_.group_type -ne 'ENA' } | Select-Object -First 10)
      foreach ($r in $ena) { [void]$prime.Add($r) }
      foreach ($r in $rivals) { [void]$prime.Add($r) }
    }
  }
  return $prime
}

function Build-Day([string]$exportDir, [string]$date) {
  $hhFile = Get-ChildItem -LiteralPath $exportDir | Where-Object { $_.Name -like '01_*' } | Select-Object -First 1
  $pFile = Get-ChildItem -LiteralPath $exportDir | Where-Object { $_.Name -like '02_*' } | Select-Object -First 1
  $compFiles = Get-ChildItem -LiteralPath $exportDir | Where-Object { $_.Name -like '*03_*' -or $_.Name -like '*04_*' -or $_.Name -like '*05_*' -or $_.Name -like '*06_*' }
  # safer: all files with '경쟁' via unicode
  $rivalWord = [char]0xACBD + [char]0xC7C1 + [char]0xCC44 + [char]0xB110
  $compFiles = Get-ChildItem -LiteralPath $exportDir | Where-Object { $_.Name -like "*$rivalWord*" }
  $hhRows = Read-TsvRows $hhFile.FullName
  $pRows = Read-TsvRows $pFile.FullName
  $topHh = Parse-Top10 $hhRows $false
  $top2049 = Parse-Top10 $pRows $true
  $programs = New-Object System.Collections.Generic.List[object]
  foreach ($f in $compFiles) {
    foreach ($p in (Parse-CompetitorPrograms (Read-TsvRows $f.FullName))) { [void]$programs.Add($p) }
  }
  $prime = Build-Prime $programs $top2049 $topHh
  $hhCount = @($prime | Where-Object { $_.metric -eq $HH }).Count
  Write-Host "$date programs=$($programs.Count) prime=$($prime.Count) hhPrime=$hhCount topHh=$(($topHh | ForEach-Object {$_.channel}) -join ',')"
  return [pscustomobject]@{ date = $date; topHh = $topHh; top2049 = $top2049; prime = $prime }
}

$d13 = Build-Day (Join-Path $root '_xls_export_0713') '2026-07-13'
$d14 = Build-Day (Join-Path $root '_xls_export_0714') '2026-07-14'

# Patch JSON via .NET to preserve structure better
Add-Type -AssemblyName System.Web.Extensions
$serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$serializer.MaxJsonLength = [int]::MaxValue
$jsonPath = Join-Path $root 'nielsen_data.json'
$raw = [System.IO.File]::ReadAllText($jsonPath, [System.Text.Encoding]::UTF8)
$data = $serializer.DeserializeObject($raw)

function To-PrimeList($built) {
  $list = New-Object System.Collections.ArrayList
  foreach ($p in $built.prime) {
    [void]$list.Add(@{
      report_date = $built.date
      time_slot = $p.time_slot
      channel = $p.channel
      program = $p.program
      rating = $p.rating
      group_type = $p.group_type
      metric = $p.metric
    })
  }
  return $list
}

$data['days']['2026-07-13']['prime'] = To-PrimeList $d13
$data['days']['2026-07-14']['prime'] = To-PrimeList $d14

$out = $serializer.Serialize($data)
# pretty-print lightly not available; write compact then wrap js
$js = "// Auto-generated from Nielsen 0713/0714`r`nwindow.NIELSEN_DATA = " + $out + ";`r`n"
[System.IO.File]::WriteAllText((Join-Path $root 'nielsen_data.js'), $js, [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText($jsonPath, $out, [System.Text.UTF8Encoding]::new($false))
Write-Host 'DONE'
