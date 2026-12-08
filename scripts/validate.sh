#!/usr/bin/env bash
# Comprueba la configuración de BarcoOS sin construir la ISO.
# Uso: bash scripts/validate.sh

set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
FAILS=0
WARNINGS=0

section() {
    printf '\n== %s ==\n' "$*"
}

ok() {
    printf '  ok  %s\n' "$*"
}

fail() {
    printf '  ERROR  %s\n' "$*" >&2
    FAILS=$((FAILS + 1))
}

warn() {
    printf '  aviso  %s\n' "$*" >&2
    WARNINGS=$((WARNINGS + 1))
}

check_file() {
    if [[ -f "$ROOT_DIR/$1" ]]; then
        ok "$1"
    else
        fail "falta $1"
    fi
}

section "Archivos obligatorios"
for archivo in \
    README.md LICENSE \
    iso/profiledef.sh iso/packages.x86_64 iso/pacman.conf \
    iso/grub/grub.cfg iso/syslinux/syslinux.cfg \
    iso/airootfs/etc/mkinitcpio.conf.d/archiso.conf \
    iso/airootfs/usr/local/bin/barco-live-installer \
    installer/calamares/etc/calamares/settings.conf \
    installer/target/barco-target-setup \
    installer/target/pacman.conf \
    packages/calamares/PKGBUILD \
    packages/barco-store/PKGBUILD \
    packages/barcoos-branding/PKGBUILD \
    packages/ckbcomp/PKGBUILD \
    packages/m3niri/PKGBUILD packages/m3niri/greetd-config.toml m3niri/shell.qml m3niri/services/Niri.qml \
    m3niri/components/Bar.qml packages/m3niri/barcoos-session \
    packages/m3niri/barcoos-update \
    m3niri/components/Island.qml m3niri/components/IslandPanel.qml \
    m3niri/components/IslandChip.qml m3niri/components/IslandButton.qml \
    store/barco-store store/barco-store.desktop \
    store/barco-store.svg store/barco-store.png \
    store/barco_store/web/index.html; do
    check_file "$archivo"
done

section "Sintaxis de scripts de shell"
while IFS= read -r -d '' archivo; do
    primera="$(head -n 1 "$archivo" 2>/dev/null || true)"
    case "$primera" in
        '#!'*bash* | '#!'*/sh*)
            if ! bash -n "$archivo"; then
                fail "sintaxis inválida en ${archivo#"$ROOT_DIR/"}"
            fi
            ;;
    esac
done < <(
    find "$ROOT_DIR" -type d \( -name .git -o -name node_modules -o -name __pycache__ \) -prune -o \
        -type f -print0
)
ok "scripts revisados con bash -n"

PYTHON="$(command -v python3 || command -v python || true)"
if [[ -n "$PYTHON" ]]; then
    section "Python de Barco Store"
    if "$PYTHON" -m compileall -q "$ROOT_DIR/store"; then
        ok "código Python compilado"
    else
        fail "Python no pudo compilar el código de la tienda"
    fi

    if (cd "$ROOT_DIR/store" && "$PYTHON" -m unittest discover -s tests -t . -v); then
        ok "pruebas de la tienda superadas"
    else
        fail "alguna prueba de la tienda falló"
    fi

    section "YAML de Calamares"
    if "$PYTHON" -c 'import yaml' 2>/dev/null; then
        while IFS= read -r -d '' archivo; do
            if ! "$PYTHON" -c \
                'import sys, yaml; yaml.safe_load(open(sys.argv[1], encoding="utf-8"))' \
                "$archivo"; then
                fail "YAML inválido en ${archivo#"$ROOT_DIR/"}"
            fi
        done < <(
            find "$ROOT_DIR/installer/calamares" -type f \
                \( -name '*.conf' -o -name 'branding.desc' \) -print0
        )
        ok "YAML revisado"
    else
        warn "python-yaml no está instalado; se omite la validación YAML"
    fi
else
    warn "Python no está instalado; se omiten las pruebas de la tienda y el YAML"
fi

section "Recursos de marca y Calamares"
branding="$ROOT_DIR/installer/calamares/usr/share/calamares/branding/barcoos"
for recurso in \
    branding.desc icon.png logo.png banner.png welcome.png \
    show.qml stylesheet.qss \
    software-oficina.png software-multimedia.png software-diseno.png \
    software-desarrollo.png software-educacion.png software-impresion.png; do
    if [[ -f "$branding/$recurso" ]]; then
        ok "branding/$recurso"
    else
        fail "falta branding/$recurso"
    fi
done

while IFS= read -r captura; do
    if [[ -n "$captura" && ! -f "$branding/$captura" ]]; then
        fail "packagechooser apunta a una captura inexistente: $captura"
    fi
done < <(
    sed -n 's/^[[:space:]]*screenshot:[[:space:]]*"\(.*\)"[[:space:]]*$/\1/p' \
        "$ROOT_DIR/installer/calamares/etc/calamares/modules/packagechooser-software.conf"
)

section "Integración M3Niri"
if grep -q '^m3niri$' "$ROOT_DIR/iso/packages.x86_64"; then
    ok "la ISO incluye el paquete m3niri"
else
    fail "la ISO no incluye m3niri"
fi
if grep -Fq 'niri/m3niri.kdl' "$ROOT_DIR/packages/m3niri/barcoos-session"; then
    ok "la sesión instala el include de M3Niri"
else
    fail "la sesión no configura el include de M3Niri"
fi
if grep -q 'systemctl enable greetd.service' "$ROOT_DIR/installer/target/barco-target-setup"; then
    ok "el sistema instalado activa greetd"
else
    fail "el postinstalador no activa greetd"
