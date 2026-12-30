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
    if GetCoinTextureString then return GetCoinTextureString(c, 12) end

    local parts = {}
    local function add(amount, coin)
        parts[#parts + 1] = ("%d|TInterface\\MoneyFrame\\UI-%sIcon:12:12:2:0|t"):format(amount, coin)
    end
    local gold = math.floor(c / 10000)
    local silver = math.floor(c / 100) % 100
    local copper = c % 100
    if gold > 0 then add(gold, "Gold") end
    if silver > 0 then add(silver, "Silver") end
    if copper > 0 or #parts == 0 then add(copper, "Copper") end
    return table.concat(parts, " ")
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
    if redraw then redraw();api.RefreshOptions() end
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

-- Preserve the controls' hover animations and use the options panel's tooltip.
function ns.tip(widget,title,desc)
    widget:HookScript("OnEnter",function(self)
        local heading=type(title)=="function" and title() or title
        local w=DaylightUI.Widgets
        if w and w.Tooltip then w.Tooltip(self,heading,desc)
        elseif GameTooltip then
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(heading)
            GameTooltip:AddLine(desc,1,1,1,true)
            GameTooltip:Show()
        end
    end)
    widget:HookScript("OnLeave",function(self)
        if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
end
local help={
    Save="Apply the gold limit to future visits. Zero allows unlimited spending.",
    ["Add / set"]="Add this item or replace its target. The target is the total to keep in your bags.",
    Edit="Load the item and its target above. Choose Add / set to save changes.",
    Remove="Delete this entry immediately. Items in your bags are unaffected.",
    Previous="Show the previous five items in purchase order.",
    Next="Show the next five items in purchase order.",
}
local function build(row)
    local page=1
    local rows={}
    local colors=api.Colors()
    local function place(w,x,y,width)
        local side=x<0 and "TOPRIGHT" or "TOPLEFT"
        w:SetPoint(side,row,side,x,-y)
        if width then
            if width<0 then w:SetPoint("TOPRIGHT",row,"TOPRIGHT",width,-y)
            else w:SetWidth(width) end
        end
        return w
    end
    local function label(x,y,w,text,ink)
        local f=place(api.Text(row,ink and "small" or "body","LEFT"),x,y,w)
        f:SetWordWrap(false)
        f:SetText(text)
        if ink then f:SetTextColor(unpack(colors[ink])) end
        return f
    end
    local function button(x,y,w,text,fn)
        local b=place(api.Button(row,text,26),x,y,w)
        ns.tip(b,text,help[text])
        b:SetScript("OnClick",fn)
        return b
    end
    local function switch(x,y,fn)
        local sw=place(api.Switch(row),x,y)
        sw:SetScript("OnClick",fn)
        return sw
    end
    local function input(x,y,w,numeric,hint)
        return place(api.Input(row,{height=26,numeric=numeric,hint=hint,
            maxLetters=numeric and 6 or nil}),x,y,w)
    end
    local function line(y)
        local bar=place(row:CreateTexture(nil,"BACKGROUND"),14,y,-14)
        local c=colors.LABEL
        bar:SetHeight(1)
        bar:SetColorTexture(c[1],c[2],c[3],.16)
        return bar
    end
    label(16,14,80,"Auto-buy")
    local auto=switch(100,12,function() db.on=not db.on;changed() end)
    label(154,14,52,"Chat")
    local chat=switch(210,12,function() db.chat=not db.chat;changed() end)
    label(-184,14,136,"Gold limit per visit")
    local cap=input(-94,8,82,true)
    ns.tip(auto,"Auto-buy","Buy missing quantities in list order when opening a vendor. Hold Shift to skip a visit. Only whole packs sold for gold are eligible.")
    ns.tip(chat,"Chat summary","Report confirmed purchases, total cost and unconfirmed purchases in chat.")
    ns.tip(cap,"Gold limit per visit","Maximum whole gold Roddy Tools may spend per vendor visit. Zero means unlimited. Excludes repairs and manual purchases.")
    local function saveCap()
        local n=tonumber(cap:GetText())
        if not n then say("Enter a whole gold amount.");return end
        db.cap=n;cap:ClearFocus();changed()
    end
    button(-16,8,68,"Save",saveCap)
    cap:SetScript("OnEnterPressed",saveCap)
    line(44)
    label(16,56,-214,"Item ID or Shift-click an item link","LABEL")
    label(-126,56,86,"Target","LABEL")
    local box=input(16,76,-214,false,"Item ID or link")
    linkBox=box
    local amount=input(-126,76,80,true,"Qty")
    ns.tip(box,"Item ID or link","Click here and Shift-click an item, or enter its numeric item ID. Press Enter to move to Target.")
    ns.tip(amount,"Target","Total quantity to keep in your bags, excluding the bank. Press Enter to save. Whole packs never exceed your target.")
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
    api.MainButton(button(-16,76,98,"Add / set",add),true)
    amount:SetScript("OnEnterPressed",add)
    box:SetScript("OnEnterPressed",function() amount:SetFocus() end)
    label(16,120,54,"Active","LABEL")
    label(76,120,-344,"Item","LABEL")
    label(-282,120,58,"Bags","LABEL")
    label(-222,120,58,"Target","LABEL")
    label(-160,120,60,"Missing","LABEL")
    for j=1,5 do
        local r={}
        rows[j]=r
        local y=144+(j-1)*38
        r.line=line(y-6)
        r.on=switch(16,y+4,function()
            local it=db.items[r.index];it.on=not it.on;changed()
        end)
        ns.tip(r.on,function()
            local entry=db.items[r.index]
            return entry and name(entry.id) or "Active"
        end,"Pause purchases for this item without removing it. Bags shows your current count. Missing shows how many you still need.")
        r.icon=place(row:CreateTexture(nil,"ARTWORK"),76,y+1,24)
        r.icon:SetHeight(24)
        r.icon:SetTexCoord(.07,.93,.07,.93)
        r.title=label(108,y+6,-344,"")
        r.bags=label(-282,y+6,58,"")
        r.target=label(-222,y+6,58,"")
        r.missing=label(-160,y+6,60,"")
        r.edit=button(-94,y,58,"Edit",function()
            local it=db.items[r.index]
            box:SetText(tostring(it.id));amount:SetText(tostring(it.qty));amount:SetFocus();amount:HighlightText()
        end)
        r.remove=button(-16,y,72,"Remove",function()
            table.remove(db.items,r.index);changed()
        end)
    end
    local empty=label(16,151,-16,"Your list is empty. Add an item and a target above.","LABEL")
    local nav=label(16,345,160,"")
    local prev=button(-98,339,96,"Previous",function() page=page-1;redraw();api.RefreshOptions() end)
    local nextPage=button(-16,339,76,"Next",function() page=page+1;redraw();api.RefreshOptions() end)
    redraw=function()
        if not db or not row:IsVisible() then return end
        auto.SetOn(db.on)
        chat.SetOn(db.chat)
        if not cap:HasFocus() then cap:SetText(tostring(db.cap)) end
        local pages=math.max(1,math.ceil(#db.items/5))
        page=math.min(pages,math.max(1,page))
        empty:SetShown(#db.items==0)
        nav:SetShown(pages>1)
        nav:SetText("Page "..page.." / "..pages)
        prev:SetShown(page>1)
        nextPage:SetShown(page<pages)
        for j,r in ipairs(rows) do
            r.index=(page-1)*5+j
            local it=db.items[r.index]
            for _,w in ipairs({r.line,r.on,r.icon,r.title,r.bags,r.target,r.missing,r.edit,r.remove}) do w:SetShown(it~=nil) end
            if it then
                local n=count(it.id)
                local need=math.max(0,it.qty-n)
                r.on.SetOn(it.on)
                r.icon:SetTexture((C_Item.GetItemIconByID and C_Item.GetItemIconByID(it.id)) or 134400)
                r.icon:SetDesaturated(not it.on)
                r.title:SetText(name(it.id))
                r.title:SetTextColor(unpack(it.on and colors.TEXT or colors.LABEL))
                r.bags:SetText(tostring(n))
                r.target:SetText(tostring(it.qty))
                r.missing:SetText(tostring(need))
                r.missing:SetTextColor(unpack(need>0 and colors.WARN or colors.GOOD))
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
ns.stockPage={id="stock",label="Auto Restock",desc="Per character. Hold Shift when opening a vendor to skip. Gold only. Set the limit to 0 for unlimited spending.",groups={
    {label="Shopping list",wide=true,items={{type="custom",label="Vendor items",height=function()
            local n=db and #db.items or 0
            return n>5 and 376 or 144+38*math.max(1,n)
        end,
        build=build,update=function() if redraw then redraw() end end}}}
}}
