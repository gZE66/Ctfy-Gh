-- Player / Main 功能模块。
do
    local autoRoadRunning = false
    local ignoreAutoRoadCallback = false
    local autoRoadCoroutine = nil

    local function stopAutoRoad()
        autoRoadRunning = false
        if autoRoadCoroutine then
            autoRoadCoroutine = nil
        end
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildWhichIsA("Humanoid")
            if hum then
                hum.PlatformStand = false
                hum.AutoRotate = true
            end
        end
    end

    local function startAutoRoad()
        if autoRoadRunning then
            return
        end
        autoRoadRunning = true
        autoRoadCoroutine = task.spawn(function()
            local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
            local humanoid = character:WaitForChild("Humanoid")
            humanoid.PlatformStand = true
            humanoid.AutoRotate = false

            local roadsContainer = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Roads")
            if not roadsContainer then
                autoRoadRunning = false
                return
            end

            local function getRoadPosition(road)
                if road:IsA("BasePart") then
                    return road.Position
                elseif road:IsA("Model") then
                    local primary = road.PrimaryPart
                    if primary then
                        return primary.Position
                    end
                    for _, part in ipairs(road:GetDescendants()) do
                        if part:IsA("BasePart") then
                            return part.Position
                        end
                    end
                end
                return nil
            end

            local function getAllRoads()
                local roads = {}
                for _, child in ipairs(roadsContainer:GetChildren()) do
                    local pos = getRoadPosition(child)
                    if pos then
                        table.insert(roads, { obj = child, pos = pos })
                    end
                end
                return roads
            end

            local function moveBackward()
                local currentPos = humanoidRootPart.Position
                humanoidRootPart.CFrame = CFrame.new(currentPos.X, currentPos.Y, currentPos.Z - 10)
            end

            local globalMinZ = math.huge
            local TOLERANCE = 0.001

            while autoRoadRunning do
                local roads = getAllRoads()
                table.sort(roads, function(a, b)
                    return a.pos.Z < b.pos.Z
                end)
                if #roads == 0 then
                    while autoRoadRunning do
                        moveBackward()
                        task.wait()
                        if #getAllRoads() > 0 then
                            break
                        end
                    end
                    continue
                end
                local minData = roads[1]
                local minZ = minData.pos.Z
                if minZ < globalMinZ - TOLERANCE then
                    local targetPos = minData.pos
                    humanoidRootPart.CFrame = CFrame.new(targetPos.X, targetPos.Y + 50, targetPos.Z)
                    globalMinZ = minZ
                else
                    while autoRoadRunning do
                        moveBackward()
                        task.wait()
                        local newRoads = getAllRoads()
                        table.sort(newRoads, function(a, b)
                            return a.pos.Z < b.pos.Z
                        end)
                        if #newRoads > 0 and newRoads[1].pos.Z < globalMinZ - TOLERANCE then
                            break
                        end
                    end
                end
            end
            if humanoid then
                humanoid.PlatformStand = false
                humanoid.AutoRotate = true
            end
            autoRoadRunning = false
        end)
    end

    local MainLeft = Tabs.Main:AddLeftGroupbox({
        Name = "主要功能",
        IconName = "pointer",
        Description = "自动道路、自动收集瓶盖、神秘卖家与道具",
    })

    MainLeft:AddToggle("AutoRoad", {
        Text = "自动道路", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            if ignoreAutoRoadCallback then
                return
            end
            Config.AutoRoad = Value
            if Value then
                startAutoRoad()
            else
                stopAutoRoad()
            end
        end,
    })

    CapsToggle = MainLeft:AddToggle("AutoCollectCaps", {
        Text = "自动收集瓶盖", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.Caps = Value
            if Value then
                startCapsCollection()
            end
        end,
    })
    CapsToggle:AddKeyPicker("CapsKeybind", { Default = "C", SyncToggleState = true, Mode = "Toggle", Text = "自动收集瓶盖" })

    MainLeft:AddDivider()
    MainLeft:AddLabel("神秘卖家")
    MainLeft:AddToggle("FindRandomShop", {
        Text = "寻找神秘卖家", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.FindRandomShop = Value
            if Value then
                task.spawn(function()
                    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                    local hrp = char:WaitForChild("HumanoidRootPart")
                    local shop = Workspace.Map.Misc:FindFirstChild("RandomShop")
                    if shop then
                        SuppressedNotify("神秘买家", "已找到神秘卖家", 3)
                        hrp.CFrame = CFrame.new(shop:GetPivot().Position + Vector3.new(0, 20, 0))
                        return
                    end
                    while Config.FindRandomShop do
                        local currentPos = hrp.Position
                        hrp.CFrame = CFrame.new(currentPos.X, currentPos.Y, currentPos.Z - 10)
                        task.wait()
                        shop = Workspace.Map.Misc:FindFirstChild("RandomShop")
                        if shop then
                            SuppressedNotify("神秘买家", "已找到神秘卖家", 3)
                            hrp.CFrame = CFrame.new(shop:GetPivot().Position + Vector3.new(0, 20, 0))
                            break
                        end
                    end
                end)
            end
        end,
    })
    MainLeft:AddSlider("RandomShopDelay", {
        Text = "拉杆延迟", Default = 0.5, Min = 0.5, Max = 1.5, Rounding = 3,
        Callback = function(v)
            Config.RandomShopDelay = v
        end,
    })
    MainLeft:AddToggle("AutoUseRandomShop", {
        Text = "自动使用神秘卖家", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.AutoUseRandomShop = Value
            if Value then
                task.spawn(function()
                    SuppressedNotify("神秘买家", "正在检查神秘买家是否存在", 3)
                    local randomShop
                    repeat
                        randomShop = Workspace.Map.Misc:FindFirstChild("RandomShop")
                        task.wait(0.5)
                    until randomShop or not Config.AutoUseRandomShop
                    if not Config.AutoUseRandomShop then
                        return
                    end
                    task.wait(1)
                    SuppressedNotify("神秘买家", "已找到神秘买家，正在自动拉拉杆", 3)
                    while Config.AutoUseRandomShop do
                        local buyLever = randomShop:FindFirstChild("BUY_LEVER")
                        local handle = buyLever and buyLever:FindFirstChild("Handle")
                        local activate = handle and handle:FindFirstChild("Activate")
                        if activate then
                            activate:FireServer()
                        end
                        task.wait(Config.RandomShopDelay)
                    end
                end)
            end
        end,
    })
    MainLeft:AddToggle("AutoDeleteUselessItems", {
        Text = "自动删除无用物品", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.AutoDeleteUselessItems = v
            if v then
                task.spawn(function()
                    while Config.AutoDeleteUselessItems do
                        if Config.AutoUseRandomShop then
                            local fixedExclude = { ["Bandage"] = true, ["First Aid Kit"] = true }
                            local categoryExclude = {}
                            if Config.ExcludedCategories then
                                for _, cat in ipairs(Config.ExcludedCategories) do
                                    local items = CategoryItemMap[cat]
                                    if items then
                                        for _, name in ipairs(items) do
                                            categoryExclude[name] = true
                                        end
                                    end
                                end
                            end
                            local excludeAll = {}
                            for k, v2 in pairs(fixedExclude) do
                                excludeAll[k] = v2
                            end
                            for k, v2 in pairs(categoryExclude) do
                                excludeAll[k] = v2
                            end
                            for _, obj in ipairs(Workspace:GetDescendants()) do
                                if (obj:IsA("Model") or obj:IsA("BasePart")) and allItemsSet[obj.Name] and not excludeAll[obj.Name] then
                                    pcall(function()
                                        ReplicatedStorage.teleport:FireServer(obj, Vector3.new(math.huge, math.huge, math.huge))
                                    end)
                                end
                            end
                        end
                        task.wait(Config.DeleteInterval or 2)
                    end
                end)
            end
        end
    })
    MainLeft:AddSlider("DeleteInterval", {
        Text = "删除检查间隔", Default = 2, Min = 0.5, Max = 5, Rounding = 1,
        Callback = function(v)
            Config.DeleteInterval = v
        end
    })

    local categoryValues = { "稀有物品", "武器", "食物", "爆炸物", "近战武器" }
    MainLeft:AddDropdown("ExcludedCategories", {
        Values = categoryValues, Default = { 1 }, Multi = true,
        Text = "排除物品种类", Tooltip = "选中后，这些种类的物品将不会被删除",
        Callback = function(Value)
            local selected = {}
            for k, v in pairs(Value) do
                if v then
                    table.insert(selected, k)
                end
            end
            Config.ExcludedCategories = selected
        end
    })
    task.spawn(function()
        Options.ExcludedCategories:SetValue({ ["稀有物品"] = true })
    end)

    MainLeft:AddDivider()
    MainLeft:AddLabel("道具")
    MainLeft:AddButton("获取伤害道具", function()
        if LocalPlayer.Backpack:FindFirstChild("伤害工具") or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("伤害工具")) then
            return
        end
        local tool = Instance.new("Tool")
        tool.Name = "伤害工具"
        tool.RequiresHandle = false
        tool.Parent = LocalPlayer.Backpack
        tool.Activated:Connect(function()
            local target = LocalPlayer:GetMouse().Target
            if target then
                local model = target:FindFirstAncestorOfClass("Model")
                if model then
                    for _ = 1, 30 do
                        ReplicatedStorage.Network.GunFramework_RequestDamage:FireServer(
                            ReplicatedStorage.Assets.Tools.Weapons.Pistol, model
                        )
                    end
                end
            end
        end)
    end)
    MainLeft:AddButton("获取删除道具", function()
        if LocalPlayer.Backpack:FindFirstChild("删除工具") or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("删除工具")) then
            return
        end
        local tool = Instance.new("Tool")
        tool.Name = "删除工具"
        tool.RequiresHandle = false
        tool.Parent = LocalPlayer.Backpack
        tool.Activated:Connect(function()
            local target = LocalPlayer:GetMouse().Target
            if target then
                local model = target:FindFirstAncestorOfClass("Model")
                if model then
                    ReplicatedStorage.teleport:FireServer(model, Vector3.new(math.huge, math.huge, math.huge))
                end
            end
        end)
    end)
    MainLeft:AddButton("无限跳跃", function()
        loadstring(game:HttpGet('https://pastefy.app/2ZKdOO9N/raw', true))()
    end)
    MainLeft:AddButton("无限体力", function()
        loadstring(game:HttpGet('https://pastefy.app/uqDKxjaZ/raw', true))()
    end)
    MainLeft:AddButton("获取所有里程碑徽章", function()
        if LocalPlayer.Character then
            LocalPlayer.Character:PivotTo(CFrame.new(-41953.453125, 539.2250366210938, -592186.0625))
            task.wait(1)
            LocalPlayer.Character:PivotTo(CFrame.new(204.46109008789063, 9.159839630126953, 7856.9755859375))
        end
    end)
    MainLeft:AddButton("吃食物", function()
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:FindFirstChild('hunger') then
                ReplicatedStorage:WaitForChild('eat'):InvokeServer(child)
                return
            end
        end
    end)
