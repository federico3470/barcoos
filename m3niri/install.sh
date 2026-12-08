#!/usr/bin/env bash
# M3Niri — instalador para Quickshell.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DEST="$CONFIG_HOME/quickshell/m3niri"
STATE_DIR="$CONFIG_HOME/m3niri"
BIN_DIR="$HOME/.local/bin"
SNIPPET="$STATE_DIR/m3niri.kdl"

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
bad()  { printf '  \033[33m!\033[0m %s\n' "$*"; }
info() { printf '  \033[34m·\033[0m %s\n' "$*"; }

usage() {
    cat <<EOF
Uso: ./install.sh [opciones]

  (sin opciones)   Instala M3Niri en ~/.config/quickshell/m3niri
  --uninstall      Elimina la shell y el helper m3niri-wallpaper
  -h, --help       Muestra esta ayuda

La configuración de usuario (~/.config/m3niri) se conserva al desinstalar.
EOF
}

uninstall() {
    rm -rf "$DEST"
    rm -f "$BIN_DIR/m3niri-wallpaper"
    bold "M3Niri desinstalado"
    info "Se conservaron $STATE_DIR (tema y fondo) y el snippet de niri."
    info "Recuerda quitar el include del snippet en ~/.config/niri/config.kdl."
}

install_shell() {
    bold "Instalando M3Niri"

    if ! command -v qs >/dev/null 2>&1; then
        bad "No se encontró 'qs'. Instala Quickshell antes de continuar."
        exit 1
    fi

    mkdir -p "$DEST" "$STATE_DIR" "$BIN_DIR"

    if command -v rsync >/dev/null 2>&1; then
        rsync -a --delete \
            "$REPO_DIR/shell.qml" \
            "$REPO_DIR/services" \
            "$REPO_DIR/components" \
            "$DEST/"
    else
        rm -rf "$DEST"
        mkdir -p "$DEST"
        cp -a "$REPO_DIR/shell.qml" "$REPO_DIR/services" \
              "$REPO_DIR/components" "$DEST/"
    fi

    install -m 755 "$REPO_DIR/scripts/set-wallpaper.sh" \
        "$BIN_DIR/m3niri-wallpaper"
    install -m 644 "$REPO_DIR/niri/m3niri.kdl" "$SNIPPET"

    ok "Shell instalada en $DEST"
    ok "Helper instalado en $BIN_DIR/m3niri-wallpaper"
    ok "Snippet de niri en $SNIPPET"

    if [[ -f "$STATE_DIR/theme.json" ]]; then
        info "Se conservó la configuración de tema existente."
    else
        info "Sin tema guardado: se usará el esquema vibrante por defecto."
    fi

    # Recarga una instancia en marcha, si existe. `qs ipc call` devuelve 0
    # aunque no haya instancia (solo imprime "No running instances"), así que
    # hay que inspeccionar la salida.
    local reload_out=""
    reload_out="$(qs -c m3niri ipc call m3niri reload 2>&1 || true)"
    if [[ "$reload_out" != *"No running instances"* ]]; then
        ok "Instancia en ejecución recargada."
    fi

    echo
    bold "Dependencias"
    local missing=0
    check_cmd() {
        local cmd="$1" label="$2" required="${3:-optional}"
        if command -v "$cmd" >/dev/null 2>&1; then
            ok "$label ($cmd)"
        else
            if [[ "$required" == "required" ]]; then
                bad "$label ($cmd) — OBLIGATORIO"
                missing=1
            else
                bad "$label ($cmd) — opcional"
            fi
        fi
    }

    check_cmd qs "Quickshell" required
    check_cmd niri "niri" optional
    check_cmd wpctl "PipeWire / wpctl" required
    check_cmd brightnessctl "brillo" optional
    check_cmd nmcli "NetworkManager" optional
    check_cmd bluetoothctl "Bluetooth (bluez)" optional
    check_cmd matugen "matugen (paletas)" optional
    check_cmd swaybg "swaybg (fondo)" optional
    check_cmd fc-list "fontconfig" optional

    if command -v fc-match >/dev/null 2>&1; then
        local family
        family="$(fc-match -f '%{family}' 'Google Sans Flex' 2>/dev/null || true)"
        if [[ "$family" == *"Google Sans Flex"* ]]; then
            ok "Fuente Google Sans Flex"
        else
            bad "Falta la fuente 'Google Sans Flex'"
        fi
        family="$(fc-match -f '%{family}' 'Material Symbols Rounded' 2>/dev/null || true)"
        if [[ "$family" == *"Material Symbols Rounded"* ]]; then
            ok "Fuente Material Symbols Rounded"
        else
            bad "Falta la fuente 'Material Symbols Rounded'"
        fi
    elif command -v fc-list >/dev/null 2>&1; then
        if fc-list | grep -i "Google Sans Flex" >/dev/null 2>&1; then
            ok "Fuente Google Sans Flex"
        else
            bad "Falta la fuente 'Google Sans Flex'"
        fi
        if fc-list | grep -i "Material Symbols Rounded" >/dev/null 2>&1; then
            ok "Fuente Material Symbols Rounded"
        else
            bad "Falta la fuente 'Material Symbols Rounded'"
        fi
    fi

    local m3shapes=""
    if [[ -d /usr/lib/qt6/qml/M3Shapes ]]; then
        m3shapes="/usr/lib/qt6/qml/M3Shapes"
    else
        m3shapes="$(find /usr/lib/qt6/qml -maxdepth 2 -iname 'M3Shapes' -print -quit 2>/dev/null || true)"
    fi
    if [[ -n "$m3shapes" ]]; then
        ok "Módulo QML M3Shapes (qt6-m3shapes-git)"
    else
        bad "Falta qt6-m3shapes-git (módulo QML M3Shapes)"
        missing=1
    fi

    echo
    bold "Siguiente paso: integración con niri"
    cat <<EOF
  Añade esta línea a ~/.config/niri/config.kdl:

      include "$SNIPPET"

  El snippet arranca la shell al iniciar sesión y define los atajos
  (Mod+D lanzador, Mod+Shift+C centro de control, Mod+Shift+Escape energía).
  Si ya usas Mod+D para otro lanzador, comenta esa línea.

  Arranque manual / prueba:

      qs -c m3niri

  Modo de demostración fuera de niri:

      M3NIRI_DEMO=1 qs -p "$REPO_DIR"
EOF

    if [[ "$missing" -ne 0 ]]; then
        echo
        bad "Faltan dependencias obligatorias. Revisa la lista anterior."
        exit 1
    fi
}

case "${1:-}" in
    --uninstall)
        uninstall
        ;;
    -h|--help)
        usage
        ;;
    "")
        install_shell
        ;;
    *)
        echo "Opción desconocida: $1" >&2
        usage
        exit 2
        ;;
esac
