-- Music 功能模块。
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

local DI = {}
DI.__index = DI

local MUSIC_WIDTH = 240
local MUSIC_HEIGHT = 57
local COVER_SIZE = 36
local MUSIC_CORNER_RADIUS = UDim.new(0, 10)
local BASE_CORNER_RADIUS = UDim.new(1, 0)

local CFG = {
    TOP_OFFSET = 6, MIN_WIDTH = 72, MIN_HEIGHT = 26, MAX_WIDTH = 340,
    TEXT_SIZE = 11, TEXT_FONT = Enum.Font.GothamBold, TEXT_COLOR = Color3.fromRGB(255, 255, 255),
    BG_COLOR = Color3.fromRGB(0, 0, 0), BG_TRANSPARENCY = 0.7,
    FADE_TIME = 0.18, POP_TIME = 0.45, SIZE_TIME = 0.35,
}

local function FormatTime(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    local m = math.floor(seconds / 60)
    local s = seconds % 60
    return string.format("%d:%02d", m, s)
end

function DI.new()
    local self = setmetatable({}, DI)
    self.active = true
    self.conns = {}
    self.fps = 0
    self.ping = 0
    self.musicMode = false
    self.musicPlaying = false
    self.musicTitle = ""
    self.notificationText = nil
    self.notificationUntil = 0
    self.dragging = false
    self._totalTime = 0
    self.scale = 1
    self.onPrev = nil
    self.onPlayPause = nil
    self.onNext = nil
    self.onSeek = nil
    self.musicButtons = {}
    self.musicButtonStrokes = {}
    self.setPlayPauseIcon = nil

    local gui = Instance.new("ScreenGui")
    gui.Name = "DynamicIslandGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    local ok = pcall(function()
        gui.Parent = CoreGui
    end)
    if not ok or not gui.Parent then
        gui.Parent = playerGui
    end
    self.gui = gui

    local island = Instance.new("Frame")
    island.Name = "DynamicIsland"
    island.AnchorPoint = Vector2.new(0.5, 0)
    island.Position = UDim2.new(0.5, 0, 0, CFG.TOP_OFFSET)
    island.Size = UDim2.new(0, 30, 0, 6)
    island.BackgroundColor3 = CFG.BG_COLOR
    island.BackgroundTransparency = 1
    island.BorderSizePixel = 0
    island.ClipsDescendants = false
    island.ZIndex = 2
    island.Parent = gui
    self.island = island

    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 1
    uiScale.Parent = island
    self.uiScale = uiScale

    local glow = Instance.new("Frame")
    glow.Name = "GlowFrame"
    glow.Size = UDim2.new(1, 10, 1, 10)
    glow.Position = UDim2.new(0, -5, 0, -5)
    glow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    glow.BackgroundTransparency = 1
    glow.BorderSizePixel = 0
    glow.ZIndex = 1
    glow.Parent = island
    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = BASE_CORNER_RADIUS
    glowCorner.Parent = glow
    local glowGrad = Instance.new("UIGradient")
    glowGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
    glowGrad.Rotation = 45
    glowGrad.Parent = glow
    self.glow = glow
    self.glowGrad = glowGrad
    self.glowCorner = glowCorner

    local corner = Instance.new("UICorner")
    corner.CornerRadius = BASE_CORNER_RADIUS
    corner.Parent = island
    self.corner = corner

    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "BaseText"
    textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    textLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
    textLabel.Size = UDim2.new(1, -20, 1, -6)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = ""
    textLabel.TextColor3 = CFG.TEXT_COLOR
    textLabel.TextSize = CFG.TEXT_SIZE
    textLabel.Font = CFG.TEXT_FONT
    textLabel.TextWrapped = true
    textLabel.TextXAlignment = Enum.TextXAlignment.Center
    textLabel.TextYAlignment = Enum.TextYAlignment.Center
    textLabel.TextTransparency = 1
    textLabel.ZIndex = 3
    textLabel.Parent = island
    self.textLabel = textLabel

    local musicFrame = Instance.new("Frame")
    musicFrame.Name = "MusicFrame"
    musicFrame.Size = UDim2.new(1, 0, 1, 0)
    musicFrame.Position = UDim2.new(0, 0, 0, 0)
    musicFrame.BackgroundTransparency = 1
    musicFrame.Visible = false
    musicFrame.ZIndex = 3
    musicFrame.ClipsDescendants = false
    musicFrame.Parent = island
    self.musicFrame = musicFrame

    local cover = Instance.new("ImageLabel")
    cover.Name = "Cover"
    cover.Position = UDim2.new(0, 8, 0, 6)
    cover.Size = UDim2.new(0, COVER_SIZE, 0, COVER_SIZE)
    cover.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    cover.BackgroundTransparency = 0.2
    cover.BorderSizePixel = 0
    cover.Image = ""
    cover.ZIndex = 4
    cover.Parent = musicFrame
    local coverCorner = Instance.new("UICorner")
    coverCorner.CornerRadius = UDim.new(0, 6)
    coverCorner.Parent = cover
    self.cover = cover

    local infoFrame = Instance.new("Frame")
    infoFrame.Name = "Info"
    infoFrame.Position = UDim2.new(0, 52, 0, 6)
    infoFrame.Size = UDim2.new(0, 108, 0, 36)
    infoFrame.BackgroundTransparency = 1
    infoFrame.ZIndex = 4
    infoFrame.Parent = musicFrame
    self.infoFrame = infoFrame

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 15)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = ""
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 11
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.ZIndex = 5
    title.Parent = infoFrame
    self.titleLabel = title

    local lyric = Instance.new("TextLabel")
    lyric.Name = "Lyric"
    lyric.Size = UDim2.new(1, 0, 0, 18)
    lyric.Position = UDim2.new(0, 0, 0, 15)
    lyric.BackgroundTransparency = 1
    lyric.Text = ""
    lyric.TextColor3 = Color3.fromRGB(180, 180, 180)
    lyric.TextSize = 10
    lyric.Font = Enum.Font.Gotham
    lyric.TextXAlignment = Enum.TextXAlignment.Left
    lyric.TextWrapped = true
    lyric.TextYAlignment = Enum.TextYAlignment.Top
    lyric.TextTruncate = Enum.TextTruncate.AtEnd
    lyric.ZIndex = 5
    lyric.Parent = infoFrame
    self.lyricLabel = lyric

    local controls = Instance.new("Frame")
    controls.Name = "Controls"
    controls.Position = UDim2.new(0, 166, 0, 18)
    controls.Size = UDim2.new(0, 66, 0, 20)
    controls.BackgroundTransparency = 1
    controls.ZIndex = 4
    controls.Parent = musicFrame
    self.controls = controls

    local function makeMusicButton(parent, iconKind, xOffset)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 20, 0, 20)
        btn.Position = UDim2.new(0, xOffset, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(120, 180, 255)
        btn.BackgroundTransparency = 0.55
        btn.Text = ""
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 10
        btn.Font = Enum.Font.GothamBold
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.ZIndex = 5
        btn.Parent = parent

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = btn

        local s = Instance.new("UIStroke")
        s.Color = Color3.fromRGB(120, 180, 255)
        s.Transparency = 0.35
        s.Thickness = 1
        s.Parent = btn

        local iconLabel = Instance.new("TextLabel")
        iconLabel.Name = "Icon"
        iconLabel.Size = UDim2.fromScale(1, 1)
        iconLabel.Position = UDim2.fromScale(0, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        iconLabel.Font = Enum.Font.GothamBold
        iconLabel.TextXAlignment = Enum.TextXAlignment.Center
        iconLabel.TextYAlignment = Enum.TextYAlignment.Center
        iconLabel.RichText = false
        iconLabel.ZIndex = 6
        iconLabel.Parent = btn

        local function setIcon(kind)
            if kind == "prev" then
                iconLabel.Text = "◀◀"
                iconLabel.TextSize = 9
            elseif kind == "play" then
                iconLabel.Text = "▶"
                iconLabel.TextSize = 13
            elseif kind == "pause" then
                iconLabel.Text = "||"
                iconLabel.TextSize = 12
            elseif kind == "next" then
                iconLabel.Text = "▶▶"
                iconLabel.TextSize = 9
            end
        end
        setIcon(iconKind)

        local conn1 = btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.3 }):Play()
            TweenService:Create(s, TweenInfo.new(0.15), { Transparency = 0.15 }):Play()
        end)
        local conn2 = btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.55 }):Play()
            TweenService:Create(s, TweenInfo.new(0.15), { Transparency = 0.35 }):Play()
        end)
        table.insert(self.conns, conn1)
        table.insert(self.conns, conn2)
        table.insert(self.musicButtons, btn)
        table.insert(self.musicButtonStrokes, s)

        return btn, iconLabel, setIcon
    end

    local prevBtn, prevIcon, setPrevIcon = makeMusicButton(controls, "prev", 0)
    local playPauseBtn, playPauseIcon, setPlayPauseIcon = makeMusicButton(controls, "pause", 23)
    local nextBtn, nextIcon, setNextIcon = makeMusicButton(controls, "next", 46)

    self.prevBtn = prevBtn
    self.playPauseBtn = playPauseBtn
    self.nextBtn = nextBtn
    self.setPlayPauseIcon = setPlayPauseIcon

    table.insert(self.conns, prevBtn.MouseButton1Click:Connect(function()
        if self.onPrev then
            self.onPrev()
        end
    end))
    table.insert(self.conns, playPauseBtn.MouseButton1Click:Connect(function()
        if self.onPlayPause then
            self.onPlayPause()
        end
    end))
    table.insert(self.conns, nextBtn.MouseButton1Click:Connect(function()
        if self.onNext then
            self.onNext()
        end
    end))

    local progressArea = Instance.new("Frame")
    progressArea.Name = "ProgressArea"
    progressArea.Position = UDim2.new(0, 8, 0, 43)
    progressArea.Size = UDim2.new(1, -16, 0, 11)
    progressArea.BackgroundTransparency = 1
    progressArea.ZIndex = 5
    progressArea.Parent = musicFrame
    self.progressArea = progressArea

    local currentTimeLabel = Instance.new("TextLabel")
    currentTimeLabel.Name = "CurrentTime"
    currentTimeLabel.Size = UDim2.new(0, 21, 0, 11)
    currentTimeLabel.Position = UDim2.new(0, 0, 0, 0)
    currentTimeLabel.BackgroundTransparency = 1
    currentTimeLabel.Text = "0:00"
    currentTimeLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    currentTimeLabel.TextSize = 9
    currentTimeLabel.Font = Enum.Font.Gotham
    currentTimeLabel.TextXAlignment = Enum.TextXAlignment.Left
    currentTimeLabel.ZIndex = 6
    currentTimeLabel.Parent = progressArea
    self.currentTimeLabel = currentTimeLabel

    local totalTimeLabel = Instance.new("TextLabel")
    totalTimeLabel.Name = "TotalTime"
    totalTimeLabel.Size = UDim2.new(0, 21, 0, 11)
    totalTimeLabel.Position = UDim2.new(1, -21, 0, 0)
    totalTimeLabel.BackgroundTransparency = 1
    totalTimeLabel.Text = "0:00"
    totalTimeLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    totalTimeLabel.TextSize = 9
    totalTimeLabel.Font = Enum.Font.Gotham
    totalTimeLabel.TextXAlignment = Enum.TextXAlignment.Right
    totalTimeLabel.ZIndex = 6
    totalTimeLabel.Parent = progressArea
    self.totalTimeLabel = totalTimeLabel

    local progressTrack = Instance.new("Frame")
    progressTrack.Name = "ProgressTrack"
    progressTrack.Position = UDim2.new(0, 26, 0, 4)
    progressTrack.Size = UDim2.new(1, -52, 0, 3)
    progressTrack.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    progressTrack.BorderSizePixel = 0
    progressTrack.ZIndex = 6
    progressTrack.Parent = progressArea
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = progressTrack
    self.progressTrack = progressTrack

    local progressHit = Instance.new("TextButton")
    progressHit.Name = "ProgressHit"
    progressHit.BackgroundTransparency = 1
    progressHit.Text = ""
    progressHit.Size = UDim2.new(1, 0, 0, 16)
    progressHit.Position = UDim2.new(0, 0, 0.5, -8)
    progressHit.ZIndex = 10
    progressHit.AutoButtonColor = false
    progressHit.Parent = progressTrack
    self.progressHit = progressHit

    local progressFill = Instance.new("Frame")
    progressFill.Name = "ProgressFill"
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    progressFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    progressFill.BorderSizePixel = 0
    progressFill.ZIndex = 7
    progressFill.Parent = progressTrack
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = progressFill
    self.progressFill = progressFill

    local progressHandle = Instance.new("Frame")
    progressHandle.Name = "ProgressHandle"
    progressHandle.AnchorPoint = Vector2.new(0.5, 0.5)
    progressHandle.Position = UDim2.new(0, 0, 0.5, 0)
    progressHandle.Size = UDim2.new(0, 8, 0, 8)
    progressHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    progressHandle.BorderSizePixel = 0
    progressHandle.ZIndex = 8
    progressHandle.Parent = progressTrack
    local handleCorner = Instance.new("UICorner")
    handleCorner.CornerRadius = UDim.new(1, 0)
    handleCorner.Parent = progressHandle
    self.progressHandle = progressHandle

    local dragProgress = 0
    local function updateProgressFromX(x)
        local absPos = progressTrack.AbsolutePosition.X
        local absSize = progressTrack.AbsoluteSize.X
        if absSize <= 0 then
            return
        end
        local rel = math.clamp((x - absPos) / absSize, 0, 1)
        dragProgress = rel
        progressFill.Size = UDim2.new(rel, 0, 1, 0)
        progressHandle.Position = UDim2.new(rel, 0, 0.5, 0)
        if self._totalTime and self._totalTime > 0 then
            currentTimeLabel.Text = FormatTime(rel * self._totalTime)
        end
    end

    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            self.dragging = true
            updateProgressFromX(input.Position.X)
        end
    end

    table.insert(self.conns, progressHit.InputBegan:Connect(beginDrag))
    table.insert(self.conns, progressHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            self.dragging = true
        end
    end))

    table.insert(self.conns, UserInputService.InputChanged:Connect(function(input)
        if not self.dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            updateProgressFromX(input.Position.X)
        end
    end))

    table.insert(self.conns, UserInputService.InputEnded:Connect(function(input)
        if not self.dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            self.dragging = false
            if self.onSeek then
                pcall(self.onSeek, dragProgress)
            end
        end
    end))

    TweenService:Create(island, TweenInfo.new(CFG.POP_TIME, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 150, 0, CFG.MIN_HEIGHT),
        BackgroundTransparency = CFG.BG_TRANSPARENCY,
    }):Play()
    TweenService:Create(glow, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()

    task.spawn(function()
        local hue = 0.6
        while self.active and glow.Parent do
            hue = (hue + 0.005) % 1
            local cA = Color3.fromHSV(hue, 0.8, 1)
            local cB = Color3.fromHSV((hue + 0.3) % 1, 0.8, 1)
            glowGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, cA), ColorSequenceKeypoint.new(1, cB) })
            for _, btn in ipairs(self.musicButtons) do
                if btn.Parent then
                    btn.BackgroundColor3 = cA
                end
            end
            for _, s in ipairs(self.musicButtonStrokes) do
                if s.Parent then
                    s.Color = cA
                end
            end
            task.wait(0.05)
        end
    end)

    local fpsCount, fpsTimer = 0, 0
    table.insert(self.conns, RunService.RenderStepped:Connect(function(dt)
        fpsCount = fpsCount + 1
        fpsTimer = fpsTimer + dt
        if fpsTimer >= 1 then
            self.fps = fpsCount
            fpsCount = 0
            fpsTimer = 0
        end
    end))

    task.spawn(function()
        while self.active do
            local ok2, ping = pcall(function()
                return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            if ok2 and ping then
                self.ping = math.floor(ping)
            end
            task.wait(2)
        end
    end)

    task.spawn(function()
        while self.active do
            task.wait(0.5)
            if not self.musicMode and not self.notificationText then
                self:RefreshBase()
            end
        end
    end)

    task.wait(0.4)
    if self.active then
        self:RefreshBase()
    end
    return self
end

function DI:DisplayText(text)
    if not self.active then
        return
    end
    self.textLabel.Text = text
    local ts = TextService:GetTextSize(text, CFG.TEXT_SIZE, CFG.TEXT_FONT, Vector2.new(2000, 100))
    local w = math.clamp(ts.X + 44, CFG.MIN_WIDTH, CFG.MAX_WIDTH)
    TweenService:Create(self.island, TweenInfo.new(CFG.SIZE_TIME, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, w, 0, CFG.MIN_HEIGHT),
    }):Play()
    TweenService:Create(self.textLabel, TweenInfo.new(CFG.FADE_TIME), { TextTransparency = 0 }):Play()
