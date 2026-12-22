-- 1.15 遗产模块：完整保留原自动沙漠 1500m 任务源码并提供启动入口。
_G.GaoHubStart1500mTask = function()
    local taskSource = [=====[
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local function GetParent()
	local ok, result = pcall(function()
		if typeof(gethui) == "function" then return gethui() end
		if getgenv then
			local env = getgenv()
			if env and typeof(env.gethui) == "function" then return env.gethui() end
		end
		return nil
	end)
	if ok and result then return result end
	return CoreGui
end

local Scheme = {
	BackgroundColor = Color3.fromRGB(15, 15, 15),
	MainColor = Color3.fromRGB(25, 25, 25),
	AccentColor = Color3.fromRGB(125, 85, 255),
	OutlineColor = Color3.fromRGB(40, 40, 40),
	FontColor = Color3.new(1, 1, 1),
	DarkColor = Color3.new(0, 0, 0),
	RedColor = Color3.fromRGB(255, 50, 50),
	DestructiveColor = Color3.fromRGB(220, 38, 38),
	Font = Font.fromEnum(Enum.Font.Code),
}
local CornerRadius = 4
local RED_HEX = "#FF3232"

local POPUP_SIZE = Vector2.new(200, 78)
local MARGIN = 24
local VISIBLE_POS = UDim2.new(1, -MARGIN, 0, MARGIN)
local HIDDEN_POS = UDim2.new(1, POPUP_SIZE.X + MARGIN, 0, MARGIN)
local CENTER_POS = UDim2.new(0.5, POPUP_SIZE.X / 2, 0.5, -POPUP_SIZE.Y / 2)
local TITLE_HEIGHT = 34

local Connections = {}
local function AddConnection(conn)
	table.insert(Connections, conn)
	return conn
end

local Icons = nil
pcall(function()
	local src = game:HttpGet("https://raw.githubusercontent.com/notpoiu/Molto/refs/heads/main/source.lua")
	local module = loadstring(src)()
	if module then
		module.SetProvider("lucide")
		Icons = module
	end
end)

local function GetIcon(name)
	if not Icons then return nil end
	local ok, icon = pcall(Icons.GetAsset, name)
	if ok and icon then return icon end
	return nil
end

local function ApplyIcon(button, icon)
	local img = button:FindFirstChild("Icon")
	if not img or not icon then return end
	local oldFont = img:FindFirstChild("__IconFont")
	if oldFont then oldFont:Destroy() end

	if icon.FontFace and icon.Text then
		img.Image = ""
		local fontLabel = Instance.new("TextLabel")
		fontLabel.Name = "__IconFont"
		fontLabel.BackgroundTransparency = 1
		fontLabel.Size = UDim2.fromScale(1, 1)
		fontLabel.FontFace = icon.FontFace
		fontLabel.Text = icon.Text
		fontLabel.TextColor3 = img.ImageColor3
		fontLabel.TextTransparency = img.ImageTransparency
		fontLabel.TextScaled = false
		fontLabel.TextSize = 16
		fontLabel.Parent = img
	else
		img.Image = icon.Url or ""
		img.ImageRectOffset = icon.ImageRectOffset or Vector2.zero
		img.ImageRectSize = icon.ImageRectSize or Vector2.zero
	end
end

local function SetIconColor(button, color)
	local img = button:FindFirstChild("Icon")
	if not img then return end
	img.ImageColor3 = color
	local font = img:FindFirstChild("__IconFont")
	if font and font:IsA("TextLabel") then font.TextColor3 = color end
end

local function SetIconTransparency(button, transparency)
	local img = button:FindFirstChild("Icon")
	if not img then return end
	img.ImageTransparency = transparency
	local font = img:FindFirstChild("__IconFont")
	if font and font:IsA("TextLabel") then font.TextTransparency = transparency end
end

local function TweenIconTransparency(button, transparency, duration)
	local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local img = button:FindFirstChild("Icon")
	if not img then return end
	TweenService:Create(img, info, { ImageTransparency = transparency }):Play()
	local font = img:FindFirstChild("__IconFont")
	if font and font:IsA("TextLabel") then
		TweenService:Create(font, info, { TextTransparency = transparency }):Play()
	end
end

local function TweenIconRotation(button, rotation, duration)
	local img = button:FindFirstChild("Icon")
	if not img then return end
	TweenService:Create(img, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = rotation }):Play()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GaoHubAutoBuyer"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parentOk = pcall(function() screenGui.Parent = GetParent() end)
if not parentOk or not screenGui.Parent then
	screenGui.Parent = playerGui
end

local frame = Instance.new("Frame")
frame.Name = "Popup"
frame.AnchorPoint = Vector2.new(1, 0)
frame.Position = HIDDEN_POS
frame.Size = UDim2.fromOffset(POPUP_SIZE.X, POPUP_SIZE.Y)
frame.BackgroundColor3 = Scheme.BackgroundColor
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, CornerRadius)
corner.Parent = frame

