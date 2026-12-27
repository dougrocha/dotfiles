pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.Constants
import qs.Kit
import qs.Services

Column {
    id: panel

    spacing: Look.group

    component VolumeRow: Row {
        id: volumeRow

        required property string icon
        required property real volume
        required property bool muted

        signal muteToggled
        signal moved(real value)

        width: parent.width
        spacing: Look.gap

        Symbol {
            id: mute

            text: volumeRow.icon
            onTapped: volumeRow.muteToggled()
        }

        Slider {
            width: parent.width - mute.width - Look.gap
            value: volumeRow.volume
            muted: volumeRow.muted
            number: muted ? "muted" : Math.round(value * 100) + "%"
            onMoved: value => volumeRow.moved(value)
        }
    }

    Label {
        kind: "title"
        text: "Sound"
    }

    Section {
        title: "Output"

        VolumeRow {
            icon: AudioService.speakerGlyph(AudioService.volume, AudioService.muted)
            volume: AudioService.volume
            muted: AudioService.muted
            onMuteToggled: AudioService.toggleMute()
            onMoved: value => AudioService.setVolume(value)
        }

        Repeater {
            model: ScriptModel {
                values: AudioService.visibleSinks
                objectProp: "id"
            }

            delegate: ListRow {
                required property var modelData

                icon: AudioService.deviceIcon(modelData)
                label: AudioService.shortLabel(modelData)
                on: modelData.id === AudioService.sink?.id
                onTapped: AudioService.setAudioSink(modelData)
            }
        }
    }

    Section {
        title: "Input"

        VolumeRow {
            icon: AudioService.sourceMuted ? PhosphorIcons.microphoneSlash : PhosphorIcons.microphone
            volume: AudioService.sourceVolume
            muted: AudioService.sourceMuted
            onMuteToggled: AudioService.toggleSourceMute()
            onMoved: value => AudioService.setSourceVolumeValue(value)
        }

        Repeater {
            model: ScriptModel {
                values: AudioService.visibleSources
                objectProp: "id"
            }

            delegate: ListRow {
                required property var modelData

                icon: AudioService.deviceIcon(modelData)
                label: AudioService.shortLabel(modelData)
                on: modelData.id === AudioService.source?.id
                onTapped: AudioService.setAudioSource(modelData)
            }
        }
    }

    Section {
        title: "Apps"
        empty: "No app is playing"

        Repeater {
            model: ScriptModel {
                values: AudioService.streamGroups
                objectProp: "key"
            }

            delegate: ListRow {
                id: app

                required property var modelData

                plain: true
                icon: PhosphorIcons.appWindow
                label: modelData.name

                Slider {
                    width: Look.appSlider
                    value: AudioService.getGroupVolume(app.modelData)
                    muted: AudioService.getGroupMuted(app.modelData)
                    number: muted ? "muted" : Math.round(value * 100) + "%"
                    onMoved: value => AudioService.setGroupVolume(app.modelData, value)
                }
            }
        }
    }

    Section {
        ListRow {
            icon: PhosphorIcons.gear
            label: "Sound Settings…"
            onTapped: {
                Visibilities.dismissAll();
                Quickshell.execDetached(["launch-or-focus-tui", "wiremix"]);
            }
        }
    }
}
