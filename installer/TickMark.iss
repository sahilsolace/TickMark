
#define MyAppName "TickMark"
#define MyAppVersion "1.0.1"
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
        ; Flutter Windows release files
        Source: "..\build\windows\x64\runner\Release\*"; \
    DestDir: "{app}"; \
    Flags: ignoreversion recursesubdirs createallsubdirs

        ; Microsoft Visual C++ Redistributable x64
        Source: "redist\vc_redist.x64.exe"; \
    DestDir: "{tmp}"; \
    Flags: deleteafterinstall

        [Icons]
        ; Start Menu shortcut
        Name: "{autoprograms}\TickMark"; \
    Filename: "{app}\tickmark.exe"; \
    WorkingDir: "{app}"

        ; Desktop shortcut
        Name: "{autodesktop}\TickMark"; \
    Filename: "{app}\tickmark.exe"; \
    WorkingDir: "{app}"; \
    Tasks: desktopicon

        [Run]
        ; Install Microsoft Visual C++ Runtime
        Filename: "{tmp}\vc_redist.x64.exe"; \
    Parameters: "/install /quiet /norestart"; \
    StatusMsg: "Installing Microsoft Visual C++ Runtime..."; \
    Flags: waituntilterminated

        ; Launch TickMark
        Filename: "{app}\tickmark.exe"; \
    Description: "Launch TickMark"; \
    Flags: postinstall nowait skipifsilent