end

function DI:RefreshBase()
    if not self.active or self.musicMode then
        return
    end
    self:DisplayText(string.format("FPS %d  |  ping %d ms", self.fps, self.ping))
end

function DI:ShowNotification(text, duration)
    if not self.active then
        return
    end
    duration = duration or 3
    self.notificationText = text
    self.notificationUntil = tick() + duration
    if self.musicMode then
        self.lyricLabel.Text = text
        self.lyricLabel.TextColor3 = Color3.fromRGB(255, 220, 120)
    else
        self:DisplayText(text)
        task.delay(duration, function()
            if not self.active then
                return
            end
            if tick() >= (self.notificationUntil or 0) and self.notificationText == text then
                self.notificationText = nil
                self:RefreshBase()
            end
        end)
    end
end

function DI:ApplyShape(radius)
    if not self.active then
        return
    end
    self.corner.CornerRadius = radius
    self.glowCorner.CornerRadius = radius
end

function DI:SetScale(scale)
    scale = math.clamp(tonumber(scale) or 1, 0.5, 2.0)
    self.scale = scale
    if self.uiScale then
        self.uiScale.Scale = scale
    end
    if self.island then
        self.island.Position = UDim2.new(0.5, 0, 0, CFG.TOP_OFFSET / scale)
    end
