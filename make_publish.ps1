# Genera el paquete de actualizacion del cliente Lancelot
# Salida: C:\Users\Hydraq\Desktop\Todo Para Lancelot\_client_publish\
param(
    [string]$Client = "F:\LANCE_GC_CLIENT",
    [string]$Out    = "C:\Users\Hydraq\Desktop\Todo Para Lancelot\_client_publish",
    [string]$Version = "1.0.0"
)
$ErrorActionPreference = "Stop"

# --- inclusiones (lo que cambia entre versiones) ---
$includeDirs = @(
    "cstrike\resource",
    "platform\resource",
    "cstrike\media",
    "cstrike\logos",
    "valve\logos",
    "platform\userdata",
    "platform\config",
    "cstrike\perfiles",
    "cstrike\addons\amxmodx\configs"
)
$rootExt = @("*.dll","*.exe","*.cfg","*.txt","*.ico","*.bat","*.ps1","*.vdf","*.res")
$gameRootExt = @("*.cfg","*.txt","*.vdf","*.res")
$excludeName = @("*.argbak","*.lgpatchbak","*.dmp","*.log")

# Limpiar SOLO files/ y version.json (NUNCA .git ni los archivos de raiz)
$filesDir = Join-Path $Out "files"
if (Test-Path $filesDir) { Remove-Item $filesDir -Recurse -Force }
if (Test-Path (Join-Path $Out "version.json")) { Remove-Item (Join-Path $Out "version.json") -Force }
New-Item -ItemType Directory -Path $filesDir -Force | Out-Null

$files = @()
foreach ($d in $includeDirs) {
    $p = Join-Path $Client $d
    if (Test-Path $p) { $files += Get-ChildItem $p -Recurse -File -ErrorAction SilentlyContinue }
}
foreach ($e in $rootExt) { $files += Get-ChildItem $Client -File -Filter $e -ErrorAction SilentlyContinue }
# configs en la RAIZ de cstrike/ y valve/ (config.cfg, config_default.cfg, etc.)
foreach ($g in @("cstrike","valve")) {
    foreach ($e in $gameRootExt) { $files += Get-ChildItem (Join-Path $Client $g) -File -Filter $e -ErrorAction SilentlyContinue }
}

# filtro de excluidos
$files = $files | Where-Object {
    $n = $_.Name
    $ok = $true
    foreach ($x in $excludeName) { if ($n -like $x) { $ok = $false } }
    if ($n -match '\.argbak$|\.lgpatchbak$') { $ok = $false }
    $ok
} | Sort-Object FullName -Unique

$manifest = @()
$cnt = 0
foreach ($f in $files) {
    $rel = $f.FullName.Substring($Client.Length + 1) -replace '\\','/'
    $dest = Join-Path "$Out\files" ($rel -replace '/','\')
    $destDir = Split-Path $dest -Parent
    if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
    Copy-Item $f.FullName $dest -Force
    $h = (Get-FileHash $f.FullName -Algorithm SHA256).Hash.ToLower()
    $manifest += [pscustomobject]@{ path = $rel; size = $f.Length; sha256 = $h }
    $cnt++
    if ($cnt % 500 -eq 0) { "  ...$cnt archivos" }
}

$obj = [pscustomobject]@{
    product     = "Lancelot Games Client"
    version     = $Version
    generated   = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    fileCount   = $manifest.Count
    files       = $manifest
}
$json = $obj | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText("$Out\version.json", $json, (New-Object System.Text.UTF8Encoding($false)))

"OK: $($manifest.Count) archivos, version $Version"
"Salida: $Out"
"Tamano: {0:N1} MB" -f ((Get-ChildItem $Out -Recurse -File | Measure-Object Length -Sum).Sum / 1MB)
