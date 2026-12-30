pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.Constants
import qs.Kit
import qs.Services
import "../../Constants/MathUtil.js" as MathUtil

Column {
    id: panel

    readonly property var player: MprisService.musicPlayer
    readonly property real duration: player?.lengthSupported ? player.length : 0
    property bool choosing: false
    readonly property var app: player ? AudioService.groupForApp([player.desktopEntry, player.identity]) : null

    spacing: Look.group

    Timer {
        interval: 250
        repeat: true
        triggeredOnStart: true
        running: Visibilities.isOpen(Visibilities.names.music) && panel.player !== null
        onTriggered: panel.player?.positionChanged()
    }

    Label {
        visible: !panel.player
        color: Look.quiet
        text: "Nothing playing"
    }

    Row {
        visible: panel.player
        width: parent.width
        spacing: Look.pad

        ClippingRectangle {
            id: cover

            width: Look.cover
            height: Look.cover
            radius: Look.radius
            color: Look.hover

            Icon {
                anchors.centerIn: parent
                visible: picture.status !== Image.Ready
                text: PhosphorIcons.musicNoteSimple
                font.pixelSize: Look.iconLarge
            }

            Image {
                id: picture

                anchors.fill: parent
                source: panel.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - cover.width - Look.pad
            spacing: Look.tight

            Label {
                width: parent.width
                kind: "title"
                maximumLineCount: 1
                text: panel.player?.trackTitle ?? ""
            }

            Label {
                width: parent.width
                visible: text !== ""
                color: Look.quiet
                maximumLineCount: 1
                text: panel.player?.trackArtist ?? ""
            }
        }
    }

    Column {
        visible: panel.player
        width: parent.width

        Item {
            width: parent.width
            height: Look.seekHeight

            Timer {
                id: seekDebounce

                interval: 300
            }

            Label {
                id: elapsed

                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(Look.elapsed, implicitWidth + Look.gap)
                kind: "value"
                text: MathUtil.clock(seek.position * panel.duration)
            }

            Slider {
                id: seek

                function commit(): void {
                    MediaControlService.seek(Math.min(position * panel.duration, panel.duration - 2));
                    seekDebounce.restart();
                }

                anchors.left: elapsed.right
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                enabled: (panel.player?.canSeek ?? false) && panel.duration > 0
                holding: seekDebounce.running
                value: panel.duration > 0 ? (panel.player?.position ?? 0) / panel.duration : 0
                number: "-" + MathUtil.clock((1 - position) * panel.duration)
                onReleased: commit()
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: Look.gap
            spacing: Look.transport

            Symbol {
                solid: true
                size: Look.iconSkip
                text: PhosphorIcons.skipBack
                onTapped: MediaControlService.previous()
            }

            Symbol {
                solid: true
                size: Look.iconLarge
                text: panel.player?.isPlaying ? PhosphorIcons.pause : PhosphorIcons.play
                onTapped: MediaControlService.playpause()
            }

            Symbol {
                solid: true
                size: Look.iconSkip
                text: PhosphorIcons.skipForward
                onTapped: MediaControlService.next()
            }
        }

        VolumeRow {
            visible: panel.app !== null
            icon: AudioService.speakerGlyph(volume, muted)
            volume: panel.app ? AudioService.getGroupVolume(panel.app) : 0
            muted: panel.app ? AudioService.getGroupMuted(panel.app) : false
            onMuteToggled: AudioService.toggleGroupMute(panel.app)
            onMoved: value => AudioService.setGroupVolume(panel.app, value)
        }

        ListRow {
            readonly property var output: panel.app ? AudioService.getGroupTarget(panel.app) ?? AudioService.sink : null

            visible: panel.app !== null
            icon: AudioService.deviceIcon(output)
            label: AudioService.shortLabel(output)
            onTapped: panel.choosing = !panel.choosing

            Icon {
                text: panel.choosing ? PhosphorIcons.caretDown : PhosphorIcons.caretRight
                color: Look.quiet
            }
        }

        Loader {
            width: parent.width
            active: panel.choosing && panel.app !== null
            visible: active
            sourceComponent: Item {
                implicitHeight: list.implicitHeight

                OutputChoices {
                    id: list

                    app: panel.app
                    onChosen: panel.choosing = false
                }
            }
        }
    }
}
