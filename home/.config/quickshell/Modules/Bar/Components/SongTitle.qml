import qs.Constants
import qs.Services

BarButton {
    readonly property var player: MprisService.musicPlayer

    visible: label !== ""
    label: player?.trackTitle ?? ""
    labelColor: player?.isPlaying ? Theme.text.primary : Theme.text.secondary
    tooltipText: [label, player?.trackArtist].filter(Boolean).join(" – ")
    maxWidth: Theme.bar.songMaxWidth
    open: Visibilities.isOpen(Visibilities.names.music)
    onTapped: Visibilities.toggle(Visibilities.names.music)
}
