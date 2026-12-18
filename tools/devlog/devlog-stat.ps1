param(
    [Parameter(Position = 0)][string]$Command,
    [Parameter(Position = 1)][string]$Path,
    [string]$LogPath
)

if (-not $LogPath) { $LogPath = Join-Path $PSScriptRoot 'stats.log' }

function Show-Usage {
    Write-Output '사용법:'
    Write-Output '  devlog-stat hit <영역>/<기능>     찾으러 간 기능 파일에 관련 기록이 있었다'
    Write-Output '  devlog-stat miss <영역>/<기능>    관련 기록이 없었거나 파일이 없었다'
    Write-Output '  devlog-stat report                파일별 hit, miss 횟수를 본다'
    exit 1
}

function Get-FeaturePath {
    param([string]$Raw)
    if (-not $Raw) { return '' }
    $feature = $Raw.Trim() -replace '\\', '/'
    $feature = $feature -replace '^/*docs/devlog/', ''
    $feature = $feature -replace '\.md$', ''
    return $feature.Trim('/')
}

function Add-Record {
    param([string]$Kind)
    $feature = Get-FeaturePath $Path
    if (-not $feature -or $feature -match '\s') { Show-Usage }
    $line = '{0} {1} {2}' -f (Get-Date -Format 'yyyy-MM-dd'), $Kind, $feature
    $utf8 = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::AppendAllText($LogPath, $line + "`r`n", $utf8)
    Write-Output $line
}

function Show-Report {
    $counts = @{}
    if (Test-Path -LiteralPath $LogPath) {
        foreach ($line in Get-Content -LiteralPath $LogPath -Encoding UTF8) {
            if ($line -cmatch '^\d{4}-\d{2}-\d{2} (hit|miss) (\S+)$') {
                $feature = $Matches[2]
                if (-not $counts.ContainsKey($feature)) { $counts[$feature] = @{ hit = 0; miss = 0 } }
                $counts[$feature][$Matches[1]]++
            }
        }
    }
    if ($counts.Count -eq 0) {
        Write-Output '기록 없음'
        return
    }

    $features = @($counts.Keys | Sort-Object)
    $width = [Math]::Max(($features | Measure-Object -Property Length -Maximum).Maximum, 4) + 2
    $format = "{0,-$width}{1,5}{2,6}"
    $totalHit = 0
    $totalMiss = 0

    Write-Output ($format -f '파일'.PadRight($width - 2), 'hit', 'miss')
    foreach ($feature in $features) {
        $hit = $counts[$feature].hit
        $miss = $counts[$feature].miss
        $totalHit += $hit
        $totalMiss += $miss
        Write-Output ($format -f $feature, $hit, $miss)
    }
    $rate = [Math]::Round(100.0 * $totalHit / ($totalHit + $totalMiss), [MidpointRounding]::AwayFromZero)
    Write-Output (($format -f '합계'.PadRight($width - 2), $totalHit, $totalMiss) + "   (hit $rate%)")
}

switch -CaseSensitive ($Command) {
    'hit' { Add-Record 'hit' }
    'miss' { Add-Record 'miss' }
    'report' { Show-Report }
    default { Show-Usage }
}
exit 0
