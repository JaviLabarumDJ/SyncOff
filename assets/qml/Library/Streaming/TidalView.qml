import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts
import Mixxx 1.0 as Mixxx
import "../../Theme"
import "../.." as Skin

Item {
    id: root

    property string targetDeck: "[Channel1]"
    property string loginStatusText: qsTr("Catálogo TIDAL DJ & Búsqueda en Streaming (Sin DRM)")
    property string activeGenre: ""
    property string searchQuery: ""
    property var downloadProgressMap: ({})
    property var searchResults: []
    property int searchResultsCount: 0
    property bool isSearchingOnline: false

    Timer {
        id: searchDebounceTimer
        interval: 400
        repeat: false
        onTriggered: {
            if (root.searchQuery.length >= 2) {
                root.isSearchingOnline = true;
                root.loginStatusText = "Buscando '" + root.searchQuery + "' en streaming...";
                Mixxx.StreamingManager.searchAudius(root.searchQuery);
            } else {
                root.searchResults = [];
                root.searchResultsCount = 0;
                root.isSearchingOnline = false;
            }
        }
    }

    // Curated high quality DJ tracks & charts matching Tidal DJ catalogue
    readonly property var tidalCatalogue: [
        {
            id: "tidal_01",
            service: "tidal",
            title: "Titanium (David Guetta & MORTEN Future Rave Remix)",
            artist: "David Guetta ft. Sia",
            album: "Future Rave 2024",
            bpm: 126,
            key: "8A",
            quality: "HiFi / FLAC",
            duration: 254,
            genre: "Electronic",
            coverArtUrl: "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3"
        },
        {
            id: "tidal_02",
            service: "tidal",
            title: "Losing It (Original Club Mix)",
            artist: "FISHER",
            album: "Catch & Release",
            bpm: 125,
            key: "4A",
            quality: "Master / MQA",
            duration: 248,
            genre: "Tech House",
            coverArtUrl: "https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3"
        },
        {
            id: "tidal_03",
            service: "tidal",
            title: "Miracle (Hardwell Extended Remix)",
            artist: "Calvin Harris & Ellie Goulding",
            album: "Miracle Remixes",
            bpm: 140,
            key: "11B",
            quality: "HiFi / FLAC",
            duration: 215,
            genre: "Trance / EDM",
            coverArtUrl: "https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3"
        },
        {
            id: "tidal_04",
            service: "tidal",
            title: "Ferrari (Extended Mix)",
            artist: "James Hype & Miggy Dela Rosa",
            album: "The Island",
            bpm: 125,
            key: "9A",
            quality: "Master / MQA",
            duration: 246,
            genre: "Tech House",
            coverArtUrl: "https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3"
        },
        {
            id: "tidal_05",
            service: "tidal",
            title: "Baddadan (ft. IRAH & Flowdan)",
            artist: "Chase & Status, Bou",
            album: "2 RUFF, Vol. 1",
            bpm: 174,
            key: "1A",
            quality: "HiFi / FLAC",
            duration: 202,
            genre: "Drum & Bass",
            coverArtUrl: "https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3"
        },
        {
            id: "tidal_06",
            service: "tidal",
            title: "Satisfaction (Hardwell Extended Remix)",
            artist: "Benny Benassi vs David Guetta",
            album: "Satisfaction 2023",
            bpm: 128,
            key: "2A",
            quality: "HiFi / FLAC",
            duration: 280,
            genre: "Electronic",
            coverArtUrl: "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3"
        },
        {
            id: "tidal_07",
            service: "tidal",
            title: "Pepas (Steve Aoki Remix)",
            artist: "Farruko",
            album: "Pepas Remixes",
            bpm: 130,
            key: "7A",
            quality: "Master / MQA",
            duration: 230,
            genre: "Latin Club",
            coverArtUrl: "https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3"
        },
        {
            id: "tidal_08",
            service: "tidal",
            title: "Rhyme Dust (Dimension Remix)",
            artist: "MK & Dom Dolla",
            album: "Rhyme Dust",
            bpm: 174,
            key: "5A",
            quality: "HiFi / FLAC",
            duration: 210,
            genre: "Drum & Bass",
            coverArtUrl: "https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=300&q=80",
            streamUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3"
        }
    ]

    Connections {
        target: Mixxx.StreamingManager

        function onDownloadProgress(trackId, progress, bytesReceived, bytesTotal) {
            var updated = Object.assign({}, root.downloadProgressMap);
            updated[trackId] = progress;
            root.downloadProgressMap = updated;
        }

        function onDownloadFinished(trackId, localPath, targetDeck, autoPlay) {
            var updated = Object.assign({}, root.downloadProgressMap);
            delete updated[trackId];
            root.downloadProgressMap = updated;
            root.loginStatusText = "✔ Pista cargada con éxito en " + (targetDeck === "[Channel1]" ? "DECK 1" : "DECK 2");
        }

        function onAudiusSearchFinished(success, tracks, errorString) {
            root.isSearchingOnline = false;
            if (success) {
                root.searchResults = tracks || [];
                root.searchResultsCount = tracks ? tracks.length : 0;
                if (tracks && tracks.length > 0) {
                    root.loginStatusText = "✔ " + tracks.length + " temas encontrados para '" + root.searchQuery + "'";
                } else {
                    root.loginStatusText = "No se encontraron temas para '" + root.searchQuery + "'";
                }
            } else {
                root.searchResults = [];
                root.searchResultsCount = 0;
                root.loginStatusText = "Error de búsqueda: " + errorString;
            }
        }

        function onDownloadFailed(trackId, errorMessage) {
            var updated = Object.assign({}, root.downloadProgressMap);
            delete updated[trackId];
            root.downloadProgressMap = updated;
            root.loginStatusText = "❌ Error al descargar pista de TIDAL: " + errorMessage;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ================= TIDAL HEADER & STATUS =================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            color: "#0a1318"
            border.color: "#00ffff44"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "🌊 TIDAL DJ"
                    color: "#00ffff"
                    font.bold: true
                    font.pixelSize: 15
                    font.letterSpacing: 2
                }

                Rectangle {
                    Layout.preferredHeight: 22
                    Layout.preferredWidth: 88
                    radius: 3
                    color: "#00363a"
                    border.color: "#00e5ff"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "HIFI PLUS"
                        font.bold: true
                        font.pixelSize: 10
                        color: "#00e5ff"
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: root.loginStatusText
                    color: "#80deea"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

                Rectangle {
                    Layout.preferredHeight: 28
                    Layout.preferredWidth: 150
                    radius: 14
                    color: "#00363a"
                    border.color: "#00e5ff"
                    border.width: 1

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "●"
                            color: "#00e676"
                            font.pixelSize: 10
                        }

                        Text {
                            text: "Streaming Activo"
                            color: "#00e5ff"
                            font.bold: true
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }

        // ================= SEARCH & GENRE FILTER BAR =================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            color: "#10161d"
            border.color: "#1e2936"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34

                    TextField {
                        id: searchInput
                        anchors.fill: parent
                        placeholderText: "🔍 Buscar en TIDAL (canción, artista, DJ mix, remix)..."
                        color: "#ffffff"
                        font.pixelSize: 12
                        rightPadding: clearSearchBtn.visible ? 30 : 8
                        background: Rectangle {
                            color: "#18222d"
                            radius: 4
                            border.color: searchInput.activeFocus ? "#00ffff" : "#283544"
                            border.width: 1
                        }
                        onTextChanged: {
                            root.searchQuery = text.toLowerCase().trim();
                            searchDebounceTimer.restart();
                        }
                    }

                    Text {
                        id: clearSearchBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✕"
                        color: "#90a4ae"
                        font.pixelSize: 13
                        font.bold: true
                        visible: searchInput.text.length > 0
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            onClicked: {
                                searchInput.text = "";
                                root.searchQuery = "";
                                root.searchResults = [];
                                root.searchResultsCount = 0;
                            }
                        }
                    }
                }

                Repeater {
                    model: ["Todos", "Electronic", "Tech House", "Drum & Bass", "Latin Club"]

                    Skin.Button {
                        Layout.preferredHeight: 32
                        Layout.preferredWidth: 95
                        activeColor: "#00ffff"
                        backgroundColor: (root.activeGenre === modelData || (modelData === "Todos" && root.activeGenre === "")) ? "#006064" : "#1a222c"
                        normalColor: (root.activeGenre === modelData || (modelData === "Todos" && root.activeGenre === "")) ? "#00ffff" : "#90a4ae"
                        font.bold: true
                        font.pixelSize: 11
                        text: modelData

                        onClicked: {
                            root.activeGenre = (modelData === "Todos") ? "" : modelData;
                        }
                    }
                }
            }
        }

        // ================= TRACK LIST =================
        ListView {
            id: trackListView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4

            model: {
                var _count = root.searchResultsCount;
                if (root.searchQuery !== "") {
                    var localMatches = root.tidalCatalogue.filter(function(t) {
                        return t.title.toLowerCase().indexOf(root.searchQuery) !== -1 ||
                               t.artist.toLowerCase().indexOf(root.searchQuery) !== -1;
                    });
                    if (root.searchResults && root.searchResults.length > 0) {
                        return localMatches.concat(root.searchResults);
                    }
                    return localMatches;
                }
                var list = root.tidalCatalogue;
                if (root.activeGenre !== "") {
                    list = list.filter(function(t) { return t.genre === root.activeGenre; });
                }
                return list;
            }

            delegate: Rectangle {
                id: trackCard
                width: trackListView.width
                height: 58
                radius: 4
                color: index % 2 === 0 ? "#121720" : "#161d27"
                border.color: isDownloading ? "#00ffff" : "#212b38"
                border.width: 1

                readonly property var trackData: modelData
                readonly property bool isDownloading: root.downloadProgressMap[trackData.id] !== undefined
                readonly property real progressVal: isDownloading ? root.downloadProgressMap[trackData.id] : 0

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 10

                    // Cover Art
                    Rectangle {
                        Layout.preferredHeight: 44
                        Layout.preferredWidth: 44
                        radius: 4
                        color: "#0a1318"
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: trackData.coverArtUrl || ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "🌊"
                            font.pixelSize: 16
                        }
                    }

                    // Title, Artist & Album
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        RowLayout {
                            spacing: 6
                            Text {
                                text: trackData.title || qsTr("Sin título")
                                color: "#ffffff"
                                font.bold: true
                                font.pixelSize: 13
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                Layout.preferredHeight: 16
                                Layout.preferredWidth: 58
                                radius: 2
                                color: "#004d40"
                                border.color: "#00e5ff"
                                border.width: 1
                                Text {
                                    anchors.centerIn: parent
                                    text: trackData.quality || "HiFi / FLAC"
                                    color: "#80deea"
                                    font.bold: true
                                    font.pixelSize: 8
                                }
                            }
                        }

                        RowLayout {
                            spacing: 8
                            Text {
                                text: (trackData.artist || qsTr("Artista")) + (trackData.album ? " • " + trackData.album : "")
                                color: "#80deea"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                            Text {
                                text: trackData.genre || "Streaming"
                                color: "#00ffff"
                                font.pixelSize: 10
                            }
                        }
                    }

                    // BPM & Musical Key
                    Rectangle {
                        visible: !Theme.hideAids
                        Layout.preferredHeight: 34
                        Layout.preferredWidth: 70
                        radius: 4
                        color: "#081b24"
                        border.color: "#00ffff44"
                        border.width: 1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 0
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: (trackData.bpm ? trackData.bpm : 126) + " BPM"
                                color: "#ffffff"
                                font.bold: true
                                font.pixelSize: 11
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: trackData.key || "8A"
                                color: "#00ffff"
                                font.bold: true
                                font.pixelSize: 9
                            }
                        }
                    }

                    // Duration
                    Text {
                        text: {
                            var dur = trackData.duration || 180;
                            var m = Math.floor(dur / 60);
                            var s = dur % 60;
                            return m + ":" + (s < 10 ? "0" : "") + s;
                        }
                        color: "#90a4ae"
                        font.pixelSize: 11
                    }

                    // Deck 1 Load Button
                    Skin.Button {
                        Layout.preferredHeight: 36
                        Layout.preferredWidth: 84
                        activeColor: "#64b5f6"
                        backgroundColor: isDownloading ? "#374151" : "#1565c0"
                        normalColor: "#ffffff"
                        font.bold: true
                        font.pixelSize: 11
                        enabled: !isDownloading
                        text: isDownloading ? (Math.round(progressVal * 100) + "%") : "◀ DECK 1"

                        onClicked: {
                            root.loginStatusText = "Descargando " + trackData.title + " en DECK 1...";
                            Mixxx.StreamingManager.downloadAndLoad(
                                trackData.streamUrl,
                                trackData.service || "tidal",
                                trackData.id,
                                trackData.title,
                                trackData.artist,
                                "[Channel1]",
                                false
                            );
                        }
                    }

                    // Deck 2 Load Button
                    Skin.Button {
                        Layout.preferredHeight: 36
                        Layout.preferredWidth: 84
                        activeColor: "#ffb74d"
                        backgroundColor: isDownloading ? "#374151" : "#e65100"
                        normalColor: "#ffffff"
                        font.bold: true
                        font.pixelSize: 11
                        enabled: !isDownloading
                        text: isDownloading ? (Math.round(progressVal * 100) + "%") : "DECK 2 ▶"

                        onClicked: {
                            root.loginStatusText = "Descargando " + trackData.title + " en DECK 2...";
                            Mixxx.StreamingManager.downloadAndLoad(
                                trackData.streamUrl,
                                trackData.service || "tidal",
                                trackData.id,
                                trackData.title,
                                trackData.artist,
                                "[Channel2]",
                                false
                            );
                        }
                    }
                }

                // Download Progress bar across bottom
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    height: 3
                    visible: isDownloading
                    width: parent.width * Math.max(0.05, progressVal)
                    color: "#00ffff"
                }
            }

            // Searching indicator
            Item {
                anchors.centerIn: parent
                visible: root.isSearchingOnline
                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8
                    BusyIndicator {
                        Layout.alignment: Qt.AlignHCenter
                        running: root.isSearchingOnline
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Buscando '" + root.searchQuery + "' en streaming..."
                        color: "#00ffff"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }
            }

            // Empty state message
            Text {
                anchors.centerIn: parent
                visible: !root.isSearchingOnline && root.searchQuery !== "" && trackListView.count === 0
                text: "No se encontraron canciones para '" + root.searchQuery + "'"
                color: "#90a4ae"
                font.pixelSize: 13
            }
        }
    }
}
