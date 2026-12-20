import Mixxx 1.0 as Mixxx
import QtQuick 2.12

// Classic 1980s segmented vertical LED ladder VU meter
// Warm green → incandescent amber → crimson overload peak bar.
Rectangle {
    id: root

    required property string group
    property string vuKey: "vu_meter"
    property string peakKey: "peak_indicator"
    property int segments: 12

    implicitWidth: 10
    implicitHeight: 96
    radius: 2
    color: "#09090b"
    border.color: "#2b2b30"
    border.width: 1

    Mixxx.ControlProxy {
        id: vuCtrl
        group: root.group
        key: root.vuKey
        updateInterval: 33
    }

    Mixxx.ControlProxy {
        id: peakCtrl
        group: root.group
        key: root.peakKey
        updateInterval: 33
    }

    readonly property real level: Math.max(0.0, Math.min(1.0, vuCtrl.parameter))

    Column {
        anchors.fill: parent
        anchors.margins: 2
        spacing: 2

        Repeater {
            model: root.segments

            Rectangle {
                required property int index
                // Top segment is index 0 (loudest), bottom is segments - 1
                readonly property real threshold: (root.segments - 1 - index) / root.segments
                readonly property bool isPeakZone: index <= 1
                readonly property bool isAmberZone: index > 1 && index <= 4
                readonly property bool lit: (index === 0 && peakCtrl.value > 0) || (root.level > threshold + 0.02)

                width: parent.width
                height: Math.max(2, (parent.height - (root.segments - 1) * 2) / root.segments)
                radius: 1
                color: {
                    if (isPeakZone) return lit ? "#ff3b2f" : "#2b1211";
                    if (isAmberZone) return lit ? "#ff9e2c" : "#2b1e0e";
                    return lit ? "#2ce67a" : "#0e2217";
                }
            }
        }
    }
}