fi
if grep -q 'agreety --cmd /usr/bin/barcoos-session' "$ROOT_DIR/packages/m3niri/greetd-config.toml"; then
    ok "greetd inicia la sesión BarcoOS"
else
    fail "greetd no tiene configurada la sesión BarcoOS"
fi

if grep -q 'function toggleIsland' "$ROOT_DIR/m3niri/shell.qml" \
    && grep -q 'Mod+I' "$ROOT_DIR/m3niri/niri/m3niri.kdl"; then
    ok "la isla dinámica tiene IPC y atajo Mod+I"
else
    fail "falta el IPC toggleIsland o el atajo Mod+I"
fi

if grep -q 'setOutputMode' "$ROOT_DIR/m3niri/components/IslandPanel.qml" \
    && grep -q 'setOutputVrr' "$ROOT_DIR/m3niri/services/Niri.qml"; then
    ok "la isla controla resolución, Hz y VRR por niri"
else
    fail "la isla no está conectada a los controles de pantalla de niri"
fi

if grep -q 'build_one m3niri' "$ROOT_DIR/scripts/build-packages.sh"; then
    ok "el constructor compila m3niri"
else
    fail "build-packages.sh no compila m3niri"
fi

section "Integración ArchISO"
if grep -q '@BARCOOS_REPO@' "$ROOT_DIR/iso/pacman.conf"; then
    ok "iso/pacman.conf contiene @BARCOOS_REPO@"
else
    fail "iso/pacman.conf no contiene @BARCOOS_REPO@"
fi

if grep -q 'install_dir="barco"' "$ROOT_DIR/iso/profiledef.sh"; then
    ok "install_dir=barco"
else
    fail "profiledef.sh no define install_dir=\"barco\""
fi

if grep -q '/run/archiso/bootmnt/barco/x86_64/airootfs.sfs' \
    "$ROOT_DIR/installer/calamares/etc/calamares/modules/unpackfs.conf"; then
    ok "unpackfs usa la ruta de install_dir=barco"
else
    fail "unpackfs no apunta a /run/archiso/bootmnt/barco/x86_64/airootfs.sfs"
fi

archiso_conf="$ROOT_DIR/iso/airootfs/etc/mkinitcpio.conf.d/archiso.conf"
for hook in archiso archiso_loop_mnt; do
    if grep -q "HOOKS=.* ${hook} " "$archiso_conf"; then
        ok "el initramfs live incluye el hook $hook"
    else
        fail "el initramfs live no incluye el hook $hook"
    fi
done

if grep -q '"/etc/mkinitcpio.conf.d/archiso.conf"' \
    "$ROOT_DIR/installer/calamares/etc/calamares/modules/unpackfs.conf"; then
    ok "unpackfs excluye los hooks archiso del sistema destino"
else
    fail "unpackfs no excluye /etc/mkinitcpio.conf.d/archiso.conf"
fi

if grep -q 'rm -f /etc/mkinitcpio.conf.d/archiso.conf' \
    "$ROOT_DIR/installer/target/barco-target-setup"; then
    ok "el sistema destino elimina los hooks archiso"
else
    fail "barco-target-setup no elimina /etc/mkinitcpio.conf.d/archiso.conf"
fi

if grep -qx 'syslinux' "$ROOT_DIR/iso/packages.x86_64"; then
    ok "la ISO incluye syslinux para el arranque BIOS"
else
    fail "iso/packages.x86_64 no incluye syslinux (mkarchiso lo necesita para BIOS)"
fi

if grep -q 'BARCO_SOFTWARE=' \
    "$ROOT_DIR/installer/calamares/etc/calamares/modules/shellprocess-target.conf" \
    && ! grep -q '^[[:space:]]*environment:' \
        "$ROOT_DIR/installer/calamares/etc/calamares/modules/shellprocess-target.conf"; then
    ok "la selección de software se pasa en la orden, no en environment"
else
    fail "shellprocess-target.conf debe pasar BARCO_SOFTWARE en la orden (environment no es fiable)"
fi

for modulo in packagechooser@software shellprocess@target unpackfs bootloader; do
    if grep -q -- "$modulo" "$ROOT_DIR/installer/calamares/etc/calamares/settings.conf"; then
        ok "settings.conf incluye $modulo"
    else
        fail "settings.conf no incluye $modulo"
    fi
done

if grep -q '@BARCOOS_REPO@' "$ROOT_DIR/installer/target/pacman.conf"; then
    fail "el pacman.conf del destino contiene el repositorio temporal"
else
    ok "el pacman.conf del destino está limpio"
fi

section "Tienda de aplicaciones"
if command -v node >/dev/null 2>&1; then
    if node --check "$ROOT_DIR/store/barco_store/web/app.js"; then
        ok "JavaScript de la tienda válido"
    else
        fail "JavaScript de la tienda no válido"
    fi
else
    warn "Node.js no está instalado; se omite la comprobación de app.js"
fi

if grep -q '__BARCO_TOKEN__' "$ROOT_DIR/store/barco_store/web/index.html"; then
    ok "la interfaz recibe el token del servidor"
else
    fail "index.html no contiene el marcador __BARCO_TOKEN__"
fi

if command -v desktop-file-validate >/dev/null 2>&1; then
    if desktop-file-validate "$ROOT_DIR/store/barco-store.desktop"; then
        ok "barco-store.desktop válido"
    else
        fail "barco-store.desktop no válido"
    fi
else
    warn "desktop-file-validate no está instalado; se omite la validación del .desktop"
fi

printf '\n'
if ((FAILS > 0)); then
    printf 'Validación fallida: %d error(es), %d aviso(s).\n' "$FAILS" "$WARNINGS" >&2
    exit 1
fi

printf 'Validación correcta: 0 errores, %d aviso(s).\n' "$WARNINGS"
