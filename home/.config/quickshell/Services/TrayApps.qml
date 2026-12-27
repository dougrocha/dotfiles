pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var apps: ({})

    function find(trayItem: var): var {
        const identity = root.plain(`${trayItem?.id ?? ""} ${trayItem?.title ?? ""}`);
        const name = Object.keys(root.apps).find(key => identity.includes(root.plain(key)));
        return name ? root.apps[name] : null;
    }

    function plain(text: string): string {
        return text.toLowerCase().replace(/[^a-z0-9]/g, "");
    }

    FileView {
        path: Quickshell.shellDir + "/tray.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.apps = JSON.parse(text());
            } catch (error) {
                console.warn("tray.json is not valid JSON; keeping the last one:", error);
            }
        }
        onLoadFailed: error => console.warn("Unable to load tray.json:", error)
    }
}
