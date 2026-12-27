const {lua,lauxlib,lualib,to_luastring,to_jsstring}=require('fengari')
const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L)
let s=require('fs').readFileSync(require('node:path').join(__dirname, '../Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua'),'utf8')
let stub=`
local keys,timers={},{}
os.getenv=function() return "test" end
io.open=function() return nil end
function IsKeyBindRegistered(key) return key=="Q" end
Key=setmetatable({},{__index=function(_,k)return k end})
function RegisterKeyBind(k,f) keys[k]=f end
function ExecuteInGameThread(f) f() end
function ExecuteInGameThreadWithDelay(t,f) timers[t]=f end
function require() return {} end
function FText(s) return s end
function FName(s) return s end
local M={}
function M:IsValid() return true end
function M:GetParent() return self.parent or self end
function M:GetOuter() return self end
function M:GetClass() return self end
function M:GetFullName() return "W_Hud_C_1.WidgetTree_1.TextBlock_52" end
function M:GetFName() return self end
function M:ToString() return "CanvasPanel" end
function M:GetAddress() return self.id or 1 end
function M:GetActiveWidget() return self.tab or self end
function M:IsInViewport() return not self.hidden end
function M:SetVisibility(v) self.vis=v end
function M:SetJustification(v) self.justification=v end
function M:SetPosition(v) self.pos=v end
function M:SetSize(v) self.size=v end
function M:SetText(t) self.text=t end
function M:SetBrushColor(t) self.color=t end
function M:IsHovered() return self.hover end
function M:IsPressed() return self.down end
function M:GetChildrenCount() return #self.children end
function M:GetChildAt(i) return self.children[i+1] end
function StaticConstructObject() return setmetatable({children={}},{__index=function(_,k) return M[k] or (k:match("^Set") and function() end or nil) end}) end
function M:AddChildToCanvas(t) table.insert(self.children,t) t.parent=self t.slot=StaticConstructObject() return t.slot end
function M:RemoveFromParent() self.hidden=true end
function M:GetCachedGeometry() return self end
function M:GetMousePositionOnPlatform() return 1 end
function M:IsUnderLocation(b,pos) return b.geom end
StaticFindObject=StaticConstructObject
local h=StaticConstructObject()
function FindAllOf() return {h} end
`
let hostTest=`-- Host is third, far from the others. No ground and high vertical speed must not veto saving.
local ctx={players={},n=4,world=StaticConstructObject(),gs=StaticConstructObject()}
for i=1,4 do
 local pc,p=StaticConstructObject(),StaticConstructObject()
 pc.Pawn=p
 function pc:GetFullName() return "pc"..i end
 function pc:GetControlRotation() return {Yaw=i,Pitch=2} end
 function p:K2_GetActorLocation() return V(i*100,i*10,i*1000) end
 function p:K2_GetActorRotation() return {Yaw=i*10} end
 function p:GetVelocity() return V(0,0,-700) end
 ctx.players[i]={pawn=p,ctrl=pc,id=pc:GetFullName()}
end
function h:GetText() return {ToString=function() return "30m" end} end
local host=ctx.players[3].ctrl
H.GetGameplayStatics=function() return {
 GetPlayerController=function(_,world,index) assert(world==ctx.world and index==0) return host end,
 GetTimeSeconds=function() return 0 end} end
H.GetKismetSystemLibrary=function() return {LineTraceSingle=function() return false end} end
function M:K2_SetWorldLocation(v) self.xyz=v end
function M:K2_GetComponentLocation() return self.xyz end
function M:K2_SetActorLocation(v) self.xyz=v end
function M:K2_DestroyActor() end
function ctx.world:SpawnActor()
 local point=StaticConstructObject()
 point.DefaultSceneRoot=StaticConstructObject()
 for _,name in ipairs(names) do point[name]=StaticConstructObject() end
 return point
end
ctx.gs.PassedRescuePoints={}
local calls=0
function ctx.gs:Rescue(point)
 for _,name in ipairs(names) do
  local v=point[name].xyz
  assert(v.X==300 and v.Y==30 and v.Z==3010)
 end
 calls=calls+1
end
save(ctx)
assert(#history==1 and history[1].angles.pc2.yaw==20)
restore(ctx,1)
assert(calls==1)
local base=StaticConstructObject()
base.xyz=V(100,0,50)
function base:GetForwardVector() return V(0,1,0) end
function base:GetRightVector() return V(-1,0,0) end
function base:GetUpVector() return V(0,0,1) end
local anchor={world=V(0,0,0),base=base,path=base:GetFullName(),contact=V(10,20,0),clearance=25}
local moved=landing(anchor)
assert(moved.X==80 and moved.Y==10 and moved.Z==75)
function base:IsValid() return false end
assert(landing(anchor)==anchor.world)
print("Host slot 3 / four identical lifted markers / rotating base / missing base OK")`
let tests=`
local saves,recalls=0,0
session="mock"
context=function() return {session=session} end
H.GetPlayerController=function() return nil end
save=function() saves=saves+1 history[1]={meters="3m",number=1} show("存档成功") end
restore=function(ctx,slot) recalls=recalls+1 assert(slot==1) end
draw() assert(panel.vis==1)
keys.F1() assert(panel.vis==3 and items.bg.vis==3)
assert(not timers[6500] and expanded)
show("test") timers[3000]() assert(panel.vis==3 and expanded)
keys.F1() assert(panel.vis==1 and not expanded)
show("存档成功") assert(panel.vis==3 and items.bg.vis==1 and items.toast.vis==3 and items.toast.color.G==0)
timers[3000]() assert(panel.vis==1)
print("hidden / F1 / timed toast OK")
local a=StaticConstructObject()
mount(a,StaticConstructObject())
assert(not keys.F4 and rows[6].enabled)
for i=0,5 do assert(rows[i] and keys["F"..(5+i)]) end
syncPage()
assert(menuActive and page.vis==4 and #page.children==132)
local function press(i)
 local btn=rows[i].btn
 btn.hover=true btn.down=true scanButtons() scanButtons()
 btn.down=false scanButtons() btn.hover=false
end
assert(rows[1].btn.vis==1 and not keys.F3)
assert(rows[6].txt.justification==1 and rows[7].txt.justification==1)
local bottom=0
for _,i in ipairs({0,1,2,3,4,5,8,9,10}) do
 local box=rows[i].bg.slot
 assert(box.pos.X==84 and box.size.X+box.pos.X==512 and box.pos.Y>bottom)
 assert(box.size.Y==48 and (bottom==0 or box.pos.Y-bottom==8))
 local edge=rows[i].edges
 assert(#edge==8 and edge[1].slot.size.Y==1 and edge[3].slot.size.X==1)
 assert(edge[1].color.R==.515 and edge[1].color.G==.515 and edge[1].color.B==.515)
 bottom=box.pos.Y+box.size.Y
end
assert(rows[9].bg.slot.pos.Y+48<feedback.slot.pos.Y and not rows[10].enabled)
press(6) timers[210]()
assert(rows[10].enabled and bottom<feedback.slot.pos.Y and feedback.slot.pos.Y+32<page.slot.size.Y)
press(6) timers[210]() press(7) timers[210]()
assert(feedback.slot.pos.Y==rows[5].bg.slot.pos.Y+62)
press(7) timers[210]()
print("Thin muted outline, row spacing and mode-specific footer bounds OK")
press(8) assert(expanded) timers[210]() press(8) assert(not expanded) timers[210]()
press(9) assert(zoom==3) timers[210]()
print("Single page bounds, center alignment, HUD controls and no cursor binding OK")
rows[0].btn.hover=true scanButtons() assert(rows[0].outlined and rows[0].edges[1].vis==3)
rows[0].btn.hover=false scanButtons() assert(not rows[0].outlined and rows[0].edges[1].vis==1)
press(0) assert(saves==1 and rows[1].txt.text:find("3m"))
press(0) assert(saves==1)
timers[210]()
rows[0].btn.hover=true keys.LEFT_MOUSE_BUTTON() timers[40]() rows[0].btn.hover=false
assert(saves==2)
timers[210]()
rows[0].bg.geom=true keys.LEFT_MOUSE_BUTTON() timers[40]() rows[0].bg.geom=false
assert(saves==3)
timers[210]()
for j=1,40 do
 local i=j%2
 rows[i].btn.hover=true rows[1-i].btn.hover=false
 scanButtons()
 assert(rows[i].outlined and not rows[1-i].outlined)
end
rows[0].btn.hover=true keys.LEFT_MOUSE_BUTTON()
rows[0].btn.hover=false rows[1].btn.hover=true timers[40]()
assert(not selected and saves==3)
rows[1].btn.hover=false
print("40 hover transitions / drag across rows / click paths OK")
press(1) assert(selected.slot==1 and recalls==0)
timers[210]() press(1) assert(not selected and recalls==0)
timers[210]() press(1) a.tab=StaticConstructObject() a.tab.id=2 syncPage()
assert(not selected and not menuActive)
timers[210]() press(0) assert(saves==3)
a.tab=nil syncPage() press(1) assert(selected.slot==1)
local controller=StaticConstructObject()
H.GetPlayerController=function() return controller end
H.GetGameplayStatics=function() return {IsGamePaused=function() return false end} end
timers[35]() assert(a.hidden and controller.bShowMouseCursor==false)
H.GetPlayerController=function() return nil end
syncPage() syncPage()
assert(recalls==1 and not selected and not menuActive)
print("select / cancel / inactive tab / recall once OK")
local native=StaticConstructObject()
native.WidgetStyle={Hovered="original"}
native.BackgroundColor={R=1,G=1,B=1,A=1}
native.parent=a
function FindAllOf(name) if name=="Button" then return {native} end return {h} end
function M:SetStyle(style) self.style=style end
a.hidden=false
mount(a,StaticConstructObject()) syncPage()
assert(not rows[0].btn.style and rows[0].bg.color==idle)
assert(rows[1].bg.color==idle and rows[2].btn.vis==1)
print("No native gray overlay, empty rows disabled OK")
`
for(const suite of [hostTest,tests]) if(lauxlib.luaL_dostring(L,to_luastring(stub+s+suite)))throw Error(to_jsstring(lua.lua_tostring(L,-1)))

