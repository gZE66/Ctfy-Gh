-- Gao hub 1.15 功能模块：06_VehiclesAndFlight。
local VehicleGroup = Tabs.Vehicle:AddLeftGroupbox({
        Name = "车辆",
        IconName = "truck",
        Description = "一些车辆属性",
    })
    local vehicleList = {}
    local vehicleDict = {}
    local function ScanVehicles()
        local newDict = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA('RemoteEvent') and d.Name == 'connection' then
                newDict[d.Parent.Name] = d.Parent
            end
        end
        for name, obj in pairs(newDict) do
            if not vehicleDict[name] then
                vehicleDict[name] = obj
                table.insert(vehicleList, name)
            end
        end
    end
    ScanVehicles()

    local selectedVehicle = vehicleList[1]
    local vehicleDropdown
    local function RefreshVehicleDropdown()
        ScanVehicles()
        if vehicleDropdown then
            vehicleDropdown:SetValues(vehicleList, vehicleList[1])
        end
        selectedVehicle = vehicleDict[vehicleList[1]]
    end

    vehicleDropdown = VehicleGroup:AddDropdown("SelectVehicle", {
        Values = vehicleList, Default = vehicleList[1] or "无车辆",
        Text = "选择车辆",
        Callback = function(v)
            selectedVehicle = vehicleDict[v]
        end,
    })
    VehicleGroup:AddButton("刷新车辆", RefreshVehicleDropdown)
    VehicleGroup:AddButton("传送到选中车辆", function()
        if selectedVehicle and LocalPlayer.Character then
            LocalPlayer.Character:PivotTo(selectedVehicle:GetPivot() * CFrame.new(0, 10, 0))
        end
    end)
    VehicleGroup:AddButton("带来选中车辆", function()
        if selectedVehicle and LocalPlayer.Character then
            local pos = LocalPlayer.Character:GetPivot() * CFrame.new(0, 10, -30)
            TeleportItem(selectedVehicle, pos.Position)
        end
    end)
    VehicleGroup:AddToggle("GasInSelectedVehicle", {
        Text = "给选中车辆加汽油", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.Vehicle = Value
            task.spawn(function()
                while Config.Vehicle and selectedVehicle do
                    local tank = selectedVehicle:FindFirstChild('Misc') and selectedVehicle.Misc:FindFirstChild('tank') and selectedVehicle.Misc.tank:FindFirstChild('main') and selectedVehicle.Misc.tank.main:FindFirstChild('tank')
                    if tank then
                        ReplicatedStorage.fill:FireServer(tank, ReplicatedStorage.Assets.Liquids.GasCan.main.tank)
                    end
                    task.wait()
                end
            end)
        end
    })
    VehicleGroup:AddToggle("DieselInSelectedVehicle", {
        Text = "给选中车辆加柴油", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.Vehicle = Value
            task.spawn(function()
                while Config.Vehicle and selectedVehicle do
                    local tank = selectedVehicle:FindFirstChild('Misc') and selectedVehicle.Misc:FindFirstChild('tank') and selectedVehicle.Misc.tank:FindFirstChild('main') and selectedVehicle.Misc.tank.main:FindFirstChild('tank')
                    if tank then
                        ReplicatedStorage.fill:FireServer(tank, ReplicatedStorage.Assets.Liquids.DieselCan.main.tank)
                    end
                    task.wait()
                end
            end)
        end
    })
    VehicleGroup:AddToggle("OilInEngine", {
        Text = "给引擎加机油", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.Vehicle = Value
            task.spawn(function()
                while Config.Vehicle do
                    for _, child in ipairs(Workspace:GetChildren()) do
                        if child.Name == 'Engine' then
                            local tank = child:FindFirstChild('tank') and child.tank:FindFirstChild('main') and child.tank.main:FindFirstChild('tank')
                            if tank then
                                ReplicatedStorage.fill:FireServer(tank, ReplicatedStorage.Assets.Liquids.OilCan.main.tank)
                            end
                        end
                    end
                    for _, child in ipairs(Workspace:GetChildren()) do
                        if child:IsA('Model') then
                            for _, sub in ipairs(child:GetChildren()) do
                                if sub.Name == 'Engine' then
                                    local tank = sub:FindFirstChild('tank') and sub.tank:FindFirstChild('main') and sub.tank.main:FindFirstChild('tank')
                                    if tank then
                                        ReplicatedStorage.fill:FireServer(tank, ReplicatedStorage.Assets.Liquids.OilCan.main.tank)
                                    end
                                end
                            end
                        end
                    end
                    task.wait()
                end
            end)
        end
    })
    VehicleGroup:AddToggle("WaterInRadiator", {
        Text = "给散热器加水", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.Vehicle = Value
            task.spawn(function()
                while Config.Vehicle do
                    for _, child in ipairs(Workspace:GetChildren()) do
                        if child.Name == 'Radiator' or child.Name == 'radiator' then
                            local water = child:FindFirstChild('water') and child.water:FindFirstChild('main') and child.water.main:FindFirstChild('tank')
                            if water then
                                ReplicatedStorage.fill:FireServer(water, ReplicatedStorage.Assets.Liquids.WaterCan.main.tank)
                            end
                        end
                    end
                    for _, child in ipairs(Workspace:GetChildren()) do
                        if child:IsA('Model') then
                            for _, sub in ipairs(child:GetChildren()) do
                                if sub.Name == 'Radiator' or sub.Name == 'radiator' then
                                    local water = sub:FindFirstChild('water') and sub.water:FindFirstChild('main') and sub.water.main:FindFirstChild('tank')
                                    if water then
                                        ReplicatedStorage.fill:FireServer(water, ReplicatedStorage.Assets.Liquids.WaterCan.main.tank)
                                    end
                                end
                            end
                        end
                    end
                    task.wait()
                end
            end)
        end
    })
    VehicleGroup:AddToggle("InfFuel", {
        Text = "无限燃料（先启动车辆）", Default = false,
        Callback = function(Value)
            PlayToggleSound(Value)
            Config.Vehicle = Value
            task.spawn(function()
                while Config.Vehicle and selectedVehicle do
                    if selectedVehicle.connection then
                        selectedVehicle.connection:FireServer(selectedVehicle.values.rpm, -math.huge)
                    end
                    task.wait(0.1)
                end
            end)
        end
    })
    VehicleGroup:AddButton("移除速度限制", function()
        for _, child in ipairs(Workspace:GetChildren()) do
            if child.Name == 'Engine' and child:FindFirstChild('maxgear') then
                child.maxgear.Value = math.huge
            end
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if sub.Name == 'Engine' and sub:FindFirstChild('maxgear') then
                        sub.maxgear.Value = math.huge
                    end
                end
            end
        end
    end)
    VehicleGroup:AddInput("VehicleSpeed", {
        Text = "设置车辆速度", Default = "", Placeholder = "输入数字", Numeric = true,
        Callback = function(v)
            local speed = tonumber(v)
            if not speed then
                return
            end
            for _, child in ipairs(Workspace:GetChildren()) do
                if child.Name == 'Engine' then
                    child.hp.Value = speed
                end
            end
            for _, child in ipairs(Workspace:GetChildren()) do
                if child:IsA('Model') then
                    for _, sub in ipairs(child:GetChildren()) do
                        if sub.Name == 'Engine' then
                            sub.hp.Value = speed
                        end
                    end
                end
            end
        end
    })
end

do
    local MainLeftFly = Tabs.Vehicle:AddRightGroupbox({
        Name = "飞车",
        IconName = "plane",
        Description = "启用飞行控制十字键来飞行",
    })
    local flyEnabled = false
    local flySpeed = Config.FlySpeed
    local bv, bg
    local flyRenderConn, flyCharConn
    local flyScreenGui
    local flyButtons = {}
    local flyDraggingEnabled = false
    local flySpeedLabel

    local function createFlyGUI()
        if flyScreenGui then
            return
        end
        flyScreenGui = Instance.new("ScreenGui")
        flyScreenGui.Name = "FlyControlGUI"
        flyScreenGui.ResetOnSpawn = false
        flyScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

        local bgFrame = Instance.new("Frame")
        bgFrame.Size = UDim2.new(0, 160, 0, 160)
        bgFrame.Position = UDim2.new(0, 20, 1, -180)
        bgFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        bgFrame.BackgroundTransparency = 1
        bgFrame.BorderSizePixel = 0
        bgFrame.Parent = flyScreenGui
        local bgCorner = Instance.new("UICorner")
        bgCorner.CornerRadius = UDim.new(0, 8)
        bgCorner.Parent = bgFrame

        local buttonSize = 50

        local function makeButton(text, dirVec)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, buttonSize, 0, buttonSize)
            btn.BackgroundColor3 = Color3.new(0, 0, 0)
            btn.BackgroundTransparency = 0.5
            btn.Text = text
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.GothamBold
            btn.TextScaled = true
            btn.AutoButtonColor = false
            btn.Parent = bgFrame

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 6)
            corner.Parent = btn
            btn:SetAttribute("Direction", dirVec)

            local dragging = false
            local dragStartMousePos = Vector2.new()
            local btnStartPos = UDim2.new()

            local function updatePos(input)
                if not dragging then
                    return
                end
                local delta = input.Position - dragStartMousePos
                btn.Position = UDim2.new(btnStartPos.X.Scale, btnStartPos.X.Offset + delta.X, btnStartPos.Y.Scale, btnStartPos.Y.Offset + delta.Y)
            end

            UserInputService.InputBegan:Connect(function(input)
                if not flyDraggingEnabled then
                    return
                end
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end
                local pos = input.Position
                local absPos = btn.AbsolutePosition
                local size = btn.AbsoluteSize
                if pos.X >= absPos.X and pos.X <= absPos.X + size.X and pos.Y >= absPos.Y and pos.Y <= absPos.Y + size.Y then
                    dragging = true
                    dragStartMousePos = input.Position
                    btnStartPos = btn.Position
                    local moveConn, endConn
                    moveConn = UserInputService.InputChanged:Connect(function(changed)
                        if changed.UserInputType == Enum.UserInputType.MouseMovement or changed.UserInputType == Enum.UserInputType.Touch then
                            updatePos(changed)
                        end
                    end)
                    endConn = UserInputService.InputEnded:Connect(function(ended)
                        if ended.UserInputType == Enum.UserInputType.MouseButton1 or ended.UserInputType == Enum.UserInputType.Touch then
                            dragging = false
                            if moveConn then
                                moveConn:Disconnect()
                            end
                            if endConn then
                                endConn:Disconnect()
                            end
                        end
                    end)
                end
            end)

            local buttonHeld = false
            local holdInput = nil

            local function stopFlyMovement()
                buttonHeld = false
                holdInput = nil
                local char = LocalPlayer.Character
                if not char then
                    return
                end
                local root = char:FindFirstChild("HumanoidRootPart")
                if not root then
                    return
                end
                local currentBV = root:FindFirstChild("FlyBV")
                if currentBV then
                    currentBV.Velocity = Vector3.new()
                end
            end

            local function startFlyMovement(input)
                if not flyEnabled then
                    return
                end
                if buttonHeld then
                    return
                end
                if flyDraggingEnabled and dragging then
                    return
                end
                local char = LocalPlayer.Character
                if not char then
                    return
                end
                local root = char:FindFirstChild("HumanoidRootPart")
                if not root then
                    return
                end
                if not root:FindFirstChild("FlyBV") then
                    return
                end

                buttonHeld = true
                holdInput = input
                task.spawn(function()
                    while buttonHeld and flyEnabled do
                        local currentChar = LocalPlayer.Character
                        if not currentChar then
                            break
                        end
                        local currentRoot = currentChar:FindFirstChild("HumanoidRootPart")
                        if not currentRoot then
                            break
                        end
                        local currentBV = currentRoot:FindFirstChild("FlyBV")
                        if not currentBV then
                            break
                        end
                        local camera = workspace.CurrentCamera
                        if camera then
                            local dir = btn:GetAttribute("Direction")
                            local velocity = camera.CFrame.RightVector * dir.X * flySpeed - camera.CFrame.LookVector * dir.Z * flySpeed
                            currentBV.Velocity = velocity
                        end
                        RunService.RenderStepped:Wait()
                    end
                    stopFlyMovement()
                end)
            end

            btn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    startFlyMovement(input)
                end
            end)
            btn.InputEnded:Connect(function(input)
                if input == holdInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    stopFlyMovement()
                end
            end)

            return btn
        end

        local btnFront = makeButton("前", Vector3.new(0, 0, -1))
        btnFront.Position = UDim2.new(0.5, -buttonSize / 2, 0, 0)
        local btnBack = makeButton("后", Vector3.new(0, 0, 1))
        btnBack.Position = UDim2.new(0.5, -buttonSize / 2, 1, -buttonSize)
        local btnLeft = makeButton("左", Vector3.new(-1, 0, 0))
        btnLeft.Position = UDim2.new(0, 0, 0.5, -buttonSize / 2)
        local btnRight = makeButton("右", Vector3.new(1, 0, 0))
        btnRight.Position = UDim2.new(1, -buttonSize, 0.5, -buttonSize / 2)

        flyButtons = { btnFront, btnBack, btnLeft, btnRight }

        flySpeedLabel = Instance.new("TextLabel")
        flySpeedLabel.Size = UDim2.new(0, 60, 0, 20)
        flySpeedLabel.Position = UDim2.new(0.5, -30, 1, 10)
        flySpeedLabel.BackgroundTransparency = 1
        flySpeedLabel.Text = "速度: " .. tostring(flySpeed)
        flySpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        flySpeedLabel.Font = Enum.Font.Gotham
        flySpeedLabel.TextSize = 14
        flySpeedLabel.Parent = bgFrame
    end

    local function destroyFlyGUI()
        if flyScreenGui then
            flyScreenGui:Destroy()
            flyScreenGui = nil
            flyButtons = {}
        end
    end

    local function updateFlySpeedLabel()
        if flySpeedLabel and flySpeedLabel.Parent then
            flySpeedLabel.Text = "速度: " .. tostring(flySpeed)
        end
    end

    local function enableFly()
        if flyEnabled then
            return
        end
        local char = LocalPlayer.Character
        if not char then
            return
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then
            return
        end
        local humanoid = char:FindFirstChildWhichIsA("Humanoid")
        if not humanoid then
            return
        end
        if not humanoid.Sit then
            humanoid.PlatformStand = true
        end
        flyEnabled = true

        flyRenderConn = RunService.RenderStepped:Connect(function()
            if not flyEnabled then
                return
            end
            local char2 = LocalPlayer.Character
            if not char2 then
                return
            end
            local currentHumanoid = char2:FindFirstChildWhichIsA("Humanoid")
            if not currentHumanoid then
                return
            end
            if not bg or bg.Parent ~= root then
                for _, part in ipairs(char2:GetDescendants()) do
                    if part:IsA("BasePart") and part ~= root then
                        if part:FindFirstChild("FlyBV") then
                            part.FlyBV:Destroy()
                        end
                        if part:FindFirstChild("FlyBG") then
                            part.FlyBG:Destroy()
                        end
                    end
                end
                if bv then
                    bv:Destroy()
                end
                if bg then
                    bg:Destroy()
                end
                bv = Instance.new("BodyVelocity")
                bv.Name = "FlyBV"
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.new()
                bv.Parent = root

                bg = Instance.new("BodyGyro")
                bg.Name = "FlyBG"
                bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                bg.P = 1000
                bg.D = 50
                bg.Parent = root
            end
            local camera = workspace.CurrentCamera
            if camera then
                bg.CFrame = camera.CFrame
            end
        end)

        flyCharConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.wait(0.5)
            if flyEnabled then
                local newHumanoid = newChar:FindFirstChildWhichIsA("Humanoid")
                if newHumanoid and not newHumanoid.Sit then
                    newHumanoid.PlatformStand = true
                end
            end
        end)
    end

    local function disableFly()
        flyEnabled = false
        if flyRenderConn then
            flyRenderConn:Disconnect()
            flyRenderConn = nil
        end
        if flyCharConn then
            flyCharConn:Disconnect()
            flyCharConn = nil
        end
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if part:FindFirstChild("FlyBV") then
                        part.FlyBV:Destroy()
                    end
                    if part:FindFirstChild("FlyBG") then
                        part.FlyBG:Destroy()
                    end
                end
            end
            local humanoid = char:FindFirstChildWhichIsA("Humanoid")
            if humanoid then
                humanoid.PlatformStand = false
            end
        end
        bv = nil
        bg = nil
        destroyFlyGUI()
    end

    local flyToggle = MainLeftFly:AddToggle("FlyEnabled", {
        Text = "启用飞车", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.FlyEnabled = v
            if v then
                createFlyGUI()
                enableFly()
            else
                disableFly()
            end
        end
    })
    flyToggle:AddKeyPicker("FlyKeybind", { Default = "F", SyncToggleState = true, Mode = "Toggle", Text = "飞车" })

    MainLeftFly:AddDivider()
    MainLeftFly:AddLabel("速度设置")
    local speedInputFly = MainLeftFly:AddInput("FlySpeedInput", {
        Text = "速度值", Default = tostring(Config.FlySpeed),
        Placeholder = "输入数字", Numeric = true,
        Callback = function(v)
            local num = tonumber(v)
            if num and num > 0 then
                flySpeed = num
                Config.FlySpeed = num
                updateFlySpeedLabel()
            end
        end
    })
    MainLeftFly:AddButton("应用速度", function()
        local val = speedInputFly:GetValue()
        local num = tonumber(val)
        if num and num > 0 then
            flySpeed = num
            Config.FlySpeed = num
            updateFlySpeedLabel()
            Notify("飞车", "速度已设为 " .. tostring(flySpeed), 2)
        end
    end)

    MainLeftFly:AddToggle("FlyAllowDrag", {
        Text = "允许拖拽十字键", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.FlyAllowDrag = v
            flyDraggingEnabled = v
        end
    })
    flyDraggingEnabled = Config.FlyAllowDrag

    if Config.FlyEnabled then
        task.wait(0.5)
        createFlyGUI()
        enableFly()
    end
end

do
    