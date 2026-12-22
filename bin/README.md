# bin

Scripts y accesos rápidos que terminan en `~/.local/bin` cuando se instala este repo.

## Scripts propios

### Desktop shell

- `desktop-island`: inicia la Dynamic Island de Quickshell.
- `desktop-island-toggle`: abre o cierra la Dynamic Island.
- `desktop-display-center`: abre el Display Center con `Super + S`.
- `desktop-logout`: abre el panel de cierre de sesión.
- `desktop-wallpaper`: abre el carrusel de wallpapers con `Super + W`.
- `desktop-wallpaper-backend`: lista y aplica wallpapers en Hyprpaper.
- `media-center`: abre el drawer de música con `Super + Q`.
- `media-local`: puente local de MPD para el Media Center.

Los nombres históricos `quickshell-island`, `toggle-island`, `display-center`,
`quickshell-logout-panel`, `soloist-island` y `soloist-local` se conservan como
wrappers de compatibilidad.

### Otros scripts

- `rofi-whitelist`: abre un launcher de rofi usando `.config/rofi/whitelist.tsv`.
- `screen-manager.sh`: backend JSON del Display Center; descubre salidas y aplica layouts con `hyprctl`.
- `sunshine-tablet-desktop.sh`: prepara un monitor headless para Sunshine y deja un workspace dedicado en la tablet.
- `tablet-display`: crea una segunda pantalla virtual por USB con WayVNC y AVNC; reserva el workspace `4` para la tablet.
- `toggle-kb.sh`: notifica el layout activo del teclado en Hyprland.
- `warm-light.sh`: activa o desactiva luz calida con `gammastep`.
- `workspace-monitor-layout.sh`: alterna un layout headless basico para Sunshine.
- `yazi-cd.sh`: abre yazi y deja la terminal en el directorio final al salir.
- `spotify-token-daemon`: mantiene renovado el token OAuth que usa el catálogo
  de Spotify en Media Center.

## Symlinks

- `pgcli`: cliente interactivo para PostgreSQL.
- `vd`: alias corto de VisiData para explorar datos tabulares en terminal.
- `vd2to3.vdx`: helper de VisiData para convertir plugins/scripts antiguos.
- `visidata`: visor y manipulador de datos tabulares en terminal.

## Nota

Antes de borrar o renombrar scripts, revisar `.config/hypr/hyprland.lua` para no romper shortcuts.

Para el flujo de Sunshine con tablet, ver `docs/runbooks/sunshine-tablet-desktop.md`.
Para el flujo USB con AVNC, ver `docs/runbooks/tablet-display.md`.
Para autorizar y mantener el catálogo de Spotify, ver
`docs/runbooks/dynamic-island.md`.
