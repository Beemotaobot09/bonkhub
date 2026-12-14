-- Bonk Hub v5
-- Owner: m53_
-- Game: Blox Fruits
-- Dán Asset ID ảnh nền vào đây (số sau /asset/ khi upload decal lên Roblox)
local BG_ASSET_ID = "0"  -- ví dụ: "1234567890"

if getgenv().BonkHub_Loaded then
    pcall(function() if getgenv().BonkWindow then getgenv().BonkWindow:Destroy() end end)
end
getgenv().BonkHub_Loaded = true

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")
local CommE = Remotes:FindFirstChild("CommE")
local RFJobs = Remotes:FindFirstChild("RFJobsRemoteFunction")

local State = {
    AutoFarmLevel=false, AutoFarmChest=false, AutoBoss=false, AutoMaterial=false,
    AutoBone=false, AutoElite=false,
    AutoQuest=false, QuestLevel="1",
    AutoCakePrince=false, AutoDoughKing=false, AutoSummonCP=false,
    AutoFactoryRaid=false, AutoPirateRaid=false,
    FastAttack=false, AutoHaki=false, AutoTrain=false, AttackDelay=0.12,
    AutoRaceV3=false, AutoRaceV4=false, AutoRaceV4Hop=false,
    AutoKitsune=false, AutoMirage=false, AutoPrehistoric=false, AutoFrozen=false,
    AutoSeaBeast=false, AutoTerrorShark=false, AutoLeviathan=false,
    AutoFruitSniper=false, AutoStoreFruit=false,
    SelectedFruit="Rocket", SelectedStoreFruit="Rocket",
    AutoFish=false, AutoSellFish=false, AutoHop=false, HopDelay=30,
    ESP=false, AutoSpawn=false, AutoAFK=true, AntiAdminHop=false,
    AutoBuyHaki=false, AutoBuyEnergy=false, AutoBuyFragments=false,
    AutoSwordBuy=false, AutoBoat=false,
    SelectedBoss="Bandit", SelectedMaterial="Bandit",
    SelectedStat="Melee", StatAmount=1,
    Sea1Pick="Starter Island", Sea2Pick="Kingdom of Rose", Sea3Pick="Port Town",
    BackgroundOn=false,
}
getgenv().BonkState = State

-- ===== core helpers =====
local function getChar()
    local c = LP.Character
    if c and c:FindFirstChild("HumanoidRootPart") and c:FindFirstChildOfClass("Humanoid") then return c end
end
local function getHRP() local c = getChar(); return c and c.HumanoidRootPart end
local function tp(cf) local h = getHRP(); if h then h.CFrame = cf end end

local function getEnemies()
    local t = {}
    local f = Workspace:FindFirstChild("Enemies")
    if f then
        for _, e in ipairs(f:GetChildren()) do
            local hum = e:FindFirstChildOfClass("Humanoid")
            local hrp = e:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then table.insert(t, e) end
        end
    end
    return t
end
local function nearestEnemy()
    local hrp = getHRP(); if not hrp then return end
    local best, bd = nil, math.huge
    for _, e in ipairs(getEnemies()) do
        local d = (e.HumanoidRootPart.Position - hrp.Position).Magnitude
        if d < bd then bd, best = d, e end
    end
    return best
end
local function findByName(name)
    local f = Workspace:FindFirstChild("Enemies"); if not f then return end
    for _, e in ipairs(f:GetChildren()) do
        if e.Name:lower():find(name:lower(), 1, true) then
            local hum = e:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then return e end
        end
    end
end
local function attack(target)
    if not target then return end
    local c = getChar(); if not c then return end
    local ehrp = target:FindFirstChild("HumanoidRootPart"); if not ehrp then return end
    c.HumanoidRootPart.CFrame = ehrp.CFrame * CFrame.new(0, 3, 4)
    local tool = c:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
    pcall(function() VirtualUser:ClickButton1(Vector2.new()) end)
