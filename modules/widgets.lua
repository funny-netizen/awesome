-- modules/widgets.lua: everything that goes in the bar

local awful = require("awful")
local wibox = require("wibox")
local gears = require("gears")
local beautiful = require("beautiful")
local variables = require("modules.variables")
local dpi = require("beautiful.xresources").apply_dpi

local widgets = {}

local RADIUS = 8

local function rounded(cr, w, h)
    gears.shape.rounded_rect(cr, w, h, RADIUS)
end

local function colored(text, color)
    return string.format('<span foreground="%s">%s</span>', color, text)
end

local function icon_text(glyph, text, color)
    return colored(glyph .. " ", color or beautiful.primary) .. colored(text, beautiful.fg_normal)
end

local function textbox(args)
    args = args or {}
    args.font = beautiful.font
    args.widget = wibox.widget.textbox
    return wibox.widget(args)
end

local function pill(widget, bg)
    return wibox.widget {
        {
            widget,
            left = 8, right = 8, top = 4, bottom = 4,
            widget = wibox.container.margin,
        },
        bg = bg or beautiful.bg_alt .. "90", -- "90" = kontras lebih jelas; "B0" = lebih terang lagi
        shape = rounded,
        widget = wibox.container.background,
    }
end

-- slide a constrained bar in and out when its pill is clicked
local function slide_bar(box, full_width)
    local compact, timer = true, nil
    local function to(target)
        local from = box.width or 0
        if from == target then return end
        if timer then timer:stop() end
        timer = gears.timer {
            timeout = 0.016,
            callback = function()
                local step = target > from and 2 or -2
                local v = from + step
                if (step > 0 and v >= target) or (step < 0 and v <= target) then
                    box.width = target
                    timer:stop()
                else
                    box.width = v
                    from = v
                end
            end,
        }
        timer:start()
    end
    to(0) -- start compact
    return function()
        compact = not compact
        to(compact and 0 or full_width)
    end
end

-- a collapsible bar: compact by default, animates open on expand(), then
-- collapses after `idle` seconds or as soon as the pointer leaves the pill
local function expandable_bar(full_width, idle)
    local box = wibox.container.constraint()
    box:set_strategy("exact")
    box:set_width(0)
    local hovered = false
    local anim_timer, collapse_timer = nil, nil

    local function stop_anim()
        if anim_timer then anim_timer:stop(); anim_timer = nil end
    end
    local function stop_collapse()
        if collapse_timer then collapse_timer:stop(); collapse_timer = nil end
    end

    -- animate the constraint width, running on_done once the target is reached
    local function to_width(target, on_done)
        local from = box.width or 0
        if from == target then
            if on_done then on_done() end
            return
        end
        stop_anim()
        anim_timer = gears.timer {
            timeout = 0.016,
            callback = function()
                local step = target > from and 2 or -2
                local v = from + step
                if (step > 0 and v >= target) or (step < 0 and v <= target) then
                    box.width = target
                    stop_anim()
                    if on_done then on_done() end
                else
                    box.width = v
                    from = v
                end
            end,
        }
        anim_timer:start()
    end

    -- forward declarations: the idle timer and collapse call each other
    local expand, collapse
    local function schedule_collapse()
        stop_collapse()
        if hovered then return end -- stay open while the pointer rests on the pill
        collapse_timer = gears.timer {
            timeout = idle or 4,
            callback = function()
                collapse_timer = nil
                collapse()
            end,
        }
        collapse_timer:start()
    end
    expand = function()
        stop_collapse() -- reset the idle countdown on every new trigger
        to_width(full_width, schedule_collapse)
    end
    collapse = function()
        if hovered then return end
        stop_collapse()
        to_width(0)
    end

    local function bind(p)
        p:connect_signal("mouse::enter", function() hovered = true; expand() end)
        p:connect_signal("mouse::leave", function() hovered = false; collapse() end)
    end
    return box, expand, bind
end

local function read_file(path)
    local f = io.open(path)
    if not f then return "" end
    local s = f:read("a")
    f:close()
    return s
end

local function buttons(map)
    local t = {}
    for button, fn in pairs(map) do
        table.insert(t, awful.button({}, button, fn))
    end
    return gears.table.join(table.unpack(t))
end

