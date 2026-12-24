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

    property bool _recorderRuns: false
    property bool _lookAgain: false

    readonly property bool isRecordingScreen: _recorderRuns || Pipewire.nodes.values.some(node => node?.properties?.["application.process.binary"]?.includes("gpu-screen-recorder"))

    function stopRecording(): void {
        Quickshell.execDetached(["toggle-recording"]);
    }

    Process {
        id: recorder

        running: true
        command: ["sh", "-c", "for _ in 1 2 3 4 5 6 7 8 9 10; do pid=$(pgrep -nx gpu-screen-reco) && break; sleep 0.1; done; [ \"$pid\" ] || exit 0; echo found; exec tail -s 0.2 --pid=\"$pid\" -f /dev/null"]

        stdout: SplitParser {
            onRead: root._recorderRuns = true
        }

        onExited: {
            root._recorderRuns = false;
            if (!root._lookAgain)
                return;
            root._lookAgain = false;
            recorder.running = true;
        }
    }

    IpcHandler {
        target: "recording"

        function started(): void {
            if (recorder.running)
                root._lookAgain = true;
            else
                recorder.running = true;
        }
    }

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }
}
