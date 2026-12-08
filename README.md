# BarcoOS

Base de una distribución GNU/Linux basada en Arch Linux, con:

- Imagen ISO arrancable en BIOS y UEFI.
- Instalador gráfico **Calamares** con la marca **«Bienvenido a BarcoOS»**.
- Selección de software opcional desde el propio instalador.
- **Barco Store**, una tienda de aplicaciones Flatpak con interfaz web local.
- Paquetes propios y repositorio local para branding, Barco Store, M3Niri y sus dependencias.
- Escritorio oficial **M3Niri** (Quickshell + Niri), con barra, lanzador, centro de control, menú de energía y login mediante greetd.

> **Importante:** este repositorio contiene todo el código y la configuración, pero
> la ISO no se puede compilar en este equipo Windows. Hace falta un host Arch
> Linux (físico, máquina virtual, contenedor privilegiado o GitHub Actions).
> Consulta [`docs/CONSTRUIR.md`](docs/CONSTRUIR.md).

## Estado del proyecto

| Componente | Estado |
|---|---|
| Perfil ArchISO (`iso/`) | Configurado; falta compilación y prueba de arranque |
| Calamares + branding | Configurados; falta prueba de instalación real |
| Instalador en español | Configurado; falta prueba de instalación real |
| Tienda Flatpak | Implementada; pruebas automatizadas superadas |
| Paquetes locales | Configurados; falta compilarlos en Arch |
| Escritorio M3Niri | Integrado; falta validar en una sesión gráfica real |
| ISO compilada | Pendiente: requiere Arch Linux |

M3Niri se incluye en `m3niri/` y se empaqueta mediante `packages/m3niri/PKGBUILD`. El constructor también compila `qt6-m3shapes-git` desde AUR, una dependencia usada por los componentes Material 3.

## Inicio rápido (en Arch Linux)

```bash
sudo ./scripts/install-deps.sh
bash scripts/build.sh
```

No ejecutes `build.sh` con `sudo`: `makepkg` se niega a compilar como root. El
script pide la contraseña una vez y usa `sudo` solo para `mkarchiso`.

La ISO se genera en `out/barcoos-*.iso` y el script imprime su SHA-256. Para
reutilizar una compilación previa de Calamares:

```bash
BARCOOS_SKIP_CALAMARES=1 bash scripts/build.sh
```

## Estructura

```text
iso/                  Perfil ArchISO: kernel, arranque, paquetes, live root
installer/calamares/  Configuración, módulos y branding de Calamares
installer/target/     Scripts que se ejecutan en el sistema instalado
store/                Código de Barco Store (Python + Flatpak)
packages/             PKGBUILD: calamares, barco-store, branding, m3niri
m3niri/                Shell Material 3 original para Quickshell + Niri
branding/             Identidad visual y os-release
scripts/              Compilación, validación y generación de recursos
docs/                 Documentación en español
.github/workflows/    Compilación de ISO en la nube
```

## Documentación

- [Construir la ISO](docs/CONSTRUIR.md)
- [El instalador Calamares](docs/INSTALADOR.md)
- [Barco Store](docs/TIENDA.md)
- [Integrar tu shell](docs/INTEGRACION-SHELL.md)
- [Personalizar BarcoOS](docs/PERSONALIZAR.md)
- [Solución de problemas](docs/SOLUCION-PROBLEMAS.md)

## Licencia

El código propio de BarcoOS se distribuye bajo licencia MIT. Los componentes de
terceros conservan sus propias licencias.
