const {lua,lauxlib,lualib,to_luastring,to_jsstring}=require('fengari')
const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L)
let s=require('fs').readFileSync(require('node:path').join(__dirname, '../Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua'),'utf8')
let stub=`
local keys,timers={},{}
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
function M:SetText(t) self.text=t end
function M:SetBrushColor(t) self.color=t end
function M:IsHovered() return self.hover end
function M:IsPressed() return self.down end
function M:GetChildrenCount() return #self.children end
function M:GetChildAt(i) return self.children[i+1] end
function StaticConstructObject() return setmetatable({children={}},{__index=function(_,k) return M[k] or (k:match("^Set") and function() end or nil) end}) end
function M:AddChildToCanvas(t) table.insert(self.children,t) t.parent=self return StaticConstructObject() end
function M:RemoveFromParent() self.hidden=true end
function M:GetCachedGeometry() return self end
function M:GetMousePositionOnPlatform() return 1 end
function M:IsUnderLocation(b,pos) return b.geom end
StaticFindObject=StaticConstructObject
local h=StaticConstructObject()
function FindAllOf() return {h} end
`
let tests=`
local saves,recalls=0,0
session="mock"
context=function() return {session=session} end
H.GetPlayerController=function() return nil end
save=function() saves=saves+1 history[1]={meters="3m",number=1} show("存档成功") end
restore=function(ctx,slot) recalls=recalls+1 assert(slot==1) end
draw() assert(panel.vis==1)
keys.F1() assert(panel.vis==3 and items.bg.vis==3)
timers[6500]() assert(panel.vis==1)
show("存档成功") assert(panel.vis==3 and items.bg.vis==1 and items.toast.vis==3 and items.toast.color.G==0)
timers[3000]() assert(panel.vis==1)
print("hidden / F1 / timed toast OK")
local a=StaticConstructObject()
mount(a,StaticConstructObject())
assert(not keys.F4 and not rows[6])
for i=0,5 do assert(rows[i] and keys["F"..(5+i)]) end
syncPage()
assert(menuActive and page.vis==4 and #page.children==26)
local function press(i)
 local btn=rows[i].btn
 btn.hover=true btn.down=true scanButtons() scanButtons()
 btn.down=false scanButtons() btn.hover=false
end
press(0) assert(saves==1 and rows[1].txt.text:find("3m"))
press(0) assert(saves==1)
timers[210]()
rows[0].btn.hover=true keys.LEFT_MOUSE_BUTTON() timers[65]() rows[0].btn.hover=false
assert(saves==2)
timers[210]()
rows[0].bg.geom=true keys.LEFT_MOUSE_BUTTON() timers[65]() rows[0].bg.geom=false
assert(saves==3)
timers[210]()
print("click paths, duplicate and save OK")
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
`
if(lauxlib.luaL_dostring(L,to_luastring(stub+s+tests)))throw Error(to_jsstring(lua.lua_tostring(L,-1)))
