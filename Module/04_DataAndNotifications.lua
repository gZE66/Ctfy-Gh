-- Gao hub 1.15 功能模块：04_DataAndNotifications。
local PlayToggleSound, Notify, SuppressedNotify, moveBuilding
local startCapsCollection, showBackpackWarning

do
    local NOTIFY_AUDIO_URL = "https://raw.giteeusercontent.com/gaozi729/gaojp/raw/master/TZ.mp3"
    local NOTIFY_PATH = "Gao hub/TZ.mp3"
    local ON_AUDIO_URL = "https://gitee.com/gaozi729/gaojp/raw/master/on.mp3"
    local OFF_AUDIO_URL = "https://gitee.com/gaozi729/gaojp/raw/master/off.mp3"
    local ON_PATH = "Gao hub/on.mp3"
    local OFF_PATH = "Gao hub/off.mp3"

    local function getNotifyAudioAsset()
        if not isfolder("Gao hub") then
            makefolder("Gao hub")
        end
        if not isfile(NOTIFY_PATH) then
            local success = pcall(function()
                local data = game:HttpGet(NOTIFY_AUDIO_URL)
                writefile(NOTIFY_PATH, data)
            end)
            if not success then
                return nil
            end
        end
        return getcustomasset(NOTIFY_PATH)
    end

    local function ensureToggleAudio()
        if not isfolder("Gao hub") then
            makefolder("Gao hub")
        end
        if not isfile(ON_PATH) then
            pcall(function()
                writefile(ON_PATH, game:HttpGet(ON_AUDIO_URL))
            end)
        end
        if not isfile(OFF_PATH) then
            pcall(function()
                writefile(OFF_PATH, game:HttpGet(OFF_AUDIO_URL))
            end)
        end
    end
    ensureToggleAudio()

    PlayToggleSound = function(state)
        local path = state and ON_PATH or OFF_PATH
        if not isfile(path) then
            return
        end
        local asset = getcustomasset(path)
        if not asset then
            return
        end
        local sound = Instance.new("Sound")
        sound.SoundId = asset
        sound.Volume = 1.5
        sound.Parent = SoundService
        sound:Play()
        game.Debris:AddItem(sound, 2)
    end

    moveBuilding = function(building, position)
        ReplicatedStorage:WaitForChild('movebuilding'):FireServer(building, position)
    end

    Notify = function(title, desc, duration)
        local playSound = true
        if _G.SuppressNotifySound then
            _G.SuppressNotifySound = false
            playSound = false
        end
        if playSound then
            local asset = getNotifyAudioAsset()
            local sound
            if asset then
                sound = Instance.new("Sound")
                sound.SoundId = asset
            else
                sound = Instance.new("Sound")
                sound.SoundId = "rbxassetid://6979299092"
            end
            sound.Parent = SoundService
            sound:Play()
            game.Debris:AddItem(sound, 2)
        end
        local iconName = "bell"
        local t = string.lower(tostring(title or ""))
        if string.find(t, "错误") then
            iconName = "circle-alert"
        elseif string.find(t, "警告") then
            iconName = "triangle-alert"
        elseif string.find(t, "成功") then
            iconName = "circle-check"
        elseif string.find(t, "信息") or string.find(t, "提示") then
            iconName = "info"
        end
        NoticeLib.ShowNotification(iconName, title, desc, duration or 3)
    end

    SuppressedNotify = function(...)
        _G.SuppressNotifySound = true
        local args = table.pack(...)
        Notify(table.unpack(args, 1, args.n))
    end

    startCapsCollection = function()
        task.spawn(function()
            while Config.Caps do
                for _, descendant in ipairs(Workspace:GetDescendants()) do
                    if table.find(BottleCapParts, descendant.Name) then
                        if descendant:IsA('Model') and table.find(PileModels, descendant.Name) then
                            ReplicatedStorage.Network.TakeBottleCap:FireServer(descendant)
                            descendant:Destroy()
                        elseif descendant:IsA('Model') then
                            for _, child in ipairs(descendant:GetChildren()) do
                                if child:IsA('MeshPart') then
                                    ReplicatedStorage.Network.TakeBottleCap:FireServer(child)
                                end
                            end
                        else
                            ReplicatedStorage.Network.TakeBottleCap:FireServer(descendant)
                            descendant:Destroy()
                        end
                    end
                end
                task.wait(0.1)
            end
        end)
    end

    showBackpackWarning = function(callback)
        NoticeLib.ShowDialog("警告", "确定此操作?",
            {
                { Text = "已阅读警告并继续", Callback = function()
                    callback()
                end },
                { Text = "取消", Callback = function() end }
            },
            "circle-alert"
        )
    end
end