end

do
    local MainLeftKillAura = Tabs.Main:AddRightGroupbox({
        Name = "杀戮光环",
        IconName = "sword",
        Description = "杀戮光环",
    })
    MainLeftKillAura:AddToggle("KillAura", {
        Text = "启用杀戮光环", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.KillAura = Value
            if Value then
                task.spawn(function()
                    local event = ReplicatedStorage.Network.GunFramework_RequestDamage
                    local weapon = ReplicatedStorage.Assets.Tools.Weapons.Pistol
                    while Config.KillAura do
                        local npcs = {}
                        for _, obj in ipairs(Workspace:GetDescendants()) do
                            if obj:IsA("Model") and obj:FindFirstChildWhichIsA("Humanoid") then
                                if not Players:GetPlayerFromCharacter(obj) then
                                    local hum = obj:FindFirstChildWhichIsA("Humanoid")
                                    if hum and hum.Health > 0 then
                                        table.insert(npcs, obj)
                                    end
                                end
                            end
                        end
                        for _, npc in ipairs(npcs) do
                            if npc and npc:IsDescendantOf(Workspace) then
                                local hum = npc:FindFirstChildWhichIsA("Humanoid")
                                if hum and hum.Health > 0 then
                                    for _ = 1, Config.KillAuraCount do
                                        event:FireServer(weapon, npc)
                                    end
                                end
                            end
                        end
                        task.wait(0.1)
                    end
                end)
            end
        end
    })
    MainLeftKillAura:AddSlider("KillAuraDelay", {
        Text = "攻击间隔", Default = 0.1, Min = 0.05, Max = 0.5, Rounding = 2,
        Callback = function(v) end
    })
    MainLeftKillAura:AddInput("KillAuraCount", {
        Text = "单次攻击次数", Default = "10", Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 1 then
                Config.KillAuraCount = num
            end
        end
    })
