import qs.Services

BarButton {
    visible: StreamingService.isScreenshare
    clickable: false
    label: "Shared"
    tooltipText: StreamingService.screenAccessApps.join(", ")

    RecordingDot {}
}