do
    local userId = LocalPlayer.UserId
    local thumbType = Enum.ThumbnailType.HeadShot
    local thumbSize = Enum.ThumbnailSize.Size420x420
    local avatarUrl = Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)

    local InfoTab = Tabs.Info
    InfoTab:UpdateWarningBox({
        Title = "1.15 更新日志：",
        Text = "<font color=\"rgb(73,230,133)\">[+]新增遗产选项卡，集中收纳低频功能\n[+]加入自动沙漠 1500m 任务入口，保留原项目完整界面与逻辑\n[+]新增遗产内容警告提示\n[*]瓶盖农场、删除工具与背包调试迁移至遗产\n[*]更新模块版本检测与本地完整性校验</font>",
        IsNormal = true,
        Visible = true,
        LockSize = true,
    })

    Tabs.Legacy:UpdateWarningBox({
        Title = "遗产内容警告",
        Text = "这些全部是遗产内容，可能没有作用。部分功能可能因游戏更新或接口变化而失效。此选项卡用于纪念与保留旧功能。",
        IsNormal = false,
        Visible = true,
        LockSize = true,
    })

    Tabs.Legacy:AddLeftGroupbox({
        Name = "自动沙漠任务",
        IconName = "route",
        Description = "原版 1500m 自动任务项目",
    }):AddButton("启动自动沙漠 1500m 任务", function()
        if type(_G.GaoHubStart1500mTask) ~= "function" then
            Notify("遗产任务", "任务模块尚未加载，请重新执行加载器", 5)
            return
        end
        local ok, err = pcall(_G.GaoHubStart1500mTask)
        if not ok then
            Notify("遗产任务", "启动失败：" .. tostring(err), 6)
        end
    end)

    local InfoLeft = InfoTab:AddLeftGroupbox({
        Name = "玩家信息",
        IconName = "user",
        Description = "当前用户信息",
    })
    InfoLeft:AddImage("PlayerAvatarInfo", { Image = avatarUrl, Height = 200 })
    InfoLeft:AddDivider()
    local nameLabel = InfoLeft:AddLabel("PlayerName")
    nameLabel:SetText("[<font color=\"rgb(73,230,133)\">用户名: " .. LocalPlayer.Name .. "</font>]")

    local InfoRightTabbox = InfoTab:AddRightTabbox()
    local QQTab = InfoRightTabbox:AddTab("QQ群")
    local ContributorTab = InfoRightTabbox:AddTab("贡献者")
    QQTab:AddLabel("QQ群号: <font color=\"#FFFF00\">1022556003</font>", true)
    ContributorTab:AddLabel("所有者:[<font color=\"#00FF00\">GaoLaoBa</font>]", true)

    ContributorTab:AddButton("捐赠", function()
        if Library.Dialogues["DonateDialog"] then
            pcall(function()
                Library.Dialogues["DonateDialog"]:Dismiss()
            end)
        end

        local dialog = Window:AddDialog("DonateDialog", {
            Title = "捐赠",
            Description = "如果你感觉到好用 可以捐赠,感谢您的支持！",
            AutoDismiss = true,
            OutsideClickDismiss = true,
            FooterButtons = {
                { Title = "关闭", Variant = "Secondary", Callback = function(d)
                    d:Dismiss()
                end }
            }
        })

        local imageUrl = "https://raw.giteeusercontent.com/gaozi729/gaojp/raw/master/p.jpg"
        local resolved = ResolveRemoteImage(imageUrl)
        if resolved then
            dialog:AddImage("DonateImage", {
                Image = resolved,
                ScaleType = Enum.ScaleType.Fit,
                Height = 300,
            })
        end
    end)
end

do
    local PlayerProps = Tabs.Main:AddLeftGroupbox({
        Name = "玩家",
        IconName = "user",
        Description = "调整玩家移动速度并锁定",
    })
    PlayerProps:AddInput("PlayerSpeedInput", {
        Text = "移动速度", Default = tostring(Config.PlayerSpeed),
        Placeholder = "输入数字", Numeric = true,
        Callback = function(v)
            local num = tonumber(v)
            if num and num > 0 then
                Config.PlayerSpeed = num
            end
        end
    })
    local LockSpeedToggle = PlayerProps:AddToggle("LockSpeed", {
        Text = "应用速度", Default = false,
        Callback = function(v)
            PlayToggleSound(v)
            Config.LockSpeed = v
            if v then
                task.spawn(function()
                    while Config.LockSpeed do
                        local char = LocalPlayer.Character
                        if char then
                            local hum = char:FindFirstChildWhichIsA("Humanoid")
                            if hum then
                                hum.WalkSpeed = Config.PlayerSpeed
                            end
                        end
                        task.wait(0.5)
                    end
                end)
            end
        end
    })
    LockSpeedToggle:AddKeyPicker("LockSpeedKeybind", { Default = "V", SyncToggleState = true, Mode = "Toggle", Text = "应用速度" })
end

local CapsToggle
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

    