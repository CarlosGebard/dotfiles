-- Hyprland 0.56+ configuration. The legacy hyprland.conf is retained only as
-- a rollback reference; Hyprland loads this Lua file by default.

local terminal = "kitty"
local fileManager = "nemo"
local menu = "rofi -modi \"Rofi:" .. os.getenv("HOME") .. "/.local/bin/rofi-whitelist\" -show Rofi -show-icons"
local mainMod = "SUPER"

hl.monitor({ output = "DP-1", disabled = false, mode = "3840x2160@60", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", disabled = false, mode = "2560x1440@59.95", position = "auto", scale = 1 })
hl.monitor({ output = "DP-2", disabled = false, mode = "2560x1440@59.95", position = "auto", scale = 1 })
hl.monitor({ output = "eDP-1", disabled = false, mode = "preferred", position = "auto", scale = 2 })
hl.monitor({ output = "HEADLESS-2", disabled = true })

hl.env("GDK_SCALE", "1")
hl.env("GDK_DPI_SCALE", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_SCALE_FACTOR", "1")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_SIZE", "20")
hl.env("GTK_THEME", "Adwaita:dark")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("QT6_QPA_PLATFORMTHEME", "qt6ct")

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("systemctl --user start hyprland-session.target")
    hl.exec_cmd("hyprctl output create headless HEADLESS-2")
    hl.exec_cmd("waybar & swaync & hyprpaper & nm-applet --indicator & blueman-applet")
    hl.exec_cmd("~/.local/bin/desktop-island")
    hl.exec_cmd("udiskie -t")
end)

hl.config({
    general = {
        gaps_in = 1,
        gaps_out = 1,
        border_size = 0,
        col = {
            active_border = { colors = { "rgba(000000ff)", "rgba(000000ff)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 2,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },
        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    master = { new_status = "master" },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
    input = {
        kb_layout = "us,latam",
        kb_options = "caps:backspace,compose:menu",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = true },
    },
})

local function move_normal_workspaces_to(monitor)
    for _, workspace in ipairs(hl.get_workspaces()) do
        if not workspace.special then
            hl.dispatch(hl.dsp.workspace.move({ workspace = workspace.id, monitor = monitor }))
        end
    end
end

hl.on("monitor.added", function(monitor)
    hl.exec_cmd("sleep 0.5; ~/.local/bin/desktop-wallpaper-backend restore")
end)

hl.on("monitor.removed", function(monitor)
    if monitor.name:match("^eDP%-") or monitor.name:match("^HEADLESS%-") then
        return
    end

    hl.monitor({ output = "eDP-1", disabled = false, mode = "preferred", position = "auto", scale = "auto" })
    move_normal_workspaces_to("eDP-1")
end)

hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

local function command(keys, shellCommand, opts)
    hl.bind(keys, hl.dsp.exec_cmd(shellCommand), opts)
end

hl.bind("code:22", hl.dsp.exec_cmd("true"))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
command(mainMod .. " + Q", "~/.local/bin/media-center")
hl.bind(mainMod .. " + DELETE", hl.dsp.exit())
command(mainMod .. " + E", fileManager)
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
command(mainMod .. " + A", menu)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
command("SUPER + N", "swaync-client -t")
command(mainMod .. " + code:49", "~/.local/bin/desktop-island-toggle")
command("F12", "hyprshot -m region -o ~/Documents/02-Resources/Pictures/Screenshots")
command(mainMod .. " + T", terminal .. " -e tmux")
command(mainMod .. " + B", "helium")
command(mainMod .. " + ESCAPE", "~/.local/bin/desktop-logout")
command(mainMod .. " + S", "~/.local/bin/desktop-display-center")
command(mainMod .. " + W", "~/.local/bin/desktop-wallpaper")
command("SUPER + F7", "~/.local/bin/tablet-display toggle")

hl.bind(mainMod .. " + SHIFT + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + left", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ workspace = "r+1" }))

command("XF86AudioRaiseVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+", { repeating = true })
command("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", { repeating = true })
command("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
command("SUPER + F5", "~/.local/bin/warm-light.sh")
command("SUPER + SPACE", "hyprctl switchxkblayout current next")
command("SUPER + O", "~/.local/bin/super-o-codex.sh")

for workspace = 1, 10 do
    local key = workspace % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

command("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true, repeating = true })
command("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true, repeating = true })
command("XF86MonBrightnessUp", "brightnessctl -e4 -n2 set 5%+", { locked = true, repeating = true })
command("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-", { locked = true, repeating = true })
command("XF86AudioNext", "playerctl next", { locked = true })
command("XF86AudioPause", "playerctl play-pause", { locked = true })
command("XF86AudioPlay", "playerctl play-pause", { locked = true })
command("XF86AudioPrev", "playerctl previous", { locked = true })

hl.window_rule({
    name = "kitty-no-fullscreen",
    match = { class = "^(kitty)$" },
    suppress_event = "fullscreen",
    fullscreen_state = "0 0",
})
hl.window_rule({ name = "code-opacity", match = { class = "^(Code)$" }, opacity = "0.95 0.95" })
hl.window_rule({ name = "spotify-opacity", match = { class = "^(Spotify)$" }, opacity = "0.95 0.95" })
hl.window_rule({ name = "nemo-opacity", match = { class = "^(Nemo)$" }, opacity = "0.85 0.85" })
