pragma ComponentBehavior: Bound

import QtQuick
import qs.Components
import qs.Constants
import qs.Services

Item {
    id: surface

    property bool revealed: true
    property string mode: IslandService.mode
    property string activity: IslandService.activity
    readonly property Item pillItem: pill
    readonly property Item bubbleItem: bubble

    readonly property bool recordingMode: mode === IslandService.modes.recording

    implicitWidth: pill.width
    implicitHeight: pill.y + pill.height

    Rectangle {
        id: pill

        property real cornerRadius: surface.recordingMode ? Theme.radius.hud : Theme.island.compactHeight / 2

        SpringMotion on cornerRadius {}

        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.island.top

        width: compact.implicitWidth + Theme.island.compactPadding
        height: surface.recordingMode ? Theme.island.compactHeight + details.implicitHeight + Theme.island.detailsPadding : Theme.island.compactHeight
        radius: Math.min(height / 2, cornerRadius)
        color: Theme.colors.surface
        clip: true

        SpringMotion on width {}
        SpringMotion on height {}

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            onTapped: IslandService.tapped(IslandService.current)
        }

        IslandCompact {
            id: compact

            anchors.horizontalCenter: parent.horizontalCenter
            y: (Theme.island.compactHeight - height) / 2
            activity: surface.activity
            record: IslandService.current
        }

        IslandRecording {
            id: details

            anchors.top: parent.top
            anchors.topMargin: Theme.island.compactHeight
            anchors.horizontalCenter: parent.horizontalCenter
            shown: surface.recordingMode
        }
    }

    IslandBubble {
        id: bubble

        x: pill.x + pill.width + Theme.space.sm
        y: pill.y
        record: IslandService.bubble
        revealed: surface.revealed
    }
}
