# Lancelot Games — Cliente

Cliente propio de Counter-Strike 1.6 para **Lancelot Games**, basado en GoldClient.

## Contenido de este repositorio

Este repo **no** contiene el cliente completo (~0,9 GB). Solo contiene los
**archivos actualizables** (los que cambian entre versiones) más el manifiesto:

| Archivo | Qué es |
|---|---|
| `version.json` | Versión actual + lista de archivos con su hash SHA-256 |
| `files/` | Espejo de rutas del cliente con los archivos actualizables |
| `Actualizador_Lancelot.ps1` | Actualizador que compara versiones y baja solo lo que cambió |

## Estructura de `version.json`

```json
{
  "product": "Lancelot Games Client",
  "version": "1.0.0",
  "generated": "2026-12-23 12:00:00",
  "fileCount": 327,
  "files": [
    { "path": "cstrike/config.cfg", "size": 9590, "sha256": "..." }
  ]
}
```

## Cómo actualizar un cliente

1. Copiar `Actualizador_Lancelot.ps1` a la carpeta raíz del cliente.
2. Ejecutarlo. Lee `version.json` de GitHub, compara hashes y descarga
   solo los archivos modificados.
3. Si todos los hashes coinciden, guarda `lg_version.json` local.

## Cómo publicar una nueva versión

1. Editar el cliente en local.
2. Ejecutar `make_publish.ps1` (regenera `files/` y `version.json`).
3. Subir los cambios y etiquetar la versión.

## Instalación del cliente

El cliente base se distribuye por instalador. Este repo sirve para
mantenerlo actualizado después.
