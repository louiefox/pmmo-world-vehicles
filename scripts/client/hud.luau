local ink = "0b1120ed"
local yellow = "ffcd58"
local white = "f3f8ff"
local mint = "56dfcf"

hook.Add("Draw", "Trial.instruments", function()
    if view.hudHidden then return end
    local h = view.hud
    local cx = view.width / 2
    local y = view.height - 120
    if h.driving or h.altitude >= 0 then
        local speed = math.floor(h.speed * 3.6 + 0.5)
        draw.rect(cx - 150, y, 300, 100, ink)
        draw.text(cx - 134, y + 53, speed, 44, white)
        draw.text(cx - 134, y + 76, "KM/H", 13, yellow)
        draw.line(cx - 24, y + 14, cx - 24, y + 78, "424756")
        if h.driving then
            draw.text(cx - 8, y + 29, "WASD   Drive", 15, white)
            draw.text(cx - 8, y + 51, "Space   Brake", 15, white)
            draw.text(cx - 8, y + 73, "F   Exit", 15, mint)
        else
            draw.text(cx - 8, y + 31, "ALT   " .. math.floor(h.altitude) .. " m", 17, mint)
            draw.text(cx - 8, y + 59, "V/S   " .. math.floor(h.climb) .. " m/s", 15, white)
            local horizon = view.height / 2
            local bank = h.tiltX * 34
            local pitch = h.tiltZ * 34
            draw.line(cx - 50, horizon, cx - 36, horizon, white)
            draw.line(cx + 36, horizon, cx + 50, horizon, white)
            draw.line(cx - 30, horizon + pitch - bank, cx + 30, horizon + pitch + bank, mint)
            draw.circle(cx, horizon, 3, yellow)
            local controls = "WASD   Tilt     Q / E   Yaw"
            if h.action.landed then controls = "Shift   Take off     F   Exit" end
            if h.action.blocked then controls = "Move clear of obstacles to land" end
            draw.label(cx - 170, y - 34, 340, controls, 14, white, "center")
            draw.label(cx - 170, y - 13, 340, "Shift   Ascend     Z   Descend     Mouse   Look", 13, mint, "center")
        end
        draw.progress(cx - 150, y + 94, 300, 6, speed / 200, "323c4b", yellow)
    else
        if h.aiming then draw.circle(cx, view.height / 2, 3, yellow) end
        if h.interaction ~= "" then
            draw.rect(cx - 140, y + 36, 280, 44, yellow)
            draw.label(cx - 136, y + 64, 272, "[F]   " .. h.interaction, 17, ink, "center")
        end
    end
    local message = h.notice or h.reward or h.updated
    if message then
        draw.label(8, y - 62, view.width - 16, message, 16, yellow, "center")
    end
    for _, tag in ipairs(view.labels) do
        draw.label(tag.x - 96, tag.y, 192, tag.text, 14, mint, "center")
    end
end)

hook.Add("DrawTransition", "Trial.travel", function(trip)
    draw.rect(0, 0, view.width, view.height, "0b1120")
    draw.progress(0, view.height / 2, view.width, 8, trip.progress, "323c4b", yellow)
    draw.label(16, view.height / 2 - 24, view.width - 32, trip.destination, 26, white, "right")
end)
