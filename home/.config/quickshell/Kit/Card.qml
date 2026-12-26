import QtQuick
import QtQuick.Window

Rectangle {
    id: card

    property bool menu: false
    property real pad: Look.pad
    property real head: pad
    property real foot: head
    property real maxHeight: Infinity
    property Item scroller: null
    property real scrollCap: Infinity
    readonly property bool scrollHost: true
    default property alias content: column.data

    function fit(): void {
        if (!scroller)
            return;
        const chrome = column.implicitHeight - (scroller.visible ? scroller.height : 0);
        scrollCap = Math.max(0, maxHeight - head - foot - chrome);
    }

    function holds(item: Item): bool {
        for (let at = item; at; at = at.parent) {
            if (at === card)
                return true;
        }
        return false;
    }

    function step(forward: bool): void {
        const from = holds(Window.activeFocusItem) ? Window.activeFocusItem : card;
        const next = from.nextItemInFocusChain(forward);
        if (next !== card && holds(next))
            next.forceActiveFocus(Qt.TabFocusReason);
    }

    onMaxHeightChanged: fit()
    onScrollerChanged: fit()

    implicitWidth: menu ? Look.menuWidth : Look.panelWidth
    implicitHeight: column.implicitHeight + head + foot
    radius: Look.cardRadius
    color: menu ? Look.menu : Look.surface
    clip: true
    Keys.onDownPressed: step(true)
    Keys.onUpPressed: step(false)

    Connections {
        target: column

        function onImplicitHeightChanged() {
            card.fit();
        }
    }

    Column {
        id: column

        x: card.pad
        y: card.head
        width: parent.width - card.pad * 2
        spacing: Look.group
    }
}
