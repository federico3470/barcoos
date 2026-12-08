# Integración del escritorio M3Niri

BarcoOS utiliza **M3Niri** como shell oficial: Quickshell/QML dibuja la interfaz y
Niri es el compositor Wayland. No se instala KDE, GNOME ni XFCE como escritorio
predeterminado. Openbox queda únicamente en el entorno live X11 para mostrar
Calamares.

## Componentes

- `niri`: compositor Wayland.
- `quickshell`: motor de la interfaz QML.
- `m3niri`: paquete propio de BarcoOS que instala la shell, el lanzador de sesión,
  el archivo `.desktop` y la configuración de greetd.
- `greetd` + `greetd-agreety`: pantalla de inicio de sesión en el primer arranque instalado.
- PipeWire/WirePlumber, UPower, NetworkManager y BlueZ: servicios del sistema.
- `qt6-m3shapes-git`, Google Sans Flex y Material Symbols Rounded: dependencias
  visuales opcionales instaladas desde AUR o manualmente. M3Niri usa M3Shapes en
  algunos botones; sin ese módulo ciertas vistas pueden no cargar.

## Sesión

El paquete instala `barcoos-session`, `barcoos.desktop` y la configuración de greetd.
El postinstalador habilita `greetd.service`; el usuario inicia sesión en la pantalla
de texto y luego se abre Niri con M3Niri. Al iniciar sesión:

1. Copia M3Niri a `~/.config/quickshell/m3niri` solo si no existe una copia del usuario.
2. Crea una configuración mínima de Niri solo si no existe.
3. Añade una única línea `include` al archivo `~/.config/niri/config.kdl`.
4. Ejecuta Niri. El snippet inicia `qs -c m3niri` y define los atajos de teclado.

La configuración existente del usuario no se reemplaza. Si el usuario ya tenía una
copia de M3Niri, se respeta y no se sobrescribe automáticamente durante el inicio.
Si su configuración de Niri ya usa `Mod+D` u otro atajo del snippet, debe resolver
el duplicado antes de iniciar sesión.

## Atajos

| Atajo | Acción |
|---|---|
| `Mod+D` | Lanzador |
| `Mod+Shift+C` | Centro de control |
| `Mod+Shift+Escape` | Menú de energía |
| `Mod+Shift+T` | Cambiar tema |
| `Mod+I` | Isla dinámica (resolución, Hz, escala) |
| Teclas multimedia | Volumen y brillo |

## Dependencias visuales

En Arch/CachyOS se pueden instalar desde AUR, si están disponibles:

```bash
yay -S qt6-m3shapes-git ttf-material-symbols-variable-git
```

Instala Google Sans Flex según la fuente AUR que utilices o copia la fuente a
`~/.local/share/fonts`, y actualiza la caché con `fc-cache -f`.

Para probar la shell manualmente dentro de Niri:

```bash
qs -c m3niri
```

Para probarla fuera de Niri:

```bash
M3NIRI_DEMO=1 qs -p ~/.config/quickshell/m3niri
```

## Nota sobre la ISO live

El instalador Calamares sigue ejecutándose en una sesión X11/Openbox aislada. M3Niri
es el escritorio del sistema instalado, no el entorno que ejecuta el instalador.
