-- rc.lua: load order matters

pcall(require, "luarocks.loader")

local awful = require("awful")
local beautiful = require("beautiful")
require("awful.autofocus")
require("awful.hotkeys_popup.keys")

require("modules.errors").init()

local variables = require("modules.variables")
-- session-local kitty config; ~/.config/kitty is left to other sessions
require("lgi").GLib.setenv("KITTY_CONFIG_DIRECTORY", variables.config_dir .. "kitty", true)
beautiful.init(variables.theme)
require("modules.theme_export").init()
awful.layout.layouts = variables.layouts

require("modules.menu").init()
require("modules.widgets").init()
require("modules.bar").init()
require("modules.rules").init()
require("modules.signals").init()
require("modules.keys").init()
require("modules.mouse").init()

awful.spawn.with_shell(variables.scripts_dir .. "autorun.sh")
