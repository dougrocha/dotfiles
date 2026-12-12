pragma ComponentBehavior: Bound

import Quickshell
import qs.Services

Variants {
    model: ScreensaverService.active ? Quickshell.screens : []

    delegate: ScreensaverWindow {}
}
