import QtQuick
import Quickshell.Widgets
import qs.Components
import qs.Constants
import qs.Services
import "../../Constants/MathUtil.js" as MathUtil

Column {
    id: panel

    readonly property var player: MprisService.musicPlayer
    readonly property real duration: player?.lengthSupported ? player.length : 0

    component TimeLabel: Text {
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.text.tertiary
        font.pixelSize: Theme.type.caption.size
        font.family: Theme.font.ui
    }

    spacing: Theme.space.lg

    Timer {
        interval: 250
        repeat: true
        triggeredOnStart: true
        running: Visibilities.isOpen(Visibilities.names.music) && panel.player !== null
        onTriggered: panel.player?.positionChanged()
    }

    Text {
        visible: !panel.player
        width: parent.width
        text: "Nothing playing"
        color: Theme.text.secondary
        font.pixelSize: Theme.type.body.size
        font.family: Theme.font.ui
        horizontalAlignment: Text.AlignHCenter
    }

    Row {
        visible: panel.player
        width: parent.width
        spacing: Theme.space.lg

        ClippingRectangle {
            id: art

            width: Theme.panel.artSize
            height: Theme.panel.artSize
            radius: Theme.radius.control
            color: Theme.colors.raised

            Text {
                anchors.centerIn: parent
                text: PhosphorIcons.musicNoteSimple
                color: Theme.text.tertiary
                font.pixelSize: Theme.icon.xl
                font.family: Theme.font.icon
            }

            Image {
                anchors.fill: parent
                source: panel.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - art.width - parent.spacing
            spacing: Theme.space.xxs

            Text {
                width: parent.width
                text: panel.player?.trackTitle ?? ""
                textFormat: Text.PlainText
                color: Theme.text.primary
                font.pixelSize: Theme.type.heading.size
                font.family: Theme.font.ui
                font.weight: Theme.type.heading.weight
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: panel.player?.trackArtist ?? ""
                textFormat: Text.PlainText
                color: Theme.text.secondary
                font.pixelSize: Theme.type.body.size
                font.family: Theme.font.ui
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }

    Item {
        visible: panel.player
        width: parent.width
        height: Theme.row.badge

        Timer {
            id: seekDebounce

            interval: 300
        }

        TimeLabel {
            id: elapsed

            anchors.left: parent.left
            width: remaining.implicitWidth
            text: MathUtil.clock(seek.value)
        }

        StyledSlider {
            id: seek

            anchors.left: elapsed.right
            anchors.right: remaining.left
            anchors.leftMargin: Theme.space.md
            anchors.rightMargin: Theme.space.md
            height: parent.height
            to: Math.max(1, panel.duration)
            boundValue: panel.player?.position ?? 0
            enabled: panel.player?.canSeek ?? false
            holding: seekDebounce.running
            trackColor: Theme.fill.strong
            handleSize: 0
            onPressedChanged: {
                if (pressed)
                    return;
                MediaControlService.seek(value);
                seekDebounce.start();
            }
        }

        TimeLabel {
            id: remaining

            anchors.right: parent.right
            text: "-" + MathUtil.clock(panel.duration - seek.value)
        }
    }

    Row {
        visible: panel.player
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Theme.space.xl

        MediaControlButton {
            anchors.verticalCenter: parent.verticalCenter
            icon: PhosphorIcons.rewind
            iconSize: Theme.icon.lg
            onTapped: MediaControlService.previous()
        }

        MediaControlButton {
            anchors.verticalCenter: parent.verticalCenter
            icon: panel.player?.isPlaying ? PhosphorIcons.pause : PhosphorIcons.play
            iconSize: Theme.icon.xl
            onTapped: MediaControlService.playpause()
        }

        MediaControlButton {
            anchors.verticalCenter: parent.verticalCenter
            icon: PhosphorIcons.fastForward
            iconSize: Theme.icon.lg
            onTapped: MediaControlService.next()
        }
    }
}
