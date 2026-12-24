# Settings tiles

Note the state first, click each tile twice, and compare. Check `hyprctl submap` says `qs-panel` before every click: Log Out, Restart and Shut Down are just below.

| Tile | What must change |
|---|---|
| Focus | `.doNotDisturb` in `settings.json`, and the bell in the bar |
| Night light | `systemctl --user is-active hyprsunset` |
| Idle lock | `idle-inhibit`: active when the tile is off |
| Microphone | `wpctl get-volume @DEFAULT_AUDIO_SOURCE@` |
| Case lights | `~/.local/state/lighting/current`; the tile says "Turning off" for about 10 s |
| HDR | `colorManagementPreset` of DP-1 in `hyprctl monitors -j`; the panel stays open |
