-- Hyprland config (Lua), Hyprland 0.56.2 on the Dell (dell-arch)
-- Look: rotating cyan -> purple -> orange border + glow, dimmed inactive windows,
-- frosted glass behind transparent windows (kitty: background_opacity in kitty.conf).
-- Undo any change: cd ~/.config/hypr && git restore hyprland.lua

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- Main monitor (ASRock), landscape
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@120.00Hz",
    position = "0x0",
    scale    = "auto",
})

-- Portrait monitor (Dell), rotated 90 degrees
hl.monitor({
    output    = "DP-2",
    mode      = "preferred",
    position  = "1920x-400",
    scale     = "auto",
    transform = 1,
})

-- Laptop panel: off while the portrait monitor is on the desk.
-- To read comics on the panel: comment out "disabled" (and move the Dell off).
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "1920x-400",   -- same spot as the Dell: only ever enable one of them
    scale    = "auto",
    disabled = true,
})


---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local menu     = "hyprlauncher"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Old Deskflow / Lan Mouse autostart, kept for reference (Lan Mouse froze the desktop)
--hl.on("hyprland.start", function()
--    hl.exec_cmd("deskflow")
--    hl.exec_cmd("lan-mouse daemon")
--end)

-- Start the wallpaper daemon (reads ~/.config/hypr/hyprpaper.conf)
hl.on("hyprland.start", function ()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("iio-hyprland")  -- rotate the laptop panel (eDP-1) with the tilt sensor
    hl.exec_cmd("wvkbd-mobintl --hidden")  -- on-screen keyboard, starts hidden
    hl.exec_cmd("waybar -c /home/mike/.config/waybar/tablet.jsonc -s /home/mike/.config/waybar/tablet.css")  -- tap button for the keyboard
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 8,
        gaps_out = 24,

        border_size = 3,

        col = {
            -- cyan -> purple -> orange (keyboard colours); the angle rotates (see borderangle below)
            active_border   = { colors = {"rgba(33ccffee)", "rgba(c678ddee)", "rgba(ff9e64ee)"}, angle = 45 },
            inactive_border = "rgba(59595955)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 16,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        -- Dim unfocused windows so the active one stands out
        dim_inactive = true,
        dim_strength = 0.15,
        dim_special  = 0.4,    -- dim the screen behind the scratchpad

        shadow = {
            enabled        = true,
            range          = 20,
            render_power   = 3,
            color          = 0xcc000000,
            color_inactive = 0x66000000,
        },

        -- Frosted glass behind transparent windows (kitty: background_opacity in kitty.conf).
        -- Less frosted / more see-through: size = 4, passes = 2
        blur = {
            enabled  = true,
            size     = 6,
            passes   = 3,
            vibrancy = 0.2,
            popups   = true,
        },

        -- Soft inner glow on the active window, in the same colours as the border
        glow = {
            enabled        = true,
            range          = 12,
            render_power   = 3,
            color          = { colors = {"rgba(33ccff88)", "rgba(c678dd88)", "rgba(ff9e6488)"}, angle = 45 },
            color_inactive = "rgba(00000000)",   -- fully transparent = no glow on inactive windows
        },
    },

    animations = {
        enabled = true,
    },

    -- Hide the mouse cursor after 3 seconds without movement (games, videos)
    cursor = {
        inactive_timeout = 3,
    },
})

