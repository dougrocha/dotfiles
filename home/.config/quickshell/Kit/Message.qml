import QtQuick
import qs.Constants

Item {
    id: message

    property string title: ""
    property string body: ""
    property string time: ""
    property bool failed: false

    signal dismissed
    signal linkActivated(string link)

    width: parent?.width ?? 0
    implicitHeight: texts.implicitHeight + Look.gap * 2
    activeFocusOnTab: true
    Keys.onDeletePressed: dismissed()

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: -Look.gap
        anchors.rightMargin: -Look.gap
        radius: Look.radius
        color: message.activeFocus ? Look.focus : hover.hovered ? Look.hover : Qt.alpha(Look.hover, 0)

        Behavior on color {
            ColorAnimation {
                duration: Look.fade
            }
        }
    }

    HoverHandler {
        id: hover
    }

    Column {
        id: texts

        y: Look.gap
        width: parent.width
        spacing: Look.tight

        Item {
            width: parent.width
            height: heading.implicitHeight

            Label {
                id: heading

                width: parent.width - when.implicitWidth - Look.gap
                maximumLineCount: 1
                text: message.title
                color: message.failed ? Look.danger : Look.text
            }

            Label {
                id: when

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: !close.visible
                kind: "caption"
                text: message.time
            }

            Symbol {
                id: close

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: hover.hovered || message.activeFocus || activeFocus
                text: PhosphorIcons.x
                onTapped: message.dismissed()
            }
        }

        Label {
            width: parent.width
            visible: text !== ""
            text: message.body
            textFormat: Text.StyledText
            color: Look.quiet
            wrapMode: Text.Wrap
            maximumLineCount: 2
            onLinkActivated: link => message.linkActivated(link)
        }
    }
}
