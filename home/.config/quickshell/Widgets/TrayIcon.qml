import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.Constants

Item {
    id: root

    required property var trayItem
    readonly property string source: trayItem?.icon ?? ""
    readonly property var replacement: replacements.find(entry => (trayItem?.id ?? "").toLowerCase().includes(entry.app)) ?? null
    readonly property var replacements: [
        {
            "app": "discord",
            "glyph": PhosphorIcons.discordLogo,
            "unreadDot": true
        },
        {
            "app": "cider",
            "glyph": PhosphorIcons.playCircle
        }
    ]

    implicitWidth: Theme.icon.sm
    implicitHeight: Theme.icon.sm

    IconImage {
        anchors.fill: parent
        visible: !root.replacement && status === Image.Ready
        source: root.source
        mipmap: true
        layer.enabled: true
        layer.effect: MultiEffect {
            colorization: 1
            colorizationColor: Theme.text.secondary
        }
    }

    Text {
        anchors.centerIn: parent
        visible: root.replacement !== null
        text: root.replacement?.glyph ?? ""
        color: Theme.text.secondary
        font.family: Theme.font.iconFill
        font.pixelSize: Theme.type.title.size
    }

    Loader {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: -Theme.space.xxs
        active: root.replacement?.unreadDot ?? false
        sourceComponent: DiscordUnreadDot {
            source: root.source
        }
    }
}
