pragma Singleton
import QtQuick
import Quickshell
import qs.Constants

Singleton {
    id: root

    property var lastSeen: ({})

    function changed(key, value) {
        const known = lastSeen[key] !== undefined;
        const differs = lastSeen[key] !== value;
        lastSeen[key] = value;
        return known && differs;
    }

    readonly property var _readySink: AudioService.sink?.ready ? AudioService.sink : null
    readonly property var _readySource: AudioService.source?.ready ? AudioService.source : null

    on_ReadySinkChanged: {
        if (!_readySink)
            return;
        lastSeen["volume"] = AudioService.volume;
        lastSeen["muted"] = AudioService.muted;
    }
    on_ReadySourceChanged: {
        if (_readySource)
            lastSeen["sourceMuted"] = AudioService.sourceMuted;
    }

    property string osdMode: ""
    property real osdLevel: 0
    property bool osdMuted: false
    property string osdLabel: ""
    readonly property bool osdActive: osdTimer.running

    function flashOsd(mode, level, muted, label) {
        osdMode = mode;
        osdLevel = level ?? 0;
        osdMuted = !!muted;
        osdLabel = label ?? "";
        osdTimer.restart();
    }

    Timer {
        id: osdTimer
        interval: 1500
    }

    Connections {
        target: AudioService.sink?.audio ?? null
        function onVolumeChanged() {
            if (root.changed("volume", AudioService.volume) && !Visibilities.isOpen(Visibilities.names.sound))
                root.flashOsd("volume", AudioService.volume, AudioService.muted);
        }
        function onMutedChanged() {
            if (root.changed("muted", AudioService.muted) && !Visibilities.isOpen(Visibilities.names.sound))
                root.flashOsd("volume", AudioService.volume, AudioService.muted);
        }
    }

    Connections {
        target: AudioService.source?.audio ?? null
        function onMutedChanged() {
            if (root.changed("sourceMuted", AudioService.sourceMuted) && !Visibilities.isOpen(Visibilities.names.sound))
                root.flashOsd("mic", AudioService.sourceVolume, AudioService.sourceMuted, AudioService.sourceMuted ? "Muted" : "Live");
        }
    }

    readonly property var mprisPlayer: MprisService.musicPlayer

    readonly property var liveTrack: {
        const player = mprisPlayer;
        const title = player?.trackTitle || "";
        const artist = player?.trackArtist || "";
        const trackId = String(player?.metadata?.["mpris:trackid"] ?? "");
        return {
            key: title === "" ? "" : [player.dbusName || "", trackId, title, artist].join("|"),
            title: title,
            artist: artist,
            album: player?.trackAlbum || "",
            artUrl: player?.trackArtUrl || ""
        };
    }

    property var track: ({
            key: "",
            title: "",
            artist: "",
            album: "",
            artUrl: ""
        })
    property var pendingTrack: null
    property real lastCommitTime: 0

    readonly property bool musicAvailable: track.title !== ""
    readonly property string trackTitle: track.title
    readonly property string trackArtist: track.artist
    readonly property string trackArtUrl: track.artUrl

    onLiveTrackChanged: Qt.callLater(stageTrack)

    function sameTrack(a, b) {
        return a.key === b.key && a.title === b.title && a.artist === b.artist && a.album === b.album && a.artUrl === b.artUrl;
    }

    function stageTrack() {
        const next = liveTrack;
        if (next.title === "") {
            pendingTrack = null;
            artTimeout.stop();
            commitTrack(next);
            return;
        }
        if (sameTrack(next, track)) {
            pendingTrack = null;
            return;
        }
        pendingTrack = next;
        artPreloader.url = next.artUrl;
        artTimeout.restart();
        tryCommitTrack();
    }

    function tryCommitTrack() {
        const next = pendingTrack;
        if (!next)
            return;
        const artSettled = next.artUrl === "" || artPreloader.status === Image.Ready || artPreloader.status === Image.Error;
        if (!artSettled && artTimeout.running)
            return;
        const wait = lastCommitTime + Theme.motion.slow - Date.now();
        if (wait > 0) {
            commitDelay.interval = wait;
            commitDelay.restart();
            return;
        }
        pendingTrack = null;
        artTimeout.stop();
        commitTrack(next);
    }

    function commitTrack(next) {
        if (sameTrack(next, track))
            return;
        track = next;
        lastCommitTime = Date.now();
        announceTrack();
    }

    Image {
        id: artPreloader

        property string url: ""

        source: url
        asynchronous: true
        visible: false
        onStatusChanged: root.tryCommitTrack()
    }

    Timer {
        id: artTimeout
        interval: 1200
        onTriggered: root.tryCommitTrack()
    }

    Timer {
        id: commitDelay
        onTriggered: root.tryCommitTrack()
    }
    readonly property bool isPlaying: mprisPlayer?.isPlaying ?? false
    readonly property bool canSeek: mprisPlayer?.canSeek ?? false
    readonly property bool trackPending: liveTrack.key !== track.key
    readonly property real livePosition: mprisPlayer?.position ?? 0
    readonly property real liveDuration: (mprisPlayer && mprisPlayer.lengthSupported) ? mprisPlayer.length : 0
    property real heldPosition: 0
    property real heldDuration: 0
    readonly property real position: trackPending ? heldPosition : livePosition
    readonly property real duration: trackPending ? heldDuration : liveDuration

    onLivePositionChanged: if (!trackPending)
        heldPosition = livePosition
    onLiveDurationChanged: if (!trackPending)
        heldDuration = liveDuration
    onTrackPendingChanged: if (!trackPending) {
        heldPosition = livePosition;
        heldDuration = liveDuration;
    }

    Timer {
        interval: 250
        repeat: true
        triggeredOnStart: true
        running: Visibilities.isOpen(Visibilities.names.music) && root.isPlaying && root.mprisPlayer !== null
        onTriggered: root.mprisPlayer?.positionChanged()
    }

    readonly property bool songNotif: songNotifTimer.running
    readonly property bool scratchpadOpen: Desktop.isShowing("special:scratchpad")
    property string lastTrackKey: ""

    onScratchpadOpenChanged: if (scratchpadOpen)
        root.dismissSongNotif()

    Component.onCompleted: stageTrack()

    Timer {
        id: songNotifTimer
        interval: 5000
    }

    function announceTrack() {
        const key = root.track.key;
        if (key === "" || key === root.lastTrackKey)
            return;
        const known = root.lastTrackKey !== "";
        root.lastTrackKey = key;

        if (!known || Visibilities.isOpen(Visibilities.names.music) || root.scratchpadOpen)
            return;
        songNotifTimer.restart();
    }

    function dismissSongNotif() {
        songNotifTimer.stop();
    }

    readonly property bool recording: StreamingService.isRecordingScreen || StreamingService.isScreenshare

    readonly property var kinds: ({
            osd: "osd",
            recording: "recording",
            music: "music",
            posted: "posted"
        })

    readonly property var activities: {
        const list = [];
        if (osdActive)
            list.push({
                id: "osd",
                kind: kinds.osd,
                priority: 100,
                since: 0
            });
        if (recording)
            list.push({
                id: "recording",
                kind: kinds.recording,
                priority: 90,
                since: 0
            });
        if (musicAvailable)
            list.push({
                id: "music",
                kind: kinds.music,
                priority: 50,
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
    readonly property var secondary: activities.find(a => a.kind !== kinds.osd && a.id !== current?.id) ?? null

    readonly property var modes: ({
            compact: "compact",
            song: "song",
            music: "music",
            recording: "recording"
        })

    readonly property bool musicOpen: Visibilities.isOpen(Visibilities.names.music)
    property bool recordingDetails: false

    readonly property string mode: {
        if (musicOpen)
            return modes.music;
        if (songNotif && !osdActive)
            return modes.song;
        if (recordingDetails)
            return modes.recording;
        return modes.compact;
    }

    readonly property var bubble: mode === modes.compact && activity !== kinds.osd ? secondary : null

    readonly property bool hasContent: musicOpen || songNotif || current !== null || AudioService.micInUse
    readonly property bool revealed: (BarService.revealed && hasContent) || osdActive || songNotif || IslandActivities.alerting || IslandActivities.announcing

    onActivityChanged: recordingDetails = false
    onRecordingChanged: if (!recording)
        recordingDetails = false
    onMusicOpenChanged: if (musicOpen) {
        recordingDetails = false;
        dismissSongNotif();
    }

    function toggleRecordingDetails(): void {
        recordingDetails = recording && !recordingDetails;
    }

    function pillTapped(): void {
        if (mode !== modes.music && current?.kind === kinds.posted) {
            IslandActivities.dismiss(current.id);
            return;
        }
        if (mode !== modes.music && current?.kind === kinds.recording) {
            toggleRecordingDetails();
            return;
        }
        Visibilities.open(Visibilities.names.music);
    }

    function bubbleTapped(): void {
        if (!bubble)
            return;
        if (bubble.kind === kinds.recording)
            toggleRecordingDetails();
        else if (bubble.kind === kinds.posted)
            IslandActivities.dismiss(bubble.id);
        else
            Visibilities.open(Visibilities.names.music);
    }
}
