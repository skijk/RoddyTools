local key, ns = ...
local scope = "RoddyRaidAuras" -- retain existing DUI profile settings
local dui = DaylightUI
local api = dui and dui.API
local function say(msg) print("|cff68e8ceRoddy Tools|r  "..msg) end
if not (api and api.On and api.Attach and api.GetSetting and dui.RegisterPlugin) then
    say("Update DaylightUI and enable Unit Frames.")
    return
end
dui:RegisterPlugin(key,{formerly="RoddyRaidAuras",needs={1,29},color="68e8ce",blurb="Raid indicators, vendor restocking and transport timers."})

local renew={139,6074,6075,6076,6077,6078,10927,10928,10929,25315}
for id=425268,425277 do renew[#renew+1]=id end
local mend={401859,1240826,1240827,401877,1240848,1240849}
local specs={
    {"otherRenew","Other Renew",renew,false,"TOPLEFT",11,{1,1,0}},
    {"otherMending","Other Mending",mend,false,"TOPRIGHT",2,{1,0,0}},
    {"myRenew","My Renew",renew,true,"TOPLEFT",2,{0,1,0}},
    {"myMending","My Mending",mend,true,"TOPRIGHT",2,{1,.5,0}},
}
local defaults={raid=true,party=true,petRenew=true,petMending=true,petCrowdControl=true}
defaults.transport=true; defaults.travelRange=100; defaults.travelSound=false
defaults.travelScale=100
defaults.raidDeadLabel=true
defaults.rightClickPlayerBuffs=false
if ns.gearScore then
    for key,value in pairs(ns.gearScore.defaults) do defaults[key]=value end
end
defaults.targetRangeEnabled=true
defaults.targetRangeUnit="yd"
defaults.targetRangeFont="general"
defaults.targetRangeFontSize=16
local healingGroups,threatGroups={},{}
local points={TOPLEFT="Top left",TOPRIGHT="Top right",BOTTOMLEFT="Bottom left",BOTTOMRIGHT="Bottom right"}
local tiles={}
local test=false
local pending=false
local started=false
local function get(k)
    local v=api.GetSetting(scope,k)
    if v==nil then return defaults[k] end
    return v
end
local threatPoints={BOTTOM="Bottom center",TOP="Top center",CENTER="Center",
    LEFT="Left",RIGHT="Right",BOTTOMLEFT="Bottom left",BOTTOMRIGHT="Bottom right",
    TOPLEFT="Top left",TOPRIGHT="Top right"}
local levels={"aggro","warn"}
local function border(tex,parent,w,round)
    -- Hollow outline: no black pixels behind or over the aura itself.
    if not round then
        local lines=tex.rraLines
        if not lines then
            lines={}
            for i=1,4 do
                lines[i]=parent:CreateTexture(nil,"OVERLAY",nil,1)
                lines[i]:SetColorTexture(0,0,0,1)
            end
            tex.rraLines=lines
        end
        tex.rraWidth=w
        for _,line in ipairs(lines) do
            line:ClearAllPoints()
            line:SetShown(w>0)
        end
        if w>0 then
            lines[1]:SetPoint("TOPLEFT",tex,"TOPLEFT",-w,w)
            lines[1]:SetPoint("BOTTOMRIGHT",tex,"TOPRIGHT",w,0)
            lines[2]:SetPoint("TOPLEFT",tex,"BOTTOMLEFT",-w,0)
            lines[2]:SetPoint("BOTTOMRIGHT",tex,"BOTTOMRIGHT",w,-w)
            lines[3]:SetPoint("TOPLEFT",tex,"TOPLEFT",-w,0)
            lines[3]:SetPoint("BOTTOMRIGHT",tex,"BOTTOMLEFT",0,0)
            lines[4]:SetPoint("TOPLEFT",tex,"TOPRIGHT",0,0)
            lines[4]:SetPoint("BOTTOMRIGHT",tex,"BOTTOMRIGHT",w,0)
        end
        return
    end
    local edge=tex.rraEdge
    if not edge then
        edge=parent:CreateTexture(nil,"OVERLAY",nil,5)
            edge:SetTexture("Interface\\AddOns\\RoddyTools\\Dot.tga")
            edge:SetVertexColor(0,0,0)
        tex.rraEdge=edge
    end
    tex.rraWidth=w
    edge:ClearAllPoints()
    edge:SetPoint("TOPLEFT",tex,"TOPLEFT",-w,w)
    edge:SetPoint("BOTTOMRIGHT",tex,"BOTTOMRIGHT",w,-w)
    edge:SetShown(w>0 and tex:IsShown())
end
local function showIndicator(tex,on)
    tex:SetShown(not not on)
    if tex.rraLines then
        for _,line in ipairs(tex.rraLines) do line:SetShown(on and tex.rraWidth>0 or false) end
    end
    if tex.rraEdge then tex.rraEdge:SetShown(on and tex.rraWidth>0 or false) end
end
local function displayThreat(t)
    if t.pet then return end
    local level=t.level
    -- Group threat is available independently of DUI's border switch.
    if not t.preview and (not t.unit or not UnitExists(t.unit)) then
        t.level=nil
        level=nil
    elseif not t.preview and UnitThreatSituation then
        local status=UnitThreatSituation(t.unit)
        if issecretvalue and issecretvalue(status) then
            level=nil
        elseif status==2 or status==3 then
            level="aggro"
        elseif level~="warn" then
            level=nil
        end
    end
    if test=="aggro" or test=="warn" then level=test end
    for _,k in ipairs(levels) do
        local dot=t[k]
        if dot then showIndicator(dot,dot.rraEnabled and k==level) end
    end
end
local function layoutThreat(t)
    for _,k in ipairs(levels) do
        local dot=t[k]
        if not dot then
            dot=t.holder:CreateTexture(nil,"OVERLAY",nil,7)
            dot:SetTexture("Interface\\AddOns\\RoddyTools\\Dot.tga")
            t[k]=dot
        end
        dot.rraEnabled=get(t.kind) and get(k.."On")
        local size=get(k.."Size")
        local point=get(k.."Point")
        dot:ClearAllPoints()
        dot:SetPoint(point,t.holder,point,get(k.."X"),get(k.."Y"))
        dot:SetSize(size,size)
        border(dot,t.holder,get(k.."Border"),true)
        local rgb=get(k.."Color")
        dot:SetVertexColor(rgb[1],rgb[2],rgb[3])
    end
    displayThreat(t)
end
-- One slot, First known missing buff wins. Unknown aura data is not a missing buff.
defaults.missingOn=true
defaults.missingPoint="RIGHT"
defaults.missingX=-2
defaults.missingY=0
defaults.missingBorder=1
defaults.missingSize=8
defaults.fortColor={0,1,0}
defaults.spiritColor={1,.5,0}
local names={}
local function buffName(id,fallback)
    if not names[id] then
        local n=C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
        if n then names[id]=n end
    end
    return names[id] or fallback
end
local function hasBuff(unit,id,name)
    if C_Secrets and C_Secrets.ShouldSpellAuraBeSecret and C_Secrets.ShouldSpellAuraBeSecret(id) then return nil end
    local aura=C_UnitAuras.GetAuraDataBySpellName(unit,buffName(id,name),"HELPFUL")
    if issecretvalue and issecretvalue(aura) then return nil end
    return aura~=nil
end
local function pair(u,a,an,b,bn)
    local first=hasBuff(u,a,an)
    if first then return true end
    local second=hasBuff(u,b,bn)
    if second then return true end
    if first==false and second==false then return false end
end
local buffs={"fort","spirit","custom1","custom2","custom3","custom4"}
local labels={"Fortitude","Spirit","Custom 1","Custom 2","Custom 3","Custom 4"}
local customColors={{.2,.8,1},{1,.35,.7},{1,.88,.2},{.65,.45,1}}
defaults.buffOrder="123456"
for i,k in ipairs(buffs) do
    defaults[k.."Enabled"]=true
    if i>2 then
        defaults[k.."ID"]=0
        defaults[k.."Color"]=customColors[i-2]
    end
end
local function order()
    local s=get("buffOrder")
    if type(s)~="string" or #s~=#buffs then return defaults.buffOrder end
    for i=1,#buffs do
        if not s:find(tostring(i),1,true) then return defaults.buffOrder end
    end
    return s
end
local function tracked()
    local list={}
    local s=order()
    for pos=1,#s do
        local k=buffs[tonumber(s:sub(pos,pos))]
        local id=k~="fort" and k~="spirit" and get(k.."ID") or 0
        if get(k.."Enabled") and (k=="fort" or k=="spirit" or id>0) then
            list[#list+1]={key=k,id=id}
        end
    end
    return list
end
local function missing(u,list)
    if not UnitIsVisible(u) or not UnitIsConnected(u) or UnitIsDeadOrGhost(u) or not UnitIsPlayer(u) then return end
    for _,entry in ipairs(list) do
        local k=entry.key
        local present
        if k=="fort" then present=pair(u,1243,"Power Word: Fortitude",21562,"Prayer of Fortitude")
        elseif k=="spirit" then present=pair(u,14752,"Divine Spirit",27681,"Prayer of Spirit")
        elseif buffName(entry.id) then present=hasBuff(u,entry.id) end
        if present==false then return k end
    end
end
local function checkMissing(t)
    local f=t.missing
    if not f then return end
    local which
    if t.watch and (t.preview or t.unit) then
        if test and t[test.."RGB"] then which=test
        elseif t.preview then which=t.tracked[1] and t.tracked[1].key
        else
            local ok,result=pcall(missing,t.unit,t.tracked)
            if ok then which=result end
        end
    end
    if which then
        local c=t[which.."RGB"]
        f:SetColorTexture(c[1],c[2],c[3],1)
        showIndicator(f,true)
    else showIndicator(f,false) end
end
local function layoutMissing(t)
    local f=t.missing or t.holder:CreateTexture(nil,"OVERLAY",nil,6)
    t.missing=f
    t.watch=get(t.kind) and get("missingOn")
    t.tracked=tracked()
    for _,k in ipairs(buffs) do t[k.."RGB"]=get(k.."Color") end
    local point=get("missingPoint")
    local size=get("missingSize")
    f:ClearAllPoints()
    f:SetPoint(point,t.holder,point,get("missingX"),get("missingY"))
    f:SetSize(size,size)
    border(f,t.holder,get("missingBorder"))
    checkMissing(t)
end
local function layout(n)
    return {elementWidth=n,elementHeight=n,elementSpacing=0,lineSpacing=0,layoutIndex=1}
end
local petCCSize=18
local function initPetCCButton(btn)
    btn:SetSize(petCCSize,petCCSize)
    btn:EnableMouse(false)
    if btn.SetMouseClickEnabled then btn:SetMouseClickEnabled(false) end
    if btn.SetMouseMotionEnabled then btn:SetMouseMotionEnabled(false) end
    local icon=btn:CreateTexture(nil,"ARTWORK")
    icon:SetAllPoints(btn)
    btn:SetIcon(icon)
    local swipe=CreateFrame("Cooldown",nil,btn,"CooldownFrameTemplate")
    swipe:SetAllPoints(icon)
    swipe:EnableMouse(false)
    swipe:SetDrawEdge(false)
    swipe:SetHideCountdownNumbers(true)
    btn:SetDurationCooldown(swipe)
end
local function setupPetCC(t)
    local c=t.petCC
    if not c then
        c=CreateFrame("AuraContainer",nil,t.holder,"CustomAuraContainerTemplate")
        c:Hide()
        t.petCC=c
    end
    c:EnableMouse(false)
    c:SetFrameLevel(t.holder:GetFrameLevel()+12)
    c:SetSize(petCCSize,petCCSize)
    c:SetPoint("CENTER",t.holder,"CENTER")
    c:SetFlowLayoutAnchorPoint("TOPLEFT")
    c:SetUnit(t.unit)
    -- Let the client filter restricted auras, including during combat.
    c:AddAuraGroup("cc","HARMFUL|CROWD_CONTROL",{
        maxFrameCount=1,layout=layout(petCCSize),initializeFrame=initPetCCButton,
    })
    t.petCCReady=true
    t.petCCUnit=t.unit
end
local function updatePetCC(t)
    if not t.pet or not t.unit or t.preview or not get("petCrowdControl") then
        if t.petCC then t.petCC:Hide() end
        t.petCCUnit=nil
        return
    end
    if not t.petCCReady then
        if InCombatLockdown() then pending=true;return end
        if not pcall(setupPetCC,t) then return end
    elseif t.petCCUnit~=t.unit then
        if not pcall(t.petCC.SetUnit,t.petCC,t.unit) then
            t.petCC:Hide()
            pending=true
            return
        end
        t.petCCUnit=t.unit
    end
    t.petCC:Show()
end
local function outline(slot,tex,parent)
    local ok,err=pcall(border,tex,parent,slot.border)
    if not ok then slot.edgeError=tostring(err) end
end
local function fill(f,slot)
    local texture=f:CreateTexture(nil,"OVERLAY")
    texture:SetAllPoints(f)
    texture:SetColorTexture(unpack(slot.rgb))
    slot.fills[#slot.fills+1]=texture
    slot.parents[texture]=f
    outline(slot,texture,f)
end
local function place(f,h,c)
    local anchor=c.point
    f:ClearAllPoints()
    f:SetSize(c.size,c.size)
    f:SetPoint(anchor,h,anchor,anchor:find("LEFT") and c.x or -c.x,anchor:find("TOP") and -c.y or c.y)
end
local function make(t,c)
    local slot={rgb=c.rgb,fills={},parents={},border=c.border}
    local h=t.holder
    local sample=CreateFrame("Frame",nil,h)
    sample:EnableMouse(false)
    sample:SetFrameLevel(h:GetFrameLevel()+10)
    fill(sample,slot)
    sample:Hide()
    slot.sample=sample
    return slot
end
local function buildLive(t,s,c)
    local f=CreateFrame("AuraContainer",nil,t.holder,"CustomAuraContainerTemplate")
    f:EnableMouse(false)
    f:SetFrameLevel(t.holder:GetFrameLevel()+9)
    f:SetFlowLayoutAnchorPoint("TOPLEFT")
    f:SetUnit(t.unit)
    place(f,t.holder,c)
    -- AuraContainer consumes a spell-ID set, not an ordered rank list.
    local allowed={}
    for _,id in ipairs(c.ids) do allowed[id]=true end
    f:AddAuraGroup("rra",c.mine and "HELPFUL|PLAYER" or "HELPFUL|!PLAYER",{
        candidateFilters={includeSpellIDs=allowed},maxFrameCount=1,layout=layout(c.size),
        initializeFrame=function(btn)
            btn:EnableMouse(false)
            if btn.SetMouseClickEnabled then btn:SetMouseClickEnabled(false) end
            if btn.SetMouseMotionEnabled then btn:SetMouseMotionEnabled(false) end
            local icon=btn:CreateTexture(nil,"ARTWORK")
            icon:SetAllPoints(btn)
            icon:SetAlpha(0)
            btn:SetIcon(icon)
            btn:SetSize(c.size,c.size)
            fill(btn,s)
        end
    })
    s.live=f
    s.active=true
end
local function visible(t)
    return t.unit and not t.preview and UnitIsVisible(t.unit) and true or false
end
-- Keep native containers for restricted auras. Failure in one container
-- must not prevent other slots or the independent readable-aura layer.
local function nativeCall(s,method,...)
    if not s.live or s.failed then return end
    local ok,err=pcall(method,s.live,...)
    if not ok then
        s.lastError=tostring(err)
        pending=true
        return false
    end
    return true
end
local function showLive(s,on)
    if s.live and s.active~=on then
        if nativeCall(s,s.live.SetAuraGroupMaxFrameCount,"rra",on and 1 or 0) then
            s.active=on
        end
    end
end
local byID={}
for _,id in ipairs(renew) do byID[id]=1 end
for _,id in ipairs(mend) do byID[id]=2 end
local function plain(x)
    if issecretvalue and issecretvalue(x) then return nil end
    return x
end
local function scan(t)
    local read=C_UnitAuras.GetAuraDataByIndex
    local rn=buffName(139,"Renew")
    local mn=buffName(401859,"Prayer of Mending")
    for j=1,255 do
        local a=plain(read(t.unit,j,"HELPFUL"))
        if not a then break end
        local k=byID[plain(a.spellId)]
        if not k then
            local n=plain(a.name)
            if n==rn then k=1 elseif n==mn then k=2 end
        end
        if k then
            local source=plain(a.sourceUnit)
            local mine=plain(a.isFromPlayerOrPlayerPet)
            if source=="player" then mine=true
            elseif source and source~="" and UnitExists(source) then
                mine=plain(UnitIsUnit(source,"player"))
            end
            if mine~=nil then t.found[k+(mine and 2 or 0)]=true end
        end
    end
end
local function sync(t)
    if t.preview then return end
    t.found=t.found or {}
    for i=1,4 do t.found[i]=false end
    local demo=test=="mine" or test=="other"
    t.readOK=false
    if t.unit and t.seen and not demo and C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        t.readOK=pcall(scan,t)
    end
    for i,s in pairs(t.slots) do
        local c=t.cfg[i]
        local enabled=c.on and t.unit and t.seen
        if not demo then s.sample:SetShown(not not (enabled and t.readOK and t.found[i])) end
        showLive(s,not not (c.on and t.unit and s.bound==t.unit))
    end
end
local function prepare(t,s,c)
    if not s.live then buildLive(t,s,c) end
    place(s.live,t.holder,c)
    if s.active~=true then
        s.live:SetAuraGroupMaxFrameCount("rra",1)
        s.active=true
    end
    s.live:SetAuraGroupLayout("rra",layout(c.size))
    if s.live:GetUnit()~=t.unit then s.live:SetUnit(t.unit)
    else s.live:UpdateAllAuras() end
    s.bound=t.unit
    for i,tex in ipairs(s.fills) do
        tex:SetColorTexture(unpack(c.rgb))
        if i>1 then outline(s,tex,s.parents[tex]) end
    end
end
local function update(t)
    if InCombatLockdown() then pending=true;return end
    if not t.pet then
        layoutThreat(t)
        layoutMissing(t)
    end
    local cfg=t.cfg
    t.seen=visible(t)
    for i,c in ipairs(cfg) do
        local s=t.slots[i]
        if c.on and (t.preview or t.unit) then
            if not s then s=make(t,c);t.slots[i]=s end
            s.rgb=c.rgb
            s.border=c.border
            outline(s,s.fills[1],s.sample)
            place(s.sample,t.holder,c)
            s.fills[1]:SetColorTexture(unpack(c.rgb))
            if not t.preview then
                local ok,err=pcall(prepare,t,s,c)
                s.failed=not ok
                if ok then s.lastError=nil else s.lastError=tostring(err) end
            end
            local preview=t.preview or test=="mine" or test=="other"
            s.sample:SetShown(preview and (test~="mine" or c.mine) and (test~="other" or not c.mine))
            if t.preview then showLive(s,false) end
        elseif s then
            s.sample:Hide()
            showLive(s,false)
        end
    end
    sync(t)
end
local function settings(kind)
    local cfg={}
    for i,a in ipairs(specs) do
        local k=a[1]
        local enabled
        if kind=="pet" then
            -- Player frames may already show our casts through DaylightUI.
            enabled=get(a[3]==renew and "petRenew" or "petMending")
        else
            enabled=get(kind) and get(k.."On")
        end
        cfg[i]={border=get(k.."Border"),ids=a[3],mine=a[4],on=enabled,size=get(k.."Size"),
            point=get(k.."Point"),rgb=get(k.."Color"),x=get(k.."X"),y=get(k.."Y")}
    end
    return cfg
end
defaults.debuffAnchor="ANCHOR_BOTTOMLEFT"
local anchors={
    ANCHOR_BOTTOMLEFT="Below left (Grid2)", ANCHOR_BOTTOM="Below icon",
    ANCHOR_TOP="Above icon (DUI)", ANCHOR_CURSOR="At cursor",
    ANCHOR_CURSOR_LEFT="Cursor left", ANCHOR_CURSOR_RIGHT="Cursor right",
}
local tipHandle,tipAnchor,tipGap
defaults.debuffGap=36
local tipButtons=setmetatable({},{__mode="k"})
local tipHooked,lastTip,placed=false,"none",0
local discovered,paintCalls=0,0
-- DaylightUI can create native aura buttons without replaying our painter.
-- Walk from the icon (or an overlay) up to its group debuff container.
local function findButton(owner)
    local child,button
    for i=1,6 do
        owner=plain(owner)
        if not owner then return end
        if owner.IsForbidden and owner:IsForbidden() then return end
        if tipButtons[owner] then return owner end
        local kind=plain(owner.dluiKind)
        if kind then
            if kind=="gdebuff" and child then
                local btn=button or child
                tipButtons[btn]=true
                discovered=discovered+1
                return btn
            end
            return
        end
        if owner.SetTooltipAnchorPoint then button=owner end
        child=owner
        owner=owner.GetParent and owner:GetParent()
    end
end
-- Some clients give the tooltip to the aura container instead of the icon.
local function hoveredDebuff(owner)
    if not GetMouseFoci then return end
    local focus=plain(GetMouseFoci())
    if not focus then return end
    for _,obj in ipairs(focus) do
        local btn=findButton(obj)
        if btn then
            if not owner or owner==UIParent then return btn end
            local parent=btn
            for i=1,4 do
                parent=parent.GetParent and plain(parent:GetParent())
                if not parent then break end
                if parent==owner then return btn end
            end
        end
    end
end
-- Avoid linking the tooltip layout to a client-managed aura button.
local function screenPoint(btn,tip,left)
    if not UIParent or not btn.GetBottom or not tip.GetEffectiveScale then return end
    local x
    if left then x=plain(btn:GetLeft()) else x=plain(btn:GetCenter()) end
    local y=plain(btn:GetBottom())
    if not x or not y then return end
    local scale=btn:GetEffectiveScale()/tip:GetEffectiveScale()
    return x*scale,y*scale
end
local matched,passes=0,0
local failures,paused=0,false
local function tipError(stage)
    failures=failures+1
    lastTip=stage
end
local function positionTip(tip)
    if tipAnchor~="ANCHOR_BOTTOMLEFT" and tipAnchor~="ANCHOR_BOTTOM" then return end
    if tip.IsForbidden and tip:IsForbidden() then return end
    if not tip:IsShown() or (InCombatLockdown() and tip.IsProtected and tip:IsProtected()) then return end
    local owner=tip:GetOwner()
    if issecretvalue and issecretvalue(owner) then return end
    local btn=findButton(owner) or hoveredDebuff(owner)
    if not btn then return end
    if InCombatLockdown() and btn.IsProtected and btn:IsProtected() then return end
    matched=matched+1
    local left=tipAnchor=="ANCHOR_BOTTOMLEFT"
    local point=left and "TOPRIGHT" or "TOP"
    local relative=left and "BOTTOMLEFT" or "BOTTOM"
    local gap=tipGap or defaults.debuffGap
    local target,dx,dy=btn,0,-gap
    local ok,sx,sy=pcall(screenPoint,btn,tip,left)
    if UIParent and btn.GetBottom and tip.GetEffectiveScale and (not ok or not sx or not sy) then return end
    if ok and sx and sy then
        target,relative,dx,dy=UIParent,"BOTTOMLEFT",sx,sy-gap
    end
    -- Leave multi-point layouts and restricted coordinates to the client.
    local n=tip:GetNumPoints()
    if n>1 then return end
    local p,obj,r,x,y
    if n==1 then
        p,obj,r,x,y=tip:GetPoint(1)
        if issecretvalue and (issecretvalue(p) or issecretvalue(obj) or issecretvalue(r)
            or issecretvalue(x) or issecretvalue(y)) then return end
        if obj==target and p==point and r==relative and x and y
            and math.abs(x-dx)<.5 and math.abs(y-dy)<.5 then return end
    end
    if p then tip:ClearAllPoints() end
    local success,result=pcall(tip.SetPoint,tip,point,target,relative,dx,dy)
    if not success or result==false then
        paused=true
        tipError("SetPoint")
        if p then pcall(tip.SetPoint,tip,p,obj,r,x,y) end
        return
    end
    placed=placed+1
    lastTip=target==UIParent and "screen" or "icon"
end
local function tryTip(tip)
    if paused then return end
    if not pcall(positionTip,tip) then
        paused=true
        tipError("position")
    end
end
local function hookTips()
    if tipHooked or not GameTooltip then return end
    -- Never stack hooks if the client refuses the second script.
    tipHooked=true
    GameTooltip:HookScript("OnShow",function(tip)
        paused=false
        tryTip(tip)
        -- Allow the normal tooltip layout to finish, then recheck the current owner.
        if C_Timer then C_Timer.After(0,function() tryTip(tip) end) end
    end)
    -- A visible tooltip can change owner or get re-anchored without a new OnShow.
    local elapsed=0
    GameTooltip:HookScript("OnUpdate",function(tip,dt)
        elapsed=elapsed+dt
        if elapsed<.08 then return end
        elapsed=0
        tryTip(tip)
    end)
end
local reapplyTips=false
local function writeAnchor(btn)
    if btn.IsForbidden and btn:IsForbidden() then return end
    if not btn.SetTooltipAnchorPoint then return end
    local below=tipAnchor=="ANCHOR_BOTTOM" or tipAnchor=="ANCHOR_BOTTOMLEFT"
    local ok,result=pcall(btn.SetTooltipAnchorPoint,btn,tipAnchor,0,below and -tipGap or 0)
    if not ok or result==false then
        -- Some clients only support the single-argument Grid2 call.
        if btn:SetTooltipAnchorPoint(tipAnchor)==false then tipError("anchor") end
    end
end
local function applyAnchor(btn)
    if InCombatLockdown() then pending=true;reapplyTips=true;return end
    if not pcall(writeAnchor,btn) then tipError("anchor") end
end
-- Reach native buttons even when DaylightUI never reports an aura paint.
local scan={frames=0,containers=0,buttons=0,errors=0}
local function scanChildren(parent,depth)
    if not parent.GetChildren or (parent.IsForbidden and parent:IsForbidden()) then return end
    for _,child in ipairs({parent:GetChildren()}) do
        if plain(child) and not (child.IsForbidden and child:IsForbidden()) then
            if depth==0 then
                if plain(child.dluiKind)=="gdebuff" then
                    scan.containers=scan.containers+1
                    scanChildren(child,1)
                end
            elseif child.SetTooltipAnchorPoint then
                scan.buttons=scan.buttons+1
                tipButtons[child]=true
                applyAnchor(child)
            elseif depth<3 and not plain(child.dluiKind) then
                scanChildren(child,depth+1)
            end
        end
    end
end
local function framePath(obj)
    local names={}
    for i=1,5 do
        if not plain(obj) or obj==UIParent then break end
        if obj.IsForbidden and obj:IsForbidden() then return "restricted" end
        names[i]=plain(obj.dluiKind) or (tiles[obj] and tiles[obj].kind)
            or (obj.GetObjectType and plain(obj:GetObjectType())) or "?"
        obj=obj.GetParent and obj:GetParent()
    end
    return names[1] and table.concat(names,"/") or "-"
end
local function inspectTip()
    local focus=GetMouseFoci and plain(GetMouseFoci())
    say("shown="..tostring(GameTooltip:IsShown()).." owner="..framePath(GameTooltip:GetOwner()).." mouse="..framePath(focus and focus[1]))
end
local function scanTips()
    if not tipAnchor or InCombatLockdown() then return end
    scan.frames,scan.containers,scan.buttons,scan.errors=0,0,0,0
    for frame,t in pairs(tiles) do
        if not t.preview and not t.pet then
            scan.frames=scan.frames+1
            if not pcall(scanChildren,frame,0) then scan.errors=scan.errors+1 end
        end
    end
end
local function registerTip(btn,_,info)
    paintCalls=paintCalls+1
    if not info or not info.tile or info.frame~="gdebuff" or info.helpful then return end
    if not btn then return end
    tipButtons[btn]=true
    applyAnchor(btn)
end
local function paintTip(...)
    if not pcall(registerTip,...) then tipError("paint") end
end
local function configureTips()
    if InCombatLockdown() then pending=true;return end
    local anchor=get("debuffAnchor")
    if not anchors[anchor] then anchor=defaults.debuffAnchor end
    hookTips()
    local gap=tonumber(get("debuffGap"))
    if not gap or gap~=gap then gap=defaults.debuffGap end
    gap=math.max(0,math.min(160,gap))
    if not reapplyTips and tipHandle and tipAnchor==anchor and tipGap==gap then return end
    tipGap=gap
    tipAnchor=anchor
    scanTips()
    local me=api.For and api.For(key)
    if not me or not me.Paint or not api.Off then return end
    -- Registering again replays DaylightUI's painter on already-created icons.
    reapplyTips=false
    if tipHandle then api.Off(tipHandle);tipHandle=nil end
    tipHandle=me.Paint("aura",paintTip)
end
local function setTips()
    if not pcall(configureTips) then tipError("setup") end
end
local queued,worldPass=false,false
local function restoreTips()
    reapplyTips=true
    paused=false
    setTips()
    if not reapplyTips and GameTooltip then tryTip(GameTooltip) end
end
-- Coalesce the frame events for a whole raid into one pass. Keep the
-- painter installed during roster changes to avoid triggering more restyles.
local function scheduleTips(world)
    if not C_Timer then return end
    worldPass=worldPass or world
    if queued then return end
    queued=true
    C_Timer.After(world and 1 or .35,function()
        local replay=worldPass
        worldPass=false
        if InCombatLockdown() then
            pending=true
            reapplyTips=true
        else
            passes=passes+1
            if replay or not next(tipButtons) then
                restoreTips()
            else
                for btn in pairs(tipButtons) do applyAnchor(btn) end
                scanTips()
                if GameTooltip then tryTip(GameTooltip) end
            end
        end
        queued=false
    end)
end
local function refresh()
    if not started then return end
    if ns.targetRange then ns.targetRange.refresh() end
    if ns.gearScore then ns.gearScore.refresh() end
    if ns.buffCancel then ns.buffCancel.refresh() end
    if InCombatLockdown() then pending=true;return end
    pending=false
    setTips()
    local cfg={raid=settings("raid"),party=settings("party"),pet=settings("pet")}
    for _,t in pairs(tiles) do
        t.cfg=cfg[t.pet and "pet" or t.kind]
        updatePetCC(t)
        update(t)
    end
end
local function updateDeathLabel(frame,t)
    if t.kind~="raid" or not t.unit or t.preview or not get("raidDeadLabel")
        or plain(UnitExists(t.unit))==false then
        if t.deadLabel then t.deadLabel:Hide() end
        return
    end
    if not t.deadLabel then
        -- DUI attaches an unprotected holder even on secure raid tiles.
        local badge=CreateFrame("Frame",nil,t.holder)
        badge:SetFrameLevel(t.holder:GetFrameLevel()+12)
        badge:SetPoint("CENTER")
        badge:SetSize(38,16)
        if badge.SetIgnoreParentAlpha then badge:SetIgnoreParentAlpha(true) end
        local bg=badge:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(.15,.03,.03,.96)
        local text=badge:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        text:SetPoint("CENTER")
        text:SetText("DEAD")
        text:SetTextColor(1,.93,.91)
        t.deadLabel=badge
    end
    local badge=t.deadLabel
    local dead=UnitIsDeadOrGhost and UnitIsDeadOrGhost(t.unit)
    local readable=plain(dead)
    if (UnitIsConnected and plain(UnitIsConnected(t.unit))==false)
        or (UnitIsFeignDeath and plain(UnitIsFeignDeath(t.unit))==true) then
        badge:Hide()
    elseif readable==nil and badge.SetAlphaFromBoolean and issecretvalue and issecretvalue(dead) then
        -- Let the client apply a restricted flag directly to the overlay's alpha.
        badge:SetAlphaFromBoolean(dead,1,0)
        badge:Show()
    else
        if readable==nil then
            local state=api.FrameState and plain(api.FrameState(frame))
            readable=state=="dead" or state=="ghost"
        end
        badge:SetAlpha(1)
        badge:SetShown(readable==true)
    end
end

local function bind(kind,frame,unit,preview)
    local pet=kind=="partypet" or kind=="raidpet" or (kind=="unit" and unit=="pet")
    if not pet and kind~="raid" and kind~="party" then return end
    if not pet and not preview then scheduleTips(false) end
    local t=tiles[frame] or {slots={}}
    tiles[frame]=t
    if unit~=t.unit or preview~=t.preview then
        t.level=nil
        if ns.gearScore then ns.gearScore.clearFrame(frame) end
    end
    t.kind,t.unit,t.preview=kind,unit,preview
    if not t.holder then t.holder=api.Attach(frame) end
    if not t.holder then tiles[frame]=nil;return end
    t.pet=pet
    updateDeathLabel(frame,t)
    updatePetCC(t)
    t.cfg=settings(pet and "pet" or kind)
    if InCombatLockdown() then
        pending=true
        displayThreat(t)
        checkMissing(t)
        t.seen=visible(t)
        for i,s in pairs(t.slots) do
            if s.live and unit and not preview and unit~=s.bound then
                if nativeCall(s,s.live.SetUnit,unit) then s.bound=unit end
            end
        end
        sync(t)
    else update(t) end
end
local function toggle(mode)
    if InCombatLockdown() then say("Test unavailable in combat.");return end
    if test==mode then test=false else test=mode end
    refresh()
    say(test and "Test active. Use /roddy off to stop." or "Test off.")
end
local frameDisplay={label="Party and raid frames",tab="Overview",items={
    {type="toggle",key="raid",label="Raid frames",desc="Applies to Raid 10, 20 and 40."},
    {type="toggle",key="party",label="Party frames",desc="Show enabled indicators on Daylight UI party frames, independently of raid frames."},
    {type="toggle",key="raidDeadLabel",label="Dead label on raid frames",desc="Show DEAD in the center of a raid tile when the player is dead or has released."},
}}
local petDisplay={label="Pet frames",items={
    {type="toggle",key="petRenew",label="Renew on pets",desc="Show your own and other priests’ Renew on DaylightUI pet, party pet and raid pet frames. Uses My Renew and Other Renew styles independently of player frame toggles."},
    {type="toggle",key="petMending",label="Mending on pets",desc="Show your own and other priests’ Prayer of Mending on enabled DaylightUI pet, party pet and raid pet frames. Uses each caster’s square style independently of player frame toggles."},
    {type="toggle",key="petCrowdControl",label="Crowd control on pets",desc="Show a crowd control icon and cooldown in the center of DaylightUI pet, party pet and raid pet frames."},
}}
local debuffTooltips={label="Debuff tooltips",tab="Tooltips",items={
    {type="dropdown",key="debuffAnchor",label="Debuff tooltip position",values=anchors,
     desc="Party and raid debuffs only. Enable Debuff tooltip on hover in DUI. Locked icons update after combat."},
    {type="slider",key="debuffGap",label="Debuff tooltip gap",min=0,max=160,step=1,desc="Extra space below the icon for Below left and Below icon."},
}}
local healingPreview={label="Healing previews",tab="Healing",items={
    {type="button",label="Test other priests",desc="Preview another priest’s Renew and Prayer of Mending. Click again to stop.",func=function() toggle("other") end},
    {type="button",label="Test my spells",desc="Preview your own Renew and Prayer of Mending. Click again to stop.",func=function() toggle("mine") end},
    {type="button",label="End test",desc="Return all indicators to live group data.",func=function() toggle(false) end},
}}
for _,a in ipairs(specs) do
    local k=a[1]
    defaults[k.."On"]=not a[4]
    defaults[k.."Color"]=a[7]
    defaults[k.."Point"]=a[5]
    defaults[k.."X"]=a[6]
    defaults[k.."Y"]=2
    defaults[k.."Border"]=1
    defaults[k.."Size"]=8
    healingGroups[#healingGroups+1]={label=a[2],items={
        {type="toggle",key=k.."On",label="Show square",desc=a[4] and "Leave off if Daylight UI already shows your spell." or "Only spells cast by someone else."},
        {type="color",key=k.."Color",label="Color",desc="Choose the square color for this spell and caster."},
        {type="dropdown",key=k.."Point",label="Corner",desc="Anchor the square to this corner of each unit frame.",values=points},
        {type="slider",key=k.."Border",label="Black border",desc="Set the thickness of the dark outline around the indicator. Set to 0 to hide it.",min=0,max=4,step=1},
        {type="slider",key=k.."Size",label="Size",desc="Set the width and height of this spell square.",min=2,max=32,step=1},
        {type="slider",key=k.."X",label="X inward",desc="Move horizontally from the chosen corner toward the center. Negative values move outward.",min=-40,max=100,step=1},
        {type="slider",key=k.."Y",label="Y inward",desc="Move vertically from the chosen corner toward the center. Negative values move outward.",min=-40,max=100,step=1},
    }}
end
for _,k in ipairs(levels) do
    local red=k=="aggro"
    defaults[k.."On"]=red
    defaults[k.."Color"]=red and {1,0,0} or {1,.5,0}
    defaults[k.."Border"]=1
    defaults[k.."Size"]=9
    defaults[k.."Point"]="BOTTOM"
    defaults[k.."X"]=0
    defaults[k.."Y"]=3
    local mode=k
    threatGroups[#threatGroups+1]={label=red and "Aggro" or "Threat warning",tab="Threat",items={
        {type="toggle",key=k.."On",label="Show dot",desc=red and "Reads unit threat directly. Turn off Aggro colors in DUI to hide its border." or "Only when DUI reports a warning. DUI normally warns on your own frames only."},
        {type="color",key=k.."Color",label="Dot color",desc="Choose the color for this threat level."},
        {type="dropdown",key=k.."Point",label="Position",desc="Choose the anchor on the unit frame. Fine-tune it with the X and Y offsets.",values=threatPoints},
        {type="slider",key=k.."Border",label="Black border",desc="Set the thickness of the dark outline around the indicator. Set to 0 to hide it.",min=0,max=4,step=1},
        {type="slider",key=k.."Size",label="Dot size",desc="Adjust the diameter of this threat indicator.",min=3,max=32,step=1},
        {type="slider",key=k.."X",label="X (right +)",desc="Move right with positive values or left with negative values.",min=-100,max=100,step=1},
        {type="slider",key=k.."Y",label="Y (up +)",desc="Move up with positive values or down with negative values.",min=-100,max=100,step=1},
        {type="button",label=red and "Test aggro" or "Test warning",desc="Preview the enabled dot without generating threat. Click again to stop.",func=function() toggle(mode) end},
    }}
end
local missingDisplay={label="Missing-buff square",items={
    {type="toggle",key="missingOn",label="Show missing buffs",desc="Show one square for the first missing buff in priority order. Any caster counts."},
    {type="dropdown",key="missingPoint",label="Position",desc="Choose the anchor on the unit frame. Fine-tune it with the X and Y offsets.",values=threatPoints},
    {type="slider",key="missingBorder",label="Black border",desc="Set the thickness of the dark outline around the indicator. Set to 0 to hide it.",min=0,max=4,step=1},
    {type="slider",key="missingSize",label="Square size",desc="Set the size of the shared square for all missing buffs.",min=2,max=32,step=1},
    {type="slider",key="missingX",label="X (right +)",desc="Move right with positive values or left with negative values.",min=-100,max=100,step=1},
    {type="slider",key="missingY",label="Y (up +)",desc="Move up with positive values or down with negative values.",min=-100,max=100,step=1},
}}
local function buildPriority(row)
    local rows={}
    local function save(path,value)
        if InCombatLockdown() then say("Change buff settings outside combat.");return end
        api.For(key).Set(scope,path,value)
        api.RefreshOptions()
    end
    local function move(index,delta)
        local s=order()
        local pos=s:find(tostring(index),1,true)
        local dest=pos+delta
        if dest<1 or dest>#s then return end
        local left=math.min(pos,dest)
        save("buffOrder",s:sub(1,left-1)..s:sub(left,left+1):reverse()..s:sub(left+2))
    end
    for i,k in ipairs(buffs) do
        local r=CreateFrame("Frame",nil,row)
        rows[i]=r
        r:SetHeight(38)
        local function anchor(w,x)
            local side=x<0 and "RIGHT" or "LEFT"
            w:SetPoint(side,r,side,x,0)
            return w
        end
        local function button(x,text,desc,fn)
            local b=anchor(api.Button(r,text,25),x)
            b:SetWidth(58)
            b:SetScript("OnClick",fn)
            ns.tip(b,text,desc)
        end
        local sw=anchor(api.Switch(r),0)
        sw:SetScript("OnClick",function() save(k.."Enabled",not get(k.."Enabled")) end)
        ns.tip(sw,labels[i],"Pause this check without losing its color, spell or priority.")
        local chip=anchor(r:CreateTexture(nil,"ARTWORK"),44)
        chip:SetSize(12,12)
        local title=anchor(api.Text(r,"body","LEFT"),66)
        title:SetWordWrap(false)
        title:SetPoint("RIGHT",r,"RIGHT",i>2 and -408 or -200,0)
        local box
        if i>2 then
            box=anchor(api.Input(r,{numeric=true,maxLetters=10,hint="Spell ID",height=25}),-294)
            box:SetWidth(104)
            ns.tip(box,"Buff spell ID","Enter the ID of the helpful aura. Any caster counts. Press Enter or Save to apply.")
            local function apply()
                local id=tonumber(box:GetText())
                if not id or id<1 or id>2147483647 or not buffName(id) then
                    say("Unknown spell. Enter a valid buff spell ID.");return
                end
                box:ClearFocus()
                save(k.."ID",id)
            end
            box:SetScript("OnEnterPressed",apply)
            button(-230,"Save","Track this spell by its localized buff name on all enabled frames.",apply)
            button(-166,"Clear","Remove the spell from this slot. Keep its color and priority.",function()
                box:ClearFocus()
                save(k.."ID",0)
            end)
        end
        button(-102,"Test","Preview this color on enabled frames. Click again to stop.",function() toggle(k) end)
        local function arrow(x,text,delta)
            local b=anchor(api.Button(r,text,25),x)
            b:SetWidth(46)
            b:SetScript("OnClick",function() move(i,delta) end)
            ns.tip(b,text,"Move this buff one place. The first missing buff sets the square color.")
            return b
        end
        local up,down=arrow(-52,"Up",-1),arrow(-1,"Down",1)
        function r.fill(pos)
            r:ClearAllPoints()
            local y=-4-(pos-1)*38
            r:SetPoint("TOPLEFT",row,"TOPLEFT",16,y)
            r:SetPoint("TOPRIGHT",row,"TOPRIGHT",-16,y)
            up:SetShown(pos>1)
            down:SetShown(pos<#buffs)
            sw.SetOn(get(k.."Enabled"))
            local c=get(k.."Color")
            chip:SetColorTexture(c[1],c[2],c[3],1)
            local text=labels[i]
            if box then
                local id=get(k.."ID")
                if not box:HasFocus() then box:SetText(id>0 and tostring(id) or "") end
                if id>0 then text=text.." · "..(buffName(id) or tostring(id)) end
            end
            title:SetText(text)
        end
    end
    function row.fill()
        local s=order()
        for pos=1,#s do rows[tonumber(s:sub(pos,pos))].fill(pos) end
    end
    row.fill()
end
local priority={label="Buff priority",tab="Missing Buffs",wide=true,items={{
    type="custom",label="Tracked buffs",height=function() return 8+38*#buffs end,
    build=buildPriority,update=function(row) row.fill() end,
}}}
local palette={label="Indicator colors",items={}}
for i,k in ipairs(buffs) do
    palette.items[i]={type="color",key=k.."Color",label=labels[i],
        desc="Square color when "..labels[i].." is the first missing buff. The color follows the buff when reordered."}
end
local function start()
    if started then refresh();return end
    started=true
    if ns.travel then ns.travel.start(key,get) end
    if ns.targetRange then ns.targetRange.start(get) end
    if ns.gearScore then ns.gearScore.start(tiles,say,key,get) end
    if ns.auctionHistory then ns.auctionHistory.start() end
    if ns.buffCancel then ns.buffCancel.start(get) end
    if ns.startUpdateNotice then ns.startUpdateNotice(say) end
    setTips()
    api.On("FrameMade",bind,key)
    api.On("FrameUnitChanged",bind,key)
    api.On("FrameStyled",bind,key)
    api.On("FrameRemoved",function(_,frame)
        local t=tiles[frame]
        if t then
            if ns.gearScore then ns.gearScore.clearFrame(frame) end
            t.unit=nil;t.preview=false;t.seen=false;t.level=nil
            updateDeathLabel(frame,t)
            updatePetCC(t)
            if t.missing then showIndicator(t.missing,false) end
            for _,k in ipairs(levels) do if t[k] then showIndicator(t[k],false) end end
            for _,s in pairs(t.slots) do s.sample:Hide();showLive(s,false) end
        end
    end,key)
    api.On("FrameThreat",function(kind,frame,unit,level)
        local t=tiles[frame]
        if not t or t.kind~=kind or (unit and t.unit and unit~=t.unit) then return end
        t.level=level
        displayThreat(t)
    end,key)
    local driver=CreateFrame("Frame")
    driver:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    driver:RegisterEvent("UNIT_THREAT_SITUATION_UPDATE")
    driver:RegisterEvent("UNIT_PET")
    driver:RegisterEvent("UNIT_AURA")
    driver:RegisterEvent("UNIT_FLAGS")
    driver:RegisterEvent("UNIT_CONNECTION")
    driver:RegisterEvent("GROUP_ROSTER_UPDATE")
    driver:RegisterEvent("PLAYER_REGEN_ENABLED")
    driver:RegisterEvent("PLAYER_REGEN_DISABLED")
    driver:RegisterEvent("PLAYER_ENTERING_WORLD")
    if C_RestrictedActions and Enum and Enum.AddOnRestrictionType then
        driver:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    end
    driver:SetScript("OnEvent",function(_,event,u)
        if ns.buffCancel and ((event=="UNIT_AURA" and u=="player")
            or event=="ADDON_RESTRICTION_STATE_CHANGED" or event=="PLAYER_ENTERING_WORLD"
            or event=="PLAYER_REGEN_ENABLED") then
            ns.buffCancel.schedule()
        end
        if event=="ADDON_RESTRICTION_STATE_CHANGED" then return end
        if event=="PLAYER_ENTERING_WORLD" and C_Timer then
            -- Allow login, /reload and zoning layouts to finish first.
            scheduleTips(true)
        elseif event=="GROUP_ROSTER_UPDATE" then
            scheduleTips(false)
        end
        if event=="UNIT_PET" then
            for _,t in pairs(tiles) do
                if t.pet then t.buffDirty=true end
            end
            return
        end
        if event=="UNIT_THREAT_SITUATION_UPDATE" or event=="ZONE_CHANGED_NEW_AREA" then
            for _,t in pairs(tiles) do
                if t.unit and not t.preview and (event=="ZONE_CHANGED_NEW_AREA" or not u or u==t.unit
                    or plain(UnitIsUnit(u,t.unit))) then displayThreat(t) end
            end
            return
        end
        if event=="GROUP_ROSTER_UPDATE" or u and (event=="UNIT_AURA" or event=="UNIT_FLAGS" or event=="UNIT_CONNECTION") then
            for _,t in pairs(tiles) do
                if t.unit and not t.preview and (event=="GROUP_ROSTER_UPDATE" or u==t.unit or plain(UnitIsUnit(u,t.unit))) then
                    t.buffDirty=true
                    if event=="GROUP_ROSTER_UPDATE" or event=="UNIT_CONNECTION" then displayThreat(t) end
                end
            end
            return
        end
        if event=="PLAYER_REGEN_DISABLED" then
            for _,t in pairs(tiles) do t.buffDirty=true end
            pending=true
            if test then
                test=false;pending=true
                for _,t in pairs(tiles) do
                    displayThreat(t)
                    checkMissing(t)
                    for i,s in pairs(t.slots) do
                        s.sample:Hide()
                        showLive(s,not not (t.cfg[i].on and t.unit and s.bound==t.unit))
                    end
                end
            end
            for _,t in pairs(tiles) do
                if t.unit and not t.preview then
                    t.seen=visible(t)
                    sync(t)
                    checkMissing(t)
                    displayThreat(t)
                end
            end
        elseif pending or event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_REGEN_ENABLED" then refresh() end
    end)
    local elapsed=0
    driver:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed<.25 then return end
        elapsed=0
        for frame,t in pairs(tiles) do
            updateDeathLabel(frame,t)
            if t.unit and not t.preview then
                local seen=visible(t)
                if t.buffDirty or seen~=t.seen then
                    t.buffDirty=nil;t.seen=seen;checkMissing(t);sync(t)
                end
            end
        end
    end)
end
local function legendColor(key,text)
    local rgb=get(key.."Color")
    return ("|cff%02x%02x%02x%s|r"):format(
        math.floor(rgb[1]*255+.5),math.floor(rgb[2]*255+.5),math.floor(rgb[3]*255+.5),text)
end
local indicatorKey={label="Indicator key",desc="Turn on Test frame at the top of the page to see enabled indicators in your raid layout.",items={
    {type="text",label=function()
        return "Renew · "..legendColor("myRenew","Yours").." · "..legendColor("otherRenew","Other priest")
    end},
    {type="text",label=function()
        return "Prayer of Mending · "..legendColor("myMending","Yours").." · "..legendColor("otherMending","Other priest")
    end},
    {type="text",label="Missing buff · The square uses the color of the first missing buff on your list."},
}}
local raidGroups={frameDisplay,indicatorKey,petDisplay}
raidGroups[#raidGroups+1]=healingPreview
for _,group in ipairs(healingGroups) do raidGroups[#raidGroups+1]=group end
raidGroups[#raidGroups+1]=priority
raidGroups[#raidGroups+1]=missingDisplay
raidGroups[#raidGroups+1]=palette
for _,group in ipairs(threatGroups) do raidGroups[#raidGroups+1]=group end
if ns.gearScore then
    raidGroups[#raidGroups+1]={label="Raid scores",tab="GearScore",items={
        {type="button",label="Show raid GearScore",desc="Start a 60-second display outside combat. Only the last raid average stays visible in combat. Click again to hide.",func=ns.gearScore.toggle},
    }}
    raidGroups[#raidGroups+1]=ns.gearScore.averageGroup
    raidGroups[#raidGroups+1]=ns.gearScore.colorGroup
end
raidGroups[#raidGroups+1]=debuffTooltips
for _,group in ipairs(ns.framePresets or {}) do raidGroups[#raidGroups+1]=group end

local playerBuffs={label="Player buffs",items={
    {type="toggle",key="rightClickPlayerBuffs",label="Right-click to cancel player buffs",
     desc="Right-click a removable buff in the aura row attached to your player frame. Changes take effect when the game unlocks the aura buttons."},
}}
local qolGroups={}
if ns.stockGroup then qolGroups[#qolGroups+1]=ns.stockGroup end
qolGroups[#qolGroups+1]=playerBuffs

dui:RegisterModule(scope,{plugin=key,label="Roddy Tools",defaults=defaults,
    options={pages={
        {id="main",label="Raid Indicators",desc="Settings for party, raid, and pet frames.",preview={"raid"},groups=raidGroups},
        {id="stock",label="Quality of Life",groups=qolGroups},
        ns.travel and ns.travel.page,
        ns.targetRange and ns.targetRange.page,
    }},
    OnEnable=start,OnSettingChanged=refresh,OnSettingsChanged=refresh,OnStyleChanged=refresh})
SLASH_RODDYSTOCK1="/rstock"
local function openStock()
    if not InCombatLockdown() then api.OpenOptions(scope..".stock") end
end

SlashCmdList.RODDYSTOCK=openStock
SLASH_RODDYRAIDAURAS1="/roddy"
SLASH_RODDYRAIDAURAS2="/rra"
SlashCmdList.RODDYRAIDAURAS=function(msg)
    msg=(msg or ""):match("^%s*(.-)%s*$"):lower()
    if msg=="gs check" and ns.gearScore then ns.gearScore.status()
    elseif (msg=="gs" or msg=="gearscore") and ns.gearScore then ns.gearScore.toggle()
    elseif msg=="transport" and ns.travel then ns.travel.demo()
    elseif msg=="transport reset" and ns.travel then ns.travel.reset()
    elseif msg=="range" and ns.targetRange then
        if not InCombatLockdown() then api.OpenOptions(scope..".range") end
    elseif msg=="stock" then
        openStock()
    elseif msg=="buffs check" and ns.buffCancel then
        ns.buffCancel.status(say)
    elseif msg=="all" then
        if InCombatLockdown() then say("Use /roddy all outside combat.");return end
        local me=api.For(key)
        test=false
        for _,k in ipairs({"party","raid","myRenewOn","myMendingOn","otherRenewOn","otherMendingOn"}) do
            me.Set(scope,k,true)
        end
        refresh()
        say("Party and raid indicators enabled. Use /roddy check to inspect.")
    elseif msg=="tips reset" then
        restoreTips()
        say(reapplyTips and "Tooltip refresh pending." or "Reapplied tooltip settings.")
    elseif msg=="tips probe" then
        say("Hover a group debuff now. Checking in 3 seconds.")
        C_Timer.After(3,function()
            if not pcall(inspectTip) then say("Tooltip inspection unavailable.") end
            SlashCmdList.RODDYRAIDAURAS("tips")
        end)
    elseif msg=="tips" then
        scanTips()
        say("frames="..scan.frames.." containers="..scan.containers.." native="..scan.buttons.." errors="..scan.errors.." painter="..tostring(not not tipHandle).." combat="..tostring(not not InCombatLockdown()))
        local count=0
        for _ in pairs(tipButtons) do count=count+1 end
        say("4.7.6 "..tostring(tipAnchor).." gap="..tostring(tipGap).." buttons="..count.." hover="..discovered.." paints="..paintCalls.." passes="..passes.." matched="..matched.." placed="..placed.." failures="..failures.." last="..lastTip)
    elseif msg=="check" then
        local n=0
        local flags={}
        for _,a in ipairs(specs) do flags[#flags+1]=a[1].."="..tostring(get(a[1].."On")) end
        say("4.7.6 petRenew="..tostring(get("petRenew")).." petMending="..tostring(get("petMending")).." combat="..tostring(not not InCombatLockdown()).." party="..tostring(get("party")).." raid="..tostring(get("raid")).." "..table.concat(flags," "))
        for _,t in pairs(tiles) do
            if t.unit and not t.preview and t.holder:IsVisible() and (not UnitExists("target") or plain(UnitIsUnit(t.unit,"target")) or plain(UnitIsUnit(t.unit,"player"))) then
                n=n+1
                local info={}
                for i,a in ipairs(specs) do
                    if t.found and t.found[i] then info[#info+1]=a[1] end
                    local slot=t.slots[i]
                    if t.cfg[i].on then
                        local state=not slot and "not-built" or slot.lastError and "error" or slot.active and "on" or "off"
                        info[#info+1]=a[1].."="..state
                        if slot then
                            info[#info+1]="built="..(#slot.fills-1)
                            if slot.edgeError then say(a[1].." border "..slot.edgeError:sub(1,100)) end
                        end
                        if slot and slot.lastError then say(a[1].." "..slot.lastError:sub(1,140)) end
                    end
                end
                say(t.kind.." "..t.unit.." visible="..tostring(t.seen).." scan="..tostring(t.readOK).." "..table.concat(info," "))
            end
        end
        if n==0 then say("No matching live DUI party, raid or pet frame. Clear target and retry.") end
    elseif msg=="fort" or msg=="spirit" then toggle(msg)
    elseif msg=="test" then toggle("other")
    elseif msg=="aggro" or msg=="warn" then toggle(msg)
    elseif msg=="mine" then toggle("mine")
    elseif msg=="off" then toggle(false)
    elseif not InCombatLockdown() then api.OpenOptions(scope..".main") end
end