end

-- ===== loops (giữ nguyên từ v4) =====
task.spawn(function() while task.wait(State.AttackDelay) do
    if State.AutoFarmLevel then attack(nearestEnemy()) end
end end)
task.spawn(function() while task.wait(0.35) do
    if State.AutoBoss then attack(findByName(State.SelectedBoss)) end
    if State.AutoMaterial then attack(findByName(State.SelectedMaterial)) end
    if State.AutoCakePrince then attack(findByName("Cake Prince")) end
    if State.AutoDoughKing then attack(findByName("Dough King")) end
    if State.AutoBone then attack(findByName("Reborn Skeleton") or findByName("Living Zombie") or findByName("Demonic Soul")) end
    if State.AutoElite then attack(findByName("Diablo") or findByName("Deandre") or findByName("Urban")) end
end end)
task.spawn(function() while task.wait(0.5) do
    if State.AutoFarmChest then
        local list, hrp = {}, getHRP()
        if hrp then
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA("BasePart") and d.Name:lower():find("chest") then table.insert(list, d) end
            end
            if #list > 0 then
                local pos = hrp.Position
                table.sort(list, function(a,b) return (a.Position-pos).Magnitude < (b.Position-pos).Magnitude end)
                hrp.CFrame = list[1].CFrame
            end
        end
    end
end end)
task.spawn(function() while task.wait(1) do
    if State.AutoQuest then pcall(function() CommF:InvokeServer("StartQuest","Level",State.QuestLevel) end) end
end end)
task.spawn(function() while task.wait(0.15) do
    if State.FastAttack or State.AutoTrain then
        local c = getChar()
        if c then local t = c:FindFirstChildOfClass("Tool"); if t then pcall(function() t:Activate() end) end end
    end
end end)
task.spawn(function() while task.wait(2) do
    if State.AutoHaki then pcall(function() CommF:InvokeServer("Buso"); CommF:InvokeServer("Ken") end) end
end end)
task.spawn(function() while task.wait(5) do
    if State.AutoSpawn then pcall(function() CommF:InvokeServer("SetSpawnPoint") end) end
end end)

task.spawn(function() while task.wait(2) do
    if State.AutoRaceV3 then pcall(function() CommF:InvokeServer("ActivateRaceAbility") end) end
    if State.AutoRaceV4 then
        pcall(function()
            CommF:InvokeServer("RaceV4Progress","Check")
            CommF:InvokeServer("RaceV4Progress","StartTrial")
        end)
        local temple = Workspace:FindFirstChild("RaceTemple") or Workspace:FindFirstChild("Temple")
        if temple and temple:FindFirstChild("HumanoidRootPart") then tp(temple.HumanoidRootPart.CFrame) end
    end
end end)

task.spawn(function() while task.wait(3) do
    if State.AutoSummonCP then pcall(function() CommF:InvokeServer("CakePrinceSpawner", true) end) end
    if State.AutoFactoryRaid then
        local c = getChar(); if c then for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("microchip") then t:Activate() end
        end end
    end
    if State.AutoPirateRaid then
        local c = getChar(); if c then for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("castle") then t:Activate() end
        end end
    end
end end)

local function islandPart(name)
    local locs = Workspace:FindFirstChild("_WorldOrigin")
    if locs then locs = locs:FindFirstChild("Locations") end
    if locs then return locs:FindFirstChild(name) end
end
task.spawn(function() while task.wait(3) do
    if State.AutoKitsune then
        local k = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("KitsuneIsland")
        if k and k:FindFirstChild("HumanoidRootPart") then tp(k.HumanoidRootPart.CFrame) end
    end
    if State.AutoMirage then local m = islandPart("Mirage Island"); if m then tp(m.CFrame + Vector3.new(0,30,0)) end end
    if State.AutoPrehistoric then local p = islandPart("Prehistoric Island"); if p then tp(p.CFrame + Vector3.new(0,30,0)) end end
    if State.AutoFrozen then local f = islandPart("Frozen Dimension"); if f then tp(f.CFrame + Vector3.new(0,30,0)) end end
end end)

