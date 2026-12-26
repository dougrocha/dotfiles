pragma ComponentBehavior: Bound

import QtQuick
import qs.Components
import qs.Constants
import qs.Services

Item {
    id: surface

    property bool revealed: true
    readonly property Item pillItem: pill
    readonly property Item bubbleItem: bubble

    implicitWidth: pill.width
    implicitHeight: pill.y + pill.height

    Rectangle {
        id: pill

        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.island.top

        width: compact.implicitWidth + Theme.island.compactPadding
        height: Theme.island.compactHeight
        radius: height / 2
        color: Theme.colors.surface
        clip: true

        SpringMotion on width {}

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
            record: IslandService.current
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
