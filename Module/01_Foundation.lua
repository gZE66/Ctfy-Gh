-- Gao hub 1.15 功能模块：01_Foundation。
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")


local HTTP_URLS = {
    ESP = "https://raw.githubusercontent.com/mstudio45/MSESP/refs/heads/main/source.luau",
    Obsidian = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/",
    Notice = "https://raw.giteeusercontent.com/gaozi729/gaojp/raw/master/Gao_Notice-UI-library.lua",
}
local repo = HTTP_URLS.Obsidian
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
local NoticeLib = loadstring(game:HttpGet(HTTP_URLS.Notice))()
local Options = Library.Options
local Toggles = Library.Toggles

Library.ForceCheckbox = true
Library.Scheme.AccentColor = Color3.fromRGB(255, 50, 50)
Library.NotifyOnError = false

Library.TweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Library.GroupboxTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Library.RotatingChevronTweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Library.TabTransitionInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Library.WindowAnimationInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Library.DropdownTransitionInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Library.KeyPickerTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Library.NotifyTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local TeleportMethod = "network"
local DRAG_EVENT = nil
do
    local ok, result = pcall(function()
        return ReplicatedStorage:WaitForChild("drag", 5)
    end)
    if ok then
        DRAG_EVENT = result
    end
end

local function TeleportItem(item, targetPos)
    if not item or not item.Parent then return end

    if TeleportMethod == "remote" then
        local teleportEvent = ReplicatedStorage:FindFirstChild("teleport")
        if teleportEvent then
            pcall(function()
                teleportEvent:FireServer(item, targetPos)
            end)
        end
        return
    end

    if not DRAG_EVENT then
        local teleportEvent = ReplicatedStorage:FindFirstChild("teleport")
        if teleportEvent then
            pcall(function()
                teleportEvent:FireServer(item, targetPos)
            end)
        end
        return
    end

    local targetPart = item
    if item:IsA("Model") then
        targetPart = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")
    end
    
    if not targetPart or not targetPart:IsA("BasePart") then return end
    if targetPart.Anchored then return end

    local root = targetPart.AssemblyRootPart or targetPart

    pcall(function()
        DRAG_EVENT:InvokeServer(targetPart, true)
    end)

    pcall(function()
        if root:GetNetworkOwner() ~= LocalPlayer then
            root:SetNetworkOwner(LocalPlayer)
        end
    end)

    local savedAnchored = root.Anchored
    pcall(function()
        root.Anchored = true
    end)

    local rotation = root.CFrame - root.CFrame.Position
    local newCFrame = CFrame.new(targetPos) * rotation
    
    pcall(function()
        if item:IsA("Model") then
            item:PivotTo(newCFrame)
        else
            item.CFrame = newCFrame
        end
    end)

    pcall(function()
        root.Anchored = savedAnchored
    end)

    local look = root.CFrame.LookVector
    pcall(function()
        DRAG_EVENT:InvokeServer(targetPart, false, 0, look)
    end)
end

local function ProcessTeleports(items, targetPos)
    if not Config.SequentialTeleport then
        for _, item in ipairs(items) do
            task.spawn(function()
                TeleportItem(item, targetPos)
            end)
        end
    else
        for _, item in ipairs(items) do
            TeleportItem(item, targetPos)
            task.wait(0.05)
        end
    end
end

local function GetTargetPos()
    if not LocalPlayer.Character then return Vector3.new(0,0,0) end
    return LocalPlayer.Character:GetPivot() * Vector3.new(0, 0, -5)
end

local MobileButtons = {}

