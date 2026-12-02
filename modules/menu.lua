-- modules/menu.lua: right-click menu. The applications submenu is built from
-- .desktop files and rebuilt when they change, so new installs just appear.

local awful = require("awful")
local beautiful = require("beautiful")
local hotkeys_popup = require("awful.hotkeys_popup")
local menubar = require("menubar")
local menu_gen = require("menubar.menu_gen")
local variables = require("modules.variables")
local gears = require("gears")
local Gio = require("lgi").Gio

local menu = {}

local REFRESH_DELAY = 2   -- seconds after the last .desktop change

local function build_app_menu(entries)
    local by_category = {}

    for _, entry in ipairs(entries) do
        local key = entry.category or "other"
        by_category[key] = by_category[key] or {}
        table.insert(by_category[key], { entry.name, entry.cmdline, entry.icon })
    end

    local items = {}
    for key, apps in pairs(by_category) do
        table.sort(apps, function(a, b) return a[1]:lower() < b[1]:lower() end)
        local cat = menu_gen.all_categories[key]
        local label = cat and cat.name or "Other"
        local icon = cat and cat.icon or nil
        table.insert(items, { label, apps, icon })
    end
    table.sort(items, function(a, b) return a[1]:lower() < b[1]:lower() end)

    return items
end

function menu.refresh()
    if not menu.main_menu then return end

    if menu.main_menu.wibox and menu.main_menu.wibox.visible then
        menu.schedule_refresh()
        return
    end

    menu_gen.generate(function(entries)
        local app_items = build_app_menu(entries)
        if menu.app_item then
            menu.main_menu:delete(menu.app_item)
            menu.app_item = nil
        end
        if #app_items > 0 then
            menu.app_item = menu.main_menu:add({ "applications", app_items }, 2)
        end
    end)
end

function menu.schedule_refresh()
    if not menu.refresh_timer then
        menu.refresh_timer = gears.timer({
            timeout     = REFRESH_DELAY,
            single_shot = true,
            callback    = menu.refresh,
        })
    end
    menu.refresh_timer:again()
end

function menu.watch(dirs)
    menu.monitors = {}
    for _, dir in ipairs(dirs) do
        local ok, monitor = pcall(function()
            return Gio.File.new_for_path(dir):monitor_directory(Gio.FileMonitorFlags.NONE)
        end)
        if ok and monitor then
            monitor.on_changed = function(_, file)
                local path = file and file:get_path() or ""
                if path:match("%.desktop$") then
                    menu.schedule_refresh()
                end
            end
            table.insert(menu.monitors, monitor)   -- keep alive
        end
    end
end

function menu.init()
    local terminal = variables.terminal
    local editor_cmd = variables.editor_cmd
    menubar.utils.terminal = terminal   -- for Terminal=true entries

    local myawesomemenu = {
        { "hotkeys", function() hotkeys_popup.show_help(nil, awful.screen.focused()) end },
        { "manual", terminal .. " -e man awesome" },
        { "edit config", editor_cmd .. " " .. awesome.conffile },
        { "colour scheme", variables.scripts_dir .. "colorscheme" },
        { "restart", awesome.restart },
        { "quit", function() awesome.quit() end },
    }

    local myfavmenu = {
        { "terminal", terminal },
        { "browser", variables.browser },
        { "file manager", variables.file_manager },
    }

    menu.main_menu = awful.menu({
        items = {
            { "awesome", myawesomemenu, beautiful.awesome_icon },
            { "favorites", myfavmenu },
            { "open terminal", terminal },
        }
    })

    local dirs = {}
    for _, dir in ipairs(menu_gen.all_menu_dirs) do
        if gears.filesystem.dir_readable(dir) then
            table.insert(dirs, dir)
        end
    end
    menu_gen.all_menu_dirs = dirs

    menu.refresh()
    menu.watch(dirs)

    menu.launcher = awful.widget.launcher({
        image = beautiful.awesome_icon,
        menu = menu.main_menu
    })

    _G.mymainmenu = menu.main_menu
    _G.mylauncher = menu.launcher
end

return menu
