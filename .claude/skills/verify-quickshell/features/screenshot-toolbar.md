# Screenshot toolbar

It opens in the mode used last. Read `screenshot` in `~/.local/state/quickshell/settings.json` first and restore it by clicking: the shell doesn't read edits to that file. Buttons, left to right: close, region, window, fullscreen, video, Options, Capture.

| Do | What must happen |
|---|---|
| `super+ctrl+alt+s` | The toolbar on the primary monitor, the overlay on all |
| Region, drag, Enter or Capture | Dim outside the selection, then one file of that size |
| Window, click a window | No dim; a file of that window's size. In a gap: nothing |
| Fullscreen, Capture | One file per monitor, one toast |
| Options, a timer, then Enter | "Cancel" and the seconds; the file only after them |
| Cancel, Escape or the bind again in the countdown | No layer, and still no file when the time is over |
| A click on the background | Closes Options if open; else, in fullscreen mode, the toolbar |

- DANGER: turning Remember last selection off deletes every saved region, and a selection across both monitors deletes one. Write the regions down first, and drag them again after.
- Enter in region mode does nothing without a selection, drawn or remembered. That is correct.
- With no timer there is no countdown.
- Leave video alone unless the task is about recording: it stops a recording that already runs.
