import qs.Services

BarButton {
    id: indicator

    visible: StreamingService.isScreenshare
    clickable: false
    label: "Shared"
    tooltipText: StreamingService.screenAccessApps.join(", ")

    RecordingDot {
        pulsing: indicator.visible
    }
}
