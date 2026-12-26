import QtQuick
import qs.Kit

Rectangle {
    property alias text: label.text

    implicitWidth: label.implicitWidth + Look.gap * 2
    implicitHeight: label.implicitHeight + Look.gap
    radius: Look.small
    color: Look.menu

    Label {
        id: label

        anchors.centerIn: parent
    }
}
