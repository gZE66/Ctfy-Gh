-- Gao hub 1.15 功能模块：11_VisualAndESP。
local VisualSettings = Tabs.Visual:AddRightGroupbox({
        Name = "视野",
        IconName = "eye",
        Description = "调整并锁定视野（FOV）",
    })
    VisualSettings:AddSlider("FOVSlider", {
        Text = "视野", Default = Config.FieldOfView, Min = 60, Max = 120, Rounding = 0,
        Callback = function(v)
            Config.FieldOfView = v
            if not Config.LockFOV then
                workspace.CurrentCamera.FieldOfView = v
            end
        end
    })
    VisualSettings:AddToggle("LockFOV", {
        Text = "锁定视野", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.LockFOV = v
            if v then
                task.spawn(function()
                    while Config.LockFOV do
                        workspace.CurrentCamera.FieldOfView = Config.FieldOfView
                        task.wait(0.5)
                    end
                end)
            end
        end
    })
end

do
    local VisualThirdPerson = Tabs.Visual:AddRightGroupbox({
        Name = "第三人称",
        IconName = "camera",
        Description = "启用第三人称视角并调整偏移",
    })
    local showModelToggle

    local thirdPersonToggle = VisualThirdPerson:AddToggle("ThirdPerson", {
        Text = "启用第三人称", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ThirdPerson = v
            if v then
                Config.ShowModel = true
                showModelToggle:SetValue(true)
            else
                Config.ShowModel = false
                showModelToggle:SetValue(false)
            end
        end
    })
    thirdPersonToggle:AddKeyPicker("ThirdPersonKeybind", { Default = "T", SyncToggleState = true, Mode = "Toggle", Text = "第三人称" })

    showModelToggle = VisualThirdPerson:AddToggle("ShowModel", {
        Text = "显示玩家模型", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ShowModel = v
            if Config.ThirdPerson and not v then
                SuppressedNotify("提示", "请关闭第三人称，再关闭显示模型", 3)
                showModelToggle:SetValue(true)
                Config.ShowModel = true
                return
            end
        end
    })

    VisualThirdPerson:AddDivider()
    VisualThirdPerson:AddSlider("OffsetX", { Text = "X 偏移", Default = Config.OffsetX, Min = -10, Max = 10, Rounding = 1, Callback = function(v)
        Config.OffsetX = v
    end })
    VisualThirdPerson:AddSlider("OffsetY", { Text = "Y 偏移", Default = Config.OffsetY, Min = -10, Max = 10, Rounding = 1, Callback = function(v)
        Config.OffsetY = v
    end })
    VisualThirdPerson:AddSlider("OffsetZ", { Text = "Z 偏移", Default = Config.OffsetZ, Min = -10, Max = 10, Rounding = 1, Callback = function(v)
        Config.OffsetZ = v
    end })
end

