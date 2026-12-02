-- modules/rules.lua

local awful = require("awful")
local beautiful = require("beautiful")
local keys = require("modules.keys")

local rules = {}

function rules.init()
    awful.rules.rules = {
        -- 1. DEFAULT RULES (Applies to all windows)
        {
            rule = {},
            properties = {
                border_width = beautiful.border_width,
                border_color = beautiful.border_normal,
                focus = awful.client.focus.filter,
                raise = true,
                keys = keys.clientkeys,
                buttons = keys.clientbuttons,
                screen = awful.screen.preferred,
                placement = awful.placement.centered + awful.placement.no_overlap + awful.placement.no_offscreen,
                size_hints_honor = false,
                titlebars_enabled = true, -- Default: Titlebars enabled
            },
        },

        -- 2. TAG ROUTING (Assign applications to specific workspaces)
        { rule = { class = "kitty" },          properties = { tag = "1", switchtotag = true } },
        { rule_any = { class = { "Helium", "librewolf" } },
            properties = { tag = "2", switchtotag = true } },
        { rule = { class = "Thunar" },         properties = { tag = "3", switchtotag = true } },
        { rule = { class = "Geany" },          properties = { tag = "4", switchtotag = true } },
        { rule = { class = "ONLYOFFICE" },     properties = { tag = "4", switchtotag = true } },
        { rule = { class = "GitHub Desktop" }, properties = { tag = "5", switchtotag = true } },
        { rule_any = { class = { "steam", "EpicGamesLauncher", "heroic", "net.lutris.Lutris" } },
            properties = { tag = "7", switchtotag = true } },
        { rule = { class = "obs" },            properties = { tag = "9", switchtotag = true } },
        
        -- 2.5. AUTHENTICATION DIALOGS (Hide titlebars for all dialog types)
        {
            rule_any = { type = { "dialog", "modal", "utility" } },
            properties = { 
                titlebars_enabled = false,
                floating = true,
                placement = awful.placement.centered
            },
        },

        -- 3. NO TITLEBARS (Consolidated list of apps that don't need a titlebar)
        {
            rule_any = { class = {
                "kitty", "Helium", "librewolf", "Geany", "ONLYOFFICE", "Xfce4-terminal",
                "steam", "heroic", "EpicGamesLauncher","net.lutris.Lutris",
                "obs", "ai.elementlabs.bionic",
            } },
            properties = { titlebars_enabled = false },
        },

        -- 4. FLOATING APPS & DIALOGS (Centered on screen, no titlebar)
        {
            rule_any = { class = {
                "qimgv", "mpv", "Xarchiver", "Galculator", "Nwg-look",
                "Bleachbit", "GParted", "Viewnior", "Prism", "gearlever",
            } },
            properties = { 
                floating = true, 
                placement = awful.placement.centered, 
                titlebars_enabled = false 
            },
        },
        -- Specific size for Galculator
        { rule = { class = "Galculator" }, properties = { width = 900, height = 600 } },

        -- 5. SYSTEM SETTINGS APPS (Floating, sticky/always on top)
        {
            rule_any = { class = { "qt5ct", "qt6ct", "Kvantum Manager" } },
            properties = { floating = true, sticky = true, placement =
            awful.placement.centered, titlebars_enabled = false },
        },

        -- 6. TASK MANAGER (Specific size, centered within workarea)
        {
            rule = { class = "Lxtask" },
            properties = { floating = true, width = 900, height = 600 },
            callback = function(c)
                awful.placement.centered(c, { honor_workarea = true })
            end,
        },

        -- 7. SCRATCHPADS (Dropdown windows)
        {
            rule_any = { instance = {
                "scratchpad-terminal", "scratchpad-ranger", "scratchpad-pulsemixer",
                "scratchpad-music", "pavucontrol",
            } },
            properties = { 
                floating = true, 
                sticky = true, 
                ontop = true, 
                skip_taskbar = true, 
                titlebars_enabled = false 
            },
        },
    }
end

return rules