// 🖤 PICXY Menu Bar — QML UI (strict monochrome design system)
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root

    visible: false
    width: 900
    height: 32
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint

    // ───────────────────────── top strip
    Rectangle {
        id: strip
        anchors.fill: parent
        visible: !backend.overlay
        color: "#E6080808"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 14
            spacing: 10

            Rectangle {
                id: picxyButton
                width: 78
                height: 24
                radius: 12
                color: picxyMouse.containsMouse ? "#202020" : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "◉ PICXY"
                    color: "#F5F5F5"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: picxyMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: backend.overlay = true
                }
            }

            Text {
                text: "PICXY ARCH OS"
                color: "#808080"
                font.pixelSize: 11
                visible: root.width > 700
            }

            Item {
                Layout.fillWidth: true
            }

            Text {
                id: clock
                color: "#E0E0E0"
                font.pixelSize: 12
                text: Qt.formatDateTime(new Date(), "ddd d MMM  hh:mm")

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: clock.text = Qt.formatDateTime(new Date(), "ddd d MMM  hh:mm")
                }
            }
        }
    }

    // ───────────────────────── fullscreen overlay (launcher + search)
    Rectangle {
        id: overlay
        anchors.fill: parent
        visible: backend.overlay
        color: "#F2080808"

        Column {
            anchors.centerIn: parent
            width: Math.min(parent.width - 120, 560)
            spacing: 14

            TextField {
                id: search
                width: parent.width
                height: 44
                placeholderText: "Search applications…"
                color: "#F5F5F5"
                placeholderTextColor: "#707070"
                font.pixelSize: 16
                leftPadding: 16
                rightPadding: 16
                focus: backend.overlay

                background: Rectangle {
                    radius: 12
                    color: "#1B1B1B"
                    border.color: search.activeFocus ? "#FFFFFF" : "#303030"
                    border.width: search.activeFocus ? 1 : 1
                }

                onTextChanged: backend.setFilter(text)
                Keys.onEscapePressed: backend.overlay = false
                Keys.onReturnPressed: {
                    if (list.count > 0)
                        backend.launch(0)
                }
            }

            Rectangle {
                width: parent.width
                height: Math.min(list.contentHeight + 16, root.height - 160)
                radius: 12
                color: "#151515"
                visible: list.count > 0
                clip: true

                ListView {
                    id: list
                    anchors.fill: parent
                    anchors.margins: 8
                    model: apps
                    clip: true
                    spacing: 2
                    keyNavigationEnabled: true

                    delegate: Rectangle {
                        width: list.width
                        height: 38
                        radius: 8
                        color: delMouse.containsMouse || ListView.isCurrentItem ? "#202020"
                                                                                : "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            text: model.name
                            color: "#F5F5F5"
                            font.pixelSize: 15
                        }

                        MouseArea {
                            id: delMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.launch(index)
                        }
                    }

                    Keys.onEscapePressed: backend.overlay = false
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: list.count + " applications   ·   Esc to close"
                color: "#606060"
                font.pixelSize: 11
            }
        }
    }

    Connections {
        target: backend
        function onOverlayChanged() {
            if (backend.overlay) {
                search.text = ""
                backend.setFilter("")
                search.forceActiveFocus()
            }
        }
    }
}
