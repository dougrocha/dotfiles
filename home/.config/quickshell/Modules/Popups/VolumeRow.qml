import QtQuick
import qs.Kit

Row {
    id: volumeRow

    required property string icon
    required property real volume
    required property bool muted

    signal muteToggled
    signal moved(real value)

    width: parent.width
    spacing: Look.gap

    Symbol {
        id: mute

        text: volumeRow.icon
        onTapped: volumeRow.muteToggled()
    }

    Slider {
        width: parent.width - mute.width - Look.gap
        value: volumeRow.volume
        muted: volumeRow.muted
        briefNumber: true
        number: Math.round(value * 100) + "%"
        onMoved: value => volumeRow.moved(value)
    }
}
