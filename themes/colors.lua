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
    catppuccin_frappe = {
        bg = "#303446", bg_alt = "#292c3c", bg_deep = "#232634",
        fg = "#c6d0f5", muted = "#a5adce",
        accent = "#8caaee", primary = "#ca9ee6", alert = "#e78284", warn = "#ef9f76",

        blue   = { main = "#8caaee", soft = "#a0b7f0", dim = "#6c81b3" },
        purple = { main = "#ca9ee6", soft = "#c9b0eb", dim = "#9479ae" },
        pink   = { main = "#f4b8e4", soft = "#e4c0ea", dim = "#af8aad" },
        cyan   = { main = "#81c8be", soft = "#99cbd1", dim = "#659494" },
        green  = { main = "#a6d189", soft = "#b1d1af", dim = "#7d9a72" },
        yellow = { main = "#e5c890", soft = "#dacbb3", dim = "#a69476" },
        orange = { main = "#ef9f76", soft = "#e1b0a2", dim = "#ac7a65" },
        red    = { main = "#e78284", soft = "#db9dac", dim = "#a7676e" },

        ansi = { "#232634", "#e78284", "#a6d189", "#e5c890", "#8caaee", "#ca9ee6", "#81c8be", "#c6d0f5",
                 "#a5adce", "#f2d5cf", "#99d1db", "#ef9f76", "#ca9ee6", "#f4b8e4", "#81c8be", "#c6d0f5" },
    },

    catppuccin_latte = {
        bg = "#eff1f5", bg_alt = "#e6e9ef", bg_deep = "#bfc1c4",
        fg = "#4c4f69", muted = "#6c6f85",
        accent = "#1e66f5", primary = "#8839ef", alert = "#d20f39", warn = "#fe640b",

        blue   = { main = "#1e66f5", soft = "#6797f5", dim = "#2e5ec4" },
        purple = { main = "#8839ef", soft = "#ac79f1", dim = "#7341c0" },
        pink   = { main = "#ea76cb", soft = "#eca1da", dim = "#b368a9" },
        cyan   = { main = "#179299", soft = "#63b3b9", dim = "#2a7b88" },
        green  = { main = "#40a02b", soft = "#7dbc72", dim = "#448441" },
        yellow = { main = "#df8e1d", soft = "#e5b169", dim = "#ac7838" },
        orange = { main = "#fe640b", soft = "#f9955d", dim = "#c05d2c" },
        red    = { main = "#d20f39", soft = "#dc5e7b", dim = "#a3254a" },

        ansi = { "#dce0e8", "#d20f39", "#40a02b", "#df8e1d", "#1e66f5", "#8839ef", "#179299", "#ccd0da",
                 "#6c6f85", "#dc8a78", "#04a5e5", "#fe640b", "#8839ef", "#ea76cb", "#179299", "#4c4f69" },
    },

    catppuccin_macchiato = {
        bg = "#24273a", bg_alt = "#1e2030", bg_deep = "#181926",
        fg = "#cad3f5", muted = "#a5adcb",
        accent = "#8aadf4", primary = "#c6a0f6", alert = "#ed8796", warn = "#f5a97f",

        blue   = { main = "#8aadf4", soft = "#a0baf4", dim = "#667eb3" },
        purple = { main = "#c6a0f6", soft = "#c7b2f6", dim = "#8d76b4" },
        pink   = { main = "#f5bde6", soft = "#e6c5eb", dim = "#ac88aa" },
        cyan   = { main = "#8bd5ca", soft = "#a1d4d9", dim = "#679898" },
        green  = { main = "#a6da95", soft = "#b3d8b7", dim = "#789b75" },
        yellow = { main = "#eed49f", soft = "#e1d4bd", dim = "#a7977c" },
        orange = { main = "#f5a97f", soft = "#e6b8a8", dim = "#ac7c67" },
        red    = { main = "#ed8796", soft = "#e1a2b7", dim = "#a76576" },

        ansi = { "#181926", "#ed8796", "#a6da95", "#eed49f", "#8aadf4", "#c6a0f6", "#8bd5ca", "#cad3f5",
                 "#a5adcb", "#f4dbd6", "#91d7e3", "#f5a97f", "#c6a0f6", "#f5bde6", "#8bd5ca", "#cad3f5" },
    },

    catppuccin_mocha = {
        bg = "#1e1e2e", bg_alt = "#181825", bg_deep = "#11111b",
        fg = "#cdd6f4", muted = "#a6adc8",
        accent = "#89b4fa", primary = "#cba6f7", alert = "#f38ba8", warn = "#fab387",

        blue   = { main = "#89b4fa", soft = "#a1c0f8", dim = "#6480b3" },
        purple = { main = "#cba6f7", soft = "#ccb7f6", dim = "#8e76b1" },
        pink   = { main = "#f5c2e7", soft = "#e7c9ec", dim = "#aa89a6" },
        cyan   = { main = "#94e2d5", soft = "#a8dee0", dim = "#6b9d9b" },
        green  = { main = "#a6e3a1", soft = "#b4debe", dim = "#769e79" },
        yellow = { main = "#f9e2af", soft = "#eadec7", dim = "#ac9d82" },
        orange = { main = "#fab387", soft = "#eabfad", dim = "#ad7f68" },
        red    = { main = "#f38ba8", soft = "#e6a5c3", dim = "#a8657d" },

        ansi = { "#11111b", "#f38ba8", "#a6e3a1", "#f9e2af", "#89b4fa", "#cba6f7", "#94e2d5", "#cdd6f4",
                 "#a6adc8", "#f5e0dc", "#89dceb", "#fab387", "#cba6f7", "#f5c2e7", "#94e2d5", "#cdd6f4" },
    },

    dracula = {
        bg = "#282a36", bg_alt = "#44475a", bg_deep = "#20222b",
        fg = "#f8f8f2", muted = "#6272a4",
        accent = "#bd93f9", primary = "#ff79c6", alert = "#ff5555", warn = "#ffb86c",

        blue   = { main = "#a4befb", soft = "#c1d2f8", dim = "#798ab6" },
        purple = { main = "#bd93f9", soft = "#d2b6f7", dim = "#896eb5" },
        pink   = { main = "#ff79c6", soft = "#fda5d5", dim = "#b45d94" },
        cyan   = { main = "#8be9fd", soft = "#b1eef9", dim = "#68a6b7" },
        green  = { main = "#50fa7b", soft = "#8bf9a5", dim = "#42b163" },
        yellow = { main = "#f1fa8c", soft = "#f3f9b0", dim = "#abb16e" },
        orange = { main = "#ffb86c", soft = "#fdce9b", dim = "#b48659" },
        red    = { main = "#ff5555", soft = "#fd8e8c", dim = "#b4464a" },

        ansi = { "#282a36", "#ff5555", "#50fa7b", "#f1fa8c", "#bd93f9", "#ff79c6", "#8be9fd", "#f8f8f2",
                 "#6272a4", "#ff5555", "#50fa7b", "#f1fa8c", "#bd93f9", "#ff79c6", "#ffb86c", "#ffffff" },
    },

    everblush = {
        bg = "#141b1e", bg_alt = "#161d1f", bg_deep = "#101618",
        fg = "#dadada", muted = "#404749",
        accent = "#809fac", primary = "#b3d2ce", alert = "#d07b1d", warn = "#f4d67a",

        blue   = { main = "#809fac", soft = "#a0b4bc", dim = "#5a717a" },
        purple = { main = "#b3d2ce", soft = "#c1d5d2", dim = "#7b9290" },
        pink   = { main = "#ce89df", soft = "#d2a5dd", dim = "#8d639b" },
        cyan   = { main = "#73a393", soft = "#97b6ac", dim = "#52736a" },
        green  = { main = "#8ac19c", soft = "#a6cab2", dim = "#618770" },
        yellow = { main = "#f4d67a", soft = "#ebd79c", dim = "#a6955a" },
        orange = { main = "#e39af3", soft = "#e0b0ea", dim = "#9b6ea8" },
        red    = { main = "#d07b1d", soft = "#d49c5f", dim = "#8e591d" },

        ansi = { "#141b1e", "#d07b1d", "#8ac19c", "#f4d67a", "#809fac", "#b3d2ce", "#73a393", "#dadada",
                 "#404749", "#d07b1d", "#8ac19c", "#f4d67a", "#809fac", "#b3d2ce", "#73a393", "#dadada" },
    },

    nord = {
        bg = "#2e3440", bg_alt = "#3b4252", bg_deep = "#252a33",
        fg = "#d8dee9", muted = "#4c566a",
        accent = "#88c0d0", primary = "#b48ead", alert = "#bf616a", warn = "#d08770",

        blue   = { main = "#81a1c1", soft = "#9fb6cf", dim = "#647b94" },
        purple = { main = "#b48ead", soft = "#c1aac2", dim = "#856e87" },
        pink   = { main = "#ba788c", soft = "#c49cad", dim = "#896071" },
        cyan   = { main = "#8fbcbb", soft = "#a9c8cb", dim = "#6d8c90" },
        green  = { main = "#a3be8c", soft = "#b6c9ad", dim = "#7a8e71" },
        yellow = { main = "#ebcb8b", soft = "#e4d2ac", dim = "#a99671" },
        orange = { main = "#d08770", soft = "#d3a59a", dim = "#976a5f" },
        red    = { main = "#bf616a", soft = "#c88d96", dim = "#8c515b" },

        ansi = { "#3b4252", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0", "#e5e9f0",
                 "#4c566a", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#8fbcbb", "#eceff4" },
    },

    rose_pine = {
        bg = "#1f2330", bg_alt = "#232836", bg_deep = "#14121d",
        fg = "#cedcad", muted = "#7f8394",
        accent = "#907a9f", primary = "#df8a9c", alert = "#fb4c4d", warn = "#e5a65d",

        blue   = { main = "#907a9f", soft = "#a69ca4", dim = "#685c78" },
        purple = { main = "#df8a9c", soft = "#d9a7a2", dim = "#9c6676" },
        pink   = { main = "#ca4f64", soft = "#cb807e", dim = "#8e4052" },
        cyan   = { main = "#a29c9f", soft = "#b1b2a4", dim = "#747278" },
        green  = { main = "#a48fa4", soft = "#b3aaa7", dim = "#75697b" },
        yellow = { main = "#e5a65d", soft = "#ddb979", dim = "#a0784d" },
        orange = { main = "#eb9781", soft = "#e1af90", dim = "#a46e65" },
        red    = { main = "#fb4c4d", soft = "#eb7e6f", dim = "#ae3e43" },

        ansi = { "#1f2330", "#fb4c4d", "#a48fa4", "#e5a65d", "#907a9f", "#df8a9c", "#a29c9f", "#cedcad",
                 "#7f8394", "#fb4c4d", "#a48fa4", "#e5a65d", "#907a9f", "#df8a9c", "#a29c9f", "#cedcad" },
    },

    shades_of_purple = {
        bg = "#2D2B55", bg_alt = "#222244", bg_deep = "#242244",
        fg = "#A599E9", muted = "#69629f",
        accent = "#7857fe", primary = "#B362FF", alert = "#EC3A37", warn = "#FAD000",

        blue   = { main = "#7857fe", soft = "#886ef7", dim = "#5e48c3" },
        purple = { main = "#B362FF", soft = "#ae75f7", dim = "#844fc4" },
        pink   = { main = "#FF628C", soft = "#e075ad", dim = "#b64f79" },
        cyan   = { main = "#80FCFF", soft = "#8dd9f7", dim = "#63b3c4" },
        green  = { main = "#3AD900", soft = "#5fc352", dim = "#359c1e" },
        yellow = { main = "#FAD000", soft = "#dcbd52", dim = "#b2961e" },
        orange = { main = "#FF9D00", soft = "#e09c52", dim = "#b6751e" },
        red    = { main = "#EC3A37", soft = "#d35b75", dim = "#a93542" },

        ansi = { "#2D2B55", "#EC3A37", "#3AD900", "#FAD000", "#7857fe", "#B362FF", "#80FCFF", "#A599E9",
                 "#69629f", "#EC3A37", "#3AD900", "#FAD000", "#7857fe", "#B362FF", "#80FCFF", "#A599E9" },
    },

    tokyo_night = {
        bg = "#1a1b26", bg_alt = "#24283b", bg_deep = "#15161e",
        fg = "#c0caf5", muted = "#565f89",
        accent = "#7aa2f7", primary = "#bb9af7", alert = "#f7768e", warn = "#ff9e64",

        blue   = { main = "#7aa2f7", soft = "#92b0f6", dim = "#5873ae" },
        purple = { main = "#bb9af7", soft = "#bdabf6", dim = "#836eae" },
        pink   = { main = "#d988c2", soft = "#d09fd4", dim = "#96628b" },
        cyan   = { main = "#7dcfff", soft = "#94cdfc", dim = "#5a90b3" },
        green  = { main = "#9ece6a", soft = "#aacd9b", dim = "#708f52" },
        yellow = { main = "#e0af68", soft = "#d5b899", dim = "#9b7b51" },
        orange = { main = "#ff9e64", soft = "#e9ad97", dim = "#af704e" },
        red    = { main = "#f7768e", soft = "#e493b2", dim = "#aa566a" },

        ansi = { "#414868", "#f7768e", "#73daca", "#e0af68", "#7aa2f7", "#bb9af7", "#7dcfff", "#c0caf5",
                 "#565f89", "#ff9e64", "#9ece6a", "#e0af68", "#2ac3de", "#bb9af7", "#73daca", "#c0caf5" },
    },
}