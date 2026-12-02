-- modules/wallpaper.lua: set wallpaper from themes/wallpapers.lua
-- Logika terpisah dari palette; aman kalau scheme tidak punya wallpaper.

local gears     = require("gears")
local variables = require("modules.variables")
local mapping   = require("themes.wallpapers")

local M = {}

local function path_for(scheme)
    local file = mapping[scheme]
    if not file then return nil end
    return variables.wallpaper_dir .. file
end

function M.apply(s, scheme)
    local path = path_for(scheme or variables.colorscheme)
    if not path then return end

    local f = io.open(path, "r")
    if not f then return end
    f:close()

    gears.wallpaper.maximized(path, s, true)
end

return M
