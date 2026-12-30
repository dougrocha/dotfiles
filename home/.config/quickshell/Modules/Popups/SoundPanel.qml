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
                    ticked: output.modelData.id === AudioService.sink?.id
                    onTapped: AudioService.setAudioSink(output.modelData)
                }

                VolumeRow {
                    x: Look.icon + Look.gap
                    width: parent.width - x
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
            icon: AudioService.sourceMuted || AudioService.sourceVolume <= 0 ? PhosphorIcons.microphoneSlash : PhosphorIcons.microphone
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
                ticked: modelData.id === AudioService.source?.id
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
                    label: app.modelData.name

                    Symbol {
                        text: AudioService.speakerGlyph(AudioService.getGroupVolume(app.modelData), AudioService.getGroupMuted(app.modelData))
                        onTapped: AudioService.toggleGroupMute(app.modelData)
                    }

                    Slider {
                        width: Look.appSlider
                        value: AudioService.getGroupVolume(app.modelData)
                        muted: AudioService.getGroupMuted(app.modelData)
                        briefNumber: true
                        number: Math.round(value * 100) + "%"
                        onMoved: value => AudioService.setGroupVolume(app.modelData, value)
                    }

                    Symbol {
                        text: app.choosing ? PhosphorIcons.caretDown : PhosphorIcons.caretRight
                        onTapped: app.choosing = !app.choosing
                    }
                }

                Label {
                    visible: app.target !== null && !app.choosing
                    height: Look.titleHeight
                    kind: "caption"
                    text: AudioService.shortLabel(app.target)
                }

                OutputChoices {
                    visible: app.choosing
                    app: app.modelData
                    onChosen: app.choosing = false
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
