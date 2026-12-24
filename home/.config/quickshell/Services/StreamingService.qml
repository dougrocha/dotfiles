pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var screenState: {
        let foundStreaming = false;
        let foundRecording = false;
        const apps = [];
        for (const node of Pipewire.nodes.values) {
            const props = node?.properties;
            if (!props)
                continue;

            const mediaName = props["media.name"] || "";
            const appName = props["application.name"] || "";
            const clientName = props["client.name"] || "";
            const binary = props["application.process.binary"] || "";

            if (binary.includes("gpu-screen-recorder"))
                foundRecording = true;

            if (mediaName.includes("xdph-streaming"))
                foundStreaming = true;

            if (mediaName.includes("webrtc")) {
                const appToAdd = appName || clientName || "Discord";
                if (!apps.includes(appToAdd))
                    apps.push(appToAdd);
            }

            if (appName && !appName.includes("input")) {
                if (mediaName.includes("xdph") || mediaName.includes("Screen") || mediaName.includes("screen") || mediaName.includes("RecordStream")) {
                    if (!apps.includes(appName))
                        apps.push(appName);
                }
            }
        }
        return {
            recording: foundRecording,
            streaming: foundStreaming,
            apps: apps
        };
    }

    property bool _recorderRuns: false
    property bool _lookAgain: false

    readonly property bool isRecordingScreen: screenState.recording || _recorderRuns
    readonly property bool isScreenshare: screenState.streaming
    readonly property list<string> screenAccessApps: screenState.apps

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
