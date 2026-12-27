import QtQuick
import qs.Components
import qs.Kit
import qs.Services

Popup {
    panelName: Visibilities.names.sound
    foot: Look.foot

    SoundPanel {
        width: parent.width
    }
}