local outlineStroke = Instance.new("UIStroke")
outlineStroke.Color = Scheme.OutlineColor
outlineStroke.Thickness = 1
outlineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
outlineStroke.ZIndex = 2
outlineStroke.Parent = frame

local shadowStroke = Instance.new("UIStroke")
shadowStroke.Color = Scheme.DarkColor
shadowStroke.Thickness = 1.5
shadowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
shadowStroke.ZIndex = 1
shadowStroke.Parent = frame

local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.BackgroundTransparency = 1
titleBar.Size = UDim2.new(1, 0, 0, TITLE_HEIGHT)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.FontFace = Scheme.Font
titleBar.TextSize = 15
titleBar.TextColor3 = Scheme.FontColor
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.RichText = true
titleBar.Text = string.format('<font color="%s">G</font>ao hub', RED_HEX)
titleBar.Parent = frame

local titlePadding = Instance.new("UIPadding")
titlePadding.PaddingLeft = UDim.new(0, 12)
titlePadding.PaddingRight = UDim.new(0, 112)
titlePadding.Parent = titleBar

local divider = Instance.new("Frame")
divider.Name = "Divider"
divider.BackgroundColor3 = Scheme.OutlineColor
divider.BorderSizePixel = 0
divider.Size = UDim2.new(1, 0, 0, 1)
divider.Position = UDim2.new(0, 0, 0, TITLE_HEIGHT)
divider.Parent = frame

local function createIconButton(rightOffset)
	local btn = Instance.new("TextButton")
	btn.BackgroundTransparency = 1
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.new(1, rightOffset, 0, TITLE_HEIGHT / 2)
	btn.Size = UDim2.fromOffset(22, 22)
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 3
	btn.Parent = frame
	local img = Instance.new("ImageLabel")
	img.Name = "Icon"
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Parent = btn
	return btn
end

local closeBtn = createIconButton(-8)
local collapseBtn = createIconButton(-8 - 22 - 4)
local arrowBtn = createIconButton(-8 - 22 * 2 - 4 * 2)
local pinBtn = createIconButton(-8 - 22 * 3 - 4 * 3)

local closeIconData = GetIcon("x")
if closeIconData then ApplyIcon(closeBtn, closeIconData) end
local collapseIconData = GetIcon("chevron-up")
if collapseIconData then ApplyIcon(collapseBtn, collapseIconData) end
local arrowIconData = GetIcon("arrow-down-left")
if arrowIconData then ApplyIcon(arrowBtn, arrowIconData) end
local pinIconData = GetIcon("pin")
if pinIconData then ApplyIcon(pinBtn, pinIconData) end

SetIconTransparency(closeBtn, 0.4)
SetIconColor(closeBtn, Scheme.FontColor)
SetIconTransparency(collapseBtn, 0.4)
SetIconColor(collapseBtn, Scheme.FontColor)
SetIconTransparency(pinBtn, 0)
SetIconColor(pinBtn, Scheme.RedColor)
SetIconTransparency(arrowBtn, 0.4)
SetIconColor(arrowBtn, Scheme.FontColor)

local function HookHover(button, hoverTransparency, normalTransparency)
	AddConnection(button.MouseEnter:Connect(function() TweenIconTransparency(button, hoverTransparency, 0.1) end))
	AddConnection(button.MouseLeave:Connect(function() TweenIconTransparency(button, normalTransparency, 0.1) end))
