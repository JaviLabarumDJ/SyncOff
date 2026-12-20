import Mixxx 1.0 as Mixxx
import Qt5Compat.GraphicalEffects
import QtQuick 2.12
import QtQuick.Layouts
import "../../Theme"

// Technics SL-1200 MK2 inspired vinyl turntable deck.
// Zero waveforms, zero BPM, zero Key, zero Sync, zero Quantize, zero loops, zero pads.
// Pure tactile vinyl platter (inner wax scratches, outer strobe rim bends pitch),
// authentic rotating record label + tonearm, quartz-lock pitch fader with fine vernier drag,
// START/STOP, CUE, and LOAD.
Rectangle {
    id: root

    required property string group
    required property string deckLabel
    property color labelColor: "#c88635"
    property bool pitchOnLeft: false
    property bool compact: false

    signal loadRequested(string group)

    readonly property var player: Mixxx.PlayerManager.getPlayer(root.group)
    readonly property var track: player ? player.currentTrack : null
    readonly property bool trackLoaded: !!(player && player.trackLoaded)
    readonly property bool playing: playCtrl.value > 0
    readonly property double rateRange: rateRangeCtrl.value > 0 ? rateRangeCtrl.value : 0.08
    // Use Mixxx's true playback speed ratio so the displayed % ALWAYS matches actual audio speed
    // regardless of `rate_dir` (-1 = SL-1200 default: UP slows down [-], DOWN speeds up [+]).
    readonly property double pitchPercent: (rateRatioCtrl.value > 0 ? rateRatioCtrl.value - 1.0 : 0.0) * 100.0
    readonly property bool quartzLocked: Math.abs(pitchPercent) < 0.04

    // Elapsed / remaining time formatted as MM:SS
    readonly property real durationSec: Math.max(0, durationCtrl.value)
    readonly property real elapsedSec: Math.max(0, Math.min(durationSec, playPosCtrl.value * durationSec))
    readonly property string timeText: {
        if (!trackLoaded || durationSec <= 0) return "--:--";
        const s = Math.floor(elapsedSec);
        const m = Math.floor(s / 60);
        const sec = s % 60;
        return (m < 10 ? "0" : "") + m + ":" + (sec < 10 ? "0" : "") + sec;
    }
    readonly property string remainText: {
        if (!trackLoaded || durationSec <= 0) return "-:--";
        const r = Math.max(0, Math.floor(durationSec - elapsedSec));
        const m = Math.floor(r / 60);
        const sec = r % 60;
        return "-" + m + ":" + (sec < 10 ? "0" : "") + sec;
    }

    // Vintage walnut plinth housing with recessed dark anodized deck plate
    color: "#1a120c"
    radius: 7
    border.color: "#9e7335"
    border.width: 1.5

    // Thick walnut wood left & right cabinet cheeks (classic Pioneer/Thorens/SL-1200 wood plinth!)
    WoodGrain {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 1
        width: root.compact ? 8 : 11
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
        width: root.compact ? 8 : 11
        verticalGrain: true
        radius: 5
        baseDark: "#241309"
        baseMid: "#522f18"
        baseLight: "#704222"
    }

    // Subtle aged-brass top bevel highlight
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.compact ? 10 : 13
        anchors.rightMargin: root.compact ? 10 : 13
        anchors.topMargin: 1
        height: 1
        color: "#c99645"
        opacity: 0.45
    }

    // Real-time Mixxx ControlProxies (pure vinyl deck only!)
    Mixxx.ControlProxy { id: playCtrl; group: root.group; key: "play" }
    Mixxx.ControlProxy { id: cueCtrl; group: root.group; key: "cue_default" }
    Mixxx.ControlProxy { id: cueIndCtrl; group: root.group; key: "cue_indicator" }
    Mixxx.ControlProxy { id: rateCtrl; group: root.group; key: "rate"; updateInterval: 33 }
    Mixxx.ControlProxy { id: rateRatioCtrl; group: root.group; key: "rate_ratio"; updateInterval: 33 }
    Mixxx.ControlProxy { id: rateDirCtrl; group: root.group; key: "rate_dir" }
    Mixxx.ControlProxy { id: rateRangeCtrl; group: root.group; key: "rateRange"; updateInterval: 200 }
    Mixxx.ControlProxy { id: tempUpCtrl; group: root.group; key: "rate_temp_up" }
    Mixxx.ControlProxy { id: tempDownCtrl; group: root.group; key: "rate_temp_down" }
    Mixxx.ControlProxy { id: jogCtrl; group: root.group; key: "jog" }
    Mixxx.ControlProxy { id: durationCtrl; group: root.group; key: "duration"; updateInterval: 500 }
    Mixxx.ControlProxy { id: playPosCtrl; group: root.group; key: "playposition"; updateInterval: 80 }
    Mixxx.ControlProxy { id: samplesCtrl; group: root.group; key: "track_samples" }
    Mixxx.ControlProxy { id: sampleRateCtrl; group: root.group; key: "track_samplerate" }
    Mixxx.ControlProxy { id: vinylSpeedCtrl; group: root.group; key: "vinylcontrol_speed_type" }
    Mixxx.ControlProxy { id: scratchEnableCtrl; group: root.group; key: "scratch_position_enable" }
    Mixxx.ControlProxy { id: scratchPosCtrl; group: root.group; key: "scratch_position" }

    Mixxx.SpinnyPosition {
        id: spinnyPos
        group: root.group
        visible: root.trackLoaded
    }

    readonly property real rpm: vinylSpeedCtrl.value > 0 ? vinylSpeedCtrl.value : 33.33
    readonly property real rps: Math.PI * rpm / 60.0
    readonly property bool posValid: spinnyPos.valid && samplesCtrl.value > 0 && sampleRateCtrl.value > 0
    readonly property real totalFrames: samplesCtrl.value / 2.0
    readonly property real platterAngle: posValid
        ? (360.0 * ((rps / Math.PI) * (spinnyPos.playPosition * totalFrames / sampleRateCtrl.value) % 1.0))
        : 0.0

    // Corner mounting screws (authentic 80s hardware chassis feel!)
    Repeater {
        model: 4
        Rectangle {
            required property int index
            width: 7
            height: 7
            radius: 3.5
            color: "#111114"
            border.color: "#383840"
            border.width: 1
            x: (index === 0 || index === 2) ? 7 : parent.width - 14
            y: (index < 2) ? 7 : parent.height - 14
            Rectangle {
                anchors.centerIn: parent
                width: 4
                height: 1
                color: "#2b2b30"
                rotation: index * 37 + 20
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: root.compact ? 8 : 11
        anchors.bottomMargin: root.compact ? 8 : 11
        anchors.leftMargin: root.compact ? 15 : 19
        anchors.rightMargin: root.compact ? 15 : 19
        spacing: root.compact ? 6 : 8

        // ---- 1. ENGRAVED TRACK NAMEPLATE (NO BPM, NO KEY, NO WAVEFORM!) ----
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: false
            Layout.preferredHeight: root.compact ? 42 : 50
            Layout.minimumHeight: Layout.preferredHeight
            Layout.maximumHeight: Layout.preferredHeight
            radius: 3
            color: "#101012"
            border.color: "#2c2c32"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 6
                spacing: 8

                // Brushed deck badge
                Rectangle {
                    Layout.preferredWidth: root.compact ? 44 : 52
                    Layout.preferredHeight: root.compact ? 24 : 28
                    radius: 2
                    color: "#202024"
                    border.color: root.labelColor
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        color: root.labelColor
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: root.compact ? 11 : 12
                        font.letterSpacing: 1
                        text: root.deckLabel
                    }
                }

                // Track title & artist (tap opens Crate drawer targeted to this deck)
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.topMargin: 2
                        anchors.bottomMargin: 2
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            color: root.trackLoaded ? "#efeae0" : "#6c675e"
                            font.bold: true
                            font.pixelSize: root.compact ? 12 : 14
                            text: root.trackLoaded && root.track ? (root.track.title || "Untitled Record") : qsTr("No record loaded")
                        }
                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            color: "#8a857b"
                            font.pixelSize: root.compact ? 10 : 11
                            text: root.trackLoaded && root.track ? (root.track.artist || "") : qsTr("Tap LOAD to pick from crate")
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.loadRequested(root.group)
                    }
                }

                // Warm amber 7-segment style elapsed/remaining timer
                ColumnLayout {
                    spacing: 0
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        Layout.alignment: Qt.AlignRight
                        color: root.trackLoaded ? "#ff9e2c" : "#4a4640"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: root.compact ? 12 : 14
                        text: root.timeText
                    }
                    Text {
                        Layout.alignment: Qt.AlignRight
                        color: root.trackLoaded ? "#8a7558" : "#3a3732"
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 9 : 10
                        text: root.remainText
                    }
                }

                // Physical brushed LOAD button
                Rectangle {
                    Layout.preferredWidth: root.compact ? 48 : 56
                    Layout.preferredHeight: root.compact ? 26 : 32
                    radius: 3
                    color: loadArea.pressed ? "#2d2d34" : "#222227"
                    border.color: loadArea.pressed ? "#ff9e2c" : "#4a4a52"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        color: "#e6e1d6"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 10
                        font.letterSpacing: 1
                        text: "LOAD"
                    }

                    MouseArea {
                        id: loadArea
                        anchors.fill: parent
                        onClicked: root.loadRequested(root.group)
                    }
                }
            }
        }

        // ---- 2. MAIN TURNTABLE DECK BODY: PLATTER + PITCH FADER ----
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 160

            RowLayout {
                anchors.fill: parent
                spacing: root.compact ? 8 : 12
                layoutDirection: root.pitchOnLeft ? Qt.RightToLeft : Qt.LeftToRight

            // Turntable Platter Well
            Item {
                id: platterHost
                Layout.fillWidth: true
                Layout.fillHeight: true

                // Reserve breathing room on the right corner so the gimbal turret + counterweight sit cleanly outside the rim
                readonly property real platterSize: Math.max(120, Math.min(width - (width >= 260 ? 34 : 8), height - 6))

                // Recessed plinth shadow circle
                Rectangle {
                    x: platter.x - 2
                    y: platter.y - 2
                    width: platterHost.platterSize + 4
                    height: width
                    radius: width / 2
                    color: "#09090b"
                    border.color: "#2b2b31"
                    border.width: 1.5
                }

                // Rotating vinyl platter assembly (0 idle CPU cost — driven by Mixxx.SpinnyPosition)
                Item {
                    id: platter
                    x: Math.round((platterHost.width - width) * (platterHost.width >= 260 ? 0.20 : 0.50))
                    y: Math.round((platterHost.height - height) * 0.56)
                    width: platterHost.platterSize
                    height: width

                    // Brushed aluminum sloped outer platter rim
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#3d3d42" }
                            GradientStop { position: 0.5; color: "#232327" }
                            GradientStop { position: 1.0; color: "#151518" }
                        }
                        border.color: jogArea.nudging ? "#ff9e2c" : "#55555c"
                        border.width: 1.5
                    }

                    // Classic SL-1200 Strobe Dots Ring (rotates with real platter!)
                    Item {
                        anchors.fill: parent
                        rotation: root.platterAngle

                        Repeater {
                            model: 36
                            Item {
                                required property int index
                                anchors.fill: parent
                                rotation: index * 10

                                Rectangle {
                                    width: Math.max(3, Math.round(platter.width * 0.014))
                                    height: width
                                    radius: width / 2
                                    anchors.top: parent.top
                                    anchors.topMargin: Math.max(4, Math.round(platter.width * 0.022))
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    color: (index % 3 === 0) ? (root.playing ? "#f5d090" : "#9c9689") : "#5c5952"
                                }
                            }
                        }
                    }

                    // Matte Black 12" Vinyl Record (inner 84%)
                    Item {
                        id: vinylDisc
                        anchors.centerIn: parent
                        width: Math.round(platter.width * 0.84)
                        height: width
                        rotation: root.platterAngle

                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "#0b0b0d"
                            border.color: jogArea.scratching ? "#ff9e2c" : "#242428"
                            border.width: jogArea.scratching ? 2 : 1
                        }

                        // Subtle twin light-sheen bars on spinning wax (looks SO authentic!)
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width * 0.96
                            height: Math.max(10, parent.height * 0.10)
                            radius: height / 2
                            color: "#ffffff"
                            opacity: 0.045
                            rotation: -32
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width * 0.96
                            height: Math.max(5, parent.height * 0.04)
                            radius: height / 2
                            color: "#ffffff"
                            opacity: 0.03
                            rotation: -32
                        }

                        // Concentric vinyl micro-grooves
                        Repeater {
                            model: 7
                            Rectangle {
                                required property int index
                                anchors.centerIn: parent
                                width: Math.round(vinylDisc.width * (0.91 - index * 0.075))
                                height: width
                                radius: width / 2
                                color: "transparent"
                                border.color: "#1b1b20"
                                border.width: 1
                            }
                        }

                        // Classic 1980s Paper Center Record Label (displays cropped circular album art!)
                        Rectangle {
                            id: centerLabel
                            anchors.centerIn: parent
                            width: Math.round(vinylDisc.width * 0.38)
                            height: width
                            radius: width / 2
                            color: root.trackLoaded ? root.labelColor : "#232327"
                            border.color: "#0e0e10"
                            border.width: 1.5

                            readonly property bool hasCover: root.trackLoaded && coverArtImg.status === Image.Ready

                            // Hidden source image + circular mask for crisp GPU-cached cropped vinyl label
                            Image {
                                id: coverArtImg
                                anchors.fill: parent
                                source: (root.trackLoaded && root.track && root.track.coverArtUrl) ? root.track.coverArtUrl : ""
                                sourceSize: Qt.size(256, 256)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                smooth: true
                                visible: false
                            }

                            Rectangle {
                                id: coverCircleMask
                                anchors.fill: parent
                                anchors.margins: 2
                                radius: width / 2
                                color: "#ffffff"
                                visible: false
                            }

                            OpacityMask {
                                anchors.fill: coverCircleMask
                                source: coverArtImg
                                maskSource: coverCircleMask
                                visible: centerLabel.hasCover
                                cached: true
                            }

                            // Subtle warm vintage lacquer tint & inner rim over pressed cover art
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 2
                                radius: width / 2
                                visible: centerLabel.hasCover
                                color: "#1c1208"
                                opacity: 0.14
                                border.color: "#d4a862"
                                border.width: 1.5
                            }

                            // Fallback vintage cream inner band (when no cover art)
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width - 10
                                height: width
                                radius: width / 2
                                visible: !centerLabel.hasCover
                                color: "transparent"
                                border.color: root.trackLoaded ? "#f2e6cf" : "#3a3a40"
                                border.width: 1.5
                                opacity: 0.75
                            }

                            // Cue alignment marker sticker on the label (slim & crisp over cover art)
                            Rectangle {
                                visible: root.trackLoaded
                                width: Math.max(3, Math.round(centerLabel.width * 0.04))
                                height: Math.round(centerLabel.height * (centerLabel.hasCover ? 0.24 : 0.34))
                                radius: 1.5
                                anchors.top: parent.top
                                anchors.topMargin: centerLabel.hasCover ? 5 : 4
                                anchors.horizontalCenter: parent.horizontalCenter
                                color: "#faf6ee"
                                border.color: centerLabel.hasCover ? "#1a120a" : "transparent"
                                border.width: centerLabel.hasCover ? 0.8 : 0
                                opacity: centerLabel.hasCover ? 0.9 : 1.0
                            }

                            // Label side / deck print (shown when no cover art)
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                anchors.topMargin: Math.round(centerLabel.height * 0.22)
                                visible: centerLabel.width >= 68 && !centerLabel.hasCover
                                color: root.trackLoaded ? "#16110a" : "#706c64"
                                font.family: "monospace"
                                font.bold: true
                                font.pixelSize: Math.max(7, Math.round(centerLabel.width * 0.11))
                                text: root.deckLabel === "DECK 1" ? "SIDE A" : "SIDE B"
                            }

                            // Center record spindle hole + silver spindle pin
                            Rectangle {
                                anchors.centerIn: parent
                                width: Math.max(9, Math.round(centerLabel.width * 0.14))
                                height: width
                                radius: width / 2
                                color: "#9c9a94"
                                border.color: "#1a1612"
                                border.width: 2
                            }

                            // Bottom label RPM stamp (shown when no cover art)
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Math.round(centerLabel.height * 0.20)
                                visible: centerLabel.width >= 68 && !centerLabel.hasCover
                                color: root.trackLoaded ? "#16110a" : "#5e5a52"
                                font.family: "monospace"
                                font.bold: true
                                font.pixelSize: Math.max(6, Math.round(centerLabel.width * 0.09))
                                text: "33⅓ RPM"
                            }
                        }
                    }

                    // Classic Warm Amber Strobe Illuminator Lamp (bottom-left of platter)
                    Rectangle {
                        visible: platter.width >= 160
                        x: Math.round(platter.width * 0.05)
                        y: Math.round(platter.height * 0.78)
                        width: 10
                        height: 10
                        radius: 5
                        color: root.playing ? "#ff9e2c" : "#3a2612"
                        border.color: "#151518"
                        border.width: 1
                        opacity: root.playing ? 0.92 : 0.7
                    }

                    // Dual-Zone Touch Surface:
                    // - Inner 80% (vinyl record) = Scratch & Hold
                    // - Outer 20% (strobe rim)   = Pitch Bend Nudge
                    MouseArea {
                        id: jogArea
                        anchors.fill: parent
                        enabled: root.trackLoaded
                        preventStealing: true

                        property bool scratching: false
                        property bool nudging: false
                        property real lastAngle: 0.0

                        function angleAt(px, py) {
                            return Math.atan2(py - height / 2, px - width / 2);
                        }

                        function releaseAll() {
                            if (scratching) {
                                scratching = false;
                                scratchEnableCtrl.value = 0;
                            }
                            if (nudging) {
                                nudging = false;
                                jogCtrl.value = 0;
                            }
                        }

                        onPressed: mouse => {
                            const dx = mouse.x - width / 2;
                            const dy = mouse.y - height / 2;
                            const dist = Math.sqrt(dx * dx + dy * dy);
                            lastAngle = angleAt(mouse.x, mouse.y);
                            if (dist <= (width * 0.40)) {
                                scratching = true;
                                nudging = false;
                                scratchPosCtrl.value = 0.0;
                                scratchEnableCtrl.value = 1;
                            } else {
                                nudging = true;
                                scratching = false;
                            }
                        }

                        onPositionChanged: mouse => {
                            if (!pressed) return;
                            const cur = angleAt(mouse.x, mouse.y);
                            let delta = cur - lastAngle;
                            while (delta > Math.PI) delta -= 2 * Math.PI;
                            while (delta < -Math.PI) delta += 2 * Math.PI;
                            lastAngle = cur;

                            if (scratching && sampleRateCtrl.value > 0) {
                                scratchPosCtrl.value += delta * sampleRateCtrl.value / root.rps;
                            } else if (nudging) {
                                jogCtrl.value = Math.max(-3.0, Math.min(3.0, delta * 18.0));
                            }
                        }

                        onReleased: releaseAll()
                        onCanceled: releaseAll()
                    }
                }

                // Interactive S-Shaped Technics-style Tonearm mounted outside the platter on the plinth
                Tonearm {
                    id: tonearm
                    anchors.fill: parent
                    z: 6
                    visible: platter.width >= 150
                    platterCenterX: platter.x + platter.width / 2
                    platterCenterY: platter.y + platter.height / 2
                    platterRadius: platter.width / 2
                    trackLoaded: root.trackLoaded
                    playing: root.playing
                    playPosition: playPosCtrl.value
                    durationSec: root.durationSec
                    onNeedleDropped: pos => {
                        playPosCtrl.value = pos;
                    }
                }
            }

            // ---- Long-travel Quartz Pitch Control Column ----
            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: root.compact ? 64 : 76
                radius: 4
                color: "#111114"
                border.color: "#2b2b30"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 4

                    // Pitch % + Quartz Green 0% Lock LED
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Rectangle {
                            width: 6
                            height: 6
                            radius: 3
                            color: root.quartzLocked ? "#2ce67a" : "#152b1d"
                            border.color: "#0b1a10"
                            border.width: 0.5
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignRight
                            color: root.quartzLocked ? "#2ce67a" : "#e6e0d4"
                            font.family: "monospace"
                            font.bold: true
                            font.pixelSize: 10
                            text: (root.pitchPercent >= 0 ? "+" : "") + root.pitchPercent.toFixed(2) + "%"
                        }
                    }

                    // Range label (tap to switch ±8% / ±16% — authentic MK2/M5G!)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 18
                        radius: 2
                        color: "#1c1c20"
                        border.color: "#383840"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            color: "#b8b2a6"
                            font.family: "monospace"
                            font.bold: true
                            font.pixelSize: 9
                            text: `±${Math.round(root.rateRange * 100)}%`
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                rateRangeCtrl.value = (root.rateRange < 0.12) ? 0.16 : 0.08;
                            }
                        }
                    }

                    // Silkscreened SL-1200 − (slower, top) indicator
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillHeight: false
                        color: "#9e886c"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 10
                        text: rateDirCtrl.value < 0 ? "−" : "+"
                    }

                    // Classic SL-1200 long pitch fader (follows Mixxx rate_dir: UP = slower −%, DOWN = faster +%)
                    AnalogFader {
                        Layout.fillHeight: true
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: root.compact ? 44 : 52
                        group: root.group
                        key: "rate"
                        vertical: true
                        inverted: false
                        defaultValue: 0.5
                        showCenterLed: true
                        centerLedColor: "#2ce67a"
                        tickCount: 17
                        compact: root.compact
                        fineDragAway: true
                    }

                    // Silkscreened SL-1200 + (faster, bottom) indicator
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillHeight: false
                        color: "#9e886c"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 10
                        text: rateDirCtrl.value < 0 ? "+" : "−"
                    }

                    // Pitch Bend - / + momentary nudge buttons (compact for longer pitch slider travel!)
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        Layout.preferredHeight: 34
                        Layout.minimumHeight: 34
                        Layout.maximumHeight: 34

                        RowLayout {
                            anchors.fill: parent
                            spacing: 3

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 2
                                color: bendDown.pressed ? "#472e13" : "#261a11"
                                border.color: bendDown.pressed ? "#e89c3c" : "#5e432a"
                                border.width: 1
                                Text {
                                    anchors.centerIn: parent
                                    color: "#f2e5cd"
                                    font.family: "monospace"
                                    font.bold: true
                                    font.pixelSize: 14
                                    text: "−"
                                }
                                MouseArea {
                                    id: bendDown
                                    anchors.fill: parent
                                    onPressed: tempDownCtrl.value = 1
                                    onReleased: tempDownCtrl.value = 0
                                    onCanceled: tempDownCtrl.value = 0
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 2
                                color: bendUp.pressed ? "#472e13" : "#261a11"
                                border.color: bendUp.pressed ? "#e89c3c" : "#5e432a"
                                border.width: 1
                                Text {
                                    anchors.centerIn: parent
                                    color: "#f2e5cd"
                                    font.family: "monospace"
                                    font.bold: true
                                    font.pixelSize: 14
                                    text: "+"
                                }
                                MouseArea {
                                    id: bendUp
                                    anchors.fill: parent
                                    onPressed: tempUpCtrl.value = 1
                                    onReleased: tempUpCtrl.value = 0
                                    onCanceled: tempUpCtrl.value = 0
                                }
                            }
                        }
                    }

                    // Quartz 0% Reset micro button
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        Layout.preferredHeight: 22
                        radius: 2
                        color: root.quartzLocked ? "#102819" : (qReset.pressed ? "#2c2c34" : "#1b1b20")
                        border.color: root.quartzLocked ? "#2ce67a" : "#3a3a42"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            color: root.quartzLocked ? "#2ce67a" : "#b8b2a6"
                            font.family: "monospace"
                            font.bold: true
                            font.pixelSize: 8
                            font.letterSpacing: 0.8
                            text: "QUARTZ 0"
                        }
                        MouseArea {
                            id: qReset
                            anchors.fill: parent
                            onClicked: rateCtrl.value = 0
                        }
                    }
                }
            }
            }
        }

        // ---- 3. CLASSIC SL-1200 TRANSPORT BAR: START/STOP + CUE ----
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: false
            Layout.preferredHeight: root.compact ? 48 : 58
            Layout.minimumHeight: Layout.preferredHeight
            Layout.maximumHeight: Layout.preferredHeight

            RowLayout {
                anchors.fill: parent
                spacing: root.compact ? 8 : 10
                layoutDirection: root.pitchOnLeft ? Qt.RightToLeft : Qt.LeftToRight

            // Iconic rectangular Start/Stop button
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 4
                gradient: Gradient {
                    GradientStop { position: 0.0; color: root.playing ? "#30281c" : "#2e2e34" }
                    GradientStop { position: 1.0; color: root.playing ? "#1d1812" : "#1c1c20" }
                }
                border.color: root.playing ? "#ff9e2c" : "#55555e"
                border.width: root.playing ? 2 : 1.5

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 9
                        height: 9
                        radius: 4.5
                        color: root.playing ? "#ff9e2c" : "#3c3c42"
                        border.color: "#111114"
                        border.width: 1
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.playing ? "#ffcf86" : "#ded9ce"
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: root.compact ? 12 : 14
                        font.letterSpacing: 1.5
                        text: root.playing ? "STOP" : "START"
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        playCtrl.value = root.playing ? 0 : 1;
                    }
                }
            }

            // Solid tactile CUE button
            Rectangle {
                Layout.preferredWidth: root.compact ? 96 : 124
                Layout.fillHeight: true
                radius: 4
                gradient: Gradient {
                    GradientStop { position: 0.0; color: cueArea.pressed ? "#3c2814" : "#26262b" }
                    GradientStop { position: 1.0; color: cueArea.pressed ? "#23170b" : "#18181b" }
                }
                border.color: (cueArea.pressed || cueIndCtrl.value > 0) ? "#ff9e2c" : "#4a4a52"
                border.width: (cueArea.pressed || cueIndCtrl.value > 0) ? 2 : 1.5

                Text {
                    anchors.centerIn: parent
                    color: (cueArea.pressed || cueIndCtrl.value > 0) ? "#ffbe66" : "#c7c2b6"
                    font.family: "monospace"
                    font.bold: true
                    font.pixelSize: root.compact ? 12 : 14
                    font.letterSpacing: 1.5
                    text: "CUE"
                }

                MouseArea {
                    id: cueArea
                    anchors.fill: parent
                    onPressed: cueCtrl.value = 1
                    onReleased: cueCtrl.value = 0
                    onCanceled: cueCtrl.value = 0
                }
            }
            }
        }
    }
}
