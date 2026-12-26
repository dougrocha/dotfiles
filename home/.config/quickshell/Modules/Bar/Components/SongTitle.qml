import qs.Constants
import qs.Services

BarButton {
    visible: label !== ""
    label: MprisService.musicPlayer?.trackTitle ?? ""
    maxWidth: Theme.bar.songMaxWidth
    open: Visibilities.isOpen(Visibilities.names.music)
    onTapped: Visibilities.toggle(Visibilities.names.music)
}
