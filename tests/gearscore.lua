-- Run from the repository root with Lua 5.1.
local function noop() end
local now, combat = 0, false
local events, driver, hook, request = {}, nil, nil, nil
local guids = {player="self",raid1="self",raid2="other",raid3="out-of-range",target="other"}
local canInspect = true
local ownExtra, otherExtra = false, false
function GetTime() return now end
function InCombatLockdown() return combat end
function UnitGUID(unit) return guids[unit] end
function CanInspect(unit) return canInspect and unit ~= "raid3" end
function IsInRaid() return true end
function GetNumGroupMembers() return 3 end
function GetRaidRosterInfo(index) return nil, nil, index end
function CheckInteractDistance() return false end
function UnitClass() return "Priest", "PRIEST" end
function GetInventoryItemLink(unit, slot)
    if slot == 1 and (unit == "player" or request == unit and now >= 1) then return "helm" end
    if slot == 5 and (unit == "player" and ownExtra or unit ~= "player" and request == unit and otherExtra) then
        return "chest"
    end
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
local average, averageLabel, averageEvents
UIParent = {GetEffectiveScale=function() return 1 end, GetCenter=function() return 400,400 end}
function CreateFrame(_, _, parent)
    if parent == UIParent then
        averageEvents = {}
        averageLabel = {SetShadowColor=noop, SetShadowOffset=noop, SetTextColor=noop,
            ClearAllPoints=noop, SetPoint=noop, SetText=function(self, value) self.text=value end}
        average = {SetSize=noop, SetFrameStrata=noop, SetClampedToScreen=noop, SetMovable=noop,
            EnableMouse=noop, RegisterForDrag=noop, ClearAllPoints=noop, StartMoving=noop,
            StopMovingOrSizing=noop, SetUserPlaced=noop, GetCenter=function() return 450,300 end,
            CreateTexture=function() return {SetAllPoints=noop, SetColorTexture=noop, SetShown=noop, Hide=noop} end,
            CreateFontString=function() return averageLabel end,
            SetScript=function(_, event, fn) averageEvents[event]=fn end,
            SetPoint=function(self, ...) self.point={...} end,
            Show=function(self) self.shown=true end, Hide=function(self) self.shown=false end}
        return average
    end
    driver = {RegisterEvent=noop, SetScript=function(_, name, fn) events[name]=fn end,
        Show=function(self) self.shown=true end, Hide=function(self) self.shown=false end}
    return driver
end
local name = {IsShown=function() return true end}
local function holder()
    return {CreateFontString=function(self)
        local label = {SetTextColor=function(self, r, g, b) self.color={r, g, b} end,
            SetShadowColor=noop, SetShadowOffset=noop, ClearAllPoints=noop,
            SetPoint=function(_, _, relative) assert(relative==name) end,
            SetText=function(self, value) self.text=value end, Show=function(self) self.shown=true end,
            Hide=function(self) self.shown=false end}
        self.label = label
        return label
    end}
end
local function visible() return true end
local function tileFrame(x, y)
    return {IsVisible=visible, GetRect=function() return x,y,50,20 end,
        GetEffectiveScale=function() return 1 end}
end
local playerFrame, otherFrame = tileFrame(100,100), tileFrame(200,50)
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
local settings = {}
gear.start(tiles, function(message) status=message end, "RoddyTools", function(key) return settings[key] end)
gear.toggle()
assert(driver.shown and request == "target")
assert(playerTile.holder.label.text == "68")
assert(average.shown and averageLabel.text == "Avg GS 68 (1/3)")
assert(average.point[1] == "TOP" and average.point[4] == 175 and average.point[5] == 45)
events.OnEvent(driver, "INSPECT_READY", "other")
local function tick(at)
    now = at
    events.OnUpdate(driver, .25)