-- popup placement / auto-hide, shared by the calendar and layout popups
local POPUP_GAP      = dpi(6)
local AUTOHIDE_DELAY = 0.3
local HIDE_MARGIN    = 4

-- mouse.current_widget_geometry is usually the innermost textbox/imagebox.
-- Walk the wibar hierarchy to find the actual pill the buttons live on.
local function anchor_at(target)
    local wibar = mouse.current_wibox
    if wibar then
        local coords = mouse.coords()
        for _, entry in ipairs(wibar:find_widgets(coords.x, coords.y)) do
            if entry.widget == target then return entry end
        end
    end
    return mouse.current_widget_geometry
end

local function absolute_geo(geo)
    if not geo then return nil end
    local d = nil
    if geo.drawable then
        if geo.drawable.get_wibox then
            d = geo.drawable.get_wibox():geometry()
        elseif geo.drawable.geometry then
            d = geo.drawable:geometry()
        end
    end
    if d then
        return { x = d.x + geo.x, y = d.y + geo.y,
                 width = geo.width, height = geo.height }
    end
    return geo
end

local function place_below(popup, geo, anchor)
    if not geo then return end
    awful.placement.next_to(popup, {
        geometry            = geo,
        preferred_positions = "bottom",
        preferred_anchors   = anchor or "middle",
        offset              = { y = POPUP_GAP },
    })
end

local function place_popup(popup, geo, anchor)
    if not geo then
        awful.placement.top(popup, { margins = { top = 50 } })
        return
    end

    place_below(popup, geo, anchor) -- horizontal position comes from the pill

    -- start the popup exactly at the top border of the focused window
    local c = client.focus
    if c and c.screen == mouse.screen then
        local y = c:geometry().y
        local s = c.screen.geometry
        if y >= geo.y + geo.height and y + popup.height <= s.y + s.height then
            popup.y = y
        end
    end
end

local function arm_autohide(popup)
    if popup._autohide then return end
    local timer -- declared first so the callback can capture it
    timer = gears.timer {
        timeout     = AUTOHIDE_DELAY,
        single_shot = true,
        autostart   = false,
        callback = function()
            if not popup.visible then return end
            local p = popup:geometry()
            local coords = mouse.coords()
            local mx, my = coords.x, coords.y
            local function inside(g)
                if not g then return false end
                if type(g.x) ~= "number" or type(g.y) ~= "number"
                   or type(g.width) ~= "number" or type(g.height) ~= "number" then
                    return false
                end
                return mx >= g.x - HIDE_MARGIN and mx <= g.x + g.width + HIDE_MARGIN
                    and my >= g.y - HIDE_MARGIN and my <= g.y + g.height + HIDE_MARGIN
            end
            if inside(p) or inside(popup._anchor_abs) then return end
            popup.visible = false
            timer:stop()
        end,
    }
    popup._autohide = timer
    popup:connect_signal("mouse::leave", function()
        if popup.visible then timer:again() end
    end)
end

local function watch_anchor(popup, target)
    if not target then return end
    target:connect_signal("mouse::leave", function()
        if popup.visible and popup._autohide then popup._autohide:again() end
    end)
end

local function show_popup(popup, target, anchor)
    local geo = anchor_at(target)          -- captured while the click is still on the pill
    popup._anchor_abs = absolute_geo(geo)
    popup.visible = true
    place_popup(popup, geo, anchor)         -- first pass with the current size
    gears.timer.delayed_call(function()
        if not popup.visible then return end
        place_popup(popup, geo, anchor)     -- corrected once the final size is known
        if popup._autohide then popup._autohide:again() end
    end)
end

local function hide_popup(popup)
    popup.visible = false
    if popup._autohide then popup._autohide:stop() end
end

-- systray
widgets.systray = wibox.widget.systray()

-- clock, click for a calendar
widgets.clock = pill(wibox.widget {
    format = "%a %d %I:%M %p",
    font = beautiful.font,
    widget = wibox.widget.textclock,
}, beautiful.accent)
widgets.clock.fg = beautiful.bg_normal

local function calendar_cell(widget, flag)
    if flag == "header" then
        widget.font = beautiful.taglist_font_selected
        widget.markup = colored(widget.text, beautiful.primary)
    elseif flag == "weekday" then
        widget.markup = colored(widget.text, beautiful.muted)
    elseif flag == "focus" then
        return wibox.widget {
            { widget, left = 4, right = 4, widget = wibox.container.margin },
            bg = beautiful.accent,
            fg = beautiful.bg_normal,
            shape = rounded,
            widget = wibox.container.background,
        }
    end
    return widget
