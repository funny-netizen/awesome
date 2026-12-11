# AwesomeWM Config

AwesomeWM 4.3 configuration with a runtime-switchable theme, a three-pill bar
(left / mid / right), and color synchronization to rofi, dunst, and kitty.

[![AwesomeWM 4.3](https://img.shields.io/badge/AwesomeWM-4.3-blue)](https://awesomewm.org/) [![Lua 5.3](https://img.shields.io/badge/Lua-5.3-yellowgreen)](https://www.lua.org/) [![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

## Contents

- [Features](#features)
- [Structure](#structure)
- [Installation](#installation)
- [Dependencies](#dependencies)
- [Usage](#usage)
- [Quick configuration](#quick-configuration)
- [Color system](#color-system)
- [Bar and widgets](#bar-and-widgets)
- [Keybindings](#keybindings)
- [Scripts](#scripts)
- [Reload and troubleshooting](#reload-and-troubleshooting)
- [Contributing and license](#contributing-and-license)

## Features

- Three-pill top bar: tags and layout picker on the left, clock in the middle,
  and resource, volume, microphone, network, bluetooth, and systray widgets on
  the right.
- Runtime color schemes with automatic export to rofi, dunst, and kitty.
- Per-application tag routing, right-side titlebars, and floating dialogs.
- Dropdown scratchpads for a terminal, pulsemixer, and ncmpcpp.
- Source-aware network status: NetworkManager, then dhcpcd, then the kernel
  state from `ip`.
- Per-scheme wallpapers; a missing mapping or file leaves the current wallpaper
  untouched.

## Structure

```text
.config/awesome/
├── README.md
├── rc.lua                 # orchestrator; LOAD ORDER MATTERS
├── modules/
│   ├── bar.lua           # tags + three-pill bar (left / mid / right)
│   ├── errors.lua        # startup & runtime errors → notify-send
│   ├── keys.lua          # global keys + client keys
│   ├── menu.lua          # right-click menu + .desktop submenu (auto-refresh)
│   ├── mouse.lua         # desktop mouse bindings
│   ├── rules.lua         # app → tag routing, titlebar, floating, scratchpad
│   ├── scratchpad.lua    # dropdown window based on instance name
│   ├── signals.lua       # focus, border, titlebar buttons on the right side
│   ├── theme_export.lua  # write color palette to rofi / dunst / kitty
│   ├── variables.lua     # most frequently changed settings
│   ├── wallpaper.lua     # apply wallpaper per scheme
│   └── widgets.lua       # all bar widgets + calendar & layout popups
├── themes/
│   ├── colors.lua        # color palettes (pure data)
│   ├── fonts.lua         # UI / hotkeys font sizes (single place)
│   ├── theme.lua         # palette → beautiful.* variables
│   └── wallpapers.lua    # scheme → wallpaper filename mapping
├── scripts/
│   ├── autorun.sh        # run by rc.lua on every restart
│   ├── changevolume      # pamixer + notification + volume::changed signal
│   ├── changemic         # pamixer on default source + mic::changed signal
│   ├── colorscheme       # switch scheme + restart awesome
│   ├── networkmenu       # nmcli-based rofi Wi-Fi menu
│   ├── networkstatus     # source-aware status for the bar network pill
│   └── power             # logout / reboot / shutdown via rofi
├── dunst/dunstrc
├── kitty/kitty.conf
├── kitty/current-theme.conf   # GENERATED
├── picom/picom.conf
└── rofi/
    ├── config.rasi
    ├── power.rasi
    └── scheme.rasi             # GENERATED
```

Most modules return a table and expose an `.init()` function; `scratchpad.lua`
and `wallpaper.lua` are helpers loaded by their consumers. `rc.lua` calls the
modules in a fixed order: error handler → variables → theme → export → menu →
widgets → bar → rules → signals → keys → mouse → autorun.

## Installation

Install AwesomeWM 4.3 and the runtime packages listed in
[Dependencies](#dependencies), then clone the repository over the config path.
Back up or remove an existing `~/.config/awesome` first; the clone needs an
empty target:

```bash
git clone https://github.com/funny-netizen/awesome.git ~/.config/awesome
awesome -k ~/.config/awesome/rc.lua   # check syntax
awesome-client 'awesome.restart()'    # apply
```

The repository root is `.config/awesome`. On this machine `~/.config/awesome`
is a symlink to the repo folder, so editing in the repo takes effect in the
session directly.

## Dependencies

The table lists the Arch Linux packages and external tools used on this machine.

| Package | Used for |
|---|---|
| `awesome` 4.3, `lgi`, Lua 5.3 | window manager |
| `kitty` | terminal (including scratchpad via `--name`) |
| `rofi` | app launcher, power menu, network menu, colorscheme picker |
| `dunst`, `dunstctl` | notifications |
| `picom` | shadow, blur, animations, dim unfocused |
| `pamixer` | volume and microphone (default source) |
| `networkmanager` + `network-manager-applet` (`nmcli`, `nm-connection-editor`) or `dhcpcd` + `iproute2` (`ip`) | network widget & menu |
| `bluez-utils` (`bluetoothctl`) | bluetooth widget |
| `flameshot` | screenshot |
| `thunar`, `geany`, `ONLYOFFICE` | file manager & editor |
| `fresh` | fallback editor when `$EDITOR` is unset |
| `lxtask` | task manager (`Alt + Ctrl + Delete`) |
| `pavucontrol-qt` | volume pill left-click tab 3 (`-t 3`), mic pill tab 4 (`-t 4`) |
| `pulsemixer`, `ncmpcpp`, `ranger`, `pavucontrol` | scratchpads |
| `librewolf` AppImage | browser (path in `variables.lua`) |
| `xsettingsd`, `mate-polkit`, `xorg-xsetroot`, `dex` | services from `autorun.sh` |
| `nvidia-utils` (`nvidia-smi`) | **optional**, GPU & VRAM widgets |
| JetBrainsMono Nerd Font, Papirus | icon font & notification icons |

## Usage

Press `Super + /` for the built-in hotkeys popup. The shortcuts reached most
often:

| Combination | Action |
|---|---|
| `Super + Return` | open kitty |
| `Super + d` | rofi application launcher |
| `Super + Shift + t` | change color scheme |
| `Super + Shift + r` | reload AwesomeWM |
| `Super + Shift + q` | quit AwesomeWM |

The full set is in [Keybindings](#keybindings); edit `modules/variables.lua`
for paths and defaults, then reload with `Super + Shift + r`.

## Quick configuration

All main settings live in `modules/variables.lua`:

```lua
-- excerpt from modules/variables.lua
local awful = require("awful")
M.terminal     = "kitty"
M.editor       = os.getenv("EDITOR") or "fresh"
M.browser      = os.getenv("HOME") .. "/AppImages/librewolf.appimage"
M.file_manager = "thunar"
M.modkey       = "Mod4"          -- Super
M.colorscheme  = "tokyo_night"
M.tags         = { "1", "2", "3", "4", "5", "6", "7", "8", "9" }
M.layouts      = {
    awful.layout.suit.spiral,
    awful.layout.suit.tile,
    awful.layout.suit.tile.left,
    awful.layout.suit.fair,
    awful.layout.suit.fair.horizontal,
}
```

Other frequently adjusted settings:

- **Wallpaper**: place files in `~/Pictures/Wallpapers/`, then add a mapping in
  `themes/wallpapers.lua`. If a file is missing, the current wallpaper is kept.
- **Bar transparency**: `BAR_ALPHA` in `modules/bar.lua` controls the right
  pill. Default `"e6"` (semi-transparent); the left and middle pills are
  explicitly fully transparent.
- **Popup gap**: `POPUP_GAP` in `modules/widgets.lua`.
- **Fonts**: UI and hotkeys sizes live in `themes/fonts.lua` (`ui`, `hotkeys`,
  `hotkeys_desc`). Rofi uses a literal font in `rofi/config.rasi` and
  `rofi/power.rasi` (rasi variables cannot store a quoted font string).

## Color system

`themes/colors.lua` contains ten palettes:

- `catppuccin_frappe`
- `catppuccin_latte`
- `catppuccin_macchiato`
- `catppuccin_mocha`
- `dracula`
- `everblush`
- `nord`
- `rose_pine`
- `shades_of_purple`
- `tokyo_night` (default)

Each palette provides `bg`, `bg_alt`, `fg`, `muted`, `accent`, `primary`,
`alert`, `warn`, `bg_deep`, eight derived color groups (`main`/`soft`/`dim`),
and 16 ANSI colors for kitty. Palette bases follow the named schemes (Nord,
Dracula, Tokyo Night, Catppuccin, Everblush, Rose Pine, Shades of Purple);
`bg_deep`, `soft`, and `dim` are derived blends. If `M.colorscheme` does not
name a valid palette, `themes/theme.lua` falls back to the first valid scheme
alphabetically and sends a critical notification.

The flow:

1. `themes/theme.lua` maps the palette to `beautiful.*`.
2. `modules/theme_export.lua` writes `rofi/scheme.rasi`, rewrites color values in
   `dunst/dunstrc`, and generates `kitty/current-theme.conf`. Changed files
   trigger `dunstctl reload` or a kitty `SIGUSR1`.
3. `scripts/colorscheme` changes `M.colorscheme` in `variables.lua`, then
   calls `awesome.restart()`.

Switch themes via `Super+Shift+t`, or pass a name directly:

```bash
~/.config/awesome/scripts/colorscheme catppuccin_mocha
```

Without an argument, `scripts/colorscheme` opens a rofi picker.

> `rofi/scheme.rasi` and `kitty/current-theme.conf` are GENERATED files — do not
> edit manually. Colors in `dunst/dunstrc` are also overwritten on restart.

## Bar and widgets

The bar is one wibox with three pill containers:

| Zone | Contents |
|---|---|
| left | launcher icon, taglist, separator, layoutbox (click for layout popup) |
| mid | clock (click for calendar) |
| right | CPU, MEM, GPU, VRAM, volume, microphone, network, bluetooth, systray |

The taglist filters to non-empty tags, so `Super + 1..9` remains the direct way
to switch to an empty tag. Volume and microphone pills stay compact (level icon
only) and their sliders animate open on level change, hover, or click. Each
collapses after ~4s idle or as soon as the pointer leaves the pill. Volume
left-click opens `pavucontrol-qt` on tab 3 (audio), microphone left-click on tab
4 (input devices); right-click mutes and scroll up/down changes the level.

The network pill uses `scripts/networkstatus`: it prefers NetworkManager when
`nmcli` can reach the daemon, otherwise dhcpcd, otherwise the kernel state from
`ip`. NetworkManager reports the active connection and connectivity; the other
paths require a default route plus a global address. The offline icon appears
only when no usable connection is found. Left-click opens `networkmenu` only
under NetworkManager; with other sources it shows the current status as a
notification.

CPU, MEM, GPU, and VRAM share the same format: text label + progress bar and a
tooltip with detailed numbers. Clicking one of those pills slides its progress
bar open/closed. GPU/VRAM come from `nvidia-smi` every 3 seconds and are hidden
automatically if it is unavailable. A battery widget also exists in
`widgets.lua` but is not placed on the bar. The screenshot, power, and
window-title widgets are defined there too, but are not placed on the bar.

Polling intervals: CPU 2s, MEM 5s, GPU/VRAM 3s, volume 5s, microphone 5s,
network 10s, bluetooth 10s, battery 30s.

Calendar and layout popups close automatically ~0.3s after the cursor leaves
the popup and its anchor pill.

## Keybindings

`Mod4` = Super.

### General

| Combination | Action |
|---|---|
| `Super + /` | hotkeys popup |
| `Super + Shift + r` | restart awesome |
| `Super + Shift + q` | quit awesome |
| `Super + Shift + e` | power menu |
| `Super + Shift + t` | change colorscheme |

### Launcher & scratchpad

| Combination | Action |
|---|---|
| `Super + Return` | kitty |
| `Super + d` | rofi app launcher |
| `Super + b` / `Super + Shift + b` | browser / private window |
| `Super + e` | file manager |
| `Alt + Shift + e` | GUI editor |
| `Alt + Ctrl + Delete` | task manager |
| `Super + Shift + Return` | scratchpad terminal |
| `Super + Shift + v` | scratchpad pulsemixer |
| `Super + Alt + m` | scratchpad music (ncmpcpp) |

`ranger` and `pavucontrol` scratchpads are defined in `modules/scratchpad.lua`;
their keybindings are currently commented out.

### Tag, layout & client

| Combination | Action |
|---|---|
| `Super + 1..9` | view tag |
| `Super + Ctrl + 1..9` | move client to tag |
| `Super + Shift + 1..9` | move client to tag and follow |
| `Super + Ctrl + ←/→` | next / previous occupied tag |
| `Ctrl + Shift + 1..5` | set layout (order in `variables.lua`) |
| `Super + ←/→/↑/↓` | focus next / previous / above / below |
| `Super + Shift + ←/→/↑/↓` | swap with next / previous / above / below |
| `Super + Alt + ←/→` | shrink / grow master |
| `Super + Alt + ↑/↓` | shrink / grow client |
| `Super + q` | close client |
| `Super + Ctrl + f` | fullscreen |
| `Super + space` | toggle floating |
| `Super + Ctrl + Return` | swap with master |
| `Super + o` | move to next screen |
| `Super + t` | toggle always-on-top |
| `Super + n` | minimize |
| `Super + m` | (un)maximize |
| `Super + Ctrl + m` / `Super + Shift + m` | maximize vertically / horizontally |

### Media & mouse

| Combination | Action |
|---|---|
| `XF86AudioRaise/LowerVolume`, `XF86AudioMute` | volume |
| `Super + Print` / `Print` | full / area screenshot to `~/Pictures/Screenshots/` |
| Right-click on desktop | main menu |
| Scroll on desktop | previous / next tag |
| `Super + drag left` / `Super + drag right` | move / resize client |

App routing to tags lives in `modules/rules.lua` (kitty → 1, browser → 2,
thunar → 3, Geany/ONLYOFFICE → 4, GitHub Desktop → 5, games → 7, obs → 9).

## Scripts

| Script | Function |
|---|---|
| `autorun.sh` | polkit agent, xsettingsd, `dex` (.desktop autostart), dunst, picom, cursor; skipped if already running. Log: `~/.cache/awesome/autorun.log` |
| `changevolume up\|down\|mute [quiet]` | pamixer + notification + emit `volume::changed` |
| `changemic up\|down\|mute [quiet]` | pamixer on the default source + notification + emit `mic::changed` |
| `colorscheme [name]` | pick palette via rofi or argument, then restart |
| `networkstatus` | source-aware status for the network pill: nmcli → dhcpcd → `ip`; output glyph/label/source/state |
| `networkmenu` | Wi-Fi on/off, connect/disconnect network, password prompt (used by network pill only when NetworkManager is active) |
| `power` | logout / reboot / shutdown |

## Reload and troubleshooting

```bash
awesome -k ~/.config/awesome/rc.lua        # check syntax
luac -p rc.lua modules/*.lua themes/*.lua  # syntax-only fallback
bash -n scripts/*                          # shell syntax
awesome-client 'awesome.restart()'         # reload
tail -f ~/.cache/awesome/autorun.log       # autorun service log
```

Startup and runtime errors go to stderr and also trigger a critical notification
via `notify-send` (`modules/errors.lua`). Also check `awesome.startup_errors`.

If the GPU/VRAM widgets do not appear, make sure `nvidia-smi` can run. If a new
palette is not picked up, check that `scripts/colorscheme` successfully wrote
`M.colorscheme` in `modules/variables.lua` and that a restart happened. If the
network pill looks wrong, run `scripts/networkstatus` directly; only the `nm`
source opens `networkmenu` on click.

## Contributing and license

This is a personal configuration, not a supported project. Issues and pull
requests are welcome at <https://github.com/funny-netizen/awesome>, but no
response time is promised.

Licensed under the GNU General Public License v3.0 (GPL-3.0-only). See
[LICENSE](LICENSE) for the full text.

Copyright (C) 2026 funny-netizen.
