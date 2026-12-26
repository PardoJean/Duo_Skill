# Run: powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_install.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$sandbox = Join-Path ([IO.Path]::GetTempPath()) "duo-test-$([guid]::NewGuid().ToString('N'))"
$install = { & (Join-Path $root 'install.ps1') -ProfileDir $sandbox -SkipHcom 6>$null }

function Assert-That($condition, $message) { if (-not $condition) { throw "FAIL: $message" } }

try {
    $source = [IO.File]::ReadAllText((Join-Path $root 'SKILL.md'))
    $claude = Join-Path $sandbox '.claude\skills\duo\SKILL.md'
    $codex = Join-Path $sandbox '.agents\skills\duo\SKILL.md'
    $paneLauncher = Join-Path (Split-Path $codex) 'Split-DuoPane.ps1'
    $agy = Join-Path $sandbox '.gemini\config\skills\duo\SKILL.md'

    & $install
    Assert-That ([IO.File]::ReadAllText($claude) -ceq $source) 'clean install for Claude'
    Assert-That ([IO.File]::ReadAllText($codex) -ceq $source) 'clean install for Codex'
    Assert-That ([IO.File]::ReadAllText($paneLauncher) -ceq [IO.File]::ReadAllText((Join-Path $root 'Split-DuoPane.ps1'))) 'pane launcher installed with Codex skill'
    Assert-That (-not (Test-Path $agy)) 'no Antigravity copy without Antigravity'

    & $install
    Assert-That (-not (Get-ChildItem (Split-Path $claude) -Filter '*.bak-*')) 'repeat makes no backup'

    [IO.File]::WriteAllText($codex, 'old version')
    New-Item -ItemType Directory -Force (Join-Path $sandbox '.gemini\antigravity-cli') | Out-Null
    & $install
    Assert-That ([IO.File]::ReadAllText($codex) -ceq $source) 'update replaces the old version'
    $backup = @(Get-ChildItem (Split-Path $codex) -Filter '*.bak-*')
    Assert-That ($backup.Count -eq 1 -and [IO.File]::ReadAllText($backup[0].FullName) -eq 'old version') 'backup keeps the old version'
    Assert-That (Test-Path $agy) 'Antigravity copy when present'

    $savedSession = $env:WT_SESSION
    try {
        $env:WT_SESSION = $null
        if (Get-Command wt.exe -CommandType Application -ErrorAction SilentlyContinue) {
            & $paneLauncher
        }
        $env:WT_SESSION = 'invalid'
        $failure = try { & $paneLauncher } catch { $_.Exception.Message }
        Assert-That ($failure -like 'Duo cannot locate the Codex pane*') 'invalid WT_SESSION blocks launch'
    } finally { $env:WT_SESSION = $savedSession }

    Write-Host 'OK: all installer checks passed'
} finally {
    if (Test-Path $sandbox) { Remove-Item -Recurse -Force $sandbox }
}
