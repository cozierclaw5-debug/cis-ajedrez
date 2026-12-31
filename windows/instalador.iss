; Un solo archivo que instala CIS y lo abre. Lo compila .github/workflows/windows.yml con Inno Setup.
[Setup]
AppId=CIS-Ajedrez
AppName=CIS: ajedrez con Nieve
AppVersion={#Version}
DefaultDirName={autopf}\CIS Ajedrez
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
DisableDirPage=yes
OutputDir=..\build\instalador
OutputBaseFilename=CIS-{#Version}-instalador
SetupIconFile=runner\resources\app_icon.ico
UninstallDisplayIcon={app}\cis.exe
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\CIS Ajedrez"; Filename: "{app}\cis.exe"
Name: "{autodesktop}\CIS Ajedrez"; Filename: "{app}\cis.exe"

[Run]
Filename: "{app}\cis.exe"; Description: "Abrir CIS"; Flags: nowait postinstall skipifsilent
