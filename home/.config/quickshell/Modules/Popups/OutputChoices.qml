pragma ComponentBehavior: Bound

import QtQuick
import qs.Constants
import qs.Kit
import qs.Services

Column {
    id: choices

    required property var app
    readonly property var target: AudioService.getGroupTarget(app)

    signal chosen

    x: Look.icon + Look.gap
    width: parent.width - x

    Repeater {
        model: [null, ...AudioService.visibleSinks]

        delegate: ListRow {
            required property var modelData

            icon: modelData ? AudioService.deviceIcon(modelData) : PhosphorIcons.speakerHigh
            label: modelData ? AudioService.shortLabel(modelData) : "Default output"
            ticked: modelData?.id === choices.target?.id
            onTapped: {
                AudioService.setGroupTarget(choices.app, modelData);
                choices.chosen();
            }
        }
    }
}
