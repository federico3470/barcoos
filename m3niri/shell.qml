import QtQuick
import Quickshell
import Quickshell.Io
import "services"
import "components"

// M3Niri — a Material 3 Expressive shell for the niri compositor.
// Entry point: one ShellScreen (bar + overlays) per monitor.
Scope {
    id: root

    Variants {
        model: Quickshell.screens
        delegate: ShellScreen {
            required property var modelData
            screenInfo: modelData
        }
    }

    // Control surface for niri keybinds:
    //   qs -c m3niri ipc call m3niri toggleLauncher
    IpcHandler {
        target: "m3niri"

        function openLauncher(): void { ShellState.openLauncher(""); }
        function toggleLauncher(): void { ShellState.toggleLauncher(""); }
        function toggleControlCenter(): void { ShellState.toggleControlCenter(""); }
        function togglePower(): void { ShellState.togglePower(""); }
        function toggleIsland(): void { ShellState.toggleIsland(""); }
        function close(): void { ShellState.closeAll(); }

        function volumeUp(): void { Sys.stepVolume(0.05); }
        function volumeDown(): void { Sys.stepVolume(-0.05); }
        function mute(): void { Sys.toggleMute(); }

        function brightnessUp(): void { Sys.stepBrightness(5); }
        function brightnessDown(): void { Sys.stepBrightness(-5); }

        function toggleTheme(): void { Theme.toggleMode(); }
        // IPC arguments arrive as strings.
        function setDarkMode(value: string): void {
            const v = String(value).toLowerCase();
            Theme.setMode(v === "true" || v === "1" || v === "dark" || v === "on");
        }
        function setAccent(hex: string): void { Theme.useSeed(hex); }
        function setWallpaper(path: string): void { Theme.setWallpaper(path); }
        function reload(): void { Quickshell.reload(false); }
    }
}
