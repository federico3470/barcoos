#!/usr/bin/env bash
# Funciones compartidas por los scripts de construcción de BarcoOS.
# Se debe cargar con: source scripts/lib.sh

set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
PACKAGES_DIR="$ROOT_DIR/packages"
REPO_DIR="${BARCOOS_REPO_DIR:-/var/cache/barcoos/repo}"
BUILD_DIR="${BARCOOS_BUILD_DIR:-/var/tmp/barcoos-build}"
PROFILE_STAGE="$BUILD_DIR/profile"
OUT_DIR="${BARCOOS_OUT_DIR:-$ROOT_DIR/out}"

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_RESET=$'\033[0m'
    C_INFO=$'\033[1;36m'
    C_WARN=$'\033[1;33m'
    C_ERROR=$'\033[1;31m'
else
    C_RESET=""
    C_INFO=""
    C_WARN=""
    C_ERROR=""
fi

info() {
    printf '%s[barcoos]%s %s\n' "$C_INFO" "$C_RESET" "$*"
}

warn() {
    printf '%s[barcoos] AVISO:%s %s\n' "$C_WARN" "$C_RESET" "$*" >&2
}

die() {
    printf '%s[barcoos] ERROR:%s %s\n' "$C_ERROR" "$C_RESET" "$*" >&2
    exit 1
}

require_pacman() {
    command -v pacman >/dev/null 2>&1 \
        || die "No se encontró pacman. Ejecuta este script en Arch Linux."
}

require_non_root() {
    if ((EUID == 0)); then
        die "No ejecutes este script como root: makepkg se niega a compilar como root.
Usa tu usuario normal; el script pedirá sudo solo para las operaciones que lo necesiten."
    fi
}

require_cmd() {
    local cmd
    for cmd in "$@"; do
        command -v "$cmd" >/dev/null 2>&1 \
            || die "Falta el comando '$cmd'. Instala las dependencias con: sudo ./scripts/install-deps.sh"
    done
}

validate_repo_path() {
    [[ -n "$REPO_DIR" ]] || die "BARCOOS_REPO_DIR está vacío."
    [[ "$REPO_DIR" == /* ]] || die "BARCOOS_REPO_DIR debe ser una ruta absoluta."
    case "$REPO_DIR" in
        *" "*) die "La ruta del repositorio no puede contener espacios: $REPO_DIR" ;;
        *[!A-Za-z0-9._/-]*) die "La ruta del repositorio contiene caracteres no admitidos: $REPO_DIR" ;;
    esac
}

validate_build_path() {
    [[ -n "$BUILD_DIR" ]] || die "BARCOOS_BUILD_DIR está vacío."
    [[ "$BUILD_DIR" == /* ]] || die "BARCOOS_BUILD_DIR debe ser una ruta absoluta."
    case "$BUILD_DIR" in
        *" "*) die "La ruta de trabajo no puede contener espacios: $BUILD_DIR" ;;
    esac
}

ensure_repo_dir() {
    if [[ -d "$REPO_DIR" && -w "$REPO_DIR" ]]; then
        return 0
    fi
    require_cmd sudo
    info "Creando el repositorio local en $REPO_DIR (requiere sudo)…"
    sudo mkdir -p "$REPO_DIR"
    sudo chown "$(id -u):$(id -g)" "$REPO_DIR"
}

safe_rm_rf() {
    local target="${1:-}"
    [[ -n "$target" ]] || die "safe_rm_rf necesita una ruta."
    case "$target" in
        "/" | "$HOME" | "$ROOT_DIR")
            die "Se ha bloqueado un borrado peligroso: $target"
            ;;
    esac
    rm -rf -- "$target"
}