do
    local originalAddDraggableButton = Library.AddDraggableButton
    Library.AddDraggableButton = function(self, ...)
        local args = table.pack(...)
        local textArg = args[1]
        local isToggle = false
        local isLock = false

        if typeof(textArg) == "string" then
            if textArg == "Toggle" then
                isToggle = true
                args[1] = "切换"
            elseif textArg == "Lock" then
                isLock = true
                args[1] = "锁定"
            end
        elseif typeof(textArg) == "table" then
            if textArg.Text == "Toggle" then
                isToggle = true
                textArg.Text = "切换"
            elseif textArg.Text == "Lock" then
                isLock = true
                textArg.Text = "锁定"
            end
        end

        local btn = originalAddDraggableButton(self, table.unpack(args, 1, args.n))

        if btn then
            if isToggle then
                MobileButtons.Toggle = btn
            elseif isLock then
                MobileButtons.Lock = btn
            end

            local originalSetText = btn.SetText
            btn.SetText = function(self2, text)
                if text == "Lock" then
                    text = "锁定"
                elseif text == "Unlock" then
                    text = "解锁"
                elseif text == "Toggle" then
                    text = "切换"
                end
                originalSetText(self2, text)
            end
        end

        return btn
    end
end

local function PatchGroupbox(groupbox)
    if not groupbox or groupbox.Destroyed or groupbox._PatchApplied then
        return groupbox
    end
    groupbox._PatchApplied = true

    if groupbox.Holder then
        groupbox.Holder.ClipsDescendants = true
    end

    local originalSetCollapsed = groupbox.SetCollapsed

    groupbox.SetCollapsed = function(self, collapsed)
        if self.Collapsed == collapsed then
            return
        end

        local tweenTime = Library.GroupboxTweenInfo and Library.GroupboxTweenInfo.Time or 0.5

        if not collapsed then
            if self.Container then
                self.Container.Visible = true
            end

            task.defer(function()
                if self.Destroyed then
                    return
                end
                originalSetCollapsed(self, collapsed)

                local startTime = os.clock()
                task.spawn(function()
                    while os.clock() - startTime < tweenTime + 0.05 do
                        if self.Destroyed then
                            break
                        end
                        if self.RefreshBoxHolderLayout then
                            self:RefreshBoxHolderLayout()
                        end
                        RunService.Heartbeat:Wait()
                    end
                    if self.RefreshBoxHolderLayout then
                        self:RefreshBoxHolderLayout()
                    end
                end)
            end)
        else
            originalSetCollapsed(self, collapsed)
            if self.Container then
                self.Container.Visible = true
            end

            local startTime = os.clock()
            task.spawn(function()
                while os.clock() - startTime < tweenTime + 0.05 do
                    if self.Destroyed then
                        break
                    end
                    if self.RefreshBoxHolderLayout then
                        self:RefreshBoxHolderLayout()
                    end
                    RunService.Heartbeat:Wait()
                end

                if self.Container then
                    self.Container.Visible = false
                end
                if self.RefreshBoxHolderLayout then
                    self:RefreshBoxHolderLayout()
                end
            end)
        end
    end

    return groupbox
end

local function PatchTab(tab)
    if not tab or tab._PatchTabApplied then
        return tab
    end
    tab._PatchTabApplied = true

    local originalAddGroupbox = tab.AddGroupbox
    if originalAddGroupbox then
        tab.AddGroupbox = function(self, ...)
            local args = table.pack(...)
            local gb = originalAddGroupbox(self, table.unpack(args, 1, args.n))
            return PatchGroupbox(gb)
        end
    end

    local originalAddLeftGroupbox = tab.AddLeftGroupbox
    if originalAddLeftGroupbox then
        tab.AddLeftGroupbox = function(self, arg1, ...)
            if typeof(arg1) == "table" then
                arg1.Side = 1
                local args = table.pack(arg1, ...)
                local gb = originalAddGroupbox(self, table.unpack(args, 1, args.n))
                return PatchGroupbox(gb)
            else
                local args = table.pack(arg1, ...)
                local gb = originalAddLeftGroupbox(self, table.unpack(args, 1, args.n))
                return PatchGroupbox(gb)
            end
        end
    end

    local originalAddRightGroupbox = tab.AddRightGroupbox
    if originalAddRightGroupbox then
        tab.AddRightGroupbox = function(self, arg1, ...)
            if typeof(arg1) == "table" then
                arg1.Side = 2
                local args = table.pack(arg1, ...)
                local gb = originalAddGroupbox(self, table.unpack(args, 1, args.n))
                return PatchGroupbox(gb)
            else
                local args = table.pack(arg1, ...)
                local gb = originalAddRightGroupbox(self, table.unpack(args, 1, args.n))
                return PatchGroupbox(gb)
            end
        end
    end

    return tab
