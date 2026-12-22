-- Window / Config 功能模块。
local Window, Tabs
do
    local ESPLibrary = loadstring(game:HttpGet(HTTP_URLS.ESP))()
    _G.ESPLibrary = ESPLibrary

    Window = Library:CreateWindow({
        Title = "Gao hub",
        Footer = "1.13+ 用户: " .. LocalPlayer.Name,
        Icon = 137852711514468,
        NotifySide = "Right",
        ShowCustomCursor = true,
    })

    Tabs = {
        Info = Window:AddTab({ Name = "信息", Description = "更新日志与玩家信息", Icon = "info" }),
        Main = Window:AddTab({ Name = "主要", Description = "主要功能", Icon = "user" }),
        Items = Window:AddTab({ Name = "物品", Description = "带来物品", Icon = "package" }),
        Vehicle = Window:AddTab({ Name = "车辆", Description = "车辆控制", Icon = "truck" }),
        Other = Window:AddTab({ Name = "其他", Description = "杂项功能", Icon = "message-circle-plus" }),
        Visual = Window:AddTab({ Name = "视觉", Description = "视觉与ESP", Icon = "eye" }),
        Gun = Window:AddTab({ Name = "枪械", Description = "枪械修改", Icon = "crosshair" }),
        Settings = Window:AddTab({ Name = "配置", Description = "界面与保存设置", Icon = "settings" }),
    }
end

do
    local BACKGROUND_URL = "https://raw.giteeusercontent.com/gaozi729/gaojp/raw/master/Gaohub.png"
    local mainFrame = Window.MainFrame
    local screenGui = Library.ScreenGui
    if mainFrame and screenGui then
        local resolved = ResolveRemoteImage(BACKGROUND_URL)
        if resolved then
            local bg = Instance.new("ImageLabel")
            bg.Name = "WindowBackgroundImage"
            bg.BackgroundTransparency = 1
            bg.Image = resolved
            bg.ImageTransparency = 0.65
            bg.ScaleType = Enum.ScaleType.Fit
            bg.Size = UDim2.fromOffset(240, 240)
            bg.AnchorPoint = Vector2.new(0.5, 0.5)
            bg.Position = UDim2.fromScale(0.5, 0.5)
            bg.ZIndex = mainFrame.ZIndex
            bg.Parent = mainFrame
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, Library.CornerRadius)
            corner.Parent = bg
            bg.Visible = true
        else
            Window:SetBackgroundImage(BACKGROUND_URL)
        end
    end
    local avatarUrl = GetPlayerAvatarUrl(LocalPlayer)
    AddFooterImage(Window, avatarUrl, { Name = "FooterPlayerAvatar", LayoutOrder = 2, Size = UDim2.fromOffset(16, 16) })
end

getgenv().Config = {
    Caps = false,
    CapsFarm = false,
    CapsFarmMode = "new",
    CapsFarmFireCount = 10,
    CapsFarmWaitAfterFire = 20,
    CapsFarmIdleTimeout = 6,
    CapsFarmOpenInterval = 0.2,
    CapsFarmSellThreshold = 100,
    CapsFarmSellWait = 3,
    CapsFarmSellTriggerGap = 0.15,
    CapsFarmRequiredLow = 3,
    CapsFarmMaxSellTime = 120,
    CapsFarmLoopWait = 1,
    FindRandomShop = false,
    AutoUseRandomShop = false,
    RandomShopDelay = 0.5,
    Vehicle = false,
    NightVision = false,
    SetDay = false,
    SetNight = false,
    SoundSpammer = false,
    ChatTeleportEnabled = true,
    ShowPlayerShortcuts = true,
    MessageInterval = 1.0,
    ThirdPerson = false,
    ShowModel = false,
    OffsetX = 2,
    OffsetY = 0,
    OffsetZ = 6,
    FlyEnabled = false,
    FlySpeed = 100,
    FlyAllowDrag = false,
    RareItemAlert = false,
    KillAura = false,
    KillAuraCount = 10,
    BackpackDebugSlot = 1,
    BackpackDebugSelectedItem = nil,
    AutoRoad = false,
    PlayerSpeed = 16,
    LockSpeed = false,
    FieldOfView = 70,
    LockFOV = false,
    ESPPlayer = false,
    ESPPlayerColor = Color3.new(1, 1, 1),
    ESPAllNPC = false,
    ESPAllNPCColor = Color3.new(1, 0, 0),
    ESPTracer = false,
    ESPTransparency = 0.5,
    ESPBox3D = true,
    ESPMaxDistance = 500,
    ESPBox2D = false,
    AutoOpenCargo = false,
    AutoOpenCargoSequential = false,
    SupplyType = "FOOD",
    AutoDeleteUselessItems = false,
    ExcludedCategories = { "稀有物品" },
    DeleteInterval = 2,
    ESPRare = false,
    ESPRareColor = Color3.new(1, 0.8, 0),
    ESPGun = false,
    ESPGunColor = Color3.new(1, 0, 0),
    ESPMelee = false,
    ESPMeleeColor = Color3.new(0, 1, 0),
    BackpackSlots = 4,
    TeleportMethod = "network",
    SequentialTeleport = false,
}
local Config = getgenv().Config

