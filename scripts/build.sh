#!/usr/bin/env bash
# Construye la ISO completa de BarcoOS.
#
# Uso normal (como usuario, no como root):
#   bash scripts/build.sh
#
# Variables:
#   BARCOOS_SKIP_CALAMARES=1  reutiliza el paquete calamares ya compilado
#   BARCOOS_SKIP_PACKAGES=1   reutiliza todos los paquetes del repositorio
#   BARCOOS_SKIP_VALIDATE=1   omite las comprobaciones previas
#   BARCOOS_REPO_DIR=...      repositorio local (sin espacios)
#   BARCOOS_BUILD_DIR=...     directorio de trabajo (sin espacios)
#   BARCOOS_OUT_DIR=...       destino de la ISO

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_non_root
require_pacman
require_cmd sudo
require_cmd mkarchiso
validate_repo_path
validate_build_path

# Pedir la contraseña una sola vez; mkarchiso necesita root.
sudo -v

if [[ "${BARCOOS_SKIP_VALIDATE:-0}" != "1" ]]; then
    info "Validando la configuración antes de compilar…"
    bash "$ROOT_DIR/scripts/validate.sh"
fi

if [[ "${BARCOOS_SKIP_PACKAGES:-0}" != "1" ]]; then
    bash "$ROOT_DIR/scripts/build-packages.sh"
else
    info "Se reutilizan los paquetes ya presentes en $REPO_DIR."
fi

bash "$ROOT_DIR/scripts/make-repo.sh"
bash "$ROOT_DIR/scripts/stage-profile.sh"

safe_rm_rf "$BUILD_DIR/work"
safe_rm_rf "$BUILD_DIR/out"
mkdir -p "$BUILD_DIR/out"

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-$(date +%s)}"
mkarchiso_bin="$(command -v mkarchiso)"

info "Construyendo la ISO con mkarchiso…"
if ! sudo env SOURCE_DATE_EPOCH="$SOURCE_DATE_EPOCH" LC_ALL=C.UTF-8 \
    "$mkarchiso_bin" -v -r -w "$BUILD_DIR/work" -o "$BUILD_DIR/out" "$PROFILE_STAGE"; then
    die "mkarchiso falló. Revisa la salida anterior."
fi

shopt -s nullglob
isos=("$BUILD_DIR/out"/*.iso)
if ((${#isos[@]} == 0)); then
    die "mkarchiso terminó pero no se encontró ninguna ISO en $BUILD_DIR/out."
fi

mkdir -p "$OUT_DIR"
for iso in "${isos[@]}"; do
    nombre="$(basename "$iso")"
    cp -f "$iso" "$OUT_DIR/$nombre"
    (
        cd "$OUT_DIR"
        sha256sum "$nombre" >"$nombre.sha256"
    )
    info "ISO generada: $OUT_DIR/$nombre"
    cat "$OUT_DIR/$nombre.sha256"
done

info "Listo. Puedes escribir la ISO con dd o con tu herramienta habitual."
