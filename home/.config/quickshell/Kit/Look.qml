pragma Singleton
import QtQuick
import Quickshell
import qs.Constants

Singleton {
    readonly property int rowHeight: 32
    readonly property int buttonSmall: rowHeight - gap
    readonly property int titleHeight: 18
    readonly property int pad: 16
    readonly property int gap: 8
    readonly property int foot: 10
    readonly property int group: 20
    readonly property int tight: 2

    readonly property real visibleRows: 4.5
    readonly property int panelWidth: 360
    readonly property int menuWidth: 240
    readonly property int volumeOsdWidth: 260
    readonly property int volumeOsdMargin: 67
    readonly property int volumeOsdNumber: 48
    readonly property int number: 56
    readonly property int appSlider: 200
    readonly property int cover: 56
    readonly property int elapsed: 40
    readonly property int seekHeight: 20
    readonly property int transport: 36

    readonly property int cardRadius: 16
    readonly property int radius: 8
    readonly property int small: 6

    readonly property int line: 4
    readonly property int lineHovered: 6
    readonly property int icon: 16
    readonly property int iconSkip: 18
    readonly property int iconLarge: 24

    readonly property QtObject title: Theme.type.title
    readonly property QtObject body: Theme.type.body
    readonly property QtObject caption: Theme.type.caption
    readonly property string font: Theme.font.ui
    readonly property int fade: Theme.motion.fast
    readonly property int pulse: Theme.motion.pulse

    readonly property color surface: Theme.colors.surface
    readonly property color menu: Theme.colors.raised
    readonly property color text: Theme.text.primary
    readonly property color quiet: Theme.text.secondary
    readonly property color divider: Theme.withAlpha(text, 0.07)
    readonly property color track: Theme.withAlpha(text, 0.14)
    readonly property color hover: Theme.withAlpha(text, 0.06)
    readonly property color focus: Theme.withAlpha(text, 0.1)
    readonly property color press: Theme.withAlpha(text, 0.14)
    readonly property color accent: Theme.accent
    readonly property color danger: Theme.danger
}