do
    local ESPLibrary = _G.ESPLibrary
    local ESPTab = Tabs.Visual
    local ESPTabbox = ESPTab:AddLeftTabbox()
    local ESPMain = ESPTabbox:AddTab("ESP")
    local ESPConfig = ESPTabbox:AddTab("配置")

    local espActiveFlags = { Player = false, NPC = false, Rare = false, Gun = false, Melee = false }
    local espInstances = {}
    local playerESPInstances = {}
    local espPriority = { Rare = 3, Gun = 2, Melee = 1 }

    local function removeESPForModel(model)
        if espInstances[model] then
            espInstances[model]:Destroy()
            espInstances[model] = nil
        end
    end

    local function clearAllESP()
        for _, inst in pairs(espInstances) do
            inst:Destroy()
        end
        espInstances = {}
        for _, inst in pairs(playerESPInstances) do
            inst:Destroy()
        end
        playerESPInstances = {}
    end

    local function addItemESP(model, color, name, espType)
        if not model or (not model:IsA("Model") and not model:IsA("BasePart")) then
            return
        end
        if espInstances[model] then
            if espPriority[espInstances[model]._type] >= espPriority[espType] then
                return
            else
                removeESPForModel(model)
            end
        end
        local esp = ESPLibrary:Add({
            Name = name or model.Name, Model = model, Color = color,
            MaxDistance = Config.ESPMaxDistance or 500, TextSize = 17, ESPType = "Highlight",
            FillColor = color, OutlineColor = color,
            FillTransparency = Config.ESPTransparency or 0.5, OutlineTransparency = 0,
            Tracer = { Enabled = Config.ESPTracer or false, Color = color, From = "Mouse" },
            Arrow = { Enabled = true, Color = color },
            Box2D = { Enabled = Config.ESPBox2D or false, Color = color, Thickness = 2, Filled = false },
            Box3D = { Enabled = Config.ESPBox3D == true, Color = color, Thickness = 1.5 }
        })
        espInstances[model] = esp
        espInstances[model]._type = espType
        local conn
        conn = model.AncestryChanged:Connect(function()
            if not model:IsDescendantOf(Workspace) then
                removeESPForModel(model)
                conn:Disconnect()
            end
        end)
        model._espConn = conn
    end

    local function addNPCESP(model, color)
        if not model or not model:IsA("Model") or not model:FindFirstChildWhichIsA("Humanoid") then
            return
        end
        if espInstances[model] then
            return
        end
        local esp = ESPLibrary:Add({
            Name = model.Name, Model = model, Color = color,
            MaxDistance = Config.ESPMaxDistance or 500, TextSize = 17, ESPType = "Highlight",
            FillColor = color, OutlineColor = color,
            FillTransparency = Config.ESPTransparency or 0.5, OutlineTransparency = 0,
            Tracer = { Enabled = Config.ESPTracer or false, Color = color, From = "Mouse" },
            Arrow = { Enabled = true, Color = color },
            Box2D = { Enabled = Config.ESPBox2D or false, Color = color, Thickness = 2, Filled = false },
            Box3D = { Enabled = Config.ESPBox3D == true, Color = color, Thickness = 1.5 }
        })
        espInstances[model] = esp
        espInstances[model]._type = "NPC"
        local conn
        conn = model.AncestryChanged:Connect(function()
            if not model:IsDescendantOf(Workspace) then
                removeESPForModel(model)
                conn:Disconnect()
            end
        end)
        model._espConn = conn
    end

    local function addPlayerESP(player, color)
        if player == LocalPlayer then
            return
        end
        local char = player.Character
        if not char then
            return
        end
        if playerESPInstances[player] then
            playerESPInstances[player]:Destroy()
            playerESPInstances[player] = nil
        end
        local esp = ESPLibrary:Add({
            Name = player.Name, Model = char, Color = color,
            MaxDistance = Config.ESPMaxDistance or 500, TextSize = 17, ESPType = "Highlight",
            FillColor = color, OutlineColor = color,
            FillTransparency = Config.ESPTransparency or 0.5, OutlineTransparency = 0,
            Tracer = { Enabled = Config.ESPTracer or false, Color = color, From = "Mouse" },
            Arrow = { Enabled = true, Color = color },
            Box2D = { Enabled = Config.ESPBox2D or false, Color = color, Thickness = 2, Filled = false },
            Box3D = { Enabled = Config.ESPBox3D == true, Color = color, Thickness = 1.5 }
        })
        playerESPInstances[player] = esp
    end

    local function updateAllESPSettings()
        local function applySettings(esp)
            if not esp then return end
            pcall(function() esp.Tracer.Enabled = Config.ESPTracer == true end)
            pcall(function() esp.FillTransparency = Config.ESPTransparency or 0.5 end)
            pcall(function() esp.Box2D.Enabled = Config.ESPBox2D == true end)
            
            pcall(function() esp.Box3D.Enabled = (Config.ESPBox3D == true) end)
            pcall(function() esp.MaxDistance = math.clamp(tonumber(Config.ESPMaxDistance) or 500, 1, 10000) end)
        end
        for _, esp in pairs(espInstances) do applySettings(esp) end
        for _, esp in pairs(playerESPInstances) do applySettings(esp) end
    end

    local function scanAllNPCs(color, enabled)
        if not enabled then
            for model, inst in pairs(espInstances) do
                if inst._type == "NPC" then
                    removeESPForModel(model)
                end
            end
            return
        end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildWhichIsA("Humanoid") then
                if not Players:GetPlayerFromCharacter(obj) then
                    addNPCESP(obj, color)
                end
            end
        end
    end

    local function scanItemsByList(itemList, color, enabled, flag)
        if not enabled then
            for model, inst in pairs(espInstances) do
                if inst._type == flag then
                    removeESPForModel(model)
                end
            end
            return
        end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart")) and table.find(itemList, obj.Name) then
                if not espInstances[obj] then
                    addItemESP(obj, color, obj.Name, flag)
                elseif espPriority[flag] > espPriority[espInstances[obj]._type] then
                    removeESPForModel(obj)
                    addItemESP(obj, color, obj.Name, flag)
                end
            end
        end
    end

    Workspace.DescendantAdded:Connect(function(desc)
        if espActiveFlags.NPC then
            if desc:IsA("Model") and desc:FindFirstChildWhichIsA("Humanoid") then
                if not Players:GetPlayerFromCharacter(desc) then
                    addNPCESP(desc, Config.ESPAllNPCColor)
                end
            end
        end
        if espActiveFlags.Rare and table.find(RareItems, desc.Name) then
            addItemESP(desc, Config.ESPRareColor, desc.Name, "Rare")
        end
        if espActiveFlags.Gun and table.find(WeaponsList, desc.Name) then
            if not espInstances[desc] or espPriority["Rare"] <= espPriority[espInstances[desc]._type] then
                addItemESP(desc, Config.ESPGunColor, desc.Name, "Gun")
            end
        end
        if espActiveFlags.Melee and table.find(MeleeWeapons, desc.Name) then
            if not espInstances[desc] or (espPriority["Rare"] <= espPriority[espInstances[desc]._type] and espPriority["Gun"] <= espPriority[espInstances[desc]._type]) then
                addItemESP(desc, Config.ESPMeleeColor, desc.Name, "Melee")
            end
        end
    end)

    local playerToggle = ESPMain:AddToggle("ESPPlayer", {
        Text = "ESP 玩家", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPPlayer = v
            espActiveFlags.Player = v
            if v then
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer then
                        addPlayerESP(player, Config.ESPPlayerColor)
                    end
                end
            else
                for _, inst in pairs(playerESPInstances) do
                    inst:Destroy()
                end
                playerESPInstances = {}
            end
        end
    })
    playerToggle:AddColorPicker("ESPPlayerColor", {
        Default = Config.ESPPlayerColor, Title = "玩家颜色",
        Callback = function(c)
            Config.ESPPlayerColor = c
            if Config.ESPPlayer then
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer then
                        addPlayerESP(player, c)
                    end
                end
            end
        end
    })

    local npcToggle = ESPMain:AddToggle("ESPAllNPC", {
        Text = "ESP NPC", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPAllNPC = v
            espActiveFlags.NPC = v
            scanAllNPCs(Config.ESPAllNPCColor, v)
        end
    })
    npcToggle:AddColorPicker("ESPAllNPCColor", {
        Default = Config.ESPAllNPCColor, Title = "NPC 颜色",
        Callback = function(c)
            Config.ESPAllNPCColor = c
            if Config.ESPAllNPC then
                scanAllNPCs(c, true)
            end
        end
    })

    local rareEspToggle = ESPMain:AddToggle("ESPRare", {
        Text = "ESP 稀有物品", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPRare = v
            espActiveFlags.Rare = v
            scanItemsByList(RareItems, Config.ESPRareColor, v, "Rare")
        end
    })
    rareEspToggle:AddColorPicker("ESPRareColor", {
        Default = Config.ESPRareColor, Title = "稀有物品颜色",
        Callback = function(c)
            Config.ESPRareColor = c
            if Config.ESPRare then
                scanItemsByList(RareItems, c, true, "Rare")
            end
        end
    })

    local gunEspToggle = ESPMain:AddToggle("ESPGun", {
        Text = "ESP 枪械", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPGun = v
            espActiveFlags.Gun = v
            scanItemsByList(WeaponsList, Config.ESPGunColor, v, "Gun")
        end
    })
    gunEspToggle:AddColorPicker("ESPGunColor", {
        Default = Config.ESPGunColor, Title = "枪械颜色",
        Callback = function(c)
            Config.ESPGunColor = c
            if Config.ESPGun then
                scanItemsByList(WeaponsList, c, true, "Gun")
            end
        end
    })

    local meleeEspToggle = ESPMain:AddToggle("ESPMelee", {
        Text = "ESP 近战武器", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPMelee = v
            espActiveFlags.Melee = v
            scanItemsByList(MeleeWeapons, Config.ESPMeleeColor, v, "Melee")
        end
    })
    meleeEspToggle:AddColorPicker("ESPMeleeColor", {
        Default = Config.ESPMeleeColor, Title = "近战颜色",
        Callback = function(c)
            Config.ESPMeleeColor = c
            if Config.ESPMelee then
                scanItemsByList(MeleeWeapons, c, true, "Melee")
            end
        end
    })

    ESPConfig:AddToggle("ESPTracer", {
        Text = "启用追踪射线", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPTracer = v
            updateAllESPSettings()
        end
    })
    ESPConfig:AddSlider("ESPTransparency", {
        Text = "填充透明度", Default = 0.5, Min = 0, Max = 1, Rounding = 2,
        Callback = function(v)
            Config.ESPTransparency = v
            updateAllESPSettings()
        end
    })
    ESPConfig:AddToggle("ESPBox3D", {
        Text = "3D 方框", Default = true,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPBox3D = (v == true)
            updateAllESPSettings()
            task.defer(updateAllESPSettings)
        end
    })
    ESPConfig:AddSlider("ESPMaxDistance", {
        Text = "ESP 最大定位距离",
        Default = math.clamp(tonumber(Config.ESPMaxDistance) or 500, 1, 10000),
        Min = 1, Max = 10000, Rounding = 0,
        Callback = function(v)
            Config.ESPMaxDistance = math.clamp(math.floor(tonumber(v) or 500), 1, 10000)
            updateAllESPSettings()
        end
    })

    ESPConfig:AddToggle("ESPBox2D", {
        Text = "2D 方框", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.ESPBox2D = v
            updateAllESPSettings()
        end
    })

    Library:OnUnload(function()
        clearAllESP()
    end)

    Players.PlayerAdded:Connect(function(player)
        if espActiveFlags.Player then
            player.CharacterAdded:Connect(function()
                task.wait(0.5)
                if espActiveFlags.Player then
                    addPlayerESP(player, Config.ESPPlayerColor)
                end
            end)
        end
    end)
    Players.PlayerRemoving:Connect(function(player)
        if playerESPInstances[player] then
            playerESPInstances[player]:Destroy()
            playerESPInstances[player] = nil
        end
    end)
end

do
    