import QtQuick
import qs.Constants

Item {
    property var record: null

    implicitWidth: posted.implicitWidth
    width: implicitWidth
    height: Theme.island.lineHeight

    CompactPosted {
        id: posted

        anchors.verticalCenter: parent.verticalCenter
        shown: parent.record !== null
        record: parent.record
    }
}