end

function DI:SetMusic(title)
    if not self.active then
        return
    end
    local wasInMusic = self.musicMode
    self.musicMode = true
    self.musicPlaying = true
    self.musicTitle = title or "未知歌曲"
    self.notificationText = nil
    self.notificationUntil = 0
    self.dragging = false
    self.textLabel.Visible = false
    self.textLabel.TextTransparency = 1
    self.musicFrame.Visible = true
    self.titleLabel.Text = self.musicTitle
    self.lyricLabel.Text = ""
    self.lyricLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    self.currentTimeLabel.Text = "0:00"
    self.totalTimeLabel.Text = "0:00"
    self.progressFill.Size = UDim2.new(0, 0, 1, 0)
    self.progressHandle.Position = UDim2.new(0, 0, 0.5, 0)
    self:ApplyShape(MUSIC_CORNER_RADIUS)
    if not wasInMusic then
        TweenService:Create(self.island, TweenInfo.new(CFG.SIZE_TIME, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, MUSIC_WIDTH, 0, MUSIC_HEIGHT),
        }):Play()
    end
end

function DI:StopMusic()
    if not self.active then
        return
    end
    self.musicMode = false
    self.musicPlaying = false
    self.dragging = false
    self.musicFrame.Visible = false
    self.textLabel.Visible = true
    self:ApplyShape(BASE_CORNER_RADIUS)
    self.textLabel.TextTransparency = 1
    self:RefreshBase()
