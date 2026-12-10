-- Window manager setup. Most of this is controlled from the Settings app,
-- which writes ~/.local/state/rice/hypr.lua. You should not need to edit this file.

local home = os.getenv("HOME")
local repo = os.getenv("RICE_REPO") or (home .. "/dotfiles")
local state = (os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")) .. "/rice"

local c = {
    gap = 8, radius = 14, border = 2, dim = false, layout = "Split evenly", motion = "Lively", speed = 100, ws_motion = "Slide", hold = 260,
    layouts = "us,latam", repeat_rate = 30, tap = true, natural = true, pointer = 50, scroll = 100, swipe = 100, power_key = "Show menu",
    gestures = { { keys = "3 left", kind = "do", value = "slide" }, { keys = "3 right", kind = "do", value = "slide" }, { keys = "3 down", kind = "do", value = "side" } },
    binds = {}, accent = "rgba(b0c8f7ff)", outline = "rgba(2a2e38ff)",
    keys = { side = "A", clip = "V", music = "M", shot = "S", power = "P", lang = "K", settings = "I", pick = "W", lock = "L" },
}
local ok, saved = pcall(dofile, state .. "/hypr.lua")
if ok and type(saved) == "table" then
    for k, v in pairs(saved) do
        if type(v) == type(c[k]) then
            if k == "keys" then for a, l in pairs(v) do if c.keys[a] and type(l) == "string" and l:match("^%u$") then c.keys[a] = l end end else c[k] = v end
        end
    end
end

---- Screen and look

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.config({
    general = {
        gaps_in = math.floor(c.gap / 2), gaps_out = c.gap, border_size = c.border,
        col = { active_border = c.accent, inactive_border = "rgba(00000000)" },
        layout = c.layout == "Stack on the right" and "master" or "dwindle",
        resize_on_border = true,
    },
    decoration = {
        rounding = c.radius, rounding_power = 2,
        dim_inactive = c.dim, dim_strength = 0.25,
        -- Blur and shadows are the two effects that cost the UHD 600 the most.
        blur = { enabled = false },
        shadow = { enabled = false },
    },
    dwindle = { preserve_split = true },
    master = { new_status = "slave" },
    misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0,
        allow_session_lock_restore = true, focus_on_activate = true, key_press_enables_dpms = true, mouse_move_enables_dpms = true,
    },
    ecosystem = { no_update_news = true, no_donation_nag = true },
    -- How far your fingers travel to change workspace
    gestures = { workspace_swipe_distance = math.floor(300 * 100 / math.max(25, c.swipe)) },
    input = {
        kb_layout = c.layouts, repeat_rate = c.repeat_rate, repeat_delay = 350, follow_mouse = 1,
        sensitivity = (c.pointer - 50) / 50,
        touchpad = { natural_scroll = c.natural, scroll_factor = math.max(10, c.scroll) / 100, tap_to_click = c.tap, clickfinger_behavior = true, disable_while_typing = true },
    },
})

---- Motion

hl.config({ animations = { enabled = c.motion ~= "Off" } })
if c.motion ~= "Off" then
    local k = 100 / math.max(25, c.speed)
    hl.curve("ease", { type = "bezier", points = { { 0.2, 0.9 }, { 0.25, 1 } } })
    hl.curve("bounce", { type = "spring", mass = 1, stiffness = 260, damping = 26 })
    local lively = c.motion == "Lively"
    local function anim(leaf, speed, style, springy)
        local t = { leaf = leaf, enabled = true, speed = speed * k, style = style }
        if springy and lively then t.spring = "bounce" else t.bezier = "ease" end
        hl.animation(t)
    end
    anim("global", 3)
    anim("windows", 3, nil, true)
    anim("windowsIn", 3, "popin 92%", true)
    -- Closing is a short plain fade: some apps take their picture with them, so a longer one leaves only a ghost of the shadow
    anim("windowsOut", 1.5, "popin 100%")
    anim("fade", 2)
    anim("fadeOut", 1.5)
    anim("border", 3)
    anim("workspaces", 3, c.ws_motion == "Fade" and "fade" or "slidefade 15%")
    -- The shell animates its own windows
    hl.animation({ leaf = "layers", enabled = false })
    hl.animation({ leaf = "fadeLayers", enabled = false })
