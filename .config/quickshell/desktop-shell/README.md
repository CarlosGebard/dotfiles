# Desktop Shell

Los componentes visuales de escritorio comparten esta raíz, pero cada uno se
ejecuta como una configuración Quickshell independiente para conservar sus
propios `ShellRoot` e IPC:

- `island/`: Dynamic Island y Media Center.
- `display-center/`: perfiles de monitores de Hyprland.
- `logout-panel/`: acciones de sesión.
- `wallpaper-manager/`: carrusel de wallpapers locales para Hyprpaper.

Usa los lanzadores `desktop-*` y `media-*` en `~/.local/bin`; los nombres
anteriores se mantienen como wrappers de compatibilidad.
