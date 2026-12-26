import QtQuick

Rectangle {
    id: line

    property real value: 0
    property color ink: Look.text

    implicitHeight: Look.line
    radius: height / 2
    color: Look.track

    Rectangle {
        width: parent.width * line.value
        height: parent.height
        radius: height / 2
        color: line.ink
    }
}
