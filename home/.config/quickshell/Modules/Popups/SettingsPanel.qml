pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.Components
import qs.Constants
import qs.Kit
import qs.Services

Column {
    id: panel

    signal closeRequested
    signal powerRequested(var request)

    function refresh(): void {
        IdleService.refresh();
        SunsetService.refresh();
        LightingService.refresh();
        Desktop.refresh();
    }

    spacing: Look.group

    component Setting: ListRow {
        property bool wide: false

        width: (grid.width - grid.columnSpacing) / 2 + (wide ? 1 : -1) * Look.gap * 1.5
        value: on ? "on" : "off"
    }

    component Battery: ListRow {
        required property int percent
        property bool charging: false

        plain: true
        danger: !charging && percent <= 10
        value: (charging ? "charging  " : "") + percent + "%"
    }

    Label {
        kind: "title"
        text: "Settings"
    }

    Grid {
        id: grid

        width: parent.width
        columns: 2
        columnSpacing: Look.gap * 2

        Setting {
            icon: PhosphorIcons.moon
            label: "Focus"
            wide: true
            on: SettingsService.doNotDisturb
            onTapped: SettingsService.doNotDisturb = !SettingsService.doNotDisturb
        }

        Setting {
            icon: PhosphorIcons.sunHorizon
            label: "Night light"
            on: SunsetService.active
            onTapped: SunsetService.toggle()
        }

        Setting {
            icon: PhosphorIcons.lockSimple
            label: "Idle lock"
            wide: true
            on: IdleService.active
            onTapped: IdleService.toggle()
        }

        Setting {
            icon: AudioService.sourceMuted ? PhosphorIcons.microphoneSlash : PhosphorIcons.microphone
            label: "Microphone"
            on: !AudioService.sourceMuted
            onTapped: AudioService.toggleSourceMute()
        }

        Setting {
            icon: LightingService.failed ? PhosphorIcons.warningCircle : PhosphorIcons.lightbulb
            label: "Case lights"
            wide: true
            on: LightingService.shownOn
            busy: LightingService.busy
            danger: LightingService.failed
            value: LightingService.failed ? "failed" : on ? "on" : "off"
            onTapped: LightingService.toggle()
        }

        Setting {
            visible: Desktop.hdrAvailable
            icon: PhosphorIcons.monitor
            label: "HDR"
            on: Desktop.hdrOn
            onTapped: Desktop.toggleHdr()
        }
    }

    Section {
        title: "Batteries"
        visible: DeviceBatteryService.hasDevices

        PanelScroll {
            limit: Look.rowHeight * Look.visibleRows

            Repeater {
                model: ScriptModel {
                    values: DeviceBatteryService.upowerDevices
                }

                delegate: Battery {
                    required property var modelData

                    label: modelData.model
                    percent: Math.round(modelData.percentage * 100)
                    charging: modelData.state === UPowerDeviceState.Charging
                }
            }

            Repeater {
                model: ScriptModel {
                    values: DeviceBatteryService.bluetoothDevices
                    objectProp: "address"
                }

                delegate: Battery {
                    required property var modelData

                    label: modelData.name
                    percent: Math.round(modelData.battery * 100)
                }
            }
        }
    }

    Section {
        ListRow {
            icon: PhosphorIcons.lockSimple
            label: "Lock Screen"
            onTapped: {
                Quickshell.execDetached(["loginctl", "lock-session"]);
                panel.closeRequested();
            }
        }

        ListRow {
            id: logOut

            icon: PhosphorIcons.signOut
            label: "Log Out"
            onTapped: panel.powerRequested({
                row: logOut,
                title: "Log out?",
                action: "Log Out",
                progress: "Logging out...",
                after: ""
            })
        }

        ListRow {
            id: restart

            icon: PhosphorIcons.arrowClockwise
            label: "Restart"
            onTapped: panel.powerRequested({
                row: restart,
                title: "Restart?",
                action: "Restart",
                progress: "Restarting...",
                after: "systemctl reboot"
            })
        }

        ListRow {
            id: shutDown

            icon: PhosphorIcons.power
            label: "Shut Down"
            onTapped: panel.powerRequested({
                row: shutDown,
                title: "Shut down?",
                action: "Shut Down",
                progress: "Shutting down...",
                after: "shutdown -P 0"
            })
        }
    }
}
