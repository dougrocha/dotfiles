# Music

Cider is on the special workspace (`super+s`). Note the queue, position and state first and put them back; `playerctl -p cider` drives it. Keep a window of your own on the workspace.

| Do | What must happen |
|---|---|
| Play | The title before the tray icons of the primary bar, at most 200 px. It stays while paused |
| Next song | The new title, no notice |
| Click the title | The panel: cover, times that run, the buttons |
| Close the player | No title. `super+period` says "Nothing playing" |
| Click or drag the bar | `playerctl position` jumps there; the far end goes to the next song |
| Back | The start of the song, or the song before within its first 3 s |

- With no window on the workspace, closing the panel with the pointer on it slides Cider in: Hyprland gives the focus back to the last window, though it is hidden.
