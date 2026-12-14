-- Bonk Hub v7
-- Owner: m53_
-- Dán ID decal ảnh mèo (chỉ số) vào đây, hoặc để "" để dùng nền pastel vẽ sẵn
local BG_ASSET_ID = ""

-- Cleanup instance cũ nếu chạy lại
do
    if getgenv().BonkHubCleanup then pcall(getgenv().BonkHubCleanup) end
end
getgenv().BonkHubCleanup = nil

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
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
    AutoRaceV3=false, AutoRaceV4=false,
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
}
getgenv().BonkState = State

-- ===== Helpers =====
local function getChar()
    local c = LP.Character
    if c and c:FindFirstChild("HumanoidRootPart") and c:FindFirstChildOfClass("Humanoid") then return c end
end
local function getHRP() local c = getChar(); return c and c.HumanoidRootPart end
local function tp(cf) local h = getHRP(); if h and cf then h.CFrame = cf end end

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
    pcall(function() VirtualUser:ClickButton1(Vector2.new(0,0)) end)
end
local function islandPart(name)
    local locs = Workspace:FindFirstChild("_WorldOrigin")
    if locs then locs = locs:FindFirstChild("Locations") end
    if locs then return locs:FindFirstChild(name) end
end

-- ===== Loops =====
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

-- ===== ESP (fixed: map theo model, không nhân bản) =====
local espFolder = Instance.new("Folder")
espFolder.Name = "BonkESP"
espFolder.Parent = Workspace
local espMap = {}
local espThreads = {}

local function addESP(model)
    if espMap[model] then return end
    local hrp = model:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local bb = Instance.new("BillboardGui")
    bb.Name = "ESP_"..model.Name
    bb.Adornee = hrp
    bb.Size = UDim2.new(4,0,2,0)
    bb.AlwaysOnTop = true
    bb.Parent = espFolder
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1,0,1,0)
    text.BackgroundTransparency = 1
    text.TextColor3 = Color3.fromRGB(255,60,60)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 14
    text.Parent = bb
    espMap[model] = bb
    local t = task.spawn(function()
        while State.ESP and bb.Parent do
            if not model.Parent then break end
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                text.Text = string.format("%s\n%d HP", model.Name, math.floor(hum.Health))
            else
                text.Text = ""
            end
            task.wait(0.2)
        end
    end)
    table.insert(espThreads, t)
end

local function clearESP()
    for _, bb in pairs(espMap) do pcall(function() bb:Destroy() end) end
    for _, t in ipairs(espThreads) do pcall(function() task.cancel(t) end) end
    espMap = {}
    espThreads = {}
end

task.spawn(function() while task.wait(1) do
    if State.ESP then
        for _, e in ipairs(getEnemies()) do addESP(e) end
        for model, bb in pairs(espMap) do
            if not model.Parent then
                pcall(function() bb:Destroy() end)
                espMap[model] = nil
            end
        end
    else
        if next(espMap) then clearESP() end
    end
end end)

-- ===== Custom UI =====
local function pickParent()
    local tries = {}
    if gethui then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then table.insert(tries, h) end
    end
    table.insert(tries, CoreGui)
    table.insert(tries, LP:WaitForChild("PlayerGui"))
    for _, p in ipairs(tries) do
        local ok = pcall(function()
            local test = Instance.new("Folder")
            test.Parent = p
            test:Destroy()
        end)
        if ok then return p end
    end
    return LP:WaitForChild("PlayerGui")
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BonkHubGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = pickParent()
getgenv().BonkGui = ScreenGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0.86, 0, 0.8, 0)
Main.Position = UDim2.new(0.07, 0, 0.1, 0)
Main.BackgroundColor3 = Color3.fromRGB(235, 240, 255)
Main.BackgroundTransparency = 0.08
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(115, 135, 220)
MainStroke.Thickness = 2
MainStroke.Parent = Main

-- Background: ảnh mèo nếu có ID, không thì vẽ pastel + mèo pixel
if BG_ASSET_ID ~= "" then
    local bg = Instance.new("ImageLabel")
    bg.Name = "CatBG"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundTransparency = 1
    bg.Image = "rbxassetid://" .. BG_ASSET_ID
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ZIndex = 1
    bg.Parent = Main