task.spawn(function() while task.wait(1) do
    if State.AutoSeaBeast then
        for _, n in ipairs({"Sea Beast","Terror Shark"}) do
            local s = findByName(n); if s then attack(s) end
        end
    end
    if State.AutoTerrorShark then attack(findByName("Terror Shark")) end
    if State.AutoLeviathan then attack(findByName("Leviathan")) end
end end)

task.spawn(function() while task.wait(2) do
    if State.AutoFruitSniper then
        pcall(function()
            local stock = CommF:InvokeServer("GetFruits")
            if type(stock) == "table" then
                for _, f in ipairs(stock) do
                    if f.Name == State.SelectedFruit then
                        pcall(function() if CommE then CommE:FireServer("PurchaseRawFruit", f.Name) end end)
                    end
                end
            end
        end)
    end
    if State.AutoStoreFruit then
        pcall(function()
            local inv = CommF:InvokeServer("GetInventory")
            if type(inv) == "table" and inv.Fruits then
                for _, f in ipairs(inv.Fruits) do
                    if f.Name == State.SelectedStoreFruit then
                        pcall(function() CommF:InvokeServer("StoreFruit", f.Name) end)
                    end
                end
            end
        end)
    end
end end)

task.spawn(function() while task.wait(5) do
    if State.AutoSwordBuy then
        pcall(function()
            CommF:InvokeServer("LegendarySwordDealer","1")
            CommF:InvokeServer("LegendarySwordDealer","2")
            CommF:InvokeServer("LegendarySwordDealer","3")
            CommF:InvokeServer("MysteriousMan","2")
        end)
    end
end end)

task.spawn(function() while task.wait(3) do
    if State.AutoBuyHaki then pcall(function() CommF:InvokeServer("BuyHaki","Geppo") end) end
    if State.AutoBuyEnergy then pcall(function() CommF:InvokeServer("BuyHaki","Buso") end) end
    if State.AutoBuyFragments then pcall(function() CommF:InvokeServer("BlackbeardReward","Refund","1") end) end
end end)

task.spawn(function() while task.wait(5) do
    if State.AutoBoat then
        pcall(function()
            local c = getChar()
            if c then local t = c:FindFirstChild("BoatSpawner"); if t then t:Activate() end end
        end)
    end
end end)

task.spawn(function() while task.wait(1) do
    if State.AutoFish then
        local c = getChar()
        if c then for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("rod") then t:Activate() end
        end end
    end
    if State.AutoSellFish and RFJobs then
        pcall(function() RFJobs:InvokeServer("FishingNPC","SellFish") end)
    end
end end)

local function hopServer()
    pcall(function()
        local raw = game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100")
        local data = HttpService:JSONDecode(raw)
        if data and data.data then
            for _, s in ipairs(data.data) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP); return
                end
            end
        end
    end)
end
task.spawn(function() while task.wait(1) do
    if State.AutoHop then task.wait(State.HopDelay*60); hopServer() end
end end)
task.spawn(function() while task.wait(2) do
    if State.AntiAdminHop then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p:GetRankInGroup(0) ~= 0 then hopServer(); break end
        end
        local folder = Workspace:FindFirstChild("Enemies")
        if folder then for _, e in ipairs(folder:GetChildren()) do
            if e.Name:lower():find("admin",1,true) then hopServer(); break end
        end end
    end
end end)

local espFolder = Instance.new("Folder"); espFolder.Name = "BonkESP"; espFolder.Parent = Workspace
local espTasks = {}
local function clearESP()
    for _, t in ipairs(espTasks) do pcall(function() task.cancel(t) end) end
    espTasks = {}
    for _, c in ipairs(espFolder:GetChildren()) do c:Destroy() end
