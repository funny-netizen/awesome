-- modules/scratchpad.lua: dropdown windows matched by instance name

local awful = require("awful")
local gears = require("gears")

local scratchpad = {}

local Scratch = {}
Scratch.__index = Scratch

function scratchpad.create(args)
    return setmetatable({
        cmd = args.cmd,
        instance = args.instance,
        width = args.width or 0.8,
        height = args.height or 0.6,
        position = args.position or "center",
        sticky = args.sticky ~= false,
    }, Scratch)
end

local function find_client(instance)
    for _, c in ipairs(client.get()) do
        if c.instance == instance then return c end
    end
end

function Scratch:setup(c)
    c.floating, c.sticky, c.ontop = true, self.sticky, true
    c.skip_taskbar, c.size_hints_honor = true, false
    c.shape = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 10) end
    c:connect_signal("property::floating", function()
        if not c.floating then c.floating = true end
    end)
end

function Scratch:show(c)
    local g = awful.screen.focused().geometry
    local w, h = g.width * self.width, g.height * self.height
    local y = ({
        top    = g.y + 30,
        center = g.y + (g.height - h) / 2,
        bottom = g.y + g.height - h - 30,
    })[self.position]
    c:geometry({ x = g.x + (g.width - w) / 2, y = y, width = w, height = h })
    c.hidden, c.minimized = false, false
    c:raise()
    client.focus = c
end

function Scratch:toggle()
    local c = find_client(self.instance)
    if not c then
        awful.spawn(self.cmd, false)
        local function on_manage(new)
            if new.instance ~= self.instance then return end
            client.disconnect_signal("manage", on_manage)
            self:setup(new)
            self:show(new)
        end
        client.connect_signal("manage", on_manage)
    elseif c.hidden then
        self:show(c)
    else
        c.hidden, c.minimized = true, true
    end
end

scratchpad.terminal = scratchpad.create {
    cmd = "kitty --name scratchpad-terminal",
    instance = "scratchpad-terminal",
    position = "top",
}
scratchpad.ranger = scratchpad.create {
    cmd = "kitty --name scratchpad-ranger -e ranger",
    instance = "scratchpad-ranger",
    width = 0.9, height = 0.8,
}
scratchpad.pulsemixer = scratchpad.create {
    cmd = "kitty --name scratchpad-pulsemixer -e pulsemixer",
    instance = "scratchpad-pulsemixer",
    width = 0.7, height = 0.5,
}
scratchpad.music = scratchpad.create {
    cmd = "kitty --name scratchpad-music -e ncmpcpp",
    instance = "scratchpad-music",
    height = 0.7,
}
scratchpad.pavucontrol = scratchpad.create {
    cmd = "pavucontrol",
    instance = "pavucontrol",
    width = 0.6, height = 0.7,
}

return scratchpad