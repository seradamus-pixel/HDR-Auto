$ErrorActionPreference = 'Stop'
[void][System.Reflection.Assembly]::LoadWithPartialName('System.Windows.Forms')

$startup = [Environment]::GetFolderPath('Startup')
$shortcutPath = Join-Path $startup 'HDR-Auto.lnk'
$launcherPath = Join-Path $PSScriptRoot 'Uruchom-HDR-Auto.cmd'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $launcherPath
$shortcut.WorkingDirectory = $PSScriptRoot
$shortcut.Description = 'Automatyczne przełączanie HDR podczas odtwarzania'
$shortcut.Save()

[System.Windows.Forms.MessageBox]::Show(
    "HDR-Auto został dodany do autostartu.`nAplikacja uruchomi się po następnym logowaniu.",
    'HDR-Auto',
    [System.Windows.Forms.MessageBoxButtons]::OK,
    [System.Windows.Forms.MessageBoxIcon]::Information
) | Out-Null

& $launcherPath