end
local function addESP(model)
    local hrp = model:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local bb = Instance.new("BillboardGui")
    bb.Adornee = hrp; bb.Size = UDim2.new(4,0,2,0); bb.AlwaysOnTop = true; bb.Parent = espFolder
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1,0,1,0); text.BackgroundTransparency = 1
    text.TextColor3 = Color3.fromRGB(255,60,60); text.Font = Enum.Font.GothamBold
    text.TextSize = 14; text.Parent = bb
    local t = task.spawn(function()
        while State.ESP and model.Parent do
            local hum = model:FindFirstChildOfClass("Humanoid")
            text.Text = (hum and hum.Health > 0) and string.format("%s\n%d HP", model.Name, math.floor(hum.Health)) or ""
            task.wait(0.2)
        end
        bb:Destroy()
    end)
    table.insert(espTasks, t)
end
task.spawn(function() while task.wait(1) do
    if State.ESP then
        for _, e in ipairs(getEnemies()) do
            if not espFolder:FindFirstChild(e.Name..tostring(e:GetDebugId())) then addESP(e) end
        end
    else
        if #espFolder:GetChildren() > 0 then clearESP() end
    end
end end)

-- ===== UI =====
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

local Window = Fluent:CreateWindow({
    Title = "Bonk Hub",
    Subtitle = "Owner: m53_   |   Blox Fruits   v5",
    TabWidth = 160,
    Size = UDim2.fromOffset(640, 520),
    Acrylic = true,
    Theme = "Darker",
    MinimizeKey = Enum.KeyCode.RightShift,
})
getgenv().BonkWindow = Window

-- ===== background image =====
local bgLabel = nil
local function applyBackground()
    if not State.BackgroundOn or BG_ASSET_ID == "0" then return end
    pcall(function()
        local gui = CoreGui:FindFirstChild("Fluent") or LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("Fluent")
        if not gui then
            for _, g in ipairs(CoreGui:GetChildren()) do
                if g:IsA("ScreenGui") and g.Name:lower():find("fluent") then gui = g break end
            end
            if not gui then
                for _, g in ipairs(LP.PlayerGui:GetChildren()) do
                    if g:IsA("ScreenGui") and g.Name:lower():find("fluent") then gui = g break end
                end
            end
        end
        if not gui then return end
        local main = gui:FindFirstChild("MainFrame") or gui:FindFirstChild("Main") or gui
        if bgLabel and bgLabel.Parent then bgLabel:Destroy() end
        bgLabel = Instance.new("ImageLabel")
        bgLabel.Name = "BonkBg"
        bgLabel.Image = "rbxassetid://" .. BG_ASSET_ID
        bgLabel.Size = UDim2.new(1, 0, 1, 0)
        bgLabel.Position = UDim2.new(0, 0, 0, 0)
        bgLabel.BackgroundTransparency = 1
        bgLabel.ZIndex = 0
        bgLabel.ScaleType = Enum.ScaleType.Crop
        bgLabel.Parent = main
        main.BackgroundTransparency = 1
    end)
end

-- ===== tabs =====
local Tabs = {
    Farm=Window:AddTab({Title="Farming",Icon="leaf"}),
    Quest=Window:AddTab({Title="Quests",Icon="book"}),
    Combat=Window:AddTab({Title="Combat",Icon="sword"}),
    Events=Window:AddTab({Title="Events",Icon="zap"}),
    Sea=Window:AddTab({Title="Sea Events",Icon="waves"}),
    Raids=Window:AddTab({Title="Raids",Icon="shield"}),
    Race=Window:AddTab({Title="Race V4",Icon="star"}),
    Fruit=Window:AddTab({Title="Fruit",Icon="apple"}),
    Fish=Window:AddTab({Title="Fishing",Icon="anchor"}),
    Teleport=Window:AddTab({Title="Teleport",Icon="map"}),
    Stats=Window:AddTab({Title="Stats",Icon="bar-chart"}),
    Misc=Window:AddTab({Title="Misc",Icon="package"}),
    Settings=Window:AddTab({Title="Settings",Icon="settings"}),
}

