pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Components
import qs.Constants
import qs.Kit
import qs.Services

Variants {
    model: Desktop.primaryScreens

    delegate: PanelWindow {
        required property var modelData
        screen: modelData

        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs.volume_osd"
        mask: Region {}

        anchors.bottom: true
        margins.bottom: Look.volumeOsdMargin
        implicitWidth: card.width
        implicitHeight: card.height
        visible: presence.mapped

        Presence {
            id: presence

            active: VolumeOsdService.shown
        }

        Card {
            id: card

            width: Look.volumeOsdWidth
            height: implicitHeight
            head: Look.gap
            opacity: presence.progress

            Row {
                width: parent.width
                height: Look.rowHeight
                spacing: Look.gap

                Icon {
                    id: glyph

                    width: Look.icon
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        if (VolumeOsdService.mic)
                            return VolumeOsdService.muted ? PhosphorIcons.microphoneSlash : PhosphorIcons.microphone;
                        return AudioService.speakerGlyph(VolumeOsdService.volume, VolumeOsdService.muted);
                    }
                }

                Line {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - glyph.width - number.width - Look.gap * 2
                    value: Math.min(VolumeOsdService.volume, 1)
                    ink: VolumeOsdService.muted ? Look.quiet : Look.text
                }

                Label {
                    id: number

                    anchors.verticalCenter: parent.verticalCenter
                    width: Look.volumeOsdNumber
                    horizontalAlignment: Text.AlignRight
                    kind: "value"
                    text: VolumeOsdService.muted ? "muted" : VolumeOsdService.mic ? "live" : Math.round(VolumeOsdService.volume * 100) + "%"
                }
            }
        }
    }
}