end

function DI:SetMusicCover(assetId)
    if not self.active then
        return
    end
    if assetId and assetId ~= "" then
        self.cover.Image = assetId
        self.cover.BackgroundTransparency = 1
    else
        self.cover.Image = ""
        self.cover.BackgroundTransparency = 0.2
    end
end

function DI:SetMusicLyric(text)
    if not self.active or not self.musicMode then
        return
    end
    if self.notificationText and tick() < (self.notificationUntil or 0) then
        return
    end
    if self.notificationText then
        self.notificationText = nil
        self.lyricLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    end
    if self.lyricLabel.Text ~= text then
        self.lyricLabel.Text = text or ""
    end
end

function DI:SetMusicProgress(progress, currentTime, totalTime)
    if not self.active or not self.musicMode then
        return
    end
    if totalTime then
        self._totalTime = totalTime
    end
    if self.dragging then
        return
    end
    progress = math.clamp(progress or 0, 0, 1)
    self.progressFill.Size = UDim2.new(progress, 0, 1, 0)
    self.progressHandle.Position = UDim2.new(progress, 0, 0.5, 0)
    if currentTime then
        self.currentTimeLabel.Text = FormatTime(currentTime)
    end
    if totalTime then
        self.totalTimeLabel.Text = FormatTime(totalTime)
    end