end

local function AttachToWindow(window)
    if not window or window._PatchWindowApplied then
        return window
    end
    window._PatchWindowApplied = true

    local originalAddTab = window.AddTab
    if originalAddTab then
        window.AddTab = function(self, ...)
            local args = table.pack(...)
            local tab = originalAddTab(self, table.unpack(args, 1, args.n))
            return PatchTab(tab)
        end
    end

    local originalAddKeyTab = window.AddKeyTab
    if originalAddKeyTab then
        window.AddKeyTab = function(self, ...)
            local args = table.pack(...)
            local tab = originalAddKeyTab(self, table.unpack(args, 1, args.n))
            return PatchTab(tab)
        end
    end

    return window
end

local DEFAULT_ANIMATIONS = {
    ToggleWindow = true,
    TabSwitch = true,
    Groupbox = true,
    Dropdown = true,
    KeyPicker = true,
}

do
    local originalCreateWindow = Library.CreateWindow
    Library.CreateWindow = function(self, ...)
        local args = table.pack(...)
        local info = args[1]

        if typeof(info) == "table" then
            info.Animations = info.Animations or {}
            for k, v in pairs(DEFAULT_ANIMATIONS) do
                if info.Animations[k] == nil then
                    info.Animations[k] = v
                end
            end
        end

        local window = originalCreateWindow(self, table.unpack(args, 1, args.n))
        if window then
            AttachToWindow(window)
        end
        return window
    end
end

local function CreateImage(parent, iconName, props)
    if not parent then
        return nil
    end
    props = props or {}

    local parsed = Library:GetCustomIcon(iconName)
    if not parsed then
        return nil
    end

    local parentZIndex = 1
    if parent:IsA("GuiObject") then
        parentZIndex = parent.ZIndex
    end

    local imageLabel = Instance.new("ImageLabel")
    imageLabel.Name = props.Name or "CustomImage"
    imageLabel.BackgroundTransparency = props.BackgroundTransparency or 1
    imageLabel.Size = props.Size or UDim2.fromOffset(24, 24)
    imageLabel.Position = props.Position or UDim2.fromOffset(0, 0)
    imageLabel.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
    imageLabel.ImageColor3 = props.ImageColor3 or Color3.new(1, 1, 1)
    imageLabel.ZIndex = props.ZIndex or (parentZIndex + 1)
    imageLabel.ScaleType = props.ScaleType or Enum.ScaleType.Fit
    imageLabel.LayoutOrder = props.LayoutOrder or 0
    imageLabel.Parent = parent

    local isImageAsset = false
    if typeof(iconName) == "string" then
        if iconName:match("^https?://") or iconName:match("^rbxassetid://") or iconName:match("^rbxasset://") or iconName:match("^rbxthumb://") or iconName:match("^content://") then
            isImageAsset = true
        end
    end

    if isImageAsset then
        imageLabel.Image = parsed.Url or ""
        imageLabel.ImageRectOffset = parsed.ImageRectOffset or Vector2.zero
        imageLabel.ImageRectSize = parsed.ImageRectSize or Vector2.zero

        if props.Round ~= false then
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = imageLabel
        end
    else
        Library:ApplyLucideIcon(imageLabel, parsed)
    end

    return imageLabel
end

local function FindFooterLabel(window)
    local mainFrame = window and window.MainFrame
    if not mainFrame then
        return nil
    end

    if window._FooterLabel and window._FooterLabel.Parent then
        return window._FooterLabel
    end

    local existing = mainFrame:FindFirstChild("FooterContent", true)
    if existing then
        local named = existing:FindFirstChild("FooterLabel_PlayerName")
        if named and named:IsA("TextLabel") then
            return named
        end
    end

    for _, child in ipairs(mainFrame:GetChildren()) do
        if child:IsA("Frame") and child.Size == UDim2.new(1, 0, 0, 20) and child.AnchorPoint == Vector2.new(0, 1) and child.Position == UDim2.fromScale(0, 1) and child.BackgroundTransparency == 1 then
            for _, sub in ipairs(child:GetChildren()) do
                if sub:IsA("TextLabel") and sub.TextSize == 14 then
                    return sub
                end
            end
        end
    end

    return nil
