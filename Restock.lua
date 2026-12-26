local addon,ns=...
local api=DaylightUI.API
local db,visit,redraw,linkBox
local function say(s) print("|cff68e8ceRoddy Tools|r  "..s) end
local function count(id) return C_Item.GetItemCount(id,false,false,false,false) end
local function name(id)
    return C_Item.GetItemNameByID(id) or ("Item #"..id)
end
local function itemID(text)
    return tonumber(text:match("|Hitem:(%d+)") or text:match("^%s*(%d+)%s*$"))
end
local function money(c)
    return ("%dg %ds %dc"):format(math.floor(c/10000),math.floor(c/100)%100,c%100)
end
local function finish()
    local v=visit
    visit=nil
    if not v or not db.chat then return end
    local lines={}
    for _,id in ipairs(v.order) do
        if v.bought[id] then lines[#lines+1]=v.bought[id].." x "..name(id) end
    end
    if #lines>0 then say(table.concat(lines,", ").."  ("..money(v.spent)..")") end
    if v.wait then say("Last purchase unconfirmed. Check your bags.") end
end
local function changed()
    finish()
    if redraw then redraw() end
end
local function step(v)
    if visit~=v then return end
    if not db.on or InCombatLockdown() or IsShiftKeyDown() or GetTime()>v.untilTime then finish();return end
    local function later(delay) C_Timer.After(delay,function() step(v) end) end
    -- Wait for the bag delta. Never retry an unconfirmed buy.
    if v.wait then
        local w=v.wait
        local gain=count(w.id)-w.before
        if gain<w.qty then
            if GetTime()-w.time<2.5 then later(.15) else finish() end
            return
        end
        v.wait=nil
        v.bought[w.id]=(v.bought[w.id] or 0)+w.qty
        v.spent=v.spent+w.cost
        if redraw then redraw() end
    end
    local offers={}
    local loading=false
    for i=1,GetMerchantNumItems() do
        local info=C_MerchantFrame.GetItemInfo(i)
        local link=GetMerchantItemLink(i)
        local id=link and itemID(link)
        if not info or not link then loading=true end
        if id and info and info.price and info.price>0 and not info.hasExtendedCost
            and not info.currencyID and info.isPurchasable~=false and info.numAvailable~=0
            and (not GetMerchantItemCostInfo or (GetMerchantItemCostInfo(i) or 0)==0) then
            local per=info.stackCount or 1
            if per>0 and (not offers[id] or info.price/per<offers[id].price/offers[id].per) then
                offers[id]={i=i,price=info.price,per=per,left=info.numAvailable or -1}
            end
        end
    end
    if (loading or not next(offers)) and GetTime()-v.start<1.6 then later(.2);return end
    while v.pos<=#v.order do
        local id=v.order[v.pos]
        local offer=offers[id]
        if offer then
            local before=count(id)
            local need=v.targets[id]-before
            local per=offer.per
            local budget=GetMoney()
            if db.cap>0 then budget=math.min(budget,db.cap*10000-v.spent) end
            local max=GetMerchantItemMaxStack(offer.i) or per
            if offer.left>=0 then max=math.min(max,offer.left) end
            local packs=math.min(math.floor(need/per),math.floor(max/per),math.floor(budget/offer.price))
            if packs>0 then
                local qty=packs*per
                if itemID(GetMerchantItemLink(offer.i) or "")~=id then finish();return end
                v.wait={id=id,before=before,qty=qty,cost=packs*offer.price,time=GetTime()}
                BuyMerchantItem(offer.i,qty)
                later(.25)
                return
            end
        end
        v.pos=v.pos+1
    end
    finish()
end
local frame=CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("MERCHANT_SHOW")
frame:RegisterEvent("MERCHANT_CLOSED")
frame:RegisterEvent("BAG_UPDATE_DELAYED")
frame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
frame:SetScript("OnEvent",function(_,event,arg)
    if event=="ADDON_LOADED" then
        if arg~=addon then return end
        RoddyToolsStock=RoddyToolsStock or {items={},on=false,cap=0,chat=true}
        db=RoddyToolsStock
        for _,it in ipairs(db.items) do C_Item.RequestLoadItemDataByID(it.id) end
    elseif event=="MERCHANT_CLOSED" then
        finish()
    elseif event=="MERCHANT_SHOW" then
        if visit or not db or not db.on or IsShiftKeyDown() or InCombatLockdown() then return end
        local v={targets={},order={},pos=1,spent=0,bought={},start=GetTime(),untilTime=GetTime()+30}
        for _,it in ipairs(db.items) do
            if it.on and count(it.id)<it.qty then
                v.order[#v.order+1]=it.id
                v.targets[it.id]=it.qty
            end
        end
        if #v.order==0 then return end
        visit=v
        C_Timer.After(.35,function() step(v) end)
    elseif redraw and db then redraw() end
end)

local function build(row)
    local page=1
    local rows={}
    local function button(x,y,w,label,fn)
        local b=api.Button(row,label,24)
        b:SetSize(w,24);b:SetPoint("TOPLEFT",row,"TOPLEFT",x,-y)
        b:SetScript("OnClick",fn)
        return b
    end
    local function label(x,y,w,s)
        local f=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        f:SetPoint("TOPLEFT",row,"TOPLEFT",x,-y);f:SetWidth(w);f:SetJustifyH("LEFT")
        f:SetWordWrap(false);f:SetText(s)
        return f
    end
    local function input(x,y,w,numeric)
        local f=CreateFrame("EditBox",nil,row,"InputBoxTemplate")
        f:SetPoint("TOPLEFT",row,"TOPLEFT",x,-y);f:SetSize(w,24);f:SetAutoFocus(false)
        f:SetNumeric(numeric)
        if numeric then f:SetMaxLetters(6) end
        f:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
        return f
    end
    local auto=button(0,0,145,"Auto-buy",function() db.on=not db.on;changed() end)
    local chat=button(152,0,135,"Chat",function() db.chat=not db.chat;changed() end)
    label(0,37,240,"Visit limit in gold (0 = unlimited)")
    local cap=input(211,30,62,true)
    local function saveCap()
        local n=tonumber(cap:GetText())
        if not n then say("Enter a whole gold amount.");return end
        db.cap=n;cap:ClearFocus();changed()
    end
    button(282,30,71,"Save",saveCap)
    cap:SetScript("OnEnterPressed",saveCap)
    label(0,69,355,"Item ID or Shift-click an item link                  Target")
    local box=input(5,85,200,false)
    linkBox=box
    local amount=input(223,85,51,true)
    local function add()
        local id=itemID(box:GetText())
        local qty=tonumber(amount:GetText())
        if not id or id<1 or id>2147483647 or not qty or qty<1 then
            say("Enter an item ID or link and a positive target.");return
        end
        local it,index
        for i,v in ipairs(db.items) do if v.id==id then it=v;index=i;break end end
        if not it then
            it={id=id,on=true}
            table.insert(db.items,it)
            index=#db.items
        end
        it.qty=qty
        page=math.ceil(index/5)
        box:SetText("");amount:SetText("");box:ClearFocus();amount:ClearFocus()
        C_Item.RequestLoadItemDataByID(id)
        changed()
    end
    button(282,85,82,"Add / set",add)
    amount:SetScript("OnEnterPressed",add)
    box:SetScript("OnEnterPressed",function() amount:SetFocus() end)
    label(0,121,370,"Active     Item                           Bags / Target / Missing")
    for j=1,5 do
        local r={}
        rows[j]=r
        local y=142+(j-1)*32
        r.on=button(0,y,42,"On",function()
            local it=db.items[r.index];it.on=not it.on;changed()
        end)
        r.title=label(48,y+6,115,"")
        r.count=label(165,y+6,101,"")
        r.edit=button(267,y,46,"Edit",function()
            local it=db.items[r.index]
            box:SetText(tostring(it.id));amount:SetText(tostring(it.qty));amount:SetFocus();amount:HighlightText()
        end)
        r.remove=button(318,y,46,"Del",function()
            table.remove(db.items,r.index);changed()
        end)
    end
    local nav=label(90,314,162,"")
    button(0,307,80,"Previous",function() page=page-1;redraw() end)
    button(267,307,97,"Next",function() page=page+1;redraw() end)
    redraw=function()
        if not db or not row:IsVisible() then return end
        auto.text:SetText(db.on and "Auto-buy: ON" or "Auto-buy: OFF")
        chat.text:SetText(db.chat and "Chat: ON" or "Chat: OFF")
        if not cap:HasFocus() then cap:SetText(tostring(db.cap)) end
        local pages=math.max(1,math.ceil(#db.items/5))
        page=math.min(pages,math.max(1,page))
        nav:SetText(#db.items==0 and "Empty list" or ("Page "..page.." / "..pages))
        for j,r in ipairs(rows) do
            r.index=(page-1)*5+j
            local it=db.items[r.index]
            for _,w in ipairs({r.on,r.title,r.count,r.edit,r.remove}) do w:SetShown(it~=nil) end
            if it then
                local n=count(it.id)
                r.on.text:SetText(it.on and "On" or "Off")
                r.title:SetText(name(it.id))
                r.count:SetText(n.." / "..it.qty.." / "..math.max(0,it.qty-n))
            end
        end
    end
    row:HookScript("OnShow",redraw)
    redraw()
end
local function capture(link)
    if linkBox and linkBox:IsVisible() and linkBox:HasFocus() and IsShiftKeyDown()
       and type(link)=="string" and link:find("|Hitem:",1,true) then
        linkBox:SetText(link)
    end
end
if ChatEdit_InsertLink then hooksecurefunc("ChatEdit_InsertLink",capture) end
if HandleModifiedItemClick then hooksecurefunc("HandleModifiedItemClick",capture) end
ns.stockPage={id="stock",label="Auto Restock",desc="Per character. Hold Shift when opening a vendor to skip. Gold only. Whole packs up to target.",groups={
    {label="Shopping list",wide=true,items={{type="custom",label="Vendor items",height=function()return 340 end,
        build=build,update=function() if redraw then redraw() end end}}}
}}
