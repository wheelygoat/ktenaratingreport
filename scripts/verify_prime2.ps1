$raw = [IO.File]::ReadAllText((Join-Path $PWD 'nielsen_data.js'), [Text.Encoding]::UTF8)
# find a 유료가구 prime block with time 22:00
$hh = [char]0xC720 + [char]0xB8CC + [char]0xAC00 + [char]0xAD6C
$idx = 0
$n = 0
while (($i = $raw.IndexOf('"time_slot":"22:00"', $idx)) -ge 0 -and $n -lt 3) {
  $chunk = $raw.Substring($i, [Math]::Min(220, $raw.Length - $i))
  if ($chunk -like "*$hh*") { Write-Host $chunk; Write-Host '---'; $n++ }
  $idx = $i + 10
}
