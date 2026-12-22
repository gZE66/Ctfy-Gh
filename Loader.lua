-- Gao hub 1.15(26.2) 加载器：内部版本检查、模块校验、自动补全与启动。
local ROOT = "GaoHub_Complete"
local BASE_URL = "https://raw.githubusercontent.com/gZE66/Ctfy-Gh/refs/heads/main/Module/"
local VERSION_URL = "https://raw.githubusercontent.com/gZE66/Ctfy-Gh/refs/heads/main/Version.txt"
local CURRENT_VERSION = "1.15(26.2)"
local MODULES = {
    ["01_Foundation.lua"] = { Size = 27889, Hash = "59794c86" },
    ["02_Music.lua"] = { Size = 44487, Hash = "dabd69d7" },
    ["03_WindowAndConfig.lua"] = { Size = 12587, Hash = "bbfe51de" },
    ["04_DataAndNotifications.lua"] = { Size = 14080, Hash = "3a81dac6" },
    ["05_PlayerAndMain.lua"] = { Size = 17359, Hash = "bb396645" },
    ["06_VehiclesAndFlight.lua"] = { Size = 23059, Hash = "9bdd86cf" },
    ["07_CapsFarmAndAirdrop.lua"] = { Size = 17886, Hash = "0aaa0b7c" },
    ["08_Items.lua"] = { Size = 10418, Hash = "b422fac3" },
    ["09_GunsAndWorld.lua"] = { Size = 6864, Hash = "a62df2a3" },
    ["10_PlayerManagement.lua"] = { Size = 9412, Hash = "d78b72a5" },
    ["11_VisualAndESP.lua"] = { Size = 16662, Hash = "a0f54746" },
    ["12_SettingsAndFinalize.lua"] = { Size = 8958, Hash = "a068a71a" },
    ["13_Legacy1500mTask.lua"] = { Size = 22510, Hash = "6b40287f" },
}
local function trim(value)
    return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end
local function versionParts(value)
    local result = {}
    for part in tostring(value):gmatch("%d+") do result[#result + 1] = tonumber(part) end
    return #result > 0 and result or nil
end
local function compareVersions(a, b)
    local x, y = versionParts(a), versionParts(b)
    if not x or not y then error("版本号格式无效") end
    for i = 1, math.max(#x, #y) do
        local av, bv = x[i] or 0, y[i] or 0
        if av < bv then return -1 elseif av > bv then return 1 end
    end
    return 0
end
local function hash(data)
    local value = 2166136261
    for i = 1, #data do
        value = bit32.bxor(value, string.byte(data, i))
        local low = value % 65536
        local high = math.floor(value / 65536)
        value = (low * 16777619 + ((high * 16777619) % 65536) * 65536) % 4294967296
    end
    return string.format("%08x", value)
end
if not isfolder(ROOT) then makefolder(ROOT) end
if not isfolder(ROOT .. "/Module") then makefolder(ROOT .. "/Module") end
local remoteVersion = trim(game:HttpGet(VERSION_URL))
if compareVersions(remoteVersion, CURRENT_VERSION) ~= 0 then
    error("远程版本为 " .. remoteVersion .. "，当前加载器为 " .. CURRENT_VERSION .. "；请替换最新 Loader.lua")
end
local versionPath = ROOT .. "/Version.txt"
local localVersion = ""
if isfile(versionPath) then
    local ok, value = pcall(readfile, versionPath)
    if ok then localVersion = trim(value) end
end
local needsUpdate = localVersion ~= CURRENT_VERSION
local loadingPath = ROOT .. "/LoadingUI.lua"
local loadingSource
if not needsUpdate and isfile(loadingPath) then
    local ok, value = pcall(readfile, loadingPath)
    if ok and #value > 0 then loadingSource = value end
end
if not loadingSource then
    loadingSource = game:HttpGet(BASE_URL .. "LoadingUI.lua")
    writefile(loadingPath, loadingSource)
end
local Loading = assert(loadstring(loadingSource, "@LoadingUI"))()
local ui = Loading.new()
local names = {}
for name in pairs(MODULES) do names[#names + 1] = name end
table.sort(names)
local chunks = {}
local ok, err = pcall(function()
    if needsUpdate then ui:Set("发现新版本，正在更新至 " .. CURRENT_VERSION) end
    for i, name in ipairs(names) do
        local meta = MODULES[name]
        local path = ROOT .. "/Module/" .. name
        local data
        if not needsUpdate and isfile(path) then
            local readOk, value = pcall(readfile, path)
            if readOk and #value == meta.Size and hash(value) == meta.Hash then data = value end
        end
        if not data then
            ui:Set((needsUpdate and "正在更新模块 " or "正在补全模块 ") .. name)
            data = game:HttpGet(BASE_URL .. name)
            if #data ~= meta.Size or hash(data) ~= meta.Hash then error("模块校验失败：" .. name) end
            writefile(path, data)
        else
            ui:Set("本地模块校验通过 " .. i .. "/" .. #names)
        end
        chunks[#chunks + 1] = data
    end
    if needsUpdate then writefile(versionPath, CURRENT_VERSION) end
    ui:Set("正在初始化功能模块")
    local fn, compileError = loadstring(table.concat(chunks, "\n"), "@GaoHub/CompleteModules")
    if not fn then error(compileError) end
    ui:Set("正在启动 Gao hub 1.15")
    fn()
    task.wait(0.5)
    ui:Destroy()
end)
if not ok then
    ui:Set("加载失败：" .. tostring(err))
    task.wait(3)
    ui:Destroy()
    error(err)
end