function custom(config,assertions) {
 const env = 'local data=[['+config+']]\nio.open=function() return {read=function()return data end,close=function()end} end\n'
 if(lauxlib.luaL_dostring(L,to_luastring(stub+env+s+assertions)))throw Error(to_jsstring(lua.lua_tostring(L,-1)))
}
custom("Save=NUM5\nReturn1=k\nReturn2=2\nReturn3=OFF\nReturn4=Q\nList=F4\nCursor=OFF",`
assert(not keys.F5 and not keys.F6 and not keys.F7 and not keys.F8 and not keys.F9 and not keys.F3 and not keys.Q)
assert(keys.NUM_FIVE and keys.K and keys.TWO and keys.F4 and keys.F10 and keys.LEFT_MOUSE_BUTTON)
local pressed={}
action=function(slot) table.insert(pressed,slot) end
keys.NUM_FIVE() keys.K() keys.TWO() keys.F4()
assert(table.concat(pressed,",")=="0,1,2,-3")
draw()
mount(StaticConstructObject(),StaticConstructObject())
assert(rows[0].key.text=="NUM5" and rows[1].key.text=="K" and rows[3].key.text=="—")
assert(rows[4].key.text=="—")
`)
for(const data of ["Save=F6","Save=W","Save=F12","Save=BAD"]) custom(data,"assert(keys.F5 and keys.F6)")
custom("Save=F6\nReturn1=F5","assert(labels[0]=='F6' and labels[1]=='F5')")
console.log("Custom dispatch, labels, reserved keys, duplicates, swapped keys, OFF and occupied keys OK")
custom("",`
local config
io.open=function(_,mode)
 assert(mode=="w")
 return {write=function(_,data) config=data return true end,close=function() return true end}
end
local a=StaticConstructObject()
H.GetPlayerController=function() return nil end
mount(a,StaticConstructObject()) syncPage()
local calls={}
action=function(slot) calls[#calls+1]=slot end
local function click(i)
 local b=rows[i].btn
 b.hover=true b.down=true scanButtons()
 b.down=false scanButtons() b.hover=false timers[210]()
end
click(6) click(0) keys.F6()
assert(capture and not config and #calls==0)
keys.J() paint()
assert(config:find("Save=J") and rows[0].key.text=="J")
assert(#bindings==8 and not config:find("Cursor"))
for _,i in ipairs({0,1,2,3,4,5,8,9,10}) do assert(rows[i].enabled) end
click(8) keys.NUM_ZERO() paint()
assert(config:find("List=NUM0") and rows[8].key.text=="NUM0")
click(9) click(10) assert(config:find("Size=OFF"))
click(6) keys.F5() keys.J() keys.NUM_ZERO() keys.F2()
assert(table.concat(calls,",")=="0,-3")
click(6) click(10) assert(config:find("Save=F5"))
click(0) a.tab=StaticConstructObject() a.tab.id=2 syncPage()
assert(not editing and not capture)
keys.J() keys.F5() assert(#calls==3 and calls[3]==0)
print("Live menu: duplicate, save, HUD labels, single page, disable, old key inactive, reset and tab exit OK")
`)
custom("Return2=K",`
local a=StaticConstructObject()
H.GetPlayerController=function() return nil end
session="delete-test"
context=function() return {session=session} end
local function mark(n) return {number=n,meters=n.."m"} end
local newest,removed,oldest=mark(3),mark(2),mark(1)
history={newest,removed,oldest}
local targets={}
local originalRestore=restore
restore=function(ctx,slot)
 if history[slot] then table.insert(targets,history[slot]) else originalRestore(ctx,slot) end
end
save=function() error("Save triggered in delete mode") end
mount(a,StaticConstructObject()) syncPage()
local function click(i)
 local b=rows[i].btn
 b.hover=true b.down=true scanButtons()
 b.down=false scanButtons() b.hover=false
 if timers[210] then timers[210]() end
end
-- A pending recall must not run after deletion, even if the delayed close fires.
click(2) assert(selected.snap==removed)
local staleClose=timers[35]
click(7) assert(deleting and not selected and not rows[0].enabled)
click(2) assert(removal.snap==removed and rows[0].enabled)
keys.K() keys.F5() assert(not selected and #history==3)
click(2) assert(not removal)
click(2) click(7) assert(not deleting and not removal and #history==3)
click(7) click(2)
guide={snap=removed}
click(0)
assert(not guide and #history==2 and history[1]==newest and history[2]==oldest)
assert(not rows[3].enabled and not rows[0].enabled)
staleClose() assert(not a.hidden and not selected and #targets==0)
click(7) assert(rows[2].txt.text:find("1m") and rows[2].key.text=="K")
click(3) assert(not selected)
a.hidden=true syncPage() assert(#targets==0)
keys.K() assert(targets[1]==oldest)
keys.F8() assert(#targets==1 and notice=="该位置暂无存档")
a.hidden=false mount(a,StaticConstructObject()) syncPage()
click(7) click(1) click(0) assert(#history==1 and history[1]==oldest)
click(1) click(0) assert(#history==0 and not rows[1].enabled)
click(7) keys.F6() assert(not selected)
a.hidden=true syncPage() keys.F6() assert(#targets==1)
-- Stale rows, changed session, inactive tab and in-flight rescue.
a.hidden=false history={newest} mount(a,StaticConstructObject()) syncPage()
click(7) click(1) history[1]=oldest click(0) assert(history[1]==oldest)
click(1) session="new-session" click(0) assert(history[1]==oldest)
busy={} click(1) assert(not removal)
busy=false click(1) assert(removal)
a.tab=StaticConstructObject() a.tab.id=9 syncPage()
assert(not deleting and not removal and #history==1)
a.tab=nil syncPage() click(7) click(6) assert(editing and not deleting)
click(7) assert(deleting and not editing)
print("Delete: cancel, stale recall, custom keys, compaction, empty slots, busy/session guards and mode transitions OK")
`)
