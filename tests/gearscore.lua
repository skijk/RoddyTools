-- Run from the repository root with Lua 5.1.
local function noop() end
local now, combat = 0, false
local events, driver, hook, request = {}, nil, nil, nil
local guids = {player="self",raid1="self",raid2="other",target="other"}
local canInspect = true
function GetTime() return now end
function InCombatLockdown() return combat end
function UnitGUID(unit) return guids[unit] end
function CanInspect() return canInspect end
function CheckInteractDistance() return false end
function UnitClass() return "Priest", "PRIEST" end
function GetInventoryItemLink(unit, slot)
    if slot == 1 and (unit == "player" or request == unit and now >= 1) then return "helm" end
end
function GetInventoryItemID() end
C_Item = {GetItemInfo=function()
    return nil, nil, 4, 60, nil, nil, nil, nil, "INVTYPE_HEAD"
end}
function NotifyInspect(unit)
    request = unit
    hook(unit)
end
function hooksecurefunc(name, callback)
    assert(name == "NotifyInspect")
    hook = callback
end
function CreateFrame()
    driver = {RegisterEvent=noop, SetScript=function(_, name, fn) events[name]=fn end,
        Show=function(self) self.shown=true end, Hide=function(self) self.shown=false end}
    return driver
end
local name = {IsShown=function() return true end}
local function holder()
    return {CreateFontString=function(self)
        local label = {SetTextColor=noop, SetShadowColor=noop, SetShadowOffset=noop, ClearAllPoints=noop,
            SetPoint=function(_, _, relative) assert(relative==name) end,
            SetText=function(self, value) self.text=value end, Show=function(self) self.shown=true end,
            Hide=function(self) self.shown=false end}
        self.label = label
        return label
    end}
end
local function visible() return true end
local playerFrame, otherFrame = {IsVisible=visible}, {IsVisible=visible}
local playerTile = {kind="raid", unit="raid1", holder=holder()}
local otherTile = {kind="raid", unit="raid2", holder=holder()}
local tiles = {[playerFrame]=playerTile, [otherFrame]=otherTile}
local tooltipLine, refreshed, tipUnit
local tipParts = {Tooltip={PluginsShown=function(kind, tip)
    assert(kind=="unit" and tip==GameTooltip)
    refreshed=true
end}}
DaylightUI = {API={GetPart=function() return name end, For=function()
    return {AddTooltipLines=function(kind, callback)
        assert(kind=="unit")
        tooltipLine=callback
    end}
end}, GetModule=function(_, module)
    assert(module=="Tooltip")
    return {ns=tipParts}
end}
local ns = {}
assert(loadfile("GearScore.lua"))("RoddyTools", ns)
local gear = ns.gearScore
local status
gear.start(tiles, function(message) status=message end, "RoddyTools")
gear.toggle()
assert(driver.shown and request == "target")
events.OnEvent(driver, "INSPECT_READY", "other")
local function tick(at)
    now = at
    events.OnUpdate(driver, .25)
end
tick(.25)
assert(playerTile.holder.label.text == "68")
assert(not otherTile.holder.label)
tick(1)
tick(1.5)
tick(1.75)
assert(otherTile.holder.label.text == "68" and otherTile.holder.label.shown)
gear.status()
assert(status:find("scores 1, requests 1, replies 1", 1, true))
gear.clearFrame(otherFrame)
assert(not otherTile.holder.label.shown)
tick(60)
assert(not driver.shown and not playerTile.holder.label.shown)

gear.toggle()
tick(60.25)
assert(otherTile.holder.label.shown) -- Uses the recent score.
guids.raid2 = "new-player"
canInspect = false
tick(60.5)
assert(not otherTile.holder.label.shown) -- No score leaks to a new occupant.
NotifyInspect("target") -- The target still points at the previous player.
events.OnEvent(driver, "INSPECT_READY", "new-player")
tick(62)
tick(63)
assert(not otherTile.holder.label.shown)

-- Use a matching manual or addon inspection instead of asking the server again.
InspectFrame = {IsShown=function() return true end}
NotifyInspect("raid2")
events.OnEvent(driver, "INSPECT_READY", "new-player")
tick(64)
tick(64.5)
tick(64.75)
assert(otherTile.holder.label.shown)

-- A dropped reply is retried once, with time between requests.
InspectFrame = nil
canInspect = true
guids.raid2 = "another-player"
tick(66)
assert(request == "raid2")
tick(70)
tick(74)
gear.status()
assert(status:find("requests 2, replies 1", 1, true))
gear.toggle()
assert(not driver.shown)
gear.toggle()
combat = true
events.OnEvent(driver, "PLAYER_REGEN_DISABLED")
assert(not playerTile.holder.label.shown)
gear.toggle()
assert(not driver.shown)

-- Tooltips can inspect and render players outside the raid with the overlay off.
combat = false
guids.mouseover = "tooltip-player"
tipUnit = "mouseover"
GameTooltip = {IsShown=function() return tipUnit~=nil end, GetUnit=function() return "Player", tipUnit end}
function UnitIsPlayer(unit) return unit~="npc" end
local tooltipValue
local lines = {Line=function(label, value)
    assert(label=="GearScore")
    tooltipValue=value
end}
tooltipLine(lines, {unit="npc"})
assert(not driver.shown)
tooltipLine(lines, {unit="mouseover"})
assert(driver.shown and tooltipValue==nil)
tick(77)
assert(request=="mouseover")
events.OnEvent(driver, "INSPECT_READY", "tooltip-player")
tick(78)
tick(78.5)
assert(refreshed and not driver.shown)
tooltipLine(lines, {unit="mouseover"})
assert(tooltipValue=="68")
combat = true
tooltipValue=nil
tooltipLine(lines, {unit="mouseover"})
assert(tooltipValue=="68" and not driver.shown)
guids.mouseover = "uninspected"
tooltipValue=nil
tooltipLine(lines, {unit="mouseover"})
assert(tooltipValue==nil and not driver.shown)
print("Raid GearScore tests OK")
