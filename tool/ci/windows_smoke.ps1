# Plays the sample files in the built app and saves pictures of the screen.
$ErrorActionPreference = 'Stop'
. $PSScriptRoot\ui.ps1
New-Item -ItemType Directory -Force shots | Out-Null
$exe = "$PWD\build\windows\x64\runner\Release\IngUnMedia.exe"
$env:INGUN_DATA = "$env:RUNNER_TEMP\data"; New-Item -ItemType Directory -Force $env:INGUN_DATA | Out-Null
$samples = "$env:RUNNER_TEMP\Samples"; Copy-Item test\samples $samples -Recurse
[IO.File]::WriteAllText("$env:INGUN_DATA\media.json", (@{ folders = @($samples); language = 'th' } | ConvertTo-Json))
function Fail($why) { Shot 'error'; throw $why }
function Front($p) { (New-Object -ComObject WScript.Shell).AppActivate($p.Id) | Out-Null; Start-Sleep 1 }
$p = Start-Process $exe "`"$samples`"" -PassThru
Start-Sleep 12
if ($p.HasExited) { Fail "The app closed with code $($p.ExitCode)" }
Front $p; Shot '1-music'
Start-Sleep 60
$film = (Get-ChildItem $samples -Filter '*.mkv' | Where-Object Length -gt 1MB).FullName
$song = (Get-ChildItem $samples -Filter '*.mp3').FullName
# Started again with a file, it plays that in the window already open.
$again = Start-Process $exe "`"$film`"" -PassThru
Start-Sleep 7; Shot '2-film'
Get-Process IngUnMedia | Format-Table Id, StartTime, CPU, MainWindowHandle, MainWindowTitle, @{ n = 'Threads'; e = { $_.Threads.Count } } | Out-String
if (-not $again.HasExited) {
  $again.Threads | Format-Table Id, ThreadState, WaitReason | Out-String
  Fail 'A second window opened'
}
$title = (Get-Process -Id $p.Id).MainWindowTitle
"Window title: $title"
if ($title -eq 'IngUn Media' -or -not $title) { Fail 'The film did not open' }
Front $p
Keys 'f' 3; Shot '3-full-screen'; Keys '{ESC}' 2; Shot '3-back'
Keys 's' 2; Shot '3-picture'
Start-Process $exe "`"$song`""; Start-Sleep 6; Shot '4-song'
# What Windows itself shows for the media keys.
$seen = powershell -NoProfile -Command @'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$as = [WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
function Wait-For($op, $type) { $t = $as.MakeGenericMethod($type).Invoke($null, @($op)); $t.Wait(10000) | Out-Null; $t.Result }
$m = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
$c = (Wait-For ($m::RequestAsync()) $m).GetCurrentSession()
if ($c) {
  $i = Wait-For ($c.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties, Windows.Media.Control, ContentType = WindowsRuntime])
  "$($c.SourceAppUserModelId) | $($c.GetPlaybackInfo().PlaybackStatus) | title of $($i.Title.Length) letters"
}
'@
"Media keys: $seen"
if ("$seen" -notmatch 'Playing \| title of [1-9]') { Fail 'Windows does not know what plays' }
[Ui]::Press(0, 0xB3); Start-Sleep 2; Shot '4-media-key-pause'
$m = Get-Process -Id $p.Id
"Memory: {0:N0} MB" -f ($m.WorkingSet64 / 1MB)
[Ui]::Press(0, 0xB3); Start-Sleep 1
$a = (Get-Process -Id $p.Id).TotalProcessorTime.TotalSeconds; Start-Sleep 10
"Playing music: {0:N1}% of one processor" -f (((Get-Process -Id $p.Id).TotalProcessorTime.TotalSeconds - $a) * 10)
Front $p; Keys '^l' 3; Shot '5-library'; Keys '^e' 3; Shot '5-equalizer'; [Ui]::Press(17, 0xBC); Start-Sleep 3; Shot '5-settings'
$p.CloseMainWindow() | Out-Null; Start-Sleep 5
if (-not $p.HasExited) { Fail 'The window did not close' }
if ($p.ExitCode) { Fail "Closed with code $($p.ExitCode)" }
python tool/ci/played.py "$env:INGUN_DATA\media.json" $samples
if ($LASTEXITCODE) { Fail 'Some files did not play' }
# Dark, and a file that is not what its name says.
Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize AppsUseLightTheme 0
[IO.File]::WriteAllBytes("$env:RUNNER_TEMP\broken.mp4", (New-Object byte[] 50000))
$p = Start-Process $exe "`"$env:RUNNER_TEMP\broken.mp4`"" -PassThru
Start-Sleep 8; Shot '6-broken'
if ($p.HasExited) { Fail 'A broken file closed the app' }
Start-Process $exe "`"$film`""; Start-Sleep 5; Shot '6-dark-film'
Front $p; Keys '^e' 2; Shot '6-dark-equalizer'
# Songs from the web.
$web = Start-Process python 'tool\ci\web.py', 'serve', "`"$song`"" -PassThru -WindowStyle Hidden
Start-Sleep 3
[IO.File]::WriteAllText("$env:RUNNER_TEMP\web.m3u8", "#EXTM3U`nhttps://localhost:8443/pretender.mp3`nhttps://storage.googleapis.com/exoplayer-test-media-0/play.mp3`n")
Start-Process $exe "`"$env:RUNNER_TEMP\web.m3u8`""; Start-Sleep 12; Shot '7-web'
$p.CloseMainWindow() | Out-Null; Start-Sleep 4
$web | Stop-Process
python tool/ci/web.py check "$env:INGUN_DATA\media.json"
if ($LASTEXITCODE) { Fail 'https' }
Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize AppsUseLightTheme 1
