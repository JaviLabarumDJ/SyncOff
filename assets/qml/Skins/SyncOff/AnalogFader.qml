import Mixxx 1.0 as Mixxx
import QtQuick 2.12

// Long-travel brushed-aluminum fader (vertical for channel/pitch, horizontal for crossfader).
// Supports smooth precision drag (even when sliding outside the track), double-tap reset,
// and classic silkscreened calibration ticks.
Item {
    id: root

    required property string group
    required property string key
    property bool vertical: true
    property bool inverted: false
    property double defaultValue: 0.5
    property bool showCenterLed: false
    property color centerLedColor: "#2ce67a"
    property int tickCount: 9
    property bool compact: false
    property real valueOverride: -1 // optional read helper
    property bool fineDragAway: true // move finger sideways for extra precision on pitch!

    readonly property real normRaw: Math.max(0.0, Math.min(1.0, ctrl.parameter))
    readonly property real norm: inverted ? (1.0 - normRaw) : normRaw
    readonly property bool atCenter: Math.abs(normRaw - 0.5) < 0.008

    implicitWidth: vertical ? (compact ? 38 : 48) : 160
    implicitHeight: vertical ? 150 : (compact ? 32 : 38)

    Mixxx.ControlProxy {
        id: ctrl
        group: root.group
        key: root.key
        updateInterval: 16
    }

    // Track geometry
    readonly property real capW: vertical ? (compact ? 30 : 38) : 20
    readonly property real capH: vertical ? 22 : (compact ? 26 : 30)
    readonly property real travel: vertical
        ? Math.max(10, height - capH - 8)
        : Math.max(10, width - capW - 8)

    // Silkscreened scale ticks
    Repeater {
        model: root.tickCount
        Item {
            required property int index
            readonly property real frac: root.tickCount > 1 ? index / (root.tickCount - 1) : 0.5
            readonly property bool isCenter: Math.abs(frac - 0.5) < 0.01
            readonly property bool isMajor: isCenter || index === 0 || index === root.tickCount - 1 || (index % 2 === 0)

            x: root.vertical ? 0 : (4 + root.capW / 2 + frac * root.travel - width / 2)
            y: root.vertical ? (4 + root.capH / 2 + frac * root.travel - height / 2) : 0
            width: root.vertical ? root.width : 1
            height: root.vertical ? 1 : root.height

            Rectangle {
                visible: root.vertical
                anchors.left: parent.left
                anchors.leftMargin: isMajor ? 2 : 5
                anchors.verticalCenter: parent.verticalCenter
                width: isMajor ? 6 : 4
                height: isCenter ? 2 : 1
                color: isCenter && root.showCenterLed && root.atCenter ? root.centerLedColor : (isMajor ? "#b9b3a6" : "#5c5850")
            }
            Rectangle {
                visible: root.vertical
                anchors.right: parent.right
                anchors.rightMargin: isMajor ? 2 : 5
                anchors.verticalCenter: parent.verticalCenter
                width: isMajor ? 6 : 4
                height: isCenter ? 2 : 1
                color: isCenter && root.showCenterLed && root.atCenter ? root.centerLedColor : (isMajor ? "#b9b3a6" : "#5c5850")
            }
            Rectangle {
                visible: !root.vertical
                anchors.top: parent.top
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                width: isCenter ? 2 : 1
                height: isMajor ? 5 : 3
                color: isCenter ? "#b9b3a6" : "#5c5850"
            }
            Rectangle {
                visible: !root.vertical
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                width: isCenter ? 2 : 1
                height: isMajor ? 5 : 3
                color: isCenter ? "#b9b3a6" : "#5c5850"
            }
        }
    }

    // Recessed metal slot
    Rectangle {
        anchors.centerIn: parent
        width: root.vertical ? 4 : (root.width - 14)
        height: root.vertical ? (root.height - 14) : 4
        radius: 2
        color: "#060608"
        border.color: "#2b2b30"
        border.width: 1
    }

    // Sculpted brushed-silver fader cap
    Rectangle {
        id: cap
        width: root.capW
        height: root.capH
        radius: 2
        x: root.vertical
            ? Math.round((root.width - width) / 2)
            : Math.round(4 + root.norm * root.travel)
        y: root.vertical
            ? Math.round(4 + (1.0 - root.norm) * root.travel)
            : Math.round((root.height - height) / 2)

        gradient: Gradient {
            orientation: root.vertical ? Gradient.Vertical : Gradient.Horizontal
            GradientStop { position: 0.0; color: "#4d4c49" }
            GradientStop { position: 0.44; color: "#32312e" }
            GradientStop { position: 0.56; color: "#262523" }
            GradientStop { position: 1.0; color: "#19191b" }
        }
        border.color: faderMouse.pressed ? "#ff9e2c" : "#6c6a64"
        border.width: 1

        // Engraved center reference stripe
        Rectangle {
            anchors.centerIn: parent
            width: root.vertical ? (parent.width - 6) : 2
            height: root.vertical ? 2 : (parent.height - 6)
            color: (root.showCenterLed && root.atCenter) ? root.centerLedColor : "#f2ece1"
        }
    }

    MouseArea {
        id: faderMouse
        anchors.fill: parent
        anchors.margins: -6
        preventStealing: true

        property real startAxis: 0
        property real startCross: 0
        property real startParam: 0

        onPressed: mouse => {
            startAxis = root.vertical ? mouse.y : mouse.x;
            startCross = root.vertical ? mouse.x : mouse.y;
            startParam = ctrl.parameter;
        }
        onPositionChanged: mouse => {
            if (!pressed) return;
            const curAxis = root.vertical ? mouse.y : mouse.x;
            const curCross = root.vertical ? mouse.x : mouse.y;
            const deltaAxis = root.vertical ? (startAxis - curAxis) : (curAxis - startAxis);
            const crossDist = Math.abs(curCross - startCross);
            // Sliding finger perpendicular to a pitch fader engages ultra-fine analog vernier resolution!
            const precisionScale = (root.fineDragAway && crossDist > 48)
                ? (crossDist > 110 ? 0.15 : 0.35)
                : 1.0;
            const dir = root.inverted ? -1.0 : 1.0;
            const next = Math.max(0.0, Math.min(1.0, startParam + dir * (deltaAxis / root.travel) * precisionScale));
            ctrl.parameter = next;
        }
        onDoubleClicked: {
            ctrl.parameter = root.defaultValue;
        }
    }
}
