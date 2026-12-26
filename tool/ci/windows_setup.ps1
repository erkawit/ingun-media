# Uses the installer as a person does, then again over the installed copy.
$ErrorActionPreference = 'Stop'
. $PSScriptRoot\ui.ps1
New-Item -ItemType Directory -Force shots | Out-Null
# Nothing in the way until windows_update.ps1.
$env:INGUN_UPDATES = 'off'
$app = "$env:LOCALAPPDATA\Programs\IngUn Media\IngUnMedia.exe"
$theme = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
function Fail($why) { Shot 'setup-error'; Get-ChildItem $env:TEMP -Recurse -Filter '*.txt' -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }; throw $why }
function Screen { Get-Process IngUnMedia -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 -and $_.Path -ne $app } | Select-Object -First 1 }
function Same($where) {
  foreach ($f in 'IngUnMedia.exe', 'flutter_windows.dll', 'data\app.so') {
    if ((Get-FileHash "$PWD\build\windows\x64\runner\Release\$f").Hash -ne (Get-FileHash (Join-Path (Split-Path $app) $f)).Hash) { return $false }
  }
  $true
}
function Setup($name, $light) {
  $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'IngUn Media.lnk'
  Remove-Item $lnk -ErrorAction SilentlyContinue
  Set-ItemProperty $theme AppsUseLightTheme $light
  $setup = Start-Process dist\IngUn-Media-Setup.exe -PassThru
  $t = [Diagnostics.Stopwatch]::StartNew()
  while (-not (Screen) -and $t.Elapsed.TotalSeconds -lt 40) { Start-Sleep -Milliseconds 200 }
  $ui = Screen
  if (-not $ui) { Fail 'The installer did not appear' }
  "Installer on screen after {0:N1} s, from {1}" -f $t.Elapsed.TotalSeconds, $ui.Path
  Start-Sleep 5
  (New-Object -ComObject WScript.Shell).AppActivate($ui.Id) | Out-Null
  Start-Sleep 1; Shot "$name-1-welcome"
  [Ui]::Press(0, 13)
  Start-Sleep -Milliseconds 1200; Shot "$name-2-installing"
  # The machine draws the screens without a graphics card, which slows the rest down.
  $t.Restart()
  while (-not (Test-Path $lnk) -and $t.Elapsed.TotalSeconds -lt 120) { Start-Sleep 1 }
  "Copied after {0:N0} s" -f $t.Elapsed.TotalSeconds
  Start-Sleep 10; Shot "$name-3-done"
  if (-not (Test-Path $app)) { Fail 'Nothing was installed' }
  if (-not (Test-Path $lnk)) { Fail 'No shortcut on the desktop' }
  [Ui]::Press(0, 13); Start-Sleep 7
  $p = Get-Process IngUnMedia -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $app }
  if (-not $p) { Fail 'The installed app did not open' }
  if (-not $setup.HasExited) { Fail 'The installer is still running' }
  Shot "$name-4-opened"
  if (-not (Same)) { Fail 'The installed files are not the new ones' }
  $p | Stop-Process
  Start-Sleep 1
}
Setup 'setup' 1
Setup 'setup-dark' 0
Set-ItemProperty $theme AppsUseLightTheme 1
# Over a copy with other contents, while that is open.
foreach ($f in $app, (Join-Path (Split-Path $app) 'data\app.so')) { [IO.File]::AppendAllText($f, 'old') }
if (Same) { Fail 'The changed copy looks the same' }
$running = Start-Process $app -PassThru; Start-Sleep 8
if ($running.HasExited) { Fail 'The changed copy did not start' }
Setup 'setup-over-same' 1
if (-not $running.HasExited) { Fail 'The changed copy is still open' }

& $PSScriptRoot\windows_update.ps1

# Offered for music and videos, and gone again after uninstalling.
$app = "$env:LOCALAPPDATA\Programs\IngUn Media\IngUnMedia.exe"
$with = 'HKCU:\Software\Classes\.mkv\OpenWithProgids'
if (-not ((Get-Item $with -ErrorAction SilentlyContinue).Property -contains 'IngUnMedia.Video')) { Fail 'Not offered for videos' }
$caps = (Get-ItemProperty HKCU:\Software\RegisteredApplications).'IngUn Media'
if (-not $caps) { Fail 'Not in the list of default apps' }
"Files offered: $((Get-Item "HKCU:\$caps\FileAssociations").Property.Count)"
Start-Process "ms-settings:defaultapps?registeredAppUser=IngUn%20Media"; Start-Sleep 8; Shot 'default-apps'
Get-Process SystemSettings -ErrorAction SilentlyContinue | Stop-Process -Force
# Opened the way a double-click opens it.
$samples = "$env:RUNNER_TEMP\Samples"
$film = (Get-ChildItem $samples -Filter '*.mkv' | Where-Object Length -gt 1MB).FullName
$open = (Get-ItemProperty 'HKCU:\Software\Classes\IngUnMedia.Video\shell\open\command').'(default)'
"Command: $open"
if ($open -ne "`"$app`" `"%1`"") { Fail 'The command is wrong' }
Start-Process "$(Split-Path $app)\unins000.exe" '/VERYSILENT /SUPPRESSMSGBOXES' -Wait
for ($i = 0; (Test-Path $app) -and $i -lt 30; $i++) { Start-Sleep 1 }
if (Test-Path $app) { Fail 'Not uninstalled' }
if ((Get-Item $with -ErrorAction SilentlyContinue).Property -contains 'IngUnMedia.Video') { Fail 'File types were left behind' }
if ((Get-ItemProperty HKCU:\Software\RegisteredApplications -ErrorAction SilentlyContinue).'IngUn Media') { Fail 'The list of default apps still has it' }
if (Test-Path HKCU:\Software\Classes\IngUnMedia.Video) { Fail 'Its own keys were left behind' }
'Installed, replaced while open, offered for files, and removed'
