import QtQuick
import QtQuick.Templates as T

Item {
    id: slider

    property real value: 0
    required property string number
    property bool holding: false
    property bool muted: false
    property bool briefNumber: false
    readonly property alias position: control.value

    signal moved(real value)
    signal released

    implicitHeight: Look.rowHeight
    opacity: enabled ? 1 : 0.4

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: -Look.gap / 2
        anchors.rightMargin: -Look.gap
        radius: Look.radius
        color: control.activeFocus ? Look.focus : Qt.alpha(Look.focus, 0)

        Behavior on color {
            ColorAnimation {
                duration: Look.fade
            }
        }
    }

    T.Slider {
        id: control

        width: parent.width - Math.max(Look.number, label.implicitWidth + Look.gap)
        height: parent.height
        activeFocusOnTab: slider.enabled
        focusPolicy: Qt.TabFocus
        hoverEnabled: true
        stepSize: 0.05
        onMoved: slider.moved(value)
        onPressedChanged: {
            if (!pressed)
                slider.released();
        }

        Binding {
            target: control
            property: "value"
            value: slider.value
            when: !control.pressed && !slider.holding
            restoreMode: Binding.RestoreNone
        }

        background: Item {
            Line {
                property real thickness: control.hovered || control.pressed ? Look.lineHovered : Look.line

                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: thickness
                value: control.position
                ink: slider.muted ? Look.quiet : Look.text

                Behavior on thickness {
                    NumberAnimation {
                        duration: Look.fade
                    }
                }
            }
        }
    }

    Label {
        id: label

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        kind: "value"
        text: slider.number
        opacity: !slider.briefNumber || control.hovered || control.pressed || control.activeFocus ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Look.fade
            }
        }
    }
}
