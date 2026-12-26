param([string]$LaunchScript)

$ErrorActionPreference = 'Stop'
$session = [guid]::Empty
$splitPane = -not [string]::IsNullOrEmpty($env:WT_SESSION)
if ($splitPane -and (-not [guid]::TryParse($env:WT_SESSION, [ref]$session) -or $session -eq [guid]::Empty)) {
    throw 'Duo cannot locate the Codex pane. Start Codex CLI from a Windows Terminal tab.'
}

$terminal = Get-Command wt.exe -CommandType Application -ErrorAction Stop
if ($LaunchScript -and -not (Test-Path -LiteralPath $LaunchScript -PathType Leaf)) {
    throw 'The hcom launch script is missing.'
}

if (-not $splitPane) {
    if ($LaunchScript) {
        & $terminal.Source -w new new-tab powershell.exe -NoProfile -ExecutionPolicy Bypass -File $LaunchScript
        if ($LASTEXITCODE -ne 0) { throw "Windows Terminal could not open the peer window ($LASTEXITCODE)." }
    }
    return
}

Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
Add-Type -Name Desktop -Namespace Duo -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern System.IntPtr GetForegroundWindow();
'@

$desktop = [Windows.Automation.AutomationElement]::RootElement
$windowClass = [Windows.Automation.PropertyCondition]::new(
    [Windows.Automation.AutomationElement]::ClassNameProperty, 'CASCADIA_HOSTING_WINDOW_CLASS')
$windows = $desktop.FindAll([Windows.Automation.TreeScope]::Children, $windowClass)
if ($windows.Count -ne 1) {
    throw 'Duo needs exactly one Windows Terminal window to identify the Codex tab.'
}

$window = $windows.Item(0)
$tabType = [Windows.Automation.PropertyCondition]::new(
    [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::TabItem)
$tabs = $window.FindAll([Windows.Automation.TreeScope]::Descendants, $tabType)
if ($tabs.Count -ne 1 -or $window.Current.NativeWindowHandle -ne [Duo.Desktop]::GetForegroundWindow().ToInt64()) {
    throw 'Duo needs a single identifiable tab with Windows Terminal in focus to split the Codex pane.'
}

if ($LaunchScript) {
    # With one foreground terminal tab, the most-recent window targets that tab.
    & $terminal.Source -w 0 split-pane powershell.exe -NoProfile -ExecutionPolicy Bypass -File $LaunchScript
    if ($LASTEXITCODE -ne 0) { throw "Windows Terminal could not split the pane ($LASTEXITCODE)." }
}
