# Bar panels

| Way in | What must happen |
|---|---|
| Click Bluetooth, speaker, gear or clock in the primary bar | Its card opens there; `hyprctl submap` says `qs-panel` |
| The same in the other monitor's bar | The card still opens on the primary monitor |
| `super+n`, `super+comma` | The notification center, settings. Again: closed |
| `super+period`, or a click on the Island | The music panel, also with nothing playing (`qsv shot NAME music`) |
| Another control while a card is open | The new card replaces the old one |
| The same control, a click on the desktop, or Escape | No card; the submap says `default` |

- A click on an empty part of the primary bar does not close a card. That is correct.
- A click on the Island dismisses a posted activity, when one shows, instead of opening the music panel. The Island hides when nothing is active; don't start playback to test it.
- The Do Not Disturb bell appears between the gear and the clock and moves the other controls.
- Cards change the real machine: rows switch the sound device or disconnect Bluetooth, the tiles act at once, a right click on the clock changes its saved format, and so does a weekday header in the calendar.
