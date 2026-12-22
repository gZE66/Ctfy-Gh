-- Gao hub 1.15 功能模块：12_SettingsAndFinalize。
local MenuGroup = Tabs.Settings:AddLeftGroupbox({
        Name = "菜单",
        IconName = "settings",
        Description = "UI",
    })
    local keybindToggle = MenuGroup:AddToggle("KeybindMenuOpen", {
        Default = Library.KeybindFrame.Visible,
        Text = "打开按键绑定菜单",
        Callback = function(v)
            PlayToggleSound(v)
            Library.KeybindFrame.Visible = v
        end
    })
    Library.KeybindFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        keybindToggle:SetValue(Library.KeybindFrame.Visible)
    end)

    MenuGroup:AddToggle("ShowCustomCursor", {
        Text = "自定义光标", Default = true,
        Callback = function(v)
            PlayToggleSound(v)
            Library.ShowCustomCursor = v
        end
    })
    MenuGroup:AddDropdown("NotificationSide", {
        Values = { "左侧", "右侧" }, Default = "右侧", Text = "通知位置",
        Callback = function(v)
            Library:SetNotifySide(v)
        end
    })
    MenuGroup:AddDropdown("DPIDropdown", {
        Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },
        Default = "100%", Text = "DPI缩放",
        Callback = function(v)
            v = v:gsub("%%", "")
            Library:SetDPIScale(tonumber(v))
        end
    })

    local LockButtonDefault = true
    if MobileButtons.Lock and MobileButtons.Lock.Button then
        LockButtonDefault = MobileButtons.Lock.Button.Visible ~= false
    end
    MenuGroup:AddCheckbox("ShowLockButton", {
        Text = "显示锁定按钮",
        Default = LockButtonDefault,
        Callback = function(value)
            if MobileButtons.Lock and MobileButtons.Lock.Button then
                MobileButtons.Lock.Button.Visible = value
            end
        end,
    })

    MenuGroup:AddDivider()
    MenuGroup:AddLabel("菜单按键绑定"):AddKeyPicker("MenuKeybind", {
        Default = "RightShift", NoUI = true, Text = "菜单按键绑定"
    })
    MenuGroup:AddButton("卸载UI", function()
        Library:Unload()
    end)
end

do
    local LoadingImageGroup = Tabs.Settings:AddLeftGroupbox({
        Name = "水印设置",
        IconName = "image",
        Description = "控制加载水印的显隐与旋转速度",
    })
    LoadingImageGroup:AddToggle("ShowLoadingImage", {
        Text = "显示水印图片", Default = true,
        Callback = function(v)
            PlayToggleSound(v)
            if _G.LoadingGUI and _G.LoadingGUI.Image then
                _G.LoadingGUI.Image.Visible = v
            end
        end
    })
    LoadingImageGroup:AddSlider("LoadingRotationSpeed", {
        Text = "旋转速度", Default = 5, Min = 0, Max = 50, Rounding = 1,
        Callback = function(v)
            if _G.LoadingGUI then
                _G.LoadingGUI.RotationSpeed = v
            end
        end
    })
end

do
    local IslandGroup = Tabs.Settings:AddRightGroupbox({
        Name = "灵动岛",
        IconName = "music",
        Description = "灵动岛显示开关、大小与圆角",
    })

    IslandGroup:AddToggle("DisableIsland", {
        Text = "禁用灵动岛", Default = false,
        Tooltip = "启用后会关闭灵动岛，通知将回落到 UI 自带的样式",
        Callback = function(Value)
            SetIslandEnabled(not Value)
        end,
    })

    local ISLAND_SCALE_MAP = {
        ["更小 ×5"] = 0.5, ["更小 ×4"] = 0.6, ["更小 ×3"] = 0.7,
        ["更小 ×2"] = 0.8, ["更小 ×1"] = 0.9, ["默认"] = 1.0,
        ["更大 ×1"] = 1.1, ["更大 ×2"] = 1.2, ["更大 ×3"] = 1.3,
        ["更大 ×4"] = 1.4, ["更大 ×5"] = 1.5,
    }

    IslandGroup:AddDropdown("IslandSizeDropdown", {
        Values = {
            "更小 ×5", "更小 ×4", "更小 ×3", "更小 ×2", "更小 ×1",
            "默认",
            "更大 ×1", "更大 ×2", "更大 ×3", "更大 ×4", "更大 ×5",
        },
        Default = "默认", Multi = false, Text = "灵动岛大小",
        Tooltip = "调整整个灵动岛的整体大小",
        Callback = function(Value)
            local s = ISLAND_SCALE_MAP[Value] or 1.0
            CurrentIslandScale = s
            if Island then
                pcall(function()
                    Island:SetScale(s)
                end)
            end
        end,
    })

    IslandGroup:AddSlider("UICornerSlider", {
        Text = "圆角半径", Default = 12, Min = 0, Max = 20, Rounding = 0,
        Callback = function(value)
            CurrentCornerRadius = value
            Window:SetCornerRadius(value)
        end,
    })

    Window:SetCornerRadius(12)
