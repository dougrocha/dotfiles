pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.Components
import qs.Constants
import qs.Kit
import qs.Services

Card {
    id: card

    readonly property var request: PolkitService.request

    function focusField(): void {
        Qt.callLater(() => field.input.forceActiveFocus());
    }

    function reset(): void {
        field.text = "";
        focusField();
    }

    function submit(): void {
        if (!PolkitService.canSubmit)
            return;
        field.input.forceActiveFocus();
        PolkitService.submit(field.text);
        field.text = "•".repeat(field.text.length);
    }

    height: implicitHeight
    Keys.onEscapePressed: PolkitService.cancel()

    SizeMotion on height {}

    Connections {
        target: PolkitService

        function onRequestStarted() {
            card.reset();
        }

        function onInputReset() {
            card.reset();
        }

        function onAttemptFailed() {
            card.reset();
        }

        function onActiveChanged() {
            field.text = "";
        }
    }

    Column {
        width: parent.width
        spacing: Look.gap / 2

        Label {
            kind: "title"
            text: "Allow changes?"
        }

        Label {
            width: parent.width
            wrapMode: Text.Wrap
            maximumLineCount: 3
            color: Look.quiet
            text: card.request.title
        }

        Label {
            width: parent.width
            visible: text !== ""
            kind: "caption"
            wrapMode: Text.WrapAnywhere
            maximumLineCount: 2
            text: card.request.command
        }
    }

    Column {
        width: parent.width
        visible: PolkitService.canChooseIdentity

        Repeater {
            model: ScriptModel {
                values: card.request.identities
                objectProp: "key"
            }

            delegate: ListRow {
                required property var modelData

                icon: modelData.isGroup ? PhosphorIcons.users : PhosphorIcons.user
                label: modelData.name
                on: modelData.key === card.request.selected
                onTapped: {
                    PolkitService.selectIdentity(modelData.key);
                    card.focusField();
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Look.pad

        Field {
            id: field

            hint: PolkitService.hint
            secret: !card.request.responseVisible
            busy: PolkitService.submitted
            error: PolkitService.status?.error && (text === "" || !PolkitService.canSubmit) ? PolkitService.status.text : ""
            note: PolkitService.status?.error ? "" : PolkitService.status?.text ?? ""
            onAccepted: card.submit()
        }

        Row {
            anchors.right: parent.right
            spacing: Look.gap

            Button {
                label: "Cancel"
                onTapped: PolkitService.cancel()
            }

            Button {
                label: PolkitService.submitted ? "Checking…" : "Allow"
                main: true
                enabled: PolkitService.canSubmit
                onTapped: card.submit()
            }
        }
    }
}