end
HookHover(arrowBtn, 0, 0.4)
HookHover(collapseBtn, 0, 0.4)
HookHover(closeBtn, 0, 0.4)

local canDrag = false
local isCentered = false
local isCollapsed = false
local isClosed = false
local positionTween = nil
local sizeTween = nil

local function TweenToPosition(targetPos, duration)
	if positionTween then positionTween:Cancel() end
	positionTween = TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = targetPos })
	positionTween:Play()
end

local function RefreshArrowIcon(duration)
	TweenIconRotation(arrowBtn, isCentered and 180 or 0, duration)
end

AddConnection(pinBtn.MouseButton1Click:Connect(function()
	canDrag = not canDrag
	SetIconColor(pinBtn, canDrag and Scheme.FontColor or Scheme.RedColor)
end))

AddConnection(arrowBtn.MouseButton1Click:Connect(function()
	isCentered = not isCentered
	RefreshArrowIcon(0.4)
	if isCentered then TweenToPosition(CENTER_POS, 0.4) else TweenToPosition(VISIBLE_POS, 0.4) end
end))

local dragging = false
local dragStart = nil
local startPos = nil
AddConnection(titleBar.InputBegan:Connect(function(input)
	if not canDrag then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	dragging = true
	dragStart = input.Position
	startPos = frame.Position
	titleBar.TextTransparency = 0.5
end))

AddConnection(UserInputService.InputChanged:Connect(function(input)
	if not dragging or not canDrag or not dragStart or not startPos then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local delta = input.Position - dragStart
	frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end))

AddConnection(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		dragStart = nil
		startPos = nil
		titleBar.TextTransparency = 0
	end
end))

local toggleMain = Instance.new("TextButton")
toggleMain.BackgroundTransparency = 1
toggleMain.Size = UDim2.new(1, -24, 0, 20)
toggleMain.Position = UDim2.new(0, 12, 0, TITLE_HEIGHT + 12)
toggleMain.Text = ""
toggleMain.AutoButtonColor = false
toggleMain.Parent = frame

local tmBg = Instance.new("Frame")
tmBg.BackgroundColor3 = Scheme.MainColor
tmBg.BorderSizePixel = 0
tmBg.AnchorPoint = Vector2.new(0, 0.5)
tmBg.Position = UDim2.new(0, 0, 0.5, 0)
tmBg.Size = UDim2.fromOffset(32, 18)
tmBg.Parent = toggleMain

local tmBgCorner = Instance.new("UICorner")
tmBgCorner.CornerRadius = UDim.new(1, 0)
tmBgCorner.Parent = tmBg

local tmBgStroke = Instance.new("UIStroke")
tmBgStroke.Color = Scheme.OutlineColor
tmBgStroke.Thickness = 1
tmBgStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tmBgStroke.Parent = tmBg

local tmDot = Instance.new("Frame")
tmDot.BackgroundColor3 = Scheme.FontColor
tmDot.BorderSizePixel = 0
tmDot.AnchorPoint = Vector2.new(0, 0)
tmDot.Position = UDim2.fromScale(0, 0)
tmDot.Size = UDim2.fromScale(1, 1)
tmDot.SizeConstraint = Enum.SizeConstraint.RelativeYY
tmDot.Parent = tmBg

local tmDotCorner = Instance.new("UICorner")
tmDotCorner.CornerRadius = UDim.new(1, 0)
tmDotCorner.Parent = tmDot

local tmLabel = Instance.new("TextLabel")
tmLabel.BackgroundTransparency = 1
tmLabel.Size = UDim2.new(1, -40, 1, 0)
tmLabel.Position = UDim2.fromOffset(40, 0)
tmLabel.FontFace = Scheme.Font
tmLabel.TextSize = 14
tmLabel.TextColor3 = Scheme.FontColor
tmLabel.TextTransparency = 0.4
tmLabel.TextXAlignment = Enum.TextXAlignment.Left
tmLabel.Text = "自动1500m任务"
tmLabel.Parent = toggleMain

