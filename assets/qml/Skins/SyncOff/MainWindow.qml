import "../.." as Skin
import "../../Theme"
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Controls
import QtQuick.Layouts

// SyncOff — Single 1980s Old-School Analog DJ Booth Skin.
// Two SL-1200 inspired vinyl turntables + brushed-aluminum 2-channel club mixer.
// Zero waveforms, zero BPM, zero Key, zero Sync, zero AutoDJ, zero FX/Pads/Loops/Stems.
// Preserves 100% of real Mixxx audio drivers (Oboe/USB UAC1-2/Splitter), MIDI/BLE/HID
// controllers, MIDI learn, DVS/timecode, library crates, USB drives, and recording.
Item {
    id: root

    required property ApplicationWindow applicationWindow
    property var menuBar: null

    readonly property int numDecks: 4
    readonly property int numSamplers: 0
    readonly property int numPreviewDecks: 1

    readonly property bool portrait: height > width
    readonly property bool compact: height < 620 || width < 1000
    // On narrow portrait phones show one panel at a time (Deck 1 / Mixer / Deck 2)
    property int phoneTab: 0

    property string crateTargetDeck: "[Channel1]"
    property bool crateOpen: false

    readonly property var skinTheme: ({
            "accentColor": "#e09536",
            "backgroundColor": "#17100b",
            "sunkenBackgroundColor": "#110b07",
            "darkGray": "#120c08",
            "darkGray2": "#211710",
            "darkGray3": "#2f2116",
            "darkGray4": "#1b130d",
            "textColor": "#f0e3cb",
            "panelSplitterBackground": "#0f0906",
            "libraryScrollHandle": "#6e4e30",
            "libraryScrollHandleHovered": "#946b42",
            "libraryScrollHandlePressed": "#e89c3c",
            "libraryScrollTrack": "#140d09",
            "libraryActionBackground": "#2b1e14",
            "libraryActionDisabledBackground": "#1b130d",
            "libraryActionText": "#f2e5cd",
            "libraryActionDisabledText": "#7a664f",
            "libraryDeck1Background": "#7d4f1d",
            "libraryDeck1Pressed": "#c98532",
            "libraryDeck2Background": "#7d3520",
            "libraryDeck2Pressed": "#c45c3c",
            "libraryConfirmBackground": "#b57628",
            "libraryKeyMatchColor": "#f0e3cb",
            "libraryKeyMatchBackground": "transparent"
        })

    function openQuickLoad(group) {
        crateTargetDeck = (group && group.length > 0) ? group : "[Channel1]";
        crateOpen = true;
        cratePopup.open();
    }

    Mixxx.ControlProxy { id: headSplitCtrl; group: "[Master]"; key: "headSplit" }
    Mixxx.ControlProxy { id: d1PlayCtrl; group: "[Channel1]"; key: "play" }
    Mixxx.ControlProxy { id: d2PlayCtrl; group: "[Channel2]"; key: "play" }

    // Full walnut wood console desk surface wrapping the entire booth
    WoodGrain {
        anchors.fill: parent
        verticalGrain: false
        baseDark: "#241309"
        baseMid: "#432512"
        baseLight: "#5c341a"
        showHighlightEdge: true
        highlightEdgeColor: "#9c6b3a"
    }

    // Recessed brass cabinet bevel framing the booth desk
    Rectangle {
        anchors.fill: parent
        anchors.margins: 3
        color: "transparent"
        radius: 4
        border.color: "#8a6630"
        border.width: 1
        opacity: 0.55
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.compact ? 7 : 11
        spacing: root.compact ? 6 : 9

        // ---- 1. VINTAGE WALNUT & BRASS CONSOLE HEADER BAR ----
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.compact ? 38 : 44
            radius: 4
            color: "#1b130d"
            border.color: "#8c6731"
            border.width: 1.5

            // Subtle aged brass bottom trim highlight
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 2
                height: 1
                color: "#c89646"
                opacity: 0.35
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8
                spacing: 8

                // Engraved brass brand plaque
                Rectangle {
                    Layout.preferredHeight: root.compact ? 25 : 29
                    Layout.preferredWidth: brandRow.implicitWidth + 20
                    radius: 3
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#2b1d12" }
                        GradientStop { position: 1.0; color: "#150e09" }
                    }
                    border.color: "#c99645"
                    border.width: 1.2

                    Row {
                        id: brandRow
                        anchors.centerIn: parent
                        spacing: 6

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 6
                            height: 6
                            radius: 3
                            color: (d1PlayCtrl.value > 0 || d2PlayCtrl.value > 0) ? "#ffad3d" : "#4fd178"
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            color: "#f5e6ca"
                            font.family: "monospace"
                            font.bold: true
                            font.pixelSize: root.compact ? 11 : 12
                            font.letterSpacing: 2.2
                            text: "SYNCOFF"
                        }
                    }
                }

                Text {
                    visible: root.width >= 900
                    color: "#a89070"
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.letterSpacing: 1.4
                    text: qsTr("ANALOG WOOD BOOTH · NO SYNC · VINYL ONLY")
                }

                Item { Layout.fillWidth: true }

                // Narrow portrait tab switcher (hidden on tablet/landscape)
                RowLayout {
                    visible: root.portrait
                    spacing: 4

                    Repeater {
                        model: ["A", "MIX", "B"]
                        Rectangle {
                            required property int index
                            required property string modelData
                            Layout.preferredWidth: 42
                            Layout.preferredHeight: 26
                            radius: 3
                            color: root.phoneTab === index ? "#422a12" : "#261a11"
                            border.color: root.phoneTab === index ? "#e09536" : "#5e432a"
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                color: root.phoneTab === index ? "#ffcf86" : "#c8b496"
                                font.family: "monospace"
                                font.bold: true
                                font.pixelSize: 10
                                text: modelData
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.phoneTab = index
                            }
                        }
                    }
                }

                // Vinyl Crates / Library button
                Rectangle {
                    Layout.preferredHeight: root.compact ? 26 : 30
                    Layout.preferredWidth: root.portrait ? 64 : 88
                    radius: 3
                    color: cratePopup.opened ? "#472e13" : (crateMouse.pressed ? "#382515" : "#2b1e14")
                    border.color: cratePopup.opened ? "#e89c3c" : "#805e32"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        color: cratePopup.opened ? "#ffd38f" : "#f2e5cd"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 10
                        font.letterSpacing: 1
                        text: qsTr("CRATES")
                    }
                    MouseArea {
                        id: crateMouse
                        anchors.fill: parent
                        onClicked: {
                            if (cratePopup.opened) cratePopup.close();
                            else root.openQuickLoad("[Channel1]");
                        }
                    }
                }

                // DJ Splitter cable (L=CUE / R=MASTER mono)
                Rectangle {
                    Layout.preferredHeight: root.compact ? 26 : 30
                    Layout.preferredWidth: 56
                    radius: 3
                    color: headSplitCtrl.value > 0 ? "#4d2f0e" : "#2b1e14"
                    border.color: headSplitCtrl.value > 0 ? "#e89c3c" : "#664a2b"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        color: headSplitCtrl.value > 0 ? "#ffd38f" : "#c9b597"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 10
                        font.letterSpacing: 0.8
                        text: "SPLIT"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: headSplitCtrl.value = headSplitCtrl.value > 0 ? 0 : 1
                    }
                }

                // Real mix recorder (vintage reel-to-reel / cassette)
                Skin.MobileRecordButton {
                    Layout.preferredHeight: root.compact ? 26 : 30
                    fontPixelSize: 10
                    idleColor: "#2b1e14"
                    idleBorderColor: "#664a2b"
                }

                // Real Mixxx Settings (Audio/Oboe/USB, DJ Controllers/MIDI/Learn, Library, DVS)
                Rectangle {
                    Layout.preferredHeight: root.compact ? 26 : 30
                    Layout.preferredWidth: root.compact ? 30 : 34
                    radius: 3
                    color: settingsPopup.opened ? "#472e13" : "#2b1e14"
                    border.color: settingsPopup.opened ? "#e89c3c" : "#805e32"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        color: "#f2e5cd"
                        font.pixelSize: 13
                        text: "⚙"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: settingsPopup.open()
                    }
                }
            }
        }

        // ---- 2. THE 1980s BOOTH: DECK 1 | ANALOG MIXER | DECK 2 ----
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: root.compact ? 6 : 10

            TurntableDeck {
                id: deck1
                visible: !root.portrait || root.phoneTab === 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                group: "[Channel1]"
                deckLabel: "DECK 1"
                labelColor: "#c88635"
                pitchOnLeft: false
                compact: root.compact
                onLoadRequested: grp => root.openQuickLoad(grp)
            }

            AnalogMixer {
                id: mixer
                visible: !root.portrait || root.phoneTab === 1
                Layout.fillHeight: true
                Layout.preferredWidth: root.portrait ? root.width - 16 : (root.compact ? 226 : 264)
                Layout.fillWidth: root.portrait
                compact: root.compact
            }

            TurntableDeck {
                id: deck2
                visible: !root.portrait || root.phoneTab === 2
                Layout.fillWidth: true
                Layout.fillHeight: true
                group: "[Channel2]"
                deckLabel: "DECK 2"
                labelColor: "#c45b3e"
                pitchOnLeft: true
                compact: root.compact
                onLoadRequested: grp => root.openQuickLoad(grp)
            }
        }
    }

    // ---- 3. FULL-SCREEN MAHOGANY VINYL CRATES OVERLAY ----
    Popup {
        id: cratePopup
        modal: true
        dim: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        x: root.compact ? 6 : 16
        y: root.compact ? 6 : 16
        width: root.width - x * 2
        height: root.height - y * 2
        padding: 10

        onClosed: root.crateOpen = false

        background: WoodGrain {
            radius: 7
            verticalGrain: false
            baseDark: "#241309"
            baseMid: "#472814"
            baseLight: "#61391d"
            border.color: "#b08238"
            border.width: 2
        }

        contentItem: Rectangle {
            color: "#160f0a"
            radius: 4
            border.color: "#8f6a32"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // Crate header bar
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    color: "#22170f"
                    radius: 4

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 1
                        color: "#7a582b"
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 8
                        spacing: 10

                        Text {
                            color: "#ffd18c"
                            font.family: "monospace"
                            font.bold: true
                            font.pixelSize: 12
                            font.letterSpacing: 1.5
                            text: Qt.locale().name.startsWith("es") ? "CAJONES DE VINILOS" : "VINYL CRATES"
                        }

                        Text {
                            color: "#a89070"
                            font.family: "monospace"
                            font.pixelSize: 10
                            text: Qt.locale().name.startsWith("es") ? "• MÚSICA LOCAL Y USB" : "• LOCAL MUSIC & USB DRIVES"
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 28
                            radius: 3
                            color: "#2f2014"
                            border.color: "#a87d3a"
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                color: "#f2e5cd"
                                font.family: "monospace"
                                font.bold: true
                                font.pixelSize: 10
                                text: Qt.locale().name.startsWith("es") ? "CERRAR ×" : "CLOSE ×"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: cratePopup.close()
                            }
                        }
                    }
                }

                // Lazy-loaded real Mixxx Library (BPM/Key/AutoDJ/Stems/Streaming stripped)
                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    active: cratePopup.opened || root.crateOpen
                    sourceComponent: Skin.Library {
                        acceptsController: !settingsPopup.opened
                        compactDock: false
                    }
                }
            }
        }
    }

    // ---- 4. FULL REAL MIXXX SETTINGS (Walnut & Brass Cabinet) ----
    Skin.Settings {
        id: settingsPopup
        title: Qt.locale().name.startsWith("es") ? "⚙ SyncOff — Hardware y Ajustes" : "⚙ SyncOff — Hardware & Settings"
        headerColor: "#24180f"
        backgroundColor: "#17100b"
        height: root.applicationWindow.isMobile ? parent.height : Math.min(840, parent.height)
        width: root.applicationWindow.isMobile ? parent.width : Math.min(1400, parent.width)
        x: root.applicationWindow.isMobile ? 0 : Math.round((parent.width - width) / 2)
        y: root.applicationWindow.isMobile ? 0 : Math.round((parent.height - height) / 2)
        modal: true

        Overlay.modal: Rectangle {
            color: "#c0080502"
        }
    }

    // ---- 5. STANDARD MIXXX CONTROLLER BROWSE/LOAD HOOKS (so hardware encoders work!) ----
    property bool mobileControlsCreated: false
    Mixxx.ControlProxy {
        group: "[Skin]"
        key: "show_maximized_library"
        onValueChanged: value => {
            if (value > 0 && !cratePopup.opened) cratePopup.open();
            else if (value <= 0 && cratePopup.opened) cratePopup.close();
        }
    }
    Mixxx.SkinControlCreator {
        group: "[Skin]"
        key: "mobile_library_toggle"
        Component.onCompleted: root.mobileControlsCreated = true
    }
    Mixxx.ControlProxy {
        group: "[Skin]"
        key: root.mobileControlsCreated ? "mobile_library_toggle" : ""
        onValueChanged: value => {
            if (value <= 0) return;
            if (cratePopup.opened) cratePopup.close();
            else cratePopup.open();
        }
    }
}
