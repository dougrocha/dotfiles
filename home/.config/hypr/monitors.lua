hl.env("GDK_SCALE", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "1",
})

DP1 = {
    output = "DP-1",
    mode = "2560x1440@240",
    position = "0x0",
    scale = "1",
    vrr = 2,
}
hl.monitor(DP1)

hl.monitor({
    output = "DP-2",
    mode = "2560x1440@144",
    position = "2560x0",
    scale = "1",
})

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})
