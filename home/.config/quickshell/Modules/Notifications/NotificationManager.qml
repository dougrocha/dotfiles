pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Components
import qs.Constants
import qs.Kit
import qs.Services

Variants {
    id: root
    model: Desktop.primaryScreens

    delegate: PanelWindow {
        id: notificationPanel

        required property var modelData
        screen: modelData

        focusable: false
        color: "transparent"

        mask: Region {
            item: NotificationService.popups.length > 0 ? cardColumn : null
        }

        WlrLayershell.namespace: "qs.notification_overlay"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.margins.top: Theme.topBarHeight
        WlrLayershell.margins.right: 5
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        visible: NotificationService.popups.length > 0 && !Visibilities.isOpen(Visibilities.names.notifications)

        anchors {
            top: true
            right: true
        }

        implicitWidth: Look.panelWidth + Theme.space.lg

        implicitHeight: Math.max(1, modelData.height - Theme.topBarHeight)

        Column {
            id: cardColumn
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: Theme.space.lg
            anchors.rightMargin: Theme.space.lg
            width: Look.panelWidth
            spacing: Theme.space.sm

            HoverHandler {
                onHoveredChanged: {
                    if (hovered) {
                        unhoverTimer.stop();
                        NotificationService.pause();
                    } else {
                        unhoverTimer.restart();
                    }
                }
            }

            Timer {
                id: unhoverTimer
                interval: 100
                onTriggered: NotificationService.resume()
            }

            Repeater {
                model: ScriptModel {
                    values: NotificationService.popups
                    objectProp: "id"
                }

                delegate: Item {
                    id: delegateWrapper
                    required property var modelData

                    readonly property bool leaving: modelData?.leaving === true
                    property bool entered: false

                    width: cardColumn.width
                    height: leaving || !entered ? 0 : card.height + card.y
                    clip: true
                    opacity: leaving ? 0 : 1

                    SpringMotion on height {}

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.motion.fast
                            easing.type: Theme.motion.easeExit
                        }
                    }

                    Component.onCompleted: {
                        entered = true;
                        appearAnim.start();
                    }

                    NumberAnimation {
                        id: appearAnim
                        target: delegateWrapper
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: Theme.motion.normal
                        easing.type: Theme.motion.easeStandard
                    }

                    NotificationCard {
                        id: card
                        x: delegateWrapper.entered ? 0 : delegateWrapper.width
                        SpringMotion on x {}
                        y: Theme.space.lg
                        width: delegateWrapper.width
                        modelData: delegateWrapper.modelData
                        enabled: !delegateWrapper.leaving
                    }
                }
            }

            Item {
                width: cardColumn.width
                height: presence.mapped ? morePill.height + Theme.space.sm : 0
                visible: presence.mapped

                SpringMotion on height {}

                Presence {
                    id: presence

                    active: NotificationService.queuedCount > 0
                }

                Rectangle {
                    id: morePill

                    anchors.right: parent.right
                    y: Theme.space.sm
                    width: moreLabel.implicitWidth + Look.gap * 2
                    height: Look.buttonSmall
                    radius: Look.small
                    color: Look.surface
                    opacity: presence.progress
                    scale: presence.scale
                    transformOrigin: Item.Top

                    Label {
                        id: moreLabel

                        anchors.centerIn: parent
                        kind: "caption"
                        text: NotificationService.queuedCount + " more"
                    }
                }
            }
        }
    }
}
