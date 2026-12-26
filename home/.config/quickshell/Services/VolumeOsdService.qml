pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property bool shown: hideTimer.running
    property bool mic: false
    readonly property real volume: mic ? AudioService.sourceVolume : AudioService.volume
    readonly property bool muted: mic ? AudioService.sourceMuted : AudioService.muted

    property var _lastSeen: ({})
    readonly property var _readySink: AudioService.sink?.ready ? AudioService.sink : null
    readonly property var _readySource: AudioService.source?.ready ? AudioService.source : null

    on_ReadySinkChanged: {
        if (!_readySink)
            return;
        _lastSeen.volume = AudioService.volume;
        _lastSeen.muted = AudioService.muted;
    }
    on_ReadySourceChanged: {
        if (_readySource)
            _lastSeen.sourceMuted = AudioService.sourceMuted;
    }

    function _changed(key: string, value: var, isMic: bool): void {
        const known = _lastSeen[key] !== undefined;
        const differs = _lastSeen[key] !== value;
        _lastSeen[key] = value;
        if (!known || !differs || Visibilities.isOpen(Visibilities.names.sound))
            return;
        mic = isMic;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: 1500
    }

    Connections {
        target: AudioService.sink?.audio ?? null
        function onVolumeChanged() {
            root._changed("volume", AudioService.volume, false);
        }
        function onMutedChanged() {
            root._changed("muted", AudioService.muted, false);
        }
    }

    Connections {
        target: AudioService.source?.audio ?? null
        function onMutedChanged() {
            root._changed("sourceMuted", AudioService.sourceMuted, true);
        }
    }
}
