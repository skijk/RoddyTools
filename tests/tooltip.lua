-- Run from the repository root with Lua 5.1.
local function noop() end
local combat,paint=false,nil
function InCombatLockdown() return combat end
SlashCmdList={}
local api={On=noop,Attach=noop,Off=noop,GetSetting=function(_,k)
    if k=="debuffGap" then return "invalid" end
end}
api.For=function() return {Paint=function(_,fn) paint=fn;return {} end} end
DaylightUI={API=api,RegisterPlugin=noop,RegisterModule=noop}
function CreateFrame() return {RegisterEvent=noop,SetScript=noop} end
local ns={}
assert(loadfile("Restock.lua"))("RoddyTools",ns)
local file=assert(io.open("RoddyTools.lua"))
local source=file:read("*a")
file:close()
assert(loadstring(source.."\nns.setup=setTips;ns.tiles=tiles"))("RoddyTools",ns)
local parent={}
local tip={points={"BOTTOM",parent,"TOP",0,5}}
GameTooltip=tip
function tip:HookScript(k,f) self[k]=f end
function tip:IsShown() return true end
function tip:GetOwner() return self.owner end
function tip:GetNumPoints() return 1 end
function tip:GetPoint() return unpack(self.points) end
function tip:ClearAllPoints() self.points={} end
local attempts=0
function tip:SetPoint(p,...)
    if p=="TOPRIGHT" then
        attempts=attempts+1
        if attempts==1 then error("blocked") end
    end
    self.points={p,...}
end
local writes=0
local btn={SetTooltipAnchorPoint=function(_,anchor,...)
    if select("#",...)>0 then error("unsupported offsets") end
    assert(anchor=="ANCHOR_BOTTOMLEFT")
    writes=writes+1
end}
local forbidden={IsForbidden=function() return true end,SetTooltipAnchorPoint=function() writes=writes+100 end}
local group={dluiKind="gdebuff",GetChildren=function() return forbidden,btn end}
ns.tiles[{GetChildren=function() return group end}]={}
ns.tiles[{GetChildren=function() error("unavailable") end}]={}
ns.setup()
assert(writes==1)
tip.owner=btn
tip:OnShow()
for i=1,10000 do tip:OnUpdate(.1) end
assert(attempts==1 and tip.points[1]=="BOTTOM" and tip.points[5]==5)
tip:OnShow()
assert(attempts==2 and tip.points[5]==-36)
combat=true
paint(btn,nil,{tile=true,frame="gdebuff"})
assert(writes==1)
function tip:IsProtected() return true end
tip.points={"BOTTOM",parent,"TOP",0,5}
tip:OnShow()
assert(attempts==2)
combat=false
tip.owner=nil
tip:OnUpdate(.1)
assert(attempts==2)
tip.owner=btn
tip:OnUpdate(.1)
assert(attempts==3)
api.For=function() error("plugin unavailable") end
ns.setup()
assert(writes==2)
print("Tooltip fault tests OK")
