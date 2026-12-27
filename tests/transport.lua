-- Lua 5.1, from repo root
local ns,buttons={},{}
local now,x,y,map,server=0,1331,-4650,1,100
local driver,sounds
local function noop() end
local function widget()
    return setmetatable({
        SetPoint=function(self,...) self.anchor={...} end,
        SetScale=function(self,s) self.scale=s end,
        SetSize=function(self,w,h) self.width=w;self.height=h end,
        EnableMouse=function(self,on) self.mouse=on end,
        GetEffectiveScale=dummyScale,SetText=function(self,x) self.value=x end,
        Show=function(self) self.visible=true end,
        Hide=function(self) self.visible=false end,
        SetScript=function(self,k,f) self[k]=f end,
        CreateTexture=widget,CreateFontString=widget,
    },{__index=function() return noop end})
end
UIParent={GetWidth=function() return 1600 end,GetEffectiveScale=function() return .8 end}
function dummyScale() return .8 end
function CreateFrame(kind)
    local f=widget()
    if kind=="Button" then table.insert(buttons,f) else driver=f end
    return f
end
DaylightUI={API={For=function() return {RegisterMover=noop} end,Font=noop,Accent=function()return 1,.5,0 end}}
function GetServerTime() return server end
function GetTime() return now end
function UnitOnTaxi() return false end
function UnitPosition() return x,y,0,map end
function PlaySound() sounds=(sounds or 0)+1 end
local settings={transport=true,travelRange=100,travelSound=true}
assert(loadfile("Transport.lua"))("RoddyTools",ns)
ns.travel.start("RoddyTools",function(k) return settings[k] end)
local function tick() driver:OnUpdate(.5) end
tick()
local a,b=buttons[1],buttons[2]
assert(a.scale==1 and b.scale==1)
for _,size in ipairs({50,83,150,100}) do
    settings.travelScale=size
    tick()
    assert(a.scale==size/100 and b.scale==size/100)
    assert(driver.width==328*(size/100) and driver.anchor[5]==-60)
end
assert(a.visible and b.visible and b.dest.value=="Undercity")
x=nil;tick();assert(not a.visible and not b.visible)
x,y,map,server=-3905,-586,0,54
tick();assert(a.visible and a.dest.value=="Theramore" and not b.visible)
server=55;tick();tick();assert(a.trip.boarding and sounds==1)
a:OnClick()
now=61;x=0;tick();assert(a.visible and a.trip.riding)
now=200;tick();assert(not a.visible)
ns.travel.demo();assert(a.visible)
now=211;tick();assert(a.trip.boarding)
now=221;tick();assert(a.trip.riding)
now=231;tick();assert(not a.visible)
x,y,map,server=-4197,3287,1,10
tick();assert(a.trip.boarding and a.trip.seconds==20)
settings.transport=false;tick();assert(not a.visible)
print("Transport OK")
local combat=false
function InCombatLockdown() return combat end
function UIParent:GetHeight() return 900 end
local mx,my=640,500
function GetCursorPosition() return mx,my end
assert(driver.anchor[4]==0 and driver.anchor[5]==-60)
ns.travel.demo()
combat=true;a:OnDragStart();a:OnDragStop()
assert(not RoddyTransportPosition)
combat=false
a:OnDragStart()
mx,my=720,460
tick()
assert(driver.anchor[4]==100 and driver.anchor[5]==-110)
a:OnDragStop();a:OnClick()
assert(RoddyTransportPosition.x==100 and RoddyTransportPosition.y==-110)
ns.travel.demo()
settings.transport=true
x,y,map,server=1331,-4650,1,100
tick();assert(b.visible and b.mouse and not a.mouse)
b:OnDragStart();mx=500;b:OnDragStop()
assert(RoddyTransportPosition.x==100)
b:OnMouseDown();b:OnClick();tick();assert(not b.visible)
b:OnDragStop()
settings.travelScale=83
for i=1,10 do
    local fresh={}
    assert(loadfile("Transport.lua"))("RoddyTools",fresh)
    fresh.travel.start("RoddyTools",function(k) return settings[k] end)
    assert(driver.anchor[1]=="TOP" and driver.anchor[2]==UIParent and driver.anchor[3]=="TOP")
    assert(driver.anchor[4]==100 and driver.anchor[5]==-110)
    fresh.travel.reset()
    assert(driver.anchor[4]==0 and driver.anchor[5]==-60)
    fresh.travel.demo()
    local panel=buttons[#buttons]
    assert(panel.scale==.83)
    panel:OnDragStart()
    mx,my=mx+80,my-40
    tick();panel:OnDragStop()
end
print("Drag and reload OK")
