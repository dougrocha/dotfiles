import QtQuick
import qs.Components
import qs.Constants
import qs.Services

IslandPane {
    id: posted

    property var record: null
    property var shownRecord: null

    onRecordChanged: if (record?.kind === "posted")
        shownRecord = record

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row

        spacing: Theme.space.sm

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            text: posted.shownRecord?.glyph ?? ""
            color: IslandActivities.toneColor(posted.shownRecord?.tone ?? "")
            font.pixelSize: Theme.icon.md
            font.family: Theme.font.icon
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Theme.island.alertTextMaxWidth)
            text: posted.shownRecord?.text ?? ""
            color: Theme.text.primary
            font.pixelSize: Theme.type.body.size
            font.family: Theme.font.ui
            elide: Text.ElideRight
        }

        ProgressTrack {
            anchors.verticalCenter: parent.verticalCenter
            visible: (posted.shownRecord?.progress ?? -1) >= 0
            width: Theme.island.alertTrackWidth
            fraction: Math.max(0, posted.shownRecord?.progress ?? 0)
        }
    }
}
