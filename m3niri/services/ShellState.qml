pragma Singleton

import QtQuick
import Quickshell

// Coordinates the shell surfaces. Only one modal surface is open at a time.
Singleton {
    id: root

    property bool launcherOpen: false
    property bool controlCenterOpen: false
    property bool powerOpen: false
    property bool islandOpen: false
    property string islandScreen: ""
    property int islandPage: 0
    property string activeScreen: ""

    readonly property bool overlayOpen: launcherOpen || controlCenterOpen || powerOpen
    readonly property string focusedOutput: Niri.focusedOutput

    property bool osdVisible: false
    property string osdScreen: ""
    property string osdIcon: "volume_up"
    property string osdLabel: "Volumen"
    property real osdValue: 0.5
    property bool osdMuted: false

    Timer {
        id: osdTimer
        interval: 1700
        onTriggered: root.osdVisible = false
    }

    function fallbackScreen() {
        if (Quickshell.screens.length > 0)
            return Quickshell.screens[0].name;
        return "";
    }

    function screenFor(name) {
        if (name && name.length > 0)
            return name;
        if (Niri.focusedOutput && Niri.focusedOutput.length > 0)
            return Niri.focusedOutput;
        return fallbackScreen();
    }

    function closeAll() {
        launcherOpen = false;
        controlCenterOpen = false;
        powerOpen = false;
        islandOpen = false;
    }

    function openIsland(screen) {
        const target = screenFor(screen);
        closeAll();
        islandScreen = target;
        islandPage = 0;
        islandOpen = true;
    }

    function closeIsland() {
        islandOpen = false;
    }

    function toggleIsland(screen) {
        if (islandOpen)
            closeIsland();
        else
            openIsland(screen);
    }

    function openLauncher(screen) {
        const target = screenFor(screen);
        closeAll();
        activeScreen = target;
        launcherOpen = true;
    }

    function toggleLauncher(screen) {
        if (launcherOpen)
            closeAll();
        else
            openLauncher(screen);
    }

    function openControlCenter(screen) {
        const target = screenFor(screen);
        closeAll();
        activeScreen = target;
        controlCenterOpen = true;
    }

    function toggleControlCenter(screen) {
        if (controlCenterOpen)
            closeAll();
        else
            openControlCenter(screen);
    }

    function openPower(screen) {
        const target = screenFor(screen);
        closeAll();
        activeScreen = target;
        powerOpen = true;
    }

    function togglePower(screen) {
        if (powerOpen)
            closeAll();
        else
            openPower(screen);
    }

    function showOsd(icon, label, value, muted) {
        osdIcon = icon;
        osdLabel = label;
        osdValue = Math.max(0, Math.min(1, value));
        osdMuted = muted === true;
        osdScreen = Niri.focusedOutput || fallbackScreen();
        osdVisible = true;
        osdTimer.restart();
    }
}
