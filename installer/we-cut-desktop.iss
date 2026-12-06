#ifndef BuildDir
  #define BuildDir "..\build\windows\x64\runner\Release"
#endif
#ifndef AppVersion
  #define AppVersion "3.0.0"
#endif
#define AppExe "we_cut.exe"
#define MediaArchive "ffmpeg-n8.1.4-3-gdda796fddf-win64-gpl-8.1.zip"
#define MediaUrl "https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/autobuild-2026-12-05-12-43/" + MediaArchive
#define MediaHash "087c06d4a020bbce39d8834d0aeaa7a4c77f88344a9e10df4657655df25faea8"

[Setup]
AppId={{C38556AF-2C09-4694-8FB3-F59F9085AA57}
AppName=WE CUT Desktop
AppVersion={#AppVersion}
AppPublisher=WE CUT
AppPublisherURL=https://github.com/wesamhassa/we-cut-desktop
DefaultDirName={localappdata}\Programs\WE CUT Desktop
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
MinVersion=10.0.19045
UninstallDisplayIcon={app}\{#AppExe}
WizardStyle=modern
OutputDir=..\build\installer
OutputBaseFilename=WE-CUT-Desktop-Setup-x64
Compression=lzma2
SolidCompression=yes
ArchiveExtraction=full

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#MediaUrl}"; DestDir: "{app}\ffmpeg"; DestName: "{#MediaArchive}"; ExternalSize: 517194392; Hash: "{#MediaHash}"; Flags: external download extractarchive ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\WE CUT Desktop"; Filename: "{app}\{#AppExe}"

[Run]
Filename: "{app}\{#AppExe}"; Description: "Launch WE CUT Desktop"; Flags: nowait postinstall skipifsilent