AddConnection(collapseBtn.MouseButton1Click:Connect(function()
	isCollapsed = not isCollapsed
	TweenIconRotation(collapseBtn, isCollapsed and 180 or 0, 0.3)
	
	if sizeTween then sizeTween:Cancel() end
	local targetHeight = isCollapsed and TITLE_HEIGHT or POPUP_SIZE.Y
	sizeTween = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(POPUP_SIZE.X, targetHeight)
	})
	sizeTween:Play()
	
	toggleMain.Visible = not isCollapsed
	divider.Visible = not isCollapsed
end))

local isAutoRunning = false
local DRAG_EVENT = ReplicatedStorage:FindFirstChild("drag")

local function TeleportItem(item, targetPos)
	if not item or not item.Parent then return false end
	
	local targetPart = item
	if item:IsA("Model") then
		targetPart = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")
	end
	
	if not targetPart or not targetPart:IsA("BasePart") then return false end

	local root = targetPart.AssemblyRootPart or targetPart
	
	pcall(function() root.Anchored = false end)

	if DRAG_EVENT then
		pcall(function() DRAG_EVENT:InvokeServer(targetPart, true) end)
	end

	pcall(function()
		if root:GetNetworkOwner() ~= LocalPlayer then
			root:SetNetworkOwner(LocalPlayer)
		end
	end)

	local savedAnchored = root.Anchored
	pcall(function() root.Anchored = true end)

	local rotation = root.CFrame - root.CFrame.Position
	local newCFrame = CFrame.new(targetPos) * rotation
	
	pcall(function()
		if item:IsA("Model") then
			item:PivotTo(newCFrame)
		else
			item.CFrame = newCFrame
		end
	end)

	pcall(function() root.Anchored = savedAnchored end)

	if DRAG_EVENT then
		local look = root.CFrame.LookVector
		pcall(function() DRAG_EVENT:InvokeServer(targetPart, false, 0, look) end)
	end
	return true
end

local function GetScrapsToSell()
	local scraps = {}
	local tagged = CollectionService:GetTagged("SCRAP_ITEM")
	for _, obj in ipairs(tagged) do
		if obj:IsDescendantOf(workspace) then
			table.insert(scraps, obj)
		end
	end
	return scraps
end

task.spawn(function()
	while not isClosed do
		task.wait(1.5)
		if isAutoRunning then
			local recycler = workspace:FindFirstChild("RoadPrefabs") and workspace.RoadPrefabs:FindFirstChild("ScrapRecycler")
			local buyEvent = recycler and recycler:FindFirstChild("RandomShop") and recycler.RandomShop:FindFirstChild("BUY_LEVER") and recycler.RandomShop.BUY_LEVER:FindFirstChild("Handle") and recycler.RandomShop.BUY_LEVER.Handle:FindFirstChild("Activate")
			if buyEvent then
				pcall(function() buyEvent:FireServer() end)
			end
		end
	end
end)

