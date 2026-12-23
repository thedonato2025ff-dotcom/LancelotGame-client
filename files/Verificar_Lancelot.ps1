# Verificacion de Lancelot Client (SOLO LECTURA: no modifica nada).
# Comprueba archivos obligatorios, la entrada gamedll de liblist.gam y la DLL del juego.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:errors = 0
function Ok($m)  { Write-Host "[OK]     $m" -ForegroundColor Green }
function Bad($m) { Write-Host "[ERROR]  $m" -ForegroundColor Red; $script:errors++ }

Write-Host ""
Write-Host "Lancelot Client - verificacion de instalacion"
Write-Host "Carpeta: $root"
Write-Host ""

$required = @(
  'hl.exe','hw.dll','sw.dll','vgui.dll','vgui2.dll','FileSystem_Stdio.dll','SDL2.dll','steam_api.dll','tier0_d.dll','vstdlib_d.dll',
  'cstrike\liblist.gam','cstrike\dlls\mp.dll','cstrike\cl_dlls\client.dll',
  'valve\liblist.gam','valve\cl_dlls\GameUI.dll',
  'platform\config\App.vdf','platform\config\ServerBrowser.vdf'
)
foreach ($rel in $required) {
  $p = Join-Path $root $rel
  if (Test-Path -LiteralPath $p -PathType Leaf) { Ok $rel } else { Bad "Falta el archivo obligatorio: $p" }
}

# --- entrada gamedll de cstrike\liblist.gam ---
$lib = Join-Path $root 'cstrike\liblist.gam'
$gamedll = $null
if (Test-Path -LiteralPath $lib) {
  foreach ($line in Get-Content -LiteralPath $lib) {
    if ($line -match '^\s*gamedll\s+"([^"]*)"') { $gamedll = $Matches[1]; break }
  }
}
if ($null -eq $gamedll) {
  Bad "cstrike\liblist.gam no tiene una linea gamedll valida."
} elseif ($gamedll -eq '') {
  Bad "La entrada gamedll de cstrike\liblist.gam esta vacia."
} elseif ($gamedll.StartsWith('$')) {
  Bad "gamedll contiene un marcador sin reemplazar: '$gamedll'. Esa es la causa de 'Couldn't get DLL API from'."
} else {
  $dllPath = Join-Path (Join-Path $root 'cstrike') $gamedll
  Ok "gamedll = '$gamedll'"
  if (-not (Test-Path -LiteralPath $dllPath -PathType Leaf)) {
    Bad "La DLL indicada por gamedll no existe: $dllPath"
  } else {
    Ok "La DLL existe: $dllPath"
    $bytes = [System.IO.File]::ReadAllBytes($dllPath)
    $pe = [BitConverter]::ToInt32($bytes, 0x3C)
    $machine = [BitConverter]::ToUInt16($bytes, $pe + 4)
    if ($machine -eq 0x14C) { Ok "Arquitectura x86 (32 bits), correcta para el motor GoldSrc." }
    else { Bad ("Arquitectura incorrecta (Machine=0x{0:X}); el motor necesita x86 (0x14C)." -f $machine) }
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)
    foreach ($fn in 'GiveFnptrsToDll','GetEntityAPI') {
      if ($text.Contains($fn)) { Ok "Exporta $fn" } else { Bad "La DLL no exporta $fn" }
    }
  }
}

# --- marcadores sin reemplazar en archivos de configuracion ---
foreach ($pair in @(@('platform\config\App.vdf','$LANGUAGE'), @('platform\config\ServerBrowser.vdf','$LOCATION'))) {
  $f = Join-Path $root $pair[0]
  if (Test-Path -LiteralPath $f) {
    $c = [System.IO.File]::ReadAllText($f)
    if ($c.Contains($pair[1])) { Bad "$($pair[0]) contiene el marcador sin reemplazar $($pair[1])" } else { Ok "$($pair[0]) sin marcadores" }
  }
}


# --- Discord (presencia): hw.dll con el ID de Lancelot y capa libdiscord ---
$hw = Join-Path $root 'hw.dll'
if (Test-Path -LiteralPath $hw) {
  $t = [System.Text.Encoding]::ASCII.GetString([System.IO.File]::ReadAllBytes($hw))
  if ($t.Contains('1571952429191270503')) { Ok "hw.dll tiene el Application ID de Lancelot" } else { Bad "hw.dll NO tiene el Application ID de Lancelot" }
  if ($t.Contains('1420079690823241890') -or $t.Contains('1218871767372660866')) { Bad "hw.dll todavia tiene el ID de GoldClient" }
}
foreach ($pair in @(@('libdiscord.dll','Lancelot Discord layer'), @('libdiscord_orig.dll','Discord_Initialize'))) {
  $f = Join-Path $root $pair[0]
  if (-not (Test-Path -LiteralPath $f)) { Bad "Falta $($pair[0])" }
  else {
    $b = [System.Text.Encoding]::ASCII.GetString([System.IO.File]::ReadAllBytes($f))
    if ($b.Contains($pair[1])) { Ok $pair[0] } else { Bad "$($pair[0]) no es el archivo esperado" }
  }
}
$dlog = Join-Path $root 'Lancelot_discord.log'
if (Test-Path -LiteralPath $dlog) { Write-Host ""; Write-Host "Ultimas lineas de Lancelot_discord.log:"; Get-Content -LiteralPath $dlog -Tail 8 } else { Write-Host "(Lancelot_discord.log aparece despues de abrir el juego una vez)" }

Write-Host ""
if ($script:errors -eq 0) { Write-Host "RESULTADO: sin errores en esta verificacion estatica." -ForegroundColor Green }
else { Write-Host "RESULTADO: $($script:errors) error(es). Revisa los mensajes [ERROR] de arriba." -ForegroundColor Red }
Write-Host "Nota: esto no prueba que el juego arranque; solo revisa archivos y rutas."
