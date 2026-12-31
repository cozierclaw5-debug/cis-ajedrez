New-Item -ItemType Directory cap -Force | Out-Null
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace W -Name M -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y); [DllImport("user32.dll")] public static extern void mouse_event(int f,int x,int y,int d,int e);'
function Foto($n) { $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i=New-Object System.Drawing.Bitmap $b.Width,$b.Height; $g=[System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0,0,0,0,$i.Size); $i.Save("$PWD/cap/$n.png") }
$exe=(Get-ChildItem *-instalador.exe).FullName
$p=Start-Process $exe -PassThru; Start-Sleep 8; Foto 'w1-instalador'
Get-Process | Where-Object { $_.ProcessName -like 'CIS-*' } | Stop-Process -Force; Start-Sleep 2
$p=Start-Process $exe -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -PassThru -Wait; "Instalador: $($p.ExitCode)"
Foto 'w2-escritorio'
$app=Get-ChildItem "$env:LOCALAPPDATA\Programs","$env:ProgramFiles" -Recurse -Filter cis.exe -ErrorAction SilentlyContinue | Select-Object -First 1
"App: $($app.FullName)"
$a=Start-Process $app.FullName -PassThru; Start-Sleep 25; Foto 'w3-abierta'
"Sigue abierta: $(-not $a.HasExited)"
Get-ChildItem "$env:APPDATA\org.dominiototal" -Recurse -Depth 2 | ForEach-Object FullName
if ($a.HasExited) { exit 1 }
