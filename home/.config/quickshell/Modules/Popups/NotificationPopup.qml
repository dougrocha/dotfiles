import QtQuick
import qs.Components
import qs.Modules.Notifications
import qs.Services

Popup {
    id: panel

    panelName: Visibilities.names.notifications
    anchor.rect.x: anchor.window ? (anchor.window.width - implicitWidth) / 2 : 0
    onOpened: center.reset()

    NotificationCenter {
        id: center

        width: parent.width
    }
}
