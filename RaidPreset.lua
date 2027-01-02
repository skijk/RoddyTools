local addon, ns = ...

-- UnitFrames settings from Roddy's DaylightUI export. Shared frame colors,
-- the module migration version, and screen positions are outside these presets.
local raidPreset = {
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
        dispelAlpha = 0.5,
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
            at = "free",
            extraHeight = -9,
            extraWidth = -9,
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
        shell = {
            borderPx = 3,
            shadowPx = 0,
        },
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

local unitPreset = {
    arena = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
    },
    casts = {
        channelTicks = true,
        instant = true,
    },
    focus = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
        healthTextY = -1,
        height = 50,
        nameOnBar = true,
        nameY = -1,
        portrait = "none",
        powerHeight = 15,
        showLeader = false,
        showLevel = false,
        showPvP = false,
        slant = false,
        width = 120,
    },
    focusCastbar = {
        at = "free",
        barFx = {
            style = "flow",
        },
        height = 35,
        spell = {
            y = -1,
        },
        time = {
            size = 11,
        },
    },
    focusText = {
        percent = 12,
    },
    focustarget = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
        healthTextY = -1,
        height = 50,
        namePos = "left",
        nameY = -1,
        powerHeight = 15,
        showPercent = true,
        showPower = true,
        slant = false,
        width = 120,
    },
    focustargetText = {
        name = 12,
        percent = 12,
    },
    party = {
        auras = {
            buffs = {
                spot = "bottomleft",
            },
            debuffs = {
                show = false,
            },
        },
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
        bigNumber = false,
        direction = "rows",
        healthText = "missing",
        height = 56,
        hideSelf = false,
        indicators = {
            show = true,
        },
        markerSize = 11,
        nameOnBar = true,
        portrait = "none",
        powerHeight = 4,
        showDispel = true,
        showLevel = false,
        showPvP = false,
        slant = false,
        spacing = 4,
        width = 60,
    },
    partyCastbar = {
        barFx = {
            style = "flow",
        },
    },
    partyPet = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
    },
    partyTarget = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
    },
    partyText = {
        big = 12,
    },
    personal = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
    },
    pet = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
        enabled = false,
    },
    pettarget = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
    },
    player = {
        backHealthColor = {
            [1] = 0.8274509906768799,
            [2] = 0.7607843279838562,
            [3] = 0.3176470696926117,
        },
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
        healthText = "fullboth",
        height = 50,
        nameOnBar = true,
        portrait = "none",
        powerFormat = "both",
        powerHeight = 15,
        powerTextY = -1,
        pvpSize = 0.85,
        restSize = 0.85,
        showPowerText = true,
        showThreat = false,
        slant = false,
        width = 200,
    },
    playerAuras = {
        buffPerRow = 3,
        buffSize = 29,
        buffSpot = "below",
        buffTimeSize = 12,
        buffY = -20,
        buffs = true,
        debuffSize = 29,
        debuffSpot = "below",
        debuffY = -20,
        debuffs = true,
        iconBorder = {
            buff = "custom",
            color = {
                [1] = 0.8705882430076599,
                [2] = 0.8470588326454163,
                [3] = 0.7921568751335144,
            },
            glowPart = "soft",
            px = 1,
        },
    },
    playerCastbar = {
        barFx = {
            style = "flow",
        },
        height = 20,
        slant = false,
    },
    playerText = {
        big = 14,
        name = 14,
        power = 12,
    },
    swing = {
        barFx = {
            style = "flow",
        },
    },
    target = {
        backHealthColor = {
            [1] = 0.8392156958580017,
            [2] = 0.772549033164978,
            [3] = 0.294117659330368,
        },
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
        healthText = "fullboth",
        healthTextPos = "outer",
        height = 50,
        levelCircle = false,
        levelPos = "bottomleft",
        levelTextSize = 11,
        markerSize = 14,
        nameLimitLen = 14,
        nameOnBar = true,
        namePos = "left",
        portrait = "none",
        powerFormat = "both",
        powerHeight = 15,
        powerTextPos = "outer",
        powerTextY = -1,
        pvpSize = 0.85,
        reverseFill = true,
        showPowerText = true,
        slant = false,
        width = 200,
    },
    targetAuras = {
        buffPerRow = 3,
        buffRows = 2,
        buffSize = 29,
        buffSpot = "below",
        buffTimeSize = 12,
        buffY = 5,
        debuffPerRow = 3,
        debuffRows = 3,
        debuffSize = 29,
        debuffSpot = "below",
        debuffY = 5,
        iconBorder = {
            buff = "custom",
            color = {
                [1] = 0.8705882430076599,
                [2] = 0.8470588326454163,
                [3] = 0.7921568751335144,
            },
        },
        maxDebuffs = 9,
    },
    targetCastbar = {
        at = "slide",
        barFx = {
            style = "flow",
        },
        height = 20,
    },
    targetText = {
        big = 14,
        name = 14,
        power = 12,
    },
    targettarget = {
        barFx = {
            health = {
                style = "flow",
            },
            power = {
                style = "flow",
            },
        },
        healthText = "fullboth",
        healthTextPos = "outer",
        height = 50,
        namePos = "left",
        powerFormat = "both",
        powerHeight = 15,
        powerTextPos = "outer",
        powerTextY = -1,
        pvpSize = 0.85,
        reverseFill = true,
        showLeader = true,
        showPercent = true,
        showPower = true,
        showPowerText = true,
        showPvP = true,
        slant = false,
        width = 200,
    },
    targettargetText = {
        name = 14,
        percent = 14,
        power = 12,
    },
}

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, child in pairs(value) do result[key] = copy(child) end
    return result