end

---- Keys

-- Super on its own: hold it for the dock. Any other Super shortcut cancels it.
local super = { used = true, dock = false, press = 0 }
local function shell(name) return hl.dsp.global("rice:" .. name) end
local function bind(keys, action, flags)
    hl.bind(keys, function()
        super.used = true
        if super.dock then super.dock = false; hl.dispatch(shell("dockEnd")) end
        if type(action) == "function" then action() else hl.dispatch(action) end
    end, flags)
end

for _, key in ipairs({ "Super_L", "Super_R" }) do
    hl.bind(key, function()
        super.used, super.dock, super.press = false, false, super.press + 1
        local mine = super.press
        hl.timer(function()
            if super.press == mine and not super.used then super.used, super.dock = true, true; hl.dispatch(shell("dock")) end
        end, { timeout = c.hold, type = "oneshot" })
    end, { ignore_mods = true, non_consuming = true })
    hl.bind("SUPER + " .. key, function()
        super.press = super.press + 1
        if super.dock then hl.dispatch(shell("dockEnd")) end
        super.used, super.dock = true, false
    end, { release = true, ignore_mods = true, non_consuming = true, transparent = true })
end

-- The shell
bind("SUPER + SPACE", shell("search"))
bind("SUPER + " .. c.keys.side, shell("side"))
bind("SUPER + " .. c.keys.clip, shell("clip"))
bind("SUPER + " .. c.keys.music, shell("music"))
bind("SUPER + " .. c.keys.shot, shell("shot"))
bind("SUPER + " .. c.keys.power, shell("power"))
bind("SUPER + " .. c.keys.lang, shell("lang"))
bind("SUPER + " .. c.keys.settings, shell("settings"))
bind("SUPER + " .. c.keys.lock, shell("lock"))
bind("SUPER + SHIFT + " .. c.keys.pick, shell("pick"))

-- Windows (the same as Omarchy where possible)
local term = "alacritty"
bind("SUPER + RETURN", hl.dsp.exec_cmd(term))
-- One window per press: a repeat or a second press right after would close the next one too
local closing = false
local function close_one()
    if closing then return end
    closing = true
    hl.dispatch(hl.dsp.window.close())
    hl.timer(function() closing = false end, { timeout = 400, type = "oneshot" })
end
bind("SUPER + W", close_one)
bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + J", hl.dsp.layout("togglesplit"))
bind("SUPER + SHIFT + RETURN", hl.dsp.exec_cmd("qs -c rice ipc call ui browser"))
bind("SUPER + SHIFT + F", hl.dsp.exec_cmd("nautilus --new-window"))
for _, d in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. d, hl.dsp.focus({ direction = d }))
    bind("SUPER + SHIFT + " .. d, hl.dsp.window.swap({ direction = d }))
end
for i = 1, 10 do
    bind("SUPER + " .. (i % 10), hl.dsp.focus({ workspace = i }))
    bind("SUPER + SHIFT + " .. (i % 10), hl.dsp.window.move({ workspace = i }))
end
bind("SUPER + TAB", hl.dsp.focus({ workspace = "e+1" }))
bind("SUPER + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }))
bind("SUPER + minus", hl.dsp.window.resize({ x = -80, y = 0, relative = true }), { repeating = true })
bind("SUPER + equal", hl.dsp.window.resize({ x = 80, y = 0, relative = true }), { repeating = true })
bind("ALT + TAB", hl.dsp.window.cycle_next())
for _, b in ipairs({ "mouse:272", "mouse:273" }) do
    hl.bind("SUPER + " .. b, function() super.used = true end, { non_consuming = true })
end
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Emergency exit, in case the shell is not running
bind("CTRL + ALT + BackSpace", hl.dsp.exit())

-- Laptop keys
local held, always = { locked = true, repeating = true }, { locked = true }
hl.bind("XF86AudioRaiseVolume", shell("volumeUp"), held)
hl.bind("XF86AudioLowerVolume", shell("volumeDown"), held)
hl.bind("XF86AudioMute", shell("mute"), always)
hl.bind("XF86AudioMicMute", shell("micMute"), always)
hl.bind("XF86MonBrightnessUp", shell("brightnessUp"), held)
hl.bind("XF86MonBrightnessDown", shell("brightnessDown"), held)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), always)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), always)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), always)
hl.bind("switch:on:Lid Switch", shell("lock"), always)
if c.power_key == "Show menu" then hl.bind("XF86PowerOff", shell("power"))
elseif c.power_key == "Sleep" then hl.bind("XF86PowerOff", hl.dsp.exec_cmd("systemctl suspend"), always) end

