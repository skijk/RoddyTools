local _, ns = ...
local api = DaylightUI and DaylightUI.API
local R = {}
ns.targetRange = R

-- WoW Forever item brackets also used by DaylightUI's Swing Timer.
-- These checks never use the items or require them in your bags.
local brackets = {
    {10, {17626, 10699, 17689}},
    {15, {4559}},
    {20, {10645, 1191, 4388}},
    {25, {13289}},
    {30, {7734, 17202, 835, 2091}},
    {35, {18904, 1399, 1402}},
}

local function plain(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

local function read(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok then return plain(a), plain(b) end
end

local function yes(value)
    return value == true or value == 1
end

local function measure()
    local squared, checked = read(UnitDistanceSquared, "target")
    if yes(checked) and type(squared) == "number" and squared >= 0 and squared < math.huge then
        return math.sqrt(squared)
    end
    if not yes(read(UnitCanAttack, "player", "target")) then return end

    local lower
    for _, bracket in ipairs(brackets) do
        local unreachable = false
        for _, item in ipairs(bracket[2]) do
            local result = read(C_Item and C_Item.IsItemInRange, item, "target")
            if yes(result) then return nil, lower, bracket[1] end
            if result == false or result == 0 then unreachable = true end
        end
        if unreachable then lower = bracket[1] end
    end
    return nil, lower
end

local frame, text, moveBackground, get
local unlocked = false
local function paint()
    if not get("targetRangeEnabled") then frame:Hide(); return end
    local exists = yes(read(UnitExists, "target"))
    if not exists and not unlocked then frame:Hide(); return end
    frame:Show()
    local exact, lower, upper
    if exists then exact, lower, upper = measure() end
    local meters = get("targetRangeUnit") == "m"
    local factor, unit = meters and .9144 or 1, meters and "m" or "yd"
    local label
    if exact then
        label = math.floor(exact * factor + .5) .. " " .. unit
    elseif lower and upper then
        label = ("%d–%d %s"):format(math.floor(lower * factor), math.ceil(upper * factor), unit)
    elseif upper then
        label = ("≤ %d %s"):format(math.ceil(upper * factor), unit)
    elseif lower then
        label = ("> %d %s"):format(math.floor(lower * factor), unit)
    else
        label = exists and "—" or "Target Range"
    end
    if text:GetText() ~= label then text:SetText(label) end
end

local function place()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", RoddyTargetRangePosition.x or 0, RoddyTargetRangePosition.y or -110)
end

local function stopDrag()
    if not frame.dragging then return end
    frame.dragging = nil
    frame:StopMovingOrSizing()
    frame:SetUserPlaced(false)
    local x, y = frame:GetCenter()
    local parentX, parentY = UIParent:GetCenter()
    if x and y and parentX and parentY then
        RoddyTargetRangePosition.x, RoddyTargetRangePosition.y = x - parentX, y - parentY
    end
    place()
end

local function setUnlocked(on)
    unlocked = on
    if not on then stopDrag() end
    frame:EnableMouse(on)
    moveBackground:SetShown(on)
end

local function toggleMove()
    if not frame or not get("targetRangeEnabled") then return end
    setUnlocked(not unlocked)
    paint()
end

local function resetPosition()
    if not frame then return end
    stopDrag()
    RoddyTargetRangePosition.x, RoddyTargetRangePosition.y = nil, nil
    place()
end

function R.refresh()
    if not frame then return end
    if unlocked and not get("targetRangeEnabled") then setUnlocked(false) end
    local font
    if api and api.FontFile then font = api.FontFile(get("targetRangeFont"))
    elseif api and api.Font then font = api.Font() end
    local size = tonumber(get("targetRangeFontSize")) or 16
    if font then text:SetFont(font, size) end
    frame:SetSize(math.max(124, size * 9), math.max(26, size + 8))
    paint()
end

function R.start(reader)
    if frame or not UIParent then return end
    get = reader
    if type(RoddyTargetRangePosition) ~= "table" then RoddyTargetRangePosition = {} end
    frame = CreateFrame("Frame", nil, UIParent)
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:EnableMouse(false)
    frame:Hide()

    text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    text:SetPoint("CENTER")
    text:SetTextColor(1, 1, 1)
    text:SetShadowColor(0, 0, 0, 1)
    text:SetShadowOffset(1, -1)
    moveBackground = frame:CreateTexture(nil, "BACKGROUND")
    moveBackground:SetAllPoints()
    moveBackground:SetColorTexture(.05, .08, .11, .85)
    moveBackground:Hide()

    frame:SetScript("OnDragStart", function()
        if not unlocked then return end
        frame.dragging = true
        frame:StartMoving()
    end)
    frame:SetScript("OnDragStop", stopDrag)
    frame:SetScript("OnHide", stopDrag)
    local elapsed = 0
    frame:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < .2 then return end
        elapsed = 0
        paint()
    end)
    frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:SetScript("OnEvent", paint)
    place()
    R.refresh()
end

local items = {
    {type="toggle", key="targetRangeEnabled", label="Show target range",
        desc="Show the distance to your selected target as floating text. A dash means the game could not report a distance."},
    {type="dropdown", key="targetRangeUnit", label="Distance unit", values={yd="Yards",m="Meters"},
        order={"yd","m"}, desc="Choose yards or meters for distances and estimated ranges."},
    {type="slider", key="targetRangeFontSize", label="Font size", min=10, max=32, step=1,
        unit="px", desc="Change the size of the floating distance text."},
    {type="button", label="Toggle move mode", desc="Drag the distance text to move it. Click again to lock it.", func=toggleMove},
    {type="button", label="Reset position", desc="Move the distance text back below the screen center.", func=resetPosition},
}
local fontRow = api and api.FontRow and api.FontRow("targetRangeFont", "Target range font",
    "Follow the General font or pick a different font for the distance text.")
if fontRow then table.insert(items, 3, fontRow) end
R.page = {id="range", label="Target Range", groups={{label="Floating text", items=items}}}
