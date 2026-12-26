-- TeamReturn 3.6.1 for Chained Together 1.12.15 / UE4SS 4
-- Host-side, in-memory only. Use the game's rescue transaction, not per-pawn movement.
local H=require("UEHelpers")
local history,session,busy,serial={},nil,false,0
local names={"Sphere","Sphere1","Sphere2","Sphere3"}
local function log(s) print("[TeamReturn] "..s.."\n") end
local function valid(x) return x and x:IsValid() end
local function context()
    local w=H.GetWorld()
    if not valid(w) or not valid(w.AuthorityGameMode) then return nil,"Host only" end
    local gs=w.GameState
    if not valid(gs) or not gs.PawnsArray then return nil,"Enter a level first" end
    local id=gs:GetFullName()..":"..gs:GetAddress()
    if id~=session then history,session,busy={},id,false end
    local hasArray,n=pcall(function() return #gs.PawnsArray end)
    if not hasArray then return nil,"Enter a level first" end
    if n<1 or n>4 then return nil,"Wait for players" end
    local players={}
    for i=1,n do
        local p=gs.PawnsArray[i]
        if not valid(p) then return nil,"Player is spawning" end
        local c=p:GetController()
        if not valid(c) then return nil,"Waiting for controller" end
        players[i]={pawn=p,id=c:GetFullName(),ctrl=c,before=p:GetAddress()}
    end
    return {world=w,gs=gs,players=players,n=n,session=id}
end
local panel,height,epoch=nil,nil,0
local function activeHUD(a)
 if not valid(a) then return false end
 local ok,live=pcall(function() return a:GetOuter():GetOuter():IsInViewport() end)
 return ok and live
end
local expanded,zoom,notice=false,2,nil
local sizes={0.84,1,1.12,1.24}
local items,mouse={},nil
local selected,page,ref,rows,title,feedback
local function inMenu()
 if not valid(page) or not activeHUD(ref) then return false end
 local group=ref:GetParent()
 if not valid(group) then return false end
 local active=group:GetParent():GetActiveWidget()
 return valid(active) and active:GetAddress()==group:GetAddress()
end
local function hud()
 if activeHUD(height) and valid(panel) and valid(panel:GetParent()) then return end
 for _,a in ipairs(FindAllOf("TextBlock") or {}) do
  if a:GetFullName():find("W_Hud_C_%d+%.WidgetTree_%d+%.TextBlock_52$") and activeHUD(a) then
   height=a
   local node=a:GetParent()
   while valid(node) and node:GetClass():GetFName():ToString()~="CanvasPanel" do node=node:GetParent() end
   if not valid(node) then return end
   local function create(cls) return StaticConstructObject(cls,a:GetOuter(),FName("None")) end
   local root=create(node:GetClass())
   root:SetVisibility(1)
   local box=StaticFindObject("/Script/UMG.Border")
   local slots={}
   local function place(t,x,y,w,h)
    local slot=root:AddChildToCanvas(t)
    slots[t]=slot
    slot:SetPosition({X=x,Y=y})
    slot:SetSize({X=w,Y=h})
    t:SetVisibility(3)
    return t
   end
   local function rect(x,y,w,h,r,g,b)
    local t=place(create(box),x,y,w,h)
    t:SetBrushColor({R=r,G=g,B=b,A=.78})
    return t
   end
   local function label(x,y,str,z)
    local t=place(create(a:GetClass()),x,y,540,48)
    t:SetRenderTransformPivot({X=0,Y=0})
    t:SetRenderScale({X=z,Y=z})
    t:SetShadowOffset({X=1,Y=1})
    t:SetText(FText(str))
    return t
   end
   items={}
   items.bg=rect(0,0,286,246,0,0,0)
   label(14,6,"全队回传",.65)
   items.count=label(207,10,"0 / 5",.50)
   for i=1,5 do
    local y=42+(i-1)*32
    rect(9,y,268,29,0,0,0)
    label(18,y+4,"F"..(5+i),.52)
    items[i]=label(91,y+4,"--",.52)
   end
   label(14,211,"F5  保存当前位置",.50)
   items.toast=rect(0,252,286,40,0,0,0)
   items.msg=label(14,260,"",.53)
   items.bs=slots[items.toast]
   items.ms=slots[items.msg]
   local slot=node:AddChildToCanvas(root)
   slot:SetZOrder(999)
   slot:SetSize({X=286,Y=298})
   slot:SetAnchors({Minimum={X=1,Y=0},Maximum={X=1,Y=0}})
   slot:SetAlignment({X=1,Y=0})
   slot:SetPosition({X=-22,Y=24})
   root:SetRenderTransformPivot({X=1,Y=0})
   panel=root
   return
  end
 end
end
local function draw()
 hud()
 if not valid(panel) then return end
 if inMenu() or (not expanded and not notice) then panel:SetVisibility(1) return end
 panel:SetVisibility(3)
 local z=sizes[zoom]
 panel:SetRenderScale({X=z,Y=z})
 local n=panel:GetChildrenCount()
 for j=0,n-3 do panel:GetChildAt(j):SetVisibility(expanded and 3 or 1) end
 items.count:SetText(FText(#history.." / 5"))
 for i=1,5 do
  local s=history[i]
  items[i]:SetText(FText(s and (s.meters.."     "..(i==1 and "最新" or "#"..s.number)) or "—"))
 end
 items.bs:SetPosition({X=0,Y=expanded and 252 or 0})
 items.ms:SetPosition({X=12,Y=expanded and 260 or 8})
 items.toast:SetVisibility(notice and 3 or 1)
 items.msg:SetVisibility(notice and 3 or 1)
 items.msg:SetText(FText(notice or ""))
end
local function refresh()
 local ok,e=pcall(draw)
 if not ok then log(tostring(e)) end
end
local function show(title)
 notice=title
 epoch=epoch+1
 local e=epoch
 refresh()
 ExecuteInGameThreadWithDelay(3000,function()
  if epoch==e then notice=nil refresh() end
 end)
end
local lastSession
local function checkHUD()
 local ok,err=pcall(function()
  local ctx=context()
  if not ctx then return end
  if lastSession~=ctx.session then
   if valid(panel) then panel:RemoveFromParent() end
   panel,height,notice,expanded=nil,nil,nil,false
   lastSession=ctx.session
  end
  if not activeHUD(height) or not valid(panel) or not valid(panel:GetParent()) then refresh() end
 end)
 if not ok then log(tostring(err)) end
 ExecuteInGameThreadWithDelay(1800,checkHUD)
end
ExecuteInGameThreadWithDelay(1800,checkHUD)
-- Store each contact in the rigid frame of its own collision component.
local function V(x,y,z) return {X=x,Y=y,Z=z} end
local function sub(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
local function dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
local function distance(a,b) local d=sub(a,b) return math.sqrt(dot(d,d)) end
local function localContact(c,v)
    local d=sub(v,c:K2_GetComponentLocation())
    return V(dot(d,c:GetForwardVector()),dot(d,c:GetRightVector()),dot(d,c:GetUpVector()))
end
local function worldContact(c,v)
    local o=c:K2_GetComponentLocation()
    local x,y,z=c:GetForwardVector(),c:GetRightVector(),c:GetUpVector()
    local function axis(k) return o[k]+x[k]*v.X+y[k]*v.Y+z[k]*v.Z end
    return V(axis("X"),axis("Y"),axis("Z"))
end
local function floorAt(ctx,v)
    local ignore={}
    for _,m in ipairs(ctx.players) do if valid(m.pawn) then ignore[#ignore+1]=m.pawn end end
    local hit={}
    local ok=H.GetKismetSystemLibrary():LineTraceSingle(ctx.world,V(v.X,v.Y,v.Z+12),V(v.X,v.Y,v.Z-65),0,false,ignore,0,hit,true,{},{},0)
    if not ok or hit.ImpactNormal.Z<0.76 then return end
    local c=hit.Component:get()
    if not valid(c) then return end
    local n=c:GetFullName()
    if n:find("BP_Chain") or n:find("Character_") then return end
    return c,hit.ImpactPoint,hit.Item
end
local function landing(ctx,old)
    local c=old.base
    if not valid(c) or c:GetFullName()~=old.path then return end
    local foot=worldContact(c,old.contact)
    local v=V(foot.X,foot.Y,foot.Z+old.clearance)
    local check,q,item=floorAt(ctx,v)
    if not check or check:GetAddress()~=c:GetAddress() or item~=old.item or distance(q,foot)>6 then return end
    v.Z=q.Z+old.clearance
    return v
end
local function save(ctx)
    local snap={pos={},n=ctx.n}
    for _,member in ipairs(ctx.players) do
        local p=member.pawn
        local v=p:K2_GetActorLocation()
        local c,q,item=floorAt(ctx,v)
        if not c or v.Z-q.Z>40 or v.Z-q.Z<12 or p.IsTeleporting or math.abs(p:GetVelocity().Z)>150 then
            log("Unstable ground, save refused")
            return show("未保存  请全员站稳")
        end
        local yaw=p:K2_GetActorRotation().Yaw
        local look=member.ctrl:GetControlRotation()
        snap.pos[member.id]={yaw=yaw,viewYaw=look.Yaw,pitch=look.Pitch,X=v.X,Y=v.Y,Z=v.Z,base=c,path=c:GetFullName(),contact=localContact(c,q),clearance=v.Z-q.Z,item=item}
    end
    pcall(hud)
    snap.meters=valid(height) and height:GetText():ToString() or "?"
    serial=serial+1
    snap.number=serial
    table.insert(history,1,snap)
    if #history>5 then table.remove(history) end
    log(("Saved #%d players=%d height=%s history=%d"):format(serial,ctx.n,snap.meters,#history))
    show("存档成功  ·  "..ctx.n.." 人")
end
local function markerClass(gs)
    local ar=gs.PassedRescuePoints
    if ar then
        for i=1,#ar do
            local o=ar[i]
            if valid(o) and o:GetClass():GetFName():ToString()=="BP_RescuePoint_C" then return o:GetClass() end
        end
    end
    return StaticFindObject("/Game/Blueprint/BP_RescuePoint.BP_RescuePoint_C")
end
local guide
local function restore(ctx,slot)
    local snap=history[slot]
    if not snap then return show("该位置暂无存档") end
    if ctx.n~=snap.n then return show("队伍变化  请重新存档") end
    local dest={}
    for i,m in ipairs(ctx.players) do
        local old=snap.pos[m.id]
        if not old then return show("队伍变化  请重新存档") end
        dest[i]=landing(ctx,old)
        if not dest[i] then return show("平台不稳  请稍后再试") end
        for j=1,i-1 do
            local d=distance(dest[i],dest[j])
            local was=distance(old,snap.pos[ctx.players[j].id])
            if d<51 or math.abs(d-was)>65 then return show("落点不安全  已取消") end
        end
    end
    local gs=ctx.gs
    local class=markerClass(gs)
    if not valid(class) then return log("Native rescue class unavailable") end
    local a=dest[1]
    local expected={}
    for i,m in ipairs(ctx.players) do expected[m.id]=dest[i] end
    local count=#gs.PassedRescuePoints
    -- Spawn outside the group. Disable overlap before moving near the players.
    local point=ctx.world:SpawnActor(class,{X=a.X,Y=a.Y,Z=a.Z+8000},{Pitch=0,Yaw=0,Roll=0})
    if not valid(point) then return log("Could not create rescue point") end
    local token={}
    busy=token
    local function release()
        if busy==token then busy=false end
        if valid(point) then point:K2_DestroyActor() end
    end
    local ok,err=pcall(function()
        point:SetActorEnableCollision(false)
        point.AutoDestroy=false
        point.DefaultSceneRoot:SetMobility(2)
        point:K2_SetActorLocation({X=a.X,Y=a.Y,Z=a.Z+160},false,{},true)
        for i,key in ipairs(names) do
            local s=point[key]
            local v=dest[i] or a
            s:SetMobility(2)
            s:K2_SetWorldLocation({X=v.X,Y=v.Y,Z=v.Z+2},false,{},true)
            local member=ctx.players[i]
            if member then
                pcall(function() s:K2_SetWorldRotation({Pitch=0,Yaw=snap.pos[member.id].yaw,Roll=0},false,{},true) end)
            end
            local r=s:K2_GetComponentLocation()
            assert(math.abs(r.X-v.X)+math.abs(r.Y-v.Y)+math.abs(r.Z-v.Z-2)<1,"Landing point unavailable")
        end
        -- Same function as GS_Game.RescueEvent after its fade. It respawns pawns
        -- and reconnects the team, so never retain a pawn across the call.
        for i,m in ipairs(ctx.players) do
            local v=m.pawn:K2_GetActorLocation()
            log(("Before %d z=%.1f vz=%.1f target=%.1f,%.1f,%.1f"):format(i,v.Z,m.pawn:GetVelocity().Z,dest[i].X,dest[i].Y,dest[i].Z))
        end
        gs:Rescue(point,false,nil,false,nil)
        local function face(delay)
            if busy~=token or not valid(gs) or not valid(ctx.world) then return end
            for i,m in ipairs(ctx.players) do
                local ok,e=pcall(function()
                    local pc=m.ctrl
                    local p=valid(pc) and pc.Pawn
                    if not valid(p) or p.IsTeleporting or pc:GetFullName()~=m.id then return end
                    local addr=p:GetAddress()
                    if m.faced==addr or (addr==m.before and delay<500) then return end
                    local old=snap.pos[m.id]
                    local look={Pitch=old.pitch,Yaw=old.viewYaw,Roll=0}
                    p:K2_SetActorRotation({Pitch=0,Yaw=old.yaw,Roll=0},true)
                    pc:SetControlRotation(look)
                    m.faced=addr
                    pc:ClientSetRotation(look,true)
                end)
                if not ok then log("Rotation "..i.." "..tostring(e)) end
            end
        end
        for _,delay in ipairs({80,220,500,850,1200,1580}) do
            ExecuteInGameThreadWithDelay(delay,function() face(delay) end)
        end
        log(("Native rescue #%d slot=%d players=%d"):format(snap.number,slot,ctx.n))
        show("回传至  "..snap.meters.."    #"..snap.number)
        -- Follow moving supports during the native respawn. Never repeat Rescue.
        local g=H.GetGameplayStatics()
        local start=g:GetTimeSeconds(ctx.world)
        guide=token
        local function follow()
            if guide~=token or not valid(ctx.world) or not valid(gs) or g:GetTimeSeconds(ctx.world)-start>8 then return end
            for i,m in ipairs(ctx.players) do
                local old=snap.pos[m.id]
                if valid(old.base) then
                    local foot=worldContact(old.base,old.contact)
                    local to=V(foot.X,foot.Y,foot.Z+old.clearance)
                    if distance(to,dest[i])>0.3 then
                        local now=g:GetTimeSeconds(ctx.world)
                        local dt=now-(m.lastTime or start)
                        local delta=sub(to,expected[m.id])
                        m.lastTime=now
                        expected[m.id]=to
                        if busy==token and valid(point) then point[names[i]]:K2_SetWorldLocation(V(to.X,to.Y,to.Z+2),false,{},true) end
                        local pc=m.ctrl
                        local p=valid(pc) and pc.Pawn
                        if valid(p) then
                            if g:GetTimeSeconds(ctx.world)-start>1.55 then
                                local input=p:GetLastMovementInputVector()
                                if dot(input,input)>0.01 or p:GetVelocity().Z>160 then guide=nil return end
                            end
                            local v=p:K2_GetActorLocation()
                            local d=distance(v,to)
                            if not m.report then log(("Tracking %d offset=%.1f"):format(i,d)) m.report=true end
                            if d>1 and d<330 and math.abs(v.Z-to.Z)<150 then
                                p:K2_SetActorLocation(to,false,{},true)
                                local root=p.RootComponent
                                if valid(root) and root:IsSimulatingPhysics(FName("None")) then
                                    if dt>0.004 and dot(delta,delta)<(dt*500)^2 then
                                        root:SetPhysicsLinearVelocity(V(delta.X/dt,delta.Y/dt,delta.Z/dt),false,FName("None"))
                                    end
                                end
                            end
                        end
                    end
                end
            end
            ExecuteInGameThreadWithDelay(12,function() local ok,e=pcall(follow) if not ok then log(tostring(e)) end end)
        end
        ExecuteInGameThreadWithDelay(12,function() local ok,e=pcall(follow) if not ok then log(tostring(e)) end end)
        ExecuteInGameThreadWithDelay(1650,function()
            local checked,msg=pcall(function()
                if not valid(gs) or not valid(ctx.world) then return end
                local maxD,maxV,n=0,0,0
                for _,pc in ipairs(FindAllOf("PlayerController") or {}) do
                    local target=valid(pc) and expected[pc:GetFullName()]
                    if target and valid(pc.Pawn) then
                    n=n+1
                    local m={pawn=pc.Pawn}
                    local v=m.pawn:K2_GetActorLocation()
                    local d=math.sqrt((v.X-target.X)^2+(v.Y-target.Y)^2+(v.Z-target.Z)^2)
                    maxD=math.max(d,maxD)
                    maxV=math.max(maxV,math.abs(m.pawn:GetVelocity().Z))
                end
                end
                log(("After 1.65s players=%d max error=%.1f cm vertical=%.1f cm/s flags=%d->%d"):format(n,maxD,maxV,count,#gs.PassedRescuePoints))
            end)
            release()
            if not checked then log(tostring(msg)) end
        end)
    end)
    if not ok then release() log(tostring(err)) end
end
local peekTicket
local function peek()
 expanded=not expanded
 notice=nil
 epoch=epoch+1
 if expanded then
  local ticket={}
  peekTicket=ticket
  ExecuteInGameThreadWithDelay(6500,function()
   if peekTicket==ticket then expanded=false refresh() end
  end)
 end
 refresh()
end
local choose
local function action(slot)
    if slot>0 and inMenu() then return choose(slot) end
    if slot>=0 then selected=nil end
    local ctx,msg=context()
    if not ctx then log(msg) return show(msg=="Host only" and "仅房主可用" or "等待队员就绪") end
    if slot==-4 then
        if inMenu() then return end
        if valid(mouse) then mouse.bShowMouseCursor=false mouse=nil
        else
            local pc=H.GetPlayerController()
            if valid(pc) and not pc.bShowMouseCursor then pc.bShowMouseCursor=true mouse=pc end
        end
        return
    end
    if slot==-3 then return peek() end
    if slot==-2 then zoom=zoom%#sizes+1 return refresh() end
    if busy then return show("正在回传") end
    if slot==0 then save(ctx) else restore(ctx,slot) end
end
local function bind(key,slot,ctrl)
    local function press()
        ExecuteInGameThread(function()
            local ok,err=pcall(action,slot)
            if not ok then log(tostring(err)) show("操作失败  请重新站稳") end
        end)
    end
    if ctrl then RegisterKeyBind(key,{ModifierKey.CONTROL},press) else RegisterKeyBind(key,press) end
end
local down,locked,menuActive=nil,false,false
local function mount(a,c)
 local tree=c:GetOuter()
 for j=c:GetChildrenCount()-1,0,-1 do
  local o=c:GetChildAt(j)
  if o:GetClass():GetFName():ToString()=="CanvasPanel" and (o:GetChildrenCount()==23 or o:GetChildrenCount()==30) and o:GetChildAt(0):GetFName():ToString():find("TextBlock") and o:GetChildAt(0):GetText():ToString()=="全队回传" then o:RemoveFromParent() end
 end
 local function make(cl) return StaticConstructObject(cl,tree,FName("None")) end
 local root=make(c:GetClass())
 root:SetVisibility(4)
 local function put(o,x,y,w,h)
  local s=root:AddChildToCanvas(o)
  s:SetPosition({X=x,Y=y})
  s:SetSize({X=w,Y=h})
  o:SetVisibility(3)
  return o
 end
 local function label(x,y,t,z)
  local o=put(make(a:GetClass()),x,y,720,80)
  o:SetRenderTransformPivot({X=0,Y=0})
  if t:match("^F%d+$") then pcall(function() o:SetFont(a.Font) end) else z=z*1.46 end
  o:SetRenderScale({X=z,Y=z})
  o:SetText(FText(t))
  o:SetShadowOffset({X=1,Y=1})
  return o
 end
 title=label(0,0,"全队回传",1)
 rows={}
 for i=0,5 do
  local y=85+i*67
  local b=put(make(StaticFindObject("/Script/UMG.Border")),32,y,480,57)
  b:SetBrushColor({R=0,G=0,B=0,A=.69})
  b:SetVisibility(0)
  local key="F"..(5+i)
  label(54,y+10,key,.59)
  local t=label(158,y+10,"",.59)
  local r={bg=b,txt=t}
  -- Transparent native button captures a press even in UI-only input mode.
  local ok,btn=pcall(function()
   local o=put(make(StaticFindObject("/Script/UMG.Button")),32,y,480,57)
   o:SetBackgroundColor({R=0,G=0,B=0,A=0})
   o:SetVisibility(0)
   return o
  end)
  if ok then r.btn=btn else log(tostring(btn)) end
  rows[i]=r
 end
 feedback=label(32,497,"",.5)
 local sl=c:AddChildToCanvas(root)
 sl:SetSize({X=530,Y=553})
 sl:SetAnchors({Minimum={X=1,Y=0},Maximum={X=1,Y=0}})
 sl:SetAlignment({X=1,Y=0})
 sl:SetPosition({X=-104,Y=206})
 sl:SetZOrder(350)
 page,ref=root,a
 down=nil
 root:SetVisibility(1)
 log("Mounted TeamReturn in "..a:GetFullName())
end
local function paint()
 for i=0,5 do
  local r=rows[i]
  local s=history[i]
  local hot=(valid(r.btn) and r.btn:IsHovered()) or r.bg:IsHovered() or (selected and selected.slot==i)
  local str=i==0 and "保存当前位置" or s and (s.meters.."     "..(i==1 and "最新" or "#"..s.number)) or "—"
  r.txt:SetText(FText(str))
  r.bg:SetBrushColor({R=hot and .46 or 0,G=hot and .035 or 0,B=0,A=.78})
 end
 feedback:SetText(FText(selected and ((selected.auto and "正在回传  F" or "关闭设置回传  F")..(selected.slot+5)) or notice or "本局存档    "..#history.." / 5"))
end

choose=function(i)
 if i==0 then
  selected=nil
  action(0)
  return
 end
 if not history[i] then selected=nil return show("该位置暂无存档") end
 if selected and selected.slot==i then selected=nil return show("已取消回传") end
 selected={slot=i,snap=history[i],session=session}
end
local function closeForReturn(pending,original)
 if selected~=pending or ref~=original or not inMenu() then return end
 local ctx=context()
 if not ctx or ctx.session~=pending.session or history[pending.slot]~=pending.snap then selected=nil return end
 local widget=ref:GetOuter():GetOuter()
 local pc=H.GetPlayerController()
 if not valid(pc) or not valid(widget) then return end
 local handler
 pcall(function()
  widget:GetClass():ForEachFunction(function(fn)
   local n=fn:GetFName():ToString()
   local k=n:lower()
   if k:find("^bndevt__") and k:find("onclicked__delegatesignature$") or
      k:find("^bndevt__") and k:find("onbuttonclickedevent__delegatesignature$") then
    if (k:find("close") or k:find("resume")) and not k:find("quit") and not k:find("save") then handler=n end
   end
  end)
 end)
 if handler and pcall(function() widget[handler](widget) end) then
  log("Settings close via "..handler)
  return
 end
 local lib=StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
 if not valid(lib) then return end
 local g=H.GetGameplayStatics()
 local paused=g:IsGamePaused(ctx.world)
 widget:RemoveFromParent()
 if activeHUD(original) then return end
 if paused then g:SetGamePaused(ctx.world,false) end
 pc.bShowMouseCursor=false
 lib:SetInputMode_GameOnly(pc,true)
 log("Settings dismissed for recall")
end
local function activate(i,source)
 if locked or not inMenu() then return end
 locked=true
 ExecuteInGameThreadWithDelay(210,function() locked=false end)
 log(("Menu clicked %d via %s"):format(i,source))
 choose(i)
 if selected and i>=1 and i<=5 then
  local pending,original=selected,ref
  pending.auto=true
  ExecuteInGameThreadWithDelay(35,function()
   local ok,e=pcall(closeForReturn,pending,original)
   if not ok then log(tostring(e)) end
   pending.auto=false
  end)
 end
 paint()
end
local function isPressed(r)
 if not valid(r.btn) or r.noPress then return false end
 local ok,result=pcall(function() return r.btn:IsPressed() end)
 if not ok then r.noPress=true return false end
 return result
end
local function scanButtons()
 if not menuActive or not inMenu() then down=nil return end
 for i=0,5 do
  if isPressed(rows[i]) then
   if down==nil then down=i end
   return
  end
 end
 if down~=nil then
  local i=down
  down=nil
  local b=rows[i].btn
  if valid(b) and b:IsHovered() then activate(i,"button") end
 end
end
local function syncPage()
 if selected and (not valid(ref) or not activeHUD(ref)) then
  local pending=selected
  selected=nil
  local ctx=context()
  if ctx and ctx.session==pending.session and history[pending.slot]==pending.snap then
   log("Settings closed, returning slot "..pending.slot)
   action(pending.slot)
  end
 end
 if not valid(ref) or not activeHUD(ref) or not valid(page) then
  if valid(page) then page:RemoveFromParent() end
  page,ref,down=nil,nil,nil
  if menuActive then menuActive=false refresh() end
  local pc=H.GetPlayerController()
  if not valid(pc) or not pc.bShowMouseCursor or not context() then return end
  for _,a in ipairs(FindAllOf("TextBlock") or {}) do
   if a:GetFullName():find("W_SettingsMain_C_%d+%.WidgetTree_%d+%.TextBlock_30$") and activeHUD(a) then
    local p=a:GetParent()
    if p:GetFName():ToString()=="Teleportation_VerticalBox" then
     while valid(p) and p:GetClass():GetFName():ToString()~="CanvasPanel" do p=p:GetParent() end
     if valid(p) then mount(a,p) break end
    end
   end
  end
 end
 if valid(page) then
  local v=ref:GetParent()
  local tab=v:GetParent():GetActiveWidget()
  local open=valid(tab) and tab:GetAddress()==v:GetAddress()
  if menuActive~=open then
   menuActive=open
   down=nil
   page:SetVisibility(open and 4 or 1)
   refresh()
  end
  if open then paint() else selected=nil end
 end
end
local function poll()
 local ok,e=pcall(syncPage)
 if not ok then log(tostring(e)) end
 ExecuteInGameThreadWithDelay(valid(page) and 100 or 350,poll)
end
local function readButtons()
 local ok,e=pcall(scanButtons)
 if not ok then log(tostring(e)) end
 ExecuteInGameThreadWithDelay(menuActive and ok and 12 or 150,readButtons)
end
ExecuteInGameThreadWithDelay(500,poll)
ExecuteInGameThreadWithDelay(500,readButtons)
bind(Key.F3,-4)
RegisterKeyBind(Key.LEFT_MOUSE_BUTTON,function()
 ExecuteInGameThread(function()
  if not menuActive or locked then return end
  local original=page
  ExecuteInGameThreadWithDelay(65,function()
   local ok,e=pcall(function()
    if original~=page or not menuActive or not inMenu() or locked or down~=nil then return end
    for i=0,5 do
     local r=rows[i]
     if isPressed(r) then down=i return end
     if (valid(r.btn) and r.btn:IsHovered()) or r.bg:IsHovered() then
      activate(i,"mouse")
      return
     end
    end
    -- Short taps can finish between game-thread samples.
    local lib=StaticFindObject("/Script/UMG.Default__WidgetLayoutLibrary")
    local slate=StaticFindObject("/Script/UMG.Default__SlateBlueprintLibrary")
    if not valid(lib) or not valid(slate) then return end
    local pos=lib:GetMousePositionOnPlatform()
    for i=0,5 do
     if slate:IsUnderLocation(rows[i].bg:GetCachedGeometry(),pos) then
      activate(i,"geometry")
      return
     end
    end
   end)
   if not ok then log(tostring(e)) end
  end)
 end)
end)
bind(Key.F1,-3)
bind(Key.F2,-2)
bind(Key.F5,0)
for i,k in ipairs({Key.F6,Key.F7,Key.F8,Key.F9,Key.F10}) do bind(k,i,false) end
log("3.6.1 ready: F5 save, F6..F10 newest to oldest")