else
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BorderSizePixel = 0
    bg.ZIndex = 1
    bg.Parent = Main
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(185, 210, 255)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(120, 150, 230)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 245, 215)),
    }
    grad.Rotation = 45
    grad.Parent = bg

    for i = 1, 5 do
        local cl = Instance.new("Frame")
        cl.Size = UDim2.new(0.18 + i*0.02, 0, 0.08, 0)
        cl.Position = UDim2.new(0.1 + i*0.15, 0, 0.05 + (i%2)*0.12, 0)
        cl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        cl.BackgroundTransparency = 0.25
        cl.BorderSizePixel = 0
        cl.ZIndex = 2
        cl.Parent = bg
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = cl
    end

    local cat = Instance.new("Frame")
    cat.Name = "PixelCat"
    cat.Size = UDim2.new(0.24, 0, 0.30, 0)
    cat.Position = UDim2.new(0.04, 0, 0.62, 0)
    cat.BackgroundTransparency = 1
    cat.ZIndex = 3
    cat.Parent = bg

    local function part(px, py, sx, sy, col, z)
        local p = Instance.new("Frame")
        p.Position = UDim2.new(px, 0, py, 0)
        p.Size = UDim2.new(sx, 0, sy, 0)
        p.BackgroundColor3 = col
        p.BorderSizePixel = 0
        p.ZIndex = z or 4
        p.Parent = cat
        return p
    end
    local white = Color3.fromRGB(255, 255, 255)
    local outline = Color3.fromRGB(95, 110, 195)
    part(0.18, 0.55, 0.55, 0.35, outline, 3)
    part(0.2, 0.56, 0.51, 0.31, white, 4)
    part(0.68, 0.65, 0.28, 0.12, outline, 3)
    part(0.7, 0.67, 0.24, 0.08, white, 4)
    part(0.05, 0.18, 0.45, 0.42, outline, 3)
    part(0.07, 0.20, 0.41, 0.38, white, 4)
    part(0.05, 0.04, 0.12, 0.18, outline, 3)
    part(0.07, 0.07, 0.08, 0.12, white, 4)
    part(0.38, 0.04, 0.12, 0.18, outline, 3)
    part(0.40, 0.07, 0.08, 0.12, white, 4)
    part(0.22, 0.38, 0.12, 0.04, outline, 5)
end

local Glass = Instance.new("Frame")
Glass.Size = UDim2.new(1, 0, 1, 0)
Glass.BackgroundColor3 = Color3.fromRGB(18, 22, 42)
Glass.BackgroundTransparency = 0.55
Glass.BorderSizePixel = 0
Glass.ZIndex = 5
Glass.Parent = Main

local TOPBAR_H = 44
local SIDEBAR_W = 120

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, TOPBAR_H)
TopBar.BackgroundColor3 = Color3.fromRGB(28, 34, 62)
TopBar.BackgroundTransparency = 0.15
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 10
TopBar.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -90, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🐱 Bonk Hub  |  Owner: m53_"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 11
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 34, 0, 34)
MinBtn.Position = UDim2.new(1, -80, 0, 5)
MinBtn.BackgroundColor3 = Color3.fromRGB(60, 80, 150)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(255,255,255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 18
MinBtn.ZIndex = 12
MinBtn.Parent = TopBar
local MinCorner = Instance.new("UICorner"); MinCorner.CornerRadius = UDim.new(0, 8); MinCorner.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 34, 0, 34)
CloseBtn.Position = UDim2.new(1, -40, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 20
CloseBtn.ZIndex = 12
CloseBtn.Parent = TopBar
local CloseCorner = Instance.new("UICorner"); CloseCorner.CornerRadius = UDim.new(0, 8); CloseCorner.Parent = CloseBtn

-- Draggable
local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local origSize = Main.Size
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then Main.Size = UDim2.new(0, 220, 0, TOPBAR_H)
    else Main.Size = origSize end
end)

-- Sidebar
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, SIDEBAR_W, 1, -TOPBAR_H)
Sidebar.Position = UDim2.new(0, 0, 0, TOPBAR_H)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 26, 48)
Sidebar.BackgroundTransparency = 0.25
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.CanvasSize = UDim2.new()
Sidebar.ZIndex = 10
Sidebar.Parent = Main

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 6)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)
SidePad.Parent = Sidebar

-- Content
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -SIDEBAR_W - 8, 1, -TOPBAR_H - 10)
Content.Position = UDim2.new(0, SIDEBAR_W + 6, 0, TOPBAR_H + 6)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.ZIndex = 10
Content.Parent = Main

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 8)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Content

