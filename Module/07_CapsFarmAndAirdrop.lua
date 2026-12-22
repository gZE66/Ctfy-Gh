-- Gao hub 1.15 功能模块：07_CapsFarmAndAirdrop。
local PumpkinTabBox = Tabs.Legacy:AddRightTabbox()
    local PumpSwitchTab = PumpkinTabBox:AddTab("主要")
    local PumpSettingsTab = PumpkinTabBox:AddTab("配置")

    local function getExpressExchange()
        local map = Workspace:FindFirstChild("Map")
        if not map then
            return nil
        end
        local misc = map:FindFirstChild("Misc")
        if not misc then
            return nil
        end
        return misc:FindFirstChild("ExpressExchange")
    end

    local function processCargoFastNew()
        local containers = getAllCargoContainers()
        local openedAny = false
        local dragEvent = ReplicatedStorage:FindFirstChild("drag")
        if not dragEvent then
            return false
        end
        for _, container in ipairs(containers) do
            if not Config.CapsFarm then
                break
            end
            local parts = getCargoParts(container)
            for _, part in ipairs(parts) do
                if not Config.CapsFarm then
                    break
                end
                task.spawn(function()
                    pcall(function()
                        if part and part.Parent then
                            dragEvent:InvokeServer(part, true)
                        end
                    end)
                end)
                openedAny = true
            end
        end
        return openedAny
    end

    local function findSellRemoteCandidates(expressExchange)
        local candidates = {}
        local function tryAdd(obj)
            if obj and obj:IsA("RemoteEvent") then
                table.insert(candidates, obj)
            end
        end
        local sellLever = expressExchange:FindFirstChild("SELL_LEVER", true)
        if sellLever then
            local handle = sellLever:FindFirstChild("Handle", true)
            if handle then
                tryAdd(handle:FindFirstChild("Activate", true))
                tryAdd(handle:FindFirstChildWhichIsA("RemoteEvent", true))
            end
            tryAdd(sellLever:FindFirstChildWhichIsA("RemoteEvent", true))
            for _, d in ipairs(sellLever:GetDescendants()) do
                tryAdd(d)
            end
        end
        for _, d in ipairs(expressExchange:GetDescendants()) do
            if d:IsA("RemoteEvent") then
                local n = string.lower(d.Name)
                if string.find(n, "sell") or string.find(n, "lever") or string.find(n, "activate") then
                    tryAdd(d)
                end
            end
        end
        local seen, result = {}, {}
        for _, ev in ipairs(candidates) do
            if ev and not seen[ev] then
                seen[ev] = true
                table.insert(result, ev)
            end
        end
        return result
    end

    local function findSellLabel(expressExchange)
        local signs = expressExchange:FindFirstChild("Signs", true)
        if signs then
            local sg = signs:FindFirstChild("SurfaceGui", true)
            if sg then
                local lbl = sg:FindFirstChild("SELL_TEXT_LABEL", true)
                if lbl and lbl:IsA("TextLabel") then
                    return lbl
                end
            end
        end
        for _, d in ipairs(expressExchange:GetDescendants()) do
            if d:IsA("TextLabel") and d.Name == "SELL_TEXT_LABEL" then
                return d
            end
        end
        return nil
    end

    local function runCapsFarmCycle(expressExchange)
        local purchaseEvent = ReplicatedStorage:FindFirstChild("PurchaseForCaps")
        if not purchaseEvent then
            return
        end

        local fireCount = math.max(1, math.floor(tonumber(Config.CapsFarmFireCount) or 10))
        for i = 1, fireCount do
            pcall(function()
                purchaseEvent:FireServer()
            end)
        end

        local waitLeft = math.max(0, tonumber(Config.CapsFarmWaitAfterFire) or 20)
        while waitLeft > 0 and Config.CapsFarm do
            local step = math.min(0.1, waitLeft)
            task.wait(step)
            waitLeft = waitLeft - step
        end
        if not Config.CapsFarm then
            return
        end

        local lastOpenTime = tick()
        while Config.CapsFarm do
            if processCargoFastNew() then
                lastOpenTime = tick()
            end
            if tick() - lastOpenTime >= Config.CapsFarmIdleTimeout then
                break
            end
            local step = math.min(0.1, math.max(0.01, tonumber(Config.CapsFarmOpenInterval) or 0.2))
            task.wait(step)
        end
        if not Config.CapsFarm then
            return
        end

        expressExchange = getExpressExchange()
        if not expressExchange then
            return
        end

        local sellHitbox = expressExchange:FindFirstChild("SELL_HITBOX_ESTIMATOR", true)
        if not sellHitbox then
            return
        end

        local sellPos = sellHitbox.Position
        local teleportEvent = ReplicatedStorage:FindFirstChild("teleport")
        
        local itemsToSell = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if (d:GetAttribute("PickupSound") or d:FindFirstChild("hunger")) and d:FindFirstChild("hunger") then
                table.insert(itemsToSell, d)
            end
        end

        if TeleportMethod == "remote" then
            if teleportEvent then
                if Config.SequentialTeleport then
                    for _, d in ipairs(itemsToSell) do
                        teleportEvent:FireServer(d, sellPos)
                        task.wait(0.05)
                    end
                else
                    for _, d in ipairs(itemsToSell) do
                        task.spawn(function()
                            teleportEvent:FireServer(d, sellPos)
                        end)
                    end
                end
            end
        else
            ProcessTeleports(itemsToSell, sellPos)
        end
        
        if not Config.CapsFarm then return end

        local sellRemotes = findSellRemoteCandidates(expressExchange)
        if #sellRemotes == 0 then
            return
        end

        local label = findSellLabel(expressExchange)
        if not label then
            return
        end

        local function getNumberFromLabel()
            if not label or not label.Parent then
                return nil
            end
            local text = label.Text
            if not text or text == "" then
                return nil
            end
            local cleaned = (text:gsub(",", ""))
            local numStr = cleaned:match("%d+")
            if not numStr then
                return nil
            end
            return tonumber(numStr)
        end

        local function fireAllSellRemotes()
            for _, ev in ipairs(sellRemotes) do
                task.spawn(function()
                    pcall(function()
                        ev:FireServer()
                    end)
                end)
            end
        end

        local lowCount = 0
        local sellStartTime = tick()
        local sawHighValue = false

        while Config.CapsFarm do
            if tick() - sellStartTime > Config.CapsFarmMaxSellTime then
                break
            end
            local num = getNumberFromLabel()
            if num == nil then
                local step = 0.1
                local elapsed = 0
                while elapsed < 1 and Config.CapsFarm do
                    task.wait(math.min(step, 1 - elapsed))
                    elapsed = elapsed + step
                end
            elseif num > Config.CapsFarmSellThreshold then
                sawHighValue = true
                lowCount = 0
                fireAllSellRemotes()
                local waitTime = math.max(0, tonumber(Config.CapsFarmSellTriggerGap) or 0)
                while waitTime > 0 and Config.CapsFarm do
                    local step = math.min(0.1, waitTime)
                    task.wait(step)
                    waitTime = waitTime - step
                end
            else
                if not sawHighValue then
                    local waitTime = 1
                    while waitTime > 0 and Config.CapsFarm do
                        local step = math.min(0.1, waitTime)
                        task.wait(step)
                        waitTime = waitTime - step
                    end
                else
                    lowCount = lowCount + 1
                    if lowCount >= Config.CapsFarmRequiredLow then
                        break
                    end
                    local waitTime = math.max(0, tonumber(Config.CapsFarmSellWait) or 0)
                    while waitTime > 0 and Config.CapsFarm do
                        local step = math.min(0.1, waitTime)
                        task.wait(step)
                        waitTime = waitTime - step
                    end
                end
            end
        end
    end

    local capsFarmGeneration = 0
    local capsFarmRunning = false

    PumpSwitchTab:AddDropdown("CapsFarmMode", {
        Values = { "new", "cap gun" },
        Default = Config.CapsFarmMode or "new",
        Text = "瓶盖农场方法",
        Callback = function(v)
            if type(v) == "table" then
                v = v[1]
            end
            v = tostring(v or "new")
            if v ~= "new" and v ~= "cap gun" then
                v = "new"
            end
            Config.CapsFarmMode = v
            SuppressedNotify("瓶盖农场", "已切换到 " .. v .. " 模式", 2)
        end
    })

    local function stopCapsFarm()
        Config.CapsFarm = false
        capsFarmGeneration = capsFarmGeneration + 1
        capsFarmRunning = false

        Config.Caps = false
        if CapsToggle and CapsToggle.SetValue then
            pcall(function()
                CapsToggle:SetValue(false)
            end)
        end
    end

    local function startCapsFarm()
        capsFarmGeneration = capsFarmGeneration + 1
        local myGeneration = capsFarmGeneration
        Config.CapsFarm = true

        if capsFarmRunning then
            return
        end

        capsFarmRunning = true
        task.spawn(function()
            SuppressedNotify("瓶盖农场", "已启用 " .. tostring(Config.CapsFarmMode) .. " 模式", 3)

            while Config.CapsFarm and myGeneration == capsFarmGeneration do
                if Config.AutoOpenCargo then
                    Config.AutoOpenCargo = false
                    if Toggles.AutoOpenCargo and Toggles.AutoOpenCargo.SetValue then
                        pcall(function()
                            Toggles.AutoOpenCargo:SetValue(false)
                        end)
                    end
                end
                if Config.AutoOpenCargoSequential then
                    Config.AutoOpenCargoSequential = false
                    if Toggles.AutoOpenCargoSequential and Toggles.AutoOpenCargoSequential.SetValue then
                        pcall(function()
                            Toggles.AutoOpenCargoSequential:SetValue(false)
                        end)
                    end
                end

                if CapsToggle and not Config.Caps then
                    pcall(function()
                        CapsToggle:SetValue(true)
                    end)
                end

                local mode = tostring(Config.CapsFarmMode or "new")

                if mode == "new" then
                    local expressExchange = getExpressExchange()
                    if not expressExchange then
                        SuppressedNotify("瓶盖农场", "正在等待 ExpressExchange...", 2)
                        local waitTime = 5
                        while waitTime > 0 and Config.CapsFarm and myGeneration == capsFarmGeneration do
                            local step = math.min(0.1, waitTime)
                            task.wait(step)
                            waitTime = waitTime - step
                        end
                    else
                        pcall(runCapsFarmCycle, expressExchange)
                    end

                    local loopWait = math.max(0, tonumber(Config.CapsFarmLoopWait) or 1)
                    while loopWait > 0 and Config.CapsFarm and myGeneration == capsFarmGeneration do
                        local step = math.min(0.1, loopWait)
                        task.wait(step)
                        loopWait = loopWait - step
                    end
                elseif mode == "cap gun" then
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        pcall(function()
                            ReplicatedStorage.Network.OPEN_INVENTORY:FireServer(LocalPlayer.Character.HumanoidRootPart.CFrame)
                        end)
                    end
                    local waitTime = 1.5
                    while waitTime > 0 and Config.CapsFarm and myGeneration == capsFarmGeneration do
                        local step = math.min(0.1, waitTime)
                        task.wait(step)
                        waitTime = waitTime - step
                    end
                else
                    Config.CapsFarmMode = "new"
                end
            end

            capsFarmRunning = false
        end)
    end

    local capsFarmToggle = PumpSwitchTab:AddToggle("CapsFarm", {
        Text = "瓶盖农场",
        Default = Config.CapsFarm == true,
        Callback = function(Value)
            PlayToggleSound(Value)
            if Value then
                startCapsFarm()
            else
                stopCapsFarm()
                SuppressedNotify("瓶盖农场", "已关闭", 2)
            end
        end,
    })

    capsFarmToggle:AddKeyPicker("CapsFarmKeybind", {
        Default = "P",
        SyncToggleState = true,
        Mode = "Toggle",
        Text = "瓶盖农场"
    })

    PumpSettingsTab:AddInput("CapsFarmFireCount", {
        Text = "购买空投次数", Default = tostring(Config.CapsFarmFireCount),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 1 then
                Config.CapsFarmFireCount = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmWaitAfterFire", {
        Text = "等待空投生成", Default = tostring(Config.CapsFarmWaitAfterFire),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 0 then
                Config.CapsFarmWaitAfterFire = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmIdleTimeout", {
        Text = "开箱空闲超时", Default = tostring(Config.CapsFarmIdleTimeout),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 1 then
                Config.CapsFarmIdleTimeout = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmOpenInterval", {
        Text = "开箱扫描间隔", Default = tostring(Config.CapsFarmOpenInterval),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num > 0 then
                Config.CapsFarmOpenInterval = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmSellThreshold", {
        Text = "卖出阈值", Default = tostring(Config.CapsFarmSellThreshold),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 0 then
                Config.CapsFarmSellThreshold = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmSellWait", {
        Text = "低值确认间隔 ", Default = tostring(Config.CapsFarmSellWait),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 0 then
                Config.CapsFarmSellWait = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmSellTriggerGap", {
        Text = "卖出触发间隔", Default = tostring(Config.CapsFarmSellTriggerGap),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 0 then
                Config.CapsFarmSellTriggerGap = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmRequiredLow", {
        Text = "确认结束所需连续低值次数", Default = tostring(Config.CapsFarmRequiredLow),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 1 then
                Config.CapsFarmRequiredLow = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmMaxSellTime", {
        Text = "单轮卖出硬超时", Default = tostring(Config.CapsFarmMaxSellTime),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num > 0 then
                Config.CapsFarmMaxSellTime = num
            end
        end
    })
    PumpSettingsTab:AddInput("CapsFarmLoopWait", {
        Text = "每次间隔", Default = tostring(Config.CapsFarmLoopWait),
        Numeric = true, Placeholder = "输入数字",
        Callback = function(v)
            local num = tonumber(v)
            if num and num >= 0 then
                Config.CapsFarmLoopWait = num
            end
        end
    })
end

do
    