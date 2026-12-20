pragma Singleton
import QtQuick 2.12

QtObject {
    // SyncOff Vinyl/Ear-Training Mode: hides waveforms, BPM, Key, beatgrid & blocks Sync.
    property bool blindMode: true
    property bool xRayPeek: false
    readonly property bool hideAids: blindMode && !xRayPeek

    property color accentColor: "#d98f36"
    property color backgroundColor: "#17100b"
    property color blue: "#e89c3c"
    property color bpmSliderBarColor: blue
    property color buttonActiveColor: "#f3e6ce"
    property color buttonDisableColor: "#75624c"
    property int buttonFontPixelSize: 10
    property color buttonNormalColor: "#c8b496"
    property color crossfaderBarColor: blue
    property color crossfaderOrientationColor: "#a89276"
    property color darkGray: "#120c08"
    property color darkGray2: "#211710"
    property color darkGray3: "#2f2116"
    property color darkGray4: "#1b130d"
    property color deckActiveColor: "#f5e9d3"
    property color deckBackgroundColor: darkGray
    property color deckBeatjumpBackgroundColor: midGray3
    property color deckBeatjumpLabelColor: darkGray3
    property color deckEmptyCoverArt: darkGray3
    property color deckInfoBarBackgroundColor: "#120c08"
    property color deckLineColor: darkGray2
    property color deckLoopBackgroundColor: midGray3
    property color deckLoopLabelColor: darkGray3
    property color deckTextColor: "#eadcc3"
    property color effectColor: yellow
    property color effectUnitColor: red
    property color embeddedBackgroundColor: "#b80d0805"
    property color eqFxColor: red
    property color eqHighColor: "#f3e6ce"
    property color eqLowColor: "#f3e6ce"
    property color eqMidColor: "#f3e6ce"
    property string fontFamily: "Open Sans"
    property color gainKnobColor: blue
    property color green: "#52b86a"
    property string imgBpmSliderBackground: "images/slider_bpm.svg"
    property string imgButton: "images/button.svg"
    property string imgButtonPressed: "images/button_pressed.svg"
    property string imgCrossfaderBackground: "images/slider_crossfader.svg"
    property string imgCrossfaderHandle: "images/slider_handle_crossfader.svg"
    property string imgKnob: "images/knob.svg"
    property string imgKnobMini: "images/miniknob.svg"
    property string imgKnobMiniShadow: "images/miniknob_shadow.svg"
    property string imgKnobShadow: "images/knob_shadow.svg"
    property string imgMicDuckingSlider: "images/slider_micducking.svg"
    property string imgMicDuckingSliderHandle: "images/slider_handle_micducking.svg"
    property string imgPopupBackground: imgButton
    property string imgSectionBackground: "images/section.svg"
    property string imgSliderHandle: "images/slider_handle.svg"
    property string imgVolumeSliderBackground: "images/slider_volume.svg"
    property color knobBackgroundColor: "#241911"
    property color libraryPanelSplitterBackground: "#23170e"
    property color libraryPanelSplitterHandle: "#705033"
    property color libraryPanelSplitterHandleActive: "#b88740"
    property color lightGray: "#8c765c"
    property color lightGray2: "#ccb89a"
    property color lightGray3: "#ad9778"
    property color midGray: "#735f48"
    property color midGray2: "#6b5842"
    property color midGray3: "#5c4a36"
    property color panelSplitterBackground: backgroundColor
    property color panelSplitterHandle: midGray
    property color panelSplitterHandleActive: lightGray2
    property color pflActiveButtonColor: blue
    property color red: "#d44b36"
    property color samplerColor: blue
    property color sunkenBackgroundColor: "#110b07"
    property color textColor: "#dfd0b6"
    property int textFontPixelSize: 14
    property color toolbarActiveColor: "#f5e9d3"
    property color toolbarBackgroundColor: darkGray2
    property color volumeSliderBarColor: blue
    property color warningColor: "#8f3b28"
    property color waveformBeatColor: lightGray
    property color waveformCursorColor: white
    property color waveformMarkerDefault: "#e89228"
    property color waveformMarkerIntroOutroColor: "#7a5328"
    property color waveformMarkerLabel: Qt.rgba(0.95, 0.90, 0.80, 0.85)
    property color waveformMarkerLoopColor: "#52b86a"
    property color waveformMarkerLoopColorDisabled: "#f3e6ce"
    property color waveformPostrollColor: midGray
    property color waveformPrerollColor: midGray
    property color white: "#f2e5cd"
    property color yellow: "#e89c3c"

    // ---- Android port: warm walnut/brass library tokens ----
    property color libraryScrollHandle: "#6e4e30"
    property color libraryScrollHandleHovered: "#946b42"
    property color libraryScrollHandlePressed: "#e89c3c"
    property color libraryScrollTrack: "#140d09"
    property color libraryActionBackground: "#2b1e14"
    property color libraryActionDisabledBackground: "#1b130d"
    property color libraryActionText: "#f2e5cd"
    property color libraryActionDisabledText: "#7a664f"
    property color libraryDeck1Background: "#7d4f1d"
    property color libraryDeck1Pressed: "#c98532"
    property color libraryDeck2Background: "#7d3520"
    property color libraryDeck2Pressed: "#c45c3c"
    property color libraryConfirmBackground: "#a36824"
    property color librarySuccessColor: "#6ec47e"
    property color librarySourceBarBackground: "#1c130c"
    property color librarySourceBarBorder: "#4f3723"
    property color librarySourceTabBackground: "#261a11"
    property color librarySourceTabText: "#ab9476"
    property color libraryLocalTabColor: "#ffbe66"
    property color libraryLocalTabBackground: "#3b2712"
    property color libraryStreamingTabColor: "#e89c3c"
    property color libraryStreamingTabText: "#c8b08e"
    property color libraryStreamingTabBackground: "#302010"
    property color libraryKeyMatchColor: "#e89c3c"
    property color libraryKeyMatchBackground: "transparent"
    property color libraryKeyHarmonicColor: "#a87e38"
    property color libraryKeyHarmonicText: "#e89c3c"
    property color libraryKeyHarmonicBackground: "transparent"
}
