# Runbook: segunda pantalla USB con AVNC

## Proposito

Usar la Galaxy Tab A (SM-T590) como segunda pantalla de Hyprland mediante
WayVNC, AVNC y un tunel ADB USB. No requiere Wi-Fi, Sunshine ni servicios
expuestos en la red.

## Uso

`Super + F7` alterna el flujo completo. Tambien se puede ejecutar:

```bash
tablet-display toggle
```

Al activarse:

- crea la salida virtual `tablet` a 1920x1200@60;
- reserva el workspace `4` para esa salida;
- conserva los workspaces `1` a `3` en el monitor fisico;
- desactiva `eDP-1`, la pantalla interna del notebook;
- inicia WayVNC en `127.0.0.1:5900` y crea el tunel `adb reverse`;
- ubica la salida virtual arriba del monitor fisico activo, por lo que mover el cursor a la
  derecha no lo envia a otra pantalla.

En AVNC, conectar a `127.0.0.1`, puerto `5900`, sin usuario ni contrasena.

## Desactivar

Pulsar de nuevo `Super + F7` o ejecutar:

```bash
tablet-display stop
```

El workspace `4` vuelve al monitor fisico, `eDP-1` permanece desactivada y se
eliminan la salida virtual y el tunel ADB.

## Recuperacion

Si la salida queda visible pero AVNC no conecta, ejecutar:

```bash
tablet-display stop
tablet-display start
```

Si ADB no detecta la tablet, desbloquearla, aceptar la autorizacion de
depuracion USB y comprobar `adb devices`.
