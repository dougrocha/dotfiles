import QtQuick
import qs.Components
import qs.Kit
import qs.Services

Popup {
    panelName: Visibilities.names.bluetooth
    foot: Look.foot
    onOpened: content.reset()

    BluetoothPanel {
        id: content

        width: parent.width
    }
}
