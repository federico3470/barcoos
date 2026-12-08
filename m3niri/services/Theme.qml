pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// M3Niri theme.
// The palette follows Material 3 (vibrant scheme). It can be regenerated from
// a seed colour or from the current wallpaper with matugen, which is optional.
Singleton {
    id: root

    readonly property string shellName: "M3Niri"

    // Respeta XDG_CONFIG_HOME igual que install.sh y m3niri-wallpaper.
    readonly property string configDir: {
        const xdg = Quickshell.env("XDG_CONFIG_HOME");
        return (xdg && xdg.length > 0
            ? xdg
            : Quickshell.env("HOME") + "/.config") + "/m3niri";
    }

    // ---------------------------------------------------------------- palette
    // Generated with matugen from #4285F4 (scheme-vibrant). Used as a fallback
    // when matugen is not installed or no wallpaper has been configured.
    readonly property var defaultDarkScheme: ({
        "background": "#0f131c",
        "error": "#ffb4ab",
        "error_container": "#93000a",
        "inverse_on_surface": "#2c303a",
        "inverse_primary": "#005ac1",
        "inverse_surface": "#dfe2ef",
        "on_background": "#dfe2ef",
        "on_error": "#690005",
        "on_error_container": "#ffdad6",
        "on_primary": "#002e69",
        "on_primary_container": "#d8e2ff",
        "on_primary_fixed": "#001a41",
        "on_primary_fixed_variant": "#004494",
        "on_secondary": "#2b2e4d",
        "on_secondary_container": "#dfe0ff",
        "on_secondary_fixed": "#151937",
        "on_secondary_fixed_variant": "#414465",
        "on_surface": "#dfe2ef",
        "on_surface_variant": "#c3c6d3",
        "on_tertiary": "#332958",
        "on_tertiary_container": "#e7deff",
        "on_tertiary_fixed": "#1e1341",
        "on_tertiary_fixed_variant": "#4a4070",
        "outline": "#8d909c",
        "outline_variant": "#434751",
        "primary": "#adc6ff",
        "primary_container": "#004494",
        "primary_fixed": "#d8e2ff",
        "primary_fixed_dim": "#adc6ff",
        "scrim": "#000000",
        "secondary": "#c1c4eb",
        "secondary_container": "#414465",
        "secondary_fixed": "#dfe0ff",
        "secondary_fixed_dim": "#c1c4eb",
        "shadow": "#000000",
        "source_color": "#4285f4",
        "surface": "#0f131c",
        "surface_bright": "#353943",
        "surface_container": "#1c2029",
        "surface_container_high": "#262a33",
        "surface_container_highest": "#31353f",
        "surface_container_low": "#181c25",
        "surface_container_lowest": "#0a0e17",
        "surface_dim": "#0f131c",
        "surface_tint": "#adc6ff",
        "surface_variant": "#434751",
        "tertiary": "#ccbff8",
        "tertiary_container": "#4a4070",
        "tertiary_fixed": "#e7deff",
        "tertiary_fixed_dim": "#ccbff8"
    })

    readonly property var defaultLightScheme: ({
        "background": "#f9f9ff",
        "error": "#ba1a1a",
        "error_container": "#ffdad6",
        "inverse_on_surface": "#eef0fd",
        "inverse_primary": "#adc6ff",
        "inverse_surface": "#2c303a",
        "on_background": "#181c25",
        "on_error": "#ffffff",
        "on_error_container": "#410002",
        "on_primary": "#ffffff",
        "on_primary_container": "#001a41",
        "on_secondary": "#ffffff",
        "on_secondary_container": "#151937",
        "on_secondary_fixed": "#151937",
        "on_secondary_fixed_variant": "#414465",
        "on_surface": "#181c25",
        "on_surface_variant": "#434751",
        "on_tertiary": "#ffffff",
        "on_tertiary_container": "#1e1341",
        "on_tertiary_fixed": "#1e1341",
        "on_tertiary_fixed_variant": "#4a4070",
        "outline": "#737782",
        "outline_variant": "#c3c6d3",
        "primary": "#005ac1",
        "primary_container": "#d8e2ff",
        "primary_fixed": "#d8e2ff",
        "primary_fixed_dim": "#adc6ff",
        "scrim": "#000000",
        "secondary": "#595c7e",
        "secondary_container": "#dfe0ff",
        "secondary_fixed": "#dfe0ff",
        "secondary_fixed_dim": "#c1c4eb",
        "shadow": "#000000",
        "source_color": "#4285f4",
        "surface": "#f9f9ff",
        "surface_bright": "#f9f9ff",
        "surface_container": "#ebedfa",
        "surface_container_high": "#e5e8f5",
        "surface_container_highest": "#dfe2ef",
        "surface_container_low": "#f1f3ff",
        "surface_container_lowest": "#ffffff",
        "surface_dim": "#d7d9e6",
        "surface_tint": "#005ac1",
        "surface_variant": "#dfe2ef",
        "tertiary": "#625789",
        "tertiary_container": "#e7deff",
        "tertiary_fixed": "#e7deff",
        "tertiary_fixed_dim": "#ccbff8"
    })

    // Accent presets generated with matugen (scheme-vibrant). Keeping the key
    // roles embedded means the control center picker works even without
    // matugen installed; surfaces stay neutral and come from the defaults.
    readonly property var accentSchemes: ({
        "#4285F4": {
            "dark": {
                "primary": "#adc6ff", "on_primary": "#002e69",
                "primary_container": "#004494", "on_primary_container": "#d8e2ff",
                "secondary": "#c1c4eb", "on_secondary": "#2b2e4d",
                "secondary_container": "#414465", "on_secondary_container": "#dfe0ff",
                "tertiary": "#ccbff8", "on_tertiary": "#332958",
                "tertiary_container": "#4a4070", "on_tertiary_container": "#e7deff"
            },
            "light": {
                "primary": "#005ac1", "on_primary": "#ffffff",
                "primary_container": "#d8e2ff", "on_primary_container": "#001a41",
                "secondary": "#595c7e", "on_secondary": "#ffffff",
                "secondary_container": "#dfe0ff", "on_secondary_container": "#151937",
                "tertiary": "#625789", "on_tertiary": "#ffffff",
                "tertiary_container": "#e7deff", "on_tertiary_container": "#1e1341"
            }
        },
        "#34A853": {
            "dark": {
                "primary": "#00e465", "on_primary": "#003914",
                "primary_container": "#005320", "on_primary_container": "#68ff8a",
                "secondary": "#a6d0b8", "on_secondary": "#0f3727",
                "secondary_container": "#284e3c", "on_secondary_container": "#c2ecd4",
                "tertiary": "#8fd4c3", "on_tertiary": "#00382f",
                "tertiary_container": "#005144", "on_tertiary_container": "#aaf0de"
            },
            "light": {
                "primary": "#006e2c", "on_primary": "#ffffff",
                "primary_container": "#68ff8a", "on_primary_container": "#002108",
                "secondary": "#406653", "on_secondary": "#ffffff",
                "secondary_container": "#c2ecd4", "on_secondary_container": "#002114",
                "tertiary": "#21695c", "on_tertiary": "#ffffff",
                "tertiary_container": "#aaf0de", "on_tertiary_container": "#00201a"
            }
        },
        "#F9AB00": {
            "dark": {
                "primary": "#ffba45", "on_primary": "#442c00",
                "primary_container": "#614000", "on_primary_container": "#ffddb0",
                "secondary": "#dec38c", "on_secondary": "#3e2e04",
                "secondary_container": "#574419", "on_secondary_container": "#fcdfa6",
                "tertiary": "#dbc679", "on_tertiary": "#3a3000",
                "tertiary_container": "#544603", "on_tertiary_container": "#f8e292"
            },
            "light": {
                "primary": "#805600", "on_primary": "#ffffff",
                "primary_container": "#ffddb0", "on_primary_container": "#281800",
                "secondary": "#705c2e", "on_secondary": "#ffffff",
                "secondary_container": "#fcdfa6", "on_secondary_container": "#251a00",
                "tertiary": "#6d5d1b", "on_tertiary": "#ffffff",
                "tertiary_container": "#f8e292", "on_tertiary_container": "#221b00"
            }
        },
        "#EA4335": {
            "dark": {
                "primary": "#ffb4a9", "on_primary": "#690002",
                "primary_container": "#930004", "on_primary_container": "#ffdad5",
                "secondary": "#f4ba9f", "on_secondary": "#4b2715",
                "secondary_container": "#653d29", "on_secondary_container": "#ffdbcc",
                "tertiary": "#f9b981", "on_tertiary": "#4b2700",
                "tertiary_container": "#683c0e", "on_tertiary_container": "#ffdcc0"
            },
            "light": {
                "primary": "#c00008", "on_primary": "#ffffff",
                "primary_container": "#ffdad5", "on_primary_container": "#410001",
                "secondary": "#80543e", "on_secondary": "#ffffff",
                "secondary_container": "#ffdbcc", "on_secondary_container": "#311303",
                "tertiary": "#835324", "on_tertiary": "#ffffff",
                "tertiary_container": "#ffdcc0", "on_tertiary_container": "#2d1600"
            }
        },
        "#A142F4": {
            "dark": {
                "primary": "#deb7ff", "on_primary": "#4a007f",
                "primary_container": "#6a00b2", "on_primary_container": "#f1dbff",
                "secondary": "#ddbce0", "on_secondary": "#3f2844",
                "secondary_container": "#573e5c", "on_secondary_container": "#fad8fd",
                "tertiary": "#eeb5e0", "on_tertiary": "#4a2244",
                "tertiary_container": "#63385c", "on_tertiary_container": "#ffd7f3"
            },
            "light": {
                "primary": "#8b00e7", "on_primary": "#ffffff",
                "primary_container": "#f1dbff", "on_primary_container": "#2d0050",
                "secondary": "#705574", "on_secondary": "#ffffff",
                "secondary_container": "#fad8fd", "on_secondary_container": "#28132e",
                "tertiary": "#7d4f75", "on_tertiary": "#ffffff",
                "tertiary_container": "#ffd7f3", "on_tertiary_container": "#320c2e"
            }
        }
    })

    property var darkScheme: defaultDarkScheme
    property var lightScheme: defaultLightScheme

    property bool darkMode: true
    property string seed: "#4285F4"
    property string wallpaperPath: ""
    property bool fromWallpaper: false
    property bool generating: false

    readonly property var s: darkMode ? darkScheme : lightScheme

    // ------------------------------------------------------------ M3 tokens
    readonly property color primary: s.primary
    readonly property color onPrimary: s.on_primary
    readonly property color primaryContainer: s.primary_container
    readonly property color onPrimaryContainer: s.on_primary_container
    readonly property color secondary: s.secondary
    readonly property color onSecondary: s.on_secondary
    readonly property color secondaryContainer: s.secondary_container
    readonly property color onSecondaryContainer: s.on_secondary_container
    readonly property color tertiary: s.tertiary
    readonly property color onTertiary: s.on_tertiary
    readonly property color tertiaryContainer: s.tertiary_container
    readonly property color onTertiaryContainer: s.on_tertiary_container
    readonly property color error: s.error
    readonly property color onError: s.on_error
    readonly property color errorContainer: s.error_container
    readonly property color onErrorContainer: s.on_error_container

    readonly property color background: s.background
    readonly property color onBackground: s.on_background
    readonly property color surface: s.surface
    readonly property color onSurface: s.on_surface
    readonly property color surfaceVariant: s.surface_variant
    readonly property color onSurfaceVariant: s.on_surface_variant
    readonly property color surfaceDim: s.surface_dim
    readonly property color surfaceBright: s.surface_bright
    readonly property color surfaceContainerLowest: s.surface_container_lowest
    readonly property color surfaceContainerLow: s.surface_container_low
    readonly property color surfaceContainer: s.surface_container
    readonly property color surfaceContainerHigh: s.surface_container_high
    readonly property color surfaceContainerHighest: s.surface_container_highest
    readonly property color outline: s.outline
    readonly property color outlineVariant: s.outline_variant
    readonly property color inverseSurface: s.inverse_surface
    readonly property color inverseOnSurface: s.inverse_on_surface
    readonly property color inversePrimary: s.inverse_primary
    readonly property color scrim: s.scrim

    // ------------------------------------------------------ liquid glass
    // Superficies translúcidas de vidrio ahumado; se adaptan al tema.
    readonly property color glassTop: darkMode
        ? Qt.rgba(0.125, 0.145, 0.185, 0.82)
        : Qt.rgba(1.0, 1.0, 1.0, 0.74)
    readonly property color glassBottom: darkMode
        ? Qt.rgba(0.035, 0.045, 0.065, 0.88)
        : Qt.rgba(0.92, 0.94, 0.99, 0.66)
    readonly property color glass: darkMode
        ? Qt.rgba(0.055, 0.07, 0.095, 0.68)
        : Qt.rgba(0.97, 0.975, 1.0, 0.62)
    readonly property color glassStrong: darkMode
        ? Qt.rgba(0.045, 0.055, 0.08, 0.88)
        : Qt.rgba(0.985, 0.99, 1.0, 0.86)
    readonly property color glassBorder: darkMode
        ? Qt.rgba(1, 1, 1, 0.14)
        : Qt.rgba(1, 1, 1, 0.75)
    readonly property color glassSheen: darkMode
        ? Qt.rgba(1, 1, 1, 0.18)
        : Qt.rgba(1, 1, 1, 0.85)

    readonly property string fontFamily: "Google Sans Flex"
    readonly property string iconFont: "Material Symbols Rounded"

    // Pixel / Google accent seeds, also used by the control center picker.
    readonly property var accents: [
        { name: "Azul",     color: "#4285F4" },
        { name: "Verde",    color: "#34A853" },
        { name: "Amarillo", color: "#F9AB00" },
        { name: "Rojo",     color: "#EA4335" },
        { name: "Violeta",  color: "#A142F4" }
    ]

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function isDarkColor() {
        return darkMode;
    }

    function toggleMode() {
        darkMode = !darkMode;
        save();
    }

    function setMode(dark) {
        if (darkMode === dark)
            return;
        darkMode = dark;
        save();
    }

    function applyPreset(hex) {
        const key = String(hex || "").toUpperCase();
        const preset = accentSchemes[key];
        if (!preset)
            return false;
        darkScheme = Object.assign({}, defaultDarkScheme, preset.dark);
        lightScheme = Object.assign({}, defaultLightScheme, preset.light);
        generating = false;
        return true;
    }

    function useSeed(hex) {
        seed = hex;
        fromWallpaper = false;
        if (!applyPreset(hex))
            generateSeed(hex);
        save();
    }

    function useWallpaper() {
        if (!wallpaperPath || wallpaperPath.length === 0)
            return;
        fromWallpaper = true;
        generateWallpaper(wallpaperPath);
        save();
    }

    function setWallpaper(path) {
        wallpaperPath = path;
        fromWallpaper = true;
        generateWallpaper(path);
        save();
    }

    function generateSeed(hex) {
        generating = true;
        matugen.exec([
            "matugen", "color", "hex", hex,
            "-t", "scheme-vibrant",
            "-j", "hex", "--dry-run"
        ]);
    }

    function generateWallpaper(path) {
        generating = true;
        matugen.exec([
            "matugen", "image", path,
            "-t", "scheme-vibrant",
            "-j", "hex",
            "--prefer", "saturation",
            "--dry-run"
        ]);
    }

    function ingest(text) {
        generating = false;
        if (!text || text.length === 0)
            return;
        try {
            const data = JSON.parse(text);
            if (!data.colors)
                return;
            const dark = {};
            const light = {};
            for (const key in data.colors) {
                dark[key] = data.colors[key].dark.color;
                light[key] = data.colors[key].light.color;
            }
            // Merge over the defaults so older/newer matugen versions that
            // omit a token cannot leave holes in the palette.
            darkScheme = Object.assign({}, defaultDarkScheme, dark);
            lightScheme = Object.assign({}, defaultLightScheme, light);
        } catch (e) {
            console.warn("m3niri: could not parse matugen output:", e);
        }
    }

    function loadPrefs(raw) {
        if (!raw || raw.length === 0)
            return;
        try {
            const p = JSON.parse(raw);
            if (typeof p.darkMode === "boolean")
                darkMode = p.darkMode;
            if (typeof p.seed === "string")
                seed = p.seed;
            if (typeof p.wallpaper === "string")
                wallpaperPath = p.wallpaper;
            if (p.fromWallpaper === true && wallpaperPath.length > 0) {
                fromWallpaper = true;
                generateWallpaper(wallpaperPath);
            } else if (!applyPreset(seed)) {
                generateSeed(seed);
            }
        } catch (e) {
            console.warn("m3niri: invalid theme.json");
        }
    }

    function save() {
        prefs.setText(JSON.stringify({
            darkMode: darkMode,
            seed: seed,
            wallpaper: wallpaperPath,
            fromWallpaper: fromWallpaper
        }));
    }

    FileView {
        id: prefs
        path: root.configDir + "/theme.json"
        preload: true
        watchChanges: false
        printErrors: false
        onLoaded: root.loadPrefs(text())
    }

    Process {
        id: matugen
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.ingest(text)
        }
        onExited: root.generating = false
    }

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", root.configDir]);
        const envWallpaper = Quickshell.env("M3NIRI_WALLPAPER");
        if (envWallpaper && envWallpaper.length > 0)
            setWallpaper(envWallpaper);
    }
}
