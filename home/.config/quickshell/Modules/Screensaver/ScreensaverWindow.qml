pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Constants
import qs.Services

PanelWindow {
    id: saverWindow

    required property var modelData

    property point _wakeOrigin: Qt.point(-1, -1)

    screen: modelData
    color: "black"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs.screensaver"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true

    function _pointerMoved(point) {
        if (saverWindow._wakeOrigin.x < 0) {
            saverWindow._wakeOrigin = point;
            return;
        }
        const dx = point.x - saverWindow._wakeOrigin.x;
        const dy = point.y - saverWindow._wakeOrigin.y;
        if (Math.hypot(dx, dy) > Theme.screensaver.wakeDistance)
            ScreensaverService.hide();
    }

    Item {
        anchors.fill: parent
        focus: true
        clip: true

        Keys.onPressed: event => {
            event.accepted = true;
            ScreensaverService.hide();
        }

        Image {
            id: wallpaper

            anchors.centerIn: parent
            width: parent.width * Theme.screensaver.zoom
            height: parent.height * Theme.screensaver.zoom
            source: ScreensaverService.wallpaper ? "file://" + ScreensaverService.wallpaper : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize.width: saverWindow.width * Theme.screensaver.zoom
            sourceSize.height: saverWindow.height * Theme.screensaver.zoom

            readonly property real driftX: (width - parent.width) / 2
            readonly property real driftY: (height - parent.height) / 2

            transform: Translate {
                id: drift
            }

            SequentialAnimation {
                running: true
                loops: Animation.Infinite

                ParallelAnimation {
                    NumberAnimation {
                        target: drift
                        property: "x"
                        from: -wallpaper.driftX
                        to: wallpaper.driftX
                        duration: Theme.screensaver.driftDuration
                        easing.type: Theme.motion.easeSmooth
                    }
                    NumberAnimation {
                        target: drift
                        property: "y"
                        from: wallpaper.driftY
                        to: -wallpaper.driftY
                        duration: Theme.screensaver.driftDuration
                        easing.type: Theme.motion.easeSmooth
                    }
                }
                ParallelAnimation {
                    NumberAnimation {
                        target: drift
                        property: "x"
                        to: -wallpaper.driftX
                        duration: Theme.screensaver.driftDuration
                        easing.type: Theme.motion.easeSmooth
                    }
                    NumberAnimation {
                        target: drift
                        property: "y"
                        to: wallpaper.driftY
                        duration: Theme.screensaver.driftDuration
                        easing.type: Theme.motion.easeSmooth
                    }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, Theme.screensaver.dim)
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: Theme.space.xs

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(clock.date, "h:mm")
                color: Theme.text.primary
                font.family: Theme.font.ui
                font.pixelSize: Theme.screensaver.clockSize
                font.weight: Theme.screensaver.clockWeight
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
                color: Theme.text.secondary
                font.family: Theme.font.ui
                font.pixelSize: Theme.screensaver.dateSize
                font.weight: Theme.type.heading.weight
            }
        }

        HoverHandler {
            onPointChanged: saverWindow._pointerMoved(point.position)
        }

        WheelHandler {
            onWheel: ScreensaverService.hide()
        }

        TapHandler {
            acceptedButtons: Qt.AllButtons
            onTapped: ScreensaverService.hide()
        }
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
