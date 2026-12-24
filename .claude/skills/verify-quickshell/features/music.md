# Music

Cider is on the special workspace (`super+s`). Note the queue, position and state first and put them back; `playerctl -p cider` drives it. Keep a window of your own on the workspace.

| Do | What must happen |
|---|---|
| Play | "Title - artist" on the Island |
| Next song | A notice with the cover for 5 s. Its button skips and opens nothing; the rest of it opens the panel |
| Next song with Cider on the screen | No notice |
| Click the Island | The panel: cover, times that run, the buttons |
| Click or drag the bar | `playerctl position` jumps there; the far end goes to the next song |
| Back | The start of the song, or the song before within its first 3 s |

- With no window on the workspace, closing the panel with the pointer on it slides Cider in: Hyprland gives the focus back to the last window, though it is hidden.