-- helper: bọc pcall để UI không chết giữa chừng
local function safe(fn)
    local ok, err = pcall(fn)
    if not ok then warn("[Bonk Hub UI] " .. tostring(err)) end
end

-- FARM (gộp 1 groupbox trái + 1 phải)
safe(function()
    local g = Tabs.Farm:AddLeftGroupbox("Auto Farm")
    g:AddToggle("AutoFarmLevel",{Title="Auto Farm Level",Default=false,Callback=function(v) State.AutoFarmLevel=v end})
    g:AddToggle("AutoFarmChest",{Title="Auto Collect Chest",Default=false,Callback=function(v) State.AutoFarmChest=v end})
    g:AddToggle("AutoBoss",{Title="Auto Farm Boss",Default=false,Callback=function(v) State.AutoBoss=v end})
    g:AddDropdown("BossPick",{Title="Boss",Values={"Bandit","Don Swan","Cake Queen","Fajita","Kitsune","Leviathan"},Default=1,Multi=false,Callback=function(v) State.SelectedBoss=v end})
end)
safe(function()
    local g = Tabs.Farm:AddRightGroupbox("Material")
    g:AddToggle("AutoMaterial",{Title="Auto Farm Material",Default=false,Callback=function(v) State.AutoMaterial=v end})
    g:AddDropdown("MatPick",{Title="Material",Values={"Bandit","Pirate","Soldier","Desert Bandit","Snow Bandit","Sky Bandit"},Default=1,Multi=false,Callback=function(v) State.SelectedMaterial=v end})
    g:AddToggle("AutoBone",{Title="Auto Farm Bone",Default=false,Callback=function(v) State.AutoBone=v end})
    g:AddToggle("AutoElite",{Title="Auto Elite Hunter",Default=false,Callback=function(v) State.AutoElite=v end})
end)

-- QUEST
safe(function()
    local g = Tabs.Quest:AddLeftGroupbox("Quest")
    g:AddToggle("AutoQuest",{Title="Auto Accept Quest",Default=false,Callback=function(v) State.AutoQuest=v end})
    g:AddDropdown("QuestLevel",{Title="Level",Values={"1","15","30","60","90","120","150","200","300","600","900","1200"},Default=1,Multi=false,Callback=function(v) State.QuestLevel=v end})
    g:AddButton({Title="Force Accept Now",Callback=function() pcall(function() CommF:InvokeServer("StartQuest","Level",State.QuestLevel) end) end})
end)

-- COMBAT
safe(function()
    local g = Tabs.Combat:AddLeftGroupbox("Combat")
    g:AddToggle("FastAttack",{Title="Fast Attack",Default=false,Callback=function(v) State.FastAttack=v end})
    g:AddToggle("AutoHaki",{Title="Auto Haki",Default=false,Callback=function(v) State.AutoHaki=v end})
    g:AddToggle("AutoTrain",{Title="Auto Train",Default=false,Callback=function(v) State.AutoTrain=v end})
    g:AddSlider("AttackDelay",{Title="Attack Delay",Min=0.05,Max=0.5,Default=0.12,Rounding=2,Callback=function(v) State.AttackDelay=v end})
end)

