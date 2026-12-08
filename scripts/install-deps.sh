#!/usr/bin/env bash
# Instala en Arch Linux las dependencias para compilar BarcoOS.
# Uso: sudo ./scripts/install-deps.sh

set -euo pipefail

if ((EUID != 0)); then
    exec sudo -- "$0" "$@"
fi

if ! command -v pacman >/dev/null 2>&1; then
    printf 'ERROR: este script requiere pacman y Arch Linux.\n' >&2
    exit 1
fi

paquetes=(
    # Base de compilación
    base-devel
    git
    curl
    wget
    cmake
    ninja
    extra-cmake-modules
    libglvnd

    # ArchISO y gestores de arranque
    archiso
    grub
    syslinux
    squashfs-tools
    libisoburn
    dosfstools
    mtools

    # Calamares 3.4.x con Qt6, Python y QML
    kcoreaddons
    kpmcore
    libpwquality
    python
    qt6-base
    qt6-declarative
    qt6-svg
    qt6-tools
    qt6-translations
    yaml-cpp

    # Barco Store y validación
    flatpak
    desktop-file-utils
    python-yaml
    python-jsonschema
    nodejs
    jq
    shellcheck
)

printf '[barcoos] Instalando dependencias de compilación…\n'
pacman -S --needed --noconfirm "${paquetes[@]}"

printf '\n[barcoos] Dependencias instaladas.\n'
printf 'Siguiente paso: ./scripts/build.sh\n'