end

local calendar = awful.popup {
    widget = wibox.widget { margins = 12, widget = wibox.container.margin },
    ontop = true,
    visible = false,
    bg = beautiful.bg_normal,
    border_width = 1,
    border_color = beautiful.bg_alt,
    shape = rounded,
}

widgets.calendar = calendar
arm_autohide(calendar)
watch_anchor(calendar, widgets.clock)

function widgets.toggle_calendar()
    if calendar.visible then
        hide_popup(calendar)
        return
    end
    calendar.widget.widget = wibox.widget.calendar.month(os.date("*t"), beautiful.font)
    calendar.widget.widget.fn_embed = calendar_cell
    show_popup(calendar, widgets.clock)
end

widgets.clock:buttons(buttons { [1] = widgets.toggle_calendar })

-- =====================================================================
-- LAYOUT POPUP (Muncul saat ikon layout di bar diklik)
-- =====================================================================
local layout_popup = awful.popup {
    -- [NOTE] Area padding di dalam popup (jarak antara border dengan isi)
    widget = wibox.widget { margins = 12, widget = wibox.container.margin },
    ontop = true,
    visible = false,
    
    -- [NOTE] Kustomisasi Tampilan Popup:
    bg = beautiful.bg_normal,             -- Warna background popup
    border_width = 1,                     -- Ketebalan border (0 jika tidak mau ada border)
    border_color = beautiful.bg_alt,      -- Warna border
    shape = rounded,                      -- Bentuk sudut (mengikuti RADIUS di paling atas)
}

arm_autohide(layout_popup)

function widgets.toggle_layout_popup(s, anchor)
    if layout_popup.visible then
        hide_popup(layout_popup)
        return
    end

    local items = {}
    local current_layout = awful.layout.get(s) -- Ambil layout yang sedang aktif saat ini

    -- Looping semua layout yang terdaftar di modules/variables.lua
    for _, l in ipairs(variables.layouts) do
        
        -- [NOTE] Logika Warna: Cek apakah ini layout yang sedang aktif
        local is_current = (current_layout == l)
        local bg_color = is_current and beautiful.accent or "#00000000" -- Transparan jika tidak aktif
        local fg_color = is_current and beautiful.bg_normal or beautiful.fg_normal
        
        -- [NOTE] Teks Nama Layout (misal: "tile", "spiral")
        local text_widget = wibox.widget {
            markup = colored(l.name, fg_color),
            font = beautiful.font,
            widget = wibox.widget.textbox,
            valign = "center",
        }

        -- [NOTE] Ikon Layout otomatis diambil dari themes/theme.lua (misal: theme.layout_tile)
        local icon_widget = wibox.widget {
            image = beautiful["layout_" .. l.name],
            resize = true,
            forced_height = 24,  -- [EDIT DISINI] Ubah ukuran ikon (lebar/tinggi)
            forced_width = 24,
            widget = wibox.widget.imagebox,
        }

        -- [NOTE] Susunan dalam satu baris (Ikon + Teks)
        local item_widget = wibox.widget {
            {
                icon_widget,
                {
                    text_widget,
                    left = 10, -- [EDIT DISINI] Jarak antara ikon dan teks
                    widget = wibox.container.margin,
                },
                spacing = 8,
                layout = wibox.layout.fixed.horizontal,
                valign = "center",
            },
            bg = bg_color,
            shape = rounded,
            widget = wibox.container.background,
        }
        
        -- [NOTE] Wrapper (pembungkus) agar area klik lebih luas dan lega
        local clickable_item = wibox.widget {
            {
                item_widget,
                left = 8, right = 8, top = 4, bottom = 4, -- [EDIT DISINI] Padding per item layout
                widget = wibox.container.margin,
            },
            widget = wibox.container.background,
        }

        -- [NOTE] Aksi saat layout di-klik: Ganti layout, lalu tutup popup
        clickable_item:buttons(gears.table.join(
            awful.button({}, 1, function()
                awful.layout.set(l)
                hide_popup(layout_popup)
            end)
        ))

        table.insert(items, clickable_item)
    end

    -- [NOTE] Gabungkan semua item ke dalam popup
    layout_popup.widget.widget = wibox.widget {
        spacing = 2, -- [EDIT DISINI] Jarak antar baris layout
        layout = wibox.layout.fixed.vertical,
        table.unpack(items)
    }

    show_popup(layout_popup, anchor, "front")
