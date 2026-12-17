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
es.WelcomeLabel2=Esto instala NovaFX Pack: los mejores plugins gratis de OBS, descargados directo desde sus autores, más el menú NovaFX dentro de OBS.%n%nCierra OBS antes de continuar.

[Files]
Source: "..\scripts\*"; DestDir: "{app}\scripts"; Flags: ignoreversion
Source: "..\plugins.json"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\CREDITS.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Actualizar plugins de NovaFX"; Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\scripts\install.ps1"" -Actualizar -PausaAlFinal"; WorkingDir: "{app}"
Name: "{group}\Agregar o quitar plugins de NovaFX"; Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\scripts\install.ps1"" -PausaAlFinal"; WorkingDir: "{app}"
Name: "{group}\Desinstalar NovaFX Pack"; Filename: "{uninstallexe}"

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\scripts\install.ps1"" {code:ArgumentosPerfil} -PausaAlFinal"; WorkingDir: "{app}"; StatusMsg: "Descargando e instalando los plugins (se abre una ventana con el avance)..."; Flags: waituntilterminated

[UninstallRun]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\scripts\uninstall.ps1"" -Todo -SinPreguntas"; WorkingDir: "{app}"; RunOnceId: "QuitarPluginsNovaFX"; Flags: waituntilterminated

[Code]
var
  PaginaPerfil: TInputOptionWizardPage;

procedure InitializeWizard;
begin
  PaginaPerfil := CreateInputOptionPage(wpWelcome,
    '¿Qué plugins quieres?',
    'Puedes cambiarlo después desde el menú NovaFX dentro de OBS.',
    'Elige un perfil y presiona Instalar. Se abrirá una ventana que muestra cómo se descarga cada plugin.',
    True, False);
  PaginaPerfil.Add('Esencial (recomendado): blur, bordes redondeados, sombras, transiciones Move, Source Clone, shaders, visualizador de audio y el menú NovaFX');
  PaginaPerfil.Add('Completo: todo el pack (menos el quitafondos con IA, que es pesado)');
  PaginaPerfil.Add('Elegir uno por uno en la ventana del instalador');
  PaginaPerfil.SelectedValueIndex := 0;
end;

function ArgumentosPerfil(Param: String): String;
begin
  case PaginaPerfil.SelectedValueIndex of
    0: Result := '-Perfil esencial -SinPreguntas';
    1: Result := '-Perfil completo -SinPreguntas';
  else
    Result := '';
  end;
end;
