import QtQuick
import qs.Components
import qs.Kit
import qs.Services

Column {
    id: root

    readonly property bool hasHistory: NotificationService.history.length > 0

    function reset(): void {
        calendar.reset();
    }

    spacing: Look.group

    CalendarView {
        id: calendar

        width: parent.width
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Look.divider
    }

    Item {
        width: parent.width
        height: Look.titleHeight

        Label {
            anchors.verticalCenter: parent.verticalCenter
            kind: "title"
            text: "Notifications"
        }

        Button {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasHistory
            height: Look.buttonSmall
            label: "Clear all"
            onTapped: NotificationService.clearHistory()
        }
    }

    Label {
        visible: !root.hasHistory
        color: Look.quiet
        text: "No notifications"
    }

    PanelScroll {
        visible: root.hasHistory

        NotificationHistory {
            width: parent.width
        }
    }
}
