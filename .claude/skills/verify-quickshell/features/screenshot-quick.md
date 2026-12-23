# Quick screenshot

`qsv mark` before, `qsv captured NAME` after. Wait for an earlier toast to go: it lands in the picture.

| Do | What must happen |
|---|---|
| `super+ctrl+s` | A `qs.screenshot_overlay` layer on each monitor, no toolbar, no dim; the window under the pointer is outlined |
| Drag | One file of that size (±1 px) and no layer left |
| Click a window | A file of that window's `size`. Where windows overlap, the one focused last |
| Click a gap | The whole monitor |
| Click with a special workspace open | Its window under the pointer, or the whole monitor; never the window behind it |
| Drag on the second monitor, and across both | The right size: that is where coordinates broke before |
| Enter | Nothing; both layers stay |
| Escape, any overlay bind again, or opening a panel | No layer, nothing saved |
| `super+ctrl+shift+s` (text), then drag over a known line | The text in `wl-paste`, no file |
| `super+ctrl+q` (QR), then drag around a code (`qrencode -t ANSIUTF8 test123`) | Its content in `wl-paste`, a notification, no file |

- In the text and QR modes there is no outline and a click does nothing. That is correct.
- For a leaked border, compare `qsv edge-count FILE ACCENT` with a clean grab of the same area.
