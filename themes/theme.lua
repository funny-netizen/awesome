-- themes/theme.lua: colours come from colors.lua

local theme_assets = require("beautiful.theme_assets")
local xresources   = require("beautiful.xresources")
local dpi          = xresources.apply_dpi

local gears        = require("gears")
local gfs          = require("gears.filesystem")
local themes_path  = gfs.get_themes_dir()

local theme = {}

-- fonts and colors
theme.font = "JetBrainsMono Nerd Font 15"

local schemes = require("themes.colors")
local variables = require("modules.variables")
local c = schemes[variables.colorscheme]
if not c then
    local names = {}
    for name in pairs(schemes) do names[#names + 1] = name end
    table.sort(names)
    c = schemes[names[1]]
    require("awful").spawn({ "notify-send", "-u", "critical", "AwesomeWM theme",
        "no colorscheme '" .. tostring(variables.colorscheme) .. "', using " .. names[1] }, false)
end
theme.colors = c
-- theme.wallpaper = variables.wallpaper_dir .. c.wallpaper

theme.bg_alt  = c.bg_alt
theme.muted   = c.muted
theme.accent  = c.accent
theme.primary = c.primary
theme.alert   = c.alert
theme.warn    = c.warn

theme.bg_normal   = c.bg
theme.bg_focus    = c.accent
theme.bg_urgent   = c.alert
theme.bg_minimize = c.bg_alt
theme.bg_systray  = c.bg

theme.fg_normal   = c.fg
theme.fg_focus    = c.bg
theme.fg_urgent   = c.fg
theme.fg_minimize = c.muted

-- window borders and gaps
theme.useless_gap   = dpi(7)
-- theme.border_width  = dpi(4)
theme.border_width  = 0
theme.border_normal = c.bg_alt
theme.border_focus  = c.accent
theme.border_marked = c.primary

-- taglist
theme.taglist_font_selected = "JetBrainsMono Nerd Font 15"
theme.taglist_spacing       = dpi(8)
theme.taglist_shape         = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, dpi(8)) end

theme.taglist_fg_focus    = c.bg
theme.taglist_bg_focus    = c.accent
theme.taglist_fg_occupied = c.fg
theme.taglist_bg_occupied = c.bg_alt .. "20"
theme.taglist_fg_empty    = c.muted .. "80"
theme.taglist_bg_empty    = "#00000000"
theme.taglist_fg_urgent   = c.alert
theme.taglist_bg_urgent   = "#00000000"
theme.taglist_squares_sel   = nil
theme.taglist_squares_unsel = nil

-- menu settings
theme.menu_submenu_icon = themes_path.."default/submenu.png"
theme.menu_font         = theme.font
theme.menu_height       = dpi(28)
theme.menu_width        = dpi(240)
theme.menu_border_width = dpi(1)
theme.menu_border_color = c.bg_alt
theme.menu_bg_normal    = c.bg
theme.menu_fg_normal    = c.fg
theme.menu_bg_focus     = c.accent
theme.menu_fg_focus     = c.bg

-- titlebar buttons
theme.titlebar_close_button_normal       = themes_path.."default/titlebar/close_normal.png"
theme.titlebar_close_button_focus        = themes_path.."default/titlebar/close_focus.png"

theme.titlebar_minimize_button_normal    = themes_path.."default/titlebar/minimize_normal.png"
theme.titlebar_minimize_button_focus     = themes_path.."default/titlebar/minimize_focus.png"

theme.titlebar_ontop_button_normal_inactive = themes_path.."default/titlebar/ontop_normal_inactive.png"
theme.titlebar_ontop_button_focus_inactive  = themes_path.."default/titlebar/ontop_focus_inactive.png"
theme.titlebar_ontop_button_normal_active    = themes_path.."default/titlebar/ontop_normal_active.png"
theme.titlebar_ontop_button_focus_active     = themes_path.."default/titlebar/ontop_focus_active.png"

theme.titlebar_sticky_button_normal_inactive = themes_path.."default/titlebar/sticky_normal_inactive.png"
theme.titlebar_sticky_button_focus_inactive  = themes_path.."default/titlebar/sticky_focus_inactive.png"
theme.titlebar_sticky_button_normal_active     = themes_path.."default/titlebar/sticky_normal_active.png"
theme.titlebar_sticky_button_focus_active      = themes_path.."default/titlebar/sticky_focus_active.png"

theme.titlebar_floating_button_normal_inactive = themes_path.."default/titlebar/floating_normal_inactive.png"
theme.titlebar_floating_button_focus_inactive  = themes_path.."default/titlebar/floating_focus_inactive.png"
theme.titlebar_floating_button_normal_active     = themes_path.."default/titlebar/floating_normal_active.png"
theme.titlebar_floating_button_focus_active      = themes_path.."default/titlebar/floating_focus_active.png"

theme.titlebar_maximized_button_normal_inactive = themes_path.."default/titlebar/maximized_normal_inactive.png"
theme.titlebar_maximized_button_focus_inactive  = themes_path.."default/titlebar/maximized_focus_inactive.png"
theme.titlebar_maximized_button_normal_active     = themes_path.."default/titlebar/maximized_normal_active.png"
theme.titlebar_maximized_button_focus_active      = themes_path.."default/titlebar/maximized_focus_active.png"

-- layout icons
theme.layout_fairh         = themes_path.."default/layouts/fairhw.png"
theme.layout_fairv         = themes_path.."default/layouts/fairvw.png"
theme.layout_floating      = themes_path.."default/layouts/floatingw.png"
theme.layout_magnifier     = themes_path.."default/layouts/magnifierw.png"
theme.layout_max           = themes_path.."default/layouts/maxw.png"
theme.layout_fullscreen    = themes_path.."default/layouts/fullscreenw.png"
theme.layout_tilebottom    = themes_path.."default/layouts/tilebottomw.png"
theme.layout_tileleft      = themes_path.."default/layouts/tileleftw.png"
theme.layout_tile          = themes_path.."default/layouts/tilew.png"
theme.layout_tiletop       = themes_path.."default/layouts/tiletopw.png"
theme.layout_spiral        = themes_path.."default/layouts/spiralw.png"
theme.layout_dwindle       = themes_path.."default/layouts/dwindlew.png"
theme.layout_cornernw      = themes_path.."default/layouts/cornernww.png"
theme.layout_cornerne      = themes_path.."default/layouts/cornernew.png"
theme.layout_cornersw      = themes_path.."default/layouts/cornersww.png"
theme.layout_cornerse      = themes_path.."default/layouts/cornersew.png"

-- systray settings
theme.systray_icon_spacing = 5

-- awesome icon
theme.awesome_icon = theme_assets.awesome_icon(theme.menu_height, c.accent, c.bg)

-- application icon theme
-- theme.icon_theme = c.icons

return theme

