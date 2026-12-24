# Fullscreen screenshot

Close panels, the editor and earlier toasts first: they land in the pictures. `qsv mark` before, `qsv captured NAME` after.

| Do | What must happen |
|---|---|
| `super+shift+p` | One file per monitor, named after it; the clipboard holds the last one |
| Look within 5 s (`qsv shot NAME capture-toast`) | One card with a thumbnail per monitor (layer `qs.screenshot_toast`), then gone |
| Pointer on the card | It stays; it goes on counting when the pointer leaves |
| Click a thumbnail | The toast goes and the editor opens the first monitor's file, whichever you clicked |
| Drag the card into an app (`bin/share-page` has a target) | The app gets every file. The card goes 5 s later, not at once: Hyprland 0.57 does not report the drop |
| In the editor: draw, then `ctrl+s` | A new `-annotated-` file beside the original. Escape closes and drops the marks |
| Another capture after that click | Its toast also goes by itself |

- With an overlay still open it waits 3 s, then saves nothing and sends a critical notification.
- The bind ignores the toolbar's options, such as the folder and the pointer.
- Two captures in the same second write the same file.
