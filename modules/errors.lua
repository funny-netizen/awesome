-- modules/errors.lua

local awful = require("awful")

local M = {}

local function report(kind, err)
    io.stderr:write("AwesomeWM " .. kind .. ": " .. tostring(err) .. "\n")
    awful.spawn({ "notify-send", "-u", "critical", "AwesomeWM " .. kind, tostring(err) }, false)
end

function M.init()
    if awesome.startup_errors then
        report("startup error", awesome.startup_errors)
    end

    local in_error = false
    awesome.connect_signal("debug::error", function(err)
        if in_error then return end
        in_error = true
        report("runtime error", err)
        in_error = false
    end)
end

return M