local RareItems, RareItems2, VehicleParts, Comics, MeleeWeapons, WeaponsList
local Explosives, BottleCapParts, PileModels, FoodItems, AllItems, AllRare
local CategoryItemMap, allItemsSet

do
    RareItems = {
        'Blue PaintballGun', 'Yellow PaintballGun', 'Green PaintballGun', 'Red PaintballGun',
        'Pink PaintballGun', 'BalloonGun', 'Raygun', 'Confetti Gun', 'Blue Duck', 'Gray Duck',
        'Rubber Duck', 'RubberChicken', 'Tophat Duck', 'Devil Duck', 'Gold Bar',
        'Monster Mash Dance Potion', 'Firework', 'DancePotion', 'Saveable_HealingPotion',
        'Backpack_6', 'Backpack_8', 'FirePotion', 'Shrek', 'Pink_Marker', 'Purple_Marker',
        'Red_Marker', 'Blue_Marker', 'White_Marker', 'Dark_Green_Marker',
        'Golden Egg Launcher', 'Digital Watch', 'UFO', 'Fire Extinguisher', 'Molotov',
        'Energy Drink', 'Propane Tank', 'Incendiary Shotgun', 'Golden Egg', '1B Cake Slice',
        'Golden PaintballGun', 'Confetti Bomb', 'IceCreamGun', 'RGB PaintballGun',
        'Pumpkin Rocket Launcher', 'Scythe', 'Ghost Friend', 'Spider Gun',
        'Double Barrel Shotgun', 'Jackolantern', 'Spooky Revolver', 'Candy Apple',
        'Golden RailGun', 'Acid Thrower', 'Space Rifle', 'Junk Gun',
        'Turkey Leg', 'Glutton Ray', 'Turkey Launcher', 'SR-3M', 'Money Gun',
        'Banana Peel Gun', 'RedEnvelopeHolder', 'Red Lantern', 'Snake Staff',
        'Sky Lantern', 'Firework Launcher', 'Firecracker', 'Fortune Cookie', 'Cap Gun',
        'Wrench', '8 Ball', 'Cosmic Attack', 'Laser Crossbow',
        'Xenoblaster', 'Cryo Ray', 'Hologram Projector', 'Item Radar', 'Delta Rifle',
        'Velocity Carbine', 'Spyglass', 'Scanner', 'Delta Blaster',
        'Scepter', 'Backpack_10', 'Vacuum Gun', 'Icicle Gun',
        'Sceptre of Lightning', 'GoldRPG', 'Nuke Launcher'
    }
    RareItems2 = {
        'DogTag', 'Black_Marker', 'Truck Tyre Bazooka', 'Torch', 'Golden Bracelet',
        'Swarm Grenade', 'Gummy Gun', 'Kopesh', 'Scepter', 'Eyes of Ra',
        'Egyptian Musket', 'Night Vision Glasses', 'Crossbow', 'CouchPin',
        'Healing Gun', 'Zombie Grenade'
    }
    VehicleParts = {
        'Wheel', 'Engine', 'Car Jack', 'hood', 'FL', 'grill', 'Radiator', 'rightlight',
        'leftlight', 'back', 'FR', 'frontbumper', 'FR2', 'RR', 'RL', 'FL2', 'hood2',
        'enginehood', 'back2', 'rearbumper', 'RR2', 'radiator', 'FL3', 'RR3'
    }
    Comics = { 'Comic1', 'Comic2', 'Comic3', 'Comic4', 'Comic5', 'Comic6' }
    MeleeWeapons = { 'Pike', 'axe', 'Shield', 'Katana', 'VampireDagger' }
    WeaponsList = {
        'Pistol', 'AK47', 'RPG', 'Mac10', 'MiniGun', 'AMMO_CRATE', 'PumpShotgun',
        'GOLDAK47', 'GoldMiniGun', 'DEAGLE', 'PlatAK47', 'RocketLauncher',
        'RopeGun', 'Time Splicer', 'Deagle', 'Minigun Crimson Attack'
    }
    Explosives = { 'C4', 'dynamite', 'bomb', 'Swarm Grenade', 'Molotov' }
    BottleCapParts = { '5Pile', 'BottleCap', '10pile', '15Pile', '20pile', '5stack', '5pile', '50pile', '100pile', '250pile', '500pile' }
    PileModels = { '5Pile', '10pile', '15Pile', '20Pile', '5stack', '5pile', '50pile', '100pile', '250pile', '500pile' }
    FoodItems = { 'Apple', 'banana', 'Bread', 'Peper', 'Onion', 'Pizza', 'Donut', 'Burger', 't', 'Bar' }

    AllItems = {
        'Board', 'Texture', 'HeliPad', 'Union', 'RR2', 'Trailer', 'Model', 'Sedan', 'Van',
        'Kei', 'F1', 'Camper Van', 'Nightshade', 'Truck', 'ATV', 'SUV', 'URUS', 'R1702',
        'Apex Racer', 'Sport Coupe', 'Royal Rover', 'Phantom', 'Stinger', 'Wagon', 'Heli',
        'Classic Bus', 'Wheel', 'Engine', 'Car Jack', 'hood', 'FL', 'grill', 'Radiator',
        'rightlight', 'leftlight', 'back', 'FR', 'frontbumper', 'FR2', 'RR', 'RL', 'FL2',
        'hood2', 'enginehood', 'back2', 'rearbumper', 'GasCan', 'OilCan', 'WaterCan',
        'DieselCan', 'oilcan', 'Pistol', 'AK47', 'RPG', 'Mac10', 'Pike', 'AMMO_CRATE',
        'C4', 'Shield', 'axe', 'Katana', 'dynamite', 'PumpShotgun', 'Barrel', 'IronBeam',
        'Pan', 'Crisps', 'Metalsheet', 'Cog', 'Lever', 'Pin', 'Gear', 'Heater',
        'Bowlball', 'Glassbottle', 'Weight', 'Wheelbarrow', 'woodplanmks', 'toilet',
        'vaza', 'vaz', 'Box', 'sponge', 'Spray', 'Iron', 'SkateBoard', 'Keyboard',
        'Wing', 'Paper Big', 'Food', 'Pot2', 'Beam', 'wood', 'Ball', 'Muhoboika',
        'Siren2', 'Pot', 'Brick', 'IronBoard', 'spraypaint', 'Cone', 'Siren',
        'RadioactiveBarrel', 'sda', 'Blade', 'Paper', 'stairs', 'Phone', 'Fan',
        'Rocket', 'radiator', 'mutant', 'Skateboard', 'Black_Marker', 'Grate',
        'LooseChair', 'Apple', 'banana', 'Bread', 'Peper', 'Onion', 'Pizza', 'Donut',
        'Burger', 't', 'Bar', 'BottleCap', '10pile', '5pile', '15pile', '15Pile',
        '20pile', '5Pile', '5stack', 'Backpack_6', 'Backpack_8', 'Rubber Duck',
        'Green PaintballGun', 'Yellow PaintballGun', 'Blue PaintballGun',
        'Saveable_HealingPotion', 'Gray Duck', 'Blue Duck', 'RubberChicken', 'Firework',
        'DancePotion', 'Red PaintballGun', 'Tophat Duck', 'Monster Mash Dance Potion',
        'Devil Duck', 'FirePotion', 'Shrek', 'BalloonGun', 'Raygun', 'Pink_Marker',
        'Purple_Marker', 'Red_Marker', 'Blue_Marker', 'White_Marker',
        'Dark_Green_Marker', 'Gold Bar', 'RopeGun', 'Comic1', 'Comic2', 'Comic3',
        'Comic4', 'Comic5', 'Comic6',
        'Wheel', 'Engine', 'Car Jack', 'hood', 'FL', 'grill', 'Radiator', 'rightlight',
        'leftlight', 'back', 'FR', 'frontbumper', 'FR2', 'RR', 'RL', 'FL2', 'hood2',
        'enginehood', 'back2', 'rearbumper',
        'Pistol', 'AK47', 'RPG', 'Mac10', 'MiniGun', 'Pike', 'AMMO_CRATE', 'C4',
        'Shield', 'axe', 'Katana', 'dynamite', 'PumpShotgun', 'VampireDagger',
        'GOLDAK47', 'GoldMiniGun', 'DEAGLE', 'PlatAK47', 'bomb', 'RocketLauncher',
        'RopeGun', 'Barrel', 'IronBeam', 'Pan', 'Crisps', 'door', 'Perthyz',
        'Metalsheet', 'Radio', 'Cog', 'Lever', 'Pin', 'Gear', 'Heater', 'Bowlball',
        'Glassbottle', 'Weight', 'Wheelbarrow', 'woodplanmks', 'toilet', 'vaza', 'vaz',
        'Box', 'sponge', 'Detangler', 'Garlic', 'squeegee', 'Flashlight', 'Ramka',
        'Spray', 'Iron', 'SkateBoard', 'Keyboard', 'Wing', 'Paper Big', 'Food', 'Pot2',
        'RareItemSpawner', 'Beam', 'wood', 'Ball', 'Muhoboika', 'Siren2', 'Pot', 'Brick',
        'IronBoard', 'spraypaint', 'Cone', 'Siren', 'RadioactiveBarrel', 'oilcan', 'sda',
        'Blade', 'Paper', 'stairs', 'Phone', 'Fan', 'Rocket', 'radiator', 'mutant',
        'Skateboard', 'GoldRPG', 'Nuke Launcher'
    }

    local ExtraItemsToDelete = {
        'Basketball', 'LeatherChestplate', 'ChainmailChestplate', 'LeatherHelmet', 'ChainmailHelmet',
        'Silenced Pistol', 'GoldIngot', 'Riot Shield', 'LIGHT_AMMO_CRATE', 'MEDIUM_AMMO_CRATE',
        'Ladder', 'Spring', 'Wallet1', 'Speed Syringe', 'SmallOilCan', 'Bloxiade', 'vase',
        'Metal Plate', 'Nailgun', 'WoodenHorseArmour', 'paintbrush', 'DogCollar', 'CricketBat',
        'Superlight', 'ClownHorn', 'vase_a', 'Wallet2', 'Landmine', 'BarbedFence', 'Flyswatter',
        'Turkey', 'DarkChocolateBar', 'Hose Drainer', 'Fake Pistol', 'Apple Pie', 'woodplanks',
        'Counterfeit Spatula', 'Carton of Milk', 'LicensePlate2', 'SpecialRadio', 'MetalPipe',
        'CampfireKit', 'Gingerbread Man', 'ARROW_QUIVER', 'Swarm Grenade', 'Soccer Ball',
        'CarBarbedWire', 'Sticky Bomb', 'LicensePlate3', 'Raw Sausage', 'LicensePlate4',
        'Dice', 'Pepper', 'SnakeCharmersFlute', 'PoliceSiren', 'Water Gun', 'Wallet4',
        'Six Shooter Revolver',
    }
    for _, item in ipairs(ExtraItemsToDelete) do
        if not table.find(AllItems, item) then
            table.insert(AllItems, item)
        end
    end

    AllRare = {}
    for _, v in ipairs(RareItems) do
        table.insert(AllRare, v)
    end
    for _, v in ipairs(RareItems2) do
        table.insert(AllRare, v)
    end

    CategoryItemMap = {
        ["稀有物品"] = AllRare,
        ["武器"] = WeaponsList,
        ["食物"] = FoodItems,
        ["爆炸物"] = Explosives,
        ["近战武器"] = MeleeWeapons,
    }

    allItemsSet = {}
    for _, v in ipairs(AllItems) do
        allItemsSet[v] = true
    end
end

local PlayToggleSound, Notify, SuppressedNotify, moveBuilding
local startCapsCollection, showBackpackWarning