end

do
    local TransferGroup = Tabs.Settings:AddRightGroupbox({
        Name = "传送物品实现方法",
        IconName = "send",
        Description = "该功能无需调整 除非你在玩旧版 ",
    })

    TransferGroup:AddDropdown("TeleportMethodDropdown", {
        Values = { "远程事件", "网格所有权" },
        Default = "网格所有权",
        Text = "传送实现方法",
        Tooltip = "如果你在玩旧版 那么建议使用远程事件",
        Callback = function(Value)
            if Value == "远程事件" then
                TeleportMethod = "remote"
            else
                TeleportMethod = "network"
            end
        end
    })
    
    TransferGroup:AddCheckbox("SequentialTeleport", {
        Text = "逐个传送",
        Default = false,
        Tooltip = "用于防止卡顿",
        Callback = function(Value)
            Config.SequentialTeleport = Value
        end
    })
end

Library.ToggleKeybind = Options.MenuKeybind

Notify("Gao hub", "脚本已加载", 5)

RunService:BindToRenderStep("ThirdPersonControl", Enum.RenderPriority.Camera.Value + 1, function()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        return
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            part.Transparency = Config.ShowModel and 0 or 1
            part.LocalTransparencyModifier = 0
        end
    end
    if Config.ThirdPerson then
        local cam = workspace.CurrentCamera
        if cam then
            local offset = Vector3.new(Config.OffsetX, Config.OffsetY, Config.OffsetZ)
            cam.CFrame = cam.CFrame * CFrame.new(offset)
        end
    end
end)

do
    local fpsLabel = Library:AddDraggableLabel("FPS: 0 | 延迟: 0ms")
    local frameCount = 0
    local lastTime = tick()
    RunService.Heartbeat:Connect(function()
        frameCount = frameCount + 1
    end)
    task.spawn(function()
        while true do
            task.wait(1.5)
            local now = tick()
            local elapsed = now - lastTime
            local fps = frameCount / elapsed
            frameCount = 0
            lastTime = now
            local ping = LocalPlayer:GetNetworkPing() * 1000
            fpsLabel:SetText(string.format("FPS: %.1f | 延迟: %.0fms", fps, ping))
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if not currentSound or not currentSound.Parent then
        return
    end
    if not isPlaying then
        return
    end
    local total = currentSound.TimeLength
    if total <= 0 then
        return
    end
    if Island and Island.active and Island.musicMode then
        local prog = currentSound.TimePosition / total
        Island:SetMusicProgress(prog, currentSound.TimePosition, total)
        if #currentLyrics > 0 and not Island.dragging then
            local idx = 1
            for i = #currentLyrics, 1, -1 do
                if currentLyrics[i].time <= currentSound.TimePosition then
                    idx = i
                    break
                end
            end
            Island:SetMusicLyric(currentLyrics[idx].text)
        end
    end
end)

task.spawn(function()
    task.wait(0.2)
    local disabled = Toggles.DisableIsland and Toggles.DisableIsland.Value
    if not disabled then
        SetIslandEnabled(true)
    end
end)

do
    ThemeManager:SetLibrary(Library)
    SaveManager:SetLibrary(Library)
    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({ "MenuKeybind", "DisableIsland", "TeleportMethodDropdown", "SequentialTeleport" })
    ThemeManager:SetFolder("GaoHubDesertMoney")
    SaveManager:SetFolder("GaoHubDesertMoney/specific-game")
    SaveManager:SetSubFolder("desert")
    SaveManager:BuildConfigSection(Tabs.Settings)
    ThemeManager:ApplyToTab(Tabs.Settings)
    SaveManager:LoadAutoloadConfig()
end

Library:OnUnload(function()
    stopCurrentMusic()
    if currentFilePath then
        pcall(delfile, currentFilePath)
    end
    if currentCoverFile then
        pcall(delfile, currentCoverFile)
    end
    if Island then
        pcall(function()
            Island:Destroy()
        end)
        Island = nil
    end
    cleanupSpatialPart()
end)