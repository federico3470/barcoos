pragma Singleton

import QtQuick
import Quickshell

// Nombres de fecha en español, independientes del locale del sistema. Qt cae
// al locale C en muchas configuraciones, por eso los meses están escritos a
// mano. El nombre M3Locale evita chocar con el tipo QtQml.Locale.
Singleton {
    id: root

    readonly property var days: [
        "domingo", "lunes", "martes", "miércoles",
        "jueves", "viernes", "sábado"
    ]

    readonly property var daysShort: [
        "dom", "lun", "mar", "mié", "jue", "vie", "sáb"
    ]

    readonly property var months: [
        "enero", "febrero", "marzo", "abril", "mayo", "junio",
        "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"
    ]

    readonly property var monthsShort: [
        "ene", "feb", "mar", "abr", "may", "jun",
        "jul", "ago", "sep", "oct", "nov", "dic"
    ]

    function shortDate(date) {
        if (!date)
            return "";
        return daysShort[date.getDay()] + " " + date.getDate() + " "
            + monthsShort[date.getMonth()];
    }

    function longDate(date) {
        if (!date)
            return "";
        return days[date.getDay()] + " " + date.getDate() + " de "
            + months[date.getMonth()];
    }
}
