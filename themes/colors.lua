-- themes/colors.lua: palettes. Data murni, tanpa side-effect.
--   accent   focused border, selected tag, clock
--   primary  bar icons
--   alert    urgent tag, low battery
--   warn     simpanan; dipakai ad-hoc oleh widget/export
--   bg_deep  permukaan paling gelap; dipakai untuk well/inset (nanti)
--   ansi     16 warna terminal untuk kitty
--
-- Catatan: wallpaper, gtk, icons TIDAK di sini.
--   → wallpaper: themes/wallpapers.lua + modules/wallpaper.lua
--   → gtk/icons: diatur nwg-look (sistem), bukan Lua

return {
    midnight_pastel = {
        bg = "#1c1e2c", bg_alt = "#2c3048", bg_deep = "#15161f",
        fg = "#d5dbf5", muted = "#7d86b0",
        accent = "#8fb0f2", primary = "#c3a6f0", alert = "#f08a9e", warn = "#f0b08e",

        blue   = { main = "#8fb0f2", soft = "#b4c8f7", dim = "#5d78b8" },
        purple = { main = "#c3a6f0", soft = "#dac8f7", dim = "#8466b8" },
        pink   = { main = "#f0a6cb", soft = "#f7c6df", dim = "#b86f96" },
        cyan   = { main = "#8fd6e6", soft = "#b4e5f0", dim = "#5b9bab" },
        green  = { main = "#a8d89a", soft = "#c4e8b8", dim = "#6f9d66" },
        yellow = { main = "#ecd9a0", soft = "#f4e8c4", dim = "#b09d63" },
        orange = { main = "#f0b08e", soft = "#f6cbb2", dim = "#b8764f" },
        red    = { main = "#f08a9e", soft = "#f5adbb", dim = "#b25a6c" },

        ansi = { "#3a3f5c", "#f08a9e", "#a8d89a", "#ecd9a0", "#8fb0f2", "#c3a6f0", "#8fd6e6", "#aab2d5",
                 "#7d86b0", "#f5adbb", "#c4e8b8", "#f4e8c4", "#b4c8f7", "#dac8f7", "#b4e5f0", "#eef0fb" },
    },
    
    nord_pastel = {
        bg = "#2e3440", bg_alt = "#3b4252", bg_deep = "#242933",
        fg = "#d8dee9", muted = "#616e88",
        accent = "#88c0d0", primary = "#b48ead", alert = "#bf616a", warn = "#d08770",

        blue   = { main = "#81a1c1", soft = "#9bb8d4", dim = "#5e81ac" },
        purple = { main = "#b48ead", soft = "#cba8c4", dim = "#8f6b87" },
        pink   = { main = "#d08a9b", soft = "#e0a8b5", dim = "#b36b7c" },
        cyan   = { main = "#88c0d0", soft = "#a3d4e0", dim = "#6b9aaa" },
        green  = { main = "#a3be8c", soft = "#b8d1a6", dim = "#7d9c6b" },
        yellow = { main = "#ebcb8b", soft = "#f0d8a8", dim = "#c4a86b" },
        orange = { main = "#d08770", soft = "#e0a891", dim = "#b36b52" },
        red    = { main = "#bf616a", soft = "#d98a91", dim = "#9b4a52" },

        ansi = { "#3b4252", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0", "#e5e9f0",
                 "#4c566a", "#d98a91", "#b8d1a6", "#f0d8a8", "#9bb8d4", "#cba8c4", "#a3d4e0", "#eceff4" },
    },

    dracula_pastel = {
        bg = "#282a36", bg_alt = "#44475a", bg_deep = "#21222c",
        fg = "#f8f8f2", muted = "#6272a4",
        accent = "#bd93f9", primary = "#ff79c6", alert = "#ff6e6e", warn = "#ffb86c",

        blue   = { main = "#8aadf4", soft = "#a8c4f7", dim = "#6272a4" },
        purple = { main = "#bd93f9", soft = "#d6acff", dim = "#8a6bb8" },
        pink   = { main = "#ff79c6", soft = "#ff9ad4", dim = "#b35a8a" },
        cyan   = { main = "#8be9fd", soft = "#a6effd", dim = "#62a8ba" },
        green  = { main = "#50fa7b", soft = "#69ff94", dim = "#3cb85a" },
        yellow = { main = "#f1fa8c", soft = "#f4fca8", dim = "#b8c06b" },
        orange = { main = "#ffb86c", soft = "#ffd8a8", dim = "#b88a52" },
        red    = { main = "#ff6e6e", soft = "#ff8a8a", dim = "#b83a3a" },

        ansi = { "#21222c", "#ff6e6e", "#50fa7b", "#f1fa8c", "#bd93f9", "#ff79c6", "#8be9fd", "#f8f8f2",
                 "#6272a4", "#ff8a8a", "#69ff94", "#ffffa5", "#d6acff", "#ff92df", "#a4ffff", "#ffffff" },
    },

    tokyonight_pastel = {
        bg = "#1a1b26", bg_alt = "#24283b", bg_deep = "#16161e",
        fg = "#c0caf5", muted = "#565f89",
        accent = "#7aa2f7", primary = "#bb9af7", alert = "#f7768e", warn = "#e0af68",

        blue   = { main = "#7aa2f7", soft = "#9ab8fa", dim = "#5a7bc4" },
        purple = { main = "#bb9af7", soft = "#d1b8fa", dim = "#8a6bc4" },
        pink   = { main = "#f7768e", soft = "#fa9aa8", dim = "#c45a6b" },
        cyan   = { main = "#7dcfff", soft = "#a3e0ff", dim = "#5a9bc4" },
        green  = { main = "#9ece6a", soft = "#b8e09a", dim = "#7aa652" },
        yellow = { main = "#e0af68", soft = "#ebc99a", dim = "#b88a52" },
        orange = { main = "#ff9e64", soft = "#ffb88a", dim = "#c47a4a" },
        red    = { main = "#f7768e", soft = "#fa9aa8", dim = "#c45a6b" },

        ansi = { "#15161e", "#f7768e", "#9ece6a", "#e0af68", "#7aa2f7", "#bb9af7", "#7dcfff", "#a9b1d6",
                 "#414868", "#fa9aa8", "#b8e09a", "#ebc99a", "#9ab8fa", "#d1b8fa", "#a3e0ff", "#c0caf5" },
    },

    gruvbox_pastel = {
        bg = "#282828", bg_alt = "#3c3836", bg_deep = "#1d2021",
        fg = "#ebdbb2", muted = "#a89984",
        accent = "#83a598", primary = "#d3869b", alert = "#fb4934", warn = "#fe8019",

        blue   = { main = "#83a598", soft = "#a5c0b5", dim = "#5f7b73" },
        purple = { main = "#d3869b", soft = "#e0a8b7", dim = "#9e6274" },
        pink   = { main = "#e78a78", soft = "#efab9d", dim = "#b06b5f" },
        cyan   = { main = "#7fb9a8", soft = "#a2d1c3", dim = "#5c8a7d" },
        green  = { main = "#a9b665", soft = "#c3cf8a", dim = "#7f8b4d" },
        yellow = { main = "#d8a657", soft = "#e6c27a", dim = "#a67e3f" },
        orange = { main = "#fe8019", soft = "#ffab5e", dim = "#b85f12" },
        red    = { main = "#fb4934", soft = "#fc8476", dim = "#b83627" },

        ansi = { "#3c3836", "#fb4934", "#b8bb26", "#fabd2f", "#83a598", "#d3869b", "#8ec07c", "#ebdbb2",
                 "#7c6f64", "#fc8476", "#c3cf8a", "#f2c667", "#a5c0b5", "#e0a8b7", "#a2d1c3", "#fbf1c7" },
    },

    catppuccin_pastel = {
        bg = "#1e1e2e", bg_alt = "#313244", bg_deep = "#181825",
        fg = "#cdd6f4", muted = "#a6adc8",
        accent = "#89b4fa", primary = "#cba6f7", alert = "#f38ba8", warn = "#fab387",

        blue   = { main = "#89b4fa", soft = "#a9c8fb", dim = "#668ac4" },
        purple = { main = "#cba6f7", soft = "#dcbffa", dim = "#9b7cc0" },
        pink   = { main = "#f38ba8", soft = "#f6adc2", dim = "#b76682" },
        cyan   = { main = "#94e2d5", soft = "#b3ede3", dim = "#6bab9f" },
        green  = { main = "#a6e3a1", soft = "#c3efbf", dim = "#7cab79" },
        yellow = { main = "#f9e2af", soft = "#fbecc9", dim = "#c0ae85" },
        orange = { main = "#fab387", soft = "#fbc9a9", dim = "#bf8768" },
        red    = { main = "#e8879a", soft = "#f2a9b6", dim = "#b06776" },

        ansi = { "#313244", "#f38ba8", "#a6e3a1", "#f9e2af", "#89b4fa", "#cba6f7", "#94e2d5", "#cdd6f4",
                 "#585b70", "#f2a9b6", "#c3efbf", "#fbecc9", "#a9c8fb", "#dcbffa", "#b3ede3", "#eff1f5" },
    },
}
