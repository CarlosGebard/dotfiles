# dotfiles

Mi configuración personal de **Arch Linux sobre Wayland / Hyprland**, versionada
aquí para reinstalar y sincronizar todo el entorno.

![Dynamic Island de Quickshell con el reproductor de Spotify (Soloist)](docs/images/desktop-shell-island.png)

## Stack

- **Compositor:** Hyprland (Wayland).
- **Shell:** [Quickshell](https://quickshell.org) — Dynamic Island, Media Center,
  Display Center, panel de sesión y carrusel de wallpapers.
- **Barra:** Waybar · **Notificaciones:** SwayNC · **Launcher:** Rofi.
- **Terminal:** kitty + tmux (+ Neovim) · **Archivos:** Yazi.
- **Audio:** PipeWire / WirePlumber, con CAVA para el visualizador del island.
- **Música:** Spotify vía [Soloist](https://developer.spotify.com/) y biblioteca
  local por MPD (ncmpcpp).
- **Otros:** wlogout, hyprlock, hyprpaper, keyd, SDDM.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `.config/` | Configuración de aplicaciones (Hyprland, Quickshell, Waybar, kitty, MPD, …) |
| `bin/` | Scripts y helpers (se enlazan a `~/.local/bin`) |
| `docs/` | Runbooks por tema y decisiones de diseño (ADR) |
| `applications/` | Archivos `.desktop` |
| `home/` | Dotfiles de inicio (`.tmux.conf`, …) |
| `pkglist/` | Inventario de paquetes (pacman, AUR, flatpak, pip, npm, …) |
| `experiments/` | Pruebas locales (cliente QML de Soloist, …) |
| `sddm/`, `boot/` | Tema de login y arranque |
| `install.sh` | Instalador (symlinks, `pkglist`, TPM) |

## Desktop Shell (Quickshell)

Todas las superficies visuales viven en `.config/quickshell/desktop-shell/` y
cada una corre como una configuración Quickshell independiente:

| Superficie | Lanzador | Atajo |
| --- | --- | --- |
| Dynamic Island | `desktop-island-toggle` | `Super + \`` |
| Media Center (Soloist) | `media-center` | `Super + Q` |
| Display Center | `desktop-display-center` | `Super + S` |
| Panel de sesión | `desktop-logout` | `Super + Escape` |
| Wallpaper Manager | `desktop-wallpaper` | `Super + W` |

Dentro del reproductor:

- `Print` guarda una captura en `~/Pictures/Screenshots` sin cerrar el panel.
- El botón de **aleatoriedad** controla el orden de playlists y canciones
  favoritas (orden / aleatorio).
- El botón de expandir colapsa el drawer a modo compacto y desde ahí entra a
  pantalla completa.

Documentación detallada: [`docs/runbooks/desktop-shell.md`](docs/runbooks/desktop-shell.md).

## Instalación

```bash
git clone git@github.com:CarlosGebard/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` crea los symlinks de `.config/*`, enlaza `bin/` a `~/.local/bin`,
enlaza `~/.tmux.conf`, regenera `pkglist/` e instala TPM. El tema de SDDM se
instala aparte con `sudo`.

## Documentación

- Runbooks por tema en [`docs/runbooks/`](docs/runbooks).
- Decisiones de arquitectura (ADR) en [`docs/adr/`](docs/adr).

## Notas

- No se versionan secretos ni artefactos locales (`experiments/.env`, binarios
  de Soloist, cachés `.soloist`, builds, etc.). Ver [`.gitignore`](.gitignore).
- La clave de API de Soloist y el `SPOTIFY_CLIENT_ID` se leen desde el entorno
  o el keyring; nunca se guardan en el repo.
