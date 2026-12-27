-- Hyprland 0.57+ Lua config, converted from hyprland.conf
-- Tuned for low-power / iGPU: no blur, shadows or animations.

local scripts = "~/.config/scripts"
local exec    = hl.dsp.exec_cmd

-- Monitors ---------------------------------------------------------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
-- hl.monitor({ output = "DP-1",     mode = "2560x1440@165", position = "0x0",    scale = 1 })
-- hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60",  position = "2560x0", scale = 1 })

-- Environment ------------------------------------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("GDK_BACKEND", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland")

-- Settings ---------------------------------------------------------------
hl.config({
    input = {
        kb_layout     = "us",
        follow_mouse  = 1,
        repeat_delay  = 400,
        repeat_rate   = 40,
        scroll_factor = 1.05,
        sensitivity   = 0.0,
        touchpad      = { natural_scroll = true },
    },
    general = {
        gaps_in       = 4,
        gaps_out      = 8,
        border_size   = 1,
        layout        = "dwindle",
        allow_tearing = false,
        col = {
            active_border   = "0xffa6e3a1",
            inactive_border = "0xff585b70",
        },
    },
    cursor     = { no_hardware_cursors = 1 }, -- keeps the pointer visible
    decoration = {
        rounding = 6,
        blur     = { enabled = false },
        shadow   = { enabled = false },
    },
    animations = { enabled = false },
    dwindle    = { force_split = 2 },
    binds      = { scroll_event_delay = 0, allow_workspace_cycles = true },
    misc = {
        disable_hyprland_logo        = true,
        allow_session_lock_restore   = true, -- lets hyprlock take over if the lock screen crashes
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,
    },
    render = { direct_scanout = 0 },
})

-- Workspaces: { key, id, name } ------------------------------------------
local workspaces = {
    { "R", 11, "一" }, { "S", 12, "二" }, { "T", 13, "三" }, { "X", 14, "四" },
    { "C", 15, "五" }, { "D", 16, "六" }, { "G", 17, "七" }, { "V", 18, "八" },
}
for _, w in ipairs(workspaces) do
    hl.workspace_rule({ workspace = tostring(w[2]), default_name = w[3], persistent = true })
    hl.bind("SUPER + " .. w[1],        hl.dsp.focus({ workspace = w[2] }))
    hl.bind("SUPER + CTRL + " .. w[1], hl.dsp.window.move({ workspace = w[2] }))
end
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })

-- Window and layer rules -------------------------------------------------
hl.window_rule({
    name = "maximized-no-border",
    match = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding = 0,
})
hl.window_rule({ name = "dunst-border", match = { class = "Dunst" }, border_size = 3 })
hl.window_rule({
    name = "hide-xwaylandvideobridge",
    match = { class = "^(xwaylandvideobridge)$" },
    opacity = "0.0 override 0.0 override",
    no_anim = true,
    no_focus = true,
})
hl.layer_rule({ name = "selection-no-anim", match = { namespace = "selection" }, no_anim = true })
hl.layer_rule({ name = "showkeys-no-anim",  match = { namespace = "showkeys" },  no_anim = true })

-- Autostart --------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("waybar")
    hl.exec_cmd("dunst")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme Adwaita-dark")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd([[sh -c "rm -f /tmp/wobpipe && mkfifo /tmp/wobpipe && tail -f /tmp/wobpipe | wob"]])
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd([[sh -c "sleep 1 && ~/.config/scripts/wallpaper-set"]])
    hl.dispatch(hl.dsp.focus({ workspace = 11 }))
end)

-- Apps -------------------------------------------------------------------
hl.bind("SUPER + Return",         exec("ghostty -e sh " .. scripts .. "/new_tmux_terminal.sh"))
hl.bind("SUPER + SHIFT + Return", exec("ghostty -e sh " .. scripts .. "/new_tmux_session_temporary.sh"))
hl.bind("SUPER + CTRL + Return",  exec("ghostty"))
hl.bind("SUPER + F",              exec("pkill wofi || wofi --show drun"))
hl.bind("SUPER + B",              exec("firefox"))

-- Windows ----------------------------------------------------------------
hl.bind("SUPER + Q",         hl.dsp.window.close())
hl.bind("SUPER + SHIFT + M", hl.dsp.exit())
hl.bind("SUPER + 4",         hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + 3",         hl.dsp.window.fullscreen())

hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + L", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }))

hl.bind("SUPER + M",         hl.dsp.layout("splitratio -0.05"))
hl.bind("SUPER + I",         hl.dsp.layout("splitratio +0.05"))
hl.bind("SUPER + N",         hl.dsp.window.cycle_next())
hl.bind("SUPER + E",         hl.dsp.window.cycle_next({ next = false }))
hl.bind("SUPER + SHIFT + N", hl.dsp.window.swap({ next = true }))
hl.bind("SUPER + SHIFT + E", hl.dsp.window.swap({ prev = true }))

hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273",  hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + SHIFT + mouse:276", hl.dsp.window.close())

-- Scripts, volume, screenshots -------------------------------------------
hl.bind("SUPER + SHIFT + L", exec("sh " .. scripts .. "/lock"))
hl.bind("SUPER + SHIFT + Z", exec("bash " .. scripts .. "/switch_keyboard_layout.sh"))
hl.bind("SUPER + SHIFT + W", exec("bash " .. scripts .. "/wallpaper-set"))
hl.bind("SUPER + SHIFT + A", exec("bash " .. scripts .. "/theme-switch"))

hl.bind("SUPER + W", exec([[sh -c "pamixer -d 2; pamixer --get-volume > /tmp/wobpipe"]]))
hl.bind("SUPER + P", exec([[sh -c "pamixer -i 2; pamixer --get-volume > /tmp/wobpipe"]]))
hl.bind("SUPER + 2", exec("pamixer -t"))
hl.bind("SUPER + U", exec("hyprshot -m region"))
hl.bind("SUPER + Y", exec("sh ~/.config/hypr/record.sh"))
-- Your old config also had SUPER + L take a screenshot, clashing with "focus right".
hl.bind("SUPER + SHIFT + U", exec("hyprshot -m output"))

-- Optional extras, each loaded only if present:
--   hyprland.laptop.lua  laptop.lua, linked by install.sh on laptops
--   hyprland.local.lua   performance.lua (install.sh --performance) or your own overrides
for _, name in ipairs({ "hyprland.laptop.lua", "hyprland.local.lua" }) do
    local path = os.getenv("HOME") .. "/.config/hypr/" .. name
    local f = io.open(path)
    if f then
        f:close()
        dofile(path)
    end
end
