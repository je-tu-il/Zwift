; Compiler : installeur\compiler.bat   ->   installeur\sortie\ZwiftOffline-Setup.exe
#define Racine ".."
#define Source Racine + "\zwift-offline-master\zwift-offline-master"
#define Ps "{sys}\WindowsPowerShell\v1.0\powershell.exe"
#define Args "-NoProfile -ExecutionPolicy Bypass -File """"{app}\zoffline.ps1"""" -Action "

[Setup]
AppId={{6B0E2C1D-6C43-4C0B-9E57-2F6B7E3A9C11}
AppName=Zwift Offline
AppVersion=1.0.165303
AppPublisher=je-tu-il (serveur zoffline, licence AGPL-3.0)
DefaultDirName={autopf}\Zwift Offline
DisableProgramGroupPage=yes
DefaultGroupName=Zwift Offline
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible
LicenseFile={#Source}\LICENSE
OutputDir=sortie
OutputBaseFilename=ZwiftOffline-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Dirs]
; Les progrès du joueur sont écrits ici, sans droits administrateur
Name: "{commonappdata}\ZwiftOffline"; Permissions: users-modify; Flags: uninsneveruninstall

[Files]
Source: "{#Racine}\zoffline_1.0.165303.exe"; DestDir: "{commonappdata}\ZwiftOffline"; Flags: ignoreversion
Source: "zoffline.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "zoffline-cert.pem"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Source}\LICENSE"; DestDir: "{app}"; DestName: "LICENCE-zoffline.txt"; Flags: ignoreversion
; Kit sans Internet : copie personnelle du jeu et des progrès, posée à côté du Setup
Source: "{src}\Zwift\*"; DestDir: "{commonpf32}\Zwift"; Flags: external recursesubdirs createallsubdirs skipifsourcedoesntexist uninsneveruninstall onlyifdoesntexist
Source: "{src}\storage\*"; DestDir: "{commonappdata}\ZwiftOffline\storage"; Flags: external recursesubdirs createallsubdirs skipifsourcedoesntexist uninsneveruninstall onlyifdoesntexist

[Icons]
Name: "{autodesktop}\Zwift Offline"; Filename: "{#Ps}"; Parameters: "-WindowStyle Hidden {#Args}jouer"; IconFilename: "{commonpf32}\Zwift\ZwiftApp.exe"
Name: "{group}\Zwift Offline"; Filename: "{#Ps}"; Parameters: "-WindowStyle Hidden {#Args}jouer"; IconFilename: "{commonpf32}\Zwift\ZwiftApp.exe"
Name: "{group}\Activer le mode hors-ligne"; Filename: "{#Ps}"; Parameters: "{#Args}activer"; AfterInstall: RunAsAdmin('{group}\Activer le mode hors-ligne.lnk')
Name: "{group}\Revenir à Zwift en ligne"; Filename: "{#Ps}"; Parameters: "{#Args}desactiver"; AfterInstall: RunAsAdmin('{group}\Revenir à Zwift en ligne.lnk')
Name: "{group}\Désinstaller"; Filename: "{uninstallexe}"

[Run]
Filename: "{src}\ZwiftSetup.exe"; Description: "Installer Zwift (Internet requis)"; Check: NeedsGame; StatusMsg: "Installation de Zwift..."
Filename: "{#Ps}"; Parameters: "{#Args}activer"; StatusMsg: "Configuration du mode hors-ligne..."; Flags: runhidden

[UninstallRun]
Filename: "{#Ps}"; Parameters: "{#Args}desactiver -Silencieux"; Flags: runhidden; RunOnceId: "zofflineOff"

[Code]
function NeedsGame: Boolean;
begin
  Result := FileExists(ExpandConstant('{src}\ZwiftSetup.exe'))
    and not FileExists(ExpandConstant('{commonpf32}\Zwift\ZwiftApp.exe'));
end;

// Octet 21 du raccourci, bit 32 : « Exécuter en tant qu'administrateur »
procedure RunAsAdmin(Link: String);
var B: AnsiString; F: String;
begin
  F := ExpandConstant(Link);
  if LoadStringFromFile(F, B) and (Length(B) > 22) then
  begin
    B[22] := Chr(Ord(B[22]) or 32);
    SaveStringToFile(F, B, False);
  end;
end;
