New-Item -ItemType Directory cap -Force | Out-Null
Set-DisplayResolution -Width 1920 -Height 1080 -Force; Start-Sleep 2
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace W -Name M -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y); [DllImport("user32.dll")] public static extern void mouse_event(int f,int x,int y,int d,int e); [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h,int x,int y,int w,int hh,bool r); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
[W.M]::SetProcessDPIAware() | Out-Null
function Foto($n) { $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i=New-Object System.Drawing.Bitmap $b.Width,$b.Height; $g=[System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0,0,0,0,$i.Size); $i.Save("$PWD/cap/$n.png") }
function Clic($x,$y) { [W.M]::SetCursorPos($x,$y)|Out-Null; Start-Sleep -m 200; [W.M]::mouse_event(2,0,0,0,0); Start-Sleep -m 80; [W.M]::mouse_event(4,0,0,0,0); Start-Sleep 3 }
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 2
$exe=(Get-ChildItem *-instalador.exe).FullName
Start-Process $exe; Start-Sleep 8; Foto 'w1-instalador'
Get-Process | Where-Object { $_.ProcessName -like 'CIS-*' } | Stop-Process -Force; Start-Sleep 2
$p=Start-Process $exe -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -PassThru -Wait
Foto 'w2-escritorio'
$app=(Get-ChildItem "$env:LOCALAPPDATA\Programs" -Recurse -Filter cis.exe | Select-Object -First 1).FullName
$a=Start-Process $app -PassThru; Start-Sleep 15; $a.Refresh()
[W.M]::MoveWindow($a.MainWindowHandle,240,60,1440,900,$true)|Out-Null; [W.M]::SetForegroundWindow($a.MainWindowHandle)|Out-Null; Start-Sleep 3; Foto 'w3-bienvenida'
. ./g/pasos.ps1
"Sigue abierta: $(-not $a.HasExited)"
if ($a.HasExited) { exit 1 }
