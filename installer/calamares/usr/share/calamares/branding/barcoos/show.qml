/* Presentación del instalador BarcoOS. */
import QtQuick
import calamares.slideshow 1.0

Presentation {
    id: presentation

    function nextSlide() {
        presentation.goToNextSlide()
    }

    function replaySlide(index) {
        if (index === 1) {
            introB.restart()
        } else if (index === 2) {
            introC.restart()
        } else {
            introA.restart()
        }
    }

    onCurrentSlideChanged: replaySlide(presentation.currentSlide)

    SequentialAnimation {
        id: introA
        PauseAnimation { duration: 90 }

        ParallelAnimation {
            NumberAnimation {
                target: colA
                property: "opacity"
                from: 0
                to: 1
                duration: 620
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: colA
                property: "shiftY"
                from: 28
                to: 0
                duration: 620
                easing.type: Easing.OutCubic
            }
        }
    }

    SequentialAnimation {
        id: introB
        PauseAnimation { duration: 90 }

        ParallelAnimation {
            NumberAnimation {
                target: colB
                property: "opacity"
                from: 0
                to: 1
                duration: 620
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: colB
                property: "shiftY"
                from: 28
                to: 0
                duration: 620
                easing.type: Easing.OutCubic
            }
        }
    }

    SequentialAnimation {
        id: introC
        PauseAnimation { duration: 90 }

        ParallelAnimation {
            NumberAnimation {
                target: colC
                property: "opacity"
                from: 0
                to: 1
                duration: 620
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: colC
                property: "shiftY"
                from: 28
                to: 0
                duration: 620
                easing.type: Easing.OutCubic
            }
        }
    }

    Timer {
        id: advanceTimer
        interval: 7000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#0b1d2a"

            Rectangle {
                width: parent.width
                height: parent.height * 0.34
                anchors.bottom: parent.bottom
                color: "#0e3a52"
                opacity: 0.5
            }

            Rectangle {
                width: 220
                height: 220
                radius: 110
                anchors.horizontalCenter: parent.horizontalCenter
                y: colA.y + colA.height / 2 - 170
                color: "transparent"
                border.width: 1
                border.color: "#16a6a1"
                opacity: 0.25

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.14; to: 0.42; duration: 2600; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.42; to: 0.14; duration: 2600; easing.type: Easing.InOutSine }
                }
            }

            Column {
                id: colA
                property real shiftY: 0
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.82, 760)
                spacing: 22
                transform: Translate { y: colA.shiftY }

                Image {
                    source: "logo.png"
                    width: 104
                    height: 104
                    fillMode: Image.PreserveAspectFit
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: qsTr("Bienvenido a bordo")
                    color: "#f5fafc"
                    font.family: "Noto Sans"
                    font.pixelSize: 34
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                }

                Text {
                    text: qsTr("Un barco listo para zarpar. Elige el rumbo y nosotros preparamos el resto.")
                    color: "#b8d8e4"
                    font.family: "Noto Sans"
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    width: parent.width
                }

                Text {
                    text: qsTr("Estamos preparando tu sistema. Esto puede tardar unos minutos.")
                    color: "#f4b942"
                    font.family: "Noto Sans"
                    font.pixelSize: 15
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    width: parent.width
                }
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#f5f5f7"

            Column {
                id: colB
                property real shiftY: 0
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.78, 720)
                spacing: 24
                transform: Translate { y: colB.shiftY }

                Image {
                    source: "logo.png"
                    width: 118
                    height: 118
                    fillMode: Image.PreserveAspectFit
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: qsTr("Tu sistema, tus reglas")
                    color: "#1d1d1f"
                    font.family: "Noto Sans"
                    font.pixelSize: 30
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                }

                Text {
                    text: qsTr("BarcoOS incluye un sistema limpio, Flatpak y Barco Store. La interfaz y el shell los eliges tú.")
                    color: "#4b5560"
                    font.family: "Noto Sans"
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    width: parent.width
                }
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#0b1d2a"

            Column {
                id: colC
                property real shiftY: 0
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.78, 720)
                spacing: 22
                transform: Translate { y: colC.shiftY }

                Text {
                    text: qsTr("Navega libre")
                    color: "#f4b942"
                    font.family: "Noto Sans"
                    font.pixelSize: 36
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                }

                Text {
                    text: qsTr("Al terminar podrás reiniciar, retirar el USB y empezar a construir tu entorno.")
                    color: "#f5fafc"
                    font.family: "Noto Sans"
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    width: parent.width
                }

                Text {
                    text: qsTr("BarcoOS · 1.0 «Marea»")
                    color: "#7fc9d4"
                    font.family: "Noto Sans"
                    font.pixelSize: 15
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                }
            }
        }
    }

    function onActivate() {
        presentation.currentSlide = 0
        introA.restart()
    }

    function onLeave() {
    }
}
