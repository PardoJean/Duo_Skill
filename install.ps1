# DUO installer. Copies the skill for each assistant and installs hcom if missing.
param(
    [string]$ProfileDir = $HOME,
    [switch]$SkipHcom
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$hcomVersion = '0.7.31'
$sourceUrl = 'https://raw.githubusercontent.com/PardoJean/Duo_Skill/main'

# Local file when run from a clone, download when run through `irm | iex`.
$localSource = if ($PSScriptRoot -and (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'SKILL.md'))) {
    $PSScriptRoot
}
function Read-DuoSource([string]$fileName) {
    if ($localSource) {
        return [IO.File]::ReadAllText((Join-Path $localSource $fileName))
    }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $temp = [IO.Path]::GetTempFileName()
    try {
        Invoke-WebRequest -UseBasicParsing -Uri "$sourceUrl/$fileName" -OutFile $temp
        return [IO.File]::ReadAllText($temp)
    } finally { Remove-Item -Force $temp }
}
$source = Read-DuoSource 'SKILL.md'
if (-not $source.StartsWith('---') -or $source -notmatch 'name: duo') { throw 'The downloaded file is not the DUO skill.' }
$paneLauncher = Read-DuoSource 'Split-DuoPane.ps1'

$folders = @('.claude', '.agents')
if (Test-Path (Join-Path $ProfileDir '.gemini\antigravity-cli')) { $folders += '.gemini\config' }

foreach ($folder in $folders) {
    $files = @{ 'SKILL.md' = $source }
    if ($folder -eq '.agents') { $files['Split-DuoPane.ps1'] = $paneLauncher }
    foreach ($file in $files.GetEnumerator()) {
        $target = Join-Path $ProfileDir "$folder\skills\duo\$($file.Key)"
        if (Test-Path -LiteralPath $target) {
            if ([IO.File]::ReadAllText($target).Replace("`r", '') -ceq $file.Value.Replace("`r", '')) {
                Write-Host "Up to date: $target"
                continue
            }
            $backup = "$target.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff')"
            Copy-Item -LiteralPath $target -Destination $backup
            Write-Host "Previous version saved: $backup"
        }
        New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
        [IO.File]::WriteAllText($target, $file.Value, [Text.UTF8Encoding]::new($false))
        Write-Host "Installed: $target"
    }
}

if ($SkipHcom) { return }

$command = Get-Command hcom -ErrorAction SilentlyContinue
$hcom = if ($command) { $command.Source } else { Join-Path $HOME '.local\bin\hcom.exe' }
if (-not (Test-Path $hcom)) {
    Write-Host "Installing hcom $hcomVersion (MIT, by aannoo: https://github.com/aannoo/hcom)"
    $url = "https://github.com/aannoo/hcom/releases/download/v$hcomVersion/hcom-installer.ps1"
    # Child process: the upstream installer may call exit.
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = 'Tls12'; irm $url | iex"
    $hcom = Join-Path $HOME '.local\bin\hcom.exe'
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $hcom)) { throw "hcom could not be installed from $url" }
}
$found = (& $hcom --version) -join ' '
if ($found -notmatch [regex]::Escape($hcomVersion)) {
    Write-Warning "Found $found. DUO was tested with hcom $hcomVersion; your version was kept."
}

$tools = @('claude', 'codex', 'gemini', 'agy' | Where-Object { Get-Command $_ -ErrorAction SilentlyContinue })
Write-Host "`nAssistants found: $($tools -join ', ')"
if ($tools.Count -lt 2) { Write-Warning 'DUO needs two assistants (claude, codex, gemini or agy), already signed in.' }
Write-Host 'Done. Open a new Claude Code session in your project and type:  /duo test'
Write-Host 'In Codex type:  $duo test'