-- Page switcher
local Pages = {}
local pageButtons = {}
local function openTab(name)
    for k, page in pairs(Pages) do
        page.Visible = (k == name)
    end
    for k, btn in pairs(pageButtons) do
        btn.BackgroundColor3 = (k == name) and Color3.fromRGB(95, 130, 240) or Color3.fromRGB(35, 42, 75)
    end
    Content.CanvasPosition = Vector2.new(0, 0)
end

-- Widget builders
local function makePage(name)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = "Tab_"..name
    tabBtn.Size = UDim2.new(1, 0, 0, 34)
    tabBtn.BackgroundColor3 = Color3.fromRGB(35, 42, 75)
    tabBtn.Text = name
    tabBtn.TextColor3 = Color3.fromRGB(230, 238, 255)
    tabBtn.Font = Enum.Font.GothamMedium
    tabBtn.TextSize = 12
    tabBtn.TextXAlignment = Enum.TextXAlignment.Left
    tabBtn.Parent = Sidebar
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 8); tc.Parent = tabBtn
    local tp2 = Instance.new("UIPadding"); tp2.PaddingLeft = UDim.new(0, 10); tp2.Parent = tabBtn

    local page = Instance.new("Frame")
    page.Name = "Page_"..name
    page.Size = UDim2.new(1, -6, 0, 0)
    page.AutomaticSize = Enum.AutomaticSize.Y
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = Content

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 8)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = page

    Pages[name] = page
    pageButtons[name] = tabBtn
    tabBtn.MouseButton1Click:Connect(function() openTab(name) end)
    return page
end

local function addSection(page, title)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Color3.fromRGB(28, 34, 64)
    card.BackgroundTransparency = 0.15
    card.Parent = page

    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 10); cc.Parent = card
    local cs = Instance.new("UIStroke"); cs.Color = Color3.fromRGB(110, 130, 220); cs.Transparency = 0.5; cs.Parent = card

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = card

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6); lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = card

    local hdr = Instance.new("TextLabel")
    hdr.Size = UDim2.new(1, 0, 0, 22)
    hdr.BackgroundTransparency = 1
    hdr.Text = title
    hdr.TextColor3 = Color3.fromRGB(165, 195, 255)
    hdr.Font = Enum.Font.GothamBold
    hdr.TextSize = 14
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    hdr.Parent = card
    -- không set LayoutOrder: hdr tạo trước nên hiển thị đầu
    return card
end

