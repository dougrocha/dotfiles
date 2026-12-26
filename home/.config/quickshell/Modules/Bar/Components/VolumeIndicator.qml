import QtQuick
import qs.Components
import qs.Constants
import qs.Services

IconButton {
    glyph: AudioService.speakerGlyph(AudioService.volume, AudioService.muted)
    plate: true
    open: Visibilities.isOpen(Visibilities.names.sound)
    active: open
    activeColor: Theme.text.primary
    tooltipText: AudioService.muted ? "Volume: muted" : "Volume: " + Math.round(AudioService.volume * 100) + "%"
    onTapped: Visibilities.toggle(Visibilities.names.sound)
}
