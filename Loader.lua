-- 加载器入口：检查版本、更新本地模块并启动 Gao hub。
local ROOT="GaoHub_Complete"
local BASE_URL="https://raw.githubusercontent.com/gZE66/Ctfy-Gh/refs/heads/main/Modules/"
local VERSION_URL="https://raw.githubusercontent.com/gZE66/Ctfy-Gh/refs/heads/main/Version.txt"
local CURRENT_VERSION="1.15"
local M={
 ["01_Foundation.lua"]={Size=19796,Hash="ed15c420"},
 ["02_Music.lua"]={Size=52542,Hash="cc6d9fa8"},
 ["03_WindowAndConfig.lua"]={Size=12566,Hash="7bb0296f"},
 ["04_DataAndNotifications.lua"]={Size=8644,Hash="c61600ed"},
 ["05_PlayerAndMain.lua"]={Size=21295,Hash="9ecfeb32"},
 ["06_VehiclesAndFlight.lua"]={Size=23040,Hash="a4ba4df2"},
 ["07_CapsFarmAndAirdrop.lua"]={Size=17865,Hash="f6d88a38"},
 ["08_Items.lua"]={Size=10399,Hash="302db9ca"},
 ["09_GunsAndWorld.lua"]={Size=6845,Hash="51e27d9f"},
 ["10_PlayerManagement.lua"]={Size=12331,Hash="e82e7abc"},
 ["11_VisualAndESP.lua"]={Size=13704,Hash="7d6bd313"},
 ["12_SettingsAndFinalize.lua"]={Size=8948,Hash="1d60cfef"},
}
local function trim(s) return (tostring(s or ""):gsub("^%s+",""):gsub("%s+$","")) end
local function versionParts(v)
 local p={}
 for n in tostring(v):gmatch("%d+") do p[#p+1]=tonumber(n) end
 if #p==0 then return nil end
 return p
end
local function compareVersions(a,b)
 local x,y=versionParts(a),versionParts(b)
 if not x or not y then error("版本号格式无效") end
 for i=1,math.max(#x,#y) do
  local av,bv=x[i] or 0,y[i] or 0
  if av<bv then return -1 elseif av>bv then return 1 end
 end
 return 0
end
local function hash(d)
 local h=2166136261
 for i=1,#d do h=bit32.bxor(h,string.byte(d,i)); h=(h*16777619)%4294967296 end
 return string.format("%08x",h)
end
if not isfolder(ROOT) then makefolder(ROOT) end
if not isfolder(ROOT.."/Modules") then makefolder(ROOT.."/Modules") end
local remoteVersion=trim(game:HttpGet(VERSION_URL))
if compareVersions(remoteVersion,CURRENT_VERSION)~=0 then
 error("远程版本为 "..remoteVersion.."，当前加载器为 "..CURRENT_VERSION.."；请先替换最新 Loader.lua")
end
local versionPath=ROOT.."/Version.txt"
local localVersion=""
if isfile(versionPath) then local readOk,value=pcall(readfile,versionPath); if readOk then localVersion=trim(value) end end
local needsUpdate=localVersion~=CURRENT_VERSION
local lp=ROOT.."/LoadingUI.lua"
local loadingSource
if not needsUpdate and isfile(lp) then local ok,d=pcall(readfile,lp); if ok and #d>0 then loadingSource=d end end
if not loadingSource then loadingSource=game:HttpGet(BASE_URL.."LoadingUI.lua"); writefile(lp,loadingSource) end
local Loading=assert(loadstring(loadingSource,"@LoadingUI"))()
local ui=Loading.new()
local names={}
for name in pairs(M) do names[#names+1]=name end
table.sort(names)
local chunks={}
local ok,err=pcall(function()
 if needsUpdate then ui:Set("发现新版本，正在更新至 "..CURRENT_VERSION) end
 for i,name in ipairs(names) do
  local meta=M[name]
  local path=ROOT.."/Modules/"..name
  local data
  if not needsUpdate and isfile(path) then
   local readOk,value=pcall(readfile,path)
   if readOk and #value==meta.Size and hash(value)==meta.Hash then data=value end
  end
  if not data then
   ui:Set((needsUpdate and "正在更新模块 " or "正在补全模块 ")..name)
   data=game:HttpGet(BASE_URL..name)
   if #data~=meta.Size or hash(data)~=meta.Hash then error("模块校验失败："..name) end
   writefile(path,data)
  else
   ui:Set("本地模块校验通过 "..i.."/"..#names)
  end
  chunks[#chunks+1]=data
 end
 if needsUpdate then writefile(versionPath,CURRENT_VERSION) end
 ui:Set("正在初始化功能模块")
 local source=table.concat(chunks,"\n")
 local fn,compileError=loadstring(source,"@GaoHub/CompleteModules")
 if not fn then error(compileError) end
 ui:Set("正在启动 Gao hub")
 fn()
 task.wait(.5)
 ui:Destroy()
end)
if not ok then
 ui:Set("加载失败："..tostring(err))
 task.wait(3)
 ui:Destroy()
 error(err)
end
