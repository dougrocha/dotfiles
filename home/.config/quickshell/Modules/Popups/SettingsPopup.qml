import QtQuick
import qs.Components
import qs.Kit
import qs.Services

Popup {
    id: popup

    panelName: Visibilities.names.settings
    foot: Look.foot
    onOpened: content.refresh()

    SettingsPanel {
        id: content

        width: parent.width
        onCloseRequested: popup.close()
    }
}
