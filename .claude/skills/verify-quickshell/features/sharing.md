# Screen sharing

`setsid -f bin/share-page > LOG` opens a local page that shows its own share and logs what it receives. Close its window by pid.

| Do | What must happen |
|---|---|
| Click Share | The picker: windows, outputs, region. Escape closes it, and again the browser's question |
| Pick an output, a window or a region, then Share | The picture on the page, and its size in the log: `receiving 2560x1440` |
| Look at the Island | "Screen shared"; a click names the app, also after a reload |
| Record at the same time (`super+ctrl+r`) | "Recording" with the app and Stop; after Stop, "Screen shared" again |
| Stop on the page | The Island is empty |

- Share the monitor without private windows on it: the picker shows a preview of every window.
