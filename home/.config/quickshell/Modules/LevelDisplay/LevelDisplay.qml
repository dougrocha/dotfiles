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
        WlrLayershell.namespace: "qs.level"
        mask: Region {}

        anchors.bottom: true
        margins.bottom: Look.levelMargin
        implicitWidth: card.width
        implicitHeight: card.height
        visible: presence.mapped

        Presence {
            id: presence

            active: LevelService.shown
        }

        Card {
            id: card

            width: Look.levelWidth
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
                        if (LevelService.mic)
                            return LevelService.muted ? PhosphorIcons.microphoneSlash : PhosphorIcons.microphone;
                        return AudioService.speakerGlyph(LevelService.level, LevelService.muted);
                    }
                }

                Line {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - glyph.width - number.width - Look.gap * 2
                    value: Math.min(LevelService.level, 1)
                    ink: LevelService.muted ? Look.quiet : Look.text
                }

                Label {
                    id: number

                    anchors.verticalCenter: parent.verticalCenter
                    width: Look.levelNumber
                    horizontalAlignment: Text.AlignRight
                    kind: "value"
                    text: LevelService.muted ? "muted" : LevelService.mic ? "live" : Math.round(LevelService.level * 100) + "%"
                }
            }
        }
    }
}
