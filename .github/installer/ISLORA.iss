; Установщик ISLORA (Inno Setup 6.3+). Собирается в GitHub Actions (см. .github/workflows/installer.yml).

#define MyAppName "ISLORA"
#define MyAppVersion "@VERSION@"
#define MyAppPublisher "Олександр Коханчук"
#define MyAppURL "https://github.com/VizitSpace/islora"
#define MyAppExe "ISLORA.exe"

[Setup]
; НЕ МЕНЯТЬ: по этому номеру установщик узнаёт, что ставит обновление поверх старой версии.
AppId={{6C2E9A41-3F7B-4D8E-A1C5-9B0E2F7D4A63}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
AppCopyright=© 2026 Олександр Коханчук
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=ISLORA Setup
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible or arm64 or x86compatible
ArchitecturesInstallIn64BitMode=x64compatible or arm64
MinVersion=10.0.17763
LicenseFile=EULA.txt
SetupIconFile=islora.ico
UninstallDisplayIcon={app}\{#MyAppExe}
UninstallDisplayName={#MyAppName}
OutputDir=Output
OutputBaseFilename=ISLORA_Setup_{#MyAppVersion}
Compression=lzma2/ultra
SolidCompression=yes
WizardStyle=modern
ShowLanguageDialog=yes
UsePreviousLanguage=no
CloseApplications=force

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "ukrainian"; MessagesFile: "compiler:Languages\Ukrainian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
russian.DeleteData=Удалить также настройки ISLORA?%n%n%1
ukrainian.DeleteData=Видалити також налаштування ISLORA?%n%n%1
english.DeleteData=Also delete ISLORA's settings?%n%n%1
russian.DesktopIcon=Создать ярлык на рабочем столе
ukrainian.DesktopIcon=Створити ярлик на робочому столі
english.DesktopIcon=Create a desktop shortcut

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopIcon}"; Flags: unchecked

[Files]
Source: "x64\ISLORA.exe"; DestDir: "{app}"; Flags: ignoreversion; Check: UseX64
Source: "arm64\ISLORA.exe"; DestDir: "{app}"; Flags: ignoreversion; Check: UseArm64
Source: "x86\ISLORA.exe"; DestDir: "{app}"; Flags: ignoreversion; Check: UseX86
Source: "EULA.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "THIRD_PARTY_NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "PRIVACY.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\ISLORA"; ValueType: string; ValueName: "Language"; ValueData: "{code:LangCode}"; Flags: uninsdeletekey; Check: not WizardSilent
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "ISLORA"; ValueType: none; Flags: dontcreatekey uninsdeletevalue

[Run]
Filename: "{app}\{#MyAppExe}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\{#MyAppExe}"; Parameters: "--quiet"; Flags: nowait; Check: WizardSilent

[Code]
// Which ISLORA.exe to install: the native one for ARM64, x64, or 32-bit x86.
function UseArm64(): Boolean;
begin
  Result := IsArm64;
end;

function UseX64(): Boolean;
begin
  Result := IsX64Compatible and (not IsArm64);
end;

function UseX86(): Boolean;
begin
  Result := (not IsX64Compatible) and (not IsArm64);
end;

function LangCode(Param: String): String;
begin
  if ActiveLanguage = 'ukrainian' then Result := 'uk'
  else if ActiveLanguage = 'english' then Result := 'en'
  else Result := 'ru';
end;

procedure StopApp();
var
  code: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM {#MyAppExe}', '', SW_HIDE, ewWaitUntilTerminated, code);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  StopApp();
  Result := '';
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  dataDir: String;
begin
  if CurUninstallStep = usUninstall then
    StopApp()
  else if CurUninstallStep = usPostUninstall then
  begin
    dataDir := ExpandConstant('{userappdata}\ISLORA');
    if (not UninstallSilent()) and DirExists(dataDir) then
      if MsgBox(FmtMessage(CustomMessage('DeleteData'), [dataDir]), mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
      begin
        DelTree(dataDir, True, True, True);
        DelTree(ExpandConstant('{localappdata}\ISLORA'), True, True, True);
      end;
  end;
end;
