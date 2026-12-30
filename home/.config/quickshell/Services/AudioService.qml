pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.Constants
import "../Constants/MathUtil.js" as MathUtil

Singleton {
    id: root

    readonly property var nodes: Pipewire.nodes.values.reduce((acc, node) => {
        if (!node.isStream) {
            if (node.isSink)
                acc.sinks.push(node);
            else if (node.audio)
                acc.sources.push(node);
        } else if (node.isSink && node.audio) {
            acc.streams.push(node);
        } else if (node.audio) {
            acc.captures.push(node);
        }
        return acc;
    }, {
        sources: [],
        sinks: [],
        streams: [],
        captures: []
    })

    readonly property var sinks: nodes.sinks
    readonly property var sources: nodes.sources
    readonly property var visibleSinks: nodes.sinks.filter(node => !isHidden(node))
    readonly property var visibleSources: nodes.sources.filter(node => !isHidden(node))
    readonly property var streams: nodes.streams
    readonly property var captures: nodes.captures

    readonly property bool micInUse: Pipewire.linkGroups.values.some(group => {
        const target = group.target;
        const source = group.source;
        if (!target || !source || !target.isStream || target.isSink || source.isSink)
            return false;
        return !root._micExempt(target);
    })

    readonly property var _micExemptNames: ["hex"]
    readonly property var _micExemptBinaries: ["gpu-screen-recorder"]

    function _micExempt(stream) {
        const name = stream.properties?.["application.name"] ?? "";
        const binary = getStreamBinary(stream);
        return root._micExemptNames.includes(name) || root._micExemptBinaries.some(app => binary.includes(app));
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0

    readonly property bool sourceMuted: source?.audio?.muted ?? false
    readonly property real sourceVolume: source?.audio?.volume ?? 0

    function setVolume(newVolume) {
        setStreamVolume(sink, newVolume, 1);
    }

    function setSourceVolumeValue(newVolume) {
        setStreamVolume(source, newVolume, 1);
    }

    function toggleMute() {
        if (sink?.ready && sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    function toggleSourceMute() {
        if (source?.ready && source?.audio) {
            source.audio.muted = !source.audio.muted;
        }
    }

    function toggleNodeMute(node) {
        if (node?.ready && node?.audio)
            node.audio.muted = !node.audio.muted;
    }

    readonly property var playingSinkIds: Pipewire.linkGroups.values.reduce((acc, group) => {
        const from = group.source;
        const to = group.target;
        if (from && to && from.isStream && to.isSink && !to.isStream && acc.indexOf(to.id) === -1)
            acc.push(to.id);
        return acc;
    }, [])

    function playsBesideDefault(node) {
        return !!node && node.id !== sink?.id && playingSinkIds.indexOf(node.id) !== -1;
    }

    property var pins: ({})

    function readPin(line) {
        const match = line.match(/^(update|remove): id:(\d+) (?:all keys|key:'target\.object'(?: value:'(-?\d+)')?)/);
        if (!match)
            return;
        if (match[1] === "update" && match[3] !== "-1")
            pins[match[2]] = match[3];
        else
            delete pins[match[2]];
        pinsChanged();
    }

    Process {
        command: ["pw-metadata", "-m"]
        running: true
        stdout: SplitParser {
            onRead: line => root.readPin(line)
        }
    }

    function getGroupTarget(group) {
        const serial = pins[group.streams[0]?.id];
        if (serial === undefined)
            return null;
        return sinks.find(node => node.properties?.["object.serial"] === serial) ?? null;
    }

    function setGroupTarget(group, target) {
        const serial = target?.properties?.["object.serial"] ?? "";
        if (target && serial === "")
            return;
        const script = 'serial=$1; shift; for id; do if [ -n "$serial" ]; then pw-metadata "$id" target.object "$serial" Spa:Id; else pw-metadata -d "$id" target.node; pw-metadata -d "$id" target.object; fi; done';
        Quickshell.execDetached(["sh", "-c", script, "sh", serial, ...group.streams.map(stream => String(stream.id))]);
    }

    function isHidden(node) {
        if (!node || !node.name)
            return false;
        if (sink && node.id === sink.id)
            return false;
        if (source && node.id === source.id)
            return false;
        const hidden = node.isSink ? SettingsService.audio.outputs.hidden : SettingsService.audio.inputs.hidden;
        return !!hidden && hidden.indexOf(node.name) !== -1;
    }

    function setAudioSink(newSink) {
        Pipewire.preferredDefaultAudioSink = newSink;
    }

    function setAudioSource(newSource) {
        Pipewire.preferredDefaultAudioSource = newSource;
    }

    function setStreamVolume(stream, newVolume, max = 1.5) {
        if (stream?.ready && stream?.audio) {
            stream.audio.muted = false;
            stream.audio.volume = MathUtil.clamp(newVolume, 0, max);
        }
    }

    function getStreamVolume(stream) {
        return stream?.audio?.volume ?? 0;
    }

    function getStreamMuted(stream) {
        return !!stream?.audio?.muted;
    }

    function shortLabel(node) {
        if (!node)
            return "Unknown";
        var desc = (node.description || node.nickname || node.name || "Unknown").trim();

        var bracket = desc.match(/\[([^\]]+)\]\s*$/);
        if (bracket)
            return bracket[1].trim();

        var paren = desc.match(/\(([^)]+)\)\s*$/);
        if (paren && !/gen\.?$/i.test(paren[1])) {
            var tag = paren[1].toUpperCase();
            if (tag === "IEC958")
                return "Digital (S/PDIF)";

            if (tag === "HDMI" && node.nickname)
                return node.nickname;
            return tag;
        }

        desc = desc.replace(/\s*\(\d+(?:st|nd|rd|th)\s+gen\.?\)/i, "");

        var portMatch = desc.match(/^(.*?)\s+Input\s+\d+\s+(.+)$/i);
        if (portMatch)
            return portMatch[1].trim() + " (" + portMatch[2].trim() + ")";

        var outMatch = desc.match(/^(.*?)\s+(Headphones\s*\/\s*Line[\w\s-]*|Line Out|Speakers)$/i);
        if (outMatch)
            return outMatch[1].trim();

        return desc;
    }

    function speakerGlyph(volume: real, muted: bool): string {
        if (muted || volume <= 0)
            return PhosphorIcons.speakerSlash;
        if (volume < 0.34)
            return PhosphorIcons.speakerNone;
        if (volume < 0.67)
            return PhosphorIcons.speakerLow;
        return PhosphorIcons.speakerHigh;
    }

    function deviceIcon(node) {
        if (!node)
            return PhosphorIcons.speakerHigh;

        const name = (node.name || "").toLowerCase();
        const desc = (node.description || node.nickname || "").toLowerCase();

        if (name.includes("bluez") || desc.includes("headset") || desc.includes("headphone"))
            return PhosphorIcons.headphones;
        if (name.startsWith("airplay"))
            return PhosphorIcons.speakerHifi;
        if (name.includes("hdmi") || desc.includes("hdmi"))
            return PhosphorIcons.monitor;
        if (/webcam|camera/.test(desc))
            return PhosphorIcons.videoCamera;

        return node.isSink ? PhosphorIcons.speakerHigh : PhosphorIcons.microphone;
    }

    function getStreamBinary(stream) {
        if (!stream || !stream.properties)
            return "";
        const binary = stream.properties["application.process.binary"] ?? "";
        return binary.replace(/\s*\(deleted\)$/, "");
    }

    function getStreamPid(stream) {
        return stream?.properties?.["application.process.id"] ?? "";
    }

    function isSharedRuntime(binary) {
        return /^electron\d*$/.test(binary);
    }

    property var appNames: ({})

    readonly property var unresolvedPids: streams.reduce((acc, stream) => {
        const pid = getStreamPid(stream);
        if (pid !== "" && appNames[pid] === undefined && isSharedRuntime(getStreamBinary(stream)) && acc.indexOf(pid) === -1)
            acc.push(pid);
        return acc;
    }, [])

    function rememberAppName(pid, cmdline) {
        const match = cmdline.match(/--user-data-dir=([^\0]+)/);
        appNames[pid] = match ? match[1].replace(/\/+$/, "").split("/").pop() : "";
        appNamesChanged();
    }

    Instantiator {
        model: root.unresolvedPids

        delegate: FileView {
            required property var modelData

            path: "/proc/" + modelData + "/cmdline"
            printErrors: false
            onLoaded: root.rememberAppName(modelData, text())
            onLoadFailed: root.rememberAppName(modelData, "")
        }
    }

    function getStreamAppId(stream) {
        const binary = getStreamBinary(stream);
        if (isSharedRuntime(binary))
            return appNames[getStreamPid(stream)] ?? "";
        return binary;
    }

    property var appLookups: ({})

    function lookupFor(appId) {
        if (appLookups[appId] === undefined) {
            const entry = DesktopEntries.byId(appId.toLowerCase());
            appLookups[appId] = {
                name: entry ? entry.name : appId.charAt(0).toUpperCase() + appId.slice(1)
            };
        }
        return appLookups[appId];
    }

    function getStreamName(stream) {
        if (!stream)
            return "Unknown";

        const appId = getStreamAppId(stream);
        if (appId !== "")
            return lookupFor(appId).name;

        return stream.applicationName || stream.description || stream.name || "Unknown Application";
    }

    readonly property var streamGroups: {
        const groups = [];
        const seen = {};
        for (const stream of streams) {
            const key = getStreamPid(stream) || ("node" + stream.id);
            if (seen[key] === undefined) {
                seen[key] = groups.length;
                groups.push({
                    key: key,
                    name: getStreamName(stream),
                    streams: [stream]
                });
            } else {
                groups[seen[key]].streams.push(stream);
            }
        }
        return groups;
    }

    function getGroupVolume(group) {
        return group.streams.reduce((loudest, stream) => Math.max(loudest, getStreamVolume(stream)), 0);
    }

    function getGroupMuted(group) {
        return group.streams.length > 0 && group.streams.every(stream => getStreamMuted(stream));
    }

    function setGroupVolume(group, newVolume) {
        for (const stream of group.streams)
            setStreamVolume(stream, newVolume);
    }

    function toggleGroupMute(group) {
        const muted = !getGroupMuted(group);
        for (const stream of group.streams) {
            if (stream?.ready && stream?.audio)
                stream.audio.muted = muted;
        }
    }

    function groupForApp(names) {
        const wanted = names.filter(name => !!name).map(name => name.toLowerCase());
        const matches = name => !!name && wanted.indexOf(name.toLowerCase()) !== -1;
        return streamGroups.find(group => matches(group.name) || group.streams.some(stream => matches(getStreamAppId(stream)) || matches(stream.properties?.["application.name"]))) ?? null;
    }

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() {
            root.appLookups = ({});
        }
    }

    PwObjectTracker {
        objects: [...root.sinks, ...root.sources, ...root.streams, ...root.captures]
    }
}
