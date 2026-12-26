import QtQuick
import qs.Components
import qs.Kit
import qs.Services

Popup {
    panelName: Visibilities.names.music
    foot: MprisService.musicPlayer ? Look.foot : Look.pad

    MusicPanel {
        width: parent.width
    }
}