local function addToggle(card, label, key)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundTransparency = 1
    row.Text = ""
    row.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 42, 0, 22)
    sw.Position = UDim2.new(1, -42, 0.5, -11)
    sw.BackgroundColor3 = State[key] and Color3.fromRGB(95, 130, 240) or Color3.fromRGB(70, 78, 110)
    sw.Parent = row
    local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(1, 0); sc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = State[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = sw
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1, 0); kc.Parent = knob

    row.MouseButton1Click:Connect(function()
        State[key] = not State[key]
        sw.BackgroundColor3 = State[key] and Color3.fromRGB(95, 130, 240) or Color3.fromRGB(70, 78, 110)
        knob.Position = State[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    end)
end

local function addCycle(card, label, values, key, formatter)
    local idx = 1
    local cur = State[key]
    for i, v in ipairs(values) do
        if type(v) == "number" and type(cur) == "number" then
            if math.abs(v - cur) < 0.0001 then idx = i break end
        elseif tostring(v) == tostring(cur) then
            idx = i break
        end
    end
    State[key] = values[idx]

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundTransparency = 1
    row.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local valBtn = Instance.new("TextButton")
    valBtn.Size = UDim2.new(0.48, 0, 0, 26)
    valBtn.Position = UDim2.new(0.52, 0, 0, 3)
    valBtn.BackgroundColor3 = Color3.fromRGB(42, 50, 90)
    valBtn.TextColor3 = Color3.fromRGB(180, 210, 255)
    valBtn.Font = Enum.Font.GothamMedium
    valBtn.TextSize = 12
    valBtn.Text = formatter and formatter(State[key]) or tostring(State[key])
    valBtn.Parent = row
    local vc = Instance.new("UICorner"); vc.CornerRadius = UDim.new(0, 6); vc.Parent = valBtn

    valBtn.MouseButton1Click:Connect(function()
        idx = idx % #values + 1
        State[key] = values[idx]
        valBtn.Text = formatter and formatter(State[key]) or tostring(State[key])
    end)
end

local function addButton(card, label, fn)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(65, 95, 210)
    btn.Text = label
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = card
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = btn
    btn.MouseButton1Click:Connect(function()
        local ok, err = pcall(fn)
        if not ok then warn("[BonkHub] "..tostring(err)) end
    end)
end

-- ===== Tabs =====
local pFarm = makePage("Farming")
local s1 = addSection(pFarm, "Auto Farm")
addToggle(s1, "Auto Farm Level", "AutoFarmLevel")
addToggle(s1, "Auto Collect Chest", "AutoFarmChest")
addToggle(s1, "Auto Farm Boss", "AutoBoss")
addCycle(s1, "Select Boss", {"Bandit","Don Swan","Cake Queen","Fajita","Kitsune","Leviathan"}, "SelectedBoss")
local s2 = addSection(pFarm, "Material & Bone")
addToggle(s2, "Auto Farm Material", "AutoMaterial")
addCycle(s2, "Select Material", {"Bandit","Pirate","Soldier","Desert Bandit","Snow Bandit","Sky Bandit"}, "SelectedMaterial")
addToggle(s2, "Auto Farm Bone", "AutoBone")
addToggle(s2, "Auto Elite Hunter", "AutoElite")

local pQuest = makePage("Quests")
local sq = addSection(pQuest, "Quest Automation")
addToggle(sq, "Auto Accept Quest", "AutoQuest")
addCycle(sq, "Quest Level", {"1","15","30","60","90","120","150","200","300","600","900","1200"}, "QuestLevel")
addButton(sq, "Force Accept Now", function() CommF:InvokeServer("StartQuest","Level",State.QuestLevel) end)

local pCombat = makePage("Combat")
local sc = addSection(pCombat, "Combat")
addToggle(sc, "Fast Attack", "FastAttack")
addToggle(sc, "Auto Haki (Buso + Ken)", "AutoHaki")
addToggle(sc, "Auto Train", "AutoTrain")
addCycle(sc, "Attack Delay", {0.05,0.08,0.1,0.12,0.15,0.2,0.3,0.5}, "AttackDelay", function(v) return tostring(v).."s" end)

local pEvents = makePage("Events")
local se = addSection(pEvents, "World Events")
addToggle(se, "Auto Kitsune Island", "AutoKitsune")
addToggle(se, "Auto Mirage Island", "AutoMirage")
addToggle(se, "Auto Prehistoric Island", "AutoPrehistoric")
addToggle(se, "Auto Frozen Dimension", "AutoFrozen")
local se2 = addSection(pEvents, "Boss Events")
addToggle(se2, "Auto Farm Cake Prince", "AutoCakePrince")
addToggle(se2, "Auto Summon Cake Prince", "AutoSummonCP")
addToggle(se2, "Auto Farm Dough King", "AutoDoughKing")

local pSea = makePage("Sea Events")
local ss = addSection(pSea, "Sea Events")
addToggle(ss, "Auto Sea Beast + Terror Shark", "AutoSeaBeast")
addToggle(ss, "Auto Terror Shark", "AutoTerrorShark")
addToggle(ss, "Auto Leviathan", "AutoLeviathan")

local pRaids = makePage("Raids")
local sr = addSection(pRaids, "Raids")
addToggle(sr, "Auto Factory Raid", "AutoFactoryRaid")
addToggle(sr, "Auto Pirate Raid", "AutoPirateRaid")
addButton(sr, "Force Start Raid", function() CommF:InvokeServer("RaidsNpc","Start") end)

local pRace = makePage("Race V4")
local sra = addSection(pRace, "Race")
addToggle(sra, "Auto Race V3 (Ability)", "AutoRaceV3")
addToggle(sra, "Auto Race V4 (Trial)", "AutoRaceV4")
addButton(sra, "Force Race V4 Trial", function() CommF:InvokeServer("RaceV4Progress","StartTrial") end)

local pFruit = makePage("Fruit")
local FRUITS = {"Rocket","Spin","Chop","Spring","Bomb","Smoke","Flame","Ice","Sand","Dark","Diamond","Light","Rubber","Barrier","Magma","Door","Quake","Buddha","Love","Spider","Sound","Phoenix","Portal","Rumble","Pain","Blizzard","Gravity","Mammoth","T-Rex","Kitsune","Leopard","Dragon","Venom","Control","Shadow","Dough"}
local sf = addSection(pFruit, "Fruit Sniper")
addToggle(sf, "Auto Fruit Sniper", "AutoFruitSniper")
addCycle(sf, "Target Fruit", FRUITS, "SelectedFruit")
local sf2 = addSection(pFruit, "Inventory")
addToggle(sf2, "Auto Store Fruit", "AutoStoreFruit")
addCycle(sf2, "Fruit to Store", FRUITS, "SelectedStoreFruit")

local pFish = makePage("Fishing")
local sfi = addSection(pFish, "Fishing")
addToggle(sfi, "Auto Fish", "AutoFish")
addToggle(sfi, "Auto Sell Fish", "AutoSellFish")

local pTp = makePage("Teleport")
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
local function getKeys(t)
    local k = {}; for n in pairs(t) do table.insert(k, n) end; table.sort(k); return k
end
local st1 = addSection(pTp, "Sea 1")
addCycle(st1, "Island", getKeys(Sea1), "Sea1Pick")
addButton(st1, "Teleport Sea 1", function() tp(Sea1[State.Sea1Pick]) end)
local st2 = addSection(pTp, "Sea 2")
addCycle(st2, "Island", getKeys(Sea2), "Sea2Pick")
addButton(st2, "Teleport Sea 2", function() tp(Sea2[State.Sea2Pick]) end)
local st3 = addSection(pTp, "Sea 3")
addCycle(st3, "Island", getKeys(Sea3), "Sea3Pick")
addButton(st3, "Teleport Sea 3", function() tp(Sea3[State.Sea3Pick]) end)

local pStats = makePage("Stats")
local sst = addSection(pStats, "Stat Allocation")
addCycle(sst, "Stat", {"Melee","Defense","Sword","Gun","Demon Fruit"}, "SelectedStat")
addCycle(sst, "Points per call", {1,2,5,10,20}, "StatAmount")
addButton(sst, "Allocate Now", function() CommF:InvokeServer("AddPoint", State.SelectedStat, State.StatAmount) end)

local pMisc = makePage("Misc")
local sm1 = addSection(pMisc, "Server Hop")
addToggle(sm1, "Auto Server Hop", "AutoHop")
addCycle(sm1, "Hop Delay (min)", {5,10,15,30,45,60,90,120}, "HopDelay")
addToggle(sm1, "Anti-Admin Hop", "AntiAdminHop")
local sm2 = addSection(pMisc, "Visual & Buy")
addToggle(sm2, "Enemy ESP", "ESP")
addToggle(sm2, "Auto Buy Geppo", "AutoBuyHaki")
addToggle(sm2, "Auto Buy Buso", "AutoBuyEnergy")
addToggle(sm2, "Auto Buy Fragments", "AutoBuyFragments")
addToggle(sm2, "Auto Buy Legendary Swords", "AutoSwordBuy")
addToggle(sm2, "Auto Spawn Boat", "AutoBoat")

local pSet = makePage("Settings")
local sset = addSection(pSet, "Gameplay")
addToggle(sset, "Auto Set Spawn", "AutoSpawn")
addToggle(sset, "Anti AFK", "AutoAFK")

local info = addSection(pSet, "Info")
local lblInfo = Instance.new("TextLabel")
lblInfo.Size = UDim2.new(1, 0, 0, 44)
lblInfo.BackgroundTransparency = 1
lblInfo.Text = "Bonk Hub v7 | Owner: m53_\nBG_ASSET_ID hiện tại: "..(BG_ASSET_ID == "" and "(chưa có - dùng nền vẽ)" or BG_ASSET_ID)
lblInfo.TextColor3 = Color3.fromRGB(210, 225, 255)
lblInfo.Font = Enum.Font.Gotham
lblInfo.TextSize = 12
lblInfo.TextWrapped = true
lblInfo.Parent = info

openTab("Farming")

-- Cleanup
getgenv().BonkHubCleanup = function()
    pcall(function() clearESP() end)
    pcall(function()
        if espFolder and espFolder.Parent then espFolder:Destroy() end
    end)
    pcall(function()
        if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    end)
    pcall(function()
        for _, conn in ipairs({}) do end
    end)
    getgenv().BonkHub_Loaded = nil
    getgenv().BonkGui = nil
end

CloseBtn.MouseButton1Click:Connect(function()
    if getgenv().BonkHubCleanup then pcall(getgenv().BonkHubCleanup) end
end)

getgenv().BonkHub_Loaded = true
