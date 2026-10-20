# Package inventory

Snapshot taken on 2026-10-20 after all Flatpak applications and runtimes were
removed.

`pacman.txt` lists explicitly installed packages from official Arch repositories.
`aur.txt` lists explicitly installed foreign/AUR packages. The two files are
intentionally disjoint. `flatpak.txt` lists installed Flatpak applications and
is currently empty.

The remaining files record packages managed in the current user's toolchains.
They are an audit snapshot, not an unattended restore mechanism: their managers
and version-selection policies differ.

| File | Source | Current count |
| --- | --- | ---: |
| `pacman.txt` | `pacman -Qqen` | 204 |
| `aur.txt` | `pacman -Qqem` | 17 |
| `flatpak.txt` | `flatpak list --app` | 0 |
| `mise.txt` | `mise ls --json` | 12 tool versions |
| `npm-global.txt` | `npm -g ls --depth=0` | 5 |
| `pip-requirements.txt` | active Mise Python `pip freeze` | 33 |
| `pipx.txt` | pipx environment metadata | 2 |
| `uv-tools.txt` | uv tool receipts | 3 |
| `rustup.txt` | `rustup toolchain list` | 1 |

`install.sh` refreshes the three system-level lists when it runs on an Arch
system; it also keeps official and AUR entries separated. Refresh the
user-managed files deliberately from the corresponding active toolchain.
