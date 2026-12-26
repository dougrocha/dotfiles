import qs.Services
import "../../../Constants/MathUtil.js" as MathUtil

BarButton {
    visible: StreamingService.isRecordingScreen
    label: MathUtil.clock(StreamingService.recordedSeconds)
    tooltipText: "Stop recording"
    onTapped: StreamingService.stopRecording()

    RecordingDot {}
}
