import QtQuick

Item {
    id: symbol

    property string text: ""
    property bool solid: false
    property int size: Look.icon

    signal tapped

    implicitWidth: size
    implicitHeight: Look.rowHeight
    opacity: !enabled ? 0.4 : state === "pressed" ? 0.6 : solid && state === "hover" ? 0.8 : 1
    state: tap.pressed ? "pressed" : hover.hovered ? "hover" : ""
    activeFocusOnTab: enabled
    Keys.onReturnPressed: tapped()
    Keys.onEnterPressed: tapped()
    Keys.onSpacePressed: tapped()

    Rectangle {
        anchors.centerIn: parent
        width: symbol.size + Look.gap
        height: width
        radius: Look.small
        color: symbol.activeFocus ? Look.focus : Qt.alpha(Look.focus, 0)

        Behavior on color {
            ColorAnimation {
                duration: Look.fade
            }
        }
    }

    Icon {
        anchors.centerIn: parent
        text: symbol.text
        solid: symbol.solid
        color: symbol.solid || symbol.state !== "" ? Look.text : Look.quiet
        font.pixelSize: symbol.size
    }

    Item {
        anchors.centerIn: parent
        width: symbol.size + Look.gap
        height: symbol.height

        HoverHandler {
            id: hover
        }

        TapHandler {
            id: tap

            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: symbol.tapped()
        }
    }
}
