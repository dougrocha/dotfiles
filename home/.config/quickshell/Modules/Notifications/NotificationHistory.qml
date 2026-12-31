pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.Components
import qs.Constants
import qs.Kit
import qs.Services
import "NotificationFormat.js" as NotificationFormat

Column {
    id: root

    property var expandedApps: ({})

    readonly property var groups: {
        const map = new Map();
        for (const n of NotificationService.history) {
            const app = NotificationService.appDisplayName(n.appName ?? "");
            if (!map.has(app))
                map.set(app, {
                    app: app,
                    items: []
                });
            map.get(app).items.push(n);
        }
        return [...map.values()];
    }

    function setExpanded(app: string, value: bool): void {
        const next = Object.assign({}, expandedApps);
        next[app] = value;
        expandedApps = next;
    }

    spacing: Look.gap

    Repeater {
        model: ScriptModel {
            values: root.groups
            objectProp: "app"
        }

        delegate: Column {
            id: group

            required property var modelData
            readonly property int count: modelData.items.length
            readonly property bool expanded: root.expandedApps[modelData.app] === true && count > 1

            width: root.width

            ListRow {
                id: heading

                plain: group.count < 2
                icon: PhosphorIcons.appWindow
                label: group.modelData.app
                value: plain ? "" : group.expanded ? "show less" : group.count + " notifications"
                onTapped: root.setExpanded(group.modelData.app, !group.expanded)

                Symbol {
                    visible: heading.state !== "" || heading.activeFocus || activeFocus
                    text: PhosphorIcons.x
                    onTapped: NotificationService.clearApp(group.modelData.app)
                }
            }

            Item {
                x: -Look.gap
                width: parent.width + Look.gap * 2
                height: messages.implicitHeight
                clip: true

                SizeMotion on height {}

                Column {
                    id: messages

                    x: Look.gap
                    width: group.width

                    Repeater {
                        model: ScriptModel {
                            values: group.expanded ? group.modelData.items : group.modelData.items.slice(0, 1)
                            objectProp: "id"
                        }

                        delegate: Message {
                            required property var modelData

                            title: modelData.summary || NotificationFormat.plainBody(modelData.body)
                            body: modelData.summary === "" ? "" : NotificationFormat.styledBody(modelData.body, Look.accent)
                            time: NotificationFormat.relativeTime(modelData.timestamp ?? Date.now())
                            failed: modelData.urgency === NotificationUrgency.Critical
                            onDismissed: NotificationService.removeFromHistory(modelData.id)
                            onLinkActivated: link => NotificationFormat.openBodyLink(link)
                        }
                    }
                }
            }
        }
    }
}
