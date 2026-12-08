"""Catálogo curado de Barco Store.

Los identificadores deben existir en Flathub. Las descripciones están en
español y se muestran tanto en la vista de catálogo como en el detalle.
"""

CATEGORIES = [
    {"id": "internet", "name": "Internet", "icon": "globe"},
    {"id": "comunicacion", "name": "Comunicación", "icon": "chat"},
    {"id": "productividad", "name": "Productividad", "icon": "briefcase"},
    {"id": "diseno", "name": "Diseño", "icon": "palette"},
    {"id": "multimedia", "name": "Multimedia", "icon": "play"},
    {"id": "desarrollo", "name": "Desarrollo", "icon": "code"},
    {"id": "juegos", "name": "Juegos", "icon": "gamepad"},
    {"id": "educacion", "name": "Educación", "icon": "book"},
    {"id": "utilidades", "name": "Utilidades", "icon": "tool"},
]


def _app(app_id, name, summary, description, category, featured=False, bundled=False):
    return {
        "id": app_id,
        "name": name,
        "summary": summary,
        "description": description,
        "category": category,
        "featured": featured,
        "bundled": bundled,
    }


APPS = [
    _app(
        "org.mozilla.firefox",
        "Firefox",
        "Navegador privado, rápido y libre.",
        "Firefox es un navegador de código abierto centrado en la privacidad, "
        "con bloqueo de rastreadores, pestañas verticales y sincronización opcional. "
        "Ya forma parte de la base de BarcoOS.",
        "internet",
        featured=True,
        bundled=True,
    ),
    _app(
        "io.gitlab.librewolf-community",
        "LibreWolf",
        "Navegador centrado en la privacidad.",
        "Una versión de Firefox endurecida para reducir el rastreo y las huellas "
        "digitales, sin telemetría y con búsqueda privada por defecto.",
        "internet",
    ),
    _app(
        "org.qbittorrent.qBittorrent",
        "qBittorrent",
        "Cliente BitTorrent ligero y completo.",
        "Descarga archivos mediante BitTorrent con búsqueda integrada, colas, "
        "limitación de velocidad y una interfaz sencilla.",
        "internet",
    ),
    _app(
        "org.filezillaproject.Filezilla",
        "FileZilla",
        "Cliente FTP, FTPS y SFTP.",
        "Transfiere archivos a servidores remotos con una interfaz de doble panel, "
        "arrastrar y soltar y soporte para conexiones seguras.",
        "internet",
    ),
    _app(
        "org.remmina.Remmina",
        "Remmina",
        "Escritorio remoto para RDP, VNC y SSH.",
        "Conecta con equipos remotos desde una sola aplicación. Compatible con "
        "RDP, VNC, SPICE, SSH y protocolos de escritorio remoto habituales.",
        "internet",
    ),
    _app(
        "org.telegram.desktop",
        "Telegram",
        "Mensajería rápida y en la nube.",
        "Cliente oficial de Telegram para escritorio, con chats secretos, "
        "llamadas, grupos, canales y sincronización entre dispositivos.",
        "comunicacion",
        True,
    ),
    _app(
        "org.signal.Signal",
        "Signal",
        "Mensajería cifrada de extremo a extremo.",
        "Signal protege mensajes, llamadas y archivos con cifrado de extremo a "
        "extremo. Software libre, sin anuncios ni seguimiento.",
        "comunicacion",
    ),
    _app(
        "im.riot.Riot",
        "Element",
        "Cliente de Matrix para chats y comunidades.",
        "Element conecta con Matrix, un protocolo abierto y descentralizado. "
        "Ideal para comunidades, equipos y conversaciones cifradas.",
        "comunicacion",
    ),
    _app(
        "com.discordapp.Discord",
        "Discord",
        "Chat de voz, vídeo y comunidades.",
        "Discord reúne conversaciones de texto, canales de voz, vídeo y "
        "comunidades en una sola aplicación.",
        "comunicacion",
    ),
    _app(
        "org.libreoffice.LibreOffice",
        "LibreOffice",
        "Suite de oficina completa y libre.",
        "Procesador de textos, hojas de cálculo, presentaciones, dibujo y bases de "
        "datos. Compatible con los formatos de Microsoft Office.",
        "productividad",
        True,
    ),
    _app(
        "org.onlyoffice.desktopeditors",
        "ONLYOFFICE",
        "Editores de documentos con alta compatibilidad.",
        "Suite de oficina con editores de texto, hojas de cálculo y presentaciones "
        "orientados a trabajar con documentos de Microsoft Office.",
        "productividad",
    ),
    _app(
        "md.obsidian.Obsidian",
        "Obsidian",
        "Notas locales conectadas entre sí.",
        "Organiza notas en Markdown con enlaces internos, gráficos de conocimiento "
        "y complementos. Tus datos permanecen en tu equipo.",
        "productividad",
    ),
    _app(
        "net.cozic.joplin_desktop",
        "Joplin",
        "Notas y listas de tareas sincronizables.",
        "Aplicación de notas Markdown con cifrado, sincronización, archivos adjuntos "
        "y soporte para múltiples dispositivos.",
        "productividad",
    ),
    _app(
        "org.kde.okular",
        "Okular",
        "Lector de PDF y documentos.",
        "Lector de documentos de KDE compatible con PDF, cómics, EPUB y otros "
        "formatos. Permite anotaciones y firmas.",
        "productividad",
    ),
    _app(
        "org.gimp.GIMP",
        "GIMP",
        "Edición de imágenes profesional.",
        "Editor de imágenes libre con capas, máscaras, filtros, pinceles y "
        "herramientas avanzadas de retoque y composición.",
        "diseno",
        True,
    ),
    _app(
        "org.inkscape.Inkscape",
        "Inkscape",
        "Ilustración vectorial profesional.",
        "Editor SVG libre para logotipos, ilustraciones, diagramas e iconos. "
        "Trabaja con vectores y exporta a múltiples formatos.",
        "diseno",
    ),
    _app(
        "org.kde.krita",
        "Krita",
        "Pintura digital e ilustración.",
        "Estudio de pintura digital con pinceles personalizables, capas, animación "
        "y herramientas pensadas para ilustradores y artistas conceptuales.",
        "diseno",
    ),
    _app(
        "org.blender.Blender",
        "Blender",
        "Modelado 3D, animación y renderizado.",
        "Suite libre de creación 3D que cubre modelado, escultura, animación, "
        "simulación, renderizado y edición de vídeo.",
        "diseno",
    ),
    _app(
        "org.darktable.Darktable",
        "darktable",
        "Flujo de trabajo fotográfico y revelado RAW.",
        "Organiza, revela y edita fotografías RAW con un flujo no destructivo y "
        "herramientas de corrección de color de nivel profesional.",
        "diseno",
    ),
    _app(
        "org.kde.kdenlive",
        "Kdenlive",
        "Edición de vídeo no lineal.",
        "Editor de vídeo libre con múltiples pistas, efectos, transiciones, "
        "subtítulos y aceleración por hardware.",
        "multimedia",
    ),
    _app(
        "org.videolan.VLC",
        "VLC media player",
        "Reproductor universal de audio y vídeo.",
        "Reproduce casi cualquier formato sin códecs adicionales. También permite "
        "transmitir por red, capturar pantalla y convertir archivos.",
        "multimedia",
        True,
    ),
    _app(
        "com.spotify.Client",
        "Spotify",
        "Música y pódcasts en streaming.",
        "Cliente oficial de Spotify para escuchar música, pódcasts y listas de "
        "reproducción. Requiere una cuenta de Spotify.",
        "multimedia",
    ),
    _app(
        "org.audacityteam.Audacity",
        "Audacity",
        "Grabación y edición de audio.",
        "Editor de audio multipista para grabar, cortar, mezclar, aplicar efectos y "
        "exportar en distintos formatos.",
        "multimedia",
    ),
    _app(
        "com.obsproject.Studio",
        "OBS Studio",
        "Grabación y emisión en directo.",
        "Mezcla escenas, cámaras, pantallas y audio para retransmitir o grabar "
        "contenido. Compatible con Twitch, YouTube y otras plataformas.",
        "multimedia",
    ),
    _app(
        "fr.handbrake.ghb",
        "HandBrake",
        "Conversión de vídeo con presets.",
        "Transcodifica vídeo para reducir tamaño o adaptarlo a dispositivos, con "
        "perfiles listos para usar y control avanzado de códecs.",
        "multimedia",
    ),
    _app(
        "io.mpv.Mpv",
        "mpv",
        "Reproductor de vídeo minimalista.",
        "Reproductor ligero basado en ffmpeg, con aceleración por hardware y una "
        "interfaz sencilla controlada por teclado.",
        "multimedia",
    ),
    _app(
        "tv.kodi.Kodi",
        "Kodi",
        "Centro multimedia para tu salón.",
        "Organiza películas, series, música y fotos en una interfaz de diez pies, "
        "con soporte para complementos y control remoto.",
        "multimedia",
    ),
    _app(
        "com.visualstudio.code",
        "Visual Studio Code",
        "Editor de código extensible.",
        "Editor ligero con resaltado, depuración, control de versiones y una gran "
        "biblioteca de extensiones para muchos lenguajes.",
        "desarrollo",
        True,
    ),
    _app(
        "com.getpostman.Postman",
        "Postman",
        "Pruebas y documentación de API.",
        "Diseña, prueba y documenta APIs HTTP, GraphQL y gRPC desde una interfaz "
        "colaborativa.",
        "desarrollo",
    ),
    _app(
        "io.dbeaver.DBeaverCommunity",
        "DBeaver",
        "Cliente universal de bases de datos.",
        "Administra bases de datos SQL con soporte para PostgreSQL, MySQL, SQLite, "
        "Oracle y muchos otros motores.",
        "desarrollo",
    ),
    _app(
        "com.valvesoftware.Steam",
        "Steam",
        "Tienda y biblioteca de juegos.",
        "Instala y juega títulos compatibles con Linux, chatea con amigos y usa "
        "Steam Input. Requiere una cuenta de Steam.",
        "juegos",
        True,
    ),
    _app(
        "net.lutris.Lutris",
        "Lutris",
        "Gestor de juegos para Linux.",
        "Organiza juegos nativos, de Windows y de emuladores con instaladores "
        "automáticos y perfiles por título.",
        "juegos",
    ),
    _app(
        "com.heroicgameslauncher.hgl",
        "Heroic Games Launcher",
        "Launcher para Epic y GOG.",
        "Gestiona tu biblioteca de Epic Games Store y GOG en Linux con soporte para "
        "Wine y Proton.",
        "juegos",
    ),
    _app(
        "org.kde.gcompris",
        "GCompris",
        "Actividades educativas para niños.",
        "Más de cien actividades para aprender matemáticas, idiomas, ciencias, "
        "música y habilidades digitales jugando.",
        "educacion",
    ),
    _app(
        "net.ankiweb.Anki",
        "Anki",
        "Repetición espaciada para estudiar.",
        "Crea tarjetas y repásalas con un algoritmo de repetición espaciada que "
        "ayuda a memorizar más con menos tiempo.",
        "educacion",
    ),
    _app(
        "org.stellarium.Stellarium",
        "Stellarium",
        "Planetario virtual en 3D.",
        "Explora el cielo nocturno en tiempo real, identifica estrellas y planetas "
        "y viaja en el tiempo desde tu escritorio.",
        "educacion",
    ),
    _app(
        "com.bitwarden.desktop",
        "Bitwarden",
        "Gestor de contraseñas libre.",
        "Guarda contraseñas, notas seguras y claves de acceso con cifrado de extremo "
        "a extremo y sincronización entre dispositivos.",
        "utilidades",
    ),
    _app(
        "org.keepassxc.KeePassXC",
        "KeePassXC",
        "Bóveda de contraseñas local.",
        "Guarda tus contraseñas en una base de datos cifrada que permanece en tu "
        "equipo. Compatible con el formato KeePass y con llaves de hardware.",
        "utilidades",
    ),
    _app(
        "com.github.tchx84.Flatseal",
        "Flatseal",
        "Gestiona los permisos de Flatpak.",
        "Revisa y ajusta los permisos de las aplicaciones Flatpak: acceso a archivos, "
        "red, dispositivos, variables de entorno y más.",
        "utilidades",
    ),
    _app(
        "io.github.flattool.Warehouse",
        "Warehouse",
        "Administra aplicaciones y remotos Flatpak.",
        "Consulta información de las aplicaciones instaladas, limpia datos y "
        "dependencias, y gestiona los repositorios Flatpak de tu sistema.",
        "utilidades",
    ),
    _app(
        "org.flameshot.Flameshot",
        "Flameshot",
        "Capturas de pantalla con anotaciones.",
        "Captura una región, una ventana o la pantalla completa y añade flechas, "
        "texto, resaltados y difuminado antes de guardar o compartir.",
        "utilidades",
    ),
    _app(
        "org.gnome.baobab",
        "Analizador de discos",
        "Descubre qué ocupa espacio en tu disco.",
        "Explora el uso de disco por carpetas con gráficos y listas, y localiza "
        "rápidamente los archivos y directorios más grandes.",
        "utilidades",
    ),
    _app(
        "org.gnome.FileRoller",
        "Gestor de archivos comprimidos",
        "Crea y extrae archivos ZIP, TAR y más.",
        "Abre, examina, crea y extrae archivos comprimidos en formatos habituales "
        "como ZIP, TAR, 7z, RAR y otros.",
        "utilidades",
    ),
    _app(
        "org.gnome.TextEditor",
        "Editor de texto",
        "Un editor sencillo para notas y código.",
        "Editor ligero con resaltado de sintaxis, búsqueda, autoguardado y soporte "
        "para documentos grandes. Ideal para notas rápidas y edición de código.",
        "utilidades",
    ),
    _app(
        "org.gnome.Loupe",
        "Visor de imágenes",
        "Visualiza y organiza tus imágenes.",
        "Visor rápido y sencillo con zoom, rotación, información EXIF y navegación "
        "entre las imágenes de una carpeta.",
        "utilidades",
    ),
    _app(
        "org.mozilla.Thunderbird",
        "Thunderbird",
        "Correo, calendario y noticias.",
        "Cliente de correo libre con cuentas múltiples, calendario integrado, "
        "firmas, filtros y cifrado OpenPGP.",
        "comunicacion",
    ),
    _app(
        "org.chromium.Chromium",
        "Chromium",
        "Navegador libre basado en Blink.",
        "Navegador de código abierto que sirve de base a muchos otros. Incluye "
        "perfiles, extensiones y herramientas de desarrollo.",
        "internet",
    ),
    _app(
        "com.brave.Browser",
        "Brave",
        "Navegador con bloqueo de anuncios.",
        "Navegador centrado en la privacidad que bloquea rastreadores y anuncios, "
        "con búsqueda propia y recompensas opcionales.",
        "internet",
    ),
    _app(
        "us.zoom.Zoom",
        "Zoom",
        "Videollamadas y reuniones.",
        "Reuniones, clases y webinarios con vídeo, chat, grabación y uso compartido "
        "de pantalla. Requiere una cuenta de Zoom.",
        "comunicacion",
    ),
    _app(
        "com.slack.Slack",
        "Slack",
        "Mensajería para equipos.",
        "Canales, mensajes directos, llamadas y archivos compartidos para organizar "
        "el trabajo de un equipo. Requiere un espacio de Slack.",
        "comunicacion",
    ),
    _app(
        "org.godotengine.Godot",
        "Godot",
        "Motor de videojuegos 2D y 3D.",
        "Motor libre con editor integrado, lenguaje GDScript y soporte para 2D, "
        "3D, físicas y exportación a escritorio, web y móviles.",
        "desarrollo",
    ),
    _app(
        "org.gnome.Nautilus",
        "Nautilus",
        "Explorador de archivos de GNOME.",
        "Navega por tus carpetas con pestañas, búsqueda, vistas de iconos y lista, "
        "montaje de unidades y conexiones remotas.",
        "utilidades",
    ),
    _app(
        "org.gnome.Calculator",
        "Calculadora",
        "Cálculos avanzados y conversiones.",
        "Calculadora científica con historial, funciones matemáticas, variables y "
        "conversión de unidades y monedas.",
        "utilidades",
    ),
    _app(
        "io.github.celluloid_player.Celluloid",
        "Celluloid",
        "Reproductor de vídeo sencillo.",
        "Reproductor basado en mpv con controles nativos, aceleración por hardware, "
        "capturas y soporte para transmisiones de red.",
        "multimedia",
    ),
    _app(
        "com.github.wwmm.easyeffects",
        "Easy Effects",
        "Efectos de audio en tiempo real.",
        "Aplica ecualización, reducción de ruido, compresión y otros efectos al "
        "sonido del sistema con perfiles por dispositivo de salida.",
        "multimedia",
    ),
    _app(
        "org.localsend.localsend_app",
        "LocalSend",
        "Comparte archivos por la red local.",
        "Envía archivos y textos entre equipos de la misma red sin nube, sin cuenta "
        "y sin conexión a internet.",
        "utilidades",
    ),
    _app(
        "org.musescore.MuseScore",
        "MuseScore",
        "Partituras y notación musical.",
        "Escribe, reproduce e imprime partituras con notación profesional, "
        "instrumentos virtuales y exportación a MIDI y PDF.",
        "educacion",
    ),
    _app(
        "com.github.johnfactotum.Foliate",
        "Foliate",
        "Lector de libros electrónicos.",
        "Lector de EPUB con índice, notas, búsqueda, tipografía ajustable y modo de "
        "una o dos páginas. Ideal para estudiar y leer por capítulos.",
        "educacion",
    ),
]


def app_by_id(app_id):
    for app in APPS:
        if app["id"] == app_id:
            return app
    return None


def category_name(category_id):
    for category in CATEGORIES:
        if category["id"] == category_id:
            return category["name"]
    return "Otras"
