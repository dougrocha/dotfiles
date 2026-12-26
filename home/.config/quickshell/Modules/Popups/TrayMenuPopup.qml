import QtQuick
import Quickshell
import qs.Components
import qs.Constants
import "../../Constants/MathUtil.js" as MathUtil

Popover {
    id: root

    property Item anchorItem
    property var menuOpener: null

    menu: true
    hostWindow: anchorItem ? anchorItem.QsWindow.window : null

    anchor.item: root.anchorItem
    anchor.rect.x: {
        if (!anchorItem || !hostWindow)
            return 0;

        const anchorPosition = anchorItem.mapToItem(null, 0, 0).x;
        const desiredPosition = anchorPosition + anchorItem.width / 2 - implicitWidth / 2;
        const clampedPosition = MathUtil.clamp(desiredPosition, Theme.space.md, hostWindow.width - implicitWidth - Theme.space.md);
        return Math.round(clampedPosition - anchorPosition);
    }
    anchor.rect.y: anchorItem ? (Theme.topBarHeight + anchorItem.height) / 2 + Theme.space.xs : 0

    TrayMenuCard {
        menuHandle: root.menuOpener?.menu ?? null
        onCloseRequested: root.dismissed()
    }
}
