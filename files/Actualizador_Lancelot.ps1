# =====================================================================
#  LANCELOT GAMES - ACTUALIZADOR DE CLIENTE
#  Compara la version local con la publicada en GitHub y descarga
#  solo los archivos que cambiaron (verificando SHA-256).
# =====================================================================
param(
    [string]$Repo    = "thedonato2025ff-dotcom/LancelotGame-client",
    [string]$Branch  = "main",
    [string]$Root    = (Split-Path $MyInvocation.MyCommand.Path -Parent)
)
$ErrorActionPreference = "Stop"
$rawBase = "https://raw.githubusercontent.com/$Repo/$Branch"

function Msg($t, $c = "Gray") { Write-Host $t -ForegroundColor $c }

Msg "`n========================================" Cyan
Msg "   LANCELOT GAMES - Actualizador" Yellow
Msg "========================================`n" Cyan

# --- version local ---
$localFile = Join-Path $Root "lg_version.json"
$localVer = "0.0.0"
if (Test-Path $localFile) {
    try { $local = Get-Content $localFile -Raw | ConvertFrom-Json; $localVer = $local.version } catch {}
} else {
    # primer arranque: versiones viejas de Argentum no cuentan
    $localVer = "0.0.0"
}
Msg "Version local : $localVer"

# --- version remota ---
Msg "Consultando GitHub..." DarkGray
try {
    $tmp = Join-Path $env:TEMP ("lg_ver_" + (Get-Random) + ".json")
    Invoke-WebRequest -Uri "$rawBase/version.json" -OutFile $tmp -UseBasicParsing -TimeoutSec 30
    $remote = Get-Content $tmp -Raw | ConvertFrom-Json
    Remove-Item $tmp -Force
} catch {
    Msg "No se pudo consultar la version: $($_.Exception.Message)" Red
    Msg "Revisa tu conexion o que el repositorio sea publico." Red
    Read-Host "Enter para salir"; exit 1
}
Msg "Version remota: $($remote.version)"

if ($remote.version -eq $localVer) {
    Msg "`nTu cliente esta ACTUALIZADO (v$localVer)." Green
    Read-Host "Enter para salir"; exit 0
}

Msg "`nHay una actualizacion: $localVer -> $($remote.version)" Yellow
Msg "Archivos a revisar: $($remote.files.Count)" DarkGray

# --- comparar y descargar ---
$ok = 0; $fail = 0; $skip = 0
foreach ($f in $remote.files) {
    $dest = Join-Path $Root ($f.path -replace '/','\')
    $need = $true
    if (Test-Path $dest) {
        try {
            $h = (Get-FileHash $dest -Algorithm SHA256).Hash.ToLower()
            if ($h -eq $f.sha256) { $need = $false; $skip++ }
        } catch {}
    }
    if (-not $need) { continue }

    $dir = Split-Path $dest -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $url = "$rawBase/files/" + $f.path
    try {
        Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 60
        $h = (Get-FileHash $dest -Algorithm SHA256).Hash.ToLower()
        if ($h -eq $f.sha256) { $ok++; Write-Host "  [OK]   $($f.path)" -ForegroundColor DarkGreen }
        else { $fail++; Write-Host "  [HASH] $($f.path) (no coincide)" -ForegroundColor Red }
    } catch {
        $fail++
        Write-Host "  [ERR]  $($f.path): $($_.Exception.Message)" -ForegroundColor Red
    }
}

Msg "`n----------------------------------------" Cyan
Msg "Actualizados: $ok | Sin cambios: $skip | Errores: $fail" $(if ($fail -gt 0) { "Red" } else { "Green" })

if ($fail -eq 0) {
    $remote | ConvertTo-Json -Depth 5 | Set-Content $localFile -Encoding UTF8
    Msg "`nListo! Version instalada: $($remote.version)" Green
} else {
    Msg "`nHubo errores. No se guardo la version; vuelve a intentar." Red
}
Read-Host "Enter para salir"
