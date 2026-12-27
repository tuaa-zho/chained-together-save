-- TeamReturn 3.10.0 for Chained Together 1.12.15 / UE4SS 4
-- Host-side, in-memory only. Use the game's rescue transaction, not per-pawn movement.
local H=require("UEHelpers")
local history,session,busy,serial={},nil,false,0
local names={"Sphere","Sphere1","Sphere2","Sphere3"}
local function log(s) print("[TeamReturn] "..s.."\n") end
-- Per-user settings live outside both the game and the Workshop download.
local bindings={
    {"Save",0,"F5"},{"Return1",1,"F6"},{"Return2",2,"F7"},
    {"Return3",3,"F8"},{"Return4",4,"F9"},{"Return5",5,"F10"},
    {"List",-3,"F1"},{"Size",-2,"F2"},{"Cursor",-4,"F3"}
}
local labels={}
local function keyCode(name)
    local numbers={"ZERO","ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE"}
    local digit=name:match("^NUM(%d)$") or name:match("^(%d)$")
    if digit then return Key[(#name==1 and "" or "NUM_")..numbers[tonumber(digit)+1]] end
    if name:match("^F[1-9]$") or name=="F10" or name:match("^[BCEFGHIJKLMNOPQRTUVXYZ]$") then
        return Key[name]
    end
end
local function loadKeys()
    local path=os.getenv("LOCALAPPDATA")
    if not path then return {} end
    local file=io.open(path.."\\TeamReturn-Keys.ini","r")
    if not file then return {} end
    local data=file:read(4096) or ""
    file:close()
    local prefs={}
    for line in data:gmatch("[^\r\n]+") do
        local id,key=line:match("^%s*(%w+)%s*=%s*(%w+)%s*$")
        if id then prefs[id]=key:upper() end
    end
    local used={}
    for _,b in ipairs(bindings) do
        local key=prefs[b[1]] or b[3]
        if key~="OFF" then
            if not keyCode(key) or used[key] then
                log("Invalid or duplicate key "..key..", using defaults")
                return {}
            end
            used[key]=true
        end
    end
    return prefs
end
local function valid(x) return x and x:IsValid() end
local deleting,removal
local function context()
    local w=H.GetWorld()
    if not valid(w) or not valid(w.AuthorityGameMode) then return nil,"Host only" end
    local gs=w.GameState
    if not valid(gs) or not gs.PawnsArray then return nil,"Enter a level first" end
    local id=gs:GetFullName()..":"..gs:GetAddress()
    if id~=session then
        history,session,busy={},id,false
        deleting,removal=nil,nil
    end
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
    items["key"..i]=label(18,y+4,labels[i],#labels[i]>3 and .40 or .52)
    items[i]=label(91,y+4,"--",.52)
   end
   items.save=label(14,211,labels[0].."  保存当前位置",.50)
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
-- Track one host anchor. Lift spawn markers only, so platform tracking never holds players in the air.
local LIFT=10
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
    if not ok then return end
    local c=hit.Component:get()
    if not valid(c) then return end
    local n=c:GetFullName()
    if n:find("BP_Chain") or n:find("Character_") then return end
    return c,hit.ImpactPoint
end
local function landing(anchor)
    local c=anchor.base
    if valid(c) and c:GetFullName()==anchor.path then
        local foot=worldContact(c,anchor.contact)
        return V(foot.X,foot.Y,foot.Z+anchor.clearance)
    end
    return anchor.world
end
local function save(ctx)
    local pc=H.GetGameplayStatics():GetPlayerController(ctx.world,0)
    if not valid(pc) or not valid(pc.Pawn) then return show("等待房主就绪") end
    local v=pc.Pawn:K2_GetActorLocation()
    local anchor={world=V(v.X,v.Y,v.Z)}
    -- The trace is optional. A missing platform leaves a usable world-space mark.
    local ok,err=pcall(function()
        local c,q=floorAt(ctx,v)
        if c then
            anchor.contact=localContact(c,q)
            anchor.clearance=v.Z-q.Z
            anchor.path=c:GetFullName()
            anchor.base=c
        end
    end)
    if not ok then log("Static host mark: "..tostring(err)) end
    local snap={anchor=anchor,angles={},host=pc:GetFullName()}
    for _,member in ipairs(ctx.players) do
        local yaw=member.pawn:K2_GetActorRotation().Yaw
        local look=member.ctrl:GetControlRotation()
        snap.angles[member.id]={yaw=yaw,viewYaw=look.Yaw,pitch=look.Pitch}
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
    local a=landing(snap.anchor)
    local function facing(m) return snap.angles[m.id] or snap.angles[snap.host] end
    local gs=ctx.gs
    local class=markerClass(gs)
    if not valid(class) then return log("Native rescue class unavailable") end
    local expected={}
    for i,m in ipairs(ctx.players) do expected[m.id]=a end
    local count=#gs.PassedRescuePoints
    -- Spawn outside the group. Disable overlap before moving near the players.
    local point=ctx.world:SpawnActor(class,{X=a.X,Y=a.Y,Z=a.Z+8000},{Pitch=0,Yaw=0,Roll=0})
    if not valid(point) then return log("Could not create rescue point") end
    local token={snap=snap}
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
            local v=a
            s:SetMobility(2)
            s:K2_SetWorldLocation({X=v.X,Y=v.Y,Z=v.Z+LIFT},false,{},true)
            local member=ctx.players[i]
            if member then
                pcall(function() s:K2_SetWorldRotation({Pitch=0,Yaw=facing(member).yaw,Roll=0},false,{},true) end)
            end
            local r=s:K2_GetComponentLocation()
            assert(math.abs(r.X-v.X)+math.abs(r.Y-v.Y)+math.abs(r.Z-v.Z-LIFT)<1,"Landing point unavailable")
        end
        -- Same function as GS_Game.RescueEvent after its fade. It respawns pawns
        -- and reconnects the team, so never retain a pawn across the call.
        for i,m in ipairs(ctx.players) do
            local v=m.pawn:K2_GetActorLocation()
            log(("Before %d z=%.1f vz=%.1f target=%.1f,%.1f,%.1f"):format(i,v.Z,m.pawn:GetVelocity().Z,a.X,a.Y,a.Z+LIFT))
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
                    local old=facing(m)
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
                local old=snap.anchor
                if valid(old.base) then
                    local foot=worldContact(old.base,old.contact)
                    local to=V(foot.X,foot.Y,foot.Z+old.clearance)
                    if distance(to,a)>0.3 then
                        local now=g:GetTimeSeconds(ctx.world)
                        local dt=now-(m.lastTime or start)
                        local delta=sub(to,expected[m.id])
                        m.lastTime=now
                        expected[m.id]=to
                        if busy==token and valid(point) then point[names[i]]:K2_SetWorldLocation(V(to.X,to.Y,to.Z+LIFT),false,{},true) end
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
local editing,capture,hint
local registered,dispatch={},{}
local captions={"保存当前位置","回传最新存点","回传第 2 个","回传第 3 个","回传第 4 个",
                "回传第 5 个","显示存点列表","调整界面大小","显示鼠标指针"}
local function persist()
    local path=os.getenv("LOCALAPPDATA").."\\TeamReturn-Keys.ini"
    local lines={}
    for _,b in ipairs(bindings) do
        local k=labels[b[2]]
        lines[#lines+1]=b[1].."="..(k=="—" and "OFF" or k)
    end
    local file=assert(io.open(path,"w"))
    local ok=file:write(table.concat(lines,"\n"),"\n")
    assert(file:close() and ok)
end
local function updateKeys()
    local ok,err=pcall(persist)
    if not ok then log(tostring(err)) end
    hint=ok and "已保存 · 立即生效" or "仅本局生效 · 写入失败"
    capture=nil
    if activeHUD(height) and valid(panel) then
        items.save:SetText(FText(labels[0].."  保存当前位置"))
        for i=1,5 do
            local t=items["key"..i]
            local z=#labels[i]>3 and .40 or .52
            t:SetText(FText(labels[i]))
            t:SetRenderScale({X=z,Y=z})
        end
    end
end
local function assign(key)
    local slot=bindings[capture][2]
    if dispatch[key] and dispatch[key]~=slot then
        hint=key.." 已占用，请换一个键"
        return
    end
    dispatch[labels[slot]]=nil
    labels[slot]=key
    if key~="—" then dispatch[key]=slot end
    updateKeys()
end
local function route(key)
    if deleting then return end
    if editing then
        if capture and inMenu() then assign(key) end
        return
    end
    if dispatch[key] then action(dispatch[key]) end
end
local function bind(key)
    if registered[key] then return true end
    local code=keyCode(key)
    if not code then return false end
    local ok,taken=pcall(IsKeyBindRegistered,code,{})
    if ok and taken then return false end
    local function press()
        ExecuteInGameThread(function()
            local ok,err=pcall(route,key)
            if not ok then log(tostring(err)) show("操作失败  请重试") end
        end)
    end
    RegisterKeyBind(code,press)
    registered[key]=true
    return true
end
local function enableCapture()
    for i=1,10 do bind("F"..i) end
    for i=0,9 do bind(tostring(i)) bind("NUM"..i) end
    for k in ("BCEFGHIJKLMNOPQRTUVXYZ"):gmatch(".") do bind(k) end
end
local function editorClick(i)
    hint=nil
    if i==6 then
        selected,capture=nil,nil
        if editing then editing=nil else enableCapture() editing=1 end
    elseif i==5 then
        if capture then assign("—") else editing=3-editing end
    elseif editing==2 and i==4 then
        dispatch={}
        for _,b in ipairs(bindings) do
            local slot,key=b[2],b[3]
            labels[slot]=registered[key] and key or "—"
            if registered[key] then dispatch[key]=slot end
        end
        updateKeys()
    else
        local index=(editing-1)*5+i+1
        if capture==index then capture=nil else capture=index end
    end
end
local down,locked,menuActive=nil,false,false
-- Resolve the game's own teleport button once, before adding any mod controls.
local function teleportButton(group)
 local id=group:GetAddress()
 for _,button in ipairs(FindAllOf("Button") or {}) do
  if valid(button) and button.WidgetStyle then
   local p=button:GetParent()
   for depth=1,12 do
    if not valid(p) then break end
    if p:GetAddress()==id then return button end
    local parent=p:GetParent()
    if not valid(parent) then
     local tree=p:GetOuter()
     parent=valid(tree) and tree:GetOuter()
     if not valid(parent) or not parent:GetFullName():find("W_SettingsMain_C_",1,true) then break end
    end
    p=parent
   end
  end
 end
end
local idle={R=0,G=0,B=0,A=.68}
local hover={R=1,G=1,B=1,A=.22}
local pressed={R=1,G=1,B=1,A=.38}
local clear={R=0,G=0,B=0,A=0}
local footerText
local function mount(a,c)
 local tree=c:GetOuter()
 for j=c:GetChildrenCount()-1,0,-1 do
  local o=c:GetChildAt(j)
  if o:GetClass():GetFName():ToString()=="CanvasPanel" and (o:GetChildrenCount()==32 or o:GetChildrenCount()==29 or o:GetChildrenCount()==26 or o:GetChildrenCount()==23 or o:GetChildrenCount()==30) and o:GetChildAt(0):GetFName():ToString():find("TextBlock") and o:GetChildAt(0):GetText():ToString()=="全队回传" then o:RemoveFromParent() end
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
 editing,capture,hint=nil,nil,nil
 deleting,removal=nil,nil
 title=label(0,0,"全队回传",1)
 rows={}
 footerText=nil
 local found,source=pcall(teleportButton,a:GetParent())
 if not found then source=nil end
 for i=0,7 do
  local x,y,w=32,85+i*67,480
  if i>=6 then x,y,w=(i==6 and 256 or 390),9,122 end
  local b=put(make(StaticFindObject("/Script/UMG.Border")),x,y,w,57)
  b:SetBrushColor(idle)
  local r={bg=b}
  local ok,btn=pcall(function()
   local o=put(make(StaticFindObject("/Script/UMG.Button")),x,y,w,57)
   o:SetBackgroundColor(clear)
   o:SetVisibility(0)
   return o
  end)
  if ok then
   r.btn=btn
   if source then
    r.native=pcall(function()
     local color=source.BackgroundColor
     if color and color.A==0 then error("Invisible style") end
     btn:SetStyle(source.WidgetStyle)
     btn:SetBackgroundColor(color or {R=1,G=1,B=1,A=1})
    end)
   end
  else b:SetVisibility(0) end
  -- Hit-test-invisible labels stay above the native button in all states.
  if i>=6 then
   r.txt=label(x+24,y+9,i==6 and "改键" or "删除",.56)
   r.enabled=true
  else
   r.key=label(49,y+10,"F1",.55)
   r.key:SetText(FText(labels[i]))
   r.txt=label(163,y+10,"",.56)
  end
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
 log("Mounted TeamReturn ("..(rows[0].native and "native" or "fallback")..") in "..a:GetFullName())
end
local function shade(r,hot,held)
 local color=idle
 if r.enabled then
  if r.chosen or (held and not r.native) then color=pressed
  elseif r.native then color=clear
  elseif hot then color=hover end
 end
 if r.color~=color then r.bg:SetBrushColor(color) r.color=color end
end
local function paint()
 for i=6,7 do
  local toggle=rows[i]
  local text=i==6 and (editing and "返回" or "改键") or (deleting and "返回" or "删除")
  if toggle.text~=text then toggle.txt:SetText(FText(text)) toggle.text=text end
  shade(toggle,toggle.hot,down==i)
 end
 if removal and (session~=removal.session or history[removal.slot]~=removal.snap) then removal=nil end
 for i=0,5 do
  local r=rows[i]
  local s=history[i]
  local enabled=editing~=nil or i==0 or s~=nil
  if deleting and i==0 then enabled=removal~=nil and not busy end
  if enabled~=r.enabled then
   r.enabled=enabled
   if valid(r.btn) then r.btn:SetVisibility(enabled and 0 or 1) end
   r.key:SetRenderOpacity(enabled and 1 or .45)
   r.txt:SetRenderOpacity(enabled and 1 or .45)
  end
  r.chosen=selected and selected.slot==i
  local str=i==0 and "保存当前位置" or s and (s.meters.."     "..(i==1 and "最新" or "#"..s.number)) or "—"
  local k=labels[i]
  if deleting then
   r.chosen=removal and removal.slot==i
   k=""
   if i==0 then
    str=removal and ("确认删除  #"..removal.snap.number) or "请选择要删除的存点"
   elseif s then
    str=s.meters.."     #"..s.number
    if r.chosen then k=">" end
   end
  elseif editing then
   local idx=(editing-1)*5+i+1
   if i==5 then
    k=""
    str=capture and "禁用所选按键" or (editing==1 and "下一页    1 / 2" or "上一页    2 / 2")
   elseif idx==10 then
    k=""
    str="恢复全部默认键"
   else
    r.chosen=capture==idx
    k=r.chosen and "..." or labels[bindings[idx][2]]
    str=captions[idx]
   end
  end
  if r.keyText~=k then
   local z=#k>3 and .42 or .55
   r.key:SetText(FText(k)) r.key:SetRenderScale({X=z,Y=z}) r.keyText=k
  end
  if str~=r.text then r.txt:SetText(FText(str)) r.text=str end
  shade(r,r.hot,down==i)
 end
 local msg=selected and ((selected.auto and "正在回传  " or "关闭设置回传  ")..labels[selected.slot]) or notice or "本局存档    "..#history.." / 5"
 if editing then msg=hint or (capture and "按新键 · 再点同一行取消" or "点击要更改的操作") end
 if deleting then
  msg=busy and "正在回传，请稍候" or removal and "点上方确认删除 · 返回取消"
      or hint or (#history==0 and "本局暂无存点" or "删除模式 · 暂停回传")
 end
 if msg~=footerText then feedback:SetText(FText(msg)) footerText=msg end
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
-- Confirmation is tied to the snapshot, never just to its current row.
local function deleteClick(i)
 selected=nil
 if i==7 then
  editing,capture,hint,removal=nil,nil,nil,nil
  deleting=not deleting
  return
 end
 if not deleting then return end
 local ctx=context()
 if not ctx or not deleting or busy then removal=nil return end
 if i>0 then
  hint=nil
  local snap=history[i]
  if not snap or (removal and removal.snap==snap) then removal=nil return end
  removal={slot=i,snap=snap,session=ctx.session}
  return
 end
 local pending=removal
 removal=nil
 if not pending or pending.session~=ctx.session or history[pending.slot]~=pending.snap then return end
 local removed=table.remove(history,pending.slot)
 if guide and guide.snap==removed then guide=nil end
 hint="已删除 #"..removed.number.."    剩余 "..#history.." / 5"
 log("Deleted #"..removed.number)
 refresh()
end
local function activate(i,source)
 if locked or not inMenu() or not rows[i].enabled then return end
 locked=true
 ExecuteInGameThreadWithDelay(210,function() locked=false end)
 if i==6 then deleting,removal=nil,nil end
 if i==7 or deleting then deleteClick(i) paint() return end
 if i==6 or editing then editorClick(i) paint() return end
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
 local held
 for i=0,7 do
  local r=rows[i]
  if r.enabled then
   local hit=valid(r.btn) and r.btn or r.bg
   r.hot=hit:IsHovered()
   if (r.hot or down==i) and isPressed(r) then held=i end
   shade(r,r.hot,held==i)
  end
 end
 if held~=nil then
  if down==nil then down=held end
  return
 end
 if down~=nil then
  local i=down
  down=nil
  local b=rows[i].btn
  if valid(b) and b:IsHovered() then activate(i,"button") end
 end
end
local function syncPage()
 if deleting and not inMenu() then deleting,removal,hint=nil,nil,nil end
 if editing and not inMenu() then editing,capture,hint=nil,nil,nil end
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
 ExecuteInGameThreadWithDelay(menuActive and ok and 8 or 80,readButtons)
end
ExecuteInGameThreadWithDelay(500,poll)
ExecuteInGameThreadWithDelay(500,readButtons)
RegisterKeyBind(Key.LEFT_MOUSE_BUTTON,function()
 ExecuteInGameThread(function()
  if not menuActive or locked then return end
  local original=page
  local startRow
  for i=0,7 do
   local r=rows[i]
   if (valid(r.btn) and r.btn:IsHovered()) or r.bg:IsHovered() then startRow=i break end
  end
  ExecuteInGameThreadWithDelay(40,function()
   local ok,e=pcall(function()
    if original~=page or not menuActive or not inMenu() or locked or down~=nil then return end
    for i=0,7 do
     local r=rows[i]
     if isPressed(r) then down=i return end
     if (valid(r.btn) and r.btn:IsHovered()) or r.bg:IsHovered() then
      if startRow==i then activate(i,"mouse") end
      return
     end
    end
    -- Short taps can finish between game-thread samples.
    local lib=StaticFindObject("/Script/UMG.Default__WidgetLayoutLibrary")
    local slate=StaticFindObject("/Script/UMG.Default__SlateBlueprintLibrary")
    if not valid(lib) or not valid(slate) then return end
    local pos=lib:GetMousePositionOnPlatform()
    for i=0,7 do
     if slate:IsUnderLocation(rows[i].bg:GetCachedGeometry(),pos) then
      if startRow==nil or startRow==i then activate(i,"geometry") end
      return
     end
    end
   end)
   if not ok then log(tostring(e)) end
  end)
 end)
end)
local loaded,prefs=pcall(loadKeys)
if not loaded then log("Key settings unavailable: "..tostring(prefs)) prefs={} end
for _,b in ipairs(bindings) do
    local name,slot=b[1],b[2]
    local key=prefs[name] or b[3]
    labels[slot]="—"
    if key~="OFF" then
        if bind(key) then
            dispatch[key]=slot
            labels[slot]=key
        else
            log(name.." skipped: "..key.." already registered")
        end
    end
end
log("3.10.0 ready: "..labels[0].." save, "..table.concat(labels,",",1,5).." newest to oldest")
