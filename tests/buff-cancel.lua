local enabled, restricted, combat, aurasSecret = false, false, false, false
local paint, settingChanged, afterSetting
local player, pet, personal = {children = {}}, {children = {}}, {children = {}}
DaylightUIFrame_player = player
function player:GetChildren() return unpack(self.children) end
C_Timer = {After = function(_, callback) afterSetting = callback end}
InCombatLockdown = function() return combat end
C_Secrets = {ShouldAurasBeSecret = function() return aurasSecret end}
DaylightUI = {
    Restricted = function() return restricted end,
    API = {
        For = function()
            return {Paint = function(kind, callback)
                assert(kind == "aura")
                paint = callback
            end}
        end,
        On = function(event, callback)
            assert(event == "SettingChanged")
            settingChanged = callback
        end,
    },
}

local function newButton(owner, hover, kind, wrapped)
    local container = {dluiKind = kind or "selfbuff", GetParent = function() return owner end}
    owner.children[#owner.children + 1] = container
    local buttonParent = container
    if wrapped then
        buttonParent = {GetParent = function() return container end}
        function container:GetChildren() return buttonParent end
    end
    local button = {
        motion = hover,
        clicks = hover,
        GetParent = function() return buttonParent end,
        SetCancelAuraButtons = function(self, binding)
            assert(not combat and not aurasSecret)
            self.binding = binding
        end,
        SetMouseClickEnabled = function(self, clicks) self.clicks = clicks end,
        IsMouseMotionEnabled = function(self) return self.motion end,
    }
    function buttonParent:GetChildren() return button end
    return button
end

local ns = {}
assert(loadfile("BuffCancel.lua"))("RoddyTools", ns)
local B = ns.buffCancel
B.start(function(setting)
    assert(setting == "rightClickPlayerBuffs")
    return enabled
end)

local buff = newButton(player, false, "selfbuff", true)
local selfBuff = {frame = "selfbuff", helpful = true}
-- The native button can exist without any plugin paint callback.
assert(not buff.binding and not buff.clicks)

enabled, restricted, aurasSecret = true, true, true
B.refresh()
assert(not buff.binding)
B.status(function(line)
    assert(line:find("The game is restricting auras outside combat.", 1, true))
end)

-- A broader DaylightUI restriction can still be active when aura access returns.
aurasSecret = false
B.schedule()
afterSetting()
assert(buff.binding == "RightButtonUp" and buff.clicks and not buff.motion)

combat = true
B.status(function(line)
    assert(line:find("Combat lockdown.", 1, true))
end)
combat = false

local petBuff, personalBuff, debuff = newButton(pet, true), newButton(personal, true),
    newButton(player, true, "selfdebuff")
paint(petBuff, nil, selfBuff)
paint(personalBuff, nil, selfBuff)
paint(debuff, nil, {frame = "selfdebuff", helpful = false})
assert(not petBuff.binding and not personalBuff.binding and not debuff.binding)
local newBuff = newButton(player, true)
paint(newBuff, nil, selfBuff)
assert(newBuff.binding == "RightButtonUp")

-- A tooltip change can disable mouse clicks on an already configured icon.
newBuff.motion, newBuff.clicks = false, false
settingChanged("UnitFrames", "playerAuras.buffTips")
afterSetting()
assert(newBuff.clicks and not newBuff.motion)
assert(not petBuff.binding and not personalBuff.binding and not debuff.binding)
B.status(function(line)
    assert(line:find("Rows: 2. Configured buttons: 2. Errors: 0.", 1, true))
end)

enabled, aurasSecret = false, true
buff.motion = true
B.refresh()
assert(buff.binding == "RightButtonUp")
aurasSecret = false
B.schedule()
afterSetting()
assert(not buff.binding and buff.clicks)
assert(not newBuff.binding and not newBuff.clicks)

print("Player buff cancellation tests OK")
