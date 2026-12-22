-- PlayerManagement 功能模块。
do
    local OtherPlayer = Tabs.Other:AddRightGroupbox({
        Name = "玩家管理",
        IconName = "users",
        Description = "部分功能仅限老版本",
    })
    local playerList = {}
    for _, p in ipairs(Players:GetPlayers()) do
        table.insert(playerList, p.Name)
    end
    local selectedPlayer = playerList[1] or ""
    local playerDropdown

    local function refreshPlayerList()
        playerList = {}
        for _, p in ipairs(Players:GetPlayers()) do
            table.insert(playerList, p.Name)
        end
        if #playerList > 0 then
            selectedPlayer = playerList[1]
        end
        if playerDropdown then
            playerDropdown:SetValues(playerList, selectedPlayer)
        end
    end

    playerDropdown = OtherPlayer:AddDropdown("SelectPlayer", {
        Values = playerList, Default = playerList[1] or "",
        Text = "选择玩家",
        Callback = function(v)
            selectedPlayer = v
        end,
    })
    OtherPlayer:AddButton("刷新玩家列表", function()
        refreshPlayerList()
    end)
    OtherPlayer:AddButton("传送选中玩家到我这里", function()
        local player = Players:FindFirstChild(selectedPlayer)
        if player and player.Character then
            moveBuilding(player.Character, LocalPlayer.Character:GetPivot() + LocalPlayer.Character.HumanoidRootPart.CFrame.LookVector * 5)
        end
    end)
    OtherPlayer:AddButton("击杀选中玩家", function()
        local player = Players:FindFirstChild(selectedPlayer)
        if player and player.Character and player.Character:FindFirstChild('HumanoidRootPart') then
            ReplicatedStorage.drag:InvokeServer(player.Character.HumanoidRootPart, true)
            task.wait(0.5)
            player.Character.Humanoid.Health = 0
            task.wait(0.3)
            ReplicatedStorage.drag:InvokeServer(player.Character.HumanoidRootPart, false, 0, Vector3.new(0, 0, 0))
        end
    end)
    OtherPlayer:AddButton("传送怪物到选中玩家", function()
        local player = Players:FindFirstChild(selectedPlayer)
        if player and player.Character then
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA('Part') and d.Name == 'HumanoidRootPart' and not d.Anchored and d.Parent:FindFirstChildWhichIsA('Humanoid') and string.len(d.Parent.Humanoid.DisplayName) == 0 and d.Parent.Humanoid.Health > 0 then
                    moveBuilding(d.Parent, player.Character:GetPivot())
                end
            end
        end
    end)
    OtherPlayer:AddButton("击杀所有玩家", function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild('HumanoidRootPart') then
                ReplicatedStorage.drag:InvokeServer(p.Character.HumanoidRootPart, true)
                task.wait()
                p.Character.Humanoid.Health = 0
                task.wait()
                ReplicatedStorage.drag:InvokeServer(p.Character.HumanoidRootPart, false, 0, Vector3.new(0, 0, 0))
            end
        end
    end)
    OtherPlayer:AddButton("传送所有玩家到我这里", function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                moveBuilding(p.Character, LocalPlayer.Character:GetPivot() + LocalPlayer.Character.HumanoidRootPart.CFrame.LookVector * 5)
            end
        end
    end)
end

do
    local BackpackGroup = Tabs.Other:AddLeftGroupbox({
        Name = "背包",
        IconName = "backpack",
        Description = "获取背包",
    })
    local backpackValues = { "6x6背包", "8x8背包", "10x10背包" }
    local selectedBackpack = backpackValues[1]

    BackpackGroup:AddDropdown("BackpackSelect", {
        Values = backpackValues,
        Default = selectedBackpack,
        Text = "选择背包",
        Callback = function(v)
            selectedBackpack = v
        end
    })

    BackpackGroup:AddButton("获取背包", function()
        local targetName = "Backpack_6"
        if selectedBackpack == "8x8背包" then
            targetName = "Backpack_8"
        elseif selectedBackpack == "10x10背包" then
            targetName = "Backpack_10"
        end

        showBackpackWarning(function()
            for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
                if d.Name == targetName then
                    ReplicatedStorage.Network.BACKPACK_CREATE:InvokeServer(d)
                end
            end
        end)
    end)
end

do
    local MainRightBackpackDebug = Tabs.Other:AddRightGroupbox({
        Name = "背包调试",
        IconName = "package",
        Description = "用于背包10以上",
    })
    local backpackItemObjects = {}
    local backpackItemNames = {}
    local selectedBackpackItem = nil

    local function scanBackpackItems()
        backpackItemObjects = {}
        backpackItemNames = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if table.find(RareItems, obj.Name) or table.find(RareItems2, obj.Name) or table.find(WeaponsList, obj.Name) then
                if not backpackItemObjects[obj.Name] then
                    backpackItemObjects[obj.Name] = obj
                    table.insert(backpackItemNames, obj.Name)
                end
            end
        end
    end

    local itemDropdown = MainRightBackpackDebug:AddDropdown("BackpackItemSelect", {
        Values = {}, Default = "", Text = "选择物品",
        Callback = function(v)
            selectedBackpackItem = backpackItemObjects[v]
            Config.BackpackDebugSelectedItem = selectedBackpackItem
        end
    })

    MainRightBackpackDebug:AddButton("刷新物品列表", function()
        scanBackpackItems()
        itemDropdown:SetValues(backpackItemNames, backpackItemNames[1] or "")
        if backpackItemNames[1] then
            selectedBackpackItem = backpackItemObjects[backpackItemNames[1]]
            Config.BackpackDebugSelectedItem = selectedBackpackItem
        end
        Notify("背包调试", "已刷新物品列表，共找到 " .. #backpackItemNames .. " 个物品", 3)
    end)

    MainRightBackpackDebug:AddDivider()
    MainRightBackpackDebug:AddLabel("槽位选择")
    MainRightBackpackDebug:AddDropdown("BackpackSlot", {
        Values = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12" },
        Default = "1", Text = "选择槽位",
        Callback = function(v)
            Config.BackpackDebugSlot = tonumber(v)
        end
    })

    MainRightBackpackDebug:AddDivider()
    MainRightBackpackDebug:AddButton("将对象放入背包", function()
        if not selectedBackpackItem then
            return
        end
        if not selectedBackpackItem:IsDescendantOf(Workspace) then
            return
        end
        if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            return
        end
        ReplicatedStorage.Network.OPEN_INVENTORY:FireServer(LocalPlayer.Character.HumanoidRootPart.CFrame)
        task.wait(1.2)
        local slot = Config.BackpackDebugSlot or 1
        pcall(function()
            ReplicatedStorage.Network.BACKPACK_ADD:InvokeServer(slot, selectedBackpackItem)
        end)
    end)

    scanBackpackItems()
    itemDropdown:SetValues(backpackItemNames, backpackItemNames[1] or "")
    if backpackItemNames[1] then
        selectedBackpackItem = backpackItemObjects[backpackItemNames[1]]
        Config.BackpackDebugSelectedItem = selectedBackpackItem
    end
end


do
    local AirdropGroup = Tabs.Other:AddRightGroupbox({
        Name = "空投",
        IconName = "package-open",
        Description = "选择并呼叫空投",
    })
    local supplyValues = { "食物", "汽油", "武器", "汽车零件" }
    local selectedSupply = "食物"
    AirdropGroup:AddDropdown("SupplyTypeDropdown", {
        Values = supplyValues,
        Default = selectedSupply,
        Text = "选择空投类型",
        Callback = function(value)
            selectedSupply = value
            if value == "食物" then Config.SupplyType = "FOOD"
            elseif value == "汽油" then Config.SupplyType = "Gas"
            elseif value == "武器" then Config.SupplyType = "Weapons"
            elseif value == "汽车零件" then Config.SupplyType = "Car Parts" end
        end
    })
    AirdropGroup:AddButton("应用空投类型", function()
        local event = ReplicatedStorage:FindFirstChild("SupplyOperation")
        if not event then Notify("空投错误", "未找到 SupplyOperation 远程事件", 3) return end
        local typeName = Config.SupplyType or "FOOD"
        local ok, err = pcall(function() event:FireServer("SET_TYPE", typeName) end)
        if ok then Notify("空投", "已应用类型：" .. typeName, 2)
        else Notify("空投错误", tostring(err), 3) end
    end)
    AirdropGroup:AddButton("呼叫空投", function()
        local event = ReplicatedStorage:FindFirstChild("PurchaseForCaps")
        if not event then Notify("空投错误", "未找到 PurchaseForCaps 远程事件", 3) return end
        local ok, err = pcall(function() event:FireServer() end)
        if ok then Notify("空投", "已发送空投呼叫请求", 2)
        else Notify("空投错误", tostring(err), 3) end
    end)
end

do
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
