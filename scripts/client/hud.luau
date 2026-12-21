local px, percent = ui.px, ui.percent
local root = ui.hud()
local function panel(left, top, width, height)
    return ui.node(root, {
        positionType="absolute", left=px(left), top=px(top), width=px(width), height=px(height),
        backgroundColor="#0a1629ef", borderRadius=px(12), padding=px(14), gap=px(4), flexDirection="column",
    })
end
local function text(parent, size, color)
    return ui.text(parent, {fontSize=size, color=color or "#edf7ff"})
end

local race = panel(22, 24, 264, 148)
local lap = text(race, 15, "#7ce6e3")
local elapsed = text(race, 21)
local gate = text(race, 15)
local record = text(race, 14, "#b1c5de")
local dash = panel(0, 0, 222, 174)
local speed = text(dash, 34)
local throttle = ui.meter(dash, {width=percent(100),height=px(6),maximum=200,color="#60e2dd",backgroundColor="#243a56"})
local telemetry = text(dash, 16)
local sight = ui.node(root, {positionType="absolute",left=percent(50),top=percent(50)})
local aim = ui.text(sight, {text="+",fontSize=22,positionType="absolute",left=px(-6),top=px(-14)})
local bank = ui.node(sight, {positionType="absolute",left=px(-68),width=px(136),height=px(3)})
local hint = panel(0, 0, 400, 48)
local prompt = text(hint, 14)
local message = ui.text(root, {positionType="absolute",top=px(24),fontSize=18,color="#ffe399",backgroundColor="#071320da"})
hook.Add("Present", "Trial.instruments", function()
    local h, r = view.hud, view.data or {}
    local fly = h.altitude >= 0
    local w, height = view.width, view.height
    race.visible = r.driving ~= nil and (not r.driving or r.elapsed ~= nil)
    if race.visible then
        lap.text = r.driving and "LAP  " .. (r.laps + 1) or "TIME TRIAL"
        elapsed.text = r.driving and r.elapsed .. " s" or "Drive a GT or fly a helicopter"
        gate.text = r.driving and "Next gate   /   " .. r.gate or ""
        record.text = r.driving and "Best   " .. (r.best or "-") .. " s\nTrack record   " .. (r.record or "-") .. " s" or ""
    end
    dash.visible = fly or h.driving == true
    dash.left, dash.top = px(w-244), px(height-196)
    local kmh = math.round(h.speed * 3.6)
    speed.text, throttle.value = kmh .. " km/h", kmh
    telemetry.text = fly and "ALT   " .. math.floor(h.altitude) .. " m\nV/S   " .. math.floor(h.climb) .. " m/s"
        or "WASD   Drive\nSpace   Brake\nF   Exit"
    aim.visible = fly or (not h.driving and h.aiming == true)
    bank.visible = fly
    bank.top = px(h.tiltZ * 34)
    bank.rotate = math.atan(h.tiltX) + (h.inverted and math.pi or 0)
    bank.backgroundColor = h.inverted and "#ff8460" or "#f1fbff"
    local instruction = ""
    if fly then
        instruction = h.action.blocked and "Move clear to land" or h.action.landed and "Shift   Take off     F   Exit"
            or "WASD  Tilt    Q/E  Yaw    Shift/Z  Climb    Mouse  Look"
    elseif not h.driving and h.interaction and h.interaction ~= "" then
        instruction = "[F]   " .. h.interaction
    end
    hint.visible = instruction ~= ""
    hint.left, hint.top = px(math.max(0, w/2-200)), px(height-64)
    prompt.text = instruction
    message.left = px(w/2-88)
    message.text = h.notice or h.reward or h.updated or ""
end)
ui.overlay()
