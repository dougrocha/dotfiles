import QtQuick

Rectangle {
    id: button

    property string label: ""
    property bool danger: false
    property bool main: false
    readonly property color ink: danger ? Look.danger : Look.text

    signal tapped

    implicitWidth: text.implicitWidth + Look.gap * 3
    implicitHeight: Look.rowHeight
    radius: Look.radius
    color: Qt.alpha(ink, (danger || main ? 0.15 : 0.07) + (state === "pressed" ? 0.12 : activeFocus ? 0.09 : state === "hover" ? 0.05 : 0))
    opacity: enabled ? 1 : 0.4
    state: tap.pressed ? "pressed" : hover.hovered ? "hover" : ""
    activeFocusOnTab: enabled
    Keys.onReturnPressed: tapped()
    Keys.onEnterPressed: tapped()
    Keys.onSpacePressed: tapped()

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

        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: button.tapped()
    }

    Label {
        id: text

        anchors.centerIn: parent
        width: Math.min(implicitWidth, parent.width - Look.gap)
        text: button.label
        color: button.ink
    }
}
