# Soloist QML demo

## Propósito

Ejecutar el prototipo local de interfaz Qt/QML para Spotify Soloist. Soloist
reproduce el audio; el prototipo sólo usa su WebSocket local de control.

## Requisitos

- Spotify Soloist instalado desde el canal oficial, con una API key personal.
- Qt 6 Quick y Qt 6 WebSockets de desarrollo. En Arch:

  ```bash
  sudo pacman -S --needed qt6-websockets
  ```

## Arranque

El modo recomendado para la isla es el servicio de usuario, que reutiliza
`experiments/.env`, mantiene el WebSocket exclusivamente en loopback y reinicia
Soloist si se cae:

```bash
systemctl --user enable --now soloist.service
systemctl --user status soloist.service
```

Para ver el motivo de una caída:

```bash
journalctl --user -u soloist.service -e
```

El arranque manual siguiente queda disponible sólo para depuración:

Desde `experiments/soloist-qml`, inicia Soloist con un endpoint sólo local:

```bash
soloist \
  --device-name "Soloist QML Demo" \
  --api-key "$SOLOIST_API_KEY" \
  --data-dir "$HOME/.local/share/soloist-qml-demo/soloist-data" \
  --cache-dir "$HOME/.cache/soloist-qml-demo/soloist-cache" \
  --ws 127.0.0.1:0
```

En otra terminal, compila y ejecuta el demo:

```bash
cmake -S . -B build
cmake --build build
SOLOIST_DATA_DIR="$HOME/.local/share/soloist-qml-demo/soloist-data" ./build/soloist-qml-demo
```

El demo descubre `ws.addr` y `ws.port` escritos por Soloist. Para depuración se
puede evitar el descubrimiento con `SOLOIST_WS_URL=ws://127.0.0.1:PUERTO`.

## Seguridad y recuperación

No enlaces la API a `0.0.0.0` ni la publiques mediante un proxy: el WebSocket
de Soloist no aplica autenticación ni TLS. Si la UI no conecta, comprueba que
Soloist sigue ejecutándose, que usa el mismo `--data-dir` y que existen
`ws.addr` y `ws.port`. Si Soloist informa que su build expiró, actualízalo desde
la descarga oficial.
