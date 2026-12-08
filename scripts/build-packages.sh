#!/usr/bin/env bash
# Compila los paquetes propios y qt6-m3shapes-git (AUR), y los deja en el repositorio local.
# No se puede ejecutar como root porque makepkg lo prohíbe.
#
# Variables útiles:
#   BARCOOS_REPO_DIR=/var/cache/barcoos/repo
#   BARCOOS_BUILD_DIR=/var/tmp/barcoos-build
#   BARCOOS_SKIP_CALAMARES=1   reutiliza el paquete calamares ya compilado
#   BARCOOS_SKIP_M3SHAPES=1    reutiliza qt6-m3shapes-git del repositorio local

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_non_root
require_pacman
require_cmd makepkg
validate_build_path
validate_repo_path
ensure_repo_dir

build_one() {
    local nombre="$1"
    local directorio="$PACKAGES_DIR/$nombre"

    [[ -f "$directorio/PKGBUILD" ]] \
        || die "No existe el PKGBUILD de $nombre en $directorio"

    info "Compilando $nombre…"
    (
        cd "$directorio"
        PKGDEST="$REPO_DIR" makepkg --syncdeps --noconfirm --cleanbuild --force
    )
}

# makepkg y algunas herramientas de compilación tienen problemas con rutas
# que contienen espacios. Si el proyecto está en una ruta así, se compila una
# copia limpia en BARCOOS_BUILD_DIR.
if [[ "$ROOT_DIR" == *" "* ]]; then
    SRC_ROOT="$BUILD_DIR/src"
    info "La ruta del proyecto contiene espacios; se usará $SRC_ROOT para compilar."
    safe_rm_rf "$SRC_ROOT"
    mkdir -p "$SRC_ROOT"
    cp -a "$ROOT_DIR/packages" "$ROOT_DIR/store" "$ROOT_DIR/branding" \
        "$ROOT_DIR/LICENSE" "$ROOT_DIR/m3niri" "$SRC_ROOT/"
    PACKAGES_DIR="$SRC_ROOT/packages"
fi

build_one ckbcomp
build_one barcoos-branding
build_one barco-store

build_m3shapes() {
    local aur_dir="$BUILD_DIR/aur/qt6-m3shapes-git"
    local built_pkg

    if [[ "${BARCOOS_SKIP_M3SHAPES:-0}" != "1" ]]; then
        require_cmd git
        mkdir -p "$(dirname "$aur_dir")"
        if [[ -d "$aur_dir/.git" ]]; then
            git -C "$aur_dir" pull --ff-only
        else
            git clone https://aur.archlinux.org/qt6-m3shapes-git.git "$aur_dir"
        fi
        info "Compilando dependencia AUR qt6-m3shapes-git…"
        ( cd "$aur_dir" && PKGDEST="$REPO_DIR" makepkg --syncdeps --noconfirm --cleanbuild --force )
    else
        info "Se reutiliza qt6-m3shapes-git del repositorio local."
    fi

    built_pkg="$(find "$REPO_DIR" -maxdepth 1 -type f -name 'qt6-m3shapes-git-*.pkg.tar.*' | sort -V | tail -n 1)"
    [[ -n "$built_pkg" ]] || die "No se encontró qt6-m3shapes-git en $REPO_DIR."
    info "Instalando qt6-m3shapes-git en el host para resolver la dependencia de m3niri."
    sudo pacman -U --needed --noconfirm "$built_pkg"
}

build_m3shapes
build_one m3niri

if [[ "${BARCOOS_SKIP_CALAMARES:-0}" == "1" ]]; then
    if ! compgen -G "$REPO_DIR/calamares-[0-9]*.pkg.tar.*" >/dev/null; then
        die "BARCOOS_SKIP_CALAMARES=1, pero no hay ningún paquete calamares en $REPO_DIR."
    fi
    info "Se reutiliza el paquete calamares ya compilado."
else
    build_one calamares
fi

info "Paquetes disponibles en $REPO_DIR:"
find "$REPO_DIR" -maxdepth 1 -type f -name '*.pkg.tar.*' -printf '  %f\n' | sort
