#!/usr/bin/env bash
# Crea o actualiza la base de datos del repositorio local de BarcoOS.
# Uso: ./scripts/make-repo.sh

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_pacman
require_cmd repo-add
validate_repo_path
ensure_repo_dir

mapfile -t paquetes < <(
    find "$REPO_DIR" -maxdepth 1 -type f \
        \( -name '*.pkg.tar.zst' -o -name '*.pkg.tar.xz' \) -print | sort
)

if ((${#paquetes[@]} == 0)); then
    die "No hay paquetes en $REPO_DIR. Ejecuta antes ./scripts/build-packages.sh"
fi

db="$REPO_DIR/barcoos-local.db.tar.zst"

info "Actualizando $db con ${#paquetes[@]} paquete(s)…"
repo-add --quiet --remove "$db" "${paquetes[@]}"

# repo-add crea los enlaces .db y .files, pero los aseguramos por si acaso.
ln -sfn "$(basename "$db")" "$REPO_DIR/barcoos-local.db"
ln -sfn "barcoos-local.files.tar.zst" "$REPO_DIR/barcoos-local.files"

info "Repositorio listo: $REPO_DIR"
