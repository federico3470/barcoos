# M3Niri

Shell de escritorio **Material 3 Expressive** para [niri](https://github.com/YaLTeR/niri), con una estética inspirada en Android/Pixel: superficies tonales, tipografía Google Sans, iconos Material Symbols, formas expresivas y un lanzador/centro de control propios.

No es un clon de *ii-p3drovfx* ni de otras shells de niri: está construida desde cero con Quickshell y QML, y solo comparte la inspiración estética general (Material You, Pixel).

---

## Características

- **Barra superior flotante** por monitor:
  - botón del lanzador con forma expresiva,
  - botón de vista general de niri,
  - indicador de workspaces (la ventana enfocada se convierte en una píldora),
  - ventana enfocada con icono de la aplicación,
  - reloj centrado,
  - bandeja de sistema,
  - estado de Wi-Fi, volumen y batería,
  - avatar de sesión que abre el menú de energía.
- **Lanzador de aplicaciones** con búsqueda, cuadrícula, navegación por teclado y lanzamiento con Enter.
- **Centro de control estilo Pixel**:
  - sliders de volumen y brillo (con rueda del ratón),
  - mosaicos de Wi-Fi, Bluetooth, No molestar y modo oscuro,
  - tarjeta *now playing* compatible con MPRIS,
  - selector de color de acento y extracción de paleta desde el fondo.
- **Menú de energía** con confirmación en dos pasos para cerrar sesión, reiniciar y apagar.
- **OSD** inferior para volumen y brillo.
- **Notificaciones** de escritorio con popups Material 3, acciones y modo No molestar.
- **Tema Material 3** (`scheme-vibrant`) con modo claro/oscuro y paleta de respaldo incluida.
- **Integración opcional con matugen** para regenerar la paleta desde un color o desde el fondo de pantalla.
- **IPC** para atajos de niri y scripts.
- **Modo demo** para desarrollar o capturar pantallas fuera de niri.

---

## Requisitos

| Componente | Uso | Obligatorio |
|---|---|---|
| [Quickshell](https://quickshell.org/) ≥ 0.3 (probado con 0.3.2) | motor de la shell | sí |
| Qt 6.9+ | runtime QML | sí |
| `Google Sans Flex` | tipografía | sí |
| `Material Symbols Rounded` | iconografía | sí |
| `qt6-m3shapes-git` (módulo QML `M3Shapes`) | formas expresivas | sí |
| [niri](https://github.com/niri-wm/niri) ≥ 25.11 | compositor objetivo | sí (o usa `M3NIRI_DEMO=1`) |
| PipeWire + `wpctl` | volumen | sí |
| `brightnessctl` | brillo | recomendado |
| NetworkManager (`nmcli`) | Wi-Fi | opcional |
| BlueZ (`bluetoothctl`) | Bluetooth | opcional |
| [matugen](https://github.com/InioX/matugen) | paletas dinámicas | opcional |
| `swaybg` | fondo de pantalla | opcional |

En Arch/CachyOS:

```bash
sudo pacman -S quickshell qt6-base niri pipewire wireplumber \
  brightnessctl networkmanager bluez matugen swaybg

# Desde AUR (si no están ya en los repos de tu distribución):
yay -S qt6-m3shapes-git ttf-material-symbols-variable-git
```

> Las fuentes de Google Sans Flex también suelen instalarse desde AUR o manualmente. M3Niri espera las familias exactas `Google Sans Flex` y `Material Symbols Rounded` (consulta `fc-match "Google Sans Flex"`).

---

## Instalación

```bash
cd m3niri
./install.sh
```

El instalador:

1. copia la shell a `~/.config/quickshell/m3niri`,
2. instala `~/.local/bin/m3niri-wallpaper`,
3. copia el snippet de niri a `~/.config/m3niri/m3niri.kdl`,
4. comprueba dependencias y fuentes,
5. recarga una instancia en ejecución si existe.

Después, añade el snippet a tu configuración de niri (el `include` de niri requiere 25.11 o superior). El instalador imprime la ruta absoluta; sustitúyela por la tuya:

```kdl
include "/home/TU_USUARIO/.config/m3niri/m3niri.kdl"
```

> Usa una ruta absoluta: la expansión de `~` dentro de un `include` no llegó hasta niri 26.04.

El snippet incluye el arranque automático y los atajos. Si usas una versión anterior, copia los bloques de `niri/m3niri.kdl` directamente en tu config. Si ya tienes un atajo en `Mod+D` para otro lanzador, comenta esa línea de tu configuración para evitar duplicados.

Arranque manual:

```bash
qs -c m3niri
```

### Instalación manual (desarrollo)

```bash
# desde el repositorio, sin copiar nada
qs -p /ruta/a/m3niri
```

### Desinstalar

```bash
./install.sh --uninstall
```

Se conserva `~/.config/m3niri` (tema, fondo y snippet).

---

## Atajos de niri

| Atajo | Acción |
|---|---|
| `Mod+D` | abrir/cerrar lanzador |
| `Mod+Shift+C` | abrir/cerrar centro de control |
| `Mod+Shift+Escape` | abrir/cerrar menú de energía |
| `Mod+Shift+T` | cambiar modo claro/oscuro |
| `Mod+I` | abrir/cerrar isla dinámica |
| `XF86AudioRaiseVolume` / `LowerVolume` | volumen ±5 % |
| `XF86AudioMute` | silenciar |
| `XF86MonBrightnessUp` / `Down` | brillo ±5 % |

Los atajos llaman al IPC de Quickshell:

```bash
qs -c m3niri ipc call m3niri toggleLauncher
qs -c m3niri ipc call m3niri toggleControlCenter
qs -c m3niri ipc call m3niri togglePower
qs -c m3niri ipc call m3niri close
qs -c m3niri ipc call m3niri volumeUp
qs -c m3niri ipc call m3niri volumeDown
qs -c m3niri ipc call m3niri mute
qs -c m3niri ipc call m3niri brightnessUp
qs -c m3niri ipc call m3niri brightnessDown
qs -c m3niri ipc call m3niri toggleTheme
qs -c m3niri ipc call m3niri setDarkMode true
qs -c m3niri ipc call m3niri toggleIsland
qs -c m3niri ipc call m3niri setAccent "#34A853"
qs -c m3niri ipc call m3niri setWallpaper /ruta/fondo.jpg
```

`setWallpaper` solo regenera la paleta. Para aplicar también el fondo se usa el helper:

```bash
m3niri-wallpaper ~/Imágenes/fondo.jpg
m3niri-wallpaper --restore     # al iniciar sesión
```

El helper usa `swaybg` y avisa a la shell por IPC. El snippet de niri incluye una línea comentada para restaurar el fondo al arrancar.

---

## Tema y paleta

Por defecto se usa el esquema **vibrant** de Material 3 generado desde `#4285F4` (azul Google), integrado como respaldo para que la shell funcione sin matugen.

- El **centro de control** permite cambiar entre cinco acentos y alternar claro/oscuro.
- Si `matugen` está instalado, la paleta se regenera en tiempo real.
- La configuración se guarda en `~/.config/m3niri/theme.json`:

```json
{
  "darkMode": true,
  "seed": "#4285F4",
  "wallpaper": "/home/usuario/Imágenes/fondo.jpg",
  "fromWallpaper": false
}
```

- Para generar la paleta desde una imagen al arrancar:

```bash
M3NIRI_WALLPAPER=~/Imágenes/fondo.jpg qs -c m3niri
```

---

## Modo demo

Fuera de niri (por ejemplo, en una sesión Hyprland para desarrollar), la shell permanece funcional y muestra workspaces/ventana de ejemplo:

```bash
M3NIRI_DEMO=1 qs -p /ruta/a/m3niri
```

Con `NIRI_SOCKET` definido, M3Niri consulta niri mediante:

```bash
niri msg --json workspaces
niri msg --json focused-window
```

y actúa con `niri msg action ...`. El sondeo es de 850 ms; no existe (todavía) un módulo nativo de niri para Quickshell.

---

## Estructura del proyecto

```
m3niri/
├── shell.qml                 # entrada: pantallas, Variants, IPC
├── services/
│   ├── Theme.qml             # paleta M3, matugen, modo claro/oscuro
│   ├── ShellState.qml        # modales, OSD y pantalla activa
│   ├── Niri.qml              # adaptador IPC de niri + modo demo
│   ├── Sys.qml               # audio, brillo, red, Bluetooth, batería
│   ├── Notifications.qml     # servidor de notificaciones y DND
│   ├── M3Locale.qml          # fechas y nombres en español
│   └── qmldir
├── components/
│   ├── Bar.qml               # barra flotante
│   ├── ShellScreen.qml       # ventanas por monitor
│   ├── Launcher.qml
│   ├── ControlCenter.qml
│   ├── PowerMenu.qml
│   ├── Osd.qml
│   ├── NotificationStack.qml / NotificationCard.qml
│   ├── MediaCard.qml
│   ├── M3Icon.qml / IconButton.qml / Surface.qml
│   ├── M3Slider.qml / ToggleTile.qml
│   ├── WorkspacePill.qml / WindowChip.qml
│   ├── ClockPill.qml / TrayPill.qml / StatusPill.qml
│   └── AvatarButton.qml
├── niri/m3niri.kdl           # arranque y atajos para niri
├── scripts/set-wallpaper.sh  # helper de fondo + paleta
└── install.sh
```

---

## Detalles de diseño

- **Superficies**: `surfaceContainer*`, bordes suaves con `outlineVariant`, radios de 18–32 px y cápsulas flotantes.
- **Tipografía**: Google Sans Flex con pesos variables; iconos con ejes `FILL`, `wght` y `opsz`.
- **Formas**: `M3Shapes` morphea círculos en *cookie*, *clover* y *flower* al interactuar (botones, menú de energía, avatar).
- **Color**: esquema M3 vibrant, acentos Pixel y selector de semilla.
- **Movimiento**: animaciones `OutCubic`/`OutBack` cortas, sin rebotes excesivos.

La intención es que se sienta como una shell de Android/Pixel adaptada al flujo de columnas y workspaces de niri, no como una copia de otra shell existente.

---

## Solución de problemas

**`Could not register notification server at org.freedesktop.Notifications`**  
Ya hay otro daemon de notificaciones (dunst, mako, swaync, otra shell…). Deténlo para que M3Niri pueda registrar el suyo.

**Aviso de Quickshell: «built against Qt 6.12.0 but the system has updated to Qt 6.12.1»**  
Es un aviso del paquete de Quickshell, no de M3Niri. Reconstruye/reinstala Quickshell para que coincida con la versión de Qt del sistema.

**La barra no muestra workspaces o ventana**  
Comprueba que la shell se lanzó dentro de niri (`echo $NIRI_SOCKET`) y que `niri msg --json workspaces` funciona. Fuera de niri usa `M3NIRI_DEMO=1`.

**El brillo no cambia**  
`brightnessctl` necesita permisos/udev. Prueba `brightnessctl set 10%` en una terminal y revisa la regla de udev o el grupo `video`.

**La bandeja está vacía**  
Solo aparecen aplicaciones que implementan StatusNotifierItem (la mayoría de apps Electron, Discord, Telegram, etc. con la extensión correspondiente).

**No hay pantalla de bloqueo**  
M3Niri no incluye bloqueo. `Sys.lockSession()` llama a `loginctl lock-session`; configura `swaylock`, `hyprlock` u otro locker para esa sesión.

**matugen no está instalado**  
La shell sigue funcionando con las paletas de acento incluidas (azul, verde, ámbar, rojo y violeta). Sin matugen no se puede extraer una paleta nueva desde el fondo, pero el selector de acentos y el modo claro/oscuro funcionan igualmente.

---

## Estado y limitaciones

- Probado en Quickshell 0.3.2 / Qt 6.12.1.
- La integración con niri es por sondeo (850 ms); puede haber un pequeño retardo al cambiar de workspace o ventana.
- El centro de control no muestra el historial completo de notificaciones; los popups y el modo No molestar sí están implementados.
- Multi-monitor: una barra y un OSD por pantalla; los popups aparecen en la pantalla enfocada.
- No se incluye gestión de fondos animados ni blur nativo (depende del compositor).

---

## Licencia

Proyecto personal/original. Añade la licencia que prefieras antes de publicarlo.