-- EVENTS
safe(function()
    local g = Tabs.Events:AddLeftGroupbox("World Events")
    g:AddToggle("AutoKitsune",{Title="Auto Kitsune Island",Default=false,Callback=function(v) State.AutoKitsune=v end})
    g:AddToggle("AutoMirage",{Title="Auto Mirage Island",Default=false,Callback=function(v) State.AutoMirage=v end})
    g:AddToggle("AutoPrehistoric",{Title="Auto Prehistoric Island",Default=false,Callback=function(v) State.AutoPrehistoric=v end})
    g:AddToggle("AutoFrozen",{Title="Auto Frozen Dimension",Default=false,Callback=function(v) State.AutoFrozen=v end})
end)
safe(function()
    local g = Tabs.Events:AddRightGroupbox("Boss Events")
    g:AddToggle("AutoCakePrince",{Title="Auto Farm Cake Prince",Default=false,Callback=function(v) State.AutoCakePrince=v end})
    g:AddToggle("AutoSummonCP",{Title="Auto Summon Cake Prince",Default=false,Callback=function(v) State.AutoSummonCP=v end})
    g:AddToggle("AutoDoughKing",{Title="Auto Farm Dough King",Default=false,Callback=function(v) State.AutoDoughKing=v end})
end)

-- SEA EVENTS
safe(function()
    local g = Tabs.Sea:AddLeftGroupbox("Sea")
    g:AddToggle("AutoSeaBeast",{Title="Auto Sea Beast + Terror Shark",Default=false,Callback=function(v) State.AutoSeaBeast=v end})
    g:AddToggle("AutoTerrorShark",{Title="Auto Terror Shark",Default=false,Callback=function(v) State.AutoTerrorShark=v end})
    g:AddToggle("AutoLeviathan",{Title="Auto Leviathan",Default=false,Callback=function(v) State.AutoLeviathan=v end})
end)

-- RAIDS
safe(function()
    local g = Tabs.Raids:AddLeftGroupbox("Raids")
    g:AddToggle("AutoFactoryRaid",{Title="Auto Factory Raid",Default=false,Callback=function(v) State.AutoFactoryRaid=v end})
    g:AddToggle("AutoPirateRaid",{Title="Auto Pirate Raid",Default=false,Callback=function(v) State.AutoPirateRaid=v end})
    g:AddButton({Title="Force Start Raid",Callback=function() pcall(function() CommF:InvokeServer("RaidsNpc","Start") end) end})
end)

-- RACE
safe(function()
    local g = Tabs.Race:AddLeftGroupbox("Race")
    g:AddToggle("AutoRaceV3",{Title="Auto Race V3",Default=false,Callback=function(v) State.AutoRaceV3=v end})
    g:AddToggle("AutoRaceV4",{Title="Auto Race V4",Default=false,Callback=function(v) State.AutoRaceV4=v end})
    g:AddToggle("AutoRaceV4Hop",{Title="Auto Race V4 + Hop",Default=false,Callback=function(v) State.AutoRaceV4Hop=v end})
    g:AddButton({Title="Force Race V4 Trial",Callback=function() pcall(function() CommF:InvokeServer("RaceV4Progress","StartTrial") end) end})
end)

-- FRUIT
local ALL_FRUITS = {"Rocket","Spin","Chop","Spring","Bomb","Smoke","Flame","Ice","Sand","Dark","Diamond","Light","Rubber","Barrier","Magma","Door","Quake","Buddha","Love","Spider","Sound","Phoenix","Portal","Rumble","Pain","Blizzard","Gravity","Mammoth","T-Rex","Kitsune","Leopard","Dragon","Venom","Control","Shadow","Dough"}
safe(function()
    local g = Tabs.Fruit:AddLeftGroupbox("Fruit Sniper")
    g:AddToggle("AutoFruitSniper",{Title="Auto Fruit Sniper",Default=false,Callback=function(v) State.AutoFruitSniper=v end})
    g:AddDropdown("FruitPick",{Title="Target Fruit",Values=ALL_FRUITS,Default=1,Multi=false,Callback=function(v) State.SelectedFruit=v end})
end)
safe(function()
    local g = Tabs.Fruit:AddRightGroupbox("Inventory")
    g:AddToggle("AutoStoreFruit",{Title="Auto Store Fruit",Default=false,Callback=function(v) State.AutoStoreFruit=v end})
    g:AddDropdown("StorePick",{Title="Fruit to Store",Values=ALL_FRUITS,Default=1,Multi=false,Callback=function(v) State.SelectedStoreFruit=v end})
end)

