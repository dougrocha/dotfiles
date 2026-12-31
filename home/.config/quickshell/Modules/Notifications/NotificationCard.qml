pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.Components
import qs.Constants
import qs.Kit
import qs.Services
import "NotificationFormat.js" as NotificationFormat

Card {
    id: card

    required property var modelData

    readonly property string title: modelData?.summary ?? ""
    readonly property string app: NotificationService.appDisplayName(modelData?.appName ?? "")
    readonly property real progress: modelData?.progress ?? -1
    readonly property bool failed: modelData?.urgency === NotificationUrgency.Critical
    readonly property var actions: (modelData?.actions ?? []).filter(a => a.identifier !== "default")
    readonly property var menuActions: actions.filter(a => isSettingsAction(a))
    readonly property var buttonActions: actions.filter(a => a.text !== "" && !isSettingsAction(a))
    readonly property bool hasDefaultAction: (modelData?.actions ?? []).some(a => a.identifier === "default")
    property bool menuExpanded: false

    function isSettingsAction(a: var): bool {
        return /^\s*settings\s*$/i.test(a.text);
    }

    height: implicitHeight
    color: failed ? Qt.tint(Look.surface, Qt.alpha(Look.danger, 0.1)) : Look.surface

    HoverHandler {
        id: hover

        parent: card
    }

    TapHandler {
        parent: card
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: (eventPoint, button) => {
            const moved = Math.hypot(eventPoint.position.x - eventPoint.pressPosition.x, eventPoint.position.y - eventPoint.pressPosition.y);
            if (toolsHover.hovered || menuHover.hovered || buttonsHover.hovered || moved > Application.styleHints.startDragDistance)
                return;
            if (card.menuExpanded)
                card.menuExpanded = false;
            else if (button === Qt.RightButton || !card.hasDefaultAction)
                NotificationService.dismiss(card.modelData.id);
            else
                NotificationService.invokeAction(card.modelData.id, "default");
        }
    }

    Column {
        width: parent.width
        spacing: Look.gap

        Item {
            width: parent.width
            height: heading.implicitHeight

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: card.failed
                text: PhosphorIcons.warningCircle
                color: Look.danger
            }

            IconImage {
                id: appIcon

                readonly property string name: card.modelData?.appIcon || DesktopEntries.heuristicLookup(card.modelData?.appName ?? "")?.icon || ""
                readonly property string path: name ? Quickshell.iconPath(name, true) : ""

                anchors.verticalCenter: parent.verticalCenter
                visible: !card.failed && path !== ""
                implicitSize: Look.icon
                source: path
                mipmap: true
            }

            Label {
                id: heading

                anchors.left: parent.left
                anchors.right: appName.left
                anchors.leftMargin: card.failed || appIcon.visible ? Look.icon + Look.gap : 0
                anchors.rightMargin: Look.gap
                kind: "title"
                maximumLineCount: 1
                text: card.title || card.app
            }

            Label {
                id: appName

                anchors.right: time.left
                anchors.rightMargin: Look.gap * 2
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, card.width / 3)
                kind: "caption"
                maximumLineCount: 1
                text: card.title === "" ? "" : card.app
            }

            Label {
                id: time

                anchors.right: tools.left
                anchors.rightMargin: tools.width > 0 ? Look.gap : 0
                anchors.verticalCenter: parent.verticalCenter
                kind: "caption"
                text: NotificationFormat.relativeTime(card.modelData?.timestamp ?? Date.now())
            }

            Row {
                id: tools

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Look.gap

                HoverHandler {
                    id: toolsHover
                }

                Symbol {
                    visible: hover.hovered
                    text: PhosphorIcons.x
                    onTapped: NotificationService.dismiss(card.modelData.id)
                }

                Symbol {
                    visible: card.menuActions.length > 0
                    text: PhosphorIcons.caretDown
                    rotation: card.menuExpanded ? 180 : 0
                    onTapped: card.menuExpanded = !card.menuExpanded

                    Behavior on rotation {
                        NumberAnimation {
                            duration: Look.fade
                        }
                    }
                }
            }
        }

        Column {
            visible: card.menuExpanded
            width: parent.width

            HoverHandler {
                id: menuHover
            }

            Repeater {
                model: card.menuActions

                ListRow {
                    required property var modelData

                    icon: PhosphorIcons.gear
                    label: modelData.text
                    onTapped: {
                        NotificationService.invokeAction(card.modelData.id, modelData.identifier);
                        card.menuExpanded = false;
                    }
                }
            }
        }

        Label {
            width: parent.width
            visible: text !== ""
            text: NotificationFormat.styledBody(card.modelData?.body ?? "", Look.accent)
            textFormat: Text.StyledText
            color: Look.quiet
            wrapMode: Text.Wrap
            maximumLineCount: 3
            onLinkActivated: link => NotificationFormat.openBodyLink(link)
        }

        Line {
            width: parent.width
            visible: card.progress >= 0
            value: Math.max(0, card.progress)
        }

        Row {
            id: buttons

            width: parent.width
            topPadding: Look.gap / 2
            spacing: Look.gap
            visible: card.buttonActions.length > 0

            HoverHandler {
                id: buttonsHover
            }

            Repeater {
                model: card.buttonActions

                Button {
                    required property var modelData

                    width: (buttons.width - Look.gap * (card.buttonActions.length - 1)) / card.buttonActions.length
                    label: modelData.text
                    onTapped: NotificationService.invokeAction(card.modelData.id, modelData.identifier)
                }
            }
        }
    }
}
