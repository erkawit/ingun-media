; Inno Setup script. Build: iscc /DAppVersion=1.0.0 installer\ingun.iss
;
; Double-clicked, it unpacks the app to a temporary folder and starts it with
; --setup. The app then shows the installer (lib/setup) and runs this program
; again with /VERYSILENT for the actual work. Silent installs skip the screens,
; and /CLASSIC=1 shows Inno Setup's own.
#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
[Setup]
AppId={{199D62D2-1FC2-4553-AC06-5BADB55EDD5D}
AppName=IngUn Media
AppVersion={#AppVersion}
UninstallDisplayName=IngUn Media
AppPublisher=IngUn
DefaultDirName={autopf}\IngUn Media
DisableProgramGroupPage=yes
; Installs for the current user without administrator rights by default.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=commandline
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
OutputDir=..\dist
OutputBaseFilename=IngUn-Media-Setup
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\IngUnMedia.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
WizardImageFile=wizard.bmp
WizardSmallImageFile=wizard-small.bmp
DisableWelcomePage=no
CloseApplications=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"
Name: "associate"; Description: "Offer IngUn Media for music and video files"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{autoprograms}\IngUn Media"; Filename: "{app}\IngUnMedia.exe"; AppUserModelID: "IngUn.Media"
Name: "{autodesktop}\IngUn Media"; Filename: "{app}\IngUnMedia.exe"; AppUserModelID: "IngUn.Media"; Tasks: desktopicon

[Run]
; Which files it opens is known to the app alone (windows/runner/default.cpp).
Filename: "{app}\IngUnMedia.exe"; Parameters: "--register"; Flags: runhidden waituntilterminated; Tasks: associate; Check: not IsAdminInstallMode
Filename: "{app}\IngUnMedia.exe"; Parameters: "--register-all"; Flags: runhidden waituntilterminated; Tasks: associate; Check: IsAdminInstallMode
Filename: "{app}\IngUnMedia.exe"; Description: "{cm:LaunchProgram,IngUn Media}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{app}\IngUnMedia.exe"; Parameters: "--unregister"; Flags: runhidden waituntilterminated; RunOnceId: "Types"
Filename: "{app}\IngUnMedia.exe"; Parameters: "--unregister-all"; Flags: runhidden waituntilterminated; RunOnceId: "TypesAll"; Check: IsAdminInstallMode

[Code]
const
  UninstallKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{199D62D2-1FC2-4553-AC06-5BADB55EDD5D}_is1';

var
  LastPercent: Integer;

function InitializeSetup: Boolean;
var
  Ui, Dir, Old, All, Auto: String;
  Code: Integer;
begin
  Result := True;
  LastPercent := -1;
  if WizardSilent or (ExpandConstant('{param:classic|0}') = '1') then
    Exit;
  Dir := ExpandConstant('{autopf}\IngUn Media');
  Old := '0';
  All := '0';
  if RegQueryStringValue(HKCU, UninstallKey, 'InstallLocation', Dir) then
    Old := '1'
  else if RegQueryStringValue(HKLM, UninstallKey, 'InstallLocation', Dir) then
  begin
    Old := '1';
    All := '1';
  end;
  { The app's own update: no press needed. }
  Auto := '';
  if ExpandConstant('{param:auto|0}') = '1' then
    Auto := ' --auto';
  Dir := RemoveBackslashUnlessRoot(Dir);
  try
    ExtractTemporaryFiles('{app}\*');
    Ui := ExpandConstant('{tmp}') + '\{app}';
    if Exec(Ui + '\IngUnMedia.exe', '--setup "--exe=' + ExpandConstant('{srcexe}') + '" "--dir=' + Dir + '" --old=' + Old + ' --all=' + All + Auto,
        ExpandConstant('{src}'), SW_SHOW, ewWaitUntilTerminated, Code) and (Code = 0) then
      Result := False;
  except
    Log('Own screens failed: ' + GetExceptionMessage);
  end;
  { If the screens could not run, Inno Setup's own take over. }
end;

procedure CurInstallProgressChanged(CurProgress, MaxProgress: Integer);
var
  Name: String;
  Percent: Integer;
begin
  Name := ExpandConstant('{param:progressfile|}');
  if (Name = '') or (MaxProgress <= 0) then
    Exit;
  Percent := Round(CurProgress * 100.0 / MaxProgress);
  if Percent <> LastPercent then
  begin
    LastPercent := Percent;
    SaveStringToFile(Name, IntToStr(Percent), False);
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Name: String;
begin
  Name := ExpandConstant('{param:progressfile|}');
  if (CurStep = ssPostInstall) and (Name <> '') then
    SaveStringsToUTF8FileWithoutBOM(Name + '.dir', [ExpandConstant('{app}')], False);
end;