-- FISHING
safe(function()
    local g = Tabs.Fish:AddLeftGroupbox("Fishing")
    g:AddToggle("AutoFish",{Title="Auto Fish",Default=false,Callback=function(v) State.AutoFish=v end})
    g:AddToggle("AutoSellFish",{Title="Auto Sell Fish",Default=false,Callback=function(v) State.AutoSellFish=v end})
end)

-- TELEPORT SEA 1/2/3
local Sea1 = {
    ["Starter Island"]=CFrame.new(1059,19,-1421),["Marine Fortress"]=CFrame.new(-5039,21,-5156),
    ["Middle Town"]=CFrame.new(-648,140,-1670),["Jungle"]=CFrame.new(-1444,47,-2023),
    ["Pirate Village"]=CFrame.new(-1178,87,-3130),["Desert"]=CFrame.new(-221,152,-3480),
    ["Frozen Village"]=CFrame.new(1147,6,-2965),["Marine Ford"]=CFrame.new(-4824,195,-695),
    ["Skylands"]=CFrame.new(-3881,185,-3522),["Prison"]=CFrame.new(4856,5,728),
    ["Colosseum"]=CFrame.new(-1547,7,-3007),["Magma Village"]=CFrame.new(-5254,44,-1053),
    ["Underwater City"]=CFrame.new(6113,12,-1816),["Fountain City"]=CFrame.new(5429,37,-4660),
}
local Sea2 = {
    ["Kingdom of Rose"]=CFrame.new(-427,139,-1904),["Green Zone"]=CFrame.new(-78,79,-2513),
    ["Cafe"]=CFrame.new(-400,138,-1905),["Graveyard"]=CFrame.new(-3056,168,-2775),
    ["Snow Mountain"]=CFrame.new(383,24,-2975),["Hot and Cold"]=CFrame.new(-192,30,-3450),
    ["Cursed Ship"]=CFrame.new(-6120,30,1800),["Ice Castle"]=CFrame.new(736,24,-2980),
    ["Forgotten Island"]=CFrame.new(1059,26,-3450),["Factory"]=CFrame.new(430,30,-2590),
    ["Remote Island"]=CFrame.new(-2400,20,-3850),["Mansion"]=CFrame.new(-2751,216,-4638),
}
local Sea3 = {
    ["Port Town"]=CFrame.new(-275,20,3700),["Hydra Island"]=CFrame.new(5663,970,-3562),
    ["Great Tree"]=CFrame.new(2176,89,-6678),["Floating Turtle"]=CFrame.new(-20064,401,-8034),
    ["Cake Land"]=CFrame.new(-19619,16,-4232),["Tiki Outpost"]=CFrame.new(-16323,10,-97),
    ["Castle on the Sea"]=CFrame.new(-5069,315,-3325),["Haunted Castle"]=CFrame.new(-9464,567,5976),
}
local function makeSeaBox(title, seaTable, pickKey)
    local names = {}
    for n in pairs(seaTable) do table.insert(names, n) end
    table.sort(names)
    local gb = Tabs.Teleport:AddLeftGroupbox(title)
    gb:AddDropdown(pickKey, {Title="Island",Values=names,Default=1,Multi=false,Callback=function(v) State[pickKey]=v end})
    gb:AddButton({Title="Teleport",Callback=function()
        local cf = seaTable[State[pickKey]]
        if cf then tp(cf) end
    end})
end
safe(function() makeSeaBox("Sea 1", Sea1, "Sea1Pick") end)
safe(function() makeSeaBox("Sea 2", Sea2, "Sea2Pick") end)
safe(function() makeSeaBox("Sea 3", Sea3, "Sea3Pick") end)

