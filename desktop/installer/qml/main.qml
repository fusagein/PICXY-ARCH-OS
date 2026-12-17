// 🖤 PICXY Installer — QML UI: one-page monochrome install form
import QtQuick

Window {
    id: root

    visible: true
    width: 760
    height: 620
    minimumWidth: 680
    minimumHeight: 540
    title: "PICXY Installer"
    color: "#0D0D0D"

    property var diskList: []
    property bool running: false
    property bool done: false

    Component.onCompleted: diskList = backend.diskChoices()

    Column {
        anchors.fill: parent
        anchors.margins: 28
        spacing: 18

        // header
        Row {
            spacing: 10
            Rectangle {
                width: 22; height: 22; radius: 11
                border.width: 2; border.color: "#FFFFFF"
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    anchors.centerIn: parent
                    text: "◉"
                    color: "#FFFFFF"
                    font.pixelSize: 11
                }
            }
            Text {
                text: "Install PICXY"
                color: "#F5F5F5"
                font.pixelSize: 22
                font.weight: Font.DemiBold
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "— erase a disk and get the full desktop"
                color: "#8A8A8A"
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Text {
            text: "⚠️  This ERASES the selected disk completely. PICXY installs with its own " +
                  "desktop, SDDM auto-login and menu bar — no commands needed afterwards."
            wrapMode: Text.WordWrap
            width: parent.width
            color: "#C9C9C9"
            font.pixelSize: 12
            background: Rectangle {
                color: "#161616"
                radius: 10
                border.width: 1
                border.color: "#2A2A2A"
            }
            topPadding: 10; bottomPadding: 10
            leftPadding: 12; rightPadding: 12
        }

        GridLayout {
            columns: 2
            columnSpacing: 18
            rowSpacing: 14
            width: parent.width

            Text { text: "Disk"; color: "#9A9A9A"; font.pixelSize: 13 }
            ComboBox {
                id: diskBox
                model: root.diskList
                Layout.fillWidth: true
                enabled: !root.running
                displayText: currentText.includes("|") ? currentText.split("|")[1] : currentText
                delegate: ItemDelegate {
                    width: diskBox.width
                    text: modelData.includes("|") ? modelData.split("|")[1] : modelData
                    highlighted: diskBox.currentIndex === index
                }
            }

            Text { text: "Username"; color: "#9A9A9A"; font.pixelSize: 13 }
            TextField {
                id: userField
                text: "user"
                Layout.fillWidth: true
                enabled: !root.running
                color: "#F5F5F5"
                background: Rectangle {
                    color: "#161616"; radius: 8
                    border.width: 1
                    border.color: parent.activeFocus ? "#FFFFFF" : "#2A2A2A"
                }
                leftPadding: 10
            }

            Text { text: "Password"; color: "#9A9A9A"; font.pixelSize: 13 }
            TextField {
                id: passField
                echoMode: TextInput.Password
                Layout.fillWidth: true
                enabled: !root.running
                color: "#F5F5F5"
                placeholderText: "required"
                placeholderTextColor: "#5A5A5A"
                background: Rectangle {
                    color: "#161616"; radius: 8
                    border.width: 1
                    border.color: parent.activeFocus ? "#FFFFFF" : "#2A2A2A"
                }
                leftPadding: 10
            }

            Text { text: "Hostname"; color: "#9A9A9A"; font.pixelSize: 13 }
            TextField {
                id: hostField
                text: "picxy"
                Layout.fillWidth: true
                enabled: !root.running
                color: "#F5F5F5"
                background: Rectangle {
                    color: "#161616"; radius: 8
                    border.width: 1
                    border.color: parent.activeFocus ? "#FFFFFF" : "#2A2A2A"
                }
                leftPadding: 10
            }
        }

        // log pane
        Rectangle {
            width: parent.width
            height: 170
            radius: 10
            color: "#080808"
            border.width: 1
            border.color: "#2A2A2A"
            clip: true

            Flickable {
                anchors.fill: parent
                anchors.margins: 8
                contentHeight: logText.height
                clip: true
                TextEdit {
                    id: logText
                    width: parent.width
                    text: "Ready. Pick a disk and press Install."
                    color: "#9AE69A"
                    font.family: "monospace"
                    font.pixelSize: 11
                    wrapMode: TextEdit.Wrap
                    readOnly: true
                }
                onContentYChanged: contentY = contentHeight - height
            }
        }

        Item { width: 1; height: 1 } // spacer

        // actions
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14

            Rectangle {
                id: installBtn
                width: 240; height: 46; radius: 23
                color: root.running ? "#1E1E1E" : "#F5F5F5"
                visible: !root.done
                Text {
                    anchors.centerIn: parent
                    text: root.running ? "⏳ Installing…" : "⬇  Install PICXY"
                    color: root.running ? "#8A8A8A" : "#0D0D0D"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: root.running ? Qt.ArrowCursor : Qt.PointingHandCursor
                    enabled: !root.running
                    onClicked: {
                        var dev = root.diskList[diskBox.currentIndex].split("|")[0]
                        root.running = true
                        logText.text = ""
                        backend.startInstall(dev, userField.text, passField.text, hostField.text)
                    }
                }
            }

            Rectangle {
                id: rebootBtn
                width: 200; height: 46; radius: 23
                color: "#F5F5F5"
                visible: root.done
                Text {
                    anchors.centerIn: parent
                    text: "↻ Reboot now"
                    color: "#0D0D0D"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: backend.rebootNow()
                }
            }

            Rectangle {
                width: 170; height: 46; radius: 23
                color: "#161616"
                border.width: 1
                border.color: "#2A2A2A"
                visible: !root.running
                Text {
                    anchors.centerIn: parent
                    text: "↺ Refresh disks"
                    color: "#C9C9C9"
                    font.pixelSize: 14
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.diskList = backend.diskChoices()
                        if (diskBox.currentIndex >= root.diskList.length)
                            diskBox.currentIndex = 0
                    }
                }
            }
        }
    }

    Connections {
        target: backend
        function onLogLine(line) {
            logText.text += line + "\n"
        }
        function onFinished(ok) {
            root.running = false
            root.done = ok
        }
    }
}
