import QtQuick
import QtQuick.Window
import qs.Kit

Flickable {
    id: root

    property real bleed: Look.gap
    property real limit: Infinity
    property Item host: null
    readonly property real cap: host ? host.scrollCap : Infinity
    default property alias content: column.data

    Component.onCompleted: {
        for (let item = parent; item; item = item.parent) {
            if (item.scrollHost) {
                host = item;
                item.scroller = root;
                return;
            }
        }
    }

    function reveal(item: Item): void {
        for (let at = item; at; at = at.parent) {
            if (at !== column)
                continue;
            const top = item.mapToItem(column, 0, 0).y;
            contentY = Math.max(0, Math.min(top, Math.max(contentY, top + item.height - height)));
            return;
        }
    }

    x: -bleed
    width: parent.width + bleed * 2
    height: Math.min(column.implicitHeight, limit, cap)
    contentWidth: width
    contentHeight: column.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height

    Connections {
        target: root.Window.window

        function onActiveFocusItemChanged() {
            root.reveal(root.Window.activeFocusItem);
        }
    }

    Column {
        id: column

        x: root.bleed
        width: root.width - root.bleed * 2
    }
}