task.spawn(function()
	while not isClosed do
		task.wait(1)
		if isAutoRunning then
			local recycler = workspace:FindFirstChild("RoadPrefabs") and workspace.RoadPrefabs:FindFirstChild("ScrapRecycler")
			local hitbox, sellEvent
			
			if recycler then
				local machine = recycler:FindFirstChild("ScrapMachine", true)
				if machine then
					hitbox = machine:FindFirstChild("SELL_HITBOX")
					local lever = machine:FindFirstChild("SELL_LEVER")
					if lever and lever:FindFirstChild("Handle") then
						sellEvent = lever.Handle:FindFirstChild("Activate")
					end
				end
			end
			
			if not hitbox then
				local ok, res = pcall(function()
					local child3 = recycler:FindFirstChild("Start") or recycler:GetChildren()[3]
					local m = child3:FindFirstChild("ScrapCity") and child3.ScrapCity:FindFirstChild("Model") and child3.ScrapCity.Model:FindFirstChild("ScrapMachine")
					return m
				end)
				if ok and res then
					hitbox = res:FindFirstChild("SELL_HITBOX")
					local lever = res:FindFirstChild("SELL_LEVER")
					if lever and lever:FindFirstChild("Handle") then
						sellEvent = lever.Handle:FindFirstChild("Activate")
					end
				end
			end
			
			if hitbox and sellEvent then
				local scraps = GetScrapsToSell()
				if #scraps >= 12 then
					for _, item in ipairs(scraps) do
						task.spawn(function()
							TeleportItem(item, hitbox.Position)
							task.wait(0.05)
							local part = item:IsA("Model") and (item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")) or item
							if part and part:IsA("BasePart") then
								pcall(function()
									part.AssemblyLinearVelocity = Vector3.zero
									part.AssemblyAngularVelocity = Vector3.zero
									part.Anchored = true
								end)
							end
						end)
					end
					
					task.wait(1)
					
					local waitStart = tick()
					while tick() - waitStart < 8 do
						pcall(function() sellEvent:FireServer() end)
						task.wait(0.5)
						
						local remaining = 0
						for _, item in ipairs(scraps) do
							if item and item.Parent ~= nil then
								remaining = remaining + 1
							end
						end
						
						if remaining == 0 then
							break
						end
					end
					
					for _, item in ipairs(scraps) do
						if item and item.Parent then
							local part = item:IsA("Model") and (item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")) or item
							if part and part:IsA("BasePart") then
								pcall(function() part.Anchored = false end)
							end
						end
					end
				end
			end
		end
	end
end)

AddConnection(toggleMain.MouseButton1Click:Connect(function()
	isAutoRunning = not isAutoRunning
	local targetPos = isAutoRunning and UDim2.fromScale(1, 0) or UDim2.fromScale(0, 0)
	local targetAnchor = isAutoRunning and Vector2.new(1, 0) or Vector2.new(0, 0)
	local bgColor = isAutoRunning and Scheme.AccentColor or Scheme.MainColor
	local strokeColor = isAutoRunning and Scheme.AccentColor or Scheme.OutlineColor
	
	TweenService:Create(tmDot, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = targetPos, AnchorPoint = targetAnchor }):Play()
	TweenService:Create(tmBg, TweenInfo.new(0.2), { BackgroundColor3 = bgColor }):Play()
	TweenService:Create(tmBgStroke, TweenInfo.new(0.2), { Color = strokeColor }):Play()
	TweenService:Create(tmLabel, TweenInfo.new(0.2), { TextTransparency = isAutoRunning and 0 or 0.4 }):Play()
end))

local dialogOverlay = Instance.new("TextButton")
dialogOverlay.Name = "DialogOverlay"
dialogOverlay.BackgroundColor3 = Scheme.DarkColor
dialogOverlay.BackgroundTransparency = 0.5
dialogOverlay.Size = UDim2.fromScale(1, 1)
dialogOverlay.Text = ""
dialogOverlay.AutoButtonColor = false
dialogOverlay.Visible = false
dialogOverlay.ZIndex = 100
dialogOverlay.Parent = screenGui

local dialogFrame = Instance.new("Frame")
dialogFrame.Name = "DialogFrame"
dialogFrame.AnchorPoint = Vector2.new(0.5, 0.5)
dialogFrame.Position = UDim2.fromScale(0.5, 0.5)
dialogFrame.Size = UDim2.fromOffset(260, 130)
dialogFrame.BackgroundColor3 = Scheme.BackgroundColor
dialogFrame.BorderSizePixel = 0
dialogFrame.ZIndex = 101
dialogFrame.Parent = dialogOverlay

local dialogCorner = Instance.new("UICorner")
dialogCorner.CornerRadius = UDim.new(0, CornerRadius)
dialogCorner.Parent = dialogFrame

local dialogOutline = Instance.new("UIStroke")
dialogOutline.Color = Scheme.OutlineColor
dialogOutline.Thickness = 1
dialogOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
dialogOutline.Parent = dialogFrame

local dialogShadow = Instance.new("UIStroke")
dialogShadow.Color = Scheme.DarkColor
dialogShadow.Thickness = 1.5
dialogShadow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
dialogShadow.ZIndex = 0
dialogShadow.Parent = dialogFrame

local dialogTitle = Instance.new("TextLabel")
dialogTitle.BackgroundTransparency = 1
dialogTitle.Size = UDim2.new(1, -24, 0, 24)
dialogTitle.Position = UDim2.fromOffset(12, 12)
dialogTitle.FontFace = Scheme.Font
dialogTitle.TextSize = 16
dialogTitle.TextColor3 = Scheme.FontColor
dialogTitle.TextXAlignment = Enum.TextXAlignment.Left
dialogTitle.Text = "确认销毁"
dialogTitle.ZIndex = 102
dialogTitle.Parent = dialogFrame

local dialogDesc = Instance.new("TextLabel")
dialogDesc.BackgroundTransparency = 1
dialogDesc.Size = UDim2.new(1, -24, 0, 30)
dialogDesc.Position = UDim2.fromOffset(12, 36)
dialogDesc.FontFace = Scheme.Font
dialogDesc.TextSize = 14
dialogDesc.TextColor3 = Scheme.FontColor
dialogDesc.TextTransparency = 0.2
dialogDesc.TextXAlignment = Enum.TextXAlignment.Left
dialogDesc.TextYAlignment = Enum.TextYAlignment.Top
dialogDesc.TextWrapped = true
dialogDesc.Text = "你确定要销毁脚本吗？"
dialogDesc.ZIndex = 102
dialogDesc.Parent = dialogFrame

local dialogBtnCancel = Instance.new("TextButton")
dialogBtnCancel.BackgroundColor3 = Scheme.MainColor
dialogBtnCancel.Size = UDim2.fromOffset(100, 26)
dialogBtnCancel.Position = UDim2.new(1, -12 - 100, 1, -12 - 26)
dialogBtnCancel.Text = "取消"
dialogBtnCancel.FontFace = Scheme.Font
dialogBtnCancel.TextSize = 14
dialogBtnCancel.TextColor3 = Scheme.FontColor
dialogBtnCancel.AutoButtonColor = false
dialogBtnCancel.ZIndex = 102
dialogBtnCancel.Parent = dialogFrame

local cancelCorner = Instance.new("UICorner")
cancelCorner.CornerRadius = UDim.new(0, CornerRadius / 2)
cancelCorner.Parent = dialogBtnCancel
local cancelStroke = Instance.new("UIStroke")
cancelStroke.Color = Scheme.OutlineColor
cancelStroke.Thickness = 1
cancelStroke.Parent = dialogBtnCancel

local dialogBtnConfirm = Instance.new("TextButton")
dialogBtnConfirm.BackgroundColor3 = Scheme.DestructiveColor
dialogBtnConfirm.Size = UDim2.fromOffset(100, 26)
dialogBtnConfirm.Position = UDim2.new(1, -12 - 100 - 8 - 100, 1, -12 - 26)
dialogBtnConfirm.Text = "确认销毁"
dialogBtnConfirm.FontFace = Scheme.Font
dialogBtnConfirm.TextSize = 14
dialogBtnConfirm.TextColor3 = Scheme.FontColor
dialogBtnConfirm.AutoButtonColor = false
dialogBtnConfirm.ZIndex = 102
dialogBtnConfirm.Parent = dialogFrame

local confirmCorner = Instance.new("UICorner")
confirmCorner.CornerRadius = UDim.new(0, CornerRadius / 2)
confirmCorner.Parent = dialogBtnConfirm

AddConnection(dialogBtnCancel.MouseButton1Click:Connect(function() dialogOverlay.Visible = false end))
AddConnection(dialogOverlay.MouseButton1Click:Connect(function() dialogOverlay.Visible = false end))
AddConnection(closeBtn.MouseButton1Click:Connect(function() dialogOverlay.Visible = true end))

local function DestroyAll()
	if isClosed then return end
	isClosed = true
	for _, conn in ipairs(Connections) do
		if typeof(conn) == "RBXScriptConnection" and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(Connections)
	if screenGui then
		screenGui:Destroy()
	end
end

AddConnection(dialogBtnConfirm.MouseButton1Click:Connect(DestroyAll))

local showTween = TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = VISIBLE_POS })
showTween:Play()
]=====]
    local taskChunk, compileError = loadstring(taskSource, "@GaoHub/Legacy1500mTask")
    if not taskChunk then error(compileError) end
    return taskChunk()
end
