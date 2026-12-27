import QtQuick

Column {
    id: field

    property alias text: input.text
    property alias input: input
    property string hint: ""
    property string error: ""
    property string note: ""
    property bool secret: false
    property bool busy: false

    signal accepted

    width: parent?.width ?? 0
    spacing: Look.gap

    Rectangle {
        width: parent.width
        height: Look.rowHeight
        radius: Look.radius
        opacity: field.busy ? 0.4 : 1
        color: field.error !== "" ? Qt.alpha(Look.danger, 0.15) : input.activeFocus ? Look.press : Look.hover

        Behavior on color {
            ColorAnimation {
                duration: Look.fade
            }
        }

        Label {
            x: Look.gap
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - Look.gap * 2
            visible: input.text === ""
            color: Look.quiet
            text: field.hint
        }

        TextInput {
            id: input

            anchors.fill: parent
            anchors.leftMargin: Look.gap
            anchors.rightMargin: Look.gap
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            activeFocusOnTab: true
            readOnly: field.busy
            echoMode: field.secret ? TextInput.Password : TextInput.Normal
            passwordCharacter: "•"
            color: Look.text
            selectionColor: Look.track
            selectedTextColor: Look.text
            font.family: Look.font
            font.pixelSize: Look.body.size
            onAccepted: field.accepted()
        }
    }

    Label {
        x: Look.gap
        width: parent.width - Look.gap * 2
        visible: text !== ""
        kind: "caption"
        wrapMode: Text.Wrap
        text: field.error || field.note
        color: field.error !== "" ? Look.danger : Look.quiet
    }
}