-- STATS
safe(function()
    local g = Tabs.Stats:AddLeftGroupbox("Stats")
    g:AddDropdown("StatPick",{Title="Stat",Values={"Melee","Defense","Sword","Gun","Demon Fruit"},Default=1,Multi=false,Callback=function(v) State.SelectedStat=v end})
    g:AddSlider("StatAmount",{Title="Points per call",Min=1,Max=20,Default=1,Rounding=0,Callback=function(v) State.StatAmount=v end})
    g:AddButton({Title="Allocate Now",Callback=function() pcall(function() CommF:InvokeServer("AddPoint",State.SelectedStat,State.StatAmount) end) end})
end)

-- MISC
safe(function()
    local g = Tabs.Misc:AddLeftGroupbox("Server Hop")
    g:AddToggle("AutoHop",{Title="Auto Server Hop",Default=false,Callback=function(v) State.AutoHop=v end})
    g:AddSlider("HopDelay",{Title="Hop Delay (min)",Min=5,Max=120,Default=30,Rounding=0,Callback=function(v) State.HopDelay=v end})
    g:AddToggle("AntiAdminHop",{Title="Anti-Admin Hop",Default=false,Callback=function(v) State.AntiAdminHop=v end})
end)
safe(function()
    local g = Tabs.Misc:AddRightGroupbox("Visual")
    g:AddToggle("ESP",{Title="Enemy ESP",Default=false,Callback=function(v) State.ESP=v end})
end)
safe(function()
    local g = Tabs.Misc:AddRightGroupbox("Buy")
    g:AddToggle("AutoBuyHaki",{Title="Auto Buy Geppo",Default=false,Callback=function(v) State.AutoBuyHaki=v end})
    g:AddToggle("AutoBuyEnergy",{Title="Auto Buy Buso",Default=false,Callback=function(v) State.AutoBuyEnergy=v end})
    g:AddToggle("AutoBuyFragments",{Title="Auto Buy Fragments",Default=false,Callback=function(v) State.AutoBuyFragments=v end})
    g:AddToggle("AutoSwordBuy",{Title="Auto Buy Legendary Swords",Default=false,Callback=function(v) State.AutoSwordBuy=v end})
    g:AddToggle("AutoBoat",{Title="Auto Spawn Boat",Default=false,Callback=function(v) State.AutoBoat=v end})
end)

-- SETTINGS
safe(function()
    local g = Tabs.Settings:AddLeftGroupbox("Gameplay")
    g:AddToggle("AutoSpawn",{Title="Auto Set Spawn",Default=false,Callback=function(v) State.AutoSpawn=v end})
    g:AddToggle("AutoAFK",{Title="Anti AFK",Default=true,Callback=function(v)
        State.AutoAFK=v
        if v then
            LP.Idled:Connect(function()
                VirtualUser:Button2Down(Vector2.new()); task.wait(1); VirtualUser:Button2Up(Vector2.new())
            end)
        end
    end})
end)
safe(function()
    local g = Tabs.Settings:AddRightGroupbox("Background")
    g:AddToggle("BackgroundOn",{Title="Background Image",Default=false,Callback=function(v)
        State.BackgroundOn=v
        applyBackground()
    end})
    g:AddLabel("Asset ID: "..BG_ASSET_ID)
end)
safe(function()
    Tabs.Settings:AddLeftGroupbox("About"):AddLabel("Bonk Hub v5  |  Owner: m53_")
end)

pcall(function()
    SaveManager:SetLibrary(Fluent); InterfaceManager:SetLibrary(Fluent)
    SaveManager:IgnoreThemeSettings()
    SaveManager:SetFolder("BonkHub"); InterfaceManager:SetFolder("BonkHub")
    SaveManager:BuildConfigSection(Tabs.Settings); InterfaceManager:ApplyToTab(Tabs.Settings)
end)

pcall(function()
    Fluent:Notify({Title="Bonk Hub v5", Content="Loaded. Owner: m53_", Duration=5})
    Window:SelectTab(1)
end)
