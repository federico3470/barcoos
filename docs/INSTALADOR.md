# El instalador: «Bienvenido a BarcoOS»

BarcoOS usa **Calamares 3.4.3** con una compilación propia que incluye Qt6,
Python y el módulo `packagechooser`. La configuración está en
`installer/calamares/` y se copia al medio live durante
`scripts/stage-profile.sh`.

## Flujo de instalación

La secuencia está definida en
`installer/calamares/etc/calamares/settings.conf`.

| Fase | Módulo | Qué hace |
|---|---|---|
| Bienvenida | `welcome` | Presenta «Bienvenido a BarcoOS» y comprueba requisitos |
| Idioma | `locale` | Región, zona horaria y locale |
| Teclado | `keyboard` | Distribución y variante |
| Particiones | `partition` | Particionado manual o automático, LUKS y LVM |
| Usuario | `users` | Usuario, contraseña, hostname y contraseña de root |
| Software | `packagechooser@software` | Grupos opcionales de software |
| Resumen | `summary` | Revisión antes de instalar |
| Ejecución | varios | Copia del sistema, configuración y arranque |

### Orden de ejecución

```text
partition → mount → unpackfs → machineid → locale → keyboard → localecfg
→ fstab → networkcfg → users → hwclock → shellprocess@liveprep
→ shellprocess@target → initcpiocfg → initcpio → grubcfg → bootloader → umount
```

El orden es importante:

- `unpackfs` copia el sistema live completo. Después se eliminan los paquetes
  exclusivos del medio live.
- `shellprocess@target` configura el sistema destino **antes** de generar el
  initramfs y el menú de GRUB.
- `initcpiocfg` ajusta los hooks de `mkinitcpio` y `initcpio` genera la imagen.
- `grubcfg` escribe `/etc/default/grub` y `bootloader` instala GRUB y ejecuta
  `grub-mkconfig`.

## Marca y textos

El branding está en:

```text
installer/calamares/usr/share/calamares/branding/barcoos/
├── branding.desc
├── banner.png
├── icon.png
├── logo.png
├── welcome.png
├── show.qml
├── stylesheet.qss
└── software-*.png
```

`branding.desc` define:

- `productName: "BarcoOS"`
- `versionedName: "BarcoOS 1.0 «Marea»"`
- `bootloaderEntryName: "BarcoOS"`
- colores de la barra lateral y de la navegación
- imágenes del asistente y presentación animada

Para cambiar el nombre visible, edita `branding.desc`. Para cambiar el nombre
del sistema instalado, edita también `branding/os-release` y el paquete
`barcoos-branding`.

Los textos de la interfaz de Calamares están en español porque el medio live
arranca con `LANG=es_ES.UTF-8`. Calamares incluye sus propias traducciones; los
textos propios se pueden traducir con claves `[es]` en los archivos de
configuración.

## Software opcional

El selector se configura en
`installer/calamares/etc/calamares/modules/packagechooser-software.conf` con
`method: legacy` y `mode: optionalmultiple`.

Cada grupo tiene un identificador y una captura:

```yaml
items:
  - id: oficina
    name: "Oficina"
    description: "LibreOffice, corrección ortográfica…"
    screenshot: "software-oficina.png"
```

Calamares guarda la selección en Global Storage con la clave
`packagechooser_software`, como una lista separada por comas. El módulo
`shellprocess@target` la pasa al script de destino:

```yaml
environment:
  - "BARCO_SOFTWARE=${gs[packagechooser_software]}"
```

`installer/target/barco-target-setup` traduce cada identificador a paquetes de
Arch Linux:

| Grupo | Paquetes |
|---|---|
| `oficina` | `libreoffice-fresh`, `libreoffice-fresh-es`, `hunspell-es_es`, `mythes-es`, `hyphen-es` |
| `multimedia` | `vlc`, `ffmpeg`, `yt-dlp` |
| `diseno` | `gimp`, `inkscape`, `krita` |
| `desarrollo` | `git`, `base-devel`, `code` |
| `educacion` | `gcompris-qt` |
| `impresion` | `cups`, `cups-pdf`, `system-config-printer` |

### Añadir un grupo

1. Añade el ítem en `packagechooser-software.conf` con un `id` nuevo.
2. Añade una captura en el directorio de branding con el nombre indicado.
3. Añade el caso correspondiente en `barco-target-setup`.
4. Ejecuta `bash scripts/validate.sh`.
5. Vuelve a construir la ISO.

## Sistema destino

`installer/target/barco-target-setup` es el script que se ejecuta dentro del
sistema recién copiado. Sus tareas son:

1. Instalar el `pacman.conf` limpio desde
   `/usr/share/barcoos/target/pacman.conf` (sin el repositorio temporal de la
   ISO).
