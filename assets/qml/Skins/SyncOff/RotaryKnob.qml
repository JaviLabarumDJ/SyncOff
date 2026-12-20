import Mixxx 1.0 as Mixxx
import QtQuick 2.12

// 1980s brushed anodized rotary potentiometer with radial tick ring,
// smooth vertical precision drag, double-tap detent reset, and optional EQ kill.
Item {
    id: root

    required property string group
    required property string key
    property string label: ""
    property string killKey: ""
    property color indicatorColor: "#f2ece1"
    property color ledColor: "#ff9e2c"
    property double defaultValue: 0.5
    property int knobSize: 40
    property bool compact: false

    readonly property bool killed: killLoader.item ? killLoader.item.value > 0 : false
    readonly property real norm: Math.max(0.0, Math.min(1.0, ctrl.parameter))
    readonly property real angleDeg: -135.0 + norm * 270.0

    implicitWidth: Math.max(knobSize + 18, labelText.implicitWidth + 10)
    implicitHeight: knobSize + (label.length > 0 ? (compact ? 14 : 18) : 4)

    Mixxx.ControlProxy {
        id: ctrl
        group: root.group
        key: root.key
        updateInterval: 16
    }

    Loader {
        id: killLoader
        active: root.killKey.length > 0
        sourceComponent: Mixxx.ControlProxy {
            group: root.group
            key: root.killKey
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: root.compact ? 1 : 2

        Item {
            id: dial
            width: root.knobSize + 14
            height: root.knobSize + 8
            anchors.horizontalCenter: parent.horizontalCenter

            // 11 radial silkscreen calibration ticks (-135° to +135°)
            Repeater {
                model: 11
                Item {
                    required property int index
                    anchors.centerIn: parent
                    width: dial.height
                    height: dial.height
                    rotation: -135 + index * 27

                    Rectangle {
                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: (index === 5) ? 2 : 1
                        height: (index === 5 || index === 0 || index === 10) ? 5 : 3
                        color: (index === 5) ? "#d9d2c5" : "#5e5a52"
                        opacity: root.killed ? 0.35 : 0.9
                    }
                }
            }

            // Cast shadow
            Rectangle {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 2
                width: root.knobSize
                height: root.knobSize
                radius: width / 2
                color: "#060608"
                opacity: 0.75
            }

            // Machined knurled bakelite cap
            Rectangle {
                id: cap
                anchors.centerIn: parent
                width: root.knobSize
                height: root.knobSize
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#343438" }
                    GradientStop { position: 0.5; color: "#1e1e22" }
                    GradientStop { position: 1.0; color: "#131316" }
                }
                border.color: dragArea.pressed ? "#ff9e2c" : "#4b4b52"
                border.width: 1.5

                // Inner brushed top disc
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    height: width
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#2b2b30" }
                        GradientStop { position: 1.0; color: "#17171a" }
                    }
                    border.color: "#0e0e10"
                    border.width: 1
                }

                // Rotating pointer line
                Item {
                    anchors.fill: parent
                    rotation: root.angleDeg

                    Rectangle {
                        width: Math.max(2, Math.round(root.knobSize * 0.065))
                        height: Math.round(root.knobSize * 0.36)
                        radius: 1
                        anchors.top: parent.top
                        anchors.topMargin: 3
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: root.killed ? "#55504a" : root.indicatorColor
                    }
                }
            }

            // Subtle amber kill LED dot (for EQ bands)
            Rectangle {
                visible: root.killKey.length > 0 && root.killed
                width: 5
                height: 5
                radius: 2.5
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.rightMargin: 2
                color: root.ledColor
                border.color: "#6b3b00"
                border.width: 0.5
            }

            MouseArea {
                id: dragArea
                anchors.fill: parent
                anchors.margins: -5
                preventStealing: true
                property real startY: 0
                property real startParam: 0

                onPressed: mouse => {
                    startY = mouse.y;
                    startParam = ctrl.parameter;
                }
                onPositionChanged: mouse => {
                    if (!pressed) return;
                    const dy = startY - mouse.y;
                    const sweep = 175.0;
                    const next = Math.max(0.0, Math.min(1.0, startParam + dy / sweep));
                    ctrl.parameter = next;
                }
                onDoubleClicked: {
                    ctrl.parameter = root.defaultValue;
                }
            }
        }

        Text {
            id: labelText
            visible: root.label.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.killed ? "#ff9e2c" : "#c7c2b6"
            font.family: "monospace"
            font.bold: true
            font.pixelSize: root.compact ? 8 : 9
            font.letterSpacing: 1
            text: root.killed ? `${root.label} ×` : root.label

            MouseArea {
                enabled: root.killKey.length > 0
                anchors.fill: parent
                anchors.margins: -4
                onClicked: {
                    if (killLoader.item) {
                        killLoader.item.value = killLoader.item.value > 0 ? 0 : 1;
                    }
                }
            }
        }
    }
}
