# Barco Store

Barco Store es la tienda de aplicaciones de BarcoOS. Está escrita en Python
con la biblioteca estándar y una interfaz web local; no depende de GTK, Qt ni
de un toolkit gráfico concreto. Las instalaciones y actualizaciones se hacen
con **Flatpak** y el catálogo curado apunta a **Flathub**.

## Cómo se abre

```bash
barco-store
```

El lanzador crea un servidor local en `127.0.0.1`, abre la tienda en el
navegador predeterminado y la cierra con `Ctrl+C`.

Opciones:

```bash
barco-store --no-browser     # no abrir el navegador
barco-store --port 8765      # usar un puerto concreto
barco-store --version
```

En el escritorio aparece como **Barco Store** en la categoría de sistema,
gracias a `store/barco-store.desktop` e `Icon=barco-store`.

## Arquitectura

```text
store/
├── barco-store                  lanzador de línea de comandos
├── barco-store.desktop          entrada de escritorio
├── barco-store.svg/.png         icono
├── barco_store/
│   ├── __init__.py
│   ├── catalog.py               catálogo curado de aplicaciones
│   ├── backend.py               Flatpak, trabajos y estado
│   ├── server.py                servidor HTTP local y API
│   └── web/
│       ├── index.html
│       ├── styles.css
│       ├── app.js
│       └── store.svg
└── tests/
    ├── test_catalog.py
    └── test_server.py
```

### Servidor

- Escucha solo en `127.0.0.1`.
- Genera un token aleatorio en cada arranque y lo inyecta en `index.html`.
- Exige `X-Barco-Token` en todas las peticiones `POST` y también al consultar
  el estado de un trabajo (`GET /api/jobs/<id>`).
- Comprueba el encabezado `Origin` para rechazar peticiones de otras páginas.
- Aplica cabeceras CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options` y
  `Permissions-Policy` (cámara, micrófono, geolocalización, pago y USB
  bloqueados).
- Las operaciones de Flatpak se ejecutan en hilos de fondo y se consultan por
  identificador de trabajo.

### Interfaz

La tienda tiene tres pestañas: **Descubrir**, **Instaladas** y **Sistema**.
`Sistema` muestra sistema operativo, kernel, hostname, CPU, memoria de disco y
tiempo encendido, junto con acciones de mantenimiento de Flatpak.

`Ctrl+K` (o `Cmd+K`) abre la paleta de comandos: busca aplicaciones
instaladas, categorías y acciones rápidas (actualizar, ver sistema, instalar
paquetes). También se abre con el botón de búsqueda de la barra superior.

### API

| Método | Ruta | Uso |
|---|---|---|
| `GET` | `/api/state` | Catálogo, categorías, instaladas, remotos, sistema y versión |
| `GET` | `/api/jobs/<id>` | Estado y registro de un trabajo (requiere token) |
| `POST` | `/api/install` | Instalar una aplicación del catálogo |
| `POST` | `/api/remove` | Desinstalar una aplicación instalada |
| `POST` | `/api/update` | Actualizar las aplicaciones Flatpak |
| `POST` | `/api/launch` | Abrir una aplicación instalada |

Las peticiones `POST` llevan un cuerpo JSON como
`{"app_id": "org.gimp.GIMP"}` y el encabezado `X-Barco-Token`, igual que las
consultas de trabajos en curso.

## Catálogo

`store/barco_store/catalog.py` contiene las categorías y las aplicaciones. Cada
entrada tiene:

```python
_app(
    "org.gimp.GIMP",
    "GIMP",
    "Editor de imágenes.",
    "Descripción larga…",
    "diseno",
    featured=True,
)
```

Campos:

- `id`: identificador AppStream/Flatpak. Debe existir en Flathub.
- `name`, `summary`, `description`: textos en español.
- `category`: una de las categorías de `CATEGORIES`.
- `featured`: aparece en la sección destacada.
- `bundled`: la aplicación ya forma parte de BarcoOS y no se instala desde
  Flathub (por ejemplo, Firefox).

### Añadir una aplicación

1. Comprueba que el identificador existe:

   ```bash
   curl -s https://flathub.org/api/v2/appstream/org.gimp.GIMP | head
   ```

2. Añade la entrada en `catalog.py`.
3. Comprueba el icono:

   ```text
   https://dl.flathub.org/media/icons/128x128/org.gimp.GIMP.png
   ```

4. Ejecuta las pruebas:

   ```bash
   cd store
   python -m unittest discover -s tests -t . -v
   ```

5. Reconstruye el paquete `barco-store` y la ISO.

No se consulta la API de Flathub en tiempo de ejecución: el catálogo es local y
estable. La tienda no instala nada que no esté en el catálogo.

## Flatpak

- La tienda usa la instalación **de sistema** (`--system`).
- Si Flathub no está configurado, `backend.py` lo añade con
  `flatpak remote-add --if-not-exists --system`.
- Las operaciones que necesitan privilegios pasan por PolicyKit; el usuario
  debe autorizarlas.
- También se detectan aplicaciones Flatpak instaladas por el usuario para
  mostrarlas en la vista «Instaladas» y actualizarlas.

Comandos útiles:

```bash
flatpak remotes --system
flatpak list --app
flatpak install --system flathub org.gimp.GIMP
flatpak update --system
```

## Seguridad

- La tienda no abre puertos en la red; solo escucha en la interfaz local.
- El token evita que una página web abierta en el mismo navegador pueda enviar
  instalaciones o desinstalaciones.
- La CSP impide cargar scripts remotos.
- Las capturas y los iconos se cargan desde `dl.flathub.org`; el resto de
  recursos son locales.
- La tienda no ejecuta comandos de shell a partir de texto del usuario: las
  órdenes se construyen con listas de argumentos y un identificador validado.

## Pruebas

```bash
cd store
python -m unittest discover -s tests -t . -v
```

Las pruebas no necesitan Flatpak instalado. El servidor de prueba se levanta en
un puerto libre de `127.0.0.1` y se cierra al terminar.

## Problemas frecuentes

- **«Flatpak no está instalado»**: instala el paquete con
  `sudo pacman -S flatpak` y vuelve a abrir la tienda.
- **No aparece Flathub**: la tienda lo añade al instalar la primera aplicación.
  También puedes hacerlo a mano con
  `sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo`.
- **No se ven iconos**: comprueba la conexión a `dl.flathub.org`. La interfaz
  usa un icono de reserva si la imagen no carga.
- **El navegador no se abre**: usa `barco-store --no-browser` y visita la URL
  que imprime la terminal.
- **El puerto está ocupado**: `barco-store --port 0` elige uno libre
  automáticamente.

Para más detalles, consulta [`SOLUCION-PROBLEMAS.md`](SOLUCION-PROBLEMAS.md).
