-- themes/fonts.lua: single place for Awesome UI font sizes
-- Rofi font stays literal in rofi/*.rasi: rasi variables cannot hold a
-- quoted string like "JetBrainsMono Nerd Font 13" (parse error in rofi 2.1).

return {
    ui           = "JetBrainsMono Nerd Font 15",
    rofi         = "JetBrainsMono Nerd Font 13", -- reference; see rofi/config.rasi
    hotkeys      = "JetBrainsMono Nerd Font 13",
    hotkeys_desc = "JetBrainsMono Nerd Font 12",
}
