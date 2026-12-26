pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property bool isScreenshare: Pipewire.nodes.values.some(node => node?.name === root._portalName)
    readonly property list<string> screenAccessApps: {
        const names = Pipewire.linkGroups.values.filter(group => group.source?.name === root._portalName && group.target).map(group => root._appName(group.target.name));
        return names.filter((name, index) => names.indexOf(name) === index);
    }

    readonly property string _portalName: "xdg-desktop-portal-hyprland"

    function _appName(nodeName) {
        const entry = DesktopEntries.heuristicLookup(nodeName) ?? DesktopEntries.heuristicLookup(nodeName.split("-")[0]);
        return entry?.name ?? nodeName;
    }

    property double _startedAt: 0
    property bool _stopping: false
    property bool _lookAgain: false

    readonly property bool _recorderNode: Pipewire.nodes.values.some(node => node?.properties?.["application.process.binary"]?.includes("gpu-screen-recorder"))

    on_RecorderNodeChanged: if (_recorderNode)
        _look()

    readonly property bool isRecordingScreen: _startedAt > 0
    readonly property int recordedSeconds: isRecordingScreen ? Math.max(0, (clock.date.getTime() - _startedAt) / 1000) : 0

    function _look(): void {
        if (recorder.running)
            _lookAgain = true;
        else
            recorder.running = true;
    }

    function stopRecording(): void {
        if (!isRecordingScreen || _stopping)
            return;
        _stopping = true;
        Quickshell.execDetached(["sh", "-c", "pgrep -x gpu-screen-reco && exec toggle-recording"]);
    }

    SystemClock {
        id: clock
        enabled: root.isRecordingScreen
        precision: SystemClock.Seconds
    }

    Process {
        id: recorder

        running: true
        command: ["sh", "-c", "for _ in 1 2 3 4 5 6 7 8 9 10; do pid=$(pgrep -nx gpu-screen-reco) && break; sleep 0.1; done; [ \"$pid\" ] || exit 0; echo $(($(date +%s) - $(ps -o etimes= -p \"$pid\"))); exec tail -s 0.2 --pid=\"$pid\" -f /dev/null"]

        stdout: SplitParser {
            onRead: line => root._startedAt = Number(line) * 1000
        }

        onExited: {
            const lookAgain = root._lookAgain || root.isRecordingScreen;
            root._startedAt = 0;
            root._stopping = false;
            root._lookAgain = false;
            recorder.running = lookAgain;
        }
    }

    IpcHandler {
        target: "recording"

        function started(): void {
            root._look();
        }
    }

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }
}
