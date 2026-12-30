-- Run from the repository root with Lua 5.1.
local function noop() end
local enabled, exists = true, true
local secretDead, secretAlive = {}, {}
local flag = secretDead
local api = {On=noop, Attach=noop, FrameState=noop, GetSetting=function(_, key)
    if key=="raidDeadLabel" then return enabled end
end}
DaylightUI = {API=api, RegisterPlugin=noop, RegisterModule=noop}
SlashCmdList = {}
function InCombatLockdown() return true end
function UnitExists() return exists end
function UnitIsDeadOrGhost() return flag end
function issecretvalue(value)
    return rawequal(value,secretDead) or rawequal(value,secretAlive)
end
local region = {SetAllPoints=noop, SetColorTexture=noop, SetPoint=noop,
    SetText=noop, SetTextColor=noop}
local holder = {GetFrameLevel=function() return 20 end}
function CreateFrame(_, _, parent)
    assert(parent==holder)
    return {SetFrameLevel=noop, SetPoint=noop, SetSize=noop,
        SetIgnoreParentAlpha=function(self,value) self.ignoreParentAlpha=value end,
        CreateTexture=function() return region end, CreateFontString=function() return region end,
        Show=function(self) self.shown=true end, Hide=function(self) self.shown=false end,
        SetShown=function(self,value) self.shown=value end,
        SetAlpha=function(self,value) self.alpha=value end,
        SetAlphaFromBoolean=function(self,value,on,off)
            assert(issecretvalue(value))
            self.alpha=rawequal(value,secretDead) and on or off
        end}
end

local ns = {}
local file = assert(io.open("RoddyTools.lua"))
local source = file:read("*a")
file:close()
assert(loadstring(source.."\nns.updateDeathLabel=updateDeathLabel"))("RoddyTools",ns)
local frame, tile = {}, {kind="raid", unit="raid1", holder=holder}
local function update() ns.updateDeathLabel(frame,tile) end
update()
local badge = assert(tile.deadLabel)
assert(badge.shown and badge.alpha==1 and badge.ignoreParentAlpha)
flag=secretAlive
update()
assert(badge.alpha==0)
flag=true
update()
assert(badge.shown and badge.alpha==1)
flag=false
update()
assert(not badge.shown)
UnitIsDeadOrGhost=nil
api.FrameState=function() return "ghost" end
update()
assert(badge.shown)
exists=false
update()
assert(not badge.shown)
exists=true
tile.preview=true
update()
assert(not badge.shown)
tile.preview=false
enabled=false
update()
assert(not badge.shown)
print("Raid death label tests OK")
