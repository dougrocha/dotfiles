pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property bool recording: StreamingService.isRecordingScreen || StreamingService.isScreenshare

    readonly property var kinds: ({
            recording: "recording",
            posted: "posted"
        })

    readonly property var activities: {
        const list = [];
        if (recording)
            list.push({
                id: "recording",
                kind: kinds.recording,
                priority: 90,
                since: 0
            });
        const alert = IslandActivities.newestAlert;
        if (alert)
            list.push(Object.assign({
                kind: kinds.posted
            }, alert));
        IslandActivities.ongoing.forEach(r => list.push(Object.assign({
                kind: kinds.posted
            }, r)));
        return list.sort((a, b) => b.priority - a.priority || b.since - a.since || (a.id < b.id ? -1 : 1));
    }

    readonly property var current: activities[0] ?? null
    readonly property string activity: current?.kind ?? "idle"
    readonly property var secondary: activities.find(a => a.id !== current?.id) ?? null

    readonly property var modes: ({
            compact: "compact",
            recording: "recording"
        })

    property bool recordingDetails: false
    readonly property string mode: recordingDetails ? modes.recording : modes.compact
    readonly property var bubble: mode === modes.compact ? secondary : null

    readonly property bool hasContent: current !== null || AudioService.micInUse
    readonly property bool revealed: (BarService.revealed && hasContent) || IslandActivities.alerting || IslandActivities.announcing

    onActivityChanged: recordingDetails = false
    onRecordingChanged: if (!recording)
        recordingDetails = false

    function toggleRecordingDetails(): void {
        recordingDetails = recording && !recordingDetails;
    }

    function tapped(record: var): void {
        if (record?.kind === kinds.recording)
            toggleRecordingDetails();
        else if (record?.kind === kinds.posted)
            IslandActivities.dismiss(record.id);
    }
}
