local _, ns = ...
local api = DaylightUI and DaylightUI.API
local G = {}
ns.gearScore = G

local duration, freshFor, inspectGap = 60, 300, 2.2
local slots = {1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18}
-- WoW Forever GearScore formula and equipment weights from SimpleGearScore.
-- See GearScore-NOTICE.txt for attribution and license.
local curve = {[2]={8, 2}, [3]={.75, 1.8}, [4]={.25, 1.6275}}
local weight = {
    INVTYPE_HEAD=1, INVTYPE_CHEST=1, INVTYPE_ROBE=1, INVTYPE_LEGS=1,
    INVTYPE_SHOULDER=.75, INVTYPE_WAIST=.75, INVTYPE_FEET=.75, INVTYPE_HAND=.75,
    INVTYPE_NECK=.5625, INVTYPE_WRIST=.5625, INVTYPE_FINGER=.5625,
    INVTYPE_TRINKET=.5625, INVTYPE_CLOAK=.5625,
    INVTYPE_2HWEAPON=2, INVTYPE_WEAPON=1, INVTYPE_WEAPONMAINHAND=1,
    INVTYPE_WEAPONOFFHAND=1, INVTYPE_SHIELD=1, INVTYPE_HOLDABLE=1,
    INVTYPE_RANGED=.3164, INVTYPE_RANGEDRIGHT=.3164, INVTYPE_THROWN=.3164, INVTYPE_RELIC=.3164,
}

local function secret(value)
    return issecretvalue and issecretvalue(value)
end
local function plain(value)
    if not secret(value) then return value end
end
local function itemScore(slot, class, quality, level, location)
    local scale = quality == 5 and 1.3 or 1
    local factors = curve[quality == 5 and 4 or quality]
    local slotWeight = weight[location]
    if not factors or not slotWeight then return 0 end
    local points = math.max(0, math.floor((level - factors[1]) / factors[2] * slotWeight * 1.8618 * scale))
    if class == "HUNTER" then
        if slot == 18 then return points * 5.3224 end
        if slot == 16 or slot == 17 then return points * .3164 end
    end
    return points
