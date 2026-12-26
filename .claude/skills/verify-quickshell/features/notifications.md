# Notifications

Do Not Disturb off (no bell in the bar), no panel open, and the pointer away from the stack.

| Do | What must happen |
|---|---|
| `qsv notify -a QsvTest "qsv normal" "body"` | A card (`qsv shot NAME panel`), gone after 5 s. With `-t MS`: after that time |
| `-u critical` | A card with a solid red tint that stays until it is closed, whatever `-t` says |
| The pointer on any card | All cards stay; they go on counting when it leaves |
| Click, right click, or the X that shows on hover | That card closes and goes to history |
| Six long ones (`-t 20000`) | Five cards and "1 more"; closing one brings up the sixth |
| Center open (`super+n`), then a normal one | No card, a new row under its app |
| Center open: the arrow keys, then Delete on a row | The list follows the focus, and that entry goes away |
| Center open, then a critical one | No card until the center closes, then the card |
| Do Not Disturb on (the Focus tile in settings), then both kinds | Only the critical one shows. A click on the bell turns it off |
| `-h int:value:50` | A card with a thin bar, and nothing in the history |
| `island post ID TEXT --progress 0.4`, then again with 0.8 | One card; its bar moves and its time starts again. `island clear ID` closes it |
| `island run -m TEXT -- CMD` | A card until CMD ends, then "TEXT done" for 5 s, or a red "TEXT failed" that stays |

- Cards also show over a browser in fullscreen (`super+f`). Any other fullscreen window covers them.
- No card can also mean a rule: `notificationRules` in `~/.local/state/quickshell/settings.json`.
- After a reload during a test, `qsv cleanup` can't close the restored cards. Click them.
- With `-A`, `notify-send` waits for the click: run it in the background, and never as critical.
- The history holds 50, so tests push out real entries. Copy `~/.local/state/quickshell/notifications.json` first; put it back and save a changed QML file, because the shell reads it only on a reload.
- Test titles stay in the history. Remove them with the X on the QsvTest group. "Clear all" removes the user's real history.
