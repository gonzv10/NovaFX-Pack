# Pruebas sin internet: manifiesto, elección de archivos y detección del formato de los zips.
# Uso: pwsh ./tests/test-local.ps1
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
. (Join-Path $raiz 'scripts/NovaFX.Common.ps1')

$fallos = 0
function Assert-Igual($Esperado, $Real, $Nombre) {
    if ($Esperado -ceq $Real) { Write-Host "  OK   $Nombre" -ForegroundColor Green }
    else { Write-Host "  FALLA $Nombre  (esperado: '$Esperado', obtenido: '$Real')" -ForegroundColor Red; $script:fallos++ }
}

Write-Host 'Manifiesto'
$m = Get-NovaManifest -Ruta (Join-Path $raiz 'plugins.json')
Assert-Igual $true ($m.plugins.Count -ge 10) 'tiene al menos 10 plugins'
Assert-Igual $false ([bool]($m.perfiles.completo.plugins -contains 'background-removal')) 'el perfil completo no incluye el quitafondos pesado'

Write-Host 'Elección del zip de Windows (nombres reales de releases)'
$casos = @(
    @{ Nombre = 'composite-blur'; Assets = @(
        'obs-composite-blur-1.6.1-macos-universal.pkg', 'obs-composite-blur-1.6.1-source.tar.xz',
        'obs-composite-blur-1.6.1-windows-legacy-x64.msi', 'obs-composite-blur-1.6.1-windows-legacy-x64.zip',
        'obs-composite-blur-1.6.1-windows-portable-legacy-x64.zip', 'obs-composite-blur-1.6.1-windows-x64.msi',
        'obs-composite-blur-1.6.1-windows-x64.zip', 'obs-composite-blur-1.6.1-x86_64-linux-gnu.deb');
       Esperado = 'obs-composite-blur-1.6.1-windows-x64.zip' },
    @{ Nombre = 'scene-switcher'; Assets = @(
        'advanced-scene-switcher-1.36.1-macos-universal.pkg', 'advanced-scene-switcher-1.36.1-windows-x64-Installer.exe',
        'advanced-scene-switcher-1.36.1-windows-x64-portable.zip', 'advanced-scene-switcher-1.36.1-windows-x64.zip',
        'advanced-scene-switcher-1.36.1-x86_64-ubuntu24.04-linux-gnu.tar.xz');
       Esperado = 'advanced-scene-switcher-1.36.1-windows-x64.zip' },
    @{ Nombre = 'waveform'; Assets = @(
        'Waveform_v1.9.1_Windows_x86_64.zip', 'Waveform_v1.9.1_Windows_Installer.exe',
        'Waveform_v1.9.1_Ubuntu_x86_64.deb', 'Waveform_v1.9.1_MacOS_arm64.pkg');
       Esperado = 'Waveform_v1.9.1_Windows_x86_64.zip' },
    @{ Nombre = 'background-removal (CPU antes que CUDA)'; Assets = @(
        'obs-backgroundremoval-1.1.5-windows-x64-cuda.zip', 'obs-backgroundremoval-1.1.5-windows-x64.zip',
        'obs-backgroundremoval-1.1.5-windows-x64-Installer.exe');
       Esperado = 'obs-backgroundremoval-1.1.5-windows-x64.zip' },
    @{ Nombre = 'composite-blur con OBS 33 (no usa legacy)'; Obs = 33; Assets = @(
        'obs-composite-blur-1.6.1-windows-legacy-x64.zip', 'obs-composite-blur-1.6.1-windows-x64.zip');
       Esperado = 'obs-composite-blur-1.6.1-windows-x64.zip' },
    @{ Nombre = 'composite-blur con OBS 31 (usa legacy)'; Obs = 31; Assets = @(
        'obs-composite-blur-1.6.1-windows-legacy-x64.zip', 'obs-composite-blur-1.6.1-windows-x64.zip',
        'obs-composite-blur-1.6.1-windows-portable-legacy-x64.zip');
       Esperado = 'obs-composite-blur-1.6.1-windows-legacy-x64.zip' },
    @{ Nombre = 'source-clone (el nombre del plugin contiene "source")'; Assets = @(
        'source-clone-0.2.3-macos-universal.pkg', 'source-clone-0.2.3-source.tar.xz', 'source-clone-0.2.3-windows-installer.exe',
        'source-clone-0.2.3-windows-programdata.zip', 'source-clone-0.2.3-windows.zip', 'source-clone-0.2.3-x86_64-linux-gnu.deb');
       Esperado = 'source-clone-0.2.3-windows.zip' },
    @{ Nombre = 'source-record sin saber la versión de OBS'; Assets = @(
        'source-record-0.5.0-windows-installer.exe', 'source-record-0.5.0-windows-OBS33.zip', 'source-record-0.5.0-windows.zip');
       Esperado = 'source-record-0.5.0-windows.zip' },
    @{ Nombre = 'source-record con OBS 33'; Obs = 33; Assets = @(
        'source-record-0.5.0-windows-installer.exe', 'source-record-0.5.0-windows-OBS33.zip', 'source-record-0.5.0-windows.zip');
       Esperado = 'source-record-0.5.0-windows-OBS33.zip' },
    @{ Nombre = 'source-record con OBS 31 (no usa el de OBS 33)'; Obs = 31; Assets = @(
        'source-record-0.5.0-windows-OBS33.zip', 'source-record-0.5.0-windows.zip');
       Esperado = 'source-record-0.5.0-windows.zip' },
    @{ Nombre = 'sin zip de Windows'; Assets = @('plugin-1.0-macos.pkg', 'plugin-1.0-windows-x64-Installer.exe', 'plugin-darwin.zip');
       Esperado = $null }
)
foreach ($c in $casos) {
    $release = [pscustomobject]@{ assets = @($c.Assets | ForEach-Object { [pscustomobject]@{ name = $_; size = 1 } }) }
    $obs = if ($c.ContainsKey('Obs')) { $c.Obs } else { 0 }
    $a = Select-NovaAsset -Release $release -ObsMayor $obs
    $real = if ($a) { $a.name } else { $null }
    Assert-Igual $c.Esperado $real $c.Nombre
}