-- Your own shortcuts, from the Settings app
local window_actions = {
    ["win:close"] = close_one, ["win:fullscreen"] = hl.dsp.window.fullscreen({ mode = "fullscreen" }), ["win:float"] = hl.dsp.window.float({ action = "toggle" }),
    ["win:next"] = hl.dsp.window.cycle_next(), ["win:wsnext"] = hl.dsp.focus({ workspace = "e+1" }), ["win:wsprev"] = hl.dsp.focus({ workspace = "e-1" }),
    -- Ctrl+Tab and Ctrl+Shift+Tab, sent to the app in front: tabs in a browser
    ["win:tabnext"] = hl.dsp.send_shortcut({ mods = "CTRL", key = "Tab" }), ["win:tabprev"] = hl.dsp.send_shortcut({ mods = "CTRL SHIFT", key = "Tab" }),
}
local function chosen(b)
    if type(b) ~= "table" or type(b.keys) ~= "string" or type(b.value) ~= "string" then return nil end
    if b.kind == "run" then return hl.dsp.exec_cmd(b.value) end
    if b.kind == "app" and b.value:match("^[%w._-]+$") then return hl.dsp.exec_cmd("qs -c rice ipc call ui launch " .. b.value) end
    if b.kind == "do" then return window_actions[b.value] or (b.value:match("^%a+$") and shell(b.value)) or nil end
end
for _, b in ipairs(c.binds) do
    local action = chosen(b)
    if action and b.keys:match("^[%u +]*code:%d+$") then pcall(bind, b.keys, action) end
end

-- Trackpad
local function locked()
    local f = io.open((os.getenv("XDG_RUNTIME_DIR") or "") .. "/rice-locked")
    if not f then return false end
    local text = f:read("a"); f:close()
    return text:match("^1") ~= nil
end
local directions = { left = true, right = true, up = true, down = true, pinchin = true, pinchout = true }
for _, g in ipairs(c.gestures) do
    local action = chosen(g)
    local fingers, direction
    if action then fingers, direction = g.keys:match("^([34]) (%l+)$") end
    if not fingers then -- not one of ours
    elseif g.kind == "do" and g.value == "slide" then
        -- Saved for both directions, but Hyprland wants it once
        if direction == "left" then hl.gesture({ fingers = tonumber(fingers), direction = "horizontal", action = "workspace" }) end
    elseif directions[direction] then
        hl.gesture({ fingers = tonumber(fingers), direction = direction, action = function() if locked() then return elseif type(action) == "function" then action() else hl.dispatch(action) end end })
    end
end

---- Windows that should float

hl.window_rule({ name = "settings", match = { class = "org.quickshell", title = "Settings" }, float = true, size = "980 660", center = true })
hl.window_rule({ name = "dialogs", match = { title = "^(Open|Save|Choose|Select).*(File|Folder|As).*$" }, float = true, center = true })
hl.window_rule({ name = "satty", match = { class = "com.gabm.satty" }, float = true, center = true })

---- Start

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE DCONF_PROFILE QT_QPA_PLATFORMTHEME PATH")
    hl.exec_cmd(repo .. "/bin/rice-shell")
    hl.exec_cmd(repo .. "/bin/rice-sleep")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("for a in /usr/lib/hyprpolkitagent/hyprpolkitagent /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1; do [ -x $a ] && exec $a; done")
end)