2. Comprobar la configuración DNS copiada desde el medio live; si falta, usar
   DNS público para poder descargar paquetes.
3. Eliminar paquetes exclusivos del live: Calamares, Openbox, Xterm,
   `xorg-xmessage`, `ckbcomp`, `mkinitcpio-archiso`, `arch-install-scripts`,
   `squashfs-tools`, `rsync` y `partclone`. La pila de Xorg y
   `xf86-input-libinput` se conservan para integrar un shell X11.
4. Eliminar dependencias huérfanas.
5. Actualizar la base e instalar los grupos de software elegidos.
6. Habilitar NetworkManager, `systemd-resolved`, Bluetooth (si existe), CUPS
   (si se instaló) y `power-profiles-daemon`.
7. Borrar la configuración del instalador, el autologin de root, los scripts
   live y las cachés.
8. Reaplicar la identidad de BarcoOS con `/usr/share/barcoos/apply`.

Si algo falla, el script no interrumpe la instalación por un aviso: deja
constancia en `/etc/barcoos/instalacion-avisos.txt` y, si quedaron paquetes
pendientes, en `/etc/barcoos/LEEME-software-pendiente.txt`.

### Registros

| Registro | Contenido |
|---|---|
| `/var/log/barco-installer.log` | Salida de Calamares en el medio live |
| `/var/log/barcoos-postinstall.log` | Salida de `barco-target-setup` en el destino |
| `/etc/barcoos/instalacion-avisos.txt` | Resumen de avisos de la instalación |
| `/etc/barcoos/software-pendiente.txt` | Paquetes opcionales que no se pudieron instalar |

## Particionado y cifrado

- El particionado manual está permitido y muestra los discos con sus
  particiones anidadas (`drawNestedPartitions`).
- La página de particiones abre en **Borrar disco** (`eraseDisk`) para que se
  vean los discos detectados desde el primer momento; el usuario puede cambiar
  a instalación manual, LVM o LUKS antes de continuar.
- La swap se crea como **archivo de intercambio** (`initialSwapChoice: file`)
  para funcionar igual en discos pequeños, grandes y en máquinas virtuales.
- Se admiten `ext4`, `btrfs` y `xfs`.
- El cifrado LUKS se configura con `luksGeneration: luks1` para que GRUB pueda
  desbloquear el sistema en el arranque.
- El cargador instalado es GRUB, tanto en BIOS como en UEFI. El medio live usa
  Syslinux en BIOS y GRUB en UEFI.

## Máquinas virtuales

La imagen incluye lo necesario para instalarse y funcionar dentro de una VM:

- El initramfs lleva `kms` (ya viene en el `mkinitcpio.conf` de Arch) y los
  módulos `virtio`, `virtio_pci`, `virtio_blk`, `virtio_scsi`, `virtio_net` y
  `virtio_console`, añadidos por `barco-target-setup` en el sistema destino.
- La ISO incluye `qemu-guest-agent`, `spice-vdagent` y `open-vm-tools`.
- Si la instalación detecta una VM (`systemd-detect-virt --vm`), habilita el
  agente correspondiente (`qemu-guest-agent`, `spice-vdagentd`, `vmtoolsd` o
  `vboxservice`) para portapapeles, redimensionado de pantalla y apagado
  ordenado.
- Funciona con disco virtio (recomendado), SATA o NVMe; UEFI y BIOS.
- Para QEMU/KVM usa al menos 4 GB de RAM y 20 GB de disco.

## Arranque del medio live

- BIOS: Syslinux con menú gráfico y fondo `iso/syslinux/splash.png`.
- UEFI: GRUB con fondo de BarcoOS y entradas de instalador, modo seguro,
  consola de rescate, firmware UEFI, reinicio y apagado.
- Las entradas usan `copytoram=n` para que la imagen SquashFS siga disponible
  durante la instalación.

## El shell no está incluido

La ISO instala una base Arch Linux con Calamares, Flatpak, Barco Store y los
paquetes del sistema. **No instala el shell personalizado**. Ese shell se
integra como un paquete externo; consulta
[`INTEGRACION-SHELL.md`](INTEGRACION-SHELL.md).

## Comprobaciones antes de publicar

- [ ] La bienvenida dice «Bienvenido a BarcoOS».
- [ ] El nombre del producto es `BarcoOS` en todas las páginas.
- [ ] Se puede instalar en BIOS y en UEFI.
- [ ] Se puede instalar con LUKS y arrancar introduciendo la contraseña.
- [ ] Los grupos de software se instalan o quedan pendientes con un aviso claro.
- [ ] El sistema instalado arranca, tiene red y permite `sudo`.
- [ ] `barco-store` abre y detecta Flatpak.
- [ ] No queda `/etc/calamares` ni el autologin de root en el destino.
