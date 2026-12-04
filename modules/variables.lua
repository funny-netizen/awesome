-- modules/variables.lua: the settings most people change

local awful = require("awful")
local gfs = require("gears.filesystem")

local M = {}

M.terminal     = "kitty"
M.editor       = os.getenv("EDITOR") or "fresh"
M.editor_cmd   = M.terminal .. " -e " .. M.editor
M.gui_editor   = "geany"
M.browser      = os.getenv("HOME") .. "/AppImages/librewolf.appimage"
M.file_manager = "thunar"

M.modkey = "Mod4"

M.config_dir  = gfs.get_configuration_dir()
M.scripts_dir = M.config_dir .. "scripts/"
M.theme       = M.config_dir .. "themes/theme.lua"
M.wallpaper_dir = os.getenv("HOME") .. "/Pictures/Wallpapers/"

M.colorscheme = "dracula_pastel"

M.tags = { "1", "2", "3", "4", "5", "6", "7", "8", "9" }

M.layouts = {
    awful.layout.suit.tile,
    awful.layout.suit.tile.left,
    awful.layout.suit.fair,
    awful.layout.suit.fair.horizontal,
    awful.layout.suit.spiral,
}

return M
