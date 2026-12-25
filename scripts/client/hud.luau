local px,pct=ui.px,ui.percent
local root=ui.hud()
local ink,accent,paper,teal="#0b1120f2","#ffcd58","#f3f8ff","#56dfcf"
local function panel()
    local frame=ui.node(root,{positionType="absolute",width=px(380),maxWidth=pct(95),backgroundColor=ink,
        padding=px(16),flexDirection="column",gap=px(6)})
    ui.node(frame,{positionType="absolute",top=px(0),left=px(0),height=pct(100),width=px(4),backgroundColor=accent})
    return frame
end
local function text(parent,size,color)
    return ui.text(parent,{fontSize=size or 15,color=color or paper,flexShrink=1})
end
local function row(parent)
    return ui.node(parent,{alignItems="center",justifyContent="spaceBetween",gap=px(8)})
end
local race=panel()
race.top=px(16)
local timing=row(race)
local elapsed=text(timing,24,accent)
local best=text(timing)
local route=row(race)
local gate,lap=text(route,15,teal),text(route,15,teal)
local record=text(race)
local dash=panel()
dash.bottom=px(20)
local flight=text(dash,13,teal)
local instruments=row(dash)
local dial=ui.node(instruments,{flexDirection="column",width=pct(36)})
local speed=text(dial,40,accent)
text(dial).text="KM/H"
local rule=ui.node(instruments,{width=px(1),height=pct(90),backgroundColor="#576075"})
local telemetry=text(instruments,15)
telemetry.flexGrow=1
local throttle=ui.meter(dash,{width=pct(100),height=px(6),maximum=200,color=accent,backgroundColor="#394052"})
local sight=ui.node(root,{positionType="absolute",left=pct(50),top=pct(50),translateX=pct(-50),width=px(112),justifyContent="center"})
local aim=ui.node(sight,{positionType="absolute",translateY=pct(-50),width=px(6),height=px(6),borderRadius=px(3),backgroundColor=accent})
local horizon=row(sight)
for i=1,2 do ui.node(horizon,{width=px(18),height=px(2),backgroundColor=paper}) end
horizon.width=pct(100)
local bank=ui.node(horizon,{positionType="absolute",left=px(18),width=px(76),height=px(2)})
local function callout(bottom,bg,color)
    return ui.text(root,{positionType="absolute",left=pct(50),translateX=pct(-50),bottom=px(bottom),
        padding=px(10),color=color,backgroundColor=bg,fontSize=15,maxWidth=pct(90)})
end
local prompt=callout(54,accent,ink)
local message=callout(218,ink,accent)
local function duration(value) return value and value.." s" or "—" end
hook.Add("Present","Trial.instruments",function()
    local h,r=view.hud,view.data or {}
    local fly=h.altitude>=0
    local compact=view.height<440
    for i,p in ipairs({race,dash}) do
        p.width=compact and pct(44) or px(380)
        p.left=compact and pct(i==1 and 25 or 75) or pct(50)
        p.translateX=pct(-50)
    end
    local touch=view.touch
    race.top,race.maxWidth=px(16),pct(95)
    dash.bottom,dash.maxWidth=px(20),pct(95)
    rule.visible,telemetry.visible,dial.width=true,true,pct(36)
    for i,p in ipairs({prompt,message}) do
        p.left,p.maxWidth,p.bottom=pct(50),pct(90),px(i==1 and 54 or 218)
    end
    if touch then
        -- Sit between the thumb controls, or on top of them when the screen is too narrow.
        local gap=view.width-touch.bottomLeft.width-touch.bottomRight.width
        local between=gap>=150
        local floor=between and 8 or touch.bottomRight.height+8
        local middle=between and px(touch.bottomLeft.width+gap/2) or pct(50)
        local room=view.width-2*(touch.topLeft.width+8)
        local beside=room>=280
        race.left,race.width=pct(50),px(380)
        race.top,race.maxWidth=px(beside and 8 or touch.topLeft.height+8),beside and px(room) or pct(95)
        -- Without room between the thumbs, stay above the vehicle in the middle of the screen.
        dash.left,dash.width,dash.bottom=middle,px(380),px(between and floor or view.height/2+12)
        local full=not between or gap>=280
        rule.visible,telemetry.visible,dial.width=full,full,pct(full and 36 or 100)
        dash.maxWidth=between and px(gap-16) or pct(95)
        for i,p in ipairs({prompt,message}) do
            p.left,p.bottom=middle,px(floor+(i==1 and 8 or 130))
            p.maxWidth=between and px(gap-16) or pct(90)
        end
    end
    race.visible=r.driving~=nil and (not r.driving or r.elapsed~=nil)
    if race.visible then
        elapsed.fontSize=compact and 16 or 24
        elapsed.text=r.driving and duration(r.elapsed) or "Drive a GT or fly a helicopter"
        best.visible,route.visible,record.visible=r.driving,r.driving,r.driving
        if r.driving then
            best.text="Best   "..duration(r.best)
            gate.text="Next gate   /   "..r.gate
            lap.text="Lap "..(r.laps+1)
            record.text="Track record   "..duration(r.record)
        end
    end
    dash.visible=fly or h.driving==true
    local kmh=math.round(h.speed*3.6)
    speed.text,throttle.value=tostring(kmh),kmh
    telemetry.text=fly and "ALT   "..math.floor(h.altitude).." m\nV/S   "..math.floor(h.climb).." m/s"
        or touch and "Stick   Drive\nUse   Exit" or "WASD   Drive\nSpace   Brake\nF   Exit"
    aim.visible=fly or (not h.driving and h.aiming==true)
    horizon.visible=fly
    bank.top=px(h.tiltZ*34)
    bank.rotate=math.atan(h.tiltX)+(h.inverted and math.pi or 0)
    bank.backgroundColor=h.inverted and "#ff8460" or teal
    flight.visible=fly and (not touch or h.action.blocked==true)
    input.touch("Space",h.driving and "Brake" or nil)
    input.touch("Shift",fly and "Up" or nil)
    input.touch("Z",fly and "Down" or nil)
    input.touch("Q",fly and "Left" or nil)
    input.touch("E",fly and "Right" or nil)
    if flight.visible then
        flight.text=h.action.blocked and "Move clear to land" or h.action.landed and "Shift   Take off     F   Exit"
            or "WASD   Tilt    Q / E   Yaw    Shift / Z   Climb / Descend    Mouse   Look"
    end
    prompt.visible=not dash.visible and h.interaction~=nil and h.interaction~=""
    if prompt.visible then prompt.text=(touch and "[Use]   " or "[F]   ")..h.interaction end
    message.text=h.notice or h.reward or h.updated or ""
    message.visible=message.text~=""
end)
ui.overlay({ink=ink,accent=accent,paper=paper})
