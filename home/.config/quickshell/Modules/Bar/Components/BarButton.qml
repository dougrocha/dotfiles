import QtQuick
import qs.Components
import qs.Constants

Item {
    id: root

    property string label: ""
    property color labelColor: Theme.text.primary
    property bool open: false
    property bool clickable: true
    property real maxWidth: Infinity
    property string tooltipText: ""
    default property alias leading: leadingSlot.data

    signal tapped

    implicitWidth: Math.min(maxWidth, row.implicitWidth + Theme.space.md * 2)
    implicitHeight: Theme.topBarHeight

    BarPlate {
        color: root.open || tap.pressed ? Theme.fill.press : hover.hovered && root.clickable ? Theme.fill.hover : Theme.withAlpha(Theme.fill.hover, 0)
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Theme.space.sm

        Row {
            id: leadingSlot

            anchors.verticalCenter: parent.verticalCenter
            visible: children.length > 0
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, root.maxWidth - Theme.space.md * 2)
            text: root.label
            textFormat: Text.PlainText
            maximumLineCount: 1
            elide: Text.ElideRight
            color: root.labelColor
            font.family: Theme.font.mono
            font.pixelSize: Theme.type.mono.size
            font.weight: Theme.type.mono.weight

            Behavior on color {
                ColorAnimation {
                    duration: Theme.motion.fast
                }
            }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    TapHandler {
        id: tap
        enabled: root.clickable
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: root.tapped()
    }

    Tooltip {
        targetItem: root
        text: root.tooltipText
        hovered: hover.hovered
    }
}
