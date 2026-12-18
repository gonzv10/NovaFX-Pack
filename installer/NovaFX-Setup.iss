; NovaFX Pack - instalador para Windows (Inno Setup 6)
; GitHub Actions lo compila con: ISCC.exe /DAppVersion=x.y.z installer\NovaFX-Setup.iss

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
AppId={{7C1B4E1A-6F7E-4C3B-9C55-4E0F1D9A2B11}
AppName=NovaFX Pack
AppVersion={#AppVersion}
AppVerName=NovaFX Pack {#AppVersion}
AppPublisher=gonzv10
AppPublisherURL=https://github.com/gonzv10/NovaFX-Pack
AppSupportURL=https://github.com/gonzv10/NovaFX-Pack/issues
AppUpdatesURL=https://github.com/gonzv10/NovaFX-Pack/releases
DefaultDirName={autopf}\NovaFX Pack
DefaultGroupName=NovaFX Pack
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
WizardStyle=modern
Compression=lzma2
SolidCompression=yes
OutputDir=..\dist
OutputBaseFilename=NovaFX-Setup-{#AppVersion}
UninstallDisplayName=NovaFX Pack
VersionInfoVersion={#AppVersion}
VersionInfoDescription=NovaFX Pack - los mejores plugins gratis de OBS

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Messages]
es.WelcomeLabel2=Esto instala NovaFX Pack: los mejores plugins gratis de OBS, descargados directo desde sus autores, más el menú NovaFX dentro de OBS.%n%nCierra OBS antes de continuar. Necesitas conexión a internet.

[Files]
Source: "..\scripts\*"; DestDir: "{app}\scripts"; Flags: ignoreversion
Source: "..\plugins.json"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\CREDITS.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Desinstalar NovaFX Pack"; Filename: "{uninstallexe}"

[UninstallRun]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""{app}\scripts\uninstall.ps1"" -Todo -SinPreguntas"; WorkingDir: "{app}"; RunOnceId: "QuitarPluginsNovaFX"; Flags: runhidden waituntilterminated

[Code]
const
  MinutosMaximos = 15;

function ObsAbierto: Boolean;
var
  Codigo: Integer;
begin
  { find devuelve 0 si encontró obs64.exe en la lista de procesos }
  Result := Exec(ExpandConstant('{cmd}'), '/C tasklist /FI "IMAGENAME eq obs64.exe" /NH | find /I "obs64.exe"',
                 '', SW_HIDE, ewWaitUntilTerminated, Codigo) and (Codigo = 0);
end;

function EsperarObsCerrado: Boolean;
begin
  Result := True;
  while ObsAbierto do
  begin
    if MsgBox('OBS está abierto. Ciérralo para continuar (tus escenas no se pierden).' + #13#10#13#10 +
              'Cuando lo hayas cerrado, presiona Aceptar.', mbInformation, MB_OKCANCEL) = IDCANCEL then
    begin
      Result := False;
      Exit;
    end;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if not EsperarObsCerrado then
    Result := 'Cierra OBS y vuelve a abrir el instalador.';
end;

function InitializeUninstall: Boolean;
begin
  Result := EsperarObsCerrado;
end;

{ Lee la última línea que empieza con Prefijo; devuelve '' si no hay. }
function UltimaLinea(Lineas: TArrayOfString; Prefijo: String): String;
var
  I: Integer;
begin
  Result := '';
  for I := GetArrayLength(Lineas) - 1 downto 0 do
    if Pos(Prefijo, Lineas[I]) = 1 then
    begin
      Result := Copy(Lineas[I], Length(Prefijo) + 1, MaxInt);
      Exit;
    end;
end;

procedure InstalarPlugins;
var
  Pagina: TOutputProgressWizardPage;
  Progreso, Total, Actual, Fin, Fallo: String;
  Lineas: TArrayOfString;
  Codigo, N, I, Espacio, Pasos: Integer;
begin
  Progreso := ExpandConstant('{tmp}\novafx-progreso.txt');
  DeleteFile(Progreso);
  Pagina := CreateOutputProgressPage('Instalando los plugins',
    'NovaFX descarga cada plugin desde la página oficial de su autor. Puede tardar unos minutos.');
  Pagina.Show;
  try
    Pagina.SetText('Preparando...', '');
    Pagina.SetProgress(0, 1);
    if not Exec('powershell.exe',
      '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + ExpandConstant('{app}\scripts\install.ps1') +
      '" -Perfil completo -ArchivoProgreso "' + Progreso + '"',
      ExpandConstant('{app}'), SW_HIDE, ewNoWait, Codigo) then
    begin
      MsgBox('No se pudo iniciar la instalación de los plugins.', mbError, MB_OK);
      Exit;
    end;

    N := 0;
    Fin := '';
    Fallo := '';
    Pasos := MinutosMaximos * 60 * 4;
    for I := 1 to Pasos do
    begin
      Sleep(250);
      if LoadStringsFromFile(Progreso, Lineas) then
      begin
        Total := UltimaLinea(Lineas, 'TOTAL ');
        if Total <> '' then N := StrToIntDef(Total, 0);
        Actual := UltimaLinea(Lineas, 'PLUGIN ');
        if (Actual <> '') and (N > 0) then
        begin
          Espacio := Pos(' ', Actual);
          Pagina.SetText('Instalando ' + Copy(Actual, Espacio + 1, MaxInt) + '...',
            'Plugin ' + Copy(Actual, 1, Espacio - 1) + ' de ' + IntToStr(N));
          Pagina.SetProgress(StrToIntDef(Copy(Actual, 1, Espacio - 1), 0) - 1, N);
        end;
        Fallo := UltimaLinea(Lineas, 'FALLO ');
        Fin := UltimaLinea(Lineas, 'FIN ');
        if (Fin <> '') or (Fallo <> '') then Break;
      end;
      Pagina.SetProgress(Pagina.ProgressBar.Position, Pagina.ProgressBar.Max); { mantiene viva la ventana }
    end;

    if Fallo <> '' then
      MsgBox('No se pudieron instalar los plugins:' + #13#10 + Fallo + #13#10#13#10 +
             'Hay más detalles en C:\ProgramData\NovaFX\instalador.log', mbError, MB_OK)
    else if Fin = '' then
      MsgBox('La instalación de los plugins está tardando demasiado. Revisa tu conexión y vuelve a abrir el instalador.' + #13#10 +
             'Detalles en C:\ProgramData\NovaFX\instalador.log', mbError, MB_OK)
    else if Copy(Fin, 1, 2) <> '0 ' then
      MsgBox('Se instaló NovaFX, pero algunos plugins fallaron: ' + Copy(Fin, Pos(' ', Fin) + 1, MaxInt) + #13#10#13#10 +
             'Puedes volver a abrir el instalador para reintentarlos. Detalles en C:\ProgramData\NovaFX\instalador.log',
             mbInformation, MB_OK);
  finally
    Pagina.Hide;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    InstalarPlugins;
end;
