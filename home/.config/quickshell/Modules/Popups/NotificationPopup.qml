import QtQuick
import qs.Components
import qs.Kit
import qs.Modules.Notifications
import qs.Services

Popup {
    id: panel

    panelName: Visibilities.names.notifications
    foot: center.hasHistory ? Look.foot : Look.pad
    onOpened: center.reset()

    NotificationCenter {
        id: center

        width: parent.width
    }
}
