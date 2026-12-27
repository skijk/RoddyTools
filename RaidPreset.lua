local _, ns = ...

-- Only these two tables are taken from docs/roddy-healer-priest.txt.
local preset = {
    raid = {
        auras = {
            buffs = {
                grow = "center",
                max = 3,
                size = 12,
                spot = "top",
                x = -2,
                y = -1,
            },
            cc = {
                grow = "right",
                size = 18,
                x = -8,
                y = 11,
            },
            debuffs = {
                grow = "right",
                max = 3,
                maxTime = 30,
                perRow = 3,
                size = 14,
                spacing = 1,
                spot = "center",
                timeSize = 11,
                timers = true,
                tooltips = true,
                x = -22,
                y = -4,
            },
        },
        direction = "rows",
        dispelAlpha = 0.45,
        dispelGlow = false,
        dispelHighlight = "both",
        dispelPos = "left",
        dispelSize = 14,
        fillVertical = true,
        growUp = true,
        healthText = "missing",
        height = 56,
        indicators = {
            i1 = {
                spell = "139",
            },
            i2 = {
                spell = "6788",
            },
            i3 = {
                custom = {
                    [2] = 0.5137255191802979,
                    [3] = 0.2274509817361832,
                },
                paint = "custom",
            },
            size = 10,
        },
        markerSize = 8,
        markerX = 2,
        markerY = -1,
        nameLimitLen = 7,
        namePos = "bottom",
        nameX = 1,
        nameY = -2,
        pets = {
            at = "left",
            extraHeight = -15,
            extraWidth = -15,
            perLine = 3,
            show = true,
        },
        powerHeight = 4,
        readyPos = "bottom",
        readySize = 29,
        rezPos = "right",
        rezSize = 12,
        rezY = 7,
        roleSize = 10,
        roleX = -7,
        roleY = -11,
        showDispel = false,
        showInParty = true,
        showLeader = false,
        showThreat = false,
        spacing = 4,
        summonPos = "left",
        summonSize = 12,
        summonY = 7,
        targetMarkColor = "custom",
        targetMarkCustom = {
            [1] = 0.886274516582489,
            [3] = 0.7686274647712708,
        },
        width = 50,
    },
    raidText = {
        migrated = true,
    },
}

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, child in pairs(value) do result[key] = copy(child) end
    return result
end

local function apply()
    local dui = DaylightUI
    if InCombatLockdown() then
        print("Roddy Tools: Apply the raid preset outside combat.")
        return
    end

    local frames = dui:GetModule("UnitFrames")
    if not (frames and frames.enabled and frames.defaults and dui.Batch and dui.DB and dui.DB.MergeDefaults) then
        print("Roddy Tools: Enable DaylightUI Unit Frames to apply the raid preset.")
        return
    end

    -- The export omits default values. Restore them only in the two raid tables.
    local raid = dui.DB.MergeDefaults(copy(preset.raid), frames.defaults.raid)
    local text = dui.DB.MergeDefaults(copy(preset.raidText), frames.defaults.raidText)
    local applied
    dui.Batch(function()
        applied = dui:Set("UnitFrames", "raid", raid)
            and dui:Set("UnitFrames", "raidText", text)
    end)
    if applied then print("Roddy Tools: Healer priest raid layout applied.") end
end

ns.raidPreset = {
    label = "Raid layout preset",
    desc = "Back up Unit Frames first. Run /dui export, keep Unit Frames selected and save the export string.",
    items = {
        { type = "button", label = "Roddy's Healer Priest", text = "Apply", confirm = true,
          desc = "Back up Unit Frames with /dui export before applying. This replaces the raid layout and text in your active profile.",
          func = apply },
    },
}