Write-Host 'Detección del formato del zip'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('novafx-test-' + [guid]::NewGuid().ToString('N').Substring(0, 6))
function New-Arbol($Base, [string[]]$Archivos) {
    foreach ($f in $Archivos) {
        $p = Join-Path $Base $f
        New-Item -ItemType Directory -Path (Split-Path -Parent $p) -Force | Out-Null
        Set-Content -Path $p -Value 'x'
    }
}
try {
    $a = Join-Path $tmp 'clasico'
    New-Arbol $a @('obs-plugins/64bit/move-transition.dll', 'data/obs-plugins/move-transition/locale/es-ES.ini')
    $l = Get-NovaPluginLayout -Carpeta $a -IdPorDefecto 'move'
    Assert-Igual 'clasico' $l.Tipo 'zip clásico (obs-plugins/64bit)'

    $b = Join-Path $tmp 'nuevo'
    New-Arbol $b @('obs-composite-blur/bin/64bit/obs-composite-blur.dll', 'obs-composite-blur/data/locale/en-US.ini')
    $l = Get-NovaPluginLayout -Carpeta $b -IdPorDefecto 'composite-blur'
    Assert-Igual 'carpeta' $l.Tipo 'zip OBS 30+ (<plugin>/bin/64bit)'
    Assert-Igual 'obs-composite-blur' $l.Nombre 'usa el nombre de la carpeta del plugin'

    $c = Join-Path $tmp 'sinraiz'
    New-Arbol $c @('bin/64bit/waveform.dll', 'data/locale/en-US.ini')
    $l = Get-NovaPluginLayout -Carpeta $c -IdPorDefecto 'waveform'
    Assert-Igual 'carpeta' $l.Tipo 'zip OBS 30+ sin carpeta raíz'
    Assert-Igual 'waveform' $l.Nombre 'sin carpeta raíz usa el id del plugin'

    $d = Join-Path $tmp 'anidado'
    New-Arbol $d @('release/RelWithDebInfo/obs-plugins/64bit/x.dll', 'release/RelWithDebInfo/data/obs-plugins/x/a.ini')
    $l = Get-NovaPluginLayout -Carpeta $d -IdPorDefecto 'x'
    Assert-Igual 'clasico' $l.Tipo 'zip clásico dentro de subcarpetas'

    $f = Join-Path $tmp 'plana'
    New-Arbol $f @('obs-composite-blur/obs-composite-blur.dll', 'obs-composite-blur/obs-composite-blur.pdb',
        'obs-composite-blur/data/manifest.json', 'obs-composite-blur/data/shaders/box_1d.effect')
    $l = Get-NovaPluginLayout -Carpeta $f -IdPorDefecto 'composite-blur'
    Assert-Igual 'plana' $l.Tipo 'zip OBS 32+ (dll suelto + data/manifest.json)'
    Assert-Igual 'obs-composite-blur' $l.Nombre 'formato plano usa el nombre de la carpeta'

    $e = Join-Path $tmp 'vacio'
    New-Arbol $e @('readme.txt')
    Assert-Igual $null (Get-NovaPluginLayout -Carpeta $e -IdPorDefecto 'x') 'zip sin DLL devuelve nada'

    Write-Host 'Copia de archivos'
    $dest = Join-Path $tmp 'destino'
    $escritos = Copy-NovaTree -Origen (Join-Path $b 'obs-composite-blur') -Destino $dest
    Assert-Igual 2 $escritos.Count 'copia los 2 archivos y los registra'
    Assert-Igual $true (Test-Path (Join-Path $dest 'bin/64bit/obs-composite-blur.dll')) 'la DLL queda en bin/64bit'
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
if ($fallos -gt 0) { Write-Host "$fallos prueba(s) fallaron" -ForegroundColor Red; exit 1 }
Write-Host 'Todas las pruebas pasaron' -ForegroundColor Green
