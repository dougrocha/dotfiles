import QtQuick
import Quickshell
import qs.Services

QtObject {
    id: root

    required property var trayItem
    readonly property var app: TrayApps.find(trayItem)

    function triggerPrimaryAction() {
        if (root.app?.click) {
            Quickshell.execDetached(root.app.click);
            return true;
        }
        return root.app?.clickMenu ? root.triggerMenuEntry(root.app.clickMenu) : false;
    }

    function displayTitle() {
        if (!root.trayItem)
            return "";

        if (root.app?.title)
            return root.app.title;

        if (root.trayItem.tooltipTitle)
            return root.trayItem.tooltipTitle;
        if (root.trayItem.title) {
            const title = root.trayItem.title;
            const looksLikeBundleId = /^[a-z0-9-]+(\.[a-z0-9_-]+){2,}$/.test(title) && /[a-z]/.test(title);
            if (looksLikeBundleId) {
                const lastPart = title.slice(title.lastIndexOf(".") + 1);
                const cleaned = lastPart.replace(/[_-]+/g, " ").replace(/\b\w/g, character => character.toUpperCase()).replace(/\sApp$/i, "");
                return cleaned || title;
            }
            return title;
        }
        return root.trayItem.id;
    }

    function triggerMenuEntry(label) {
        const entries = menuOpener.children.values;
        for (let i = 0; i < entries.length; ++i) {
            const entry = entries[i];
            if (entry && entry.enabled && !entry.isSeparator && entry.text === label) {
                entry.triggered();
                return true;
            }
        }
        return false;
    }

    property QsMenuOpener menuOpener: QsMenuOpener {
        menu: root.trayItem?.hasMenu ? root.trayItem.menu : null
    }
}
