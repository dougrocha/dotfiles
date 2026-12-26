import qs.Components
import qs.Constants
import qs.Services

IconButton {
    visible: AudioService.micInUse
    plate: true
    glyph: PhosphorIcons.microphone
    active: true
    activeColor: Theme.caution
    tooltipText: "Microphone in use"
    onTapped: Visibilities.toggle(Visibilities.names.sound)
}
