 ------------------
 ---- MONITORS ----
 ------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@180.00Hz",
    position = "0x0",
    scale    = "auto",
})

hl.monitor({
    output   = "DP-1",
    mode     = "preferred",
    position = "1920x-400",
    scale    = "auto",
    transform = 1,
    
})

hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "3000x0",
    scale    = "auto",
    disabled = true,

})
 
-- TV: 1080p at 60 Hz (smooth for games; 4K here only runs at 30 Hz)
hl.monitor({
    output   = "DP-2",
    mode     = "1920x1080@60.00Hz",
    position = "3000x0",
    scale    = "auto",
})
---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "hyprlauncher"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function () 
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

--hl.on("hyprland.start", function()
--    hl.exec_cmd("deskflow")
  --  hl.exec_cmd("lan-mouse daemon")
--end)



-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 20,

        border_size = 2,

        col = {
            active_border   = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

 
   -- Hide the mouse cursor after 3 seconds without movement (games, videos)
hl.config({
    cursor = {
       inactive_timeout = 3,
    },
})


-- Game center: a new game (RetroArch) takes over full screen from ES-DE,
-- and slow starters (shader compiling) get more time before "not responding"
hl.config({
    misc = {
        on_focus_under_fullscreen = 1,
        anr_missed_pings = 5,
    },
})


-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------
-- Old Omarchy Bindings

hl.bind("SUPER + CTRL + Left", function() hl.dispatch(hl.dsp.window.move({ direction = "l" })) end)
hl.bind("SUPER + CTRL + Right", function() hl.dispatch(hl.dsp.window.move({ direction = "r" })) end)
hl.bind("SUPER + CTRL + Up",   function() hl.dispatch(hl.dsp.window.move({ direction = "u" })) end)
hl.bind("SUPER + CTRL + Down", function() hl.dispatch(hl.dsp.window.move({ direction = "d" })) end) 

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + W", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.window.float({ action = "toggle" }))  
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.layout("togglesplit"))    -- dwindle only

 -- Universal copy / paste (works in terminals and browsers)
--hl.bind(mainMod .. " + C", hl.dsp.send_shortcut({ mods = "CTRL",  key = "Insert", window = "activewindow" }))
--hl.bind(mainMod .. " + V", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert", window = "activewindow" }))

-- Claude on the portrait monitor (workspace 6)
hl.bind(mainMod .. " + SHIFT + A", function()
    hl.dispatch(hl.dsp.focus({ workspace = 6 }))
    hl.dispatch(hl.dsp.exec_cmd("/home/mike/.local/bin/webapp https://claude.ai"))
end)

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("/usr/bin/blueman-manager"))
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("/usr/bin/pavucontrol"))

--VoxType
hl.bind("F9", hl.dsp.exec_cmd("voxtype record toggle"))
-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + H",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J",  hl.dsp.focus({ direction = "down" }))

 hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

--Applications

--Game Station
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("~/.local/bin/es-de"))


--WhatsApp
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd('chromium --app="https://web.whatsapp.com/" --no-first-run --no-default-browser-check'))

--ChatGPT
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd('chromium --app="https://chatgpt.com/c/6abde899-6c78-83eb-a7e6-025f76f73fc3" --no-first-run --no-default-browser-check'))
--Linux Foundation Introduction to Linux LFS101
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd('chromium --app="https://trainingportal.linuxfoundation.org/learn/course/introduction-to-linux-lfs101" --no-first-run'))


--Calibre (book library)
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("calibre")) 
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("/home/mike/.local/bin/webapp https://www.google.com/maps"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("/home/mike/.local/bin/webapp https://earth.google.com/web/"))
-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Warren: go underground (the burrow gets its own workspace, 5, on the main monitor)
hl.bind(mainMod .. " + SHIFT + U", function()
    hl.dispatch(hl.dsp.focus({ workspace = 5 }))
    hl.dispatch(hl.dsp.exec_cmd("/home/mike/.local/bin/warren-burrow"))
end)

-- Launch Apps
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("firefox"))

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Warren: the burrow, a floating terminal framed in earth
hl.window_rule({
    name  = "warren-burrow",
    match = { class = "^warren-burrow$" },

    float        = true,
    size         = {1344, 810},
    center       = true,
    border_size  = 12,
    border_color = "rgb(6b4a2e)",
    rounding     = 18,
}) 
-- Game center: ES-DE fills the screen
hl.window_rule({
    name       = "game-center-esde",
    match      = { class = "^es-de$" },
    fullscreen = true,
    workspace  = "10",
})

-- Steam games (class steam_app_<number>) open full screen
hl.window_rule({
    name       = "steam-games-fullscreen",
    match      = { class = "^steam_app_.*" },
    fullscreen = true,
})

-- Steam's own windows (main window, "Launching..." popup) go in the drawer
hl.window_rule({
    name      = "steam-hidden",
    match     = { class = "^steam$" },
    workspace = "special:magic silent",
}) 
 -- RetroArch (emulators launched from ES-DE) opens full screen
hl.window_rule({
    name       = "retroarch-fullscreen",
    match      = { class = "^com.libretro.RetroArch$" },
    fullscreen = true,
    workspace  = "10",
})

-- zelda3 (snesrev port) opens full screen on the TV
hl.window_rule({
    name       = "zelda3-fullscreen",
    match      = { class = "^zelda3$" },
    fullscreen = true,
    workspace  = "10",
})

-- Local AI helper: Super+I slides in a terminal chatting with linuxhelp (Gemma)
hl.workspace_rule({
    workspace        = "special:llm",
    on_created_empty = "kitty --class llmhelp -e ollama run linuxhelp --think=false",
})
-- Deeper AI guide: Super+Shift+I for history, philosophy and the "why" (sage, thinking on)
hl.workspace_rule({
    workspace        = "special:sage",
    on_created_empty = "kitty --class llmsage -e ollama run sage",
})

hl.window_rule({
    name   = "llm-sage",
    match  = { class = "^llmsage$" },
    float  = true,
    size   = {"monitor_w * 0.5", "monitor_h * 0.7"},
    center = true,
})

hl.bind(mainMod .. " + SHIFT + I", hl.dsp.workspace.toggle_special("sage"))

hl.window_rule({
    name   = "llm-helper",
    match  = { class = "^llmhelp$" },
    float  = true,
    size   = {"monitor_w * 0.5", "monitor_h * 0.6"},
    center = true,
})

hl.bind(mainMod .. " + I", hl.dsp.workspace.toggle_special("llm"))

 -- Main monitor: workspaces 1-5 (left hand)
for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1", default = (i == 1) })
end

-- Portrait monitor: workspaces 6-9 (right hand)
for i = 6, 9 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1", default = (i == 6) })
end

-- TV: workspace 10 (Super+0), home of the game center
hl.workspace_rule({ workspace = "10", monitor = "DP-2", default = true })
