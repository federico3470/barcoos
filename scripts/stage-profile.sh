#!/usr/bin/env bash
# Prepara un perfil ArchISO temporal con Calamares, scripts de destino y el
# repositorio local ya configurado. No compila la ISO.
#
# Uso: ./scripts/stage-profile.sh

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_pacman
require_cmd sed
validate_repo_path
validate_build_path

[[ -d "$ROOT_DIR/iso" ]] || die "Falta el directorio iso/."
[[ -d "$ROOT_DIR/installer/calamares" ]] || die "Falta installer/calamares/."
[[ -d "$ROOT_DIR/installer/target" ]] || die "Falta installer/target/."

if [[ ! -e "$REPO_DIR/barcoos-local.db" && ! -e "$REPO_DIR/barcoos-local.db.tar.zst" ]]; then
    die "No existe la base de datos del repositorio. Ejecuta antes ./scripts/make-repo.sh"
fi

info "Preparando el perfil en $PROFILE_STAGE…"
safe_rm_rf "$PROFILE_STAGE"
mkdir -p "$PROFILE_STAGE"

# Perfil base: kernel, arranque, airootfs y lista de paquetes.
cp -a "$ROOT_DIR/iso/." "$PROFILE_STAGE/"

# Calamares: configuración, módulos y recursos de marca.
install -d "$PROFILE_STAGE/airootfs/etc/calamares"
cp -a "$ROOT_DIR/installer/calamares/etc/calamares/." \
    "$PROFILE_STAGE/airootfs/etc/calamares/"

install -d "$PROFILE_STAGE/airootfs/usr/share/calamares"
cp -a "$ROOT_DIR/installer/calamares/usr/share/calamares/." \
    "$PROFILE_STAGE/airootfs/usr/share/calamares/"

# Script de postinstalación y pacman.conf limpio del sistema destino.
install -Dm755 "$ROOT_DIR/installer/target/barco-target-setup" \
    "$PROFILE_STAGE/airootfs/usr/local/bin/barco-target-setup"
install -Dm644 "$ROOT_DIR/installer/target/pacman.conf" \
    "$PROFILE_STAGE/airootfs/usr/share/barcoos/target/pacman.conf"

# Repositorio local: solo se usa durante la construcción de la ISO.
sed "s|@BARCOOS_REPO@|$REPO_DIR|g" \
    "$ROOT_DIR/iso/pacman.conf" >"$PROFILE_STAGE/pacman.conf"
if grep -q '@BARCOOS_REPO@' "$PROFILE_STAGE/pacman.conf"; then
    die "No se pudo sustituir @BARCOOS_REPO@ en pacman.conf."
fi

# Los permisos de ejecución no se conservan al copiar desde algunos sistemas.
chmod 0755 \
    "$PROFILE_STAGE/airootfs/usr/local/bin/barco-live-installer" \
    "$PROFILE_STAGE/airootfs/usr/local/bin/barco-network" \
    "$PROFILE_STAGE/airootfs/usr/local/bin/barco-target-setup" \
    "$PROFILE_STAGE/profiledef.sh"

install -d "$PROFILE_STAGE/airootfs/etc/barcoos"
{
    printf 'BARCOOS_BUILD_DATE=%s\n' "$(date -u --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y-%m-%dT%H:%M:%SZ)"
    printf 'BARCOOS_REPO=%s\n' "$REPO_DIR"
    printf 'BARCOOS_VERSION=1.0\n'
} >"$PROFILE_STAGE/airootfs/etc/barcoos/build-info"

# Comprobaciones rápidas para no llegar a mkarchiso con recursos ausentes.
branding="$PROFILE_STAGE/airootfs/usr/share/calamares/branding/barcoos"
for recurso in \
    branding.desc icon.png logo.png banner.png welcome.png \
    show.qml stylesheet.qss \
    software-oficina.png software-multimedia.png software-diseno.png \
    software-desarrollo.png software-educacion.png software-impresion.png; do
    [[ -f "$branding/$recurso" ]] || die "Falta el recurso de Calamares: $recurso"
done

for modulo in settings.conf modules/packagechooser-software.conf \
    modules/partition.conf modules/users.conf modules/unpackfs.conf \
    modules/shellprocess-target.conf; do
    [[ -f "$PROFILE_STAGE/airootfs/etc/calamares/$modulo" ]] \
        || die "Falta el módulo de Calamares: $modulo"
done

[[ -f "$PROFILE_STAGE/airootfs/usr/share/barcoos/target/pacman.conf" ]] \
    || die "Falta el pacman.conf del sistema destino."
[[ -x "$PROFILE_STAGE/airootfs/usr/local/bin/barco-target-setup" ]] \
    || die "barco-target-setup no es ejecutable."

info "Perfil preparado: $PROFILE_STAGE"
info "Repositorio local: $REPO_DIR"
