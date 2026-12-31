local key, ns = ...
local dui = DaylightUI
local api = dui and dui.API
local H = {}
ns.auctionHistory = H

local rows = setmetatable({}, {__mode="k"})
local hovered, panel, chart, itemLabel, priceLabel
local width, days = 320, 14
local started = false

local function number(value)
    if issecretvalue and issecretvalue(value) then return end
    if type(value) == "number" then return value end
end

local function makePanel()
    panel = CreateFrame("Frame", nil, UIParent)
    panel:SetSize(width, 170)
    panel:SetFrameStrata("TOOLTIP")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(false)
    panel:Hide()
    api.Skin(panel, {window=true})

    itemLabel = api.Text(panel, "head", "LEFT")
    itemLabel:SetPoint("TOPLEFT", 12, -9)
    itemLabel:SetPoint("TOPRIGHT", -12, -9)
    itemLabel:SetWordWrap(false)
    local caption = api.Text(panel, "small", "LEFT")
    caption:SetPoint("TOPLEFT", 12, -33)
    caption:SetText("Cheapest each day")
    local period = api.Text(panel, "small", "RIGHT")
    period:SetPoint("TOPRIGHT", -12, -33)
    period:SetText("Last 14 days")

    chart = dui.Widgets.DayBars(panel, 76)
    chart:SetPoint("TOPLEFT", 12, -52)
    chart:SetPoint("TOPRIGHT", -12, -52)
    local from = api.Text(panel, "tiny", "LEFT")
    from:SetPoint("TOPLEFT", chart, "BOTTOMLEFT", 0, -4)
    from:SetText("2 weeks ago")
    local to = api.Text(panel, "tiny", "RIGHT")
    to:SetPoint("TOPRIGHT", chart, "BOTTOMRIGHT", 0, -4)
    to:SetText("Today")
    priceLabel = api.Text(panel, "small", "CENTER")
    priceLabel:SetPoint("BOTTOM", 0, 7)
end

local function place(row)
    local scale = row:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left, right = number(row:GetLeft()), number(row:GetRight())
    panel:ClearAllPoints()
    if right and right * scale + width + 10 <= UIParent:GetWidth() then
        panel:SetPoint("TOPLEFT", row, "TOPRIGHT", 8, 0)
    elseif left and left * scale >= width + 10 then
        panel:SetPoint("TOPRIGHT", row, "TOPLEFT", -8, 0)
    else
        panel:SetPoint("BOTTOM", row, "TOP", 0, 6)
    end
end

local function show()
    if panel then panel:Hide() end
    local row = hovered
    local entry = row and rows[row]
    if not entry or not entry.priceKey or not row:IsVisible() or not IsAltKeyDown()
        or InCombatLockdown() then return end
    local tab, _, itemID = api.AuctionItem(row)
    if tab ~= "buy" or not number(itemID) then return end

    -- DaylightUI exposes the current price publicly. Its daily lows are read
    -- from the same internal store used by Sell, with no new auction search.
    local mod = dui:GetModule("AuctionHouse")
    local ah = mod and mod.ns
    if not (ah and ah.Ruleset and ah.Ruleset.Key and ah.Store and ah.Store.Lows
        and ah.Market and ah.Market.Day and ah.Game and ah.Game.Now) then return end
    local ruleset = ah.Ruleset.Key()
    if not ruleset then return end
    local lows = ah.Store.Lows(ruleset, entry.priceKey)
    local today = ah.Market.Day(ah.Game.Now())
    local byDay = {}
    for i = 1, lows and #lows or 0, 2 do byDay[lows[i]] = lows[i + 1] end
    local values, observed = {}, false
    for ago = days - 1, 0, -1 do
        local price = byDay[today - ago]
        if price then observed = true end
        values[#values + 1] = {net=price or 0, ago=ago}
    end

    if not panel then makePanel() end
    local name = ah.Items and ah.Items.KeyName and ah.Items.KeyName(entry.priceKey)
    itemLabel:SetText(name or ("Item %d"):format(itemID))
    local usual = ah.BuyPage and ah.BuyPage.Usual and ah.BuyPage.Usual(entry.priceKey)
    local money = dui.Widgets.Money
    priceLabel:SetText(usual and money and ("Usual price: %s"):format(money(usual))
        or (observed and "" or "No prices seen yet"))
    place(row)
    panel:Show()
    chart.Set(values)
    -- The temporary panel must never receive clicks intended for the Buy page.
    for _, column in ipairs(chart.cols or {}) do column:EnableMouse(false) end
end

local function clear(row)
    if hovered ~= row then return end
    hovered = nil
    if panel then panel:Hide() end
end

local function bind(kind, row, unit, preview)
    if kind ~= "auctionrow" then return end
    local entry = rows[row]
    if not entry then
        entry = {}
        rows[row] = entry
        row:HookScript("OnEnter", function(self)
            if rows[self].priceKey then hovered = self; show() end
        end)
        row:HookScript("OnLeave", clear)
        row:HookScript("OnHide", clear)
    end
    entry.priceKey = not preview and type(unit) == "string" and unit:match("^buy:(.+)$") or nil
    if hovered == row then show() end
end

function H.start()
    if started or not (api and api.AuctionItem and api.Skin and api.Text and dui.GetModule
        and dui.Widgets and dui.Widgets.DayBars and IsAltKeyDown and UIParent) then return end
    started = true
    api.On("FrameMade", bind, key)
    api.On("FrameUnitChanged", bind, key)
    api.On("FrameRemoved", function(kind, row)
        if kind ~= "auctionrow" then return end
        if rows[row] then rows[row].priceKey = nil end
        clear(row)
    end, key)
    if dui.On then dui.On("AuctionPricesChanged", function() if hovered then show() end end) end
    local driver = CreateFrame("Frame")
    driver:RegisterEvent("MODIFIER_STATE_CHANGED")
    driver:RegisterEvent("AUCTION_HOUSE_CLOSED")
    driver:RegisterEvent("PLAYER_REGEN_DISABLED")
    driver:SetScript("OnEvent", function(_, event, modifier)
        if event == "MODIFIER_STATE_CHANGED" then
            if hovered and (modifier == "LALT" or modifier == "RALT") then show() end
        elseif hovered then clear(hovered) end
    end)
end
