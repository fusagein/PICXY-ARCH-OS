-- 🖤 PICXY ARCH OS — Hyprland Lua config (0.55+)
-- Rice based on tobiaisu's "yet another rice" (unixporn/1b7z7ll), ported to
-- the official hl.* Lua API from hyprwm/Hyprland example/hyprland.lua.

------------------
---- MONITORS ----
------------------
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

------------------------
---- LOOK AND FEEL ----
------------------------
hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = 12,
        border_size = 2,
        col = {
            active_border   = "rgba(9e948966)",
            inactive_border = "rgba(9e948922)",
        },
        layout         = "dwindle",
        allow_tearing  = false,
    },

    decoration = {
        rounding = 5,
        shadow = {
            enabled      = true,
            range        = 10,
            render_power = 2,
            color        = 0x881c1d15,
        },
        blur = {
            enabled    = true,
            size       = 6,
            passes     = 3,
            vibrancy   = 0,
            noise      = 0.09,
            contrast   = 1,
            brightness = 0.9,
        },
    },

    animations = { enabled = true },

    input = {
        kb_layout   = "us,ir",
        follow_mouse = 1,
        sensitivity = -0.25,
        touchpad = { natural_scroll = true },
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color        = "rgba(15130fff)",
    },
})

-- Warm rice curves (from the original hyprlang config)
hl.curve("picxy", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windows",    enabled = true, speed = 7,    bezier = "picxy" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7,    bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 7,    bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6,    bezier = "default" })

-- Blur the waybar layer (non-fatal if the field name ever changes)
pcall(function()
    hl.layer_rule({
        name  = "picxy-blur-waybar",
        match = { namespace = "^waybar$" },
        blur  = true,
    })
end)

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper >/tmp/picxy-hyprpaper.log 2>&1")
    hl.exec_cmd([[
        waybar >/tmp/picxy-waybar.log 2>&1 &
        sleep 5
        if pgrep -x waybar >/dev/null; then
            echo PICXY_WAYBAR_OK > /dev/ttyS0
        else
            echo PICXY_WAYBAR_FAIL > /dev/ttyS0
        fi
    ]])
end)

hl.env("XCURSOR_SIZE", "24")

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"
local terminal = "foot"
local menu = "fuzzel"

hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal), { description = "Terminal" })
hl.bind(mainMod .. " + R",      hl.dsp.exec_cmd(menu),      { description = "Launcher" })
hl.bind(mainMod .. " + W",      hl.dsp.window.close(),      { description = "Close window" })
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P",      hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit"))

-- exit (two modifiers must be written "SUPER + ALT + Q" — "SUPERALT" is
-- parsed as a key name and rejected)
pcall(function()
    hl.bind("SUPER + ALT + Q", hl.dsp.exit(), { description = "Exit Hyprland" })
end)

-- hardware keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),   { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 5%+"),                          { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"),                          { locked = true, repeating = true })

-- screenshot
hl.bind("Print", hl.dsp.exec_cmd([[grim -g "$(slurp)" /tmp/picxy-shot.png]]), { locked = true })

-- keyboard layout switch
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout at-translated-set-2-keyboard next"))

-- focus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- move / resize with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------
-- Ignore maximize requests from apps (same as the original rice rule)
hl.window_rule({
    name  = "picxy-suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})