-- Animation curves, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
-- Rotating border and glow gradients: one full turn every 6 seconds (speed is in 100 ms units).
-- "loop" redraws every frame (a little extra GPU); to stop the rotation, delete style = "loop".
hl.animation({ leaf = "borderangle",   enabled = true,  speed = 60,   bezier = "linear",       style = "loop" })
hl.animation({ leaf = "glowangle",     enabled = true,  speed = 60,   bezier = "linear",       style = "loop" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 60%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 60%" })
hl.animation({ leaf = "windowsMove",   enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
-- Workspaces slide sideways; the scratchpad drops down from the top
hl.animation({ leaf = "workspaces",       enabled = true, speed = 3,    bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3,    bezier = "easeOutQuint", style = "slidevert" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })


-----------------
---- LAYOUTS ----
-----------------

hl.config({
    dwindle   = { preserve_split = true },               -- https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/
    master    = { new_status = "master" },               -- https://wiki.hypr.land/Configuring/Layouts/Master-Layout/
    scrolling = { fullscreen_on_one_column = true },     -- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
})

-- "Smart gaps" (no gaps when a workspace has one window). Uncomment all to use.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({ name = "no-gaps-wtv1", match = { float = false, workspace = "w[tv1]" }, border_size = 0, rounding = 0 })
-- hl.window_rule({ name = "no-gaps-f1",   match = { float = false, workspace = "f[1]" },   border_size = 0, rounding = 0 })


--------------
---- MISC ----
--------------

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- 0 or 1 disables the anime mascot wallpapers
        disable_hyprland_logo   = false,
        vrr = 2,   -- 0 = off, 1 = always, 2 = only for fullscreen windows (games)

        -- Game center: a new game (RetroArch) takes over full screen from ES-DE,
        -- and slow starters (shader compiling) get more time before "not responding"
        on_focus_under_fullscreen = 1,
        anr_missed_pings          = 5,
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
        kb_options = "caps:swapescape",   -- Caps Lock is Escape, Escape is Caps Lock
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,   -- -1.0 to 1.0; 0 means no change

        touchpad = {
            natural_scroll = false,
        },

        -- Touchscreen always belongs to the laptop panel (not the external monitors)
        touchdevice = {
            output = "eDP-1",
        },
    },
})
-- Three-finger horizontal swipe switches workspaces
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Windows: focus, move, resize --------------------------------------------
-- Same H/J/K/L letters everywhere; the extra modifier says what happens.
--   Super       + HJKL  focus
--   Super+Ctrl  + HJKL  move
--   Super+Alt   + HJKL  resize (hold to repeat)
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.move({ direction = "d" }))

hl.bind(mainMod .. " + ALT + H", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + L", hl.dsp.window.resize({ x = 40, y = 0, relative = true }),  { repeating = true })
hl.bind(mainMod .. " + ALT + K", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + J", hl.dsp.window.resize({ x = 0, y = 40, relative = true }),  { repeating = true })

-- Windows: state ------------------------------------------------------------
hl.bind(mainMod .. " + W", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
-- Dwindle layout (see ~/docs/hyprland-wiki/content/configuring/layouts/dwindle-layout.md)
hl.bind(mainMod .. " + E",         hl.dsp.layout("togglesplit"))   -- side by side <-> stacked
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.layout("swapsplit"))     -- swap the two halves

-- Windows: mouse (Super + left drag moves, Super + right drag resizes) -------
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspaces ----------------------------------------------------------------
-- Super + 1-0 goes to a workspace, Super+Shift + 1-0 sends the window there.
-- 1-5 are on the main monitor, 6-9 on the portrait monitor, 10 (0) is the game center
-- (on the main monitor for now; see the workspace rules at the bottom).
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad: a hidden workspace that slides over the current one
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Launchers -----------------------------------------------------------------
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))

-- Cheat sheet popup (Super + /): / searches, q closes
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd("kitty --class cheatsheet -e less -i /home/mike/linux-config/cheatsheet.md"))

-- Screen recording on/off (asks for a name; saves to ~/Videos)
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("/home/mike/.local/bin/screenrec"))
-- Apps ----------------------------------------------------------------------
-- Claude on the portrait monitor (workspace 6)
hl.bind(mainMod .. " + SHIFT + A", function()
    hl.dispatch(hl.dsp.focus({ workspace = 6 }))
    hl.dispatch(hl.dsp.exec_cmd('chromium --app="https://claude.ai" --no-first-run'))
end)

hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd('chromium --app="https://web.whatsapp.com/" --no-first-run --no-default-browser-check'))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd('chromium --app="https://trainingportal.linuxfoundation.org/learn/course/introduction-to-linux-lfs101" --no-first-run'))
-- Offline Wikipedia on the portrait monitor (workspace 7)
hl.bind(mainMod .. " + SHIFT + K", function()
    hl.dispatch(hl.dsp.focus({ workspace = 7 }))
    hl.dispatch(hl.dsp.exec_cmd("firefox -P kiwix --no-remote http://localhost:8080"))
end)
-- Offline Wikipedia on whatever workspace has focus (laptop panel, cafe)
hl.bind(mainMod .. " + CTRL + SHIFT + K", hl.dsp.exec_cmd("firefox -P kiwix --no-remote http://localhost:8080"))
-- Komga comic library (opens in the default Firefox, the laptop-panel browser)
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("firefox http://localhost:25600"))
-- System tools: Bluetooth and audio mixer
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("/usr/bin/blueman-manager"))
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("/usr/bin/pavucontrol"))
-- Laptop panel: comic shader on/off, and the live tuner in a floating window
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("/home/mike/.config/hypr/shaders/panel-shader.sh toggle"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("kitty --class panel-tune -e /home/mike/.config/hypr/shaders/panel-tune.sh"))
-- Projects ------------------------------------------------------------------
-- Warren: go underground (the burrow gets its own workspace, 5, on the main monitor)
hl.bind(mainMod .. " + SHIFT + U", function()
    hl.dispatch(hl.dsp.focus({ workspace = 5 }))
    hl.dispatch(hl.dsp.exec_cmd("/home/mike/.local/bin/warren-burrow"))
end)

-- Game center (Arch only; does nothing where ES-DE isn't installed)
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("~/.local/bin/es-de"))

-- Session -------------------------------------------------------------------
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Hardware keys: volume knob --------------------------------------------------
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })

-- Disabled ------------------------------------------------------------------
-- Universal copy/paste: send_shortcut leaves keys stuck on Hyprland 0.54-0.56
-- (hyprwm/Hyprland discussion #14099). Kitty's own Ctrl+C/Ctrl+V mapping is used instead.
--hl.bind(mainMod .. " + C", hl.dsp.send_shortcut({ mods = "CTRL",  key = "Insert", window = "activewindow" }))
--hl.bind(mainMod .. " + V", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert", window = "activewindow" }))


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- General ---------------------------------------------------------------------
local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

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

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Popups ----------------------------------------------------------------------
hl.window_rule({
    name   = "cheatsheet",
    match  = { class = "^cheatsheet$" },
    float  = true,
    size   = {"monitor_w * 0.6", "monitor_h * 0.8"},
    center = true,
})
hl.window_rule({
    name  = "panel-tune",
    match = { class = "^panel-tune$" },
    float = true,
    size  = {500, 300},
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

-- Game center -----------------------------------------------------------------
-- ES-DE fills the screen on the TV
hl.window_rule({
    name       = "game-center-esde",
    match      = { class = "^es-de$" },
    fullscreen = true,
    workspace  = "10",
})

-- RetroArch (emulators launched from ES-DE) opens full screen on the TV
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

-- Steam games (class steam_app_<number>) open full screen
hl.window_rule({
    name       = "steam-games-fullscreen",
    match      = { class = "^steam_app_.*" },
    fullscreen = true,
    workspace = "10"
})

-- Steam's own windows (main window, "Launching..." popup) go in the scratchpad
hl.window_rule({
    name      = "steam-hidden",
    match     = { class = "^steam$" },
    workspace = "special:magic silent",
})

-- Workspace placement -----------------------------------------------------------
-- Main monitor: workspaces 1-5 (left hand)
for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1", default = (i == 1) })
end

-- Portrait monitor: workspaces 6-9 (right hand)
for i = 6, 9 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-2", default = (i == 6) })
end

-- Workspace 10 (Super+0), home of the game center: on the main monitor (HDMI-A-1).
-- When the TV is connected again, put its output name here (check with: hyprctl monitors).
hl.workspace_rule({ workspace = "10", monitor = "HDMI-A-1" })

-- Azahar (3DS): the bottom screen ("Secondary Window") opens on the portrait monitor
hl.window_rule({
    name    = "azahar-bottom-screen",
    match   = { class = "^org.azahar_emu.Azahar$", title = ".*Secondary Window.*" },
    monitor = "DP-2 silent",
})
