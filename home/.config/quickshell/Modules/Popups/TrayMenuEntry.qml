import QtQuick
import Quickshell
import qs.Kit

Loader {
    id: root

    required property var entry
    property int indentLevel: 0
    property bool expanded: false

    signal toggleRequested
    signal triggerRequested

    active: entry !== null && entry !== undefined
    sourceComponent: entry?.isSeparator ? separator : row

    Component {
        id: separator

        Section {
            bottomPadding: Look.gap
        }
    }

    Component {
        id: row

        ListRow {
            readonly property bool checked: root.entry?.checkState === Qt.Checked

            enabled: root.entry?.enabled ?? false
            label: "   ".repeat(root.indentLevel) + (root.entry?.text ?? "")
            value: {
                if (root.entry?.hasChildren)
                    return root.expanded ? "⌄" : "›";
                if (root.entry?.buttonType === QsMenuButtonType.CheckBox)
                    return checked ? "on" : "off";
                return checked ? "on" : "";
            }
            onTapped: root.entry.hasChildren ? root.toggleRequested() : root.triggerRequested()
        }
    }
}
