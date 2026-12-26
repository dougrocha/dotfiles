pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var activities: {
        const alert = IslandActivities.newestAlert;
        const list = alert ? [alert, ...IslandActivities.ongoing] : IslandActivities.ongoing.slice();
        return list.sort((a, b) => b.priority - a.priority || b.since - a.since || (a.id < b.id ? -1 : 1));
    }

    readonly property var current: activities[0] ?? null
    readonly property var bubble: activities.find(a => a.id !== current?.id) ?? null

    readonly property bool hasContent: current !== null
    readonly property bool revealed: (BarService.revealed && hasContent) || IslandActivities.alerting || IslandActivities.announcing

    function tapped(record: var): void {
        if (record)
            IslandActivities.dismiss(record.id);
    }
}
