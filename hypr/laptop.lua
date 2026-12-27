-- Laptop profile: screen scaling, brightness/media keys, tray applets, lock before sleep.
-- install.sh links this to ~/.config/hypr/hyprland.laptop.lua on machines with a battery.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
-- Built-in screen: "auto" picks 1.5x on a 15.6" 1080p panel, which is too big.
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })

local run  = hl.dsp.exec_cmd
local held = { locked = true, repeating = true }
hl.bind("XF86MonBrightnessUp",   run("brightnessctl set 5%+"), held)
hl.bind("XF86MonBrightnessDown", run("brightnessctl set 5%-"), held)
hl.bind("XF86AudioRaiseVolume",  run([[sh -c "pamixer -i 5; pamixer --get-volume > /tmp/wobpipe"]]), held)
hl.bind("XF86AudioLowerVolume",  run([[sh -c "pamixer -d 5; pamixer --get-volume > /tmp/wobpipe"]]), held)
hl.bind("XF86AudioMute",         run("pamixer -t"), { locked = true })
hl.bind("XF86AudioMicMute",      run("pamixer --default-source -t"), { locked = true })
hl.bind("XF86AudioPlay",         run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",         run("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev",         run("playerctl previous"), { locked = true })

hl.on("hyprland.start", function()
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    -- lock before the lid-close suspend; the lock stays in the foreground, so background it
    -- and give it time to cover the screen
    hl.exec_cmd([[swayidle -w before-sleep "sh ~/.config/scripts/lock & sleep 2"]])
end)
