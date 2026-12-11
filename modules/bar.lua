-- modules/bar.lua: tags and the floating top bar

local awful = require("awful")
local gears = require("gears")
local wibox = require("wibox")
local beautiful = require("beautiful")
local variables = require("modules.variables")
local widgets = require("modules.widgets")
local menu = require("modules.menu")
local dpi = require("beautiful.xresources").apply_dpi

local screens = {}

local BAR_HEIGHT = dpi(36)       -- Tinggi bar
local BAR_ALPHA = "e6"           -- "00" = Full Transparan, "e6" = Transparan sebagian
local GAP = dpi(5)               -- Jarak melayang

local wallpaper = require("modules.wallpaper")

local function set_wallpaper(s)
    wallpaper.apply(s)
end

local function pill(content, bg)
    return wibox.widget {
        {
            content,
            left = 6, right = 6,
            widget = wibox.container.margin,
        },
        bg = bg or beautiful.bg_normal .. BAR_ALPHA,
        shape = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, dpi(10)) end,
        widget = wibox.container.background,
    }
end

local function setup(s)
    set_wallpaper(s)
    awful.tag(variables.tags, s, variables.layouts[1])

    s.wibar = awful.wibar {
        position = "top",
        screen = s,
        height = BAR_HEIGHT + GAP, 
        bg = "#00000000", 
    }

    local separator = wibox.widget {
        markup = string.format('<span color="%s">|</span>', beautiful.bg_minimize),
        widget = wibox.widget.textbox,
    }

    s.wibar:setup {
        top = GAP, left = GAP, right = GAP, bottom = 0,
        widget = wibox.container.margin,
        {
            layout = wibox.layout.align.horizontal,
            expand = "none", -- jam tetap di tengah, klik kiri/kanan tidak tertutup
            pill({ -- left
                layout = wibox.layout.fixed.horizontal,
                spacing = 6,
                { menu.launcher, right = 2, widget = wibox.container.margin },
                widgets.taglist(s),
                separator,
                widgets.layoutbox(s),
            }, "#00000000"),
            pill(widgets.clock, "#00000000"), -- mid
            pill { -- right
                layout = wibox.layout.fixed.horizontal,
                spacing = 6,
                widgets.cpu,
                widgets.memory,
                widgets.gpu,
                widgets.vram,
                widgets.volume,
                widgets.mic,
                widgets.network,
                widgets.bluetooth,
                { widgets.systray, left = 2, right = 8, top = 4, bottom = 4, widget = wibox.container.margin },
            },
        },
    }
end

function screens.init()
    awful.screen.connect_for_each_screen(setup)
    screen.connect_signal("property::geometry", set_wallpaper)
end

return screens