end

local getCargoParts, getAllCargoContainers
do
    getCargoParts = function(container)
        local parts = {}
        if not container then
            return parts
        end
        local model = container:FindFirstChild("Model")
        if not model then
            return parts
        end
        for _, part in ipairs(model:GetChildren()) do
            table.insert(parts, part)
        end
        return parts
    end

    getAllCargoContainers = function()
        local result = {}
        for _, child in ipairs(Workspace:GetChildren()) do
            if child.Name == "Cargo" then
                local crates = child:FindFirstChild("Crates")
                if crates then
                    local actualCrates = crates:FindFirstChild("ActualCrates")
                    if actualCrates then
                        for _, container in ipairs(actualCrates:GetChildren()) do
                            if container:FindFirstChild("Model") then
                                table.insert(result, container)
                            end
                        end
                    end
                end
            end
        end
        return result
    end

    local autoOpenCargoRunning = false
    local autoOpenCargoGeneration = 0

    local function processCargoFast(dragEvent)
        local containers = getAllCargoContainers()
        for _, container in ipairs(containers) do
            if not Config.AutoOpenCargo then
                break
            end
            local parts = getCargoParts(container)
            for _, part in ipairs(parts) do
                if not Config.AutoOpenCargo then
                    break
                end
                task.spawn(function()
                    pcall(function()
                        if part and part.Parent then
                            dragEvent:InvokeServer(part, true)
                        end
                    end)
                end)
            end
        end
    end

    local function processCargoSequential(dragEvent)
        local containers = getAllCargoContainers()
        for _, container in ipairs(containers) do
            if not Config.AutoOpenCargo then
                break
            end
            local parts = getCargoParts(container)
            for _, part in ipairs(parts) do
                if not Config.AutoOpenCargo then
                    break
                end
                if part and part.Parent then
                    pcall(function()
                        dragEvent:InvokeServer(part, true)
                    end)
                    task.wait(0.05)
                end
            end
            task.wait(0.1)
        end
    end

    local function startAutoOpenCargo()
        if autoOpenCargoRunning then
            return
        end
        autoOpenCargoRunning = true
        autoOpenCargoGeneration = autoOpenCargoGeneration + 1
        local generation = autoOpenCargoGeneration
        task.spawn(function()
            local dragEvent = ReplicatedStorage:FindFirstChild("drag")
            if not dragEvent then
                Config.AutoOpenCargo = false
                if Toggles.AutoOpenCargo then
                    Toggles.AutoOpenCargo:SetValue(false)
                end
                autoOpenCargoRunning = false
                return
            end
            while Config.AutoOpenCargo and generation == autoOpenCargoGeneration do
                if Config.AutoOpenCargoSequential then
                    processCargoSequential(dragEvent)
                else
                    processCargoFast(dragEvent)
                end
                task.wait(0.5)
            end
            autoOpenCargoRunning = false
        end)
    end

    local MainLeftCargo = Tabs.Other:AddLeftGroupbox({
        Name = "自动开箱",
        IconName = "package",
        Description = "自动打开地图上的所有货箱",
    })
    MainLeftCargo:AddToggle("AutoOpenCargo", {
        Text = "自动开箱", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.AutoOpenCargo = Value
            if Value then
                startAutoOpenCargo()
            else
                autoOpenCargoGeneration = autoOpenCargoGeneration + 1
            end
        end
    })
    MainLeftCargo:AddToggle("AutoOpenCargoSequential", {
        Text = "逐箱开箱", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.AutoOpenCargoSequential = Value
        end
    })
end
