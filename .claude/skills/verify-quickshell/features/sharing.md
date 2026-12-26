# Screen sharing

`setsid -f bin/share-page > LOG` opens a local page that shows its own share and logs what it receives. Close its window by pid.

| Do | What must happen |
|---|---|
| Click Share | The picker: windows, outputs, region. Escape closes it, and again the browser's question |
| Pick an output, a window or a region, then Share | The picture on the page, and its size in the log: `receiving 2560x1440` |
| Look at the bar | A red dot and "Shared"; pointing at it names the app, also after a reload |
| Record at the same time (`super+ctrl+r`) | The recording time beside "Shared"; after a click on the time, only "Shared" |
| Stop on the page | "Shared" is gone |

- Share the monitor without private windows on it: the picker shows a preview of every window.
