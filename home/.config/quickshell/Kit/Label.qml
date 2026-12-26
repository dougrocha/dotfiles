import QtQuick

Text {
    property string kind: "body"
    readonly property QtObject role: kind === "title" ? Look.title : kind === "caption" ? Look.caption : Look.body

    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: kind === "caption" || kind === "value" ? Look.quiet : Look.text
    font.family: Look.font
    font.pixelSize: role.size
    font.weight: role.weight
    font.features: ({
            "tnum": kind === "value" ? 1 : 0
        })
}
