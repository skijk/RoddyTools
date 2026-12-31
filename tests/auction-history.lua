-- Run from the repository root with Lua 5.1.
local function noop() end
local events, scripts = {}, {}
local driver, panel, chart
local alt = false
local readKey
function IsAltKeyDown() return alt end
function InCombatLockdown() return false end
UIParent = {GetEffectiveScale=function() return 1 end, GetWidth=function() return 1000 end}
function CreateFrame(_, _, parent)
    if not parent then
        driver = {RegisterEvent=noop, SetScript=function(_, _, callback) scripts.event=callback end}
        return driver
    end
    panel = {SetSize=noop, SetFrameStrata=noop, SetClampedToScreen=noop, EnableMouse=noop,
        SetPoint=noop, ClearAllPoints=noop,
        Show=function(self) self.shown=true end, Hide=function(self) self.shown=false end}
    return panel
end
local ah = {
    Ruleset={Key=function() return "realm" end},
    Game={Now=function() return 100 end},
    Market={Day=function(now) return now end},
    Store={Lows=function(realm, key)
        assert(realm=="realm")
        readKey=key
        return key=="845:12" and {86, 5, 87, 30, 99, 60, 100, 25} or nil
    end},
    Items={KeyName=function(key) return key end},
    BuyPage={Usual=function(key) return key=="845:12" and 45 or nil end},
}
local texts = {}
local api = {On=function(event, fn) events[event]=fn end, Skin=noop,
    AuctionItem=function(row) return row.tab, nil, 845 end,
    Text=function()
        local label = {SetPoint=noop, SetWordWrap=noop, SetText=function(self, value) self.value=value end}
        texts[#texts + 1] = label
        return label
    end}
DaylightUI = {API=api, On=function(event, fn) events[event]=fn end,
    GetModule=function(_, name) assert(name=="AuctionHouse");return {ns=ah} end,
    Widgets={Money=tostring, DayBars=function()
        chart = {SetPoint=noop, cols={{EnableMouse=function(_, enabled) assert(enabled==false) end}},
            Set=function(days) chart.days=days end}
        return chart
    end}}
local row = {tab="buy", HookScript=function(_, name, callback) scripts[name]=callback end,
    IsVisible=function() return true end, GetEffectiveScale=function() return 1 end,
    GetLeft=function() return 400 end, GetRight=function() return 600 end}
local ns = {}
assert(loadfile("AuctionHistory.lua"))("RoddyTools", ns)
ns.auctionHistory.start()
assert(driver)
events.FrameMade("auctionrow",row,"buy:845:12",false)
scripts.OnEnter(row)
assert(not panel)
alt = true
scripts.event(driver,"MODIFIER_STATE_CHANGED","LALT")
assert(panel.shown and readKey=="845:12")
assert(#chart.days==14 and chart.days[1].net==30 and chart.days[2].net==0)
assert(chart.days[13].net==60 and chart.days[14].net==25)
assert(texts[#texts].value=="Usual price: 45")
events.FrameUnitChanged("auctionrow",row,"buy:845",false)
assert(panel.shown and readKey=="845" and texts[#texts].value=="No prices seen yet")
events.FrameRemoved("auctionrow",row)
assert(not panel.shown)
scripts.OnEnter(row)
assert(not panel.shown)
events.FrameUnitChanged("auctionrow",row,"buy:845:12",false)
scripts.OnEnter(row)
assert(panel.shown)
alt = false
scripts.event(driver,"MODIFIER_STATE_CHANGED","RALT")
assert(not panel.shown)
print("Buy price history tests OK")
