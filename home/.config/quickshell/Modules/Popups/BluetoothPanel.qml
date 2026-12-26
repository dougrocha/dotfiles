pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.Constants
import qs.Kit
import qs.Services

Column {
    id: panel

    property string asking: ""

    function reset(): void {
        asking = "";
    }

    spacing: Look.group

    ListRow {
        height: Look.titleHeight
        kind: "title"
        label: "Bluetooth"
        value: !BluetoothService.available ? "" : BluetoothService.powered ? "on" : "off"
        plain: !BluetoothService.available
        onTapped: BluetoothService.togglePower()
    }

    Section {
        title: "Devices"
        empty: BluetoothService.available ? "No devices" : "No Bluetooth adapter"

        Repeater {
            model: ScriptModel {
                values: BluetoothService.connectedRows.concat(BluetoothService.pairedRows)
                objectProp: "address"
            }

            delegate: ListRow {
                id: device

                required property var modelData
                readonly property bool asking: panel.asking === modelData.address

                enabled: BluetoothService.powered
                icon: modelData.icon
                label: modelData.label
                value: asking || !enabled ? "" : BluetoothService.rowStatus(modelData)
                on: enabled && modelData.connected
                onTapped: {
                    if (!asking)
                        BluetoothService.activate(modelData);
                }

                Symbol {
                    visible: device.modelData.known && !device.asking && (device.state !== "" || device.activeFocus || activeFocus)
                    text: PhosphorIcons.x
                    onTapped: {
                        panel.asking = device.modelData.address;
                        cancel.forceActiveFocus();
                    }
                }

                Button {
                    id: cancel

                    anchors.verticalCenter: parent.verticalCenter
                    visible: device.asking
                    height: Look.buttonSmall
                    label: "Cancel"
                    onTapped: {
                        panel.reset();
                        device.forceActiveFocus();
                    }
                }

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: device.asking
                    height: Look.buttonSmall
                    kind: "danger"
                    label: "Forget"
                    onTapped: {
                        panel.forceActiveFocus();
                        panel.reset();
                        BluetoothService.forget(device.modelData);
                    }
                }
            }
        }
    }

    Section {
        ListRow {
            icon: PhosphorIcons.gear
            label: "Bluetooth Settings…"
            onTapped: {
                Visibilities.dismissAll();
                Quickshell.execDetached(["launch-or-focus-tui", "bluetui"]);
            }
        }
    }
}
