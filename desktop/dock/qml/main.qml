// 🖤 PICXY Dock — QML UI: floating monochrome dock with macOS-style magnification
import QtQuick

Window {
    id: root

    visible: false
    width: row.width + pad * 2
    height: 60
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint

    readonly property real base: 44
    readonly property real gap: 8
    readonly property real pad: 10
    property real mouseX: -99999

    // floating translucent container
    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#D9080808"
        border.width: 1
        border.color: "#1AFFFFFF"
    }

    // mouse tracker for magnification (non-interactive)
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        z: 0
        onPositionChanged: function (mouse) {
            root.mouseX = mouse.x
        }
        onExited: root.mouseX = -99999
    }

    Row {
        id: row
        z: 1
        anchors.bottom: parent.bottom
        anchors.bottomMargin: pad
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: gap

        Repeater {
            model: apps

            delegate: Item {
                id: item

                readonly property real centerInRow: index * (root.base + root.gap) + root.base / 2
                readonly property real dist: Math.abs(root.mouseX - (row.x + item.centerInRow))
                readonly property real targetScale: 1 + 0.55 * Math.max(0, 1 - dist / 150)

                width: root.base
                height: root.base

                Rectangle {
                    id: tile

                    anchors.bottom: parent.bottom
                    width: root.base
                    height: root.base
                    radius: 13
                    color: tileMouse.containsMouse ? "#2A2A2A" : "#1B1B1B"
                    border.width: 1
                    border.color: "#26FFFFFF"
                    z: 1

                    // macOS-style magnification (visual only, grows upward)
                    scale: item.targetScale
                    transformOrigin: Item.Bottom
                    Behavior on scale {
                        NumberAnimation {
                            duration: 90
                            easing.type: Easing.OutCubic
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: model.name.length > 0 ? model.name.charAt(0).toUpperCase() : "?"
                        color: "#F5F5F5"
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: tileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: backend.launch(index)
                    }
                }

                // hover label above the tile
                Rectangle {
                    visible: tileMouse.containsMouse
                    anchors.horizontalCenter: tile.horizontalCenter
                    anchors.bottom: tile.top
                    anchors.bottomMargin: 10 * tile.scale
                    width: labelText.width + 16
                    height: 24
                    radius: 8
                    color: "#F2151515"
                    border.width: 1
                    border.color: "#26FFFFFF"
                    z: 2

                    Text {
                        id: labelText
                        anchors.centerIn: parent
                        text: model.name
                        color: "#F5F5F5"
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
