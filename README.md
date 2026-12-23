# ¡BIENVENIDO A LANCELOTGAMES CLIENT!

**LancelotGames - por RAZOR**

=========================================================

**Versión actual: 1.1.0 (Alpha)**

**Desarrollo total:** aproximadamente 1 Mes,

Es una versión Alpha: va a seguir recibiendo cambios y mejoras.

=========================================================

¡Hola y gracias por jugar! **LANCELOTGAMES Client** es una versión de GoldClient adaptada y personalizada para la comunidad de **LANCELOTGAMES**. Acá te contamos, bien explicado y sin vueltas, qué trae esta versión.

---

## NOVEDADES DE LA 1.1.0

### 1) GALERÍA DE DEMOS (nueva y mejorada)
- Se abre desde el botón del menú principal o desde el Menú Inicio.
- Lista, busca y ordena todas tus demos de cstrike y cstrike_downloads, mostrando miniatura, duración, mapa, peso y fecha, para que encuentres rápido la que buscás.
- Línea de tiempo tipo YouTube con marcadores de colores y notas: con un clic saltás a ese momento y con doble clic reproducís desde ahí.
- Controles de adelantar y retroceder 10 segundos, pausa y velocidad de reproducción.
- Ahora se dibuja sin parpadeos (línea de tiempo, botones y números).

### 2) GRABACIÓN DE DEMOS CON F10
- F10 empieza y para la grabación.
- Cada demo se guarda con el nombre del mapa (de_dust2_001, de_dust2_002...), sin límite.
- Avisos en pantalla: GRABANDO DEMO (rojo) y DEMO FINALIZADA (amarillo), también si usás "record".
- La grabación se corta sola al cambiar de mapa, así no queda nada colgado.

### 3) HUD Y MIRA RGB
- HUD arcoíris: cl_hud_rgb 1 y cl_hud_rgb_speed 1-10.
- Mira arcoíris: cl_crosshair_rgb 1 y cl_crosshair_rgb_speed 1-10. Se puede sincronizar con el HUD.
- Velocímetro en pantalla (hud_speedometer), activado por defecto y con el color del HUD.
- FOV de 90 a 150 desde el menú H > "Visión y velocímetro" o por consola (default_fov). Ojo: algunos servidores pueden forzar su propio valor.

### 4) MENÚS CON PALETA CELESTE LANCELOTGAMES
- El menú de compra, equipos, marcador y demás menús del juego (VGUI) ahora usan los colores celestes de LANCELOTGAMES.
- Menú de comandos (tecla H) con tres secciones nuevas: Rendimiento (Calidad, Balanceado, Competitivo, Potato y Restaurar fábrica), Red (Fibra, Wi-Fi, 4G) y Visión y velocímetro.

### 5) DISCORD
- Tarjeta de Rich Presence con "LANCELOTGAMES" a la derecha del texto de la partida o servidor.
- Dos botones: Visitar Discord .

### 6) ESTABILIDAD Y SOPORTE
- Corregido un cierre del juego al cargar un mapa.
- El juego ya no fuerza -heapsize y guarda qconsole.log (-condebug) para ayudar a encontrar errores.
- Si el juego se cae, deja el dato del error en ap_crash.log.
- Acceso directo "Modo seguro" (Escritorio y Menú Inicio): apaga las extras de LANCELOTGAMES por si algo falla.
- Acceso directo "PC de bajos recursos" con el perfil Potato.

### 7) INSTALADOR
- Instalador versión 1.1.0 (antes mostraba 1.0.4 o versiones que ya eran desactualizadas: corregido en todas las pantallas y en el registro).
- Actualización forzada: reemplaza los archivos del cliente y conserva tu configuración, binds, avatar, graffiti y nombre.
- Opción de assets de los servidores ZE y ZPL (cstrike_downloads.7z junto al instalador), con ventana celeste de avance.
- Tu nombre de jugador lleva el tag [LG] al instalar o reinstalar.

---

## LO QUE YA TRAÍA LANCELOTGAMES CLIENT

- **IDENTIDAD:** nombre, ícono, fondo y música de inicio propios de LANCELOTGAMES (opcionales: Fondo minimalista y Tema de inicio clásico).
- **MENÚ PROPIO:** menú de LANCELOTGAMES Client (TrackerScheme, por Razor), sin "Servidor aleatorio".
- **SERVIDORES:** solo los 3 oficiales: Zombie Escape.
- **AVATARES:** arreglados (Steam y GoldClient), con avatar y graffiti de LANCELOTGAMES por defecto.
- **CHAT:** sin animación (hud_saytext_fade 1 para volver a activarla).
- **LIMPIAR CACHE DE CS:** borra custom.hpk y logs viejos, con copia de respaldo.
- **CRÉDITOS:** GoldClient, confiabilidad y distribución.

---

## HISTORIAL

1.1.0   Colores VGUI, FOV, velocímetro, estabilidad, galería sin parpadeo, Discord actualizado.

1.0.11  Galería de Demos desde el menú, arreglos de arranque.

1.0.10  Aviso de demos en el panel Tutor y Galería de Demos.

1.0.9   Menú H, F10 para demos, limpiador de caché.

1.0.8   Botón de demos y graffiti de LG corregido.

1.0.7   Actualización forzada y nuevo tema de inicio.

1.0.6   Avatar y graffiti de LG.

1.0.5   Fondo nuevo, HUD RGB, menú limpio.

1.0.4   Actualización de platform y valve, música e ícono nuevos.

1.0.3   Botones de Discord, menú propio, tag [LG].

1.0.2   Primera versión de LANCELOTGAMES Client Alpha.

---

**LANCELOTGAMES: libre y gratuito, para Toda la FAMILIA DE LG

---

## DOCUMENTACIÓN TÉCNICA DEL REPOSITORIO

Este repo **no** contiene el cliente completo (~0,9 GB). Solo contiene los
**archivos actualizables** (los que cambian entre versiones) más el manifiesto:

| Archivo | Qué es |
|---|---|
| `version.json` | Versión actual + lista de archivos con su hash SHA-256 |
| `files/` | Espejo de rutas del cliente con los archivos actualizables |
| `Actualizar Lancelot.exe` | Lanzador nativo (Win32) que ejecuta el actualizador |
| `Actualizador_Lancelot.ps1` | Compara versiones y baja solo lo que cambió |
| `make_publish.ps1` | Regenera `files/` y `version.json` desde el cliente local |
| `updater_launcher.c` | Código fuente del lanzador |

### Estructura de `version.json`

```json
{
  "product": "Lancelot Games Client",
  "version": "1.1.0",
  "generated": "2026-12-23 12:00:00",
  "fileCount": 369,
  "files": [
    { "path": "cstrike/config.cfg", "size": 9590, "sha256": "..." }
  ]
}
```

### Cómo actualizar un cliente

1. Poner `Actualizar Lancelot.exe` y `Actualizador_Lancelot.ps1` en la raíz del cliente.
2. Doble clic en `Actualizar Lancelot.exe`.
3. Lee `version.json` de GitHub, compara hashes SHA-256 y descarga
   solo los archivos modificados.
4. Si todo coincide, guarda `lg_version.json` local.

### Cómo publicar una nueva versión

1. Editar el cliente en local (carpeta `F:\LANCE_GC_CLIENT`).
2. Ejecutar `make_publish.ps1 -Version "x.y.z"` (regenera `files/` y `version.json`).
3. `git add -A && git commit && git push`.

> `.gitattributes` tiene `* -text`: git guarda los bytes exactos (sin convertir
> CRLF/LF) para que los hashes SHA-256 coincidan con los archivos reales.
