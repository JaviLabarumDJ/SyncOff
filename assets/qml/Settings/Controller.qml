import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Dialogs
import Qt.labs.qmlmodels
import Qt5Compat.GraphicalEffects
import Mixxx 1.0 as Mixxx
import ".." as Skin
import "../Theme"

Category {
    id: root

    property bool dirty: false
    property var editedControllers: new Set()
    property var manager: Mixxx.ControllerManager
    property bool processing: false
    property var selectedController: null
    property bool isRescanning: false
    property bool showGuide: true
    // MIDI controllers carry no product information, so they are never
    // "known" devices. Show every device with a mapping as a card and only
    // list the remaining ones as unmapped.
    readonly property var activeDevices: Array.from(manager.knownDevices).concat(
        Array.from(manager.unknownDevices).filter(device => !!device.mapping))
    // Many controllers have several USB interfaces, e.g. the DDJ-FLX4 shows
    // up as "DDJ-FLX4" (MIDI) and "DDJ-FLX4 USB_5" (HID). Once one of them
    // works with a mapping, the others are not listed as unmapped devices.
    readonly property var unmappedDevices: Array.from(manager.unknownDevices).filter(device => !device.mapping && !root.activeDevices.some(active => active !== device && active.name.length > 0 && device.name.startsWith(active.name)))
    signal requestNavigateToAudio()

    function load() {
        for (let controller of root.editedControllers) {
            controller.clear();
        }
        root.editedControllers.clear();
        root.dirty = false;
        errorMessage.text = "";
    }
    function save() {
        for (let controller of root.editedControllers) {
            controller.save(Mixxx.Config);
        }
        root.selectedController = null;
        root.load();
    }

    Timer {
        id: rescanFeedbackTimer
        interval: 1000
        repeat: false
        onTriggered: {
            root.isRescanning = false;
        }
    }

    label: qsTr("Controllers")

    Component.onCompleted: {
        load();
    }

    ScrollView {
        id: scrollView

        anchors.bottom: controllerAction.top
        anchors.bottomMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        clip: true
        contentWidth: availableWidth

        ColumnLayout {
            spacing: 16
            width: scrollView.availableWidth

            // ================= TOP ACTION & STATUS BAR =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: topBarCol.implicitHeight + 20
                color: "#1c202a"
                radius: 12
                border.color: "#2a364f"
                border.width: 1
                visible: root.selectedController == null

                ColumnLayout {
                    id: topBarCol
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            width: 38
                            height: 38
                            radius: 19
                            color: "#5c3612"
                            border.color: "#b87424"
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "USB"
                                font.bold: true
                                font.pixelSize: 11
                                font.letterSpacing: 1
                                color: "#f0c27a"
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: qsTr("DJ controllers & USB / MIDI devices")
                                font.pixelSize: 16
                                font.bold: true
                                color: "#f5e9d3"
                            }
                            Text {
                                text: root.activeDevices.length > 0
                                      ? qsTr("✓ %1 controller(s) with a mapping").arg(root.activeDevices.length)
                                        + (root.unmappedDevices.length > 0 ? qsTr(" · %1 without a mapping").arg(root.unmappedDevices.length) : "")
                                      : (root.unmappedDevices.length > 0
                                         ? qsTr("%1 device(s) detected without a mapping").arg(root.unmappedDevices.length)
                                         : qsTr("No USB controller is currently detected"))
                                font.pixelSize: 12
                                color: root.activeDevices.length > 0 ? "#4caf50" : (root.unmappedDevices.length > 0 ? "#ffb74d" : "#a38d70")
                            }
                        }

                        // Rescan Button
                        Rectangle {
                            Layout.preferredWidth: 230
                            Layout.preferredHeight: 38
                            radius: 8
                            color: rescanMouse.pressed ? "#8f541a" : (rescanMouse.containsMouse ? "#b87424" : "#5c3612")
                            border.color: "#f0c27a"
                            border.width: 1

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 8

                                Item {
                                    width: 16
                                    height: 16
                                    Layout.alignment: Qt.AlignVCenter

                                    Canvas {
                                        id: refreshCanvas
                                        anchors.fill: parent
                                        onPaint: {
                                            var ctx = getContext("2d");
                                            ctx.reset();
                                            ctx.strokeStyle = "#f5e9d3";
                                            ctx.lineWidth = 2.2;
                                            ctx.lineCap = "round";
                                            ctx.beginPath();
                                            ctx.arc(8, 8, 5.5, -0.2 * Math.PI, 1.4 * Math.PI, false);
                                            ctx.stroke();
                                            // Arrowhead
                                            ctx.fillStyle = "#f5e9d3";
                                            ctx.beginPath();
                                            ctx.moveTo(11, 2);
                                            ctx.lineTo(15, 5);
                                            ctx.lineTo(11, 8);
                                            ctx.closePath();
                                            ctx.fill();
                                        }
                                        Component.onCompleted: requestPaint()
                                    }

                                    RotationAnimation on rotation {
                                        running: root.isRescanning
                                        from: 0
                                        to: 360
                                        duration: 800
                                        loops: Animation.Infinite
                                    }
                                }

                                Text {
                                    text: root.isRescanning ? qsTr("Searching...") : qsTr("Scan for USB devices")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#f5e9d3"
                                }
                            }

                            MouseArea {
                                id: rescanMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.isRescanning = true;
                                    root.manager.rescan();
                                    rescanFeedbackTimer.restart();
                                }
                            }
                        }
                    }
                }
            }

            // [AI-GENERATED DISCLAIMER START: Autonomously generated by an AI agent]
            // Bluetooth MIDI (BLE MIDI) discovery & pairing card
            Rectangle {
                id: bleMidiCard
                property bool scanning: false
                property var devices: []
                property string statusMsg: ""

                Layout.fillWidth: true
                Layout.preferredHeight: bleCol.implicitHeight + 20
                color: "#22170f"
                border.color: bleMidiCard.scanning ? "#e09a40" : "#543b24"
                border.width: 1
                radius: 12
                visible: root.selectedController == null

                Timer {
                    id: blePollTimer
                    interval: 1000
                    repeat: true
                    running: bleMidiCard.scanning
                    onTriggered: {
                        bleMidiCard.devices = Mixxx.MobileControllers.bleMidiDevices();
                        bleMidiCard.scanning = Mixxx.MobileControllers.isBleMidiScanning();
                        if (!bleMidiCard.scanning && bleMidiCard.devices.length === 0) {
                            bleMidiCard.statusMsg = qsTr("No BLE MIDI devices found nearby.");
                        }
                    }
                }

                ColumnLayout {
                    id: bleCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    GridLayout {
                        Layout.fillWidth: true
                        columns: root.width < 520 ? 1 : 2
                        columnSpacing: 10
                        rowSpacing: 6

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: qsTr("Bluetooth MIDI (BLE MIDI)")
                                color: "#e09a40"
                                font.bold: true
                                font.pixelSize: 13
                                wrapMode: Text.WordWrap
                            }
                            Text {
                                Layout.fillWidth: true
                                text: bleMidiCard.scanning
                                      ? qsTr("Scanning for Bluetooth MIDI controllers...")
                                      : (bleMidiCard.statusMsg.length > 0
                                         ? bleMidiCard.statusMsg
                                         : qsTr("Connect wireless BLE MIDI pads and compact DJ controllers"))
                                color: "#ad9778"
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                            }
                        }

                        Skin.Button {
                            Layout.preferredHeight: 36
                            Layout.preferredWidth: root.width < 520 ? -1 : 190
                            Layout.fillWidth: root.width < 520
                            activeColor: "#e09a40"
                            backgroundColor: bleMidiCard.scanning ? "#123b57" : "#1a293a"
                            normalColor: "#bae6fd"
                            font.bold: true
                            text: bleMidiCard.scanning ? qsTr("Stop BLE scan") : qsTr("Scan Bluetooth MIDI")
                            onClicked: {
                                if (bleMidiCard.scanning) {
                                    Mixxx.MobileControllers.stopBleMidiScan();
                                    bleMidiCard.scanning = false;
                                } else {
                                    bleMidiCard.statusMsg = "";
                                    bleMidiCard.devices = [];
                                    if (Mixxx.MobileControllers.startBleMidiScan()) {
                                        bleMidiCard.scanning = true;
                                    } else {
                                        bleMidiCard.statusMsg = qsTr("Enable Bluetooth and grant permission to scan.");
                                    }
                                }
                            }
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        visible: bleMidiCard.devices.length > 0

                        Repeater {
                            model: bleMidiCard.devices

                            Skin.Button {
                                required property var modelData
                                height: 34
                                width: Math.min(260, implicitWidth + 16)
                                activeColor: "#5ec472"
                                backgroundColor: "#143528"
                                normalColor: "#a7f3d0"
                                font.bold: true
                                text: qsTr("Connect: %1").arg(modelData.name)
                                onClicked: {
                                    bleMidiCard.scanning = false;
                                    if (Mixxx.MobileControllers.connectBleMidiDevice(modelData.address)) {
                                        bleMidiCard.statusMsg = qsTr("Connecting to %1…").arg(modelData.name);
                                        root.manager.rescan();
                                    }
                                }
                            }
                        }
                    }
                }
            }
            // [AI-GENERATED DISCLAIMER END: Autonomously generated by an AI agent]

            // Learn controller: a mapping made by pressing each control
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                border.color: learnMouse.containsMouse ? "#e89c3c" : "#543b24"
                border.width: 1
                color: learnMouse.pressed ? "#3a2715" : "#22170f"
                radius: 12
                visible: root.selectedController == null

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    Text {
                        color: "#e89c3c"
                        font.bold: true
                        font.pixelSize: 14
                        text: qsTr("🎛 Learn controller")
                    }
                    Text {
                        Layout.fillWidth: true
                        color: "#ad9778"
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        text: qsTr("Make your own mapping by pressing each control (players like CDJs, controllers without a mapping)")
                    }
                }
                MouseArea {
                    id: learnMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: learnPopup.open()
                }
            }

            // ================= GUÍA PASO A PASO DE CONEXIÓN =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: guideContent.implicitHeight + 24
                color: "#21160e"
                radius: 12
                border.color: "#543b24"
                border.width: 1
                visible: root.selectedController == null

                ColumnLayout {
                    id: guideContent
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    // Header row with toggle
                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("💡 How do I connect my DJ controller to Android properly?")
                            font.pixelSize: 14
                            font.bold: true
                            color: "#dfc08d"
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            width: 80
                            height: 24
                            radius: 12
                            color: guideToggleArea.containsMouse ? "#2f2116" : "#1c252d"
                            border.color: "#37474f"
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: root.showGuide ? qsTr("Hide") : qsTr("Show guide")
                                font.pixelSize: 11
                                color: "#c4b092"
                            }

                            MouseArea {
                                id: guideToggleArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.showGuide = !root.showGuide
                            }
                        }
                    }

                    // Steps container
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        visible: root.showGuide

                        // Step 1: Cable OTG
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: "#b57424"
                                Text {
                                    anchors.centerIn: parent
                                    text: "1"
                                    color: "#f5e9d3"
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: qsTr("USB OTG Type-C adapter")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#f5e9d3"
                                }
                                Text {
                                    text: qsTr("Use an OTG-capable USB-C to USB-B/A adapter or cable directly to the phone.")
                                    font.pixelSize: 11
                                    color: "#c4b092"
                                }
                            }
                        }

                        // Step 2: Alimentación eléctrica y HUB
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: "#f57c00"
                                Text {
                                    anchors.centerIn: parent
                                    text: "2"
                                    color: "#f5e9d3"
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: qsTr("⚡ Power supply: connect through a USB-C hub")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#ffa726"
                                }
                                Text {
                                    text: qsTr("Tablets only supply ~500mA. To keep your controller (Pioneer DDJ-400, etc.) from flickering or disconnecting, connect the tablet charger to the USB-C PD port of the hub, the controller to a USB port of the hub, and the hub cable to the tablet.")
                                    font.pixelSize: 11
                                    color: "#dccab0"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // Step 3: Permiso USB
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: "#388e3c"
                                Text {
                                    anchors.centerIn: parent
                                    text: "3"
                                    color: "#f5e9d3"
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: qsTr("USB permission on Android")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#f5e9d3"
                                }
                                Text {
                                    text: qsTr("MIDI controllers (like the DDJ-400) need no permission. Sound cards, HID controllers and USB drives do: when Android asks 'Allow Mixxx to access the USB device?', tick 'Always use for this device' and press OK. If the question doesn't appear or you said no, press 'Scan for USB devices' to be asked again. On some Xiaomi, Redmi, OPPO and realme phones, turn on 'OTG' in the system settings first (it turns itself off after a while).")
                                    font.pixelSize: 11
                                    color: "#c4b092"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // Step 4: Salida de Audio
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: "#6e4720"
                                Text {
                                    anchors.centerIn: parent
                                    text: "4"
                                    color: "#f5e9d3"
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3
                                Text {
                                    text: qsTr("Enable audio on the controller (main + CUE headphones)")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#f5e9d3"
                                }
                                Text {
                                    text: qsTr("• <b>Full DJ booth</b>: speakers to the RCA outputs of the controller and headphones to the front jack. Select the 'DJ controller' profile.<br>• <b>Hybrid mode</b>: if you have no external speakers, select 'Tablet + controller headphones' so the music plays through the tablet and the pre-listening through your headphones.")
                                    font.pixelSize: 11
                                    color: "#c4b092"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    Layout.preferredWidth: 260
                                    Layout.preferredHeight: 30
                                    radius: 6
                                    color: audioBtnMouse.pressed ? "#6a1b9a" : (audioBtnMouse.containsMouse ? "#8e24aa" : "#7b1fa2")
                                    Text {
                                        anchors.centerIn: parent
                                        text: qsTr("🎧 Go to audio outputs and profiles")
                                        font.bold: true
                                        font.pixelSize: 11
                                        color: "#f5e9d3"
                                    }
                                    MouseArea {
                                        id: audioBtnMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.requestNavigateToAudio()
                                    }
                                }
                            }
                        }

                        // Step 5: Mapeos Personalizados y de serie
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: "#c98532"
                                Text {
                                    anchors.centerIn: parent
                                    text: "5"
                                    color: "#f5e9d3"
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    text: qsTr("DJ mappings (.midi.xml / .js)")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#e6c38c"
                                }
                                Text {
                                    text: qsTr("✓ <b>Pioneer DDJ-400</b>, FLX4, Inpulse and 100+ controllers come with an official mapping: it is assigned and enabled automatically the first time they are connected.<br>To add a new or modified mapping, copy it to the public Mixxx folder and press 'Scan for USB devices':")
                                    font.pixelSize: 11
                                    color: "#c4b092"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: 8
                                    Layout.fillWidth: true

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 28
                                        color: "#1a120c"
                                        radius: 4
                                        border.color: "#2f2116"
                                        border.width: 1

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            anchors.leftMargin: 8
                                            anchors.right: parent.right
                                            anchors.rightMargin: 8
                                            elide: Text.ElideMiddle
                                            text: Mixxx.MobileControllers.mappingsDirectory || "/storage/emulated/0/Mixxx/controllers/"
                                            font.pixelSize: 11
                                            font.family: "monospace"
                                            color: "#e6c38c"
                                        }
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 150
                                        Layout.preferredHeight: 28
                                        radius: 4
                                        color: copyMouse.pressed ? "#00838f" : (copyMouse.containsMouse ? "#0097a7" : "#5c3d1e")

                                        Text {
                                            anchors.centerIn: parent
                                            text: copyTimer.running ? qsTr("✓ Copied!") : qsTr("📋 Copy path")
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: "#f5e9d3"
                                        }

                                        MouseArea {
                                            id: copyMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                Mixxx.MobileControllers.copyToClipboard(Mixxx.MobileControllers.mappingsDirectory || "/storage/emulated/0/Mixxx/controllers/");
                                                copyTimer.restart();
                                            }
                                        }

                                        Timer {
                                            id: copyTimer
                                            interval: 2000
                                            repeat: false
                                        }
                                    }
                                }
                            }
                        }

                        // Chip de modelos soportados
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 32
                            radius: 6
                            color: "#1e272e"

                            Text {
                                anchors.centerIn: parent
                                text: qsTr("✨ Compatible with Pioneer DDJ (FLX4, 400, SB3, 200), Hercules Inpulse, Traktor S2/S4, Numark, Reloop and 100+ controllers.")
                                font.pixelSize: 11
                                color: "#7dc286"
                            }
                        }
                    }
                }
            }

            // ================= EMPTY STATE IF NO DEVICES =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 140
                color: "#1a120c"
                radius: 12
                border.color: "#2c2c2c"
                border.width: 1
                visible: root.selectedController == null && root.activeDevices.length === 0 && root.unmappedDevices.length === 0

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "🔌"
                        font.pixelSize: 32
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("No connected DJ controller was detected")
                        font.pixelSize: 14
                        font.bold: true
                        color: "#a38d70"
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("Connect your controller via USB OTG and press 'Scan for USB devices'")
                        font.pixelSize: 12
                        color: "#616161"
                    }
                }
            }

            // ================= BANNER: DISPOSITIVO EN CONFIGURACIÓN =================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 58
                color: "#5c3612"
                radius: 10
                border.color: "#e0a24c"
                border.width: 1.5
                visible: root.selectedController != null

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 12

                    Text {
                        text: "🎛️"
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: qsTr("Configuring: %1").arg(root.selectedController?.name || "")
                            font.bold: true
                            font.pixelSize: 13
                            color: "#f5e9d3"
                        }
                        Text {
                            text: root.selectedController?.mapping 
                                  ? qsTr("Assigned mapping: %1 (%2)").arg(root.selectedController.mapping.name).arg(root.selectedController.enabled ? qsTr("Enabled") : qsTr("Disabled"))
                                  : qsTr("Select its mapping in the drop-down list and press Save")
                            font.pixelSize: 11
                            color: root.selectedController?.mapping ? "#a7ffeb" : "#ffe082"
                        }
                    }

                    // Botón directo a audio
                    Rectangle {
                        Layout.preferredWidth: 105
                        Layout.preferredHeight: 32
                        radius: 6
                        color: audioNavMouse.pressed ? "#4a148c" : (audioNavMouse.containsMouse ? "#7b1fa2" : "#6a1b9a")
                        border.color: "#c99645"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("🎧 Audio outputs")
                            font.pixelSize: 11
                            font.bold: true
                            color: "#f5e9d3"
                        }
                        MouseArea {
                            id: audioNavMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.requestNavigateToAudio()
                        }
                    }

                    // Botón Volver a la lista
                    Rectangle {
                        Layout.preferredWidth: 90
                        Layout.preferredHeight: 32
                        radius: 6
                        color: backMouse.pressed ? "#0b3c8a" : (backMouse.containsMouse ? "#8f541a" : "#a66620")
                        border.color: "#dfc08d"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Show all")
                            font.pixelSize: 11
                            font.bold: true
                            color: "#f5e9d3"
                        }
                        MouseArea {
                            id: backMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedController = null;
                            }
                        }
                    }
                }
            }

            // ================= KNOWN CONTROLLERS =================
            GridLayout {
                Layout.fillWidth: true
                columnSpacing: 24
                columns: parseInt(root.width / 1050) + 1

                Repeater {
                    id: controllers

                    model: {
                        if (root.selectedController) {
                            return [root.selectedController];
                        }
                        return root.activeDevices;
                    }

                    delegate: ControllerCard {
                        id: controller

                        focused: root.selectedController == modelData
                        knownDevice: Array.from(manager.knownDevices).indexOf(modelData) > -1
                        opacity: root.selectedController && root.selectedController != modelData ? 0.2 : 1

                        onSelect: {
                            root.selectedController = modelData;
                        }
                        onSettingsChanged: {
                            if (!controller.settings && controller.focused) {
                                root.selectedController = null;
                            }
                        }

                        Connections {
                            function onEditedChanged() {
                                if (controller.modelData.edited) {
                                    root.editedControllers.add(controller.modelData);
                                    root.dirty = true;
                                }
                            }

                            target: controller.modelData
                        }
                    }
                }
                Item {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    visible: root.selectedController == null || !root.selectedController.mapping?.hasSettings
                }
            }

            // ================= UNKNOWN DEVICES =================
            ListView {
                id: unknownDevicesList

                Layout.fillWidth: true
                currentIndex: -1
                implicitHeight: contentHeight
                model: root.unmappedDevices
                visible: root.selectedController == null

                delegate: Rectangle {
                    required property int index
                    required property var modelData

                    color: index % 2 == 0 ? '#0C0C0C' : '#272727'
                    height: 38
                    width: ListView.view.width

                    MouseArea {
                        id: unknownDeviceRow

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            unknownDevicesList.currentIndex = index;
                            root.selectedController = modelData;
                            root.dirty = true;
                            scrollView.contentItem.contentY = 0;
                        }
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 6

                        Rectangle {
                            Layout.preferredHeight: 22
                            Layout.preferredWidth: 44
                            color: '#393939'
                            radius: 4

                            Text {
                                anchors.centerIn: parent
                                color: '#f5e9d3'
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                text: {
                                    switch (modelData.type) {
                                    case Mixxx.ControllerDevice.Type.MIDI:
                                        return "MIDI";
                                    case Mixxx.ControllerDevice.Type.HID:
                                        return "HID";
                                    case Mixxx.ControllerDevice.Type.BULK:
                                        return "BULK";
                                    }
                                    return "UNKN";
                                }
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            color: '#f5e9d3'
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            text: modelData.name
                        }
                        Skin.FormButton {
                            activeColor: "#b87424"
                            text: qsTr("Configure mapping")
                            visible: true

                            onPressed: {
                                unknownDevicesList.currentIndex = index;
                                root.selectedController = modelData;
                                root.dirty = true;
                                scrollView.contentItem.contentY = 0;
                            }
                        }
                        TapHandler {
                            onTapped: {
                                unknownDevicesList.currentIndex = index;
                            }
                        }
                    }
                }
                header: Rectangle {
                    color: "#161616"
                    implicitHeight: 36
                    width: ListView.view.width
                    visible: root.unmappedDevices.length > 0

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.margins: 10
                        anchors.rightMargin: 20
                        color: '#f5e9d3'
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        text: qsTr("Other USB devices detected without a mapping")
                    }
                }
            }
        }
    }

    // ================= BARRA INFERIOR FIJA: ACCIONES Y ESTADO =================
    Rectangle {
        id: controllerAction
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 58
        color: "#1e140d"
        border.color: "#282d3c"
        border.width: 1
        radius: 8

        // [AI-GENERATED DISCLAIMER START: Autonomously generated by an AI agent]
        readonly property bool narrowFooter: width > 0 && width < 560
        // [AI-GENERATED DISCLAIMER END: Autonomously generated by an AI agent]

        RowLayout {
            anchors.fill: parent
            anchors.margins: controllerAction.narrowFooter ? 6 : 10
            spacing: controllerAction.narrowFooter ? 6 : 12

            // Status indicator pill
            Rectangle {
                Layout.preferredHeight: 34
                Layout.preferredWidth: controllerAction.narrowFooter ? 34 : (statusRow.implicitWidth + 24)
                radius: 17
                color: root.dirty ? "#332200" : (root.activeDevices.length > 0 ? "#0d2b1a" : "#1a2233")
                border.color: root.dirty ? "#ffb300" : (root.activeDevices.length > 0 ? "#48a35b" : "#c9822c")
                border.width: 1

                RowLayout {
                    id: statusRow
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: root.dirty ? "●" : (root.activeDevices.length > 0 ? "✓" : "🎛️")
                        font.bold: true
                        font.pixelSize: 13
                        color: root.dirty ? "#ffb300" : (root.activeDevices.length > 0 ? "#5ec472" : "#f0c27a")
                    }
                    Text {
                        visible: !controllerAction.narrowFooter
                        text: root.dirty 
                              ? qsTr("Unsaved changes")
                              : (root.selectedController 
                                 ? qsTr("Editing controller")
                                 : (root.activeDevices.length > 0 ? qsTr("Controller ready") : qsTr("USB MIDI")))
                        font.bold: true
                        font.pixelSize: 12
                        color: root.dirty ? "#ffe082" : (root.activeDevices.length > 0 ? "#9cd6a4" : "#e8d2ad")
                    }
                }
            }

            // Error message if any
            Text {
                id: errorMessage
                Layout.alignment: Qt.AlignVCenter
                visible: text.length > 0
                color: "#d95b45"
                font.pixelSize: 12
                text: ""
            }

            Item { Layout.fillWidth: true; visible: !controllerAction.narrowFooter }

            // Botón Restablecer
            Rectangle {
                Layout.preferredHeight: 38
                Layout.preferredWidth: controllerAction.narrowFooter ? 86 : 140
                Layout.minimumWidth: 0
                Layout.fillWidth: controllerAction.narrowFooter
                radius: 6
                visible: !!root.selectedController?.mapping?.hasSettings
                color: resetMouse.pressed ? "#5c2b2b" : (resetMouse.containsMouse ? "#4a2222" : "#371e1e")
                border.color: "#772b2b"
                border.width: 1

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "↺"; color: "#eb9e8e"; font.pixelSize: 14 }
                    Text {
                        text: qsTr("Reset")
                        font.bold: true
                        font.pixelSize: 12
                        color: "#ffcdd2"
                    }
                }

                MouseArea {
                    id: resetMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedController?.mapping?.resetSettings(root.selectedController);
                        root.load();
                    }
                }
            }

            // Botón Descartar / Volver
            Rectangle {
                Layout.preferredHeight: 38
                Layout.preferredWidth: controllerAction.narrowFooter ? 86 : 130
                Layout.minimumWidth: 0
                Layout.fillWidth: controllerAction.narrowFooter
                radius: 6
                visible: root.dirty || root.selectedController !== null
                color: discardMouse.pressed ? "#424242" : (discardMouse.containsMouse ? "#362619" : "#262626")
                border.color: "#555555"
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: root.selectedController ? qsTr("Back to list") : qsTr("Discard")
                    font.bold: true
                    font.pixelSize: 13
                    color: "#eadcc3"
                }

                MouseArea {
                    id: discardMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedController = null;
                        root.load();
                        errorMessage.text = "";
                    }
                }
            }

            // Botón Guardar Cambios
            Rectangle {
                Layout.preferredHeight: 40
                Layout.preferredWidth: controllerAction.narrowFooter ? 120 : 220
                Layout.minimumWidth: 0
                Layout.fillWidth: controllerAction.narrowFooter
                radius: 6
                color: root.dirty
                       ? (saveMouse.pressed ? "#009624" : (saveMouse.containsMouse ? "#5ec472" : "#48a35b"))
                       : (saveMouse.pressed ? "#5c3612" : (saveMouse.containsMouse ? "#b87424" : "#a66620"))
                border.color: root.dirty ? "#8cd99a" : "#f0c27a"
                border.width: 1.5

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: root.dirty ? "💾" : "✓"
                        font.pixelSize: 14
                        color: "#f5e9d3"
                    }

                    Text {
                        text: root.dirty ? qsTr("Save changes") : qsTr("Saved")
                        font.bold: true
                        font.pixelSize: 13
                        color: "#f5e9d3"
                    }
                }

                MouseArea {
                    id: saveMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        errorMessage.text = "";
                        root.save();
                    }
                }
            }
        }
    }

    Popup {
        id: learnPopup

        anchors.centerIn: Overlay.overlay
        height: Overlay.overlay ? Overlay.overlay.height - 20 : 600
        modal: true
        padding: 0
        parent: Overlay.overlay
        width: Overlay.overlay ? Math.min(900, Overlay.overlay.width - 20) : 800

        Loader {
            anchors.fill: parent
            active: learnPopup.opened
            sourceComponent: Skin.LearnController {
                onCloseRequested: learnPopup.close()
            }
        }
    }
}
