# AwesomeWM Config

AwesomeWM 4.3 configuration with a runtime-switchable theme, a three-pill bar
(left / mid / right), and color synchronization to rofi, dunst, and kitty.

![AwesomeWM](https://img.shields.io/badge/AwesomeWM-4.3-blue) ![Lua](https://img.shields.io/badge/Lua-5.3-yellowgreen)

## Contents

- [Structure](#structure)
- [Installation](#installation)
- [Dependencies](#dependencies)
- [Quick configuration](#quick-configuration)
- [Color system](#color-system)
- [Bar & widgets](#bar--widgets)
- [Keybindings](#keybindings)
- [Scripts](#scripts)
- [Reload & troubleshooting](#reload--troubleshooting)

## Structure

```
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
│   ├── colorscheme       # switch scheme + restart awesome
│   ├── networkmenu       # nmcli-based rofi Wi-Fi menu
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

Every module is exported as a table `M` with an `.init()` function. `rc.lua`
calls them in a fixed order: error handler → variables → theme → export → menu →
widgets → bar → rules → signals → keys → mouse → autorun.

## Installation

```bash
git clone <url-repo> ~/.config/awesome
awesome -k ~/.config/awesome/rc.lua   # check syntax
awesome-client 'awesome.restart()'    # apply
```

The repository root is `.config/awesome`. On this machine `~/.config/awesome`
is a symlink to the repo folder, so editing in the repo takes effect in the
session directly.

## Dependencies

| Package | Used for |
|---|---|
| `awesome` 4.3, `lgi`, Lua 5.3 | window manager |
| `kitty` | terminal (including scratchpad via `--name`) |
| `rofi` | app launcher, power menu, network menu, colorscheme picker |
| `dunst`, `dunstctl` | notifications |
| `picom` | shadow, blur, animations, dim unfocused |
| `pamixer` | volume |
| `networkmanager` (`nmcli`, `nm-connection-editor`) | network widget & menu |
| `bluez` (`bluetoothctl`) | bluetooth widget |
| `flameshot` | screenshot |
| `thunar`, `geany`, `ONLYOFFICE` | file manager & editor |
| `librewolf` AppImage | browser (path in `variables.lua`) |
| `xsettingsd`, `mate-polkit`, `xsetroot`, `dex` | services from `autorun.sh` |
| `nvidia-smi` | **optional**, GPU & VRAM widgets |
| JetBrainsMono Nerd Font, Papirus | icon font & notification icons |

## Quick configuration

All main settings live in `modules/variables.lua`:

```lua
M.terminal     = "kitty"
M.editor       = os.getenv("EDITOR") or "fresh"
M.browser      = os.getenv("HOME") .. "/AppImages/librewolf.appimage"
M.file_manager = "thunar"
M.modkey       = "Mod4"          -- Super
M.colorscheme  = "tokyo_night"
M.tags         = { "1", ..., "9" }
M.layouts      = { tile, tile.left, fair, fair.horizontal, spiral }
```

Other frequently adjusted settings:

- **Wallpaper**: place files in `~/Pictures/Wallpapers/`, then add a mapping in
  `themes/wallpapers.lua`. If a file is missing, the current wallpaper is kept.
- **Bar transparency**: `BAR_ALPHA` in `modules/bar.lua`. Default `"e6"`
  (semi-transparent); use `"00"` for fully transparent.
- **Popup gap**: `POPUP_GAP` in `modules/widgets.lua`.
- **Fonts**: UI and hotkeys sizes live in `themes/fonts.lua` (`ui`, `hotkeys`,
  `hotkeys_desc`). Rofi uses a literal font in `rofi/config.rasi` and
  `rofi/power.rasi` (rasi variables cannot store a quoted font string).

## Color system

`themes/colors.lua` contains seven palettes:

- `nord`
- `dracula`
- `tokyo_night` (default)
- `catppuccin_latte`
- `catppuccin_frappe`
- `catppuccin_macchiato`
- `catppuccin_mocha`

Each palette provides `bg`, `bg_alt`, `fg`, `muted`, `accent`, `primary`,
`alert`, `warn`, `bg_deep`, eight derived color groups (`main`/`soft`/`dim`),
and 16 ANSI colors for kitty. Colors come from the official palettes (Nord,
Dracula, Tokyo Night, Catppuccin); `bg_deep`, `soft`, and `dim` are derived
blends.

The flow:

1. `themes/theme.lua` maps the palette to `beautiful.*`.
2. `modules/theme_export.lua` writes `rofi/scheme.rasi`, rewrites color values in
   `dunst/dunstrc`, and generates `kitty/current-theme.conf`.
3. `scripts/colorscheme` changes `M.colorscheme` in `variables.lua`, then
   `awesome.restart()`.

Switch themes via `Super+Shift+t`, or:

```bash
~/.config/awesome/scripts/colorscheme catppuccin_mocha
```

> `rofi/scheme.rasi` and `kitty/current-theme.conf` are GENERATED files — do not
> edit manually. Colors in `dunst/dunstrc` are also overwritten on restart.

## Bar & widgets

The bar is a single transparent wibox containing three separate pills:

| Zone | Contents |
|---|---|
| left | launcher icon, taglist, separator, layoutbox (click for layout popup) |
| mid | clock (click for calendar) |
| right | CPU, MEM, GPU, VRAM, volume, network, bluetooth, systray |

CPU, MEM, GPU, and VRAM share the same format: text label + progress bar and a
tooltip with detailed numbers. Clicking one of those pills slides its progress
bar open/closed. GPU/VRAM come from `nvidia-smi` every 3 seconds and are hidden
automatically if it is unavailable. A battery widget also exists in
`widgets.lua` but is not placed on the bar.

Polling intervals: CPU 2s, MEM 5s, GPU/VRAM 3s, volume 5s, network 10s,
bluetooth 10s, battery 30s.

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

### Tag, layout & client

| Combination | Action |
|---|---|
| `Super + 1..9` | view tag |
| `Super + Ctrl + 1..9` | move client to tag |
| `Super + Shift + 1..9` | move client to tag and follow |
| `Super + Ctrl + ←/→` | next / previous occupied tag |
| `Ctrl + Shift + 1..5` | set layout (order in `variables.lua`) |
| `Super + ←/→/↑/↓` | focus client |
| `Super + Shift + ←/→/↑/↓` | swap client |
| `Super + Alt + ←/→` | master grow / shrink |
| `Super + Alt + ↑/↓` | client grow / shrink |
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
| `Super + Print` / `Print` | full screenshot / area screenshot |
| Right-click on desktop | main menu |
| Scroll on desktop | previous / next tag |
| `Super + drag left` / `Super + drag right` | move / resize client |

App routing to tags lives in `modules/rules.lua` (kitty → 1, browser → 2,
thunar → 3, editor → 4, games → 7, obs → 9).

## Scripts

| Script | Function |
|---|---|
| `autorun.sh` | polkit agent, xsettingsd, `dex` (.desktop autostart), dunst, picom, cursor; skipped if already running. Log: `~/.cache/awesome/autorun.log` |
| `changevolume up\|down\|mute [quiet]` | pamixer + notification + emit `volume::changed` |
| `colorscheme [name]` | pick palette via rofi or argument, then restart |
| `networkmenu` | Wi-Fi on/off, connect/disconnect network, password prompt |
| `power` | logout / reboot / shutdown |

## Reload & troubleshooting

```bash
awesome -k ~/.config/awesome/rc.lua        # check syntax
awesome-client 'awesome.restart()'         # reload
tail -f ~/.cache/awesome/autorun.log       # autorun service log
journalctl --user -u awesome               # if using a systemd user unit
```

Startup and runtime errors go to stderr and also trigger a critical notification
via `notify-send` (`modules/errors.lua`).

If the GPU/VRAM widgets do not appear, make sure `nvidia-smi` can run. If a new
palette is not picked up, check that `scripts/colorscheme` successfully wrote
`M.colorscheme` in `modules/variables.lua` and that a restart happened.
