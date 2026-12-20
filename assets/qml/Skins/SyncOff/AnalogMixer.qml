import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Layouts
import "../../Theme"

// 1980s brushed dark-steel 2-channel club mixer (pure analog strip!).
// Features: Master gain + Stereo L/R VU ladders, Phones Mix (CUE/PGM) + Phones Vol,
// per-channel GAIN, 3-band EQ (HIGH/MID/LOW with tap-to-kill), PFL CUE, Channel VU ladder,
// long-travel Channel Faders, and horizontal Crossfader.
// Zero Beat FX, zero Color FX, zero Sync, zero Quantize.
Rectangle {
    id: root

    property bool compact: false

    color: "#1e150e"
    radius: 7
    border.color: "#a87d3a"
    border.width: 1.5

    // Thick walnut wooden side cheeks (vintage Urei / Bozak / Pioneer wood mixer!)
    WoodGrain {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 1
        width: root.compact ? 6 : 8
        verticalGrain: true
        radius: 5
        baseDark: "#241309"
        baseMid: "#522f18"
        baseLight: "#704222"
    }
    WoodGrain {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 1
        width: root.compact ? 6 : 8
        verticalGrain: true
        radius: 5
        baseDark: "#241309"
        baseMid: "#522f18"
        baseLight: "#704222"
    }

    // Aged brass top sheen
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 9
        anchors.rightMargin: 9
        anchors.topMargin: 1
        height: 1
        color: "#c99645"
        opacity: 0.45
    }

    // Channel strip sub-component
    component Strip: Item {
        id: strip
        required property string group
        required property string title
        required property color accentColor

        readonly property string eqGroup: `[EqualizerRack1_${group}_Effect1]`

        Mixxx.ControlProxy { id: pflCtrl; group: strip.group; key: "pfl" }

        ColumnLayout {
            anchors.fill: parent
            spacing: root.compact ? 4 : 6

            // Engraved channel header
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 20
                radius: 2
                color: "#111114"
                border.color: strip.accentColor
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    color: strip.accentColor
                    font.family: "monospace"
                    font.bold: true
                    font.pixelSize: 10
                    font.letterSpacing: 1.2
                    text: strip.title
                }
            }

            // Rotary analog knobs: GAIN, HIGH, MID, LOW
            RotaryKnob {
                Layout.alignment: Qt.AlignHCenter
                group: strip.group
                key: "pregain"
                label: "GAIN"
                knobSize: root.compact ? 28 : 34
                compact: root.compact
                defaultValue: 0.5
            }
            RotaryKnob {
                Layout.alignment: Qt.AlignHCenter
                group: strip.eqGroup
                key: "parameter3"
                killKey: "button_parameter3"
                label: "HIGH"
                knobSize: root.compact ? 28 : 34
                compact: root.compact
                defaultValue: 0.5
            }
            RotaryKnob {
                Layout.alignment: Qt.AlignHCenter
                group: strip.eqGroup
                key: "parameter2"
                killKey: "button_parameter2"
                label: "MID"
                knobSize: root.compact ? 28 : 34
                compact: root.compact
                defaultValue: 0.5
            }
            RotaryKnob {
                Layout.alignment: Qt.AlignHCenter
                group: strip.eqGroup
                key: "parameter1"
                killKey: "button_parameter1"
                label: "LOW"
                knobSize: root.compact ? 28 : 34
                compact: root.compact
                defaultValue: 0.5
            }

            // PFL / Headphone CUE button
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: root.compact ? 24 : 28
                radius: 3
                color: pflCtrl.value > 0 ? "#472c0c" : "#1f1f24"
                border.color: pflCtrl.value > 0 ? "#ff9e2c" : "#44444d"
                border.width: pflCtrl.value > 0 ? 1.5 : 1

                Row {
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 6
                        height: 6
                        radius: 3
                        color: pflCtrl.value > 0 ? "#ff9e2c" : "#3a3a40"
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: pflCtrl.value > 0 ? "#ffcf86" : "#c7c2b6"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 9
                        font.letterSpacing: 1
                        text: "PFL"
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: pflCtrl.value = pflCtrl.value > 0 ? 0 : 1
                }
            }

            // Long-travel Channel Fader + vertical VU meter ladder
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                AnalogFader {
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: root.compact ? 38 : 46
                    group: strip.group
                    key: "volume"
                    vertical: true
                    defaultValue: 1.0
                    tickCount: 11
                    compact: root.compact
                    fineDragAway: false
                }

                AnalogVuMeter {
                    Layout.fillHeight: true
                    Layout.topMargin: 8
                    Layout.bottomMargin: 8
                    Layout.preferredWidth: root.compact ? 9 : 11
                    group: strip.group
                    segments: 12
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: root.compact ? 8 : 10
        anchors.bottomMargin: root.compact ? 8 : 10
        anchors.leftMargin: root.compact ? 11 : 14
        anchors.rightMargin: root.compact ? 11 : 14
        spacing: root.compact ? 6 : 8

        // ---- 1. MASTER & HEADPHONES MONITORING BAY ----
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.compact ? 68 : 78
            radius: 3
            color: "#121215"
            border.color: "#2c2c33"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 5
                spacing: 4

                RotaryKnob {
                    Layout.fillWidth: true
                    group: "[Master]"
                    key: "headMix"
                    label: "CUE/MIX"
                    knobSize: root.compact ? 26 : 30
                    compact: true
                    defaultValue: 0.5
                }

                RotaryKnob {
                    Layout.fillWidth: true
                    group: "[Master]"
                    key: "headGain"
                    label: "PHONES"
                    knobSize: root.compact ? 26 : 30
                    compact: true
                    defaultValue: 0.5
                }

                RotaryKnob {
                    Layout.fillWidth: true
                    group: "[Master]"
                    key: "gain"
                    label: "MASTER"
                    knobSize: root.compact ? 26 : 30
                    compact: true
                    defaultValue: 0.5
                }

                // Stereo Master L/R VU ladders
                Row {
                    Layout.fillHeight: true
                    Layout.topMargin: 4
                    Layout.bottomMargin: 4
                    spacing: 3

                    AnalogVuMeter {
                        height: parent.height
                        width: 8
                        group: "[Main]"
                        vuKey: "vu_meter_left"
                        peakKey: "peak_indicator_left"
                        segments: 10
                    }
                    AnalogVuMeter {
                        height: parent.height
                        width: 8
                        group: "[Main]"
                        vuKey: "vu_meter_right"
                        peakKey: "peak_indicator_right"
                        segments: 10
                    }
                }
            }
        }

        // ---- 2. CH 1 / CH 2 ANALOG STRIPS ----
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: root.compact ? 8 : 12

            Strip {
                Layout.fillWidth: true
                Layout.fillHeight: true
                group: "[Channel1]"
                title: "CH 1"
                accentColor: "#c88635"
            }

            // Engraved center divider seam
            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: "#2b2b32"
            }

            Strip {
                Layout.fillWidth: true
                Layout.fillHeight: true
                group: "[Channel2]"
                title: "CH 2"
                accentColor: "#c45b3e"
            }
        }

        // ---- 3. CROSSFADER BAY ----
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.compact ? 48 : 54
            radius: 3
            color: "#111114"
            border.color: "#2c2c33"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    color: "#c88635"
                    font.family: "monospace"
                    font.bold: true
                    font.pixelSize: 11
                    text: "A"
                }

                AnalogFader {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.compact ? 30 : 34
                    group: "[Master]"
                    key: "crossfader"
                    vertical: false
                    defaultValue: 0.5
                    tickCount: 9
                    compact: root.compact
                    fineDragAway: false
                }

                Text {
                    color: "#c45b3e"
                    font.family: "monospace"
                    font.bold: true
                    font.pixelSize: 11
                    text: "B"
                }
            }
        }
    }
}
