pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Thin niri IPC adapter. It polls the niri socket with `niri msg --json`.
// Outside a niri session it simply stays idle, so the rest of the shell can
// still be previewed on another compositor (see M3NIRI_DEMO).
Singleton {
    id: root

    readonly property bool inNiri: {
        const sock = Quickshell.env("NIRI_SOCKET");
        return sock !== undefined && sock !== null && String(sock).length > 0;
    }
    readonly property bool demo: Quickshell.env("M3NIRI_DEMO") === "1"

    property bool available: false
    property var workspaces: []
    property var focusedWindow: null
    property var outputs: ({})

    readonly property string focusedOutput: {
        for (let i = 0; i < workspaces.length; i++) {
            if (workspaces[i].is_focused)
                return workspaces[i].output;
        }
        if (focusedWindow && focusedWindow.workspace_id !== undefined) {
            for (let j = 0; j < workspaces.length; j++) {
                if (workspaces[j].id === focusedWindow.workspace_id)
                    return workspaces[j].output;
            }
        }
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "";
    }

    function workspacesFor(output) {
        const list = [];
        for (let i = 0; i < workspaces.length; i++) {
            const w = workspaces[i];
            if (!output || w.output === output)
                list.push(w);
        }
        list.sort((a, b) => a.idx - b.idx);
        return list;
    }

    function focusedWorkspace() {
        for (let i = 0; i < workspaces.length; i++) {
            if (workspaces[i].is_focused)
                return workspaces[i];
        }
        return null;
    }

    function appIcon(appId) {
        if (!appId)
            return "";
        const needle = String(appId).toLowerCase();
        const list = DesktopEntries.applications.values || [];
        for (let i = 0; i < list.length; i++) {
            const e = list[i];
            const startup = (e.startupClass || "").toLowerCase();
            const id = (e.id || "").toLowerCase().replace(/\.desktop$/, "");
            if (startup === needle || id === needle || id.endsWith("." + needle))
                return e.icon;
        }
        return "";
    }

    function runAction(args) {
        if (!inNiri)
            return;
        Quickshell.execDetached(["niri", "msg", "action"].concat(args));
    }

    function focusWorkspace(idx) {
        runAction(["focus-workspace", String(idx)]);
    }

    function toggleOverview() {
        runAction(["toggle-overview"]);
    }

    function spawn(command) {
        if (inNiri)
            runAction(["spawn", "--", "sh", "-c", command]);
        else
            Quickshell.execDetached(["sh", "-c", command]);
    }

    function quitSession() {
        runAction(["quit", "--skip-confirmation"]);
    }

    function parseWorkspaces(text) {
        try {
            const data = JSON.parse(text);
            if (Array.isArray(data)) {
                workspaces = data;
                available = true;
            }
        } catch (e) {
            console.warn("m3niri: invalid niri workspaces json");
        }
    }

    function parseFocusedWindow(text) {
        try {
            const data = JSON.parse(text);
            focusedWindow = (data && typeof data === "object") ? data : null;
        } catch (e) {
            focusedWindow = null;
        }
    }

    function poll() {
        if (!inNiri || demo)
            return;
        if (!wsProc.running)
            wsProc.running = true;
        if (!fwProc.running)
            fwProc.running = true;
        if (!outProc.running)
            outProc.running = true;
    }

    // ------------------------------------------------------------ displays
    function outputFor(name) {
        if (!name || !outputs)
            return null;
        return outputs[name] || null;
    }

    function outputNames() {
        return outputs ? Object.keys(outputs) : [];
    }

    function currentMode(output) {
        if (!output)
            return null;
        const modes = output.modes || [];
        const cur = output.current_mode;
        if (cur && typeof cur === "object")
            return cur;
        if (typeof cur === "number" && modes[cur])
            return modes[cur];
        for (let i = 0; i < modes.length; i++) {
            if (modes[i].is_current)
                return modes[i];
        }
        return modes.length > 0 ? modes[0] : null;
    }

    function modeHz(mode) {
        if (!mode)
            return 0;
        return Math.round((mode.refresh_rate || 0) / 1000);
    }

    // Una entrada por resolución; se conserva la frecuencia más alta.
    function uniqueModes(output) {
        if (!output || !Array.isArray(output.modes))
            return [];
        const bySize = {};
        for (let i = 0; i < output.modes.length; i++) {
            const m = output.modes[i];
            const key = m.width + "x" + m.height;
            const hz = modeHz(m);
            if (!bySize[key] || hz > bySize[key].hz)
                bySize[key] = { width: m.width, height: m.height, hz: hz, mode: m };
        }
        const list = Object.keys(bySize).map(function (k) { return bySize[k]; });
        list.sort(function (a, b) {
            return (b.width * b.height) - (a.width * a.height);
        });
        return list;
    }

    function applyOutput(name, args) {
        if (!inNiri || !name)
            return;
        Quickshell.execDetached(["niri", "msg", "output", name].concat(args));
        outputRefresh.restart();
    }

    function setOutputMode(name, width, height, hz) {
        applyOutput(name, ["mode", width + "x" + height + "@" + Math.round(hz)]);
    }

    function setOutputVrr(name, enabled) {
        applyOutput(name, ["vrr", enabled ? "on" : "off"]);
    }

    function setOutputScale(name, scale) {
        applyOutput(name, ["scale", String(scale)]);
    }

    function parseOutputs(text) {
        try {
            const data = JSON.parse(text);
            if (data && typeof data === "object")
                outputs = data;
        } catch (e) {
            console.warn("m3niri: invalid niri outputs json");
        }
    }

    Timer {
        id: outputRefresh
        interval: 500
        onTriggered: root.pollOutputs()
    }

    function pollOutputs() {
        if (!inNiri || demo)
            return;
        if (!outProc.running)
            outProc.running = true;
    }

    Process {
        id: wsProc
        command: ["niri", "msg", "--json", "workspaces"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.parseWorkspaces(text)
        }
        onExited: (code, status) => {
            if (code !== 0)
                root.available = false;
        }
    }

    Process {
        id: fwProc
        command: ["niri", "msg", "--json", "focused-window"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.parseFocusedWindow(text)
        }
    }

    Process {
        id: outProc
        command: ["niri", "msg", "--json", "outputs"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.parseOutputs(text)
        }
    }

    Timer {
        interval: 850
        repeat: true
        running: root.inNiri && !root.demo
        triggeredOnStart: true
        onTriggered: root.poll()
    }

    Timer {
        interval: 2500
        repeat: true
        running: root.inNiri && !root.demo
        triggeredOnStart: true
        onTriggered: root.pollOutputs()
    }

    // Preview mode for non-niri sessions / screenshots.
    Component.onCompleted: {
        if (!demo)
            return;
        const out = Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "eDP-1";
        workspaces = [
            { id: 1, idx: 1, name: "1", output: out, is_active: false, is_focused: false },
            { id: 2, idx: 2, name: "2", output: out, is_active: true, is_focused: true },
            { id: 3, idx: 3, name: "3", output: out, is_active: false, is_focused: false },
            { id: 4, idx: 4, name: "4", output: out, is_active: false, is_focused: false }
        ];
        focusedWindow = {
            id: 1,
            title: "m3niri — Material 3 shell",
            app_id: "code",
            workspace_id: 2,
            is_focused: true
        };
        outputs = {};
        outputs[out] = {
            name: out,
            make: "BarcoOS",
            model: "Panel de práctica",
            modes: [
                { width: 2560, height: 1440, refresh_rate: 165000, is_preferred: true },
                { width: 1920, height: 1080, refresh_rate: 144000 },
                { width: 1920, height: 1080, refresh_rate: 60000 },
                { width: 1280, height: 720, refresh_rate: 60000 }
            ],
            current_mode: 0,
            vrr_supported: true,
            vrr_enabled: false,
            logical: { x: 0, y: 0, width: 2560, height: 1440, scale: 1.0, transform: "normal" }
        };
        available = true;
    }
}
