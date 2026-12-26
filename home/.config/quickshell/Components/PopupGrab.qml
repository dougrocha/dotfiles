import QtQuick
import Quickshell
import Quickshell.Hyprland

Scope {
    id: root

    required property bool active
    required property list<QtObject> windows

    signal dismissed

    onActiveChanged: {
        if (active) {
            armDelay.restart();
        } else {
            armDelay.stop();
            grab.active = false;
            grab.windows = [];
        }
    }

    HyprlandFocusGrab {
        id: grab

        active: false
        onCleared: root.dismissed()
    }

    Timer {
        id: armDelay

        interval: 50
        onTriggered: {
            grab.windows = root.windows.slice(0, 1);
            grab.active = true;
            Qt.callLater(() => {
                if (root.active)
                    grab.windows = root.windows;
            });
        }
    }
}
