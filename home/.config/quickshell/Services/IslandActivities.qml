pragma Singleton
import QtQuick
import Quickshell
import qs.Constants

Singleton {
    id: root

    property var records: []
    property var _dismissed: []
    readonly property var newestAlert: records.find(r => r.alert) ?? null
    readonly property var ongoing: records.filter(r => !r.alert && !root._dismissed.includes(r.id))
    readonly property bool alerting: newestAlert !== null
    readonly property bool announcing: announceTimer.running

    readonly property int _alertPriority: 95
    readonly property int _maxRecords: 12
    readonly property var _tones: ["accent", "neutral", "danger"]

    function alert(id: string, icon: string, text: string, seconds: real, progress: real): void {
        root._upsert({
            id: id,
            icon: icon,
            text: text,
            seconds: seconds,
            progress: progress,
            alert: true
        });
    }

    function post(id: string, icon: string, text: string, priority: int, seconds: real, progress: real): void {
        root._upsert({
            id: id,
            icon: icon,
            text: text,
            priority: priority,
            seconds: seconds,
            progress: progress,
            alert: false
        });
    }

    function clear(id: string): void {
        root._dismissed = root._dismissed.filter(d => d !== id);
        root._store(root.records.filter(r => r.id !== id));
    }

    function dismiss(id: string): void {
        const record = root.records.find(r => r.id === id);
        if (!record)
            return;
        if (!record.alert && id.startsWith("ext:"))
            root._dismissed = [id, ...root._dismissed.filter(d => d !== id)].slice(0, root._maxRecords);
        root._store(root.records.filter(r => r.id !== id));
    }

    function has(id: string, withProgress: bool): bool {
        return root.records.some(r => r.id === id && (!withProgress || r.progress >= 0));
    }

    function toneColor(tone: string): color {
        if (tone === "danger")
            return Theme.danger;
        if (tone === "neutral")
            return Theme.text.secondary;
        return Theme.accent;
    }

    function _upsert(spec) {
        const old = root.records.find(r => r.id === spec.id);
        const now = Date.now();
        if (spec.alert)
            root._dismissed = root._dismissed.filter(d => d !== spec.id);
        const record = {
            id: spec.id,
            alert: spec.alert,
            glyph: root._glyph(spec.icon ?? ""),
            text: String(spec.text ?? "").slice(0, 120),
            tone: root._tones.includes(spec.tone) ? spec.tone : "accent",
            progress: spec.progress >= 0 ? Math.min(1, spec.progress) : -1,
            priority: spec.alert ? root._alertPriority : spec.priority,
            since: spec.alert || !old ? now : old.since,
            until: spec.seconds > 0 ? now + spec.seconds * 1000 : 0
        };
        root._store([record, ...root.records.filter(r => r.id !== spec.id)]);
    }

    function _store(list) {
        const kept = list.slice();
        while (kept.length > root._maxRecords)
            kept.splice(root._weakest(kept), 1);
        root.records = kept.sort((a, b) => b.since - a.since);
        root._schedule();
    }

    function _weakest(list) {
        const hidden = list.findIndex(r => root._dismissed.includes(r.id));
        if (hidden >= 0)
            return hidden;
        const external = list.filter(r => r.id.startsWith("ext:"));
        const pool = external.length > 0 ? external : list;
        const weakest = pool.reduce((w, r) => r.priority < w.priority || (r.priority === w.priority && r.since < w.since) ? r : w);
        return list.indexOf(weakest);
    }

    function _schedule() {
        const deadlines = root.records.filter(r => r.until > 0).map(r => r.until);
        if (deadlines.length === 0) {
            expiry.stop();
            return;
        }
        expiry.interval = Math.max(1, Math.min(...deadlines) - Date.now());
        expiry.restart();
    }

    function _glyph(icon) {
        const name = String(icon);
        if (name === "")
            return "";
        if (typeof PhosphorIcons[name] === "string")
            return PhosphorIcons[name];
        return [...name].length === 1 ? name : "";
    }

    Timer {
        id: expiry
        onTriggered: {
            const now = Date.now();
            root._store(root.records.filter(r => r.until === 0 || r.until > now));
        }
    }

    Timer {
        id: announceTimer
        interval: 3000
    }
}
