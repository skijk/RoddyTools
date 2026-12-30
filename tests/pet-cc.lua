-- Run from the repository root with Lua 5.1.
local function noop() end
local combat, enabled, refuseUnit = false, nil, false
local api = {On=noop, Attach=noop, GetSetting=function(_, key)
    if key=="petCrowdControl" then return enabled end
end}
DaylightUI = {API=api, RegisterPlugin=noop, RegisterModule=noop}
SlashCmdList = {}
function InCombatLockdown() return combat end

local holder = {GetFrameLevel=function() return 20 end}
local container = {EnableMouse=noop, SetFrameLevel=noop, SetSize=noop, SetPoint=noop,
    SetFlowLayoutAnchorPoint=noop}
function container:SetUnit(unit)
    if refuseUnit then error("Unit change refused") end
    self.unit=unit
end
function container:Hide() self.shown=false end
function container:Show() self.shown=true end
function container:AddAuraGroup(id, filter, options)
    assert(id=="cc" and filter=="HARMFUL|CROWD_CONTROL" and options.maxFrameCount==1)
    assert(not self.group)
    self.group=options
end
function CreateFrame(kind, _, parent, template)
    assert(kind=="AuraContainer" and parent==holder and template=="CustomAuraContainerTemplate")
    assert(not combat)
    return container
end

local ns = {}
local file = assert(io.open("RoddyTools.lua"))
local source = file:read("*a")
file:close()
assert(loadstring(source.."\nns.updatePetCC=updatePetCC"))("RoddyTools",ns)
local tile = {pet=true,unit="pet",holder=holder}
combat=true
ns.updatePetCC(tile)
assert(not tile.petCC)
combat=false
ns.updatePetCC(tile)
assert(container.shown and container.unit=="pet" and container.group)
combat=true
tile.unit="partypet1"
refuseUnit=true
ns.updatePetCC(tile)
assert(not container.shown)
refuseUnit=false
ns.updatePetCC(tile)
assert(container.shown and container.unit=="partypet1")
tile.unit="raidpet1"
ns.updatePetCC(tile)
assert(container.shown and container.unit=="raidpet1")
enabled=false
ns.updatePetCC(tile)
assert(not container.shown)
enabled=true
tile.preview=true
ns.updatePetCC(tile)
assert(not container.shown)
tile.preview=false
tile.unit=nil
ns.updatePetCC(tile)
assert(not container.shown)
tile.pet=false
tile.unit="raid1"
ns.updatePetCC(tile)
assert(not container.shown)
print("Pet crowd control tests OK")