end

local function SetupFooterContainer(window)
    if not window then
        return nil, nil
    end

    if window._FooterContent then
        return window._FooterContent, window._FooterLabel
    end

    local footerLabel = FindFooterLabel(window)
    if not footerLabel then
        return nil, nil
    end

    local bottomBar = footerLabel.Parent

    local container = Instance.new("Frame")
    container.Name = "FooterContent"
    container.BackgroundTransparency = 1
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Position = UDim2.fromScale(0.5, 0.5)
    container.Size = UDim2.new(0, 0, 1, 0)
    container.AutomaticSize = Enum.AutomaticSize.X
    container.Parent = bottomBar

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = container

    footerLabel.Parent = container
    footerLabel.Name = "FooterLabel_PlayerName"
    footerLabel.LayoutOrder = 1
    footerLabel.Size = UDim2.new(0, 0, 1, 0)
    footerLabel.AutomaticSize = Enum.AutomaticSize.X
    footerLabel.TextXAlignment = Enum.TextXAlignment.Left
    footerLabel.BackgroundTransparency = 1

    window._FooterLabel = footerLabel
    window._FooterContent = container

    return container, footerLabel
end

local function AddFooterImage(window, iconName, props)
    local container = SetupFooterContainer(window)
    if not container then
        return nil
    end
    props = props or {}
    props.Size = props.Size or UDim2.fromOffset(16, 16)
    return CreateImage(container, iconName, props)
end

local function GetPlayerAvatarUrl(player, size)
    player = player or LocalPlayer
    size = size or 150
    return string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=%d&h=%d", player.UserId, size, size)
end

local function ResolveRemoteImage(url)
    if typeof(url) ~= "string" or url == "" then
        return nil
    end

    if url:match("^rbxassetid://") or url:match("^rbxasset://") or url:match("^rbxthumb://") or url:match("^content://") then
        return url
    end

    if not (url:match("^https?://") and getcustomasset and writefile and isfile) then
        return nil
    end

    local filename = url:match("([^/]+)$")
    if not filename then
        return nil
    end

    if not filename:match("%.png$") and not filename:match("%.jpg$") and not filename:match("%.jpeg$") and not filename:match("%.webp$") then
        filename = filename .. ".png"
    end

    local dir = "Obsidian/backgrounds/"
    if isfolder and makefolder and not isfolder(dir) then
        makefolder("Obsidian")
        makefolder(dir)
    end

    local path = dir .. filename

    if not isfile(path) then
        local ok = pcall(function()
            writefile(path, game:HttpGet(url))
        end)
        if not ok then
            return nil
        end
    end

    local ok, asset = pcall(getcustomasset, path)
    if ok and asset then
        return asset
    end

    return nil
end

local placeId = game.PlaceId
local whitelist = {
    18369214747, 18369256317, 17527910461, 18140826950, 17584310335, 16389398622,
    105833088399396, 100786491362796, 72639813364968, 98422814745197,
    125581464504341, 17527914941, 88351729804311, 118569659995312,
}
local isWhitelisted = false
for _, id in ipairs(whitelist) do
    if placeId == id then
        isWhitelisted = true
        break
    end
end
if not isWhitelisted then
    NoticeLib.ShowNotification("circle-alert", "错误", "不要在不对的游戏/大厅中执行", 8)
    return
end

local function SendSystemMessage(text)
    local channel = TextChatService:FindFirstChild("TextChannels")
    if channel then
        channel = channel:FindFirstChild("RBXGeneral")
        if channel and channel.DisplaySystemMessage then
            channel:DisplaySystemMessage(text)
        end
    end
end

SendSystemMessage('<font color="#00ff00">Gao hub</font><font color="#ffff00"> → </font><font color="#00ff00">Loading</font>')

if not isfolder("Gao hub") then
    makefolder("Gao hub")
end
if not isfolder("Gao hub/Mcc") then
    makefolder("Gao hub/Mcc")
end
local LIKES_FILE = "Gao hub/Mcc/Gaomclike.json"

