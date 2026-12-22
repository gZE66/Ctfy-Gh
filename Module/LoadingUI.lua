-- 加载界面模块：显示当前步骤与白色圆点动画。
local T=game:GetService("TweenService")
local U={}
function U.new()
 local g=Instance.new("ScreenGui"); g.Name="GaoHubLoader"; g.ResetOnSpawn=false; g.IgnoreGuiInset=true; g.DisplayOrder=999999
 local p=game:GetService("CoreGui"); pcall(function() if typeof(gethui)=="function" then p=gethui() end end); g.Parent=p
 local f=Instance.new("Frame"); f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromScale(.5,.5); f.Size=UDim2.fromOffset(350,112); f.BackgroundColor3=Color3.fromRGB(15,15,15); f.BorderSizePixel=0; f.Parent=g
 Instance.new("UICorner",f).CornerRadius=UDim.new(0,5)
 local s=Instance.new("UIStroke",f); s.Color=Color3.fromRGB(48,48,48)
 local title=Instance.new("TextLabel",f); title.BackgroundTransparency=1; title.Position=UDim2.fromOffset(20,15); title.Size=UDim2.new(1,-40,0,25); title.Font=Enum.Font.Code; title.Text="Gao hub"; title.TextColor3=Color3.new(1,1,1); title.TextSize=18; title.TextXAlignment=Enum.TextXAlignment.Left
 local label=Instance.new("TextLabel",f); label.BackgroundTransparency=1; label.Position=UDim2.fromOffset(20,55); label.Size=UDim2.new(1,-100,0,22); label.Font=Enum.Font.Code; label.Text="正在检查本地模块"; label.TextColor3=Color3.fromRGB(210,210,210); label.TextSize=13; label.TextXAlignment=Enum.TextXAlignment.Left; label.TextTruncate=Enum.TextTruncate.AtEnd
 local dots={}
 for i=1,4 do local d=Instance.new("Frame",f); d.Size=UDim2.fromOffset(5,5); d.Position=UDim2.new(1,-72+(i-1)*13,0,64); d.BackgroundColor3=Color3.new(1,1,1); d.BackgroundTransparency=.75; d.BorderSizePixel=0; Instance.new("UICorner",d).CornerRadius=UDim.new(1,0); dots[i]=d end
 local self={Gui=g,Label=label,Alive=true}; function self:Set(v) label.Text=tostring(v) end; function self:Destroy() self.Alive=false; g:Destroy() end
 task.spawn(function() local n=1; while self.Alive and g.Parent do for i,d in ipairs(dots) do T:Create(d,TweenInfo.new(.18),{BackgroundTransparency=i==n and .05 or .78,Size=i==n and UDim2.fromOffset(7,7) or UDim2.fromOffset(5,5)}):Play() end; n=n%4+1; task.wait(.16) end end)
 return self
end
return U
