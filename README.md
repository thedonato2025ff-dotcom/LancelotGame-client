# Lancelot Games — Cliente

Cliente propio de Counter-Strike 1.6 para **Lancelot Games**, basado en GoldClient.

## Contenido de este repositorio

Este repo **no** contiene el cliente completo (~0,9 GB). Solo contiene los
**archivos actualizables** (los que cambian entre versiones) más el manifiesto:

| Archivo | Qué es |
|---|---|
| `version.json` | Versión actual + lista de archivos con su hash SHA-256 |
| `files/` | Espejo de rutas del cliente con los archivos actualizables |
| `Actualizar Lancelot.exe` | Lanzador nativo (Win32) que ejecuta el actualizador |
| `Actualizador_Lancelot.ps1` | Compara versiones y baja solo lo que cambió |
| `updater_launcher.c` | Código fuente del lanzador |

## Estructura de `version.json`

```json
{
  "product": "Lancelot Games Client",
  "version": "1.1.0",
  "generated": "2026-12-23 12:00:00",
  "fileCount": 329,
  "files": [
    { "path": "cstrike/config.cfg", "size": 9590, "sha256": "..." }
  ]
}
```

## Cómo actualizar un cliente

1. Poner `Actualizar Lancelot.exe` y `Actualizador_Lancelot.ps1` en la raíz del cliente.
2. Doble clic en `Actualizar Lancelot.exe`.
3. Lee `version.json` de GitHub, compara hashes SHA-256 y descarga
   solo los archivos modificados.
4. Si todo coincide, guarda `lg_version.json` local.

## Cómo publicar una nueva versión

1. Editar el cliente en local.
2. Ejecutar `make_publish.ps1 -Version "x.y.z"` (regenera `files/` y `version.json`).
3. Reponer `README.md`, `.gitignore`, `Actualizador_Lancelot.ps1` y
   `Actualizar Lancelot.exe` (el script limpia la carpeta).
4. `git add -A && git commit && git push`.

## Instalación del cliente

El cliente base se distribuye por instalador. Este repo sirve para
mantenerlo actualizado después.

## Historial

- **1.1.0** — Rebranding completo a Lancelot Games: se quita `ArgentumLauncher.exe`
  (actualizador de Argentum que revertía cambios), se agrega `Actualizar Lancelot.exe`.
- **1.0.0** — Versión inicial publicada.
