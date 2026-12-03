; Instalador do Windows (Inno Setup 6). O workflow passa:
;   /DVersao=X.Y.Z  /DOrigem=<pasta do build>  /DSaida=<pasta do .exe>
; Instala só para o usuário, sem pedir administrador. Os dados ficam em
; %APPDATA%\StudyBuddy e sobrevivem a atualizações e à desinstalação.

[Setup]
AppId={{D432AFBF-5424-4E3E-9F7B-005DDB62F9EE}
AppName=StudyBuddy
AppVersion={#Versao}
AppVerName=StudyBuddy {#Versao}
AppPublisher=gdsh.xyz
AppPublisherURL=https://github.com/imgodes/StudyBuddy
AppSupportURL=https://github.com/imgodes/StudyBuddy/issues
AppUpdatesURL=https://github.com/imgodes/StudyBuddy/releases
VersionInfoVersion={#Versao}
DefaultDirName={localappdata}\Programs\StudyBuddy
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#Saida}
OutputBaseFilename=StudyBuddy-windows-x64-setup
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\studybuddy.exe
UninstallDisplayName=StudyBuddy
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Tasks]
Name: "atalho"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#Origem}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; Uma atualização não deixa arquivos da versão anterior para trás.
Type: filesandordirs; Name: "{app}\data"

[Icons]
Name: "{autoprograms}\StudyBuddy"; Filename: "{app}\studybuddy.exe"
Name: "{autodesktop}\StudyBuddy"; Filename: "{app}\studybuddy.exe"; Tasks: atalho

[Run]
; Sem "skipifsilent": na atualização silenciosa, o app abre sozinho no fim.
Filename: "{app}\studybuddy.exe"; Description: "{cm:LaunchProgram,StudyBuddy}"; Flags: nowait postinstall
