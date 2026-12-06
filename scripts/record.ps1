param([string]$Scenario, [int]$Seconds = 50)
$ErrorActionPreference = "Continue"
New-Item -ItemType Directory -Force out | Out-Null
Add-Type -AssemblyName System.Windows.Forms
$b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
"screen: $($b.Width)x$($b.Height)" | Tee-Object out\screen.txt
$ff = Start-Process ffmpeg -ArgumentList "-y -f gdigrab -framerate 8 -draw_mouse 1 -i desktop -t $Seconds -c:v libx264 -preset ultrafast -crf 32 -pix_fmt yuv420p -vf scale=1280:-2 out\$Scenario.mp4" -PassThru -RedirectStandardError out\ffmpeg.log -NoNewWindow
Start-Sleep 3
$ahk = (Get-Command AutoHotkey64.exe -ErrorAction SilentlyContinue).Source
if (-not $ahk) { $ahk = "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" }
$d = Start-Process $ahk -ArgumentList "scripts\type.ahk $Scenario" -WorkingDirectory (Get-Location) -PassThru
$d.WaitForExit(60000) | Out-Null
if (-not $d.HasExited) { "driver still running after 60s" ; Stop-Process -Id $d.Id -Force }
Start-Sleep 2
$ff.WaitForExit(($Seconds + 10) * 1000) | Out-Null
if (Test-Path result_text.txt) { Copy-Item result_text.txt out\result_text.txt; Get-Content out\result_text.txt }
