pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false
    readonly property string wallpaper: root._wallpaper

    property string _wallpaper: ""

    function open(): void {
        root.active = true;
    }

    function hide(): void {
        root.active = false;
    }

    function _parseWallpaper(text) {
        const match = text.match(/^\$image\s*=\s*(.+)$/m);
        root._wallpaper = match ? match[1].trim() : "";
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/hypr/colors.conf"
        watchChanges: true
        printErrors: false

        onLoaded: root._parseWallpaper(text())
        onFileChanged: reload()
    }

    IpcHandler {
        target: "screensaver"

        function open(): void {
            root.open();
        }
        function hide(): void {
            root.hide();
        }
        function toggle(): void {
            root.active = !root.active;
        }
    }
}
