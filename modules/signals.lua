-- modules/signals.lua: focus, borders, placement, titlebars

local awful = require("awful")
local wibox = require("wibox")
local gears = require("gears")
local beautiful = require("beautiful")
local dpi = require("beautiful.xresources").apply_dpi

local signals = {}

local DOT  = dpi(14)                        -- diameter of a window button
local BAR  = dpi(32)                        -- width of the right-hand titlebar
local DARK = beautiful.muted                -- inactive button

-- one round button drawn with cairo: same size and position whatever the font
local function dot(c, color, action)
    local w = wibox.widget.base.make_widget()
    w._color = DARK
    function w:fit() return DOT, DOT end
    function w:draw(_, cr, width, height)
        cr:set_source(gears.color(self._color))
        cr:arc(width / 2, height / 2, DOT / 2, 0, 2 * math.pi)
        cr:fill()
    end
    local function paint()
        if not c.valid then return end
        w._color = (c == client.focus) and color or DARK
        w:emit_signal("widget::redraw_needed")
    end
    c:connect_signal("focus", paint)
    c:connect_signal("unfocus", paint)
    w:buttons(gears.table.join(awful.button({}, 1, action)))
    paint()
    return w
end

function signals.init()
    client.connect_signal("manage", function(c)
        if awesome.startup then
            if not c.size_hints.user_position and not c.size_hints.program_position then
                awful.placement.no_offscreen(c)
            end
        else
            awful.client.setslave(c)
        end
    end)

    client.connect_signal("mouse::enter", function(c)
        c:emit_signal("request::activate", "mouse_enter", { raise = false })
    end)

    client.connect_signal("focus",   function(c) c.border_color = beautiful.border_focus end)
    client.connect_signal("unfocus", function(c) c.border_color = beautiful.border_normal end)

    -- on for every window, opt out per program in rules.lua
    client.connect_signal("request::titlebars", function(c)
        awful.titlebar(c, {
            position = "right",
            size = BAR,
            bg_normal = beautiful.bg_normal,
            bg_focus = beautiful.bg_normal,
        }):setup {
            {    -- Slot Atas (Tombol diletakkan di sini)
                {
                    dot(c, beautiful.alert, function() c:kill() end),
                    -- Perhatikan titik (.) di bawah ini
                    dot(c, DARK, function() c.maximized = not c.maximized; c:raise() end),
                    dot(c, DARK, function() c.minimized = true end),
                    spacing = dpi(10), 
                    layout = wibox.layout.fixed.vertical,
                },
                top = dpi(8), -- Jarak dari pojok atas layar
                widget = wibox.container.margin,
            },
            nil, -- Slot Tengah (kosong)
            nil, -- Slot Bawah (kosong)
            layout = wibox.layout.align.vertical,
        }
    end)
end

return signals
