# Personalizar BarcoOS

BarcoOS está pensado para que la identidad, los paquetes y el instalador se
puedan cambiar sin tocar el código de Calamares ni de la tienda.

## Nombre y versión

Los textos visibles están repartidos en estos archivos:

| Archivo | Qué contiene |
|---|---|
| `branding/os-release` | Nombre, versión, URL y logo del sistema |
| `branding/issue` | Mensaje de la consola |
| `branding/motd` | Mensaje del día |
| `installer/calamares/usr/share/calamares/branding/barcoos/branding.desc` | Nombre y versión en Calamares |
| `iso/profiledef.sh` | Nombre del archivo ISO, etiqueta y editor |
| `store/barco-store.desktop` | Nombre de la tienda |
| `README.md` y `docs/` | Documentación |

Después de cambiar el nombre, revisa que no queden referencias antiguas:

```bash
grep -R "BarcoOS" -n --exclude-dir=.git .
```

## Colores y logotipo

La identidad visual usa:

- Azul profundo: `#071a2b`
- Azul marino: `#0a283c`
- Turquesa: `#16a6a1`
- Aguamarina: `#7fd4cf`
- Dorado: `#f4b942`
- Blanco cálido: `#f5fafc`

El logotipo vectorial está en `branding/logo.svg`. Los PNG se generan con
`scripts/generate-assets.ps1` en Windows. En Linux puedes usar Inkscape,
ImageMagick o cualquier editor vectorial.

### Recursos que hay que mantener

| Archivo | Tamaño recomendado | Uso |
|---|---|---|
| `branding/logo.png` | 512×512 | Logo general |
| `branding/icon.png` | 256×256 | Icono de la distribución |
| `branding/wallpaper.png` | 1920×1080 | Fondo de GRUB y del sistema |
| `installer/.../banner.png` | 900×260 | Banner de Calamares |
| `installer/.../welcome.png` | 700×430 | Página de bienvenida |
| `installer/.../software-*.png` | 640×360 | Capturas de `packagechooser` |
| `iso/syslinux/splash.png` | 640×480 | Fondo del menú BIOS |
| `store/barco-store.svg` | vectorial | Icono de la tienda |
| `store/barco-store.png` | 256×256 | Icono de la tienda |

Si cambias un nombre de archivo, actualiza las referencias en
`branding.desc` y `packagechooser-software.conf`.

### Regenerar los PNG en Windows

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/generate-assets.ps1
```

El script sobrescribe los PNG de `branding/`, `store/`, `iso/syslinux/` y el
branding de Calamares. Es la forma más rápida de mantener todos los recursos
coordinados.

### Regenerar los PNG en Linux

Puedes convertir el SVG con Inkscape:

```bash
inkscape branding/logo.svg --export-type=png --export-filename=branding/logo.png -w 512 -h 512
```

Para el fondo y las capturas del instalador, parte de los PNG existentes o
crea composiciones propias respetando los tamaños de la tabla.

## Paquetes de la ISO

La lista está en `iso/packages.x86_64`. Todo lo que figure ahí acaba en el
airootfs y, por tanto, en el sistema instalado, salvo que
`installer/target/barco-target-setup` lo elimine después.

- Añade paquetes de los repositorios oficiales directamente por su nombre.
- Añade paquetes propios al repositorio local y a la lista.
- Si un paquete solo sirve para el medio live, añádelo también a la lista
  `live_only` del script de destino para que se elimine.
- Si un paquete debe quedarse en el sistema instalado, no lo borres en ese
  script.

La lista actual incluye `xorg-server`, `xorg-xinit` y
`xf86-input-libinput` para que un shell X11 pueda integrarse después. Openbox,
Xterm y las utilidades exclusivas del instalador sí se eliminan.

## Calamares

La secuencia y los módulos están en
`installer/calamares/etc/calamares/settings.conf`.

- Para cambiar el orden, edita las listas `show` y `exec`.
- Para añadir un módulo, crea su configuración en `modules/` y añádelo a la
  secuencia.
- No pongas `shellprocess@target` después de `initcpio` o `bootloader`: el
  script de destino instala paquetes y limpia el sistema, y el initramfs debe
  generarse después.
- No quites `unpackfs` ni cambies su ruta sin cambiar `install_dir` en
  `profiledef.sh`.

### Cambiar el software opcional

Edita `modules/packagechooser-software.conf` y
`installer/target/barco-target-setup`. Los identificadores deben coincidir en
ambos archivos. Añade una captura por cada grupo.

### Cambiar el idioma por defecto

- `iso/airootfs/etc/locale.conf`: idioma del medio live.
- `iso/airootfs/etc/vconsole.conf`: teclado de la consola.
- `modules/locale.conf`: región y zona horaria iniciales.
- `modules/keyboard.conf`: distribución de teclado.
- `branding.desc`: textos propios del instalador.

## Barco Store

El catálogo está en `store/barco_store/catalog.py`. Para cambiar la tienda:

- Añade o quita aplicaciones del catálogo.
- Cambia las categorías en `CATEGORIES`.
- Ajusta los textos de la interfaz en `store/barco_store/web/`.
- Cambia los colores en `store/barco_store/web/styles.css`.
- Reconstruye el paquete `barco-store` y la ISO.

No cambies el identificador de una aplicación si no existe en Flathub: la
instalación fallará.

## Entradas de arranque

- BIOS: `iso/syslinux/syslinux.cfg` y `iso/syslinux/splash.png`.
- UEFI: `iso/grub/grub.cfg`.
- Sistema instalado: `installer/calamares/etc/calamares/modules/grubcfg.conf`.

Conserva `copytoram=n` en las entradas del instalador. Sin él, Calamares puede
perder acceso a `airootfs.sfs` durante la copia del sistema.

## Repositorio local

Por defecto se usa `/var/cache/barcoos/repo`, una ruta sin espacios. Puedes
cambiarla con `BARCOOS_REPO_DIR`, pero debe ser absoluta y sin espacios.

`scripts/stage-profile.sh` sustituye `@BARCOOS_REPO@` en `iso/pacman.conf`. El
sistema instalado recibe `installer/target/pacman.conf`, que no contiene ese
repositorio temporal.

## Marca del sistema instalado

El paquete `barcoos-branding` instala:

- `/usr/share/barcoos/os-release`
- `/usr/share/barcoos/issue`
- `/usr/share/barcoos/motd`
- `/usr/share/barcoos/apply`
- `/usr/share/barcoos/wallpaper.png`
- `/usr/share/barcoos/logo.png`
- `/usr/share/barcoos/icon.png`
- `/usr/share/icons/hicolor/scalable/apps/barcoos-logo.svg`

El script `/usr/share/barcoos/apply` copia `os-release`, `issue` y `motd` a sus
ubicaciones del sistema. Se ejecuta al final de la instalación y puede
ejecutarse a mano después de una actualización.
