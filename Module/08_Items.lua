-- Gao hub 1.15 功能模块：08_Items。
local ItemsGroup = Tabs.Items:AddLeftGroupbox({
        Name = "物品",
        IconName = "package",
        Description = "选择物品类型后点击按钮把物品传送到身边",
    })

    local BringActions = {}

    BringActions["所有物品"] = function()
        local items = {}
        for _, child in ipairs(Workspace:GetChildren()) do
            if (child:GetAttribute('PickupSound') or child:FindFirstChild('chance')) and (not child:FindFirstChild('target') or child.target.Value == nil) then
                table.insert(items, child)
            end
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if sub:IsA('Model') and sub:FindFirstChild('target') then
                        table.insert(items, sub)
                    end
                end
            end
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if string.find(sub.Name, 'Part') and (sub:FindFirstChild('Weld') or sub:FindFirstChild('Metal023_2K')) then
                        table.insert(items, child)
                    end
                end
            end
            if child:IsA('Model') and (child:GetAttribute('PickupSound') or child:FindFirstChild('KnightHelmet')) then
                table.insert(items, child)
            end
            if table.find(VehicleParts, child.Name) then
                table.insert(items, child)
            end
            if table.find(AllItems, child.Name) then
                table.insert(items, child)
            end
            if child:IsA('Model') and child:FindFirstChild('Game') then
                table.insert(items, child)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["稀有物品"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if table.find(RareItems, d.Name) then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["武器"] = function()
        local items = {}
        for _, child in ipairs(Workspace:GetChildren()) do
            if table.find(WeaponsList, child.Name) then
                table.insert(items, child)
            end
        end
        for _, model in ipairs(Workspace.RoadPrefabs:GetChildren()) do
            if model:IsA('Model') then
                for _, d in ipairs(model:GetChildren()) do
                    if string.find(d.Name, 'RopeGun') then
                        table.insert(items, d)
                    end
                end
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["近战武器"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if table.find(MeleeWeapons, d.Name) then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["爆炸物"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if table.find(Explosives, d.Name) then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["食物"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if (d:GetAttribute('PickupSound') or d:FindFirstChild('hunger')) and d:FindFirstChild('hunger') then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["车辆部件"] = function()
        local items = {}
        for _, child in ipairs(Workspace:GetChildren()) do
            if table.find(VehicleParts, child.Name) then
                table.insert(items, child)
            end
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if string.find(sub.Name, 'GasCan') or string.find(sub.Name, 'radiator') or table.find(VehicleParts, sub.Name) then
                        table.insert(items, sub)
                    end
                end
            end
        end
        for _, model in ipairs(Workspace.RoadPrefabs:GetChildren()) do
            if model:IsA('Model') then
                for _, d in ipairs(model:GetChildren()) do
                    if string.find(d.Name, 'Engine') then
                        table.insert(items, d)
                    end
                end
            end
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if string.find(sub.Name, 'GasCan') or string.find(sub.Name, 'OilCan') or string.find(sub.Name, 'WaterCan') or string.find(sub.Name, 'DieselCan') then
                        table.insert(items, sub)
                    end
                end
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["引擎"] = function()
        local items = {}
        for _, child in ipairs(Workspace:GetChildren()) do
            if (child:GetAttribute('PickupSound') or child:FindFirstChild('hp')) and child:FindFirstChild('hp') then
                table.insert(items, child)
            end
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if string.find(sub.Name, 'Engine') then
                        table.insert(items, sub)
                    end
                end
            end
        end
        for _, model in ipairs(Workspace.RoadPrefabs:GetChildren()) do
            if model:IsA('Model') then
                for _, d in ipairs(model:GetChildren()) do
                    if string.find(d.Name, 'Engine') then
                        table.insert(items, d)
                    end
                end
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["散热器"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if (d:GetAttribute('PickupSound') or d:FindFirstChild('water')) and d:FindFirstChild('power') then
                table.insert(items, d)
            end
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if string.find(sub.Name, 'radiator') or string.find(sub.Name, 'Radiator') then
                        table.insert(items, sub)
                    end
                end
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["轮胎"] = function()
        local items = {}
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA('Model') then
                for _, sub in ipairs(child:GetChildren()) do
                    if sub.Name == 'Wheel' then
                        table.insert(items, sub)
                    end
                end
            end
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child.Name == 'Wheel' then
                table.insert(items, child)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["油罐"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if string.find(d.Name, 'GasCan') or string.find(d.Name, 'OilCan') or string.find(d.Name, 'WaterCan') or string.find(d.Name, 'DieselCan') or string.find(d.Name, 'oilcan') then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["发光物品"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if (d:GetAttribute('PickupSound') or d:FindFirstChild('activate2')) and d:FindFirstChild('activate') then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["收音机"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d.Name == 'SpecialRadio' then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["狗牌"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d.Name == 'DogTag' then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["漫画"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if table.find(Comics, d.Name) then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    BringActions["瓶盖"] = function()
        local items = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if table.find(BottleCapParts, d.Name) then
                table.insert(items, d)
            end
        end
        ProcessTeleports(items, GetTargetPos())
    end

    local bringOptions = { "所有物品", "稀有物品", "武器", "近战武器", "爆炸物", "食物", "车辆部件", "引擎", "散热器", "轮胎", "油罐", "发光物品", "收音机", "狗牌", "漫画", "瓶盖" }

    local selectedBringType = "稀有物品"

    ItemsGroup:AddDropdown("BringItems", {
        Values = bringOptions,
        Default = "稀有物品",
        Text = "物品",
        Tooltip = "选择带来的物品",
        Callback = function(Value)
            selectedBringType = Value
        end
    })

    ItemsGroup:AddButton("带来选中物品", function()
        local fn = BringActions[selectedBringType]
        if fn then
            fn()
        end
    end)
end

do
    