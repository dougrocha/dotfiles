# Bar over fullscreen, and the tray

Use a window of your own: `setsid -f ghostty --class=qsv.test.one -e sleep 900`, and kill it by its pid.

| Do | What must happen |
|---|---|
| `super+f` on the window | It fills the monitor and the bar goes |
| Pointer at the top edge | A lower bar shows; it hides 1 s after the pointer leaves |
| `super+u` | The bar stays; again: it hides |
| `super+n` | The bar and the card show; Escape hides both |
| `super+f` again | The old size and the normal bar |
| Right click a tray icon, on either monitor | Its menu, on that monitor. Escape or the same click closes it |
| Look at the tray icons | White, like the other bar icons; the ones named in `tray.json` are solid. `tray.json` sets an app's icon, name and left click, and reloads when saved; the rest show the app's picture tinted the same white. A red dot on Discord means unread |
| Drag a tray icon (`qsv drag`) | The others make room, and `.tray.order` in `settings.json` follows |

- A left click opens the app itself (or what `tray.json` says), with the user's messages on the screen. Tray menus quit apps: click nothing in them.
