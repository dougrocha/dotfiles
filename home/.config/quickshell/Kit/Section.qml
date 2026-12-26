import QtQuick

Column {
    id: section

    property string title: ""
    property string empty: ""
    readonly property bool line: title === ""
    default property alias content: rows.data

    width: parent?.width ?? 0
    topPadding: line ? Look.gap / 2 : 0
    spacing: line ? Look.gap : Look.gap / 2

    Label {
        visible: text !== ""
        kind: "caption"
        text: section.title
    }

    Rectangle {
        visible: section.line
        width: parent.width
        height: 1
        color: Look.divider
    }

    Column {
        id: rows

        width: parent.width
    }

    Label {
        visible: section.empty !== "" && rows.implicitHeight === 0
        height: Look.rowHeight
        verticalAlignment: Text.AlignVCenter
        color: Look.quiet
        text: section.empty
    }
}
