-- MONITORS
local monitor1 = "desc:LG Electronics LG ULTRAGEAR 303MANJBZK27"
local monitor2 = "desc:ASUSTek COMPUTER INC PA24A J9LMQS047326"
local monitor3 = "desc:BOE 0x0B6A"
local monitor4 = "desc:Samsung Electric Company LS27A600U HNMTC01029"
hl.monitor({ output = monitor1, mode = "2560x1440@144", position = "0x0", scale = "1", vrr = 0, bitdepth = 10, supports_hdr = 1 })
hl.monitor({ output = monitor2, mode = "1920x1200@60", position = "-1920x150", scale = "1", bitdepth = 8 })
hl.monitor({ output = monitor3, mode = "2560x1440@120", position = "0x0", scale = "1" })
hl.monitor({ output = monitor4, mode = "preferred", position = "0x-1440", scale = "1" })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })

-- AUTOSTART
local restart = function(...)	for _, v in ipairs({...}) do hl.exec_cmd("pkill " .. tostring(v) .. "; " .. tostring(v)) end end
local start = function(...) for _, v in ipairs({...}) do hl.exec_cmd("pidof " .. tostring(v) .. " || " .. tostring(v)) end end
local toggle = function(...) for _, v in ipairs({...}) do hl.exec_cmd("pkill " .. tostring(v) .. " || " .. tostring(v)) end end
hl.on("hyprland.start", function()
	restart("waybar", "hyprpaper", "hypridle", "hyprsunset", "syncthing", "swaync", "ibus start --type wayland")
	hl.exec_cmd("easyeffects --service-mode -w")
	hl.exec_cmd("wl-paste --watch cliphist store")
end)
hl.on("config.reloaded", function()
	restart("waybar", "hyprpaper", "swaync", "ibus start --type wayland")
	start("hypridle", "hyprsunset", "syncthing")
end)
---- https://github.com/hyprwm/Hyprland/issues/2614
hl.exec_cmd("systemd-inhibit --who=\"Hyprland config\" --why=\"wlogout keybind\" --what=handle-power-key --mode=block sleep infinity & echo $! > /tmp/.hyprland-systemd-inhibit")
hl.on("hyprland.shutdown", function () hl.exec_cmd("kill -9 \"$(cat /tmp/.hyprland-systemd-inhibit)\"") end)

-- ENV
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland") -- qt theming
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("XDG_MENU_PREFIX", "plasma-") -- dolphin mime fix
hl.env("GTK_IM_MODULE", "ibus")
hl.env("QT_IM_MODULE", "ibus")

-- PERMS
hl.config({ ecosystem = { enforce_permissions = true } })
hl.permission("/usr/bin/grim", "screencopy", "allow")
hl.permission("/usr/bin/hyprlock", "screencopy", "allow")
hl.permission("/usr/lib/xdg-desktop-portal-hyprland", "screencopy", "allow")

-- RULES
hl.window_rule({ name = "suppress-maximize-events",	match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "fullscreen-opacity", match = { fullscreen = true }, opacity = "1. override", no_dim = true })
hl.window_rule({ name = "yt-opacity", match = { class = "firefox", title = ".*(YouTube|Watch2Gether|Picture-in-Picture|vesktop).*" }, opacity = "1. override", no_dim = true })
hl.window_rule({ name = "float-pop-outs", match = { class = "firefox", title = "Picture-in-Picture" }, float = true, keep_aspect_ratio = true })
hl.window_rule({ name = "pin-border", match = { pin = true }, border_size = hl.get_config("general.border_size") + 2 })
hl.window_rule({ name = "fix-xwayland-drags", match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false }, no_focus = true })
hl.window_rule({ name = "ibus-mozc", match = { class = "^(ibus-ui-gtk3)$"}, no_focus = true, float = true, size = "100 100", move = "monitor_w*.5 monitor_h-100" })
-- hl.window_rule({ name = "obsidian-min-width", match = { class = "md.obsidian.Obsidian", initial_title = "Obsidian" }, min_size = "1100 1" })
-- hl.window_rule({ name = "center-floats", match = { float = true }, center = true })
-- hl.window_rule({ name = "inhibit-idle", match = {fullscreen = true }, idle_inhibit = "fullscreen" })
hl.workspace_rule({ workspace = "special:S", layout = "scrolling" })

