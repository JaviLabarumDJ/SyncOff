import QtQuick 2.12

// Procedural vintage oiled walnut / mahogany wood grain surface.
// Zero bitmaps, zero shaders, 100% SceneGraph hardware-accelerated rectangles.
Rectangle {
    id: root

    property bool verticalGrain: false
    property real grainOpacity: 1.0
    property color baseDark: "#2b170b"
    property color baseMid: "#4d2c16"
    property color baseLight: "#693e1f"
    property bool showHighlightEdge: true
    property color highlightEdgeColor: "#8c5c32"

    clip: true
    color: root.baseMid

    // Rich directional oiled-wood base gradient
    gradient: Gradient {
        orientation: root.verticalGrain ? Gradient.Horizontal : Gradient.Vertical
        GradientStop { position: 0.0; color: root.baseDark }
        GradientStop { position: 0.22; color: root.baseLight }
        GradientStop { position: 0.48; color: root.baseMid }
        GradientStop { position: 0.76; color: root.baseLight }
        GradientStop { position: 1.0; color: root.baseDark }
    }

    // Layered organic heartwood streaks
    Repeater {
        model: 18
        Rectangle {
            required property int index
            readonly property real frac: ((index * 37) % 97) / 97.0
            readonly property real thickness: (index % 4 === 0) ? 4 : ((index % 3 === 0) ? 2 : 1)
            readonly property bool isHighlight: index % 5 === 1

            x: root.verticalGrain ? Math.round(root.width * frac) : 0
            y: root.verticalGrain ? 0 : Math.round(root.height * frac)
            width: root.verticalGrain ? thickness : root.width
            height: root.verticalGrain ? root.height : thickness
            color: isHighlight ? "#8e582c" : "#1c0e05"
            opacity: (isHighlight ? 0.16 : (0.14 + (index % 3) * 0.09)) * root.grainOpacity
        }
    }

    // Subtle secondary wide plank bands for natural depth
    Repeater {
        model: 5
        Rectangle {
            required property int index
            readonly property real frac: (index + 0.35) / 5.2
            x: root.verticalGrain ? Math.round(root.width * frac) : 0
            y: root.verticalGrain ? 0 : Math.round(root.height * frac)
            width: root.verticalGrain ? Math.max(8, Math.round(root.width * 0.12)) : root.width
            height: root.verticalGrain ? root.height : Math.max(8, Math.round(root.height * 0.12))
            color: (index % 2 === 0) ? "#231208" : "#7a4822"
            opacity: 0.10 * root.grainOpacity
        }
    }

    // Warm satin varnish sheen line
    Rectangle {
        visible: root.showHighlightEdge
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: root.highlightEdgeColor
        opacity: 0.55
    }
}