end
local function scan(unit)
    local _, class = UnitClass(unit)
    if not plain(class) then return end
    local score, signature = 0, {}
    for _, slot in ipairs(slots) do
        local link, id = GetInventoryItemLink(unit, slot), GetInventoryItemID(unit, slot)
        if secret(link) or secret(id) then return end
        if link then
            local _, _, quality, level, _, _, _, _, location = C_Item.GetItemInfo(link)
            quality, level, location = plain(quality), plain(level), plain(location)
            if not quality or not level or not location then return end
            score = score + itemScore(slot, class, quality, level, location)
            signature[#signature + 1] = slot .. ":" .. link
        elseif id then
            if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
            return
        end
    end
    if #signature > 0 then return math.floor(score), table.concat(signature, ";") end
end
local function readScore(unit)
    local ok, score, signature = pcall(scan, unit)
    if ok then return score, signature end
end
local function guidOf(unit)
    local guid = plain(UnitGUID(unit))
    if type(guid) == "string" then return guid end
end

local driver, tiles, say
local expires, pending, lastInspect = nil, nil, -inspectGap
local labels, cache, attempted = {}, {}, {}
local observesInspect = false
local stats, wanted
local tooltipLabel = "GearScore"

local function stopRaid()
    expires = nil
    for _, label in pairs(labels) do label:Hide() end
    if not wanted then pending = nil; driver:Hide() end
end

local function known(guid, now)
    local entry = cache[guid]
    if entry and now - entry.at < freshFor then return entry.score end
end

local function saveScore(guid, score, now)
    local count, oldestGUID, oldestAt = 0, nil, math.huge
    for key, entry in pairs(cache) do
        if now - entry.at >= freshFor then cache[key] = nil
        else
            count = count + 1
            if entry.at < oldestAt then oldestGUID, oldestAt = key, entry.at end
        end
    end
    if count >= 200 and not cache[guid] then cache[oldestGUID] = nil end
    cache[guid] = {score=score, at=now}
end

local function tooltipParts()
    local mod = DaylightUI.GetModule and DaylightUI:GetModule("Tooltip")
    return mod and mod.ns
end

local function tooltipUnit(parts)
    local tip = GameTooltip
    if not tip or (tip.IsForbidden and tip:IsForbidden()) or not tip:IsShown() then return end
    if parts and parts.RichRead and parts.RichRead.Unit then return plain(parts.RichRead.Unit(tip)) end
    if not tip.GetUnit then return end
    local ok, _, unit = pcall(tip.GetUnit, tip)
    if ok then return plain(unit) end
end

local function refreshTooltip(guid)
    local parts = tooltipParts()
    local unit = tooltipUnit(parts)
    if type(unit) ~= "string" or guidOf(unit) ~= guid or not parts then return end
    local tip, rich = parts.Tooltip, parts.Rich
    if tip and tip.PluginsShown then tip.PluginsShown("unit", GameTooltip) end
    if rich and rich.On and rich.On(GameTooltip) and rich.Refresh and rich.Build then
        rich.Refresh(GameTooltip)
        rich.Build(GameTooltip, true)
    end
end

local function tooltipLine(lines, data)
    local unit = plain(data.unit)
    if type(unit) ~= "string" or plain(UnitIsPlayer(unit)) ~= true then return end
    local guid = guidOf(unit)
    if not guid then return end
    local now = GetTime()
    local score = known(guid, now)
    local own = guid == guidOf("player")
    local combat = InCombatLockdown()
    if own and not combat then
        local current = readScore("player")
        if current then score = current; saveScore(guid, score, now) end
    end
    if score then
        lines.Line(tooltipLabel, tostring(score))
    elseif not own and not combat and observesInspect then
        if not wanted or wanted.guid ~= guid then
            wanted = {guid=guid, since=now, untilTime=now+10, tries=0}
        end
        driver:Show()
    end
end

local function usable(frame, tile)
    return tile.kind == "raid" and frame:IsVisible() and tile.unit and not tile.preview
end

local function draw(frame, tile, score)
    local label = labels[frame]
    if score == nil then
        if label then label:Hide() end
        return
    end
    if not label then
        label = api.Text and api.Text(tile.holder, "small", "CENTER")
            or tile.holder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetTextColor(1, .9, .54)
        label:SetShadowColor(0, 0, 0, 1)
        label:SetShadowOffset(1, -1)
        labels[frame] = label
    end
    local name = api.GetPart and api.GetPart(frame, "name")
    if name and not name:IsShown() then name = nil end
    label:ClearAllPoints()
    label:SetPoint("BOTTOM", name or tile.holder, "TOP", 0, 1)
    label:SetText(tostring(score))
    label:Show()
end

local function inspectIsOpen()
    if InspectFrame and InspectFrame:IsShown() then return true end
    local inspect = DaylightUI.Inspect and DaylightUI.Inspect.Window
    return inspect and inspect.frame and inspect.frame:IsShown()
end

local function canInspect(unit)
    local ok, allowed = pcall(CanInspect, unit)
    if not ok then return false end
    allowed = plain(allowed)
    return allowed == true or allowed == 1
end

local function updatePending(now, units)
    if not pending then return end
    local fallback = units[pending.guid]
    if not fallback or now >= pending.deadline then pending = nil; return end
    if not pending.readAt or now < pending.readAt then return end
    local unit = fallback
    if pending.unit and guidOf(pending.unit) == pending.guid then unit = pending.unit end
    local score, signature = readScore(unit)
    if not score and unit ~= fallback then score, signature = readScore(fallback) end
    if score and signature == pending.signature then
        local guid = pending.guid
        pending = nil
        saveScore(guid, score, now)
        refreshTooltip(guid)
    else
        pending.signature = signature
        pending.readAt = now + .45
    end
end

local function tick()
    local now = GetTime()
    if InCombatLockdown() then wanted = nil; stopRaid(); return end
    if wanted then
        local unit = tooltipUnit(tooltipParts())
        if type(unit) ~= "string" or guidOf(unit) ~= wanted.guid or now >= wanted.untilTime then wanted = nil
        else wanted.unit = unit end
    end
    if expires and now >= expires then stopRaid() end
    if not expires and not wanted then pending = nil; driver:Hide(); return end
    local selfGUID = guidOf("player")
    local units, queue = {}, {}
    local found, scored = 0, 0
    for frame, tile in pairs(expires and tiles or {}) do
        local guid
        if usable(frame, tile) then guid = guidOf(tile.unit) end
        if guid and not units[guid] then
            units[guid] = tile.unit
            queue[#queue + 1] = guid
            if guid ~= selfGUID then
                found = found + 1
                if known(guid, now) then scored = scored + 1 end
            end
        end
        draw(frame, tile, guid and known(guid, now))
    end
    if expires then stats.found, stats.scored = found, scored end
    if wanted and wanted.unit then units[wanted.guid] = wanted.unit end
    updatePending(now, units)
    if wanted and known(wanted.guid, now) then
        wanted = nil
        if not expires then driver:Hide(); return end
    end
    if selfGUID and units[selfGUID] and not known(selfGUID, now) then
        local score = readScore("player")
        if score then saveScore(selfGUID, score, now) end
    end
    local open = inspectIsOpen() == true
    if expires then stats.inspectOpen = open end
    if pending or not observesInspect or now - lastInspect < inspectGap or open then return end
    if wanted and wanted.unit and not known(wanted.guid, now) and wanted.tries < 2
        and now >= wanted.since + .35 and canInspect(wanted.unit) then
        wanted.tries = wanted.tries + 1
        lastInspect = now
        pcall(NotifyInspect, wanted.unit)
        return
    end
    if not expires then return end
    local target = guidOf("target")
    if target then table.insert(queue, 1, target) end
    for _, guid in ipairs(queue) do
        local raidUnit, attempt = units[guid], attempted[guid]
        if raidUnit and guid ~= selfGUID and not cache[guid]
            and (not attempt or attempt.count < 2 and now >= attempt.retryAt) then
            local unit = guid == target and "target" or raidUnit
            local allowed = canInspect(unit)
            if not allowed and unit ~= raidUnit then unit, allowed = raidUnit, canInspect(raidUnit) end
            if allowed then
                attempted[guid] = {count=(attempt and attempt.count or 0)+1, retryAt=now+8}
                lastInspect = now
                local ok = pcall(NotifyInspect, unit)
                if ok then stats.sent = stats.sent + 1 end
                break
            end
        end
    end
end

function G.start(raidTiles, printer, key)
    if driver then return end
    tiles, say = raidTiles, printer
    driver = CreateFrame("Frame")
    driver:Hide()
    driver:RegisterEvent("INSPECT_READY")
    driver:RegisterEvent("PLAYER_REGEN_DISABLED")
    driver:RegisterEvent("PLAYER_ENTERING_WORLD")
    driver:SetScript("OnEvent", function(_, event, guid)
        if event ~= "INSPECT_READY" then wanted = nil; stopRaid(); return end
        if pending and plain(guid) == pending.guid and not pending.readAt then
            local now = GetTime()
            if expires then stats.ready = stats.ready + 1 end
            pending.readAt, pending.deadline = now + 1, now + 3.5
        end
    end)
    local elapsed = 0
    driver:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < .25 then return end
        elapsed = 0
        tick()
    end)
    if hooksecurefunc and NotifyInspect then
        observesInspect = pcall(hooksecurefunc, "NotifyInspect", function(unit)
            lastInspect = GetTime()
            if not expires and not wanted then return end
            local guid = type(plain(unit)) == "string" and guidOf(unit)
            -- The game keeps only the last inspection, including requests by other addons.
            if guid and guid ~= guidOf("player") then
                pending = {guid=guid, unit=unit, deadline=lastInspect+3.5}
            else
                pending = nil
            end
        end)
        if ClearInspectPlayer then
            pcall(hooksecurefunc, "ClearInspectPlayer", function() pending = nil end)
        end
    end
    local view = key and api.For and api.For(key)
    if view and view.AddTooltipLines then view.AddTooltipLines("unit", tooltipLine) end
end

function G.toggle()
    if not driver then return end
    if expires then stopRaid(); return end
    if InCombatLockdown() then say("Raid GearScore is available outside combat."); return end
    local visible
    for frame, tile in pairs(tiles) do
        if usable(frame, tile) then visible = true; break end
    end
    if not visible then say("Show your DaylightUI raid frames first."); return end
    local now = GetTime()
    local selfGUID = guidOf("player")
    for guid, entry in pairs(cache) do
        if guid == selfGUID or now - entry.at >= freshFor then cache[guid] = nil end
    end
    attempted = {}
    stats = {found=0, scored=0, sent=0, ready=0}
    expires = now + duration
    say("Showing raid GearScore for 60 seconds. Use /roddy gs to hide it.")
    driver:Show()
    tick()
end

function G.status()
    if not say then return end
    if not stats then say("Use /roddy gs first."); return end
    say(("Raid GearScore: other players %d, scores %d, requests %d, replies %d, inspect open %s, inspect hook %s.")
        :format(stats.found, stats.scored, stats.sent, stats.ready, tostring(stats.inspectOpen), tostring(observesInspect)))
end

function G.clearFrame(frame)
    if labels[frame] then labels[frame]:Hide() end
end
