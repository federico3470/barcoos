# Solución de problemas

## La ISO no se puede construir en Windows

Es lo esperado. `mkarchiso`, `pacman`, `makepkg` y los enlaces simbólicos
necesitan Linux. Usa una máquina virtual Arch Linux, un contenedor privilegiado
o GitHub Actions. Consulta [`CONSTRUIR.md`](CONSTRUIR.md).

## Errores de compilación

### «makepkg no se puede ejecutar como root»

Ejecuta los scripts como usuario normal:

```bash
bash scripts/build.sh
```

No uses `sudo bash scripts/build.sh`. El script pide `sudo` solo para
`mkarchiso` y para crear el repositorio si hace falta.

### «Falta el comando mkarchiso»

```bash
sudo pacman -S --needed archiso
```

O instala todas las dependencias:

```bash
sudo ./scripts/install-deps.sh
```

### «No se encontró `barcoos-local`» o un paquete local no aparece

Comprueba que el repositorio se creó y que el perfil se preparó:

```bash
ls -l /var/cache/barcoos/repo
bash scripts/make-repo.sh
bash scripts/stage-profile.sh
grep -n 'barcoos-local' /var/tmp/barcoos-build/profile/pacman.conf
```

Si el paquete no está en el repositorio, compílalo:

```bash
bash scripts/build-packages.sh
```

### La ruta del proyecto tiene espacios

`makepkg` y `mkarchiso` pueden fallar con rutas que contienen espacios. Los
scripts copian automáticamente el código a `/var/tmp/barcoos-build/src` y el
perfil a `/var/tmp/barcoos-build/profile`, pero el repositorio local debe estar
en una ruta sin espacios. Por defecto se usa `/var/cache/barcoos/repo`.

Si cambias `BARCOOS_REPO_DIR`, usa una ruta como `/srv/barcoos/repo`, nunca una
con espacios.

### Calamares no encuentra `packagechooser`

El paquete `calamares` de los repositorios oficiales no existe; el de AUR puede
omitir `packagechooser`. BarcoOS compila su propia versión:

```bash
grep -n 'packagechooser' packages/calamares/PKGBUILD
grep -n 'packagechooser' /var/tmp/barcoos-build/profile/airootfs/etc/calamares/settings.conf
```

Asegúrate de que `packagechooser` **no** está en la lista `_skip_modules` del
`PKGBUILD`. Si cambiaste la versión de Calamares, revisa que el módulo siga
existiendo y que la clave de Global Storage sea `packagechooser_software`.

### Calamares falla al compilar con Qt6

Instala las dependencias de compilación y vuelve a intentarlo:

```bash
sudo pacman -S --needed base-devel extra-cmake-modules ninja \
  kcoreaddons kpmcore libpwquality python qt6-base qt6-declarative \
  qt6-svg qt6-tools qt6-translations yaml-cpp
```

Borra la caché de compilación de Calamares si cambiaste de versión:

```bash
rm -rf packages/calamares/src packages/calamares/pkg
BARCOOS_SKIP_CALAMARES=0 bash scripts/build-packages.sh
```

### `mkarchiso` falla por permisos o por loop devices

`mkarchiso` necesita privilegios para montar sistemas de archivos. En un
contenedor, ejecútalo con `--privileged`. En GitHub Actions, el workflow usa
Docker con `--privileged`.

### Se llena el disco

La compilación de Calamares y la ISO consumen varios GB. Libera espacio:

```bash
rm -rf /var/tmp/barcoos-build/work
rm -rf packages/*/src packages/*/pkg
sudo pacman -Sc
```

## Problemas de arranque

### Pantalla negra al iniciar el medio live

Prueba la entrada **BarcoOS — Modo seguro (sin KMS)** del menú. Añade
`nomodeset` si arrancas manualmente. También puedes usar la entrada de consola
de rescate.

### El instalador no encuentra `airootfs.sfs`

Comprueba que las entradas de arranque incluyen `copytoram=n` y que
`install_dir="barco"` coincide con la ruta de `unpackfs.conf`:

```text
/run/archiso/bootmnt/barco/x86_64/airootfs.sfs
```

No cambies `install_dir` sin actualizar `unpackfs.conf`.

### El sistema instalado no arranca

