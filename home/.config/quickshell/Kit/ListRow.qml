import QtQuick
import qs.Constants

Item {
    id: row

    property string icon: ""
    property string label: ""
    property string value: ""
    property bool on: false
    property bool ticked: false
    property bool busy: false
    property bool danger: false
    property bool plain: false
    property alias kind: text.kind
    default property alias control: end.data

    signal tapped

    width: parent?.width ?? 0
    implicitHeight: Look.rowHeight
    opacity: enabled ? 1 : 0.4
    state: plain ? "" : tap.pressed ? "pressed" : hover.hovered ? "hover" : ""
    activeFocusOnTab: enabled && !plain
    Keys.onReturnPressed: tapped()
    Keys.onEnterPressed: tapped()
    Keys.onSpacePressed: tapped()

    Rectangle {
        anchors.centerIn: parent
        width: parent.width + Look.gap * 2
        height: Look.rowHeight
        radius: Look.radius
        color: row.state === "pressed" ? Look.press : row.activeFocus ? Look.focus : row.state === "hover" ? Look.hover : Qt.alpha(Look.hover, 0)

        Behavior on color {
            ColorAnimation {
                duration: Look.fade
            }
        }

        HoverHandler {
            id: hover
        }

        TapHandler {
            id: tap

            enabled: !row.plain
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: row.tapped()
        }

        Item {
            anchors.fill: parent
            anchors.leftMargin: Look.gap
            anchors.rightMargin: Look.gap

            Icon {
                id: glyph

                width: Look.icon
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignHCenter
                text: row.icon
                color: row.danger ? Look.danger : row.on ? Look.accent : Look.quiet

                SequentialAnimation on opacity {
                    running: row.busy
                    loops: Animation.Infinite
                    alwaysRunToEnd: true

                    NumberAnimation {
                        to: 0.4
                        duration: Look.pulse
                    }
                    NumberAnimation {
                        to: 1
                        duration: Look.pulse
                    }
                }
            }

            Label {
                id: text

                anchors.left: parent.left
                anchors.right: end.left
                anchors.leftMargin: row.icon === "" ? 0 : Look.icon + Look.gap
                anchors.rightMargin: Look.gap
                anchors.verticalCenter: parent.verticalCenter
                maximumLineCount: 1
                text: row.label
            }

            Row {
                id: end

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Look.gap

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: text !== ""
                    kind: "value"
                    text: row.value
                    color: row.danger ? Look.danger : Look.quiet
                }

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: row.ticked
                    text: PhosphorIcons.check
                    color: Look.accent
                }
            }
        }
    }
}
