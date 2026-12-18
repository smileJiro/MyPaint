$script = Join-Path $PSScriptRoot 'devlog-stat.ps1'
$realLog = Join-Path $PSScriptRoot 'stats.log'
$log = Join-Path $env:TEMP ('devlog-stat-test-' + [guid]::NewGuid().ToString('N') + '.log')
$failures = New-Object System.Collections.Generic.List[string]

function Invoke-Stat {
    param([string[]]$StatArgs = @(), [switch]$DefaultLog)
    $all = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $script) + $StatArgs
    if (-not $DefaultLog) { $all += @('-LogPath', $log) }
    $out = & powershell @all | Out-String
    [pscustomobject]@{ Code = $LASTEXITCODE; Out = $out }
}

function Get-LogLines {
    if (Test-Path -LiteralPath $log) { @(Get-Content -LiteralPath $log -Encoding UTF8) } else { @() }
}

function Check {
    param([int]$Number, [bool]$Condition, [string]$Message)
    if (-not $Condition) { $failures.Add("[$Number] $Message") }
}

$r = Invoke-Stat @('report')
Check 1 ($r.Code -eq 0) "report without log: exit $($r.Code)"
Check 1 ($r.Out -match '기록 없음') "report without log: output '$($r.Out.Trim())'"

$r = Invoke-Stat @('hit', 'canvas/pixel-format')
Check 2 ($r.Code -eq 0) "hit: exit $($r.Code)"
Check 2 ((Get-LogLines | Select-Object -Last 1) -match '^\d{4}-\d{2}-\d{2} hit canvas/pixel-format$') "hit: last line '$((Get-LogLines | Select-Object -Last 1))'"

$r = Invoke-Stat @('miss', 'tools\fill')
Check 3 ((Get-LogLines | Select-Object -Last 1) -match ' miss tools/fill$') "backslash path: last line '$((Get-LogLines | Select-Object -Last 1))'"

$r = Invoke-Stat @('hit', 'docs/devlog/canvas/pixel-format.md')
Check 4 ((Get-LogLines | Select-Object -Last 1) -match ' hit canvas/pixel-format$') "prefixed path: last line '$((Get-LogLines | Select-Object -Last 1))'"

Add-Content -LiteralPath $log -Value 'garbage line' -Encoding UTF8
$r = Invoke-Stat @('report')
$lines = @($r.Out -split "`r?`n" | Where-Object { $_.Trim() })
Check 5 ($r.Code -eq 0) "report: exit $($r.Code)"
Check 5 ([bool]($lines -match '^canvas/pixel-format\s+2\s+0\s*$')) "report: canvas row missing in '$($r.Out)'"
Check 5 ([bool]($lines -match '^tools/fill\s+0\s+1\s*$')) "report: tools row missing in '$($r.Out)'"
Check 5 ($lines.Count -gt 0 -and $lines[-1] -match '^합계\s+2\s+1\s+\(hit 67%\)\s*$') "report: total line '$($lines[-1])'"
Check 5 (-not ($r.Out -match 'garbage')) 'report: garbage line was counted'

$before = @(Get-LogLines).Count
$r = Invoke-Stat @('hit')
Check 6 ($r.Code -eq 1) "hit without path: exit $($r.Code)"
Check 6 ($r.Out -match '사용법') 'hit without path: no usage'
Check 6 (@(Get-LogLines).Count -eq $before) 'hit without path: log changed'

$r = Invoke-Stat @('bogus', 'x')
Check 7 ($r.Code -eq 1) "bogus command: exit $($r.Code)"
Check 7 ($r.Out -match '사용법') 'bogus command: no usage'

$r = Invoke-Stat
Check 8 ($r.Code -eq 1) "no arguments: exit $($r.Code)"
Check 8 ($r.Out -match '사용법') 'no arguments: no usage'

$realLogExisted = Test-Path -LiteralPath $realLog
$strayLog = Join-Path $env:TEMP 'stats.log'
$strayExisted = Test-Path -LiteralPath $strayLog
Push-Location $env:TEMP
$r = Invoke-Stat @('report') -DefaultLog
Pop-Location
Check 9 ($r.Code -eq 0) "report from another folder: exit $($r.Code)"
Check 9 ((Test-Path -LiteralPath $strayLog) -eq $strayExisted) 'report from another folder: stats.log appeared in the current folder'
Check 9 ((Test-Path -LiteralPath $realLog) -eq $realLogExisted) 'report from another folder: real stats.log was created'

$r = Invoke-Stat @('hit', './tools/fill')
Check 10 ((Get-LogLines | Select-Object -Last 1) -match ' hit tools/fill$') "dot-slash path: last line '$(Get-LogLines | Select-Object -Last 1)'"

$missingDir = Join-Path $env:TEMP ('devlog-stat-missing-' + [guid]::NewGuid().ToString('N'))
$all = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $script, 'hit', 'a/b', '-LogPath', (Join-Path $missingDir 'x.log'))
$out = & powershell @all 2>$null | Out-String
Check 11 ($LASTEXITCODE -eq 1) "unwritable log: exit $LASTEXITCODE"
Check 11 (-not ($out -match ' hit a/b')) 'unwritable log: reported the record as written'

$r = Invoke-Stat @('report')
$header = @($r.Out -split "`r?`n" | Where-Object { $_.Trim() })[0]
Check 12 ($header -match '^파일 {17}  hit  miss\s*$') "report header alignment: '$header'"

if (Test-Path -LiteralPath $log) { Remove-Item -LiteralPath $log -Confirm:$false }

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Output "FAIL $_" }
    exit 1
}
Write-Output 'ALL PASS'
exit 0
