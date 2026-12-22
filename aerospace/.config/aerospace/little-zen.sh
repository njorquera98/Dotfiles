#!/bin/bash
# Devuelve la ventana "Little Zen" (link abierto desde otra app) al workspace
# en el que estabas. Al abrir el link, macOS activa Zen y AeroSpace salta al
# workspace de Zen antes de que aparezca la ventana; aqui deshacemos ese salto.
#
# Lo llama la regla on-window-detected de Little Zen en aerospace.toml.
# El ultimo cambio de workspace lo guarda exec-on-workspace-change en $STATE.

A=/opt/homebrew/bin/aerospace
STATE="$HOME/.cache/aerospace-last-ws"

sleep 0.2

# Ventana Little Zen mas reciente (id mas alto) y su workspace
read -r wid wws < <(
  "$A" list-windows --all --format '%{window-id} %{workspace} %{window-title}' |
    grep 'Little Zen' | sort -n | tail -1 | cut -d' ' -f1,2
)
[ -z "$wid" ] && exit 0

# Ultimo cambio de workspace: "<timestamp> <anterior> <actual>"
read -r ts prev cur < "$STATE" 2>/dev/null
[ -z "$ts" ] && exit 0

# Solo si saltamos al workspace de la ventana hace un momento
if [ "$cur" = "$wws" ] && [ -n "$prev" ] && [ "$prev" != "$wws" ] && [ $(( $(date +%s) - ts )) -le 2 ]; then
  "$A" move-node-to-workspace --window-id "$wid" "$prev"
  "$A" workspace "$prev"
  "$A" focus --window-id "$wid"
fi
