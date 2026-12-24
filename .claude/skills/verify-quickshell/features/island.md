# Island

Look with `qsv shot NAME music`; `island state` says what it holds. `island` posts activities.

| Do | What must happen |
|---|---|
| `volumeup`, `volumedown`, `mute` | The level for 1.5 s, also for the first change after a reload |
| `micmute` | The mic with "Muted", then "Live" |
| A volume key with the sound card open | Nothing on the Island |
| `island post ID TEXT -t 60 --progress 0.4` | The text and a bar until it is cleared. A click dismisses it |
| `island toast TEXT -t 2` | The text, gone after 2 s |
| `super+ctrl+r` | "Recording" within 2 s, also after a reload |
| Click "Recording" | It grows a Stop button. Stop, or the bind again, ends it, and a toast names the file |

- Before you mute the mic, look for a call: `pactl list short source-outputs`. Put volume and mutes back.
- The bind also ends a recording the user runs: check `pgrep -x gpu-screen-reco` first. Delete only the files you made in `~/Videos`.
