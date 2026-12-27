local _,ns=...
local api=DaylightUI and DaylightUI.API
if not api then return end
local T={}
ns.travel=T
-- WoW Forever 16001. Timetable measurements from Azeroth Tripview (Cloverdev)
-- and Voyager: Forever (HachiDog), via Dock O'Clock 0.5.5, Paths.lua.
-- Cycle ms, vessel, then name, continent, north, west, arrival ms.
-- Boarding lasts 60s unless a departure phase is supplied.
local routes={
 {350822.35,"BOAT",{"Ratchet",1,-985,-3797,66858},{"Booty Bay",0,-14298,539,233731}},
 {329314.92,"BOAT",{"Menethil Harbor",0,-3905,-586,54307},{"Theramore",1,-4016,-4741,217990}},
 {486207.14,"BOAT",{"Menethil Harbor",0,-3710,-575,43526},{"Southshore",0,-1103,-555,245665},{"Auberdine",1,6406,823,390266}},
 {317044.2,"BOAT",{"Feathermoon Stronghold",1,-4197,3287,287040,30000},{"The Forgotten Coast",1,-4348,2444,90108}},
 {271036.3,"BOAT",{"Steamwheedle Port",1,-6940,-4883,37910},{"Powderfuse Port",0,-8171,-5745,174382}},
 {303466.2,"ZEPPELIN",{"Grom'gol",0,-12441,215,38559},{"Orgrimmar",1,1354,-4643,203577}},
 {335297.2,"ZEPPELIN",{"Grom'gol",0,-12418,208,53877},{"Undercity",0,2055,242,233155}},
 {356287.2,"ZEPPELIN",{"Orgrimmar",1,1331,-4650,49775},{"Undercity",0,2064,289,240694}},
 {316102.83,"BOAT",{"Rut'theran Village",1,8534,1025,42033},{"Auberdine",1,6594,760,206286}},
 {246634.89,"BOAT",{"Auberdine",1,6548,942,34394},{"Stormwind Harbor",0,-8655,1344,161662}},
}
local function schedule(route,i,clock)
    local period,stop=route[1],route[i]
    local dest=route[i==#route and 3 or i+1]
    local departure=stop[6] or stop[5]+60000
    local dwell=(departure-stop[5])%period
    local age=(clock-stop[5])%period
    local boarding=age<dwell
    local remaining=(boarding and dwell or period)-age
    return {stop=stop,from=stop[1],to=dest[1],kind=route[2],boarding=boarding,
        seconds=remaining/1000,progress=1-remaining/(boarding and dwell or period-dwell),
        journey=(dest[5]-departure)%period/1000}
end

local holder,get,preview,ride,failed
local panels,seen={},{}
-- One owner and one anchor for preview, live display and reload.
-- Save the same offsets used to draw the frame, never read screen edges back.
local dragging,mouseX,mouseY,startX,startY
local offsetX,offsetY=0,-60
-- Keep drag coordinates in UIParent units. Scale only the visible cards.
local cardScale
local function applyScale()
    local percent=tonumber(get("travelScale")) or 100
    local scale=math.max(50,math.min(150,percent))/100
    if scale==cardScale then return end
    cardScale=scale
    holder:SetSize(328*scale,88*scale)
    for _,card in ipairs(panels) do card:SetScale(scale) end
end
local function place()
    holder:ClearAllPoints()
    holder:SetPoint("TOP",UIParent,"TOP",offsetX,offsetY)
end
local function move()
    local x,y=GetCursorPosition()
    local scale=UIParent:GetEffectiveScale()
    local limit=math.max(0,(UIParent:GetWidth()-328*cardScale)/2)
    offsetX=math.max(-limit,math.min(limit,startX+(x-mouseX)/scale))
    offsetY=math.min(0,math.max(88*cardScale-UIParent:GetHeight(),startY+(y-mouseY)/scale))
    place()
end
local function finishDrag()
    if not dragging then return end
    move()
    dragging.ignoreClick=true
    dragging=nil
    RoddyTransportPosition={anchor="TOP",x=offsetX,y=offsetY}
end
function T.reset()
    if not holder or InCombatLockdown() then return end
    finishDrag()
    RoddyTransportPosition=nil
    offsetX,offsetY=0,-60
    place()
end
local function panel(index)
    local f=CreateFrame("Button",nil,holder)
    f:SetScale(cardScale)
    f:SetSize(328,88)
    f:SetPoint("TOP",holder,"TOP",0,-94*(index-1))
    local function rect(layer,x,y,w,h,r,g,b,a)
        local t=f:CreateTexture(nil,layer)
        t:SetPoint("TOPLEFT",x,y); t:SetSize(w,h)
        t:SetColorTexture(r,g,b,a)
        return t
    end
    rect("BACKGROUND",0,0,328,88,.03,.025,.02,.89)
    rect("BORDER",2,-2,324,84,.18,.17,.17,.86)
    rect("ARTWORK",16,-55,296,3,.08,.07,.07,.8)
    f.fill=rect("OVERLAY",16,-55,1,3,1,.48,.2,1)
    local function dot(x,size)
        local t=f:CreateTexture(nil,"OVERLAY")
        t:SetTexture("Interface\\AddOns\\RoddyTools\\Dot.tga")
        t:SetSize(size,size); t:SetPoint("CENTER",f,"TOPLEFT",x,-56.5)
        return t
    end
    f.first=dot(16,6)
    dot(312,9):SetVertexColor(.75,.7,.62)
    f.glow=dot(16,26); f.glow:SetTexture("Interface\\AddOns\\DaylightUI\\Media\\char-glow.png")
    f.glow:SetBlendMode("ADD")
    f.spark=dot(16,7)
    local function text(size,x,y,align,w)
        local t=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
        t:SetFont(api.Font(),size,"OUTLINE")
        t:SetPoint("TOP"..align,f,"TOP"..align,x,y)
        t:SetWidth(w); t:SetJustifyH(align=="" and "CENTER" or align)
        t:SetWordWrap(false); t:SetTextColor(1,1,1)
        return t
    end
    f.status=text(12,0,-8,"",308)
    f.dest=text(21,0,-21,"",316)
    f.origin=text(12,15,-65,"LEFT",220)
    f.origin:SetTextColor(.85,.82,.76)
    f.time=text(15,-15,-63,"RIGHT",78)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnMouseDown",function(self) self.ignoreClick=nil end)
    f:SetScript("OnDragStart",function(self)
        if not preview or dragging or InCombatLockdown() then return end
        mouseX,mouseY=GetCursorPosition()
        startX,startY=offsetX,offsetY
        dragging=self
    end)
    f:SetScript("OnDragStop",finishDrag)
    f:SetScript("OnHide",function(self) if dragging==self then finishDrag() end end)
    f:SetScript("OnClick",function(self)
        if self.ignoreClick==true then return end
        if preview then T.demo()
        elseif ride then ride=nil
        elseif self.trip and self.trip.boarding then
            local t=self.trip
            ride={trip=t,departure=GetTime()+t.seconds}
        end
    end)
    panels[index]=f
    return f
end
local function draw(index,t)
    local f=panels[index] or panel(index)
    local r,g,b=api.Accent()
    if t.boarding then r,g,b=.4,1,.55 end
    local label=t.riding and (t.kind=="BOAT" and "SAILING TO" or "FLYING TO")
        or t.boarding and "BOARDING" or t.kind.." TO"
    f.status:SetText((preview and "TEST  ·  " or "")..label)
    f.dest:SetText(t.to)
    f.origin:SetText(t.boarding and (ride and "Departs in" or "Departs in  ·  Click if aboard") or t.from)
    local s=math.ceil(t.seconds)
    f.time:SetText(string.format("~%d:%02d",math.floor(s/60),s%60))
    f.status:SetTextColor(r,g,b); f.time:SetTextColor(r,g,b)
    f.first:SetVertexColor(r,g,b); f.glow:SetVertexColor(r,g,b)
    f.fill:SetColorTexture(r,g,b,1)
    local width=math.max(.1,296*t.progress)
    f.fill:SetWidth(width)
    f.spark:SetPoint("CENTER",f,"TOPLEFT",16+width,-56.5)
    f.glow:SetPoint("CENTER",f,"TOPLEFT",16+width,-56.5)
    f.trip=t
    f:EnableMouse(preview~=nil or ride~=nil or t.boarding)
    f:Show()
end
local function clear(n)
    for i=n+1,#panels do panels[i]:Hide() end
end
local function readable(v)
    return not (issecretvalue and issecretvalue(v)) and type(v)=="number"
end
local function update()
    applyScale()
    local now=GetTime()
    if preview and now-preview<30 then
        local elapsed=now-preview
        local step=math.floor(elapsed/10)
        local part=elapsed%10
        draw(1,{kind=step==2 and "ZEPPELIN" or "BOAT",from=step==2 and "Orgrimmar" or "Menethil Harbor",
            to=step==2 and "Undercity" or "Theramore",boarding=step==1,riding=step==2,
            seconds=10-part,progress=part/10})
        clear(1);return
    end
    preview=nil
    if not get("transport") or UnitOnTaxi("player") then
        ride=nil;seen={};clear(0);return
    end
    if ride then
        local t=ride.trip
        local elapsed=now-ride.departure
        if elapsed<t.journey then
            t.riding=elapsed>=0;t.boarding=not t.riding
            t.seconds=t.riding and t.journey-elapsed or -elapsed
            t.progress=t.riding and elapsed/t.journey or 1+elapsed/60
            draw(1,t);clear(1);return
        end
        ride=nil
    end
    local x,y,_,map=UnitPosition("player")
    if not (readable(x) and readable(y) and readable(map)) then clear(0);seen={};return end
    local radius=math.min(200,math.max(40,tonumber(get("travelRange")) or 100))
    local clock=(GetServerTime()*1000)%4294967296
    local n,ring=0,false
    for _,route in ipairs(routes) do
        for i=3,#route do
            local stop=route[i]
            local limit=radius+(seen[stop]~=nil and 10 or 0)
            if map==stop[2] and (x-stop[3])^2+(y-stop[4])^2<=limit^2 then
                local t=schedule(route,i,clock)
                if seen[stop]==false and t.boarding then ring=true end
                seen[stop]=t.boarding
                n=n+1;draw(n,t)
            else seen[stop]=nil end
        end
    end
    clear(n)
    if ring and get("travelSound") then PlaySound(8959) end
end
local function tick()
    if failed or dragging then return end
    local ok,err=pcall(update)
    if not ok then
        failed=true;clear(0)
        print("Roddy Tools - Transport paused",err)
    end
end
local function init(key,reader)
    get=reader
    holder=CreateFrame("Frame",nil,UIParent)
    applyScale()
    holder:SetClampedToScreen(true)
    local pos=RoddyTransportPosition
    -- Earlier builds mixed DUI and character offsets. Start those at top center.
    if type(pos)=="table" and pos.anchor=="TOP" and readable(pos.x) and readable(pos.y) then
        offsetX,offsetY=pos.x,pos.y
    end
    place()
    local elapsed=0
    holder:SetScript("OnUpdate",function(_,dt)
        if dragging then move();return end
        elapsed=elapsed+dt
        if elapsed<.5 then return end
        elapsed=0;tick()
    end)
end
function T.start(key,reader)
    if not UIParent or not UnitPosition then return end
    local ok,err=pcall(init,key,reader)
    if not ok then print("Roddy Tools - Transport unavailable",err) end
end
function T.demo()
    if not holder then return end
    finishDrag()
    failed=false
    if preview then preview=nil else preview=GetTime();seen={} end
    tick()
end
T.page={id="transport",label="Transport Timer",desc="Drag the preview to move the timers. Click Boarding to follow a trip. Click again to stop.",groups={
    {label="Boats and zeppelins",items={
        {type="toggle",key="transport",label="Show nearby departures",desc="Show each nearby route. Times marked ~ use the server clock and may differ by layer."},
        {type="slider",key="travelScale",label="Scale (%)",min=50,max=150,step=1,desc="Resize all transport timers around the top center. Use Toggle preview to see the size anywhere."},
        {type="slider",key="travelRange",label="Distance in yards",min=40,max=200,step=10,desc="Show the timer within this distance of a dock or tower."},
        {type="toggle",key="travelSound",label="Boarding sound",desc="Play a sound when a visible countdown reaches estimated boarding time."},
        {type="button",label="Reset position",desc="Move the transport timers back to the top center outside combat.",func=T.reset},
        {type="button",label="Toggle preview",desc="Preview arrival, boarding and travel for 30 seconds. Also available with /roddy transport.",func=T.demo},
    }},
}}