end

-- cpu
local cpu_text = textbox()
local cpu_bar = wibox.widget {
    max_value = 100,
    forced_width = 50,
    color = beautiful.accent,
    background_color = beautiful.bg_alt .. "80",
    shape = gears.shape.rounded_bar,
    widget = wibox.widget.progressbar,
}
local cpu_bar_box = wibox.container.constraint()
cpu_bar_box:set_strategy("exact")
cpu_bar_box:set_width(0)
cpu_bar_box:set_widget(wibox.widget {
    cpu_bar, left = 4, right = 4, top = 13, bottom = 13, widget = wibox.container.margin,
})
widgets.cpu = pill(wibox.widget {
    cpu_text,
    cpu_bar_box,
    spacing = 2,
    layout = wibox.layout.fixed.horizontal,
})
local cpu_tip = awful.tooltip({ objects = { widgets.cpu }, text = "CPU 0%" })
widgets.cpu:buttons(buttons { [1] = slide_bar(cpu_bar_box, 58) })
local cpu_prev = { total = 0, idle = 0 }

function widgets.update_cpu()
    local fields = {}
    for v in (read_file("/proc/stat"):match("cpu%s+([%d%s]+)") or ""):gmatch("%d+") do
        fields[#fields + 1] = tonumber(v)
    end
    if #fields < 5 then return end
    local total = 0
    for i = 1, math.min(#fields, 8) do total = total + fields[i] end
    local idle = fields[4] + fields[5]
    local d_total, d_idle = total - cpu_prev.total, idle - cpu_prev.idle
    cpu_prev.total, cpu_prev.idle = total, idle
    local usage = d_total > 0 and math.floor((d_total - d_idle) / d_total * 100 + 0.5) or 0
    cpu_text.markup = icon_text("CPU", usage .. "%")
    cpu_bar.value = usage
    cpu_tip.text = "CPU " .. usage .. "%"
end

-- memory
local mem_text = textbox()
local mem_bar = wibox.widget {
    max_value = 100,
    forced_width = 50,
    color = beautiful.accent,
    background_color = beautiful.bg_alt .. "80",
    shape = gears.shape.rounded_bar,
    widget = wibox.widget.progressbar,
}
local mem_bar_box = wibox.container.constraint()
mem_bar_box:set_strategy("exact")
mem_bar_box:set_width(0)
mem_bar_box:set_widget(wibox.widget {
    mem_bar, left = 4, right = 4, top = 13, bottom = 13, widget = wibox.container.margin,
})
widgets.memory = pill(wibox.widget {
    mem_text,
    mem_bar_box,
    spacing = 2,
    layout = wibox.layout.fixed.horizontal,
})
local mem_tip = awful.tooltip({ objects = { widgets.memory }, text = "MEM 0%" })
widgets.memory:buttons(buttons { [1] = slide_bar(mem_bar_box, 58) })

function widgets.update_mem()
    local info = read_file("/proc/meminfo")
    local total = tonumber(info:match("MemTotal:%s+(%d+)"))
    local avail = tonumber(info:match("MemAvailable:%s+(%d+)"))
    if not (total and avail) then return end
    local percent = math.floor((total - avail) / total * 100)
    mem_text.markup = icon_text("MEM", percent .. "%")
    mem_bar.value = percent
    mem_tip.text = string.format("MEM %d%%  %.1f / %.1f GiB",
        percent, (total - avail) / 1048576, total / 1048576)
end

-- volume (expandable slider): compact level glyph until change/hover/click
local vol_text = textbox()
local vol_bar = wibox.widget {
    max_value = 100,
    forced_width = 66,
    color = beautiful.accent,
    background_color = beautiful.bg_alt .. "80",
    shape = gears.shape.rounded_bar,
    widget = wibox.widget.progressbar,
}
local volume_box, expand_volume, bind_volume = expandable_bar(66, 4)
volume_box:set_widget(wibox.widget {
    vol_bar, left = 4, right = 4, top = 13, bottom = 13, widget = wibox.container.margin,
})
widgets.volume = pill(wibox.widget {
    vol_text,
    volume_box,
    spacing = 2,
    layout = wibox.layout.fixed.horizontal,
})
bind_volume(widgets.volume)

local vol_tip = awful.tooltip({ objects = { widgets.volume }, text = "volume 0%" })

local last_level = nil
function widgets.update_volume()
    awful.spawn.easy_async("pamixer --get-volume-human", function(out)
        local level = tonumber(out:match("%d+")) or 0
        local glyph = " "
        if out:find("muted") then
            glyph, level = "󰖁 ", 0
        elseif level < 25 then
            glyph = " "
        elseif level < 50 then
            glyph = " "
        elseif level < 75 then
            glyph = " "
        end
        vol_text.markup = colored(glyph, beautiful.primary)
        vol_bar.value = level
        vol_tip.text = "volume " .. level .. "%"
        -- also expand on external changes (e.g. pavucontrol) caught by polling;
        -- skip the very first reading so the pill starts compact
        if last_level ~= nil and last_level ~= level then expand_volume() end
        last_level = level
    end)
end

local changevolume = variables.scripts_dir .. "changevolume "
awesome.connect_signal("volume::changed", function()
    widgets.update_volume()
    expand_volume()
end)
widgets.volume:buttons(buttons {
    [1] = function() expand_volume(); awful.spawn("pavucontrol-qt -t 3", false) end,
    [3] = function() expand_volume(); awful.spawn(changevolume .. "mute quiet", false) end,
    [4] = function() expand_volume(); awful.spawn(changevolume .. "up quiet", false) end,
    [5] = function() expand_volume(); awful.spawn(changevolume .. "down quiet", false) end,
})

-- microphone (same expandable slider, on the default source)
local mic_text = textbox()
local mic_bar = wibox.widget {
    max_value = 100,
    forced_width = 66,
    color = beautiful.accent,
    background_color = beautiful.bg_alt .. "80",
    shape = gears.shape.rounded_bar,
    widget = wibox.widget.progressbar,
}
local mic_box, expand_mic, bind_mic = expandable_bar(66, 4)
mic_box:set_widget(wibox.widget {
    mic_bar, left = 4, right = 4, top = 13, bottom = 13, widget = wibox.container.margin,
})
widgets.mic = pill(wibox.widget {
    mic_text,
    mic_box,
    spacing = 2,
    layout = wibox.layout.fixed.horizontal,
})
bind_mic(widgets.mic)

local mic_tip = awful.tooltip({ objects = { widgets.mic }, text = "microphone 0%" })

local last_mic_level = nil
function widgets.update_mic()
    awful.spawn.easy_async("pamixer --default-source --get-volume-human", function(out)
        local level = tonumber(out:match("%d+")) or 0
        local glyph = "󰍬 " -- nf-md-microphone
        if out:find("muted") then
            glyph, level = "󰍭 ", 0 -- nf-md-microphone_off
        end
        mic_text.markup = colored(glyph, beautiful.primary)
        mic_bar.value = level
        mic_tip.text = "microphone " .. level .. "%"
        -- skip the very first reading so the pill starts compact
        if last_mic_level ~= nil and last_mic_level ~= level then expand_mic() end
        last_mic_level = level
    end)
end

local changemic = variables.scripts_dir .. "changemic "
awesome.connect_signal("mic::changed", function()
    widgets.update_mic()
    expand_mic()
end)
widgets.mic:buttons(buttons {
    [1] = function() expand_mic(); awful.spawn("pavucontrol-qt -t 4", false) end,
    [3] = function() expand_mic(); awful.spawn(changemic .. "mute quiet", false) end,
    [4] = function() expand_mic(); awful.spawn(changemic .. "up quiet", false) end,
    [5] = function() expand_mic(); awful.spawn(changemic .. "down quiet", false) end,
})

-- gpu / vram (nvidia-smi)
local gpu_text = textbox()
local gpu_bar = wibox.widget {
    max_value = 100,
    forced_width = 50,
    color = beautiful.accent,
    background_color = beautiful.bg_alt .. "80",
    shape = gears.shape.rounded_bar,
    widget = wibox.widget.progressbar,
}
local gpu_bar_box = wibox.container.constraint()
gpu_bar_box:set_strategy("exact")
gpu_bar_box:set_width(0)
gpu_bar_box:set_widget(wibox.widget {
    gpu_bar, left = 4, right = 4, top = 13, bottom = 13, widget = wibox.container.margin,
})
widgets.gpu = pill(wibox.widget {
    gpu_text,
    gpu_bar_box,
    spacing = 2,
    layout = wibox.layout.fixed.horizontal,
})
local gpu_tip = awful.tooltip({ objects = { widgets.gpu }, text = "GPU 0%" })
widgets.gpu:buttons(buttons { [1] = slide_bar(gpu_bar_box, 58) })

local vram_text = textbox()
local vram_bar = wibox.widget {
    max_value = 100,
    forced_width = 50,
    color = beautiful.accent,
    background_color = beautiful.bg_alt .. "80",
    shape = gears.shape.rounded_bar,
    widget = wibox.widget.progressbar,
}
local vram_bar_box = wibox.container.constraint()
vram_bar_box:set_strategy("exact")
vram_bar_box:set_width(0)
vram_bar_box:set_widget(wibox.widget {
    vram_bar, left = 4, right = 4, top = 13, bottom = 13, widget = wibox.container.margin,
})
widgets.vram = pill(wibox.widget {
    vram_text,
    vram_bar_box,
    spacing = 2,
    layout = wibox.layout.fixed.horizontal,
})
local vram_tip = awful.tooltip({ objects = { widgets.vram }, text = "VRAM 0 MiB / 0 MiB" })
widgets.vram:buttons(buttons { [1] = slide_bar(vram_bar_box, 58) })

widgets.gpu.visible, widgets.vram.visible = false, false

function widgets.update_gpu()
    awful.spawn.easy_async(
        { "nvidia-smi", "--query-gpu=utilization.gpu,memory.used,memory.total",
          "--format=csv,noheader,nounits" },
        function(out, _, _, exit_code)
            local util, used, total = out:match("(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
            if not util or (exit_code and exit_code ~= 0) then
                widgets.gpu.visible, widgets.vram.visible = false, false
                return
            end
            util, used, total = tonumber(util), tonumber(used), tonumber(total)
            local percent = total > 0 and math.floor(used / total * 100 + 0.5) or 0

            widgets.gpu.visible, widgets.vram.visible = true, true
            gpu_text.markup = icon_text("GPU", util .. "%")
            vram_text.markup = icon_text("VRAM", percent .. "%")
            gpu_bar.value, vram_bar.value = util, percent
            gpu_tip.text = "GPU " .. util .. "%"
            vram_tip.text = string.format("VRAM %d / %d MiB (%d%%)", used, total, percent)
        end)
end

-- battery
local bat_text = textbox()
widgets.battery = pill(bat_text)
widgets.battery.visible = false

local BAT_ICONS = { "", "", "", "", "", "", "", "", "", "" }
widgets.battery_glob = "/sys/class/power_supply/BAT*"

function widgets.update_battery()
    local dir = io.popen("ls -d " .. widgets.battery_glob .. " 2>/dev/null"):read("l")
    widgets.battery.visible = dir ~= nil
    if not dir then return end
    local level = tonumber(read_file(dir .. "/capacity")) or 0
    local status = read_file(dir .. "/status"):match("%a+")
    local glyph = status == "Charging" and "" or BAT_ICONS[math.max(1, math.ceil(level / 10))]
    local color = (level <= 15 and status ~= "Charging") and beautiful.alert or beautiful.primary
    bat_text.markup = icon_text(glyph, level .. "%", color)
end

-- network
local net_text = textbox()
widgets.network = pill(net_text)
local net_tip = awful.tooltip({ objects = { widgets.network }, text = "offline" })

local net_status_cmd = variables.scripts_dir .. "networkstatus"
local net_source = "unknown"

function widgets.update_network()
    awful.spawn.easy_async(net_status_cmd, function(out)
        local glyph, name, source, state =
            out:match("([^\t]+)\t([^\t]*)\t([^\t]*)\t([^\t\n]+)")
        if not glyph then
            glyph, name, source, state = "󰤮 ", "offline", "error", "offline"
        end

        net_source = source
        local color = state == "offline" and beautiful.muted or beautiful.primary
        net_text.markup = colored(glyph, color)
        net_tip.text = name ~= "" and name or ("offline (" .. source .. ")")
    end)
end

widgets.network:buttons(buttons {
    [1] = function()
        if net_source == "nm" then
            awful.spawn(variables.scripts_dir .. "networkmenu", false)
        else
            awful.spawn({ "notify-send", "Network", net_tip.text }, false)
        end
    end,
})
awesome.connect_signal("network::changed", widgets.update_network)

-- bluetooth
local BT_STATUS = [[
out=$(bluetoothctl show 2>/dev/null) || exit 0
case "$out" in
    *"Powered: yes"*) bluetoothctl info 2>/dev/null | grep -q "Connected: yes" && echo connected || echo on ;;
    *"Powered:"*)     echo off ;;
esac]]

local bt_text = textbox()
widgets.bluetooth = pill(bt_text)

function widgets.update_bluetooth()
    awful.spawn.easy_async_with_shell(BT_STATUS, function(out)
        local state = out:match("%a+")
        widgets.bluetooth.visible = state ~= nil
        if state == "connected" then
            bt_text.markup = colored("\u{f294}", beautiful.accent)
        else
            bt_text.markup = colored("", beautiful.muted)
        end
    end)
end

-- screenshot and power buttons
local function button_pill(glyph, map)
    local w = pill(textbox({ markup = colored(" " .. glyph .. " ", beautiful.primary) }))
    w:buttons(buttons(map))
    return w
end

widgets.screenshot = button_pill("\u{f030}", {
    [1] = function() awful.spawn.with_shell("flameshot gui --path ~/Screenshots/") end,
    [3] = function() awful.spawn.with_shell("flameshot full --path ~/Screenshots/") end,
})
widgets.power = button_pill("\u{f011}", {
    [1] = function() awful.spawn(variables.scripts_dir .. "power", false) end,
})

-- focused window title
local title_text = textbox({ ellipsize = "end", align = "center" })
widgets.window_title = pill(title_text)

function widgets.update_title()
    local c = client.focus
    if c and c.valid and c.name then
        title_text.markup = colored(gears.string.xml_escape(c.name), beautiful.fg_normal)
    else
        title_text.markup = colored("Desktop", beautiful.muted)
    end
end

client.connect_signal("focus", widgets.update_title)
client.connect_signal("unfocus", function() gears.timer.delayed_call(widgets.update_title) end)
client.connect_signal("property::name", function(c)
    if c == client.focus then widgets.update_title() end
end)

-- taglist
local function style_tag(self, t)
    self:get_children_by_id("text_role")[1].font =
        t.selected and beautiful.taglist_font_selected or beautiful.font
end

function widgets.taglist(s)
    return awful.widget.taglist {
        screen = s,
        filter = awful.widget.taglist.filter.noempty,
        buttons = buttons {
            [1] = function(t) t:view_only() end,
            [3] = awful.tag.viewtoggle,
            [4] = function(t) awful.tag.viewnext(t.screen) end,
            [5] = function(t) awful.tag.viewprev(t.screen) end,
        },
        widget_template = {
            {
                { id = "text_role", widget = wibox.widget.textbox },
                left = 8, right = 8, top = 4, bottom = 4,
                widget = wibox.container.margin,
            },
            id = "background_role",
            widget = wibox.container.background,
            create_callback = style_tag,
            update_callback = style_tag,
        },
    }
end

-- layoutbox
function widgets.layoutbox(s)
    local box = awful.widget.layoutbox(s)
    local box_pill = pill(box)
    box_pill:buttons(buttons {
        [1] = function() widgets.toggle_layout_popup(s, box_pill) end,
        [3] = function() awful.layout.inc(-1) end,
        [4] = function() awful.layout.inc(1) end,
        [5] = function() awful.layout.inc(-1) end,
    })
    watch_anchor(layout_popup, box_pill)
    return box_pill
end

-- poll intervals in seconds
local pollers = {
    { widgets.update_cpu, 2 },
    { widgets.update_mem, 5 },
    { widgets.update_gpu, 3 },
    { widgets.update_volume, 5 },
    { widgets.update_mic, 5 },
    { widgets.update_battery, 30 },
    { widgets.update_network, 10 },
    { widgets.update_bluetooth, 10 },
}

function widgets.init()
    for _, p in ipairs(pollers) do
        gears.timer { timeout = p[2], call_now = true, autostart = true, callback = p[1] }
    end
    widgets.update_title()
end

return widgets