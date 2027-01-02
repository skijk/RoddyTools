local key, ns = ...
local dui = DaylightUI
local api = dui and dui.API
local B = {}
ns.buffCancel = B

local armed = setmetatable({}, {__mode = "k"})
local read, queued
local rows, configured, failures = 0, 0, 0

local function lockReason()
    if InCombatLockdown() then return "Combat lockdown." end
    local checkAuras = C_Secrets and C_Secrets.ShouldAurasBeSecret
    if checkAuras then
        local ok, secret = pcall(checkAuras)
        if not ok or (issecretvalue and issecretvalue(secret)) or type(secret) ~= "boolean" then
            return "The game did not report whether aura buttons are available."
        end
        if secret then return "The game is restricting auras outside combat." end
        return
    end
    if dui.Restricted() then return "DaylightUI reports an active restriction outside combat." end
end

local function accessible(frame)
    return frame and not (issecretvalue and issecretvalue(frame))
        and not (frame.IsForbidden and frame:IsForbidden())
end

local function isPlayerRow(frame, owner)
    if not accessible(frame) or not frame.GetParent or frame:GetParent() ~= owner then return false end
    return frame.dluiKind == "selfbuff"
        or (frame.GetName and frame:GetName() == "DaylightUIPlayerBuffs")
end

local function supported(button)
    return button.SetCancelAuraButtons and button.SetMouseClickEnabled and button.IsMouseMotionEnabled
end

local function apply(button)
    if not armed[button] then
        button:SetCancelAuraButtons("RightButtonUp")
        armed[button] = true
    end
    if not button.IsMouseClickEnabled or not button:IsMouseClickEnabled() then
        button:SetMouseClickEnabled(true)
    end
end

local function tryApply(button)
    if pcall(apply, button) then
        configured = configured + 1
    else
        failures = failures + 1
    end
end

local function scanRow(frame, depth)
    for _, child in ipairs({frame:GetChildren()}) do
        if accessible(child) then
            if supported(child) then
                tryApply(child)
            elseif depth > 0 and child.GetChildren then
                scanRow(child, depth - 1)
            end
        end
    end
end

local function repaint()
    rows, configured, failures = 0, 0, 0
    if not read("rightClickPlayerBuffs") then
        for button in pairs(armed) do
            local ok = pcall(function()
                button:SetCancelAuraButtons(nil)
                button:SetMouseClickEnabled(button:IsMouseMotionEnabled())
            end)
            if ok then armed[button] = nil else failures = failures + 1 end
        end
        return
    end

    local owner = _G.DaylightUIFrame_player
    if not accessible(owner) then return end
    for _, row in ipairs({owner:GetChildren()}) do
        if isPlayerRow(row, owner) then
            rows = rows + 1
            if not pcall(scanRow, row, 3) then failures = failures + 1 end
        end
    end
end

function B.refresh()
    if not read or (not read("rightClickPlayerBuffs") and not next(armed)) then return end
    if not lockReason() then repaint() end
end

function B.schedule()
    if not read or (not read("rightClickPlayerBuffs") and not next(armed)) or queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = false
        B.refresh()
    end)
end

local function playerBuff(button, _, info)
    if not info or info.frame ~= "selfbuff" or not info.helpful
        or not read("rightClickPlayerBuffs") or lockReason()
        or not accessible(button) or not supported(button) then return end
    local owner = _G.DaylightUIFrame_player
    if not owner then return end
    local parent = button:GetParent()
    for _ = 1, 4 do
        if not accessible(parent) or parent == owner then return end
        if isPlayerRow(parent, owner) then
            tryApply(button)
            return
        end
        parent = parent.GetParent and parent:GetParent()
    end
end

function B.start(get)
    if not (api and api.On and dui.Restricted and C_Timer and C_Timer.After) then return end
    read = get
    local plugin = api.For and api.For(key)
    if plugin and plugin.Paint then plugin.Paint("aura", playerBuff) end
    api.On("SettingChanged", function(scope, path)
        if scope == "UnitFrames" and path:match("^playerAuras%.") then B.schedule() end
    end, key)
    B.schedule()
end

function B.status(say)
    if not read then say("Player buff cancellation is unavailable."); return end
    local reason = lockReason()
    if reason then
        say("Player buff cancellation is waiting. " .. reason)
        return
    end
    repaint()
    say(("Player buff cancellation: %s. Rows: %d. Configured buttons: %d. Errors: %d."):format(
        read("rightClickPlayerBuffs") and "on" or "off", rows, configured, failures))
end
