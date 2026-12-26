import QtQuick
import qs.Components
import qs.Constants
import qs.Services

Rectangle {
    id: bubble

    property var record: null
    property bool revealed: true

    readonly property bool shown: record !== null && revealed
    property var shownRecord: record
    readonly property string shownKind: shownRecord?.kind ?? ""

    onRecordChanged: if (record)
        shownRecord = record

    width: Theme.island.compactHeight
    height: Theme.island.compactHeight
    radius: height / 2
    color: Theme.colors.surface
    opacity: shown ? 1 : 0
    scale: shown ? 1 : Theme.motion.scaleFrom
    visible: opacity > 0

    ContentFade on opacity {}

    SpringMotion on scale {
        epsilon: 0.005
    }

    Text {
        anchors.centerIn: parent
        visible: bubble.shownKind === "posted"
        text: bubble.shownRecord?.glyph || PhosphorIcons.circle
        color: IslandActivities.toneColor(bubble.shownRecord?.tone ?? "")
        font.family: Theme.font.icon
        font.pixelSize: Theme.icon.xs
    }

    RecordingDot {
        anchors.centerIn: parent
        visible: bubble.shownKind === "recording"
        pulsing: bubble.visible && bubble.shownKind === "recording"
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
        enabled: bubble.shown
        onTapped: IslandService.tapped(bubble.record)
    }
}
