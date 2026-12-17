# Revisa contra GitHub que cada plugin del manifiesto siga publicando un .zip de Windows.
# Lo corre GitHub Actions cada semana; avisa si algún autor cambió el nombre de sus archivos.
# Uso: pwsh ./tests/check-releases.ps1   (con GITHUB_TOKEN definido para no topar el límite)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
. (Join-Path $raiz 'scripts/NovaFX.Common.ps1')
$m = Get-NovaManifest -Ruta (Join-Path $raiz 'plugins.json')

$problemas = 0
$filas = foreach ($p in $m.plugins) {
    try {
        $tag = if ($p.PSObject.Properties['tag']) { $p.tag } else { $null }
        $patron = if ($p.PSObject.Properties['asset']) { $p.asset } else { $null }
        $r = Get-NovaRelease -Repo $p.repo -Tag $tag
        $a = Select-NovaAsset -Release $r -Patron $patron
        if (-not $a) {
            $problemas++
            Write-Host "  $($p.id) $($r.tag_name) publica: $((@($r.assets) | ForEach-Object { $_.name }) -join ' | ')" -ForegroundColor Yellow
        }
        $archivo = if ($a) { $a.name } else { 'SIN ZIP DE WINDOWS' }
        [pscustomobject]@{ Plugin = $p.id; Version = $r.tag_name; Archivo = $archivo }
    } catch {
        $problemas++
        [pscustomobject]@{ Plugin = $p.id; Version = '-'; Archivo = "ERROR: $($_.Exception.Message)" }
    }
}
$filas | Format-Table -AutoSize | Out-String -Width 250 | Write-Host
if ($problemas -gt 0) { Write-Host "$problemas plugin(s) con problemas" -ForegroundColor Red; exit 1 }
Write-Host 'Todos los plugins tienen descarga para Windows' -ForegroundColor Green
