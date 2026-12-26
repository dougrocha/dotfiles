pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Components
import qs.Constants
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
        margins.bottom: Theme.level.bottomMargin
        implicitWidth: card.width
        implicitHeight: card.height
        visible: presence.mapped

        Presence {
            id: presence

            active: LevelService.shown
        }

        Rectangle {
            id: card

            width: row.implicitWidth + Theme.space.xl * 2
            height: Theme.level.height
            radius: Theme.radius.hud
            color: Theme.colors.surface
            border.width: 1
            border.color: Theme.stroke.hairline
            opacity: presence.progress

            Row {
                id: row

                anchors.centerIn: parent
                spacing: Theme.space.xl

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        if (LevelService.mic)
                            return LevelService.muted ? PhosphorIcons.microphoneSlash : PhosphorIcons.microphone;
                        return AudioService.speakerGlyph(LevelService.level, LevelService.muted);
                    }
                    color: LevelService.muted ? Theme.text.secondary : Theme.text.primary
                    font.pixelSize: Theme.icon.lg
                    font.family: Theme.font.icon
                }

                ProgressTrack {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.level.trackWidth
                    fraction: Math.min(LevelService.level, 1)
                    fillColor: LevelService.muted ? Theme.text.tertiary : Theme.text.primary
                    fillDuration: Theme.motion.instant
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.level.labelWidth
                    horizontalAlignment: Text.AlignRight
                    text: LevelService.muted ? "Muted" : LevelService.mic ? "Live" : Math.round(LevelService.level * 100) + "%"
                    color: Theme.text.primary
                    font.pixelSize: Theme.type.title.size
                    font.family: Theme.font.ui
                }
            }
        }
    }
}
