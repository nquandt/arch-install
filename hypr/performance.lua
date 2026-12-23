-- Performance profile: blur, shadows, animations (install.sh --performance)
hl.config({
    decoration = {
        rounding = 8,
        blur   = { enabled = true, size = 1, passes = 3, brightness = 1, contrast = 1 },
        shadow = { enabled = true, range = 7, render_power = 3 },
    },
    animations = { enabled = true },
})

hl.layer_rule({ name = "wofi-blur",   match = { namespace = "wofi" },   blur = true, ignore_alpha = 0 })
hl.layer_rule({ name = "waybar-blur", match = { namespace = "waybar" }, blur = true })

local function bezier(name, x1, y1, x2, y2)
    hl.curve(name, { type = "bezier", points = { { x1, y1 }, { x2, y2 } } })
end
bezier("md3_decel",  0.05, 0.7,  0.1, 1)
bezier("md3_accel",  0.3,  0,    0.8, 0.15)
bezier("menu_decel", 0.1,  1,    0,   1)
bezier("menu_accel", 0.38, 0.04, 1,   0.07)

local function anim(leaf, speed, curve, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = curve, style = style })
end
anim("windows",          3,   "md3_decel",  "popin 60%")
anim("windowsIn",        3,   "md3_decel",  "popin 60%")
anim("windowsOut",       3,   "md3_accel",  "popin 60%")
anim("border",           10,  "default")
anim("fade",             3,   "md3_decel")
anim("layersIn",         3,   "menu_decel", "slide")
anim("layersOut",        1.6, "menu_accel")
anim("fadeLayersIn",     2,   "menu_decel")
anim("fadeLayersOut",    4.5, "menu_accel")
anim("workspaces",       2.6, "menu_decel", "slidefade 20%")
anim("specialWorkspace", 3,   "md3_decel",  "slidevert")
