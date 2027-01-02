local addon, ns = ...
local prefix = "RoddyTools"
local sendInterval = 30

local function parse(version)
    if type(version) ~= "string" or #version > 32 then return end
    local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)$")
    if major then return {tonumber(major), tonumber(minor), tonumber(patch), true} end
    major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)%-test%.%d+$")
    if major then return {tonumber(major), tonumber(minor), tonumber(patch), false} end
end

local function newer(a, b)
    for i = 1, 3 do
        if a[i] ~= b[i] then return a[i] > b[i] end
    end
    return a[4] and not b[4]
end

local function groupChannel()
    if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
    if IsInRaid() then return "RAID" end
    if IsInGroup() then return "PARTY" end
end

local function canSend(channel)
    if channel == "GUILD" then return IsInGuild() end
    return channel ~= nil and channel == groupChannel()
end

function ns.startUpdateNotice(say)
    local chat = C_ChatInfo
    local metadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    if not (metadata and chat and chat.RegisterAddonMessagePrefix and chat.SendAddonMessage
        and C_Timer and C_Timer.After) then return end
    local version = metadata(addon, "Version")
    local installed = parse(version)
    if not installed or not chat.RegisterAddonMessagePrefix(prefix) then return end

    local lastSent, queued = {}, {}
    local notified = false
    local function announce(channel)
        if not canSend(channel) then return end
        local now = GetTime()
        local remaining = lastSent[channel] and sendInterval - (now - lastSent[channel]) or 0
        if remaining <= 0 then
            lastSent[channel] = now
            chat.SendAddonMessage(prefix, "V:" .. version, channel)
        elseif not queued[channel] then
            queued[channel] = true
            C_Timer.After(remaining, function()
                queued[channel] = nil
                announce(channel)
            end)
        end
    end

    local driver = CreateFrame("Frame")
    driver:RegisterEvent("GROUP_ROSTER_UPDATE")
    driver:RegisterEvent("PLAYER_GUILD_UPDATE")
    driver:RegisterEvent("CHAT_MSG_ADDON")
    driver:SetScript("OnEvent", function(_, event, messagePrefix, message, channel)
        if event == "GROUP_ROSTER_UPDATE" then
            announce(groupChannel())
        elseif event == "PLAYER_GUILD_UPDATE" then
            announce("GUILD")
        else
            if issecretvalue and (issecretvalue(messagePrefix) or issecretvalue(message)
                or issecretvalue(channel)) then return end
            if messagePrefix ~= prefix or type(message) ~= "string" or not canSend(channel) then return end
            local offered = message:match("^V:(.+)$")
            local theirs = parse(offered)
            if not theirs then return end
            if not notified and theirs[4] and newer(theirs, installed) then
                notified = true
                say(("Update available: %s (installed: %s). Download it from CurseForge."):format(offered, version))
            elseif installed[4] and newer(installed, theirs) then
                announce(channel)
            end
        end
    end)

    -- Give the guild and group rosters time to become available after login.
    C_Timer.After(10, function()
        announce("GUILD")
        announce(groupChannel())
    end)
end
