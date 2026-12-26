const fs = require("node:fs"), path = require("node:path"), os = require("node:os")
const {lua,lauxlib,lualib,to_luastring,to_jsstring}=require("fengari")
const folder = fs.mkdtempSync(path.join(os.tmpdir(), "TeamReturn-test-"))
const file = path.join(folder, "main.lua")
const loader = fs.readFileSync(path.join(__dirname,"../Workshop/Loader.txt"),"utf8").replace("<LUA_PATH>",file)
function boot(expected) {
  const L = lauxlib.luaL_newstate()
  lualib.luaL_openlibs(L)
  const code = "do\n"+loader+"\nend\nassert(version=="+expected+")"
  if(lauxlib.luaL_dostring(L,to_luastring(code))) throw Error(to_jsstring(lua.lua_tostring(L,-1)))
  lua.lua_close(L)
}
try {
  fs.writeFileSync(file,"version=1")
  boot(1)
  fs.writeFileSync(file,"version=2")
  boot(2)
  fs.unlinkSync(file)
  boot("nil")
  fs.writeFileSync(file,"version=3")
  boot(3)
  console.log("Subscribed / updated / removed / resubscribed OK")
} finally {
  if(fs.existsSync(file)) fs.unlinkSync(file)
  fs.rmdirSync(folder)
}
