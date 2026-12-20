import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Shapes

// Interactive Technics SL-1200 MK2 inspired S-shaped tonearm assembly.
// - Mathematically solved Law-of-Cosines kinematics:
//     playPosition = 0.0 -> stylus lands cleanly on outer lead-in groove (0.78 * R)
//     playPosition = 1.0 -> stylus lands cleanly on inner run-out groove (0.34 * R, outside label)
//     no track loaded    -> arm parks neatly in the right-side rest clip
// - Drag the headshell/cartridge to physically lift the arm and perform a real Needle Drop
//   anywhere on the vinyl grooves (with concentric groove highlight + MM:SS readout, zero aids).
// - Double-tap the gimbal turret to return the needle to the start of the record.
Item {
    id: root

    required property real platterCenterX
    required property real platterCenterY
    required property real platterRadius
    required property bool trackLoaded
    required property bool playing
    required property real playPosition // 0.0 .. 1.0
    required property real durationSec

    signal needleDropped(real position)

    readonly property real r: Math.max(60, root.platterRadius)
    readonly property real rOuter: r * 0.78
    readonly property real rInner: r * 0.34

    // Gimbal pivot mounted in the upper-right plinth outside the platter rim
    readonly property real pivotX: root.platterCenterX + r * 0.94
    readonly property real pivotY: root.platterCenterY - r * 0.72
    readonly property real distToCenter: Math.hypot(pivotX - root.platterCenterX, pivotY - root.platterCenterY)
    // Effective pivot-to-stylus length chosen so arc sweeps cleanly across the right side of the vinyl
    readonly property real armLength: r * 1.13

    function clamp(v, lo, hi) {
        return Math.max(lo, Math.min(hi, v));
    }

    // Angle from pivot to platter center in screen coordinates (+X right, +Y down)
    readonly property real centerAngleRad: Math.atan2(root.platterCenterY - pivotY, root.platterCenterX - pivotX)

    // Exact pivot-to-stylus angle (radians) for a given groove radius via Law of Cosines
    function angleForGrooveRadius(grooveR) {
        const d = root.distToCenter;
        const L = root.armLength;
        const cosA = clamp((d * d + L * L - grooveR * grooveR) / (2.0 * d * L), -1.0, 1.0);
        // Subtract alpha so the arm sweeps on the classic right-hand side of the turntable
        return root.centerAngleRad - Math.acos(cosA);
    }

    readonly property real angleStartRad: angleForGrooveRadius(rOuter) // pos = 0.0 (outer edge)
    readonly property real angleEndRad: angleForGrooveRadius(rInner)   // pos = 1.0 (inner run-out)
    // Rest clip angle outside the platter rim when unloaded
    readonly property real angleParkRad: angleStartRad - 0.30

    function positionToAngleDeg(pos) {
        const p = clamp(pos, 0.0, 1.0);
        const rad = angleStartRad + p * (angleEndRad - angleStartRad);
        // Our arm geometry points along +Y (90° in screen coords), so rotation = rad - PI/2
        return (rad - Math.PI / 2.0) * 180.0 / Math.PI;
    }

    function angleRadToPosition(rad) {
        const span = angleEndRad - angleStartRad;
        if (Math.abs(span) < 0.0001) return 0.0;
        return clamp((rad - angleStartRad) / span, 0.0, 1.0);
    }

    readonly property real parkAngleDeg: (angleParkRad - Math.PI / 2.0) * 180.0 / Math.PI

    // Drag / lift state
    property bool dragging: false
    property real dragPos: 0.0
    readonly property real shownPos: dragging ? dragPos : clamp(root.playPosition, 0.0, 1.0)
    property real currentAngleDeg: root.trackLoaded ? positionToAngleDeg(shownPos) : parkAngleDeg

    // Smooth hydraulic arm tracking when playing/loading, zero-lag while dragging by hand
    Behavior on currentAngleDeg {
        enabled: !root.dragging
        NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
    }

    property real liftAmount: (dragging || !root.trackLoaded) ? 1.0 : 0.0
    Behavior on liftAmount {
        NumberAnimation { duration: 160; easing.type: Easing.OutQuad }
    }

    // Current stylus tip position in `root` coordinates (for target ring, glow, and drag hit area)
    readonly property real currentRad: currentAngleDeg * Math.PI / 180.0 + Math.PI / 2.0
    readonly property real stylusX: pivotX + Math.cos(currentRad) * armLength
    readonly property real stylusY: pivotY + Math.sin(currentRad) * armLength
    readonly property real currentGrooveRadius: Math.hypot(stylusX - root.platterCenterX, stylusY - root.platterCenterY)

    // Formatted MM:SS readout shown strictly while needle-dragging (zero BPM/Key/waveform)
    readonly property string dragTimeText: {
        if (root.durationSec <= 0) return "--:--";
        const s = Math.max(0, Math.floor(dragPos * root.durationSec));
        const m = Math.floor(s / 60);
        const sec = s % 60;
        return (m < 10 ? "0" : "") + m + ":" + (sec < 10 ? "0" : "") + sec;
    }

    // Keep angle synchronized when track loads/unloads or plays
    onPlayPositionChanged: {
        if (!dragging && trackLoaded) {
            currentAngleDeg = positionToAngleDeg(playPosition);
        }
    }
    onTrackLoadedChanged: {
        if (!dragging) {
            currentAngleDeg = trackLoaded ? positionToAngleDeg(playPosition) : parkAngleDeg;
        }
    }
    onPlatterRadiusChanged: {
        if (!dragging) {
            currentAngleDeg = trackLoaded ? positionToAngleDeg(playPosition) : parkAngleDeg;
        }
    }

    // ---- 1. LIVE TARGET GROOVE RING (shown only while lifting/dragging the needle!) ----
    Rectangle {
        visible: root.dragging && root.trackLoaded
        x: root.platterCenterX - root.currentGrooveRadius
        y: root.platterCenterY - root.currentGrooveRadius
        width: root.currentGrooveRadius * 2
        height: width
        radius: width / 2
        color: "transparent"
        border.color: "#e89c3c"
        border.width: 1.5
        opacity: 0.55
    }

    // ---- 2. TONEARM REST CLIP (mounted cleanly outside the platter edge) ----
    Item {
        id: armRest
        readonly property real restDist: root.armLength * 0.68
        // Slight offset for the S-bend curve so the parked wand drops right inside the clip cradle
        readonly property real restAng: root.angleParkRad - 0.04
        x: root.pivotX + Math.cos(restAng) * restDist - width / 2
        y: root.pivotY + Math.sin(restAng) * restDist - height / 2
        width: 16
        height: 12
        rotation: root.parkAngleDeg

        Rectangle {
            anchors.centerIn: parent
            width: 14
            height: 8
            radius: 3
            color: "#1e1a16"
            border.color: "#6e5a42"
            border.width: 1
        }
        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 4
            radius: 1
            color: "#0b0907"
        }
    }

    // ---- 3. PIVOT GIMBAL TURRET (Machined anodized steel + brass bolts + counterweight) ----
    Item {
        id: turret
        x: root.pivotX
        y: root.pivotY
        width: 1
        height: 1

        // Base flange well shadow
        Rectangle {
            x: -24; y: -24; width: 48; height: 48; radius: 24
            color: "#080604"
            opacity: 0.65
        }

        // Anodized plinth mounting ring
        Rectangle {
            x: -22; y: -22; width: 44; height: 44; radius: 22
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#3d362d" }
                GradientStop { position: 0.5; color: "#231e19" }
                GradientStop { position: 1.0; color: "#14110e" }
            }
            border.color: "#7c6038"
            border.width: 1.2

            // 4 tiny brass mounting screws
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    width: 4; height: 4; radius: 2
                    color: "#c99645"
                    border.color: "#3d2a12"
                    border.width: 0.5
                    x: 22 + Math.cos((index * 90 + 45) * Math.PI / 180) * 16 - 2
                    y: 22 + Math.sin((index * 90 + 45) * Math.PI / 180) * 16 - 2
                }
            }
        }

        // Inner height-adjust collar ring (chrome scale)
        Rectangle {
            x: -15; y: -15; width: 30; height: 30; radius: 15
            color: "#1b1713"
            border.color: "#9e9688"
            border.width: 1
        }

        // Tiny anti-skate dial beside turret
        Rectangle {
            x: -29; y: 12; width: 12; height: 12; radius: 6
            color: "#221e1a"
            border.color: "#7a6f5e"
            border.width: 1
            Rectangle {
                width: 2; height: 4
                anchors.top: parent.top; anchors.topMargin: 1; anchors.horizontalCenter: parent.horizontalCenter
                color: "#e89c3c"
            }
        }

        // Double-tap turret to return needle to start of record
        MouseArea {
            x: -26; y: -26; width: 52; height: 52
            enabled: root.trackLoaded
            onDoubleClicked: {
                root.needleDropped(0.0);
            }
        }
    }

    // ---- 4. PIVOTING S-SHAPED TONEARM, COUNTERWEIGHT, HEADSHELL & STYLUS ----
    Item {
        id: armPivot
        x: root.pivotX
        y: root.pivotY
        width: 1
        height: 1
        rotation: root.currentAngleDeg
        scale: 1.0 + root.liftAmount * 0.028

        readonly property real armLen: root.armLength
        readonly property real shOffsetX: 3.0 + root.liftAmount * 7.0
        readonly property real shOffsetY: 3.0 + root.liftAmount * 8.0

        // Rear stub + machined cylindrical counterweight (extends behind pivot -Y)
        Rectangle {
            x: -3
            y: -armPivot.armLen * 0.25
            width: 6
            height: armPivot.armLen * 0.25
            radius: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#5e584e" }
                GradientStop { position: 0.5; color: "#cfc7b8" }
                GradientStop { position: 1.0; color: "#3d3832" }
            }
        }
        Rectangle {
            x: -9
            y: -armPivot.armLen * 0.22
            width: 18
            height: Math.max(18, armPivot.armLen * 0.14)
            radius: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#221e1a" }
                GradientStop { position: 0.35; color: "#5c554c" }
                GradientStop { position: 0.65; color: "#38332d" }
                GradientStop { position: 1.0; color: "#171411" }
            }
            border.color: "#7a7266"
            border.width: 0.8

            // Tracking-force dial brass stripe
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                anchors.left: parent.left
                anchors.right: parent.right
                height: 2.5
                color: "#c99645"
                opacity: 0.9
            }
        }

        // S-Shaped Wand Shadow (depth shifts realistically when lifted!)
        Shape {
            x: armPivot.shOffsetX
            y: armPivot.shOffsetY
            opacity: 0.42 - root.liftAmount * 0.12
            ShapePath {
                fillColor: "transparent"
                strokeColor: "#040302"
                strokeWidth: Math.max(5, root.r * 0.036)
                capStyle: ShapePath.RoundCap
                startX: 0
                startY: 0
                PathCubic {
                    x: 0
                    y: armPivot.armLen * 0.83
                    control1X: armPivot.armLen * 0.18
                    control1Y: armPivot.armLen * 0.30
                    control2X: -armPivot.armLen * 0.15
                    control2Y: armPivot.armLen * 0.56
                }
            }
        }

        // S-Shaped Wand Body (dark metallic outer sheath)
        Shape {
            ShapePath {
                fillColor: "transparent"
                strokeColor: "#635c52"
                strokeWidth: Math.max(5, root.r * 0.034)
                capStyle: ShapePath.RoundCap
                startX: 0
                startY: 0
                PathCubic {
                    x: 0
                    y: armPivot.armLen * 0.83
                    control1X: armPivot.armLen * 0.18
                    control1Y: armPivot.armLen * 0.30
                    control2X: -armPivot.armLen * 0.15
                    control2Y: armPivot.armLen * 0.56
                }
            }
        }

        // S-Shaped Wand Specular Chrome Highlight Ridge
        Shape {
            x: -0.8
            ShapePath {
                fillColor: "transparent"
                strokeColor: "#ebe4d6"
                strokeWidth: Math.max(1.8, root.r * 0.012)
                capStyle: ShapePath.RoundCap
                startX: 0
                startY: 0
                PathCubic {
                    x: 0
                    y: armPivot.armLen * 0.83
                    control1X: armPivot.armLen * 0.18
                    control1Y: armPivot.armLen * 0.30
                    control2X: -armPivot.armLen * 0.15
                    control2Y: armPivot.armLen * 0.56
                }
            }
        }

        // Central Gimbal Bearing Cap (sits cleanly over pivot & arm root)
        Rectangle {
            x: -10; y: -10; width: 20; height: 20; radius: 10
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#544c42" }
                GradientStop { position: 1.0; color: "#1c1814" }
            }
            border.color: "#b8a890"
            border.width: 1
            Rectangle {
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: "#c99645"
                border.color: "#33220d"
                border.width: 0.8
            }
        }

        // Iconic DJ Headshell + Cartridge Assembly (angled 21° inward tangent to grooves!)
        Item {
            id: headshell
            x: 0
            y: armPivot.armLen * 0.82
            width: 1
            height: 1
            rotation: 20

            // SME brass/chrome locking bayonet collar
            Rectangle {
                x: -4.5; y: -2; width: 9; height: 6; radius: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#59482e" }
                    GradientStop { position: 0.5; color: "#d4a95a" }
                    GradientStop { position: 1.0; color: "#4d3e26" }
                }
            }

            // Headshell drop shadow
            Rectangle {
                x: -7 + armPivot.shOffsetX * 0.55
                y: 4 + armPivot.shOffsetY * 0.55
                width: 14
                height: Math.max(22, armPivot.armLen * 0.19)
                radius: 2.5
                color: "#040302"
                opacity: 0.45
            }

            // Matte black/brushed aluminum DJ headshell body
            Rectangle {
                x: -7; y: 3
                width: 14
                height: Math.max(22, armPivot.armLen * 0.18)
                radius: 2.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#1c1916" }
                    GradientStop { position: 0.45; color: "#3d3730" }
                    GradientStop { position: 1.0; color: "#14110e" }
                }
                border.color: root.dragging ? "#ffbe66" : "#8c7b65"
                border.width: root.dragging ? 1.5 : 1

                // Brushed brass cartridge top stripe
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 3
                    width: 6
                    height: 9
                    radius: 1
                    color: "#c99645"
                }

                // Iconic side finger-lift lever (for grabbing the needle!)
                Rectangle {
                    x: parent.width - 1
                    y: parent.height * 0.52
                    width: 9
                    height: 2.5
                    radius: 1
                    color: "#dfd7c8"
                    rotation: -12
                }
            }

            // Vintage red/amber cartridge stylus nose + needle pin
            Rectangle {
                x: -3.5
                y: Math.max(20, armPivot.armLen * 0.175)
                width: 7
                height: 7
                radius: 1.5
                color: "#c44b32"
                border.color: "#f2c9a0"
                border.width: 0.6
            }
        }

        // Precision glowing stylus contact point right at (0, L)
        Rectangle {
            x: -5.5; y: armPivot.armLen - 5.5
            width: 11; height: 11; radius: 5.5
            color: "#ffad3d"
            opacity: root.trackLoaded ? (root.dragging ? 0.35 : (root.playing ? 0.45 : 0.22)) : 0.0
        }
        Rectangle {
            x: -2.5; y: armPivot.armLen - 2.5
            width: 5; height: 5; radius: 2.5
            color: root.dragging ? "#ffe0a3" : (root.playing ? "#ffbe55" : "#8a6d42")
            opacity: root.trackLoaded ? 1.0 : 0.0
        }
    }

    // ---- 5. LIVE AMBER TIME BADGE (only visible while dragging the needle!) ----
    Rectangle {
        visible: root.dragging && root.trackLoaded
        x: Math.max(4, Math.min(root.width - width - 4, root.stylusX - width - 22))
        y: Math.max(4, Math.min(root.height - height - 4, root.stylusY - height / 2))
        width: timeReadout.implicitWidth + 14
        height: 22
        radius: 3
        color: "#1b130c"
        border.color: "#e89c3c"
        border.width: 1.2

        Text {
            id: timeReadout
            anchors.centerIn: parent
            color: "#ffcf86"
            font.family: "monospace"
            font.bold: true
            font.pixelSize: 11
            text: root.dragTimeText
        }
    }

    // ---- 6. GENEROUS INTERACTIVE HEADSHELL GRAB HANDLE (sits ABOVE jogArea!) ----
    MouseArea {
        id: stylusHandle
        x: root.stylusX - 30
        y: root.stylusY - 34
        width: 60
        height: 68
        enabled: root.trackLoaded
        preventStealing: true

        function updateFromParentPoint(px, py) {
            const ang = Math.atan2(py - root.pivotY, px - root.pivotX);
            const clampedRad = root.clamp(ang, root.angleStartRad, root.angleEndRad);
            root.dragPos = root.angleRadToPosition(clampedRad);
            root.currentAngleDeg = (clampedRad - Math.PI / 2.0) * 180.0 / Math.PI;
        }

        onPressed: mouse => {
            root.dragging = true;
            root.dragPos = root.clamp(root.playPosition, 0.0, 1.0);
        }
        onPositionChanged: mouse => {
            if (!pressed) return;
            const pt = mapToItem(root, mouse.x, mouse.y);
            updateFromParentPoint(pt.x, pt.y);
        }
        onReleased: {
            if (root.dragging) {
                root.dragging = false;
                root.needleDropped(root.dragPos);
            }
        }
        onCanceled: {
            root.dragging = false;
            root.currentAngleDeg = root.trackLoaded ? root.positionToAngleDeg(root.playPosition) : root.parkAngleDeg;
        }
    }
}
