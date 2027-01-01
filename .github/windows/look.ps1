# Runs the app against a made-up cluster and takes a picture of it. Nothing real is contacted.
param($exe, $out)
$ErrorActionPreference = 'Stop'
mkdir $out -Force | Out-Null
$exe = (Resolve-Path $exe).Path; $out = (Resolve-Path $out).Path
$tmp = Join-Path $env:RUNNER_TEMP 'look'; mkdir $tmp -Force | Out-Null
$env:BLOODLENS_HOME = $tmp; $env:BLOODLENS_TRACE = '1'; $env:KUBECONFIG = "$tmp\config"
@'
apiVersion: v1
kind: Config
current-context: demo
clusters: [{name: demo, cluster: {server: "http://127.0.0.1:18099"}}]
contexts: [{name: demo, context: {cluster: demo, user: demo}}]
users: [{name: demo, user: {}}]
'@ | Set-Content $env:KUBECONFIG
try { Set-DisplayResolution 1600 1000 -Force } catch { "look: $_" }
# Every icon must be in the font of Windows 11 and in the one of Windows 10.
Add-Type -AssemblyName PresentationCore
foreach ($file in 'SegoeIcons.ttf', 'segmdl2.ttf') {
  if (!(Test-Path "C:\Windows\Fonts\$file")) { "look: no $file here"; continue }
  $font = [Windows.Media.GlyphTypeface]::new("C:\Windows\Fonts\$file")
  $gone = [regex]::Matches((Get-Content -Raw "$PSScriptRoot\..\..\src\host.blood"), '\\u\{([0-9A-F]{4})\}') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique | Where-Object { !$font.CharacterToGlyphMap.ContainsKey([Convert]::ToInt32($_, 16)) }
  "look: icons that $file lacks: $($gone -join ' ')"
}
"look: kubectl alone takes $([int](Measure-Command { kubectl version --client | Out-Null }).TotalMilliseconds) ms, then $([int](Measure-Command { kubectl version --client | Out-Null }).TotalMilliseconds) ms"
$api = Start-Process python -ArgumentList '-I', "$PSScriptRoot\api.py" -PassThru -NoNewWindow
foreach ($n in 1..60) { try { [void](Invoke-RestMethod http://127.0.0.1:18099/version); break } catch { Start-Sleep -Milliseconds 500 } }
$app = Start-Process $exe -ArgumentList 'demo' -PassThru -RedirectStandardError "$tmp\err" -RedirectStandardOutput "$tmp\out"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
function Shot($name) {
  $b = [Windows.Forms.SystemInformation]::VirtualScreen
  $p = New-Object Drawing.Bitmap $b.Width, $b.Height
  [Drawing.Graphics]::FromImage($p).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
  $p.Save("$out\$name.png")
}
function Keys($keys, $wait) { [Windows.Forms.SendKeys]::SendWait($keys); Start-Sleep -Milliseconds $wait }
Start-Sleep 8
[void](New-Object -ComObject WScript.Shell).AppActivate($app.Id); Start-Sleep 1
Shot '1-overview'
Keys '^k' 700; Keys 'pods' 700; Shot '2-palette'
Keys '{ENTER}' 2000; Keys '{DOWN}' 300; Keys '{ENTER}' 2000; Shot '3-pods'
Keys 'l' 3000; Shot '6-logs'
Keys '{ESC}' 500; Keys '^t' 1000; Shot '4-ask'
Keys '{ENTER}' 6000; Keys 'echo aabbccddrrssrr{ENTER}' 500; Keys 'echo aabbccddrrssrr{ENTER}' 500; Keys 'kubectl get pods -n shop{ENTER}' 6000; Shot '5-terminal'
function Cpu($label) { $app.Refresh(); $a = $app.TotalProcessorTime.TotalMilliseconds; Start-Sleep 5; $app.Refresh(); "look: $label uses $([math]::Round(($app.TotalProcessorTime.TotalMilliseconds - $a) / 50, 1))% of a core" }
Cpu 'an idle terminal'; Keys 'exit{ENTER}' 1500; Cpu 'an idle list'
Keys '^+n' 5000; "look: windows after Ctrl+Shift+N: $(@(Get-Process bloodlens).Count)"
Get-Process bloodlens | Where-Object Id -ne $app.Id | Stop-Process -Force; Start-Sleep 1
"look: app running $(!$app.HasExited), exit code $($app.ExitCode), window '$($app.MainWindowTitle)', $([int]($app.WorkingSet64/1MB)) MB"
Get-CimInstance Win32_Process -Filter "Name='kubectl.exe'" | ForEach-Object { "look: kubectl: " + ($_.CommandLine -replace '/[0-9a-f]{32}/', '/SECRET/') }
Get-Content "$tmp\err", "$tmp\out" | ForEach-Object { "look: $_" }
# The same letters into a plain text box, to tell our mistakes from those of SendKeys.
$form = New-Object Windows.Forms.Form; $box = New-Object Windows.Forms.TextBox; $box.Width = 250; $form.Controls.Add($box); $form.TopMost = $true
$form.Show(); $form.Activate(); [void]$box.Focus()
foreach ($n in 1..3) { [Windows.Forms.SendKeys]::SendWait('aabbccddrrssrr '); [Windows.Forms.Application]::DoEvents() }
"look: a plain text box got: $($box.Text)"; $form.Close()
# However the app ends, its kubectl must end too.
if (!$app.HasExited) { Stop-Process $app -Force; Start-Sleep 2 }
"look: kubectl left after the app was killed: $(@(Get-Process kubectl -ErrorAction SilentlyContinue).Count)"
Stop-Process $api -Force
if ($app.ExitCode -notin $null, -1) { throw "The app ended by itself with $($app.ExitCode)" }
