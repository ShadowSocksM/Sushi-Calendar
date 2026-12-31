#define AppName "Sushi Calendar"
#define AppVersion "2.5.125"
[Setup]
AppId={{A0A59356-833B-4F8A-9A39-E83F8418657A}
AppName={#AppName}
AppVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\Sushi Calendar
DefaultGroupName=Sushi Calendar
OutputDir=Release
OutputBaseFilename=Sushi_Calendar_v2.5.125_Setup
SetupIconFile=assets\SushiCalendar.ico
UninstallDisplayIcon={app}\SushiCalendar_v2.5.125.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
CloseApplications=yes
RestartApplications=no
[Files]
Source: "target\release\mr_calendar.exe"; DestDir: "{app}"; DestName: "SushiCalendar_v2.5.125.exe"; Flags: ignoreversion
Source: "assets\fonts\IranNastaliq-License.txt"; DestDir: "{app}"; Flags: ignoreversion
[Icons]
Name: "{group}\Sushi Calendar"; Filename: "{app}\SushiCalendar_v2.5.125.exe"; IconFilename: "{app}\SushiCalendar_v2.5.125.exe"
Name: "{autodesktop}\Sushi Calendar"; Filename: "{app}\SushiCalendar_v2.5.125.exe"; IconFilename: "{app}\SushiCalendar_v2.5.125.exe"; Tasks: desktopicon
[Tasks]
Name: "desktopicon"; Description: "Create Desktop shortcut"
Name: "autostart"; Description: "Start Sushi Calendar with Windows (hidden in Tray)"; Flags: checkedonce
[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "MRCalendar"; ValueType: none; Flags: deletevalue
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "SushiCalendar"; ValueType: none; Flags: deletevalue
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "SushiCalendar"; ValueData: """{app}\SushiCalendar_v2.5.125.exe"" --startup"; Flags: uninsdeletevalue; Tasks: autostart
[Run]
Filename: "{app}\SushiCalendar_v2.5.125.exe"; Description: "Run Sushi Calendar"; Flags: nowait postinstall skipifsilent

[InstallDelete]
Type: files; Name: "{app}\Sushi_Calendar.exe"

; Remove only known obsolete executables in this application's install folder.
Type: files; Name: "{app}\SushiCalendar_v2.5.122.exe"
Type: files; Name: "{app}\SushiCalendar_v2.5.123.exe"
Type: files; Name: "{app}\SushiCalendar_v2.5.124.exe"

[UninstallDelete]
; Leave user notes, configuration and widget preferences intact.
Type: files; Name: "{app}\SushiCalendar_Tray_Debug.log"

[Code]
const
  CalendarMutex = 'Local\SushiCalendar_SingleInstance_v251';
  ShutdownEvent = 'Local\SushiCalendar_Shutdown_v251';
  EventModifyState = 2;

function OpenEventW(dwDesiredAccess: LongWord; bInheritHandle: LongInt; lpName: String): THandle;
  external 'OpenEventW@kernel32.dll stdcall';
function SetEvent(hEvent: THandle): LongInt;
  external 'SetEvent@kernel32.dll stdcall';
function CloseHandle(hObject: THandle): LongInt;
  external 'CloseHandle@kernel32.dll stdcall';

function CloseRunningCalendar: Boolean;
var
  H: THandle;
  I: Integer;
  Signaled: LongInt;
begin
  Result := True;
  if not CheckForMutexes(CalendarMutex) then
    Exit;
  H := OpenEventW(EventModifyState, 0, ShutdownEvent);
  if H <> 0 then
  begin
    Signaled := SetEvent(H);
    CloseHandle(H);
    if Signaled <> 0 then
    begin
      for I := 1 to 70 do
      begin
        if not CheckForMutexes(CalendarMutex) then
          Exit;
        Sleep(100);
      end;
    end;
  end;
  { Old versions have no shutdown event, or the request did not complete.
    Never force-kill them, and do not install/uninstall a running instance. }
  Result := not CheckForMutexes(CalendarMutex);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if not CloseRunningCalendar then
    Result := 'Sushi Calendar is still running. Right-click the tray icon, choose Exit, then try again.';
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    if not CloseRunningCalendar then
    begin
      SuppressibleMsgBox('Close Sushi Calendar from the tray before installing.', mbError, MB_OK, IDOK);
      Abort;
    end;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if (CurUninstallStep = usAppMutexCheck) or (CurUninstallStep = usUninstall) then
  begin
    if not CloseRunningCalendar then
    begin
      SuppressibleMsgBox('Sushi Calendar is still running. Close it from the tray, then uninstall again.', mbError, MB_OK, IDOK);
      Abort;
    end;
  end;
end;
