local function client(version)
    local test = {time = 0, group = "PARTY", guild = true, sent = {}, notices = {}, timers = {}}
    LE_PARTY_CATEGORY_INSTANCE = 2
    IsInGuild = function() return test.guild end
    IsInGroup = function(category)
        if category then return test.group == "INSTANCE_CHAT" end
        return test.group ~= nil
    end
    IsInRaid = function() return test.group == "RAID" end
    GetTime = function() return test.time end
    C_AddOns = {GetAddOnMetadata = function(addon, field)
        assert(addon == "RoddyTools" and field == "Version")
        return version
    end}
    C_ChatInfo = {
        RegisterAddonMessagePrefix = function(prefix) return prefix == "RoddyTools" end,
        SendAddonMessage = function(prefix, message, channel)
            assert(prefix == "RoddyTools")
            test.sent[#test.sent + 1] = {message, channel}
        end,
    }
    C_Timer = {After = function(delay, callback)
        test.timers[#test.timers + 1] = {test.time + delay, callback}
    end}
    local events, onEvent = {}
    CreateFrame = function()
        return {
            RegisterEvent = function(_, event) events[event] = true end,
            SetScript = function(_, script, callback)
                assert(script == "OnEvent")
                onEvent = callback
            end,
        }
    end
    function test.fire(event, ...)
        assert(events[event], event)
        onEvent(nil, event, ...)
    end
    function test.receive(message, channel, prefix)
        test.fire("CHAT_MSG_ADDON", prefix or "RoddyTools", message, channel)
    end
    function test.advance(time)
        test.time = time
        for i = #test.timers, 1, -1 do
            local timer = test.timers[i]
            if timer[1] <= time then
                table.remove(test.timers, i)
                timer[2]()
            end
        end
    end
    local ns = {}
    assert(loadfile("UpdateNotice.lua"))("RoddyTools", ns)
    ns.startUpdateNotice(function(line) test.notices[#test.notices + 1] = line end)
    return test
end

local test = client("4.7.6-test.1")
test.advance(10)
assert(#test.sent == 2 and test.sent[1][2] == "GUILD" and test.sent[2][2] == "PARTY")
assert(test.sent[1][1] == "V:4.7.6-test.1")
test.receive("V:4.7.5", "PARTY")
test.receive("V:4.8.0-test.2", "PARTY")
test.receive("V:9.0.0|Hfake", "PARTY")
test.receive("V:9.0.0", "WHISPER")
test.receive("V:9.0.0", "GUILD", "OtherAddon")
assert(#test.notices == 0)
test.receive("V:4.7.6", "GUILD")
test.receive("V:4.7.10", "PARTY")
assert(#test.notices == 1 and test.notices[1]:find("Update available: 4.7.6", 1, true))

test = client("4.7.10")
test.group = "INSTANCE_CHAT"
test.advance(10)
assert(test.sent[2][2] == "INSTANCE_CHAT")
test.receive("V:4.7.9", "INSTANCE_CHAT")
test.receive("V:4.7.9", "INSTANCE_CHAT")
assert(#test.sent == 2 and #test.timers == 1 and #test.notices == 0)
test.advance(40)
assert(#test.sent == 3 and test.sent[3][1] == "V:4.7.10")
test.receive("V:4.7.9", "INSTANCE_CHAT")
test.group = "RAID"
test.fire("GROUP_ROSTER_UPDATE")
test.advance(70)
assert(#test.sent == 4 and test.sent[4][2] == "RAID")

print("Update notice tests OK")