end

function DI:SetPlayState(playing)
    if not self.active or not self.musicMode then
        return
    end
    if self.setPlayPauseIcon then
        self.setPlayPauseIcon(playing and "pause" or "play")
    end
end

function DI:Destroy()
    if not self.active then
        return
    end
    self.active = false
    for _, c in ipairs(self.conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    self.conns = {}
    if self.gui then
        pcall(function()
            self.gui.Parent = nil
            self.gui:Destroy()
        end)
        self.gui = nil
    end
end

local Island = nil
local isPlaying = false
local currentSound = nil
local currentSong = nil
local currentFilePath = nil
local currentCoverFile = nil
local currentCoverAssetId = nil
local currentLyrics = {}
local currentSpeed = 1
local currentVolume = 0.79
local isLoading = false
local playMode = "listLoop"
local togglingFromCheckbox = false
local CurrentIslandScale = 1.0
local CurrentCornerRadius = 12

local searchResults = {}
local likedSongs = {}

local soundSettings = { spatial = false, reverb = 0, echo = 0, equalizer = "平直", tremolo = 0 }
local spatialPart = nil
local spatialFollowConn = nil

local prevSong, nextSong, togglePlay

local function ensureSpatialPart()
    if spatialPart and spatialPart.Parent then
        return spatialPart
    end
    spatialPart = Instance.new("Part")
    spatialPart.Name = "GaoHub-SpatialAnchor"
    spatialPart.Anchored = true
    spatialPart.CanCollide = false
    spatialPart.CanQuery = false
    spatialPart.CanTouch = false
    spatialPart.Transparency = 1
    spatialPart.Size = Vector3.new(0.1, 0.1, 0.1)
    spatialPart.Parent = workspace
    if not spatialFollowConn then
        spatialFollowConn = RunService.RenderStepped:Connect(function()
            local cam = workspace.CurrentCamera
            if cam and spatialPart and spatialPart.Parent then
                spatialPart.CFrame = cam.CFrame
            end
        end)
    end
    return spatialPart
end

local function cleanupSpatialPart()
    if spatialFollowConn then
        spatialFollowConn:Disconnect()
        spatialFollowConn = nil
    end
    if spatialPart then
        spatialPart:Destroy()
        spatialPart = nil
    end
end

local function clearSoundEffects(sound)
    if not sound then
        return
    end
    for _, child in ipairs(sound:GetChildren()) do
        if child:IsA("SoundEffect") then
            child:Destroy()
        end
    end
end

local function applySoundEffects(sound)
    if not sound or not sound.Parent then
        return
    end
    clearSoundEffects(sound)

    if soundSettings.reverb > 0 then
        local reverb = Instance.new("ReverbSoundEffect")
        reverb.DecayTime = 0.5 + soundSettings.reverb * 3
        reverb.Density = 0.5 + soundSettings.reverb * 0.5
        reverb.Diffusion = 0.5 + soundSettings.reverb * 0.5
        reverb.DryLevel = 0
        reverb.WetLevel = -40 + 30 * soundSettings.reverb
        reverb.Priority = 0
        reverb.Parent = sound
    end

    if soundSettings.echo > 0 then
        local echo = Instance.new("EchoSoundEffect")
        echo.Delay = 0.25 + soundSettings.echo * 0.4
        echo.Feedback = soundSettings.echo * 0.55
        echo.DryLevel = 0
        echo.WetLevel = -40 + 30 * soundSettings.echo
        echo.Priority = 1
        echo.Parent = sound
    end

    local eqPresets = {
        ["平直"] = { Low = 0, Mid = 0, High = 0 },
        ["低音增强"] = { Low = 8, Mid = 0, High = -3 },
        ["人声增强"] = { Low = -3, Mid = 6, High = 0 },
        ["高音增强"] = { Low = -3, Mid = 0, High = 8 },
    }
    local eq = eqPresets[soundSettings.equalizer]
    if eq and (eq.Low ~= 0 or eq.Mid ~= 0 or eq.High ~= 0) then
        local equalizer = Instance.new("EqualizerSoundEffect")
        equalizer.LowGain = eq.Low
        equalizer.MidGain = eq.Mid
        equalizer.HighGain = eq.High
        equalizer.Priority = 2
        equalizer.Parent = sound
    end

    if soundSettings.tremolo > 0 then
        local tremolo = Instance.new("TremoloSoundEffect")
        tremolo.Depth = soundSettings.tremolo
        tremolo.Duty = 0.5
        tremolo.Frequency = 3 + soundSettings.tremolo * 7
        tremolo.Priority = 3
        tremolo.Parent = sound
    end
end

local function applySpatialMode(sound)
    if not sound or not sound.Parent then
        return
    end
    local wasPlaying = sound.IsPlaying
    local pos = sound.TimePosition
    if soundSettings.spatial then
        local part = ensureSpatialPart()
        sound.Parent = part
        sound.RollOffMode = Enum.RollOffMode.Inverse
        sound.RollOffMinDistance = 8
        sound.RollOffMaxDistance = 120
    else
        sound.Parent = workspace
        sound.RollOffMode = Enum.RollOffMode.Inverse
        sound.RollOffMinDistance = 10
        sound.RollOffMaxDistance = 10000
    end
    if wasPlaying and not sound.IsPlaying then
        pcall(function()
            sound:Play()
            sound.TimePosition = pos
        end)
    end
end

local function refreshCurrentSoundEffects()
    if currentSound and currentSound.Parent then
        applySoundEffects(currentSound)
    end
end

local function SetIslandEnabled(enabled)
    if enabled then
        if not Island then
            Island = DI.new()
            Island.onPrev = function()
                if prevSong then
                    prevSong()
                end
            end
            Island.onPlayPause = function()
                if togglePlay then
                    togglePlay()
                end
            end
            Island.onNext = function()
                if nextSong then
                    nextSong()
                end
            end
            Island.onSeek = function(progress)
                if currentSound and currentSound.Parent then
                    local total = currentSound.TimeLength
                    if total and total > 0 then
                        pcall(function()
                            currentSound.TimePosition = progress * total
                        end)
                    end
                end
            end
            pcall(function()
                Island:SetScale(CurrentIslandScale)
            end)
            if currentSong then
                Island:SetMusic(currentSong.name or "未知歌曲")
                Island:SetPlayState(isPlaying)
                if currentCoverAssetId then
                    Island:SetMusicCover(currentCoverAssetId)
                end
            end
        end
    else
        if Island then
            local old = Island
            Island = nil
            pcall(function()
                old:Destroy()
            end)
        end
    end
end

local OriginalNotify = Library.Notify
Library.Notify = function(self, config)
    if not config then
        return
    end
    if Island then
        local text = config.Title or ""
        if config.Description and config.Description ~= "" then
            text = text .. " · " .. config.Description
        end
        Island:ShowNotification(text, config.Time or 3)
    else
        return OriginalNotify(self, config)
    end
end

local function loadLikes()
    local ok, data = pcall(function()
        return readfile(LIKES_FILE)
    end)
    if ok and data then
        local decodeOk, decoded = pcall(function()
            return HttpService:JSONDecode(data)
        end)
        if decodeOk and type(decoded) == "table" then
            likedSongs = {}
            for _, s in ipairs(decoded) do
                if type(s) == "table" then
                    table.insert(likedSongs, { name = s.name or "", singer = s.singer or "", cover = s.cover or "", id = s.id })
                end
            end
            return
        end
    end
    likedSongs = {}
end

local function saveLikes()
    local encoded = HttpService:JSONEncode(likedSongs)
    pcall(function()
        writefile(LIKES_FILE, encoded)
    end)
end

loadLikes()

local function refreshFavoriteDropdown()
    local names = {}
    for _, s in ipairs(likedSongs) do
        table.insert(names, s.name)
    end
    if #names == 0 then
        names = { "暂无喜欢的音乐" }
    end
    if Options.FavoriteDropdown then
        Options.FavoriteDropdown:SetValues(names)
        Options.FavoriteDropdown:SetValue(names[1])
    end
end

local function fetchSongs(keyword)
    if not keyword or keyword == "" then
        return {}
    end
    local encoded = urlEncode(keyword)
    local url = "https://oiapi.net/api/Music_163?name=" .. encoded .. "&limit=100"
    local ok, result = pcall(function()
        return HttpService:RequestAsync({ Url = url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
    end)
    if not ok or not result or not result.Success then
        return {}
    end
    local decodeOk, data = pcall(function()
        return HttpService:JSONDecode(result.Body)
    end)
    if not decodeOk or not data or data.code ~= 0 or not data.data then
        return {}
    end
    local seen, out = {}, {}
    for _, s in ipairs(data.data) do
        local name = s.name or "未知"
        local singer = ""
        if s.singers and #s.singers > 0 then
            singer = s.singers[1].name or ""
        end
        local key = name .. "|" .. singer
        if not seen[key] then
            seen[key] = true
            table.insert(out, { name = name, singer = singer, cover = s.picurl or "", id = s.id })
        end
    end
    return out
end

local function fetchSingleSongURL(song)
    if not song then
        return nil
    end
    local url
    if song.id then
        url = "https://oiapi.net/api/Music_163?id=" .. tostring(song.id)
    else
        url = "https://oiapi.net/api/Music_163?name=" .. urlEncode(song.name) .. "&n=1"
    end
    local ok, result = pcall(function()
        return HttpService:RequestAsync({ Url = url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
    end)
    if not ok or not result or not result.Success then
        return nil
    end
    local decodeOk, data = pcall(function()
        return HttpService:JSONDecode(result.Body)
    end)
    if not decodeOk or not data or data.code ~= 0 or not data.data then
        return nil
    end
    local d = data.data
    if type(d) == "table" and #d > 0 and d[1].url then
        return d[1].url
    end
    if type(d) == "table" and d.url then
        return d.url
    end
    return nil
end

local function fetchCoverURL(song)
    if not song then
        return nil
    end
    local url
    if song.id then
        url = "https://oiapi.net/api/Music_163?id=" .. tostring(song.id)
    else
        url = "https://oiapi.net/api/Music_163?name=" .. urlEncode(song.name)
    end
    local ok, result = pcall(function()
        return HttpService:RequestAsync({ Url = url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
    end)
    if not ok or not result or not result.Success then
        return nil
    end
    local decodeOk, data = pcall(function()
        return HttpService:JSONDecode(result.Body)
    end)
    if not decodeOk or not data or data.code ~= 0 or not data.data or #data.data == 0 then
        return nil
    end
    return data.data[1].picurl
end

local function fetchLyricsRaw(song)
    if not song then
        return nil
    end
    local url
    if song.id then
        url = "https://api.paugram.com/netease/?id=" .. tostring(song.id)
    else
        url = "https://api.paugram.com/netease/?title=" .. urlEncode(song.name)
    end
    local ok, result = pcall(function()
        return HttpService:RequestAsync({ Url = url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
    end)
    if not ok or not result or not result.Success then
        return nil
    end
    local decodeOk, data = pcall(function()
        return HttpService:JSONDecode(result.Body)
    end)
    if not decodeOk or not data or not data.lyric then
        return nil
    end
    return data.lyric
end

local function parseLRC(lrcText)
    local out = {}
    for line in lrcText:gmatch("[^\r\n]+") do
        local times = {}
        for ts in line:gmatch("%[([%d:%.]+)%]") do
            local m, s, ms = ts:match("(%d+):(%d+):?(%d*)")
            m, s = tonumber(m) or 0, tonumber(s) or 0
            local msNum = 0
            if ms and ms ~= "" then
                if #ms == 2 then
                    msNum = tonumber(ms) / 100
                else
                    msNum = tonumber(ms:sub(1, 3)) / 1000
                end
            end
            table.insert(times, m * 60 + s + msNum)
        end
        local text = line:gsub("%[%d+:%d+%.?%d*%]", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text ~= "" then
            for _, t in ipairs(times) do
                table.insert(out, { time = t, text = text })
            end
        end
    end
    table.sort(out, function(a, b)
        return a.time < b.time
    end)
    return out
end

local function syncPlaybackToggle(state)
    if togglingFromCheckbox then
        return
    end
    if Toggles.PlaybackToggle then
        local cur = Toggles.PlaybackToggle.Value
        if cur ~= state then
            togglingFromCheckbox = true
            pcall(function()
                Toggles.PlaybackToggle:SetValue(state)
            end)
            togglingFromCheckbox = false
        end
    end
end

local function stopCurrentMusic()
    if currentSound then
        if spatialPart and currentSound.Parent == spatialPart then
            currentSound.Parent = workspace
        end
        pcall(function()
            currentSound:Stop()
        end)
        pcall(function()
            currentSound:Destroy()
        end)
        currentSound = nil
    end
    isPlaying = false
    currentSong = nil
    currentCoverAssetId = nil
    currentLyrics = {}
    if Island then
        Island:StopMusic()
    end
    syncPlaybackToggle(false)
    cleanupSpatialPart()
end

local function playUrl(url, onEnded)
    local ok, rawData = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok then
        return nil
    end
    local path = "GaoHub-Music_" .. tostring(tick()) .. ".mp3"
    local wok = pcall(function()
        writefile(path, rawData)
    end)
    if not wok then
        return nil
    end
    local assetId
    local aok = pcall(function()
        assetId = getcustomasset(path)
    end)
    if not aok then
        pcall(delfile, path)
        return nil
    end

    local sound = Instance.new("Sound")
    sound.Name = "GaoHub-Music"
    sound.SoundId = assetId
    sound.Volume = currentVolume
    sound.PlaybackSpeed = currentSpeed

    if soundSettings.spatial then
        local part = ensureSpatialPart()
        sound.Parent = part
        sound.RollOffMode = Enum.RollOffMode.Inverse
        sound.RollOffMinDistance = 8
        sound.RollOffMaxDistance = 120
    else
        sound.Parent = workspace
    end

    applySoundEffects(sound)

    local pok = pcall(function()
        sound:Play()
    end)
    if not pok then
        sound:Destroy()
        pcall(delfile, path)
        return nil
    end

    if currentFilePath and currentFilePath ~= path then
        pcall(delfile, currentFilePath)
    end
    currentFilePath = path

    sound.Ended:Connect(function()
        if currentSound == sound then
            if type(onEnded) == "function" then
                onEnded()
            end
        end
    end)

    return sound
end

local function getNextIndex(idx, total)
    if total == 0 then
        return nil
    end
    if playMode == "sequence" then
        if idx < total then
            return idx + 1
        else
            return nil
        end
    elseif playMode == "listLoop" then
        if idx < total then
            return idx + 1
        else
            return 1
        end
    elseif playMode == "singleLoop" then
        return idx
    elseif playMode == "shuffle" then
        if total == 1 then
            return 1
        end
        local n
        repeat
            n = math.random(1, total)
        until n ~= idx
        return n
    end
end

local function getPrevIndex(idx, total)
    if total == 0 then
        return nil
    end
    if playMode == "sequence" then
        if idx > 1 then
            return idx - 1
        else
            return nil
        end
    elseif playMode == "listLoop" then
        if idx > 1 then
            return idx - 1
        else
            return total
        end
    elseif playMode == "singleLoop" then
        return idx
    elseif playMode == "shuffle" then
        if total == 1 then
            return 1
        end
        local n
        repeat
            n = math.random(1, total)
        until n ~= idx
        return n
    end
end

local function findSongIndex(song, list)
    if not song or not list then
        return nil
    end
    for i, s in ipairs(list) do
        if s == song or (s.name == song.name and s.singer == song.singer) then
            return i
        end
    end
    return nil
end

local currentListName = nil
local currentListIndex = nil

local function playSong(song, listName)
    if isLoading then
        return
    end
    if not song then
        return
    end

    if currentSound then
        if spatialPart and currentSound.Parent == spatialPart then
            currentSound.Parent = workspace
        end
        pcall(function()
            currentSound:Stop()
        end)
        pcall(function()
            currentSound:Destroy()
        end)
        currentSound = nil
    end
    isPlaying = false

    isLoading = true
    currentSong = song
    currentListName = listName
    currentListIndex = findSongIndex(song, (listName == "liked") and likedSongs or searchResults)
    currentLyrics = {}
    currentCoverAssetId = nil

    if Island then
        Island:SetMusic(song.name or "未知歌曲")
        Island:SetMusicCover(nil)
        Island:SetPlayState(true)
    end

    task.spawn(function()
        task.spawn(function()
            local coverUrl = song.cover
            if not coverUrl or coverUrl == "" then
                coverUrl = fetchCoverURL(song)
                if coverUrl and coverUrl ~= "" then
                    song.cover = coverUrl
                end
            end
            if not coverUrl or coverUrl == "" then
                return
            end

            local ok, raw = pcall(function()
                return game:HttpGet(coverUrl)
            end)
            if not ok or not raw then
                return
            end

            local fn = "GaoHub-Cover_" .. tostring(tick()) .. ".jpg"
            local wok = pcall(function()
                writefile(fn, raw)
            end)
            if not wok then
                return
            end

            local assetId
            local aok = pcall(function()
                assetId = getcustomasset(fn)
            end)
            if not aok then
                pcall(delfile, fn)
                return
            end
            if currentSong ~= song then
                pcall(delfile, fn)
                return
            end
            if currentCoverFile and currentCoverFile ~= fn then
                pcall(delfile, currentCoverFile)
            end
            currentCoverFile = fn
            currentCoverAssetId = assetId
            if Island then
                Island:SetMusicCover(assetId)
            end
        end)

        task.spawn(function()
            local raw = fetchLyricsRaw(song)
            if currentSong ~= song then
                return
            end
            currentLyrics = raw and parseLRC(raw) or {}
        end)

        local url = fetchSingleSongURL(song)
        if not url then
            isLoading = false
            if Island then
                Island:StopMusic()
            end
            syncPlaybackToggle(false)
            return
        end

        local function onEnded()
            if not isPlaying then
                return
            end
            local list = (currentListName == "liked") and likedSongs or searchResults
            local nextIdx = getNextIndex(currentListIndex or 1, #list)
            if nextIdx then
                playSong(list[nextIdx], currentListName)
            else
                stopCurrentMusic()
            end
        end

        local sound = playUrl(url, onEnded)
        if sound then
            currentSound = sound
            isPlaying = true
            if Island then
                Island:SetMusic(song.name or "未知歌曲")
                Island:SetPlayState(true)
                if currentCoverAssetId then
                    Island:SetMusicCover(currentCoverAssetId)
                end
            end
            syncPlaybackToggle(true)
        else
            if Island then
                Island:StopMusic()
            end
            syncPlaybackToggle(false)
        end
        isLoading = false
    end)
end

function togglePlay()
    if not currentSound or not currentSound.Parent then
        return
    end
    if isPlaying then
        pcall(function()
            currentSound:Pause()
        end)
        isPlaying = false
        if Island then
            Island:SetPlayState(false)
        end
        syncPlaybackToggle(false)
    else
        pcall(function()
            currentSound:Resume()
        end)
        isPlaying = true
        if Island then
            Island:SetPlayState(true)
        end
        syncPlaybackToggle(true)
    end
end

function prevSong()
    local list = (currentListName == "liked") and likedSongs or searchResults
    if #list == 0 then
        return
    end
    local idx = currentListIndex or 1
    local newIdx = getPrevIndex(idx, #list)
    if newIdx then
        playSong(list[newIdx], currentListName)
    end
end

function nextSong()
    local list = (currentListName == "liked") and likedSongs or searchResults
    if #list == 0 then
        return
    end
    local idx = currentListIndex or 1
    local newIdx = getNextIndex(idx, #list)
    if newIdx then
        playSong(list[newIdx], currentListName)
    end
end

local function togglePlayForSong(song, listName)
    if not song then
        return
    end
    if isPlaying and currentSong and currentSong.name == song.name and currentSong.singer == song.singer then
        stopCurrentMusic()
    else
        playSong(song, listName)
    end
end
