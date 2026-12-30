pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.Constants
import qs.Kit
import qs.Services

Column {
    id: panel

    spacing: Look.group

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

            delegate: Column {
                id: output

                required property var modelData

                width: parent.width

                ListRow {
                    icon: AudioService.deviceIcon(output.modelData)
                    label: AudioService.shortLabel(output.modelData)
                    on: output.modelData.id === AudioService.sink?.id
                    onTapped: AudioService.setAudioSink(output.modelData)
                }

                VolumeRow {
                    visible: AudioService.playsBesideDefault(output.modelData)
                    icon: AudioService.speakerGlyph(volume, muted)
                    volume: AudioService.getStreamVolume(output.modelData)
                    muted: AudioService.getStreamMuted(output.modelData)
                    onMuteToggled: AudioService.toggleNodeMute(output.modelData)
                    onMoved: value => AudioService.setStreamVolume(output.modelData, value, 1)
                }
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

            delegate: Column {
                id: app

                required property var modelData
                property bool choosing: false
                readonly property var target: AudioService.getGroupTarget(modelData)

                width: parent.width

                ListRow {
                    plain: true
                    icon: PhosphorIcons.appWindow
                    label: app.modelData.name

                    Slider {
                        width: Look.appSlider
                        value: AudioService.getGroupVolume(app.modelData)
                        muted: AudioService.getGroupMuted(app.modelData)
                        number: muted ? "muted" : Math.round(value * 100) + "%"
                        onMoved: value => AudioService.setGroupVolume(app.modelData, value)
                    }

                    Symbol {
                        text: app.choosing ? PhosphorIcons.caretDown : PhosphorIcons.caretRight
                        onTapped: app.choosing = !app.choosing
                    }
                }

                Repeater {
                    model: app.choosing ? [null, ...AudioService.visibleSinks] : []

                    delegate: ListRow {
                        required property var modelData

                        icon: modelData ? AudioService.deviceIcon(modelData) : PhosphorIcons.circle
                        label: modelData ? AudioService.shortLabel(modelData) : "Default output"
                        on: modelData?.id === app.target?.id
                        onTapped: AudioService.setGroupTarget(app.modelData, modelData)
                    }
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
