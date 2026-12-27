import QtQuick
import Quickshell
import qs.Components
import qs.Kit
import qs.Services

Popup {
    id: popup

    property var asked: null

    function shutDown(request: var): void {
        const post = request.after ? ` --post-cmd '${request.after}'` : "";
        Quickshell.execDetached(["hyprctl", "dispatch", `hl.dsp.exec_cmd([[hyprshutdown -t '${request.progress}'${post}]])`]);
    }

    panelName: Visibilities.names.settings
    foot: asked ? Look.pad : Look.foot
    onOpened: {
        asked = null;
        content.refresh();
    }

    SettingsPanel {
        id: content

        width: parent.width
        visible: !popup.asked
        onCloseRequested: popup.close()
        onPowerRequested: request => popup.asked = request
    }

    PowerQuestion {
        width: parent.width
        visible: popup.asked !== null
        title: popup.asked?.title ?? ""
        action: popup.asked?.action ?? ""
        onCancelled: {
            const row = popup.asked.row;
            popup.asked = null;
            row.forceActiveFocus();
        }
        onConfirmed: {
            popup.shutDown(popup.asked);
            popup.close();
        }
    }
}
