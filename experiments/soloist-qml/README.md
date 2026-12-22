# Soloist QML demo

Prueba mínima de una UI Qt/QML propia para Spotify Soloist. No implementa el
protocolo de streaming: Soloist reproduce el audio y esta aplicación se conecta
solamente a su WebSocket local de control y eventos.

## Dependencias

- Qt 6.5 o posterior, con los módulos `Quick` y `WebSockets` de desarrollo.
- CMake 3.21 o posterior y un compilador C++17.
- [Spotify Soloist](https://developer.spotify.com/documentation/soloist), una
  cuenta de Spotify for Developers y una clave de Soloist. La clave no se guarda
  en este proyecto.

## Iniciar Soloist de forma segura

Genera la clave en Spotify for Developers, exporta temporalmente
`SOLOIST_API_KEY` y ejecuta lo siguiente desde esta carpeta:

```bash
soloist \
  --device-name "Soloist QML Demo" \
  --api-key "$SOLOIST_API_KEY" \
  --data-dir "$HOME/.local/share/soloist-qml-demo/soloist-data" \
  --cache-dir "$HOME/.cache/soloist-qml-demo/soloist-cache" \
  --ws 127.0.0.1:0
```

`127.0.0.1` es esencial: la API local de Soloist no incorpora autenticación ni
TLS. Con el puerto `0`, Soloist elige uno libre y publica `ws.addr` y `ws.port`
en el directorio de datos.

Selecciona el dispositivo **Soloist QML Demo** en la aplicación de Spotify para
emparejarlo e iniciar reproducción.

## Compilar y ejecutar

En otra terminal:

```bash
cmake -S . -B build
cmake --build build
SOLOIST_DATA_DIR="$HOME/.local/share/soloist-qml-demo/soloist-data" ./build/soloist-qml-demo
```

Para cargar y filtrar playlists, añade `SPOTIFY_CLIENT_ID` al entorno y pulsa
el icono de recarga en la sección **PLAYLISTS**. La aplicación inicia OAuth
PKCE en el navegador y recibe el callback en `http://127.0.0.1:8888/callback`.
No necesita Client Secret ni guarda el token en disco.

Alternativamente, define `SOLOIST_WS_URL=ws://127.0.0.1:PUERTO` para omitir el
descubrimiento por archivos. La interfaz permite conectar, mostrar la pista y
portada actual, pausar/reanudar, saltar, buscar una posición y cambiar volumen.

## Límites actuales

Es un experimento de conectividad, no un cliente de biblioteca: aún no incluye
búsqueda, playlists, login ni arranque supervisado de Soloist. La UI sólo debe
conectarse a una instancia local ya iniciada.

Consulta también el [runbook](../../docs/runbooks/soloist-qml.md) para el
procedimiento de arranque y recuperación.