- Comprueba que el firmware está en el mismo modo (BIOS/UEFI) que la instalación.
- En UEFI, verifica que existe la entrada de arranque `BarcoOS` con
  `efibootmgr`.
- Arranca el medio live en modo rescate y revisa `/boot/grub/grub.cfg` y
  `/etc/fstab` del sistema instalado.
- Si usaste LUKS, comprueba que el initramfs incluye `encrypt` y que GRUB
  puede desbloquear la partición.

### LUKS no pide la contraseña

BarcoOS configura LUKS1 para que GRUB pueda desbloquear el sistema. Si cambias
a LUKS2, necesitas una configuración adicional de GRUB y del initramfs. Revisa
`partition.conf`, `initcpiocfg.conf` y `grubcfg.conf`.

## Problemas del instalador

### El software opcional no se instala

Calamares guarda la selección en `packagechooser_software`. Comprueba:

1. Que el grupo está en `packagechooser-software.conf`.
2. Que el identificador tiene un caso en `barco-target-setup`.
3. Que el sistema destino tiene red y DNS.
4. El registro `/var/log/barcoos-postinstall.log`.
5. El archivo `/etc/barcoos/LEEME-software-pendiente.txt`.

Si el paquete quedó pendiente, instálalo después con:

```bash
sudo pacman -S --needed <paquetes>
```

### La instalación termina con avisos

Es normal si no hay internet o si un paquete opcional no está disponible. El
sistema base sigue instalado. Revisa:

```bash
cat /etc/barcoos/instalacion-avisos.txt
cat /var/log/barcoos-postinstall.log
```

### Queda el hostname `barcoos-live`

El módulo `users` escribe `/etc/hostname` y `/etc/hosts`. Si no lo hizo,
configúralo a mano:

```bash
sudo hostnamectl set-hostname mi-equipo
```

Y revisa `/etc/hosts`.

### Queda el autologin de root

`barco-target-setup` elimina `/etc/systemd/system/getty@tty1.service.d`. Si
queda, bórralo y recarga systemd:

```bash
sudo rm -rf /etc/systemd/system/getty@tty1.service.d
sudo systemctl daemon-reload
```

## Problemas de Barco Store

### «Flatpak no está instalado»

```bash
sudo pacman -S --needed flatpak
```

Cierra y vuelve a abrir la tienda. La detección se hace al iniciar el proceso.

### No aparece Flathub

```bash
sudo flatpak remote-add --if-not-exists flathub \
  https://flathub.org/repo/flathub.flatpakrepo
flatpak remotes --system
```

### La instalación pide autorización y falla

Flatpak instala en el sistema y usa PolicyKit. Asegúrate de que el usuario está
en el grupo `wheel` y de que existe un agente de PolicyKit en la sesión. En un
sistema sin escritorio, ejecuta la tienda desde una sesión gráfica o usa
`flatpak install` en la terminal.

### Los iconos no cargan

La tienda usa `https://dl.flathub.org/media/icons/128x128/<id>.png`. Si no hay
conexión, muestra un icono de reserva. Comprueba:

```bash
curl -I https://dl.flathub.org/media/icons/128x128/org.gimp.GIMP.png
```

### El puerto está ocupado

```bash
barco-store --port 0
```

La tienda elige un puerto libre. También puedes indicar uno concreto con
`--port 8765`.

### El navegador no se abre

```bash
barco-store --no-browser
```

Abre la URL que aparece en la terminal. Asegúrate de que `xdg-open` y un
navegador están instalados.

## Registros útiles

| Ruta | Qué mirar |
|---|---|
| `/var/log/barco-installer.log` | Calamares en el live |
| `/var/log/barcoos-postinstall.log` | Configuración del destino |
| `/var/log/Xorg.0.log` | Gráficos en el live |
| `/etc/barcoos/instalacion-avisos.txt` | Avisos de instalación |
| `/etc/barcoos/software-pendiente.txt` | Paquetes opcionales pendientes |
| `journalctl -b` | Arranque del sistema instalado |

## Antes de pedir ayuda

Incluye:

- versión de Arch Linux (`uname -a`, `pacman -Q archiso`);
- comando exacto que ejecutaste;
- últimas 50 líneas del registro correspondiente;
- si el fallo es de arranque, firmware (BIOS/UEFI) y modelo del equipo;
- si el fallo es de la tienda, salida de `flatpak --version` y
  `flatpak remotes`.