-- KEYBINDS
local mainMod = "SUPER"; local uwsm = "uwsm app -- "
---- waybar signals
local WB_ANIM = 5; local WB_IDLE = 6
local function wb_signal(n) hl.dispatch(hl.dsp.exec_cmd("pkill -SIGRTMIN+" .. n .. " waybar")) end
local function wb_cmd(cmd, n) return function() hl.dispatch(hl.dsp.exec_cmd(cmd)); wb_signal(n) end end
---- power
hl.bind("XF86PowerOff", hl.dsp.exec_cmd("systemctl suspend"), { locked = true })
hl.bind(mainMod .. " + XF86PowerOff", hl.dsp.exec_cmd("hyprshutdown --post-cmd 'shutdown 0'"))
hl.bind(mainMod .. " + SHIFT + XF86PowerOff", hl.dsp.exec_cmd("hyprshutdown --post-cmd 'shutdown -r 0'"))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprshutdown"))
---- execs
hl.bind(mainMod .. " + R",       hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + L",       hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + T",         hl.dsp.exec_cmd(uwsm .. "kitty"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(uwsm .. "kitty", { float = true }))
hl.bind(mainMod .. " + E",       hl.dsp.exec_cmd(uwsm .. "dolphin"))
hl.bind(mainMod .. " + F",       hl.dsp.exec_cmd(uwsm .. "firefox"))
hl.bind(mainMod .. " + Escape",  hl.dsp.exec_cmd(uwsm .. "kitty -o confirm_os_window_close=0 btop"))
hl.bind(mainMod .. " + U",       hl.dsp.exec_cmd("kitty -o confirm_os_window_close=0 sh -c 'kitten unicode-input | tr -d \"\\n\" | wl-copy'", { float = true }))
hl.bind(mainMod .. " + V",       hl.dsp.exec_cmd("cliphist list | tofi | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + Super_L", hl.dsp.exec_cmd("if pgrep -x tofi-run >/dev/null; then pkill -x tofi-run; else cmd=$(tofi-run); [ -n \"$cmd\" ] && hyprctl dispatch \"hl.dsp.exec_cmd('$cmd')\"; fi"), { release = true })
hl.bind(mainMod .. " + Space",   hl.dsp.exec_cmd("ibus engine $(echo \"mozc-jp\nxkb:de::deu\" | grep -v $(ibus engine))"))
hl.bind(mainMod .. " + A",       function() hl.config({ animations = { enabled = not hl.get_config("animations.enabled")}}); wb_signal(WB_ANIM) end)
hl.bind(mainMod .. " + I",       wb_cmd("pkill hypridle || hypridle", WB_IDLE))
hl.bind(mainMod .. " + Y",         hl.dsp.exec_cmd("swaync-client -t"))
hl.bind(mainMod .. " + SHIFT + Y", function() local u = ({"low", "normal", "critical"})[math.random(3)]; local a = math.random(3); hl.exec_cmd("notify-send test -a App" .. a .. " -u " .. u) end, { repeating = true })
hl.bind("Print",                   hl.dsp.exec_cmd('grim -g "$(slurp)" - | swappy -f -'))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp -d)" - | wl-copy'))
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("F19",                   hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind(mainMod .. " + comma",  hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind(mainMod .. " + minus",  hl.dsp.exec_cmd("playerctl next"), { locked = true })
---- windows
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
hl.bind(mainMod .. " + W",         hl.dsp.window.fullscreen_state({ internal = 1, client = 2, action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + X",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + P",         hl.dsp.window.pin())
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + CTRL + SHIFT + left",  hl.dsp.window.move({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + SHIFT + right", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(mainMod .. " + dead_circumflex",         hl.dsp.workspace.toggle_special("S"))
hl.bind(mainMod .. " + SHIFT + dead_circumflex", hl.dsp.window.move({ workspace = "special:S" }))
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1", on_current_monitor = true }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1", on_current_monitor = true }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i, on_current_monitor = true }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end
---- groups
local function movegroup(dir)
	if hl.get_active_window().group ~= nil then
		hl.dispatch(hl.dsp.window.move({ out_of_group = dir }))
	else hl.dispatch(hl.dsp.window.move({ into_group = dir }))
end end
hl.bind(mainMod .. " + ALT + left",  function() movegroup("left") end)
hl.bind(mainMod .. " + ALT + right", function() movegroup("right") end)
hl.bind(mainMod .. " + ALT + up",    function() movegroup("up") end)
hl.bind(mainMod .. " + ALT + down",  function() movegroup("down") end)
hl.bind("ALT + TAB",         hl.dsp.group.next())
hl.bind("ALT + SHIFT + TAB", hl.dsp.group.prev())
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())
---- zoom
local function zoom(factor)
	hl.config({ cursor = { zoom_factor = math.max(1., math.min(5., hl.get_config("cursor.zoom_factor") * factor)) }})
end
local zoom_factor = 1.2
hl.bind(mainMod .. " + KP_ADD",      function() zoom(zoom_factor) end, { repeating = true })
hl.bind(mainMod .. " + KP_SUBTRACT", function() zoom(1. / zoom_factor) end, { repeating = true })
hl.bind(mainMod .. " + mouse_up",    function() zoom(zoom_factor) end )
hl.bind(mainMod .. " + mouse_down",  function() zoom(1. / zoom_factor) end )
hl.gesture({ fingers = 2, direction = "pinch", action = "cursorZoom", zoom_level = 1, mode = "live" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.config({ input = {
	kb_layout = "de", follow_mouse = 2, float_switch_override_focus = 0, sensitivity = 0,
	-- accel_profile = "flat", force_no_accel = false,
	tablet = { output = "current" }
}})

-- LOOK
hl.config({
	general = {
		gaps_in = 3, gaps_out = 6, border_size = 2,
		col = {	active_border = "rgba(aaaaaaaa)", inactive_border = "rgba(aaaaaa11)" }, -- rgba
		resize_on_border = false, allow_tearing = true, layout = "dwindle"
	},
	decoration = {
		rounding = 24, rounding_power = 1,
		active_opacity = .95, inactive_opacity = .9, fullscreen_opacity = 1.,
		dim_modal = true, dim_inactive = true, dim_strength = .15,
		blur = {
			enabled = true, size = 5, passes = 1, ignore_opacity = true, xray = true,
			contrast = .8,  vibrancy = 1., vibrancy_darkness = .2
		},
		shadow = { enabled = false, range = 24, render_power = 3, color = 0x88888888 }, -- argb
		glow = { enabled = true, range = 16, render_power = 3, color = 0x77888888 }
	}
})

-- ANIMATIONS
hl.config({ animations = { enabled = true }})
hl.curve("easeinout", { type = "bezier", points = {{.5, .0}, {.15, 1.05}} })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 70., dampening = 16. })
hl.animation({ leaf = "global", enabled = true, speed = 3., bezier = "easeinout" })

-- LAYOUTS
hl.config({
	dwindle = {	preserve_split = true },
	scrolling = { fullscreen_on_one_column = false, column_width = .8, focus_fit_method = 0 }
})

-- MISC
hl.config({ misc = { force_default_wallpaper = 0, disable_hyprland_logo = true, middle_click_paste = false }})

-- PLUGINS
if hl.plugin.dynamic_cursors then
	hl.config({ plugin = { dynamic_cursors = {
		enabled = true, mode = "tilt", threshold = 2,
		tilt = { limit = 2000, activation = "quadratic", window = 100, full = 90 },
		shake = { enabled = true, threshold = 5., base = 2., speed = 2., influence = .3, limit = 0., timeout = 1500, effects = true, ipc = false },
		hyprcursor = { enabled = false, nearest = 0, resolution = -1, fallback = "clientside" }
	}}})
end