pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Owns the single notification server for the shell. Popups read from
// `model`; the control center can dismiss everything at once.
Singleton {
    id: root

    property bool dnd: false
    property int unread: 0
    readonly property var model: server.trackedNotifications

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        actionIconsSupported: true
        imageSupported: true

        onNotification: (notification) => {
            if (root.dnd && notification.urgency !== NotificationUrgency.Critical) {
                notification.tracked = true;
                notification.dismiss();
                return;
            }
            notification.tracked = true;
            root.unread++;
        }
    }

    function clear() {
        const values = server.trackedNotifications.values || [];
        for (let i = 0; i < values.length; i++)
            values[i].dismiss();
        unread = 0;
    }

    function toggleDnd() {
        dnd = !dnd;
    }
}
