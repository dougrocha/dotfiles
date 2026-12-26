import QtQuick
import qs.Constants
import qs.Kit
import qs.Services
import "../Constants/MathUtil.js" as MathUtil

Popover {
    id: popup

    required property string panelName
    property Item trigger: null

    function close(): void {
        Visibilities.close(panelName);
    }

    function place(): void {
        if (!anchor.window)
            return;
        const last = anchor.window.width - implicitWidth - Theme.space.md;
        const center = trigger?.visible ? trigger.mapToItem(null, trigger.width / 2, 0).x : anchor.window.width;
        anchor.rect.x = Math.round(MathUtil.clamp(center - implicitWidth / 2, Theme.space.md, last));
        originX = MathUtil.clamp(center - anchor.rect.x, Look.pad, implicitWidth - Look.pad);
    }

    open: Visibilities.isOpen(panelName)
    hostWindow: anchor.window
    onOpenChanged: {
        if (open)
            place();
    }
    onDismissed: close()

    anchor.rect.y: anchor.window ? anchor.window.height + Theme.space.xs : 0
}
