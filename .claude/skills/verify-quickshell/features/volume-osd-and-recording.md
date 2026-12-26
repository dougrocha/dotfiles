# Volume, mic and recording

The display sits near the bottom of the primary monitor (`qsv shot NAME volume`) and lets clicks through. The rest is in the bar.

| Do | What must happen |
|---|---|
| `volumeup`, `volumedown`, `mute` | The volume, or "muted", for 1.5 s, also over fullscreen and for the first change after a reload |
| `micmute` | The mic with "muted", then "live" |
| A volume key with the sound card open | No display |
| An app uses the mic | A yellow microphone among the icons |
| `super+ctrl+r` | A red dot and the time within 2 s. The time goes on after a reload |
| Click the time, or the bind again | The recording stops, and a toast names the file. A double click must not start a new one |

- Before you mute the mic, look for a call: `pactl list short source-outputs`. Put volume and mutes back.
- The bind also ends a recording the user runs: check `pgrep -x gpu-screen-reco` first. Delete only the files you made in `~/Videos`.
