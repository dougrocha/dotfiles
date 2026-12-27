# Bar panels

| Way in | What must happen |
|---|---|
| Click the song title, Bluetooth, speaker, gear or clock in the primary bar | Its card opens there, the notification center in the middle (`qsv shot NAME center`); `hyprctl submap` says `qs-panel` |
| Look at the other monitor's bar | Only its workspaces and the clock. A click on the clock opens the center on the primary monitor |
| `super+n`, `super+comma` | The notification center, settings. Again: closed |
| `super+period` | The music panel, also with nothing playing |
| Another control while a card is open | The new card replaces the old one |
| The same control, a click on the desktop, or Escape | No card; the submap says `default` |

- Tab, the arrow keys, Return and Space work in every card. Forgetting a Bluetooth device, logging out, restarting and shutting down ask first.
- A click on an empty part of the primary bar does not close a card. That is correct.
- The Do Not Disturb bell appears at the right end and moves the other controls, and so do the song title, the recording time and the microphone.
- Cards change the real machine: rows switch the sound device or disconnect Bluetooth, the settings act at once, a right click on the clock changes its saved format, and so does a weekday header in the calendar.
