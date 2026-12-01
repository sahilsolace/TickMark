
#define MyAppName "TickMark"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "TickMark"
#define MyAppExeName "tickmark.exe"

[Setup]
AppId={{A84C9271-6D38-4F15-9E20-71C4B9D2A631}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}

DefaultDirName={autopf}\TickMark
DefaultGroupName=TickMark

OutputDir=..\dist
OutputBaseFilename=TickMark-Setup-{#MyAppVersion}

SetupIconFile=..\assets\tickmark_logo.ico
UninstallDisplayIcon={app}\tickmark.exe

ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64

PrivilegesRequired=admin

Compression=lzma2
SolidCompression=yes
WizardStyle=modern

DisableProgramGroupPage=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; \
    Description: "Create a Desktop shortcut"; \
    GroupDescription: "Additional shortcuts:"; \
    Flags: unchecked

[Files]
Source: "..\build\windows\x64\runner\Release\*"; \
    DestDir: "{app}"; \
    Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\TickMark"; \
    Filename: "{app}\tickmark.exe"; \
    WorkingDir: "{app}"

Name: "{autodesktop}\TickMark"; \
    Filename: "{app}\tickmark.exe"; \
    WorkingDir: "{app}"; \
    Tasks: desktopicon

[Run]
Filename: "{app}\tickmark.exe"; \
    Description: "Launch TickMark"; \
    Flags: postinstall nowait skipifsilent
