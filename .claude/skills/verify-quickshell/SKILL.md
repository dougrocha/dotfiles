---
name: verify-quickshell
description: Drive the running quickshell shell on Hyprland with real keyboard and pointer input and prove what it does with screen captures. Use after a change to a QML file in home/.config/quickshell to read the reload log and look at the surface, to reproduce a shell bug, or when a fix must be shown working.
---

# Verify quickshell

One tool, `.claude/skills/verify-quickshell/bin/qsv`. Run `qsv help` for its commands. It drives the user's own session.

- NEVER start or kill Quickshell (`qs`, `quickshell`, `qs kill`). One runs already, and a second makes a second bar.
- After an edit, run `qsv log`. Read it again after you open the surface: some errors show only then.
- To look at a change: `qsv start NAME`, `qsv open sound-panel`, `qsv shot after panel`, read the picture, `qsv hide sound-panel`. After a change to `Theme.qml`, look at every surface that uses the token.

## Prove a user path

Run `qsv doctor` first, and again when a result looks wrong.

- Use real input (`qsv key`, `click`, `drag`). IPC (`qsv open`, `qs ipc call`) only sets up; it proves nothing about how the user gets there.
- `qsv reset` before each case. A held key or an open overlay from a failed case breaks the next one, and most binds toggle.
- Check the effect as well as the pixels: the saved file, the setting, the mapped layer. Say which way in you drove; the others are not verified.
- Take positions from a shot, `qsv doctor` or `hyprctl clients -j` on every run. Bar controls move with the clock text and the Do Not Disturb bell.
- Compare a pixel claim with a clean grab of the same area. Colors come from the wallpaper: read them from `palette.json`.
- `qsv cleanup` at the end and after a failure. Restore settings, workspaces and fullscreen yourself. Tell the user that each capture replaced their clipboard.

[features/README.md](features/README.md) lists every way in to each feature. Read its file before you drive it.

## Traps

- Hyprland binds ignore `wtype`; only `qsv key` fires them.
- `hyprctl dispatch` takes Lua here: `hyprctl dispatch 'hl.dsp.focus({ monitor = "DP-1" })'`, `'hl.dsp.workspace.toggle_special("discord")'`.
- Focus follows the pointer, and the focused monitor decides some results. Set it first.
- Panels are popups, not layers, so `qsv layers` doesn't list them. Prove them with a shot; a tooltip left under the pointer isn't a card. The music panel is part of the `qs.island` layer.
- In the settings panel, Log Out, Restart and Shut Down act on one click, with no question. Never click near them.
- A new inline `component` name fails to hot reload with "is not a type" although the code is right. Put it in its own file, or ask the user to restart Quickshell.
- `console.log` may not reach `qs log`. Write a temporary probe to a file under `~/.cache` with `Quickshell.execDetached`, and remove it.
