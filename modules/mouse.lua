-- modules/mouse.lua: the desktop

local awful = require("awful")
local gears = require("gears")
local menu = require("modules.menu")

local M = {}

function M.init()
    root.buttons(gears.table.join(
        awful.button({}, 3, function() menu.main_menu:toggle() end),
        awful.button({}, 4, awful.tag.viewprev),
        awful.button({}, 5, awful.tag.viewnext)
    ))
end

return M
