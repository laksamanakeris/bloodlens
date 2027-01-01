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
$api = Start-Process python -ArgumentList '-I', "$PSScriptRoot\api.py" -PassThru -NoNewWindow
$app = Start-Process $exe -ArgumentList 'demo' -PassThru -RedirectStandardError "$tmp\err" -RedirectStandardOutput "$tmp\out"
Start-Sleep 12
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$b = [Windows.Forms.SystemInformation]::VirtualScreen
$p = New-Object Drawing.Bitmap $b.Width, $b.Height
[Drawing.Graphics]::FromImage($p).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
$p.Save("$out\screen.png")
"look: app running $(!$app.HasExited), exit code $($app.ExitCode), window '$($app.MainWindowTitle)', $([int]($app.WorkingSet64/1MB)) MB"
Get-CimInstance Win32_Process -Filter "Name='kubectl.exe'" | ForEach-Object { "look: kubectl: " + ($_.CommandLine -replace '/[0-9a-f]{32}/', '/SECRET/') }
Get-Content "$tmp\err", "$tmp\out" | ForEach-Object { "look: $_" }
# However the app ends, its kubectl must end too.
if (!$app.HasExited) { Stop-Process $app -Force; Start-Sleep 2 }
"look: kubectl left after the app was killed: $(@(Get-Process kubectl -ErrorAction SilentlyContinue).Count)"
Stop-Process $api -Force
if ($app.ExitCode -notin $null, -1) { throw "The app ended by itself with $($app.ExitCode)" }
