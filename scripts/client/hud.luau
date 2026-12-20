local function instruments()
    local h = view.hud
    ui.send("hud", {speed = h.speed, driving = h.driving, altitude = h.altitude, climb = h.climb,
        tiltX = h.tiltX, tiltZ = h.tiltZ, inverted = h.inverted, landed = h.action.landed,
        blocked = h.action.blocked, aiming = h.aiming, prompt = h.interaction,
        message = h.notice or h.reward or h.updated, race = view.data})
end

ui.receive("screen.ready", instruments)
hook.Add("Present", "Trial.instruments", instruments)
