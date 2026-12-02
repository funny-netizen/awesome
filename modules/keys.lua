-- modules/keys.lua: Super + / lists them

local awful = require("awful")
local gears = require("gears")
local hotkeys_popup = require("awful.hotkeys_popup")
local variables = require("modules.variables")
local scratchpad = require("modules.scratchpad")

local modkey = variables.modkey
local scripts = variables.scripts_dir

local keybindings = {}

local function spawn(cmd) return function() awful.spawn(cmd, false) end end
local function shell(cmd) return function() awful.spawn.with_shell(cmd) end end
local function toggle(pad) return function() pad:toggle() end end

local function jump_to_occupied(dir)
    return function()
        local s = awful.screen.focused()
        local cur = awful.tag.getidx(s.selected_tag)
        local n = #s.tags
        for step = 1, n - 1 do
            local i = ((cur - 1 + dir * step) % n) + 1
            local t = s.tags[i]
            if t and #t:clients() > 0 then
                t:view_only()
                return
            end
        end
    end
end

-- per-window, attached by rules.lua
keybindings.clientkeys = gears.table.join(
    awful.key({ modkey }, "q", function(c) c:kill() end,
              {description = "close", group = "client"}),
    awful.key({ modkey, "Control" }, "f", function(c) c.fullscreen = not c.fullscreen; c:raise() end,
              {description = "toggle fullscreen", group = "client"}),
    awful.key({ modkey }, "space", function(c)
        c.floating = not c.floating
        if c.floating then awful.placement.centered(c, { honor_workarea = true }) end
    end,      {description = "toggle floating", group = "client"}),
    awful.key({ modkey, "Control" }, "Return", function(c) c:swap(awful.client.getmaster()) end,
              {description = "move to master", group = "client"}),
    awful.key({ modkey }, "o", function(c) c:move_to_screen() end,
              {description = "move to next screen", group = "client"}),
    awful.key({ modkey }, "t", function(c) c.ontop = not c.ontop end,
              {description = "toggle keep on top", group = "client"}),
    awful.key({ modkey }, "n", function(c) c.minimized = true end,
              {description = "minimize", group = "client"}),
    awful.key({ modkey }, "m", function(c) c.maximized = not c.maximized; c:raise() end,
              {description = "(un)maximize", group = "client"}),
    awful.key({ modkey, "Control" }, "m", function(c) c.maximized_vertical = not c.maximized_vertical; c:raise() end,
              {description = "(un)maximize vertically", group = "client"}),
    awful.key({ modkey, "Shift" }, "m", function(c) c.maximized_horizontal = not c.maximized_horizontal; c:raise() end,
              {description = "(un)maximize horizontally", group = "client"})
)

keybindings.clientbuttons = gears.table.join(
    awful.button({}, 1, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
    end),
    awful.button({ modkey }, 1, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
        awful.mouse.client.move(c)
    end),
    awful.button({ modkey }, 3, function(c)
        c:emit_signal("request::activate", "mouse_click", { raise = true })
        awful.mouse.client.resize(c)
    end)
)

