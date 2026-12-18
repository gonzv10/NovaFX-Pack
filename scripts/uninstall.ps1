<#
.SYNOPSIS
    NovaFX Pack - quita los plugins que instaló NovaFX.

.DESCRIPTION
    Solo borra los archivos que NovaFX dejó registrados en %ProgramData%\NovaFX\instalado.json.
    Plugins que instalaste por tu cuenta no se tocan.

.PARAMETER Plugins
    Ids a quitar. Sin este parámetro se muestra la lista para elegir (o se quitan todos con -Todo).

.EXAMPLE
    .\uninstall.ps1 -Todo
.EXAMPLE
    .\uninstall.ps1 -Plugins retro-effects
#>
[CmdletBinding()]
param(
    [string[]]$Plugins,
    [switch]$Todo,
    [switch]$SinPreguntas
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'NovaFX.Common.ps1')

if (-not (Test-NovaAdmin)) { throw 'Abre el desinstalador como administrador (usa Desinstalar-NovaFX.bat).' }

$registro = Read-NovaRegistro
if ($registro.Count -eq 0) { Write-Nova 'NovaFX no tiene plugins instalados.' info; return }

$ids = @($registro.Keys | Sort-Object)
$seleccion = @()
if ($Todo) {
    $seleccion = $ids
} elseif ($Plugins) {
    $seleccion = @($Plugins | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $faltan = @($seleccion | Where-Object { $ids -notcontains $_ })
    if ($faltan.Count -gt 0) { throw "NovaFX no instaló: $($faltan -join ', ')" }
} else {
    Write-Nova 'Plugins instalados por NovaFX:' titulo
    for ($i = 0; $i -lt $ids.Count; $i++) {
        Write-Host ("   {0,2}) {1} ({2})" -f ($i + 1), $ids[$i], $registro[$ids[$i]].version)
    }
    Write-Host '    T) Todos'
    $resp = Read-Host '   ¿Cuáles quito? (números separados por coma, o T)'
    if ($resp -match '^\s*[tT]\s*$') { $seleccion = $ids }
    else {
        foreach ($n in ($resp -split '[,\s]+' | Where-Object { $_ -match '^\d+$' })) {
            $k = [int]$n - 1
            if ($k -ge 0 -and $k -lt $ids.Count) { $seleccion += $ids[$k] }
        }
    }
}
$seleccion = @($seleccion | Select-Object -Unique)
if ($seleccion.Count -eq 0) { Write-Nova 'No elegiste nada.' aviso; return }

if (-not $SinPreguntas) {
    $ok = Read-Host ("   Se quitarán: {0}. ¿Seguro? (s/N)" -f ($seleccion -join ', '))
    if ($ok -notmatch '^[sS]') { return }
}
Wait-NovaObsCerrado -SinVentana:$SinPreguntas

$rutasObs = @(Get-NovaObsPath) + @($registro.Values | ForEach-Object { if ($_.PSObject.Properties['obs']) { $_.obs } })

foreach ($id in $seleccion) {
    $borrados = Remove-NovaArchivos -Archivos @($registro[$id].archivos) -RutasObs $rutasObs
    $registro.Remove($id)
    Write-Nova "$id quitado ($borrados archivos)." ok
}
Save-NovaRegistro -Registro $registro
Write-Nova 'Listo.' ok