local function urlEncode(str)
    if not str then
        return ""
    end
    local char_to_hex = function(c)
        return string.format("%%%02X", string.byte(c))
    end
    return string.gsub(str, "([^a-zA-Z0-9_.~-])", char_to_hex)
end

local animationComplete = Instance.new("BindableEvent")
_G.LoadingGUI = { Image = nil, RotationSpeed = 6, RotateConnection = nil, SnowUpdateConnection = nil, Gui = nil, Blur = nil, Snowflakes = nil }

do
    local AUDIO_URL = "https://raw.giteeusercontent.com/gaozi729/gaojp/raw/master/GaohubM1.mp3?metadata=eyJyIjoibWFzdGVyIiwiZnAiOiJHYW9odWJNMS5tcDMiLCJ1aWQiOjE2MDU3MTgwLCJwaWQiOjQxODM4MDc2LCJzdG8iOiJnaXQtc2hhcmRpbmctc3RvLTEwdC0wMjUiLCJycCI6InJlcG9zL2RlL2YwL2RlZjBlODA2YjI4YjkyNzlmN2RiNTlhNDVjMWEwNWZkOWEyOGQ0MzcxMDlhYmFiODhhMTMxM2QwYzFlYjAzZGEuZ2l0IiwiaXNwIjp0cnVlLCJleHBpcmVfYXQiOjE3ODc4MjAwMDB9&signature=d_XZKnkwuBTelPQqsV1pDjNuz0-LhP_5ZttX1f-vBdw"
    local SAVE_PATH = "Gao hub/kc_Music"
    local FULL_PATH = SAVE_PATH .. "/GaohubM1.mp3"

    local function ensureFolder()
        if not isfolder(SAVE_PATH) then
            makefolder(SAVE_PATH)
        end
    end

    local function downloadAudio()
        local ok, data = pcall(function()
            return game:HttpGet(AUDIO_URL)
        end)
        if not ok or not data then
            return false
        end
        ensureFolder()
        return pcall(writefile, FULL_PATH, data)
    end

    local function getSound()
        if not isfile(FULL_PATH) then
            return nil
        end
        local assetId = getcustomasset(FULL_PATH)
        if not assetId then
            return nil
        end
        local snd = Instance.new("Sound")
        snd.SoundId = assetId
        snd.Volume = 1
        snd.Parent = workspace
        return snd
    end

    if not isfile(FULL_PATH) then
        downloadAudio()
    end

    local sound = getSound()

    if not sound then
        animationComplete:Fire()
    else
        local tweenService = game:GetService("TweenService")
        local runService = game:GetService("RunService")

        local function createSnowfall(gui, count)
            local snowflakes = {}
            for i = 1, count do
                local size = math.random(4, 10)
                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(0, size, 0, size)
                frame.BackgroundColor3 = Color3.new(1, 1, 1)
                frame.BackgroundTransparency = 0.5 + math.random() * 0.4
                frame.BorderSizePixel = 0
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(1, 0)
                corner.Parent = frame
                frame.Position = UDim2.new(math.random() * 0.9 + 0.05, 0, math.random() * -0.2 - 0.1, 0)
                frame.Parent = gui
                table.insert(snowflakes, { frame = frame, speed = 0.2 + math.random() * 0.5, wind = (math.random() - 0.5) * 0.02 })
            end
            return snowflakes
        end

        local function updateSnowfall(snowflakes, dt)
            for _, sf in ipairs(snowflakes) do
                local pos = sf.frame.Position
                local y = pos.Y.Scale + sf.speed * dt * 0.4
                if y > 1.2 then
                    y = -0.2
                end
                local x = pos.X.Scale + sf.wind * dt * 0.5
                if x > 1 then
                    x = 0
                elseif x < 0 then
                    x = 1
                end
                sf.frame.Position = UDim2.new(x, 0, y, 0)
            end
        end

        local function destroySnowfall(snowflakes)
            for _, sf in ipairs(snowflakes) do
                sf.frame:Destroy()
            end
        end

        local function fadeoutSnowfall(snowflakes, duration)
            for _, sf in ipairs(snowflakes) do
                local tween = tweenService:Create(sf.frame, TweenInfo.new(duration, Enum.EasingStyle.Linear), { BackgroundTransparency = 1 })
                tween:Play()
            end
        end

        local function cleanupEffects(blur, snowflakes)
            if blur and blur.Parent then
                local blurFade = tweenService:Create(blur, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = 0 })
                blurFade:Play()
                blurFade.Completed:Connect(function()
                    blur:Destroy()
                end)
            end
            if snowflakes and #snowflakes > 0 then
                fadeoutSnowfall(snowflakes, 1)
                task.wait(1)
                destroySnowfall(snowflakes)
            end
            if _G.LoadingGUI.SnowUpdateConnection then
                _G.LoadingGUI.SnowUpdateConnection:Disconnect()
                _G.LoadingGUI.SnowUpdateConnection = nil
            end
        end

        local gui = Instance.new("ScreenGui")
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
        gui.Parent = game:GetService("CoreGui")
        _G.LoadingGUI.Gui = gui

        local blur = Instance.new("BlurEffect")
        blur.Size = 0
        blur.Parent = game:GetService("Lighting")
        _G.LoadingGUI.Blur = blur

        local image = Instance.new("ImageLabel")
        image.Image = "rbxassetid://137852711514468"
        image.Size = UDim2.new(0, 120, 0, 120)
        image.AnchorPoint = Vector2.new(0.5, 0.5)
        image.Position = UDim2.new(0.5, 0, 0.5, 0)
        image.BackgroundTransparency = 1
        image.ImageTransparency = 1
        image.Parent = gui
        _G.LoadingGUI.Image = image

        local snowflakes = createSnowfall(gui, 60)
        _G.LoadingGUI.Snowflakes = snowflakes

        local blurTween = tweenService:Create(blur, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = 12 })
        local imageFadeIn = tweenService:Create(image, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0 })

        blurTween:Play()
        imageFadeIn:Play()
        sound:Play()

        local rotateConnection, moveTween
        imageFadeIn.Completed:Wait()
        task.wait(2)

        local endPos = UDim2.new(1, -30, 0, 30)
        local endSize = UDim2.new(0, 60, 0, 60)
        moveTween = tweenService:Create(image, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = endPos, Size = endSize })
        moveTween:Play()
        moveTween.Completed:Wait()

        rotateConnection = runService.RenderStepped:Connect(function()
            if _G.LoadingGUI.Image then
                _G.LoadingGUI.Image.Rotation = (_G.LoadingGUI.Image.Rotation + _G.LoadingGUI.RotationSpeed) % 360
            end
        end)
        _G.LoadingGUI.RotateConnection = rotateConnection

        local fadeOutStarted = false
        local fadeOutConnection

        local function onAudioComplete()
            cleanupEffects(blur, snowflakes)
            if fadeOutConnection then
                fadeOutConnection:Disconnect()
            end
            animationComplete:Fire()
        end

        fadeOutConnection = runService.RenderStepped:Connect(function()
            if not fadeOutStarted and sound.TimePosition >= 17 then
                fadeOutStarted = true
                local fadeOut = tweenService:Create(sound, TweenInfo.new(1, Enum.EasingStyle.Linear), { Volume = 0 })
                fadeOut:Play()
                fadeOut.Completed:Connect(function()
                    sound:Stop()
                    sound:Destroy()
                    onAudioComplete()
                end)
            end
        end)

        sound.Ended:Connect(function()
            onAudioComplete()
        end)

        gui.Destroying:Connect(function()
            if rotateConnection then
                rotateConnection:Disconnect()
            end
            if fadeOutConnection then
                fadeOutConnection:Disconnect()
            end
            if _G.LoadingGUI.SnowUpdateConnection then
                _G.LoadingGUI.SnowUpdateConnection:Disconnect()
            end
        end)

        local dtAcc = 0
        local snowUpdateConn = runService.RenderStepped:Connect(function(dt)
            dtAcc = dtAcc + dt
            if dtAcc >= 0.03 then
                updateSnowfall(snowflakes, dtAcc)
                dtAcc = 0
            end
        end)
        _G.LoadingGUI.SnowUpdateConnection = snowUpdateConn
    end
end

animationComplete.Event:Wait()
SendSystemMessage('<font color="#00ff00">Create Window</font>')

