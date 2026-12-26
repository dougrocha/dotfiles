import QtQuick
import qs.Kit

Column {
    id: question

    property string title: ""
    property string action: ""

    signal cancelled
    signal confirmed

    spacing: Look.group
    onVisibleChanged: if (visible)
        cancel.forceActiveFocus()

    Column {
        width: parent.width
        spacing: Look.gap / 2

        Label {
            kind: "title"
            text: question.title
        }

        Label {
            color: Look.quiet
            text: "Open windows will close."
        }
    }

    Row {
        anchors.right: parent.right
        spacing: Look.gap

        Button {
            id: cancel

            label: "Cancel"
            onTapped: question.cancelled()
        }

        Button {
            label: question.action
            main: true
            onTapped: question.confirmed()
        }
    }
}
