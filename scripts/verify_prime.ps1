$raw = [IO.File]::ReadAllText((Join-Path $PWD 'nielsen_data.js'), [Text.Encoding]::UTF8)
$hh = [char]0xC720 + [char]0xB8CC + [char]0xAC00 + [char]0xAD6C
$pat = '"metric":"' + $hh + '"'
Write-Host ('HH metric count: ' + ([regex]::Matches($raw, [regex]::Escape($pat))).Count)
Write-Host ('OLIFE count: ' + ([regex]::Matches($raw, 'OLIFE')).Count)
Write-Host ('sample: ' + ($raw.Substring($raw.IndexOf('OLIFE') - 80, 200)))
