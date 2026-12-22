-- Gao hub 1.15 功能模块：09_GunsAndWorld。
local GunGroup = Tabs.Gun:AddLeftGroupbox({
        Name = "枪械修改",
        IconName = "crosshair",
        Description = "一些枪械配置修改",
    })
    GunGroup:AddToggle("InfAmmo", {
        Text = "无限弹药", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            if v then
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:GetAttribute('CurrentMagSize') then
                        d:SetAttribute('CurrentMagSize', 0 / 0)
                        d:SetAttribute('MagSize', 0 / 0)
                        d:SetAttribute('MaxBulletsAmount', 0 / 0)
                    end
                end
            end
        end
    })
    GunGroup:AddToggle("NoFirerate", {
        Text = "无射速", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            if v then
                for _, obj in ipairs(getgc(true)) do
                    if type(obj) == 'table' and rawget(obj, 'BulletDamage') then
                        obj.FireMode = 'Auto'
                        obj.FireRate = 0
                    end
                end
            end
        end
    })
    GunGroup:AddToggle("NoReload", {
        Text = "无需装弹", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            if v then
                for _, obj in ipairs(getgc(true)) do
                    if type(obj) == 'table' and rawget(obj, 'BulletDamage') then
                        obj.ReloadTime = 0
                    end
                end
            end
        end
    })
    GunGroup:AddToggle("NoRecoil", {
        Text = "无后坐力", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            if v then
                for _, obj in ipairs(getgc(true)) do
                    if type(obj) == 'table' and rawget(obj, 'BulletDamage') then
                        obj.MinRecoilX = 0
                        obj.MinRecoilY = 0
                        obj.MinRecoilZ = 0
                        obj.MaxRecoilX = 0
                        obj.MaxRecoilY = 0
                        obj.MaxRecoilZ = 0
                    end
                end
            end
        end
    })
end

do
    local OtherMap = Tabs.Other:AddLeftGroupbox({
        Name = "地图",
        IconName = "map",
        Description = "一些视觉",
    })
    OtherMap:AddToggle("NightVision", {
        Text = "夜视", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.NightVision = Value
            task.spawn(function()
                while Config.NightVision do
                    Lighting.Brightness = 2
                    Lighting.ClockTime = 14
                    Lighting.FogEnd = 10000
                    Lighting.GlobalShadows = false
                    Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
                    task.wait()
                end
            end)
        end,
    })
    OtherMap:AddToggle("SetDay", {
        Text = "设置为白天", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.SetDay = Value
            task.spawn(function()
                while Config.SetDay do
                    Lighting.ClockTime = 14
                    task.wait()
                end
            end)
        end
    })
    OtherMap:AddToggle("SetNight", {
        Text = "设置为夜晚", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.SetNight = Value
            task.spawn(function()
                while Config.SetNight do
                    Lighting.ClockTime = 0
                    task.wait()
                end
            end)
        end
    })
    OtherMap:AddButton("移除雾", function()
        Lighting.FogEnd = 10000
        for _, d in ipairs(Lighting:GetDescendants()) do
            if d:IsA('Atmosphere') then
                d:Destroy()
            end
        end
    end)

    local rareAlertToggle = OtherMap:AddToggle("RareItemAlert", {
        Text = "稀有物品提示", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.RareItemAlert = Value
            if Value then
                task.spawn(function()
                    local alertedItems = {}
                    while Config.RareItemAlert do
                        for _, obj in ipairs(Workspace:GetDescendants()) do
                            if table.find(RareItems, obj.Name) or table.find(RareItems2, obj.Name) then
                                if not alertedItems[obj] then
                                    SuppressedNotify("稀有物品", "稀有物品: " .. obj.Name, 3)
                                    alertedItems[obj] = true
                                end
                            end
                        end
                        for item in pairs(alertedItems) do
                            if not item.Parent or not item:IsDescendantOf(Workspace) then
                                alertedItems[item] = nil
                            end
                        end
                        task.wait(5)
                    end
                end)
            end
        end
    })
    rareAlertToggle:AddKeyPicker("RareAlertKeybind", { Default = "R", SyncToggleState = true, Mode = "Toggle", Text = "稀有物品提示" })

    OtherMap:AddButton("删除出生点", function()
        for _, child in ipairs(Workspace:GetChildren()) do
            if table.find(AllItems, child.Name) then
                ReplicatedStorage.teleport:FireServer(child, Vector3.new(math.huge, math.huge, math.huge))
            end
        end
        for _, model in ipairs(Workspace.models:GetChildren()) do
            if model.Name == 'roads' then
                ReplicatedStorage.teleport:FireServer(model, Vector3.new(math.huge, math.huge, math.huge))
            end
        end
        for _, interaction in ipairs(Workspace.Interaction:GetChildren()) do
            if interaction.Name == 'GOLDAK47' or interaction.Name == 'AKSpawn' then
                ReplicatedStorage.teleport:FireServer(interaction, Vector3.new(math.huge, math.huge, math.huge))
            end
        end
    end)
    OtherMap:AddToggle("SoundSpammer", {
        Text = "声音轰炸(慎用)", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.SoundSpammer = Value
            task.spawn(function()
                while Config.SoundSpammer do
                    ReplicatedStorage.playsound:FireServer(game.SoundService.crash, 10)
                    task.wait(0.05)
                end
            end)
        end
    })
end

do
    