# Password dialog

WARNING: each cancelled dialog counts as a failed login, and three within 15 minutes lock the user out for 10. Run `faillock --user "$USER"` first, open the dialog once, and never press Enter in it.

Start it from the desktop, since `pkexec` in an agent's shell finds no dialog: `hyprctl dispatch 'hl.dsp.exec_cmd("pkexec true")'`.

| Do | What must happen |
|---|---|
| Open it with a panel open | The panel closes, both monitors dim, the dialog is on the focused one (`qsv layers qs.polkit`: two) |
| Type | Dots in the field |
| Click outside | It stays |
| Escape | No layer left |
