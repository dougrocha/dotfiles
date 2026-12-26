import QtQuick
import qs.Constants

Text {
    property bool solid: false

    color: Look.quiet
    font.family: solid ? Theme.font.iconFill : Theme.font.icon
    font.pixelSize: Look.icon
}