end

local function apply(preset, label)
    local dui = DaylightUI
    if InCombatLockdown() then
        print("Roddy Tools: Apply frame presets outside combat.")
        return
    end

    local frames = dui:GetModule("UnitFrames")
    if not (frames and frames.enabled and frames.defaults and dui.Batch and dui.DB and dui.DB.MergeDefaults) then
        print("Roddy Tools: Enable DaylightUI Unit Frames to apply frame presets.")
        return
    end

    -- Exports omit default values. Refill them only for this preset's sections
    -- that the player's version of DaylightUI supports.
    local settings = {}
    for path, values in pairs(preset) do
        local defaults = frames.defaults[path]
        if type(defaults) == "table" then
            settings[path] = dui.DB.MergeDefaults(copy(values), defaults)
        end
    end
    if not next(settings) then
        print("Roddy Tools: This version of DaylightUI has no matching frame settings.")
        return
    end

    local complete = true
    dui.Batch(function()
        for path, values in pairs(settings) do
            if not dui:Set("UnitFrames", path, values) then
                complete = false
                return
            end
        end
    end)
    if complete then
        print("Roddy Tools: " .. label .. " preset applied.")
    else
        print("Roddy Tools: DaylightUI could not finish applying the " .. label .. " preset.")
    end
end

local previewAtlas = "Interface\\AddOns\\" .. addon .. "\\Media\\PresetPreviews.tga"
local raidPreview = {{22, 412, 26, 288}}
local unitPreview = {{424, 677, 29, 301}, {709, 991, 28, 286}}

local function preview(crops)
    local inset, gutter, panelHeight = 12, 8, 178
    local totalWidth, tallest = 0, 0
    for _, crop in ipairs(crops) do
        totalWidth = totalWidth + crop[2] - crop[1]
        tallest = math.max(tallest, crop[4] - crop[3])
    end
    return {
        type = "custom", label = "Preset preview", fits = true,
        build = function(row)
            local background = row:CreateTexture(nil, "BACKGROUND")
            background:SetColorTexture(16/255, 17/255, 21/255, 1)
            background:SetPoint("TOPLEFT", row, "TOPLEFT", inset, 0)
            background:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -inset, 4)
            row.previewImages = {}
            for i, crop in ipairs(crops) do
                local image = row:CreateTexture(nil, "ARTWORK")
                image:SetTexture(previewAtlas)
                image:SetTexCoord(crop[1]/1024, crop[2]/1024, crop[3]/512, crop[4]/512)
                row.previewImages[i] = image
            end
        end,
        height = function(row)
            local gap = (#crops - 1) * gutter
            local available = math.max(1, row:GetParent():GetWidth() - 3 * inset - gap)
            local scale = math.min(available / totalWidth, (panelHeight - inset) / tallest)
            local x = -(totalWidth * scale + gap) / 2
            for i, crop in ipairs(crops) do
                local image = row.previewImages[i]
                local width = (crop[2] - crop[1]) * scale
                image:SetSize(width, (crop[4] - crop[3]) * scale)
                image:ClearAllPoints()
                image:SetPoint("LEFT", row, "CENTER", x, 2)
                x = x + width + gutter
            end
            return panelHeight + 4
        end,
    }
end

ns.framePresets = {
    {label = "Back up before applying", tab = "Presets", wide = true, items = {
        {type = "text", label = "Each preset replaces its frame settings in your active DaylightUI profile."},
        {type = "text", label = "Run /dui export, select Unit Frames, and save the export string. To restore your settings, paste it into /dui import and select Unit Frames."},
    }},
    {label = "Roddy's Raid Frames", tab = "Presets", items = {
        preview(raidPreview),
        {type = "button", label = "Raid frame settings", text = "Apply", confirm = true,
         desc = "Replace the active DaylightUI profile's raid layout and text. Back up Unit Frames with /dui export first.",
         func = function() apply(raidPreset, "Raid Frames") end},
    }},
    {label = "Roddy's Other Unit Frames", tab = "Presets", items = {
        preview(unitPreview),
        {type = "button", label = "Other unit frame settings", text = "Apply", confirm = true,
         desc = "Replace settings for player, target, focus, party, pets and other non-raid frames. Back up Unit Frames with /dui export first.",
         func = function() apply(unitPreset, "Other Unit Frames") end},
    }},
}
