# Construir la ISO de BarcoOS

BarcoOS se construye con **ArchISO** a partir del perfil que está en `iso/`.
El resultado es una ISO híbrida que arranca en BIOS (Syslinux) y en UEFI
(GRUB), con Calamares y Barco Store incluidos en el medio live.

> La ISO **no se puede compilar desde Windows**. Hace falta un host Arch Linux:
> un equipo físico, una máquina virtual, un contenedor privilegiado o un runner
> de GitHub Actions.

## Requisitos

- Arch Linux x86_64 actualizado (o un contenedor Arch con privilegios).
- 20 GB de espacio libre como mínimo; 30 GB es más cómodo.
- 4 GB de RAM; 8 GB recomendados para compilar Calamares.
- Conexión a internet para descargar paquetes y código fuente.
- Un usuario normal con `sudo`. `makepkg` se niega a ejecutarse como root.

## 1. Instalar dependencias

```bash
sudo ./scripts/install-deps.sh
```

El script instala `archiso`, `base-devel`, las dependencias de Qt6/KDE que
necesita Calamares, Quickshell, Niri, PipeWire, Python, Flatpak y las herramientas
de validación. La compilación también descarga y compila `qt6-m3shapes-git` desde
AUR porque M3Niri lo necesita.

Si prefieres hacerlo a mano, el paquete imprescindible es `archiso`; el resto
está listado en `scripts/install-deps.sh`.

## 2. Construir

```bash
bash scripts/build.sh
```

No lo ejecutes con `sudo`. El script pide la contraseña una vez y usa `sudo`
solo para `mkarchiso` y para crear el repositorio local si hace falta.

La ISO se copia a `out/`:

```text
out/barcoos-AAAA.MM.DD-x86_64.iso
out/barcoos-AAAA.MM.DD-x86_64.iso.sha256
```

El nombre exacto depende de `iso_version` en `iso/profiledef.sh`.

### Qué hace el script

1. Ejecuta `scripts/validate.sh`.
2. Compila los paquetes locales con `makepkg`:
   - `ckbcomp`
   - `barcoos-branding`
   - `barco-store`
   - `qt6-m3shapes-git` (AUR, dependencia de M3Niri)
   - `m3niri`
   - `calamares` (compilación propia con Qt6, Python y `packagechooser`)
3. Crea el repositorio local en `/var/cache/barcoos/repo`.
4. Copia el perfil a `/var/tmp/barcoos-build/profile` y sustituye
   `@BARCOOS_REPO@` por la ruta real del repositorio.
5. Ejecuta `mkarchiso` y copia la ISO a `out/`.

## Variables de entorno

| Variable | Efecto | Valor por defecto |
|---|---|---|
| `BARCOOS_SKIP_CALAMARES=1` | Reutiliza el paquete `calamares` ya compilado | desactivado |
| `BARCOOS_SKIP_M3SHAPES=1` | Reutiliza `qt6-m3shapes-git` ya presente en el repositorio local | desactivado |
| `BARCOOS_SKIP_PACKAGES=1` | No compila ningún paquete; usa el repositorio existente | desactivado |
| `BARCOOS_SKIP_VALIDATE=1` | Omite `scripts/validate.sh` | desactivado |
| `BARCOOS_REPO_DIR` | Repositorio local; debe ser una ruta absoluta sin espacios | `/var/cache/barcoos/repo` |
| `BARCOOS_BUILD_DIR` | Directorio de trabajo de ArchISO; sin espacios | `/var/tmp/barcoos-build` |
| `BARCOOS_OUT_DIR` | Destino final de la ISO | `out/` del proyecto |
| `SOURCE_DATE_EPOCH` | Fecha reproducible para ArchISO | ahora |

Ejemplo para repetir una compilación sin recompilar Calamares:

```bash
BARCOOS_SKIP_CALAMARES=1 bash scripts/build.sh
```

## Compilación por pasos

Si quieres depurar una parte concreta:

```bash
bash scripts/build-packages.sh   # deja los paquetes en /var/cache/barcoos/repo
bash scripts/make-repo.sh        # actualiza barcoos-local.db
bash scripts/stage-profile.sh    # prepara /var/tmp/barcoos-build/profile
bash scripts/validate.sh         # comprueba configuración y pruebas
```

Después puedes ejecutar `mkarchiso` a mano:

```bash
sudo mkarchiso -v -w /var/tmp/barcoos-build/work \
  -o /var/tmp/barcoos-build/out /var/tmp/barcoos-build/profile
```

## Probar la ISO

En un equipo con QEMU y KVM:

```bash
qemu-system-x86_64 \
  -m 4096 -enable-kvm \
  -cpu host -smp 2 \
  -cdrom out/barcoos-*.iso
```

Para probar UEFI necesitas OVMF:

```bash
qemu-system-x86_64 \
  -m 4096 -enable-kvm -cpu host -smp 2 \
  -bios /usr/share/edk2/x64/OVMF.4m.fd \
  -cdrom out/barcoos-*.iso
```

El modo live usa `copytoram=n` a propósito: Calamares necesita que
`/run/archiso/bootmnt/barco/x86_64/airootfs.sfs` siga montado durante la
instalación. No cambies ese parámetro en las entradas de arranque.

## Escribir en un USB

```bash
lsblk
sudo dd if=out/barcoos-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

Sustituye `/dev/sdX` por el dispositivo correcto. **dd borra el contenido del
dispositivo sin pedir confirmación.**

## GitHub Actions

- `.github/workflows/validate.yml` valida el repositorio en cada push o pull
  request.
- `.github/workflows/build-iso.yml` compila la ISO manualmente o al publicar
  una etiqueta `v*`. El artefacto queda disponible en la ejecución del
  workflow.

La compilación en la nube usa un contenedor Arch Linux privilegiado porque
`mkarchiso` necesita montar sistemas de archivos y crear imágenes de arranque.

## Limitaciones conocidas

- M3Niri se incluye como escritorio del sistema instalado. La sesión usa greetd,
  Niri y Quickshell; la integración y sus dependencias están descritas en
  [`INTEGRACION-SHELL.md`](INTEGRACION-SHELL.md).
- `qt6-m3shapes-git` se obtiene desde AUR. Revisa su PKGBUILD antes de compilarlo;
  AUR es contenido mantenido por terceros, no por Arch Linux ni por BarcoOS.
- La ISO se construye con los paquetes del momento; no es una instantánea
  congelada de Arch Linux. Para una versión reproducible, fija un snapshot de
  los repositorios y `SOURCE_DATE_EPOCH`.
- El repositorio local usa `SigLevel = Optional TrustAll` porque los paquetes
  se compilan en el mismo equipo. No está pensado para publicarse en internet.

## Problemas

Consulta [`SOLUCION-PROBLEMAS.md`](SOLUCION-PROBLEMAS.md) para errores de
`makepkg`, `mkarchiso`, arranque, Calamares, Flatpak y la tienda.