function keybindings.init()
    local globalkeys = gears.table.join(
        awful.key({ modkey, "Shift" }, "r", awesome.restart,
                  {description = "reload awesome", group = "awesome"}),
        awful.key({ modkey, "Shift" }, "q", awesome.quit,
                  {description = "quit awesome", group = "awesome"}),
        awful.key({ modkey }, "slash", hotkeys_popup.show_help,
                  {description = "show this help", group = "awesome"}),
        awful.key({ modkey, "Shift" }, "e", spawn(scripts .. "power"),
                  {description = "power menu", group = "awesome"}),
        awful.key({ modkey, "Shift" }, "t", spawn(scripts .. "colorscheme"),
                  {description = "colour scheme", group = "awesome"}),

        awful.key({ modkey }, "Return", spawn(variables.terminal),
                  {description = "terminal", group = "launcher"}),
        awful.key({ modkey }, "d",
                  spawn("rofi -show drun -show-icons -line-padding 4 -hide-scrollbar -theme "
                        .. variables.config_dir .. "rofi/config.rasi"),
                  {description = "app launcher", group = "launcher"}),
        awful.key({ modkey }, "b", spawn(variables.browser),
                  {description = "browser", group = "launcher"}),
        awful.key({ modkey, "Shift" }, "b", spawn(variables.browser .. " --private-window"),
                  {description = "browser (private)", group = "launcher"}),
        awful.key({ modkey }, "e", spawn(variables.file_manager),
                  {description = "file manager", group = "launcher"}),
        awful.key({ "Mod1", "Shift" }, "e", spawn(variables.gui_editor),
                  {description = "editor", group = "launcher"}),
        awful.key({ "Mod1", "Control" }, "Delete", shell("lxtask"),
                  {description = "task manager", group = "launcher"}),
                  
        awful.key({ modkey, "Shift" }, "Return", toggle(scratchpad.terminal),
                  {description = "terminal", group = "scratchpad"}),
--         awful.key({ modkey, "Shift" }, "f", toggle(scratchpad.ranger),
--                   {description = "ranger", group = "scratchpad"}),
        awful.key({ modkey, "Shift" }, "v", toggle(scratchpad.pulsemixer),
                  {description = "pulsemixer", group = "scratchpad"}),
        awful.key({ modkey, "Mod1" }, "m", toggle(scratchpad.music),
                  {description = "music player", group = "scratchpad"}),
--         awful.key({ modkey, "Shift" }, "p", toggle(scratchpad.pavucontrol),
--                   {description = "pavucontrol", group = "scratchpad"}),

        awful.key({ modkey }, "Left",  function() awful.client.focus.byidx(1) end,
                  {description = "focus next", group = "client"}),
        awful.key({ modkey }, "Right", function() awful.client.focus.byidx(-1) end,
                  {description = "focus previous", group = "client"}),
        awful.key({ modkey }, "Up",    function() awful.client.focus.bydirection("up") end,
                  {description = "focus above", group = "client"}),
        awful.key({ modkey }, "Down",  function() awful.client.focus.bydirection("down") end,
                  {description = "focus below", group = "client"}),
        awful.key({ modkey, "Shift" }, "Left",  function() awful.client.swap.byidx(1) end,
                  {description = "swap with next", group = "client"}),
        awful.key({ modkey, "Shift" }, "Right", function() awful.client.swap.byidx(-1) end,
                  {description = "swap with previous", group = "client"}),
        awful.key({ modkey, "Shift" }, "Up",    function() awful.client.swap.bydirection("up") end,
                  {description = "swap with above", group = "client"}),
        awful.key({ modkey, "Shift" }, "Down",  function() awful.client.swap.bydirection("down") end,
                  {description = "swap with below", group = "client"}),

        awful.key({ modkey, "Mod1" }, "Right", function() awful.tag.incmwfact(0.05) end,
                  {description = "grow master", group = "layout"}),
        awful.key({ modkey, "Mod1" }, "Left",  function() awful.tag.incmwfact(-0.05) end,
                  {description = "shrink master", group = "layout"}),
        awful.key({ modkey, "Mod1" }, "Down",  function() awful.client.incwfact(0.05) end,
                  {description = "grow client", group = "layout"}),
        awful.key({ modkey, "Mod1" }, "Up",    function() awful.client.incwfact(-0.05) end,
                  {description = "shrink client", group = "layout"}),

        awful.key({}, "XF86AudioRaiseVolume", spawn(scripts .. "changevolume up"),
                  {description = "volume up", group = "media"}),
        awful.key({}, "XF86AudioLowerVolume", spawn(scripts .. "changevolume down"),
                  {description = "volume down", group = "media"}),
        awful.key({}, "XF86AudioMute", spawn(scripts .. "changevolume mute"),
                  {description = "mute", group = "media"}),
        awful.key({ modkey }, "Print", shell("flameshot full --path ~/Pictures/Screenshots//"),
                  {description = "screenshot", group = "media"}),
        awful.key({}, "Print", shell("flameshot gui --path ~/Pictures/Screenshots//"),
                  {description = "screenshot region", group = "media"})
    )

    globalkeys = gears.table.join(globalkeys,
        awful.key({ modkey, "Control" }, "Left", jump_to_occupied(1),
                  {description = "next occupied tag", group = "tag"}),
        awful.key({ modkey, "Control" }, "Right", jump_to_occupied(-1),
                  {description = "prev occupied tag", group = "tag"}))

    for i, layout in ipairs(variables.layouts) do
        globalkeys = gears.table.join(globalkeys,
            awful.key({ "Control", "Shift" }, tostring(i), function()
                awful.layout.set(layout)
                awful.spawn({ "notify-send", "Layout", layout.name }, false)
            end, {description = layout.name, group = "layout"}))
    end

    local tag_keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9" }
    for i, key in ipairs(tag_keys) do
        globalkeys = gears.table.join(globalkeys,
            awful.key({ modkey }, key, function()
                local tag = awful.screen.focused().tags[i]
                if tag then tag:view_only() end
            end, {description = "view tag " .. i, group = "tag"}),
            awful.key({ modkey, "Control" }, key, function()
                local c = client.focus
                local tag = c and c.screen.tags[i]
                if tag then c:move_to_tag(tag) end
            end, {description = "move client to tag " .. i, group = "tag"}),
            awful.key({ modkey, "Shift" }, key, function()
                local c = client.focus
                local tag = c and c.screen.tags[i]
                if tag then c:move_to_tag(tag); tag:view_only() end
            end, {description = "move client to tag " .. i .. " and follow", group = "tag"}))
    end

    root.keys(globalkeys)
end

return keybindings