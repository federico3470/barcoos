#!/usr/bin/env bash
# M3Niri — aplica un fondo de pantalla con swaybg y pide a la shell que
# regenere su paleta Material 3 a partir de la imagen.
#
#   m3niri-wallpaper /ruta/al/fondo.jpg   aplica y guarda el fondo
#   m3niri-wallpaper --restore            reaplica el último fondo guardado
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/m3niri"
STATE_FILE="$CONFIG_DIR/wallpaper"

usage() {
    cat <<EOF
Uso: m3niri-wallpaper RUTA
     m3niri-wallpaper --restore

RUTA debe ser una imagen soportada por swaybg (jpg, png, webp...).
El fondo se guarda en $STATE_FILE
EOF
}

notify_shell() {
    local path="$1"
    if command -v qs >/dev/null 2>&1; then
        qs -c m3niri ipc call m3niri setWallpaper "$path" >/dev/null 2>&1 || true
    fi
}

apply_wallpaper() {
    local path="$1"
    if ! command -v swaybg >/dev/null 2>&1; then
        echo "Aviso: swaybg no está instalado; solo se actualizará la paleta." >&2
        notify_shell "$path"
        return 0
    fi

    pkill -x swaybg 2>/dev/null || true
    setsid swaybg -i "$path" -m fill >/dev/null 2>&1 &
    notify_shell "$path"
    echo "Fondo aplicado: $path"
}

restore_wallpaper() {
    if [[ ! -s "$STATE_FILE" ]]; then
        echo "No hay ningún fondo guardado en $STATE_FILE" >&2
        echo "Ejecuta primero: m3niri-wallpaper /ruta/al/fondo.jpg" >&2
        return 1
    fi
    local path
    path="$(<"$STATE_FILE")"
    if [[ ! -f "$path" ]]; then
        echo "El fondo guardado ya no existe: $path" >&2
        return 1
    fi
    apply_wallpaper "$path"
}

case "${1:-}" in
    ""|-h|--help)
        usage
        [[ -n "${1:-}" ]] || exit 2
        ;;
    --restore)
        restore_wallpaper
        ;;
    *)
        if [[ $# -gt 1 ]]; then
            usage
            exit 2
        fi
        if [[ ! -f "$1" ]]; then
            echo "No existe el archivo: $1" >&2
            exit 1
        fi
        path="$(realpath -- "$1")"
        mkdir -p "$CONFIG_DIR"
        printf '%s\n' "$path" > "$STATE_FILE"
        apply_wallpaper "$path"
        ;;
esac