end
tick(.25)
assert(playerTile.holder.label.text == "68")
assert(playerTile.holder.label.color[1] == .72)
assert(not otherTile.holder.label)
tick(1)
assert(not otherTile.holder.label)
tick(1.25)
assert(otherTile.holder.label.text == "68" and otherTile.holder.label.shown)
assert(averageLabel.text == "Avg GS 68 (2/3)")
ownExtra=true
events.OnEvent(driver, "PLAYER_EQUIPMENT_CHANGED")
assert(playerTile.holder.label.text == "136")
assert(averageLabel.text == "Avg GS 102 (2/3)")
settings.gsAveragePosition = "right"
events.OnEvent(driver, "PLAYER_EQUIPMENT_CHANGED")
assert(average.point[1] == "LEFT" and average.point[4] == 155 and average.point[5] == 110)
settings.gsAveragePosition = "left"
events.OnEvent(driver, "PLAYER_EQUIPMENT_CHANGED")
assert(average.point[1] == "RIGHT" and average.point[4] == 95 and average.point[5] == 110)
settings.gsAveragePosition = "below"
ownExtra=false
events.OnEvent(driver, "PLAYER_EQUIPMENT_CHANGED")
assert(playerTile.holder.label.text == "68")
settings.gsGreenMin = 68
tick(2)
assert(otherTile.holder.label.color[1] == .35 and otherTile.holder.label.color[2] == 1)
settings.gsBlueMin = 68
tick(2.25)
assert(otherTile.holder.label.color[1] == .36 and otherTile.holder.label.color[2] == .7)
settings.gsPurpleMin = 68
tick(2.5)
assert(otherTile.holder.label.color[1] == .8 and otherTile.holder.label.color[2] == .52)
settings.gsOrangeMin = 68
tick(2.75)
assert(otherTile.holder.label.color[1] == 1 and otherTile.holder.label.color[2] == .64)
gear.status()
assert(status:find("scores 1, requests 1, replies 1", 1, true))
gear.clearFrame(otherFrame)
assert(not otherTile.holder.label.shown)
combat = true
events.OnEvent(driver, "PLAYER_REGEN_DISABLED")
tick(59)
assert(average.shown and not playerTile.holder.label.shown)
tick(60)
assert(not driver.shown and not playerTile.holder.label.shown)
assert(not average.shown)
combat = false
settings.gsAveragePosition = "floating"
gear.averageGroup.items[2].func()
assert(average.shown and averageLabel.text == "Average GearScore")
averageEvents.OnDragStart()
averageEvents.OnDragStop()
gear.averageGroup.items[2].func()
assert(not average.shown)

gear.toggle()
assert(average.point[1] == "CENTER" and average.point[4] == 50 and average.point[5] == -100)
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
local previousAverage, previousRequest = averageLabel.text, request
combat = true
events.OnEvent(driver, "PLAYER_REGEN_DISABLED")
assert(driver.shown and average.shown and not playerTile.holder.label.shown)
tick(74.25)
assert(averageLabel.text == previousAverage and request == previousRequest)
combat = false
tick(74.5)
assert(playerTile.holder.label.shown)
combat = true
events.OnEvent(driver, "PLAYER_REGEN_DISABLED")
gear.toggle()
assert(not driver.shown and not average.shown)

-- Tooltips can inspect and render players outside the raid with the overlay off.
combat = false
guids.mouseover = "tooltip-player"
tipUnit = "mouseover"
GameTooltip = {IsShown=function() return tipUnit~=nil end, GetUnit=function() return "Player", tipUnit end}
function UnitIsPlayer(unit) return unit~="npc" end
local tooltipValue, tooltipColor
local lines = {Line=function(label, value, color)
    assert(label=="GearScore")
    tooltipValue=value
    tooltipColor=color
end}
tooltipLine(lines, {unit="npc"})
assert(not driver.shown)
tooltipLine(lines, {unit="mouseover"})
assert(driver.shown and tooltipValue==nil)
tick(77)
assert(request=="mouseover")
events.OnEvent(driver, "INSPECT_READY", "tooltip-player")
now=77.125
events.OnEvent(driver, "UNIT_INVENTORY_CHANGED", "mouseover")
tick(77.375)
assert(not refreshed)
now=77.5
otherExtra=true
events.OnEvent(driver, "UNIT_INVENTORY_CHANGED", "mouseover")
tick(77.75)
assert(not refreshed)
tick(78)
assert(refreshed and not driver.shown)
tooltipLine(lines, {unit="mouseover"})
assert(tooltipValue=="136")
assert(tooltipColor[1]==1 and tooltipColor[2]==.64)
combat = true
tooltipValue=nil
tooltipLine(lines, {unit="mouseover"})
assert(tooltipValue=="136" and not driver.shown)
guids.mouseover = "uninspected"
tooltipValue=nil
tooltipLine(lines, {unit="mouseover"})
assert(tooltipValue==nil and not driver.shown)
print("Raid GearScore tests OK")
