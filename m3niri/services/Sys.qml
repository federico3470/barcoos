pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Small system facade: audio (PipeWire), brightness, network, bluetooth,
// battery and session actions.
Singleton {
    id: root

    readonly property string user: String(Quickshell.env("USER") || "usuario")
    readonly property string userName: user.length > 0
        ? user.charAt(0).toUpperCase() + user.slice(1) : "Usuario"

    // ------------------------------------------------------------- audio
    // wpctl is used instead of the Pipewire service because the latter reports
    // 0 for some routed/EasyEffects sinks. wpctl is part of PipeWire.
    property real volume: 0
    property bool muted: false
    property bool hasAudio: false
    property bool ready: false
    property double suppressUntil: 0

    readonly property int volumePercent: Math.round(volume * 100)

    readonly property string volumeIcon: {
        if (muted || volume <= 0.001)
            return "volume_off";
        if (volume < 0.4)
            return "volume_down";
        return "volume_up";
    }

    function markLocal() {
        root.suppressUntil = Date.now() + 1500;
    }

    function setVolume(v) {
        const next = Math.max(0, Math.min(1, v));
        const wasMuted = root.muted;
        root.volume = next;
        if (wasMuted && next > 0) {
            root.muted = false;
            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "0"]);
        }
        Quickshell.execDetached([
            "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@",
            Math.round(next * 100) + "%"
        ]);
        markLocal();
        ShellState.showOsd(root.muted ? "volume_off" : root.volumeIcon,
                           root.muted ? "Silenciado" : "Volumen",
                           root.volume, root.muted);
    }

    function stepVolume(delta) {
        setVolume(volume + delta);
    }

    function toggleMute() {
        root.muted = !root.muted;
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        markLocal();
        ShellState.showOsd(root.muted ? "volume_off" : root.volumeIcon,
                           root.muted ? "Silenciado" : "Volumen",
                           root.volume, root.muted);
    }

    function pollVolume() {
        if (!volumeProc.running)
            volumeProc.running = true;
    }

    function parseVolume(text) {
        const t = String(text || "");
        const match = t.match(/Volume:\s*([0-9.]+)/);
        if (!match)
            return;
        if (Date.now() < root.suppressUntil)
            return;
        const next = Math.max(0, Math.min(1, parseFloat(match[1])));
        const nextMuted = /MUTED/i.test(t);
        const changed = Math.abs(next - root.volume) > 0.005 || nextMuted !== root.muted;
        root.volume = next;
        root.muted = nextMuted;
        root.hasAudio = true;
        if (root.ready && changed) {
            ShellState.showOsd(root.muted ? "volume_off" : root.volumeIcon,
                               root.muted ? "Silenciado" : "Volumen",
                               root.volume, root.muted);
        }
    }

    Process {
        id: volumeProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.parseVolume(text)
        }
    }

    Timer {
        interval: 900
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.pollVolume()
    }

    Timer {
        interval: 1200
        running: true
        onTriggered: root.ready = true
    }

    // --------------------------------------------------------- brightness
    property bool hasBrightness: false
    property int brightness: 0
    property bool brightnessChecked: false
    property int pendingBrightness: -1

    function setBrightness(percent) {
        const next = Math.max(1, Math.min(100, Math.round(percent)));
        brightness = next;
        pendingBrightness = next;
        ShellState.showOsd("brightness_6", "Brillo", next / 100, false);
        if (hasBrightness)
            brightnessSet.restart();
    }

    function stepBrightness(delta) {
        setBrightness(brightness + delta);
    }

    Process {
        id: brightnessGet
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.parseBrightness(text)
        }
        onExited: (code, status) => {
            root.brightnessChecked = true;
            if (code !== 0) {
                root.hasBrightness = false;
                brightnessTimer.stop();
            }
        }
    }

    Timer {
        id: brightnessSet
        interval: 45
        onTriggered: {
            if (root.pendingBrightness >= 0 && root.hasBrightness)
                Quickshell.execDetached(["brightnessctl", "set", root.pendingBrightness + "%"]);
        }
    }

    Timer {
        id: brightnessTimer
        interval: 3000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            if (!brightnessGet.running)
                brightnessGet.running = true;
        }
    }

    function parseBrightness(text) {
        const line = String(text || "").trim().split("\n")[0];
        if (!line)
            return;
        const parts = line.split(",");
        if (parts.length >= 4) {
            const pct = parseInt(parts[3]);
            if (!isNaN(pct)) {
                brightness = pct;
                hasBrightness = true;
            }
        }
    }

    // -------------------------------------------------------- updates
    // -1 unknown, 0 up to date, >0 pending packages.
    property int updatesPending: -1
    property bool checkingUpdates: false
    property int updateLines: 0

    function checkUpdates() {
        if (updateProc.running)
            return;
        checkingUpdates = true;
        updateProc.running = true;
    }

    function updateSystem() {
        Quickshell.execDetached(["barcoos-update"]);
    }

    Process {
        id: updateProc
        command: ["checkupdates"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                const body = String(text || "").trim();
                root.updateLines = body.length === 0 ? 0 : body.split("\n").length;
            }
        }
        onExited: (code, status) => {
            root.checkingUpdates = false;
            if (code === 2)
                root.updatesPending = 0;
            else if (code === 0)
                root.updatesPending = root.updateLines;
            else
                root.updatesPending = -1;
        }
    }

    Timer {
        interval: 6 * 60 * 60 * 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.checkUpdates()
    }

    // -------------------------------------------------------------- wifi
    property bool hasWifi: false
    property bool wifiEnabled: false

    function toggleWifi() {
        wifiEnabled = !wifiEnabled;
        Quickshell.execDetached(["nmcli", "radio", "wifi", wifiEnabled ? "on" : "off"]);
        wifiRefresh.restart();
    }

    Process {
        id: wifiProc
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                const v = String(text || "").trim().toLowerCase();
                root.wifiEnabled = v.indexOf("enabled") === 0;
                root.hasWifi = true;
            }
        }
    }

    Timer {
        id: wifiRefresh
        interval: 1400
        onTriggered: root.pollWifi()
    }

    Timer {
        interval: 7000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.pollWifi()
    }

    function pollWifi() {
        if (!wifiProc.running)
            wifiProc.running = true;
    }

    // --------------------------------------------------------- bluetooth
    property bool hasBluetooth: false
    property bool bluetoothEnabled: false

    function toggleBluetooth() {
        bluetoothEnabled = !bluetoothEnabled;
        Quickshell.execDetached(["bluetoothctl", "power", bluetoothEnabled ? "on" : "off"]);
        bluetoothRefresh.restart();
    }

    Process {
        id: btProc
        command: ["bluetoothctl", "show"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                const t = String(text || "");
                root.bluetoothEnabled = /Powered:\s*yes/i.test(t);
                root.hasBluetooth = t.length > 0;
            }
        }
    }

    Timer {
        id: bluetoothRefresh
        interval: 1400
        onTriggered: root.pollBluetooth()
    }

    Timer {
        interval: 9000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.pollBluetooth()
    }

    function pollBluetooth() {
        if (!btProc.running)
            btProc.running = true;
    }

    // ---------------------------------------------------------- battery
    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery ? battery.isPresent : false
    // Quickshell exposes UPower's charge level as 0..1, not 0..100.
    readonly property int batteryPercent: {
        if (!battery || !battery.isPresent)
            return 0;
        const p = battery.percentage;
        return isNaN(p) ? 0 : Math.round(p * 100);
    }
    readonly property bool charging: battery
        ? (battery.state === UPowerDeviceState.Charging
           || battery.state === UPowerDeviceState.FullyCharged
           || battery.state === UPowerDeviceState.PendingCharge)
        : false

    readonly property string batteryIcon: {
        if (!hasBattery)
            return "battery_unknown";
        if (charging)
            return "battery_charging_full";
        const p = batteryPercent;
        if (p >= 95) return "battery_full";
        if (p >= 80) return "battery_6_bar";
        if (p >= 65) return "battery_5_bar";
        if (p >= 50) return "battery_4_bar";
        if (p >= 35) return "battery_3_bar";
        if (p >= 20) return "battery_2_bar";
        if (p >= 10) return "battery_1_bar";
        return "battery_alert";
    }

    // ---------------------------------------------------------- session
    function lockSession() {
        Quickshell.execDetached(["loginctl", "lock-session"]);
    }

    function suspend() {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }

    function reboot() {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function poweroff() {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    function logout() {
        Niri.quitSession();
    }
}
