-- Củ Chuối Hub v12
-- Owner: m53_
-- Blox Fruits

local BG_ASSET_ID = ""
do
    if getgenv().CCHCleanup then pcall(getgenv().CCHCleanup) end
end
getgenv().CCHCleanup = nil

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")
local CommE = Remotes:FindFirstChild("CommE")
local RFJobs = Remotes:FindFirstChild("RFJobsRemoteFunction")
local Redeem = Remotes:FindFirstChild("Redeem")

local State = {
    AutoFarmLevel=false, AutoFarmChest=false, AutoBoss=false, AutoMaterial=false,
    AutoBone=false, AutoElite=false, AutoKatakuri=false, AutoTyrant=false,
    AutoCollectBerry=false, AutoCollectEgg=false,
    AutoQuest=false, QuestLevel=1,
    AutoCakePrince=false, AutoDoughKing=false, AutoSummonCP=false,
    AutoFactoryRaid=false, AutoPirateRaid=false,
    FastAttack=false, AutoHaki=false, AutoTrain=false, AttackDelay=0.12,
    AutoRaceV3=false, AutoRaceV4=false, AutoRaceV2V3=false,
    AutoKitsune=false, AutoMirage=false, AutoPrehistoric=false, AutoFrozen=false,
    AutoSeaBeast=false, AutoTerrorShark=false, AutoLeviathan=false,
    AutoFruitSniper=false, AutoStoreFruit=false,
    SelectedFruit="Rocket", SelectedStoreFruit="Rocket",
    AutoFish=false, AutoSellFish=false, AutoHop=false, HopDelay=30,
    ESP=false, ESPBox=false, AutoSpawn=false, AutoAFK=true, AntiAdminHop=false,
    AutoBuyHaki=false, AutoBuyEnergy=false, AutoBuyFragments=false,
    AutoSwordBuy=false, AutoBoat=false, Noclip=false,
    AutoCDK=false, AutoTushita=false, AutoYama=false, AutoSaber=false,
    AutoPole=false, AutoSoulGuitar=false, AutoTTK=false, AutoYoruMini=false,
    AutoObsV2=false, AutoRainbowHaki=false,
    FPSBoost=false, RemoveHitVFX=false, SafeMode=false,
    AutoRejoinDisconnect=false, AutoChat=false, ChatMessage="Củ Chuối Hub 🍌",
    SelectedBoss="Bandit", SelectedMaterial="Bandit",
    SelectedStat="Melee", StatAmount=1,
    Sea1Pick="Starter Island", Sea2Pick="Kingdom of Rose", Sea3Pick="Port Town",
}
getgenv().CCHState = State

local LogLines, LogLabel = {}, nil
local function log(msg)
    local line = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg))
    table.insert(LogLines, line)
    if #LogLines > 12 then table.remove(LogLines, 1) end
    if LogLabel then pcall(function() LogLabel.Text = table.concat(LogLines, "\n") end) end
    warn("[CCH] " .. tostring(msg))
end

-- ===== HELPERS =====
local function getChar()
    local c = LP.Character
    if c and c:FindFirstChild("HumanoidRootPart") and c:FindFirstChildOfClass("Humanoid") then return c end
end
local function waitChar(timeout)
    timeout = timeout or 3
    local t = 0
    while t < timeout do
        local c = getChar()
        if c then return c end
        task.wait(0.1); t += 0.1
    end
end
local function getHRP() local c = getChar(); return c and c.HumanoidRootPart end

local function teleport(cf)
    if not cf then log("teleport: nil CFrame"); return false end
    local c = waitChar(3)
    if not c then log("teleport: no character"); return false end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hrp then log("teleport: no HRP"); return false end
    pcall(function() hrp.CFrame = cf + Vector3.new(0, 5, 0) end)
    return true
end

local function invoke(name, ...)
    if not CommF then log("CommF nil"); return nil end
    local ok, res = pcall(function() return CommF:InvokeServer(name, ...) end)
    if not ok then log("Invoke " .. name .. " lỗi: " .. tostring(res)); return nil end
    return res
end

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
        local ehrp = e:FindFirstChild("HumanoidRootPart")
        if ehrp then
            local d = (ehrp.Position - hrp.Position).Magnitude
            if d < bd then bd, best = d, e end
        end
    end
    return best
end

local function findByName(name)
    if not name or name == "" then return end
    local f = Workspace:FindFirstChild("Enemies"); if not f then return end
    local nl = string.lower(name)
    for _, e in ipairs(f:GetChildren()) do
        if string.find(string.lower(e.Name), nl, 1, true) then
            local hum = e:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then return e end
        end
    end
end

-- FIX: shared activation cooldown + dynamic delay
local lastToolActivate = 0
local function activateTool(tool)
    if not tool then return end
    local delay = tonumber(State.AttackDelay) or 0.12
    if tick() - lastToolActivate > delay then
        lastToolActivate = tick()
        pcall(function() tool:Activate() end)
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(400,300)
        pcall(function() VirtualUser:ClickButton1(Vector2.new(vp.X/2, vp.Y/2)) end)
    end
end

local function attack(target)
    if not target or not target.Parent then return end
    local c = getChar(); if not c then return end
    local ehrp = target:FindFirstChild("HumanoidRootPart"); if not ehrp then return end
    local hrp = c:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local dist = (hrp.Position - ehrp.Position).Magnitude
    if dist > 30 then
        pcall(function() hrp.CFrame = ehrp.CFrame * CFrame.new(0, 5, 5) end)
    elseif dist > 10 then
        pcall(function() hrp.CFrame = ehrp.CFrame * CFrame.new(0, 3, 4) end)
    end
    local tool = c:FindFirstChildOfClass("Tool")
    activateTool(tool)
end

local function islandPart(name)
    local locs = Workspace:FindFirstChild("_WorldOrigin")
    if locs then locs = locs:FindFirstChild("Locations") end
    return locs and locs:FindFirstChild(name)
end

local function findNPC(name)
    if not name then return end
    local roots = { Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }
    for _, root in ipairs(roots) do
        if root then
            for _, npc in ipairs(root:GetChildren()) do
                if npc.Name == name then
                    local hrp = npc:FindFirstChild("HumanoidRootPart")
                    if hrp then return npc end
                end
            end
        end
    end
end

local function buyFromNPC(npcName, ...)
    task.spawn(function()
        local npc = findNPC(npcName)
        if not npc then log("NPC không tìm thấy: " .. tostring(npcName)); return end
        teleport(npc.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
        task.wait(1.2)
        local args = {...}
        invoke(args[1], args[2], args[3])
        log("Đã mua tại " .. npcName)
    end)
end

-- ===== CORE LOOPS =====
task.spawn(function()
    while true do
        task.wait(tonumber(State.AttackDelay) or 0.12)
        if State.AutoFarmLevel then attack(nearestEnemy()) end
    end
end)

task.spawn(function()
    while task.wait(0.35) do
        if State.AutoBoss then attack(findByName(State.SelectedBoss)) end
        if State.AutoMaterial then attack(findByName(State.SelectedMaterial)) end
        if State.AutoCakePrince then attack(findByName("Cake Prince")) end
        if State.AutoDoughKing then attack(findByName("Dough King")) end
        if State.AutoBone then attack(findByName("Reborn Skeleton") or findByName("Living Zombie") or findByName("Demonic Soul")) end
        if State.AutoElite then attack(findByName("Diablo") or findByName("Deandre") or findByName("Urban")) end
        if State.AutoKatakuri then attack(findByName("Katakuri")) end
        if State.AutoTyrant then attack(findByName("Tyrant of the Skies")) end
    end
end)

task.spawn(function()
    while task.wait(0.6) do
        if State.AutoFarmChest then
            local hrp = getHRP()
            if hrp then
                local list = {}
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:IsA("BasePart") and string.find(string.lower(d.Name), "chest") then
                        table.insert(list, d)
                    end
                end
                if #list > 0 then
                    local pos = hrp.Position
                    table.sort(list, function(a,b) return (a.Position-pos).Magnitude < (b.Position-pos).Magnitude end)
                    pcall(function() hrp.CFrame = list[1].CFrame end)
                end
            end
        end
    end
end)

-- FIX: quest cooldown 3s
local lastQuestInvoke = 0
task.spawn(function()
    while task.wait(1) do
        if State.AutoQuest and tick() - lastQuestInvoke > 3 then
            lastQuestInvoke = tick()
            invoke("StartQuest", "Level", tonumber(State.QuestLevel) or 1)
        end
    end
end)

task.spawn(function()
    while task.wait(0.15) do
        if State.FastAttack or State.AutoTrain then
            local c = getChar()
            if c then
                local t = c:FindFirstChildOfClass("Tool")
                if t then pcall(function() t:Activate() end) end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(2) do
        if State.AutoHaki then invoke("Buso"); invoke("Ken") end
    end
end)

task.spawn(function()
    while task.wait(5) do
        if State.AutoSpawn then invoke("SetSpawnPoint") end
    end
end)

-- FIX: Race V4 multiple temple names
task.spawn(function()
    while task.wait(3) do
        if State.AutoRaceV3 then invoke("ActivateRaceAbility") end
        if State.AutoRaceV4 then
            invoke("RaceV4Progress", "Check")
            invoke("RaceV4Progress", "StartTrial")
            for _, name in ipairs({"RaceTemple", "Temple", "RaceTempleDoor", "Trial"}) do
                local t = Workspace:FindFirstChild(name)
                if t and t:FindFirstChild("HumanoidRootPart") then
                    teleport(t.HumanoidRootPart.CFrame)
                    break
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(3) do
        if State.AutoSummonCP then invoke("CakePrinceSpawner") end
        if State.AutoFactoryRaid then
            local c = getChar()
            if c then for _, t in ipairs(c:GetChildren()) do
                if t:IsA("Tool") and (string.find(string.lower(t.Name), "microchip") or string.find(string.lower(t.Name), "raid")) then
                    pcall(function() t:Activate() end)
                end
            end end
        end
        if State.AutoPirateRaid then
            local c = getChar()
            if c then for _, t in ipairs(c:GetChildren()) do
                if t:IsA("Tool") and (string.find(string.lower(t.Name), "castle") or string.find(string.lower(t.Name), "raid")) then
                    pcall(function() t:Activate() end)
                end
            end end
        end
    end
end)

task.spawn(function()
    while task.wait(3) do
        if State.AutoKitsune then
            local map = Workspace:FindFirstChild("Map")
            local k = map and map:FindFirstChild("KitsuneIsland")
            if k and k:FindFirstChild("HumanoidRootPart") then teleport(k.HumanoidRootPart.CFrame) end
        end
        if State.AutoMirage then local m = islandPart("Mirage Island"); if m then teleport(m.CFrame) end end
        if State.AutoPrehistoric then local p = islandPart("Prehistoric Island"); if p then teleport(p.CFrame) end end
        if State.AutoFrozen then local f = islandPart("Frozen Dimension"); if f then teleport(f.CFrame) end end
    end
end)

task.spawn(function()
    while task.wait(1) do
        if State.AutoSeaBeast then
            for _, n in ipairs({"Sea Beast", "Terror Shark"}) do
                local s = findByName(n); if s then attack(s) end
            end
        end
        if State.AutoTerrorShark then attack(findByName("Terror Shark")) end
        if State.AutoLeviathan then attack(findByName("Leviathan")) end
    end
end)

task.spawn(function()
    while task.wait(3) do
        if State.AutoFruitSniper then
            local stock = invoke("GetFruits")
            if type(stock) == "table" then
                for _, f in ipairs(stock) do
                    if f.Name == State.SelectedFruit and CommE then
                        pcall(function() CommE:FireServer("PurchaseRawFruit", f.Name) end)
                    end
                end
            end
        end
        if State.AutoStoreFruit then
            local inv = invoke("GetInventory")
            if type(inv) == "table" and inv.Fruits then
                for _, f in ipairs(inv.Fruits) do
                    if f.Name == State.SelectedStoreFruit then invoke("StoreFruit", f.Name) end
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(6) do
        if State.AutoSwordBuy then
            invoke("LegendarySwordDealer", "1")
            invoke("LegendarySwordDealer", "2")
            invoke("LegendarySwordDealer", "3")
            invoke("MysteriousMan", "2")
        end
    end
end)

task.spawn(function()
    while task.wait(3) do
        if State.AutoBuyHaki then invoke("BuyHaki", "Geppo") end
        if State.AutoBuyEnergy then invoke("BuyHaki", "Buso") end
        if State.AutoBuyFragments then invoke("BlackbeardReward", "Refund", "1") end
    end
end)

task.spawn(function()
    while task.wait(5) do
        if State.AutoBoat then
            local c = getChar()
            if c then local t = c:FindFirstChild("BoatSpawner"); if t then pcall(function() t:Activate() end) end end
        end
    end
end)

task.spawn(function()
    while task.wait(1) do
        if State.AutoFish then
            local c = getChar()
            if c then for _, t in ipairs(c:GetChildren()) do
                if t:IsA("Tool") and string.find(string.lower(t.Name), "rod") then pcall(function() t:Activate() end) end
            end end
        end
        if State.AutoSellFish and RFJobs then pcall(function() RFJobs:InvokeServer("FishingNPC", "SellFish") end) end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        if State.Noclip then
            local c = getChar()
            if c then for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end end
        end
    end
end)

-- ===== NEW: COLLECT BERRY / EGG =====
task.spawn(function()
    while task.wait(0.5) do
        if State.AutoCollectBerry then
            local hrp = getHRP()
            if hrp then
                local best, bd = nil, math.huge
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:IsA("BasePart") and string.find(string.lower(d.Name), "berry", 1, true) then
                        local dist = (d.Position - hrp.Position).Magnitude
                        if dist < bd then bd = dist; best = d end
                    end
                end
                if best then pcall(function() hrp.CFrame = best.CFrame end) end
            end
        end
        if State.AutoCollectEgg then
            local hrp = getHRP()
            if hrp then
                local best, bd = nil, math.huge
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:IsA("BasePart") and string.find(string.lower(d.Name), "egg", 1, true) then
                        local dist = (d.Position - hrp.Position).Magnitude
                        if dist < bd then bd = dist; best = d end
                    end
                end
                if best then pcall(function() hrp.CFrame = best.CFrame end) end
            end
        end
    end
end)

-- ===== NEW: SAFE MODE =====
task.spawn(function()
    while task.wait(0.3) do
        if State.SafeMode then
            local c = getChar()
            if c then
                local hum = c:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and hum.Health < hum.MaxHealth * 0.25 then
                    pcall(function() c.HumanoidRootPart.CFrame = CFrame.new(0, 500, 0) end)
                end
            end
        end
    end
end)

-- ===== NEW: FPS BOOST =====
task.spawn(function()
    while task.wait(2) do
        if State.FPSBoost then
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA("ParticleEmitter") then pcall(function() d.Enabled = false end) end
                if d:IsA("Trail") then pcall(function() d.Enabled = false end) end
                if d:IsA("Smoke") then pcall(function() d.Enabled = false end) end
                if d:IsA("Fire") then pcall(function() d.Enabled = false end) end
                if d:IsA("Sparkles") then pcall(function() d.Enabled = false end) end
            end
        end
    end
end)

-- ===== NEW: REMOVE HIT VFX =====
task.spawn(function()
    while task.wait(0.3) do
        if State.RemoveHitVFX then
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA("Decal") and (string.find(string.lower(d.Name), "hit", 1, true) or string.find(string.lower(d.Name), "damage", 1, true)) then
                    pcall(function() d:Destroy() end)
                end
            end
        end
    end
end)

-- ===== NEW: AUTO REJOIN =====
LP.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Failed and State.AutoRejoinDisconnect then
        task.wait(3)
        pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
    end
end)

-- ===== NEW: AUTO CHAT =====
local lastChat = 0
task.spawn(function()
    while task.wait(2) do
        if State.AutoChat and tick() - lastChat > 90 then
            lastChat = tick()
            pcall(function()
                local chatEvent = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                if chatEvent then
                    local say = chatEvent:FindFirstChild("SayMessageRequest")
                    if say then say:FireServer(State.ChatMessage or "Củ Chuối Hub", "All") end
                end
            end)
        end
    end
end)

-- ===== AUTO SWORDS =====
task.spawn(function()
    while task.wait(10) do
        if State.AutoSaber then
            invoke("LegendarySwordDealer", "1"); log("Auto Saber")
        end
        if State.AutoPole then
            invoke("BuyPole", "1"); log("Auto Pole")
        end
        if State.AutoTushita then
            invoke("BuyTushita", "1"); log("Auto Tushita")
        end
        if State.AutoYama then
            invoke("BuyYama", "1"); log("Auto Yama")
        end
        if State.AutoCDK then
            invoke("BuyCDK", "1"); log("Auto CDK")
        end
    end
end)

task.spawn(function()
    while task.wait(8) do
        if State.AutoSoulGuitar then
            local npc = findNPC("Soul Guitar")
            if npc then teleport(npc.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4)) end
            invoke("BuySoulGuitar")
        end
        if State.AutoTTK then
            local npc = findNPC("True Triple Katana")
            if npc then teleport(npc.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4)) end
            invoke("BuyTTK")
        end
        if State.AutoYoruMini then
            local npc = findNPC("Yoru")
            if npc then teleport(npc.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4)) end
            invoke("BuyYoru")
        end
    end
end)

task.spawn(function()
    while task.wait(6) do
        if State.AutoObsV2 then
            local npc = findNPC("Observation V2")
            if npc then teleport(npc.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4)); task.wait(1) end
            invoke("KenTalk", "Buy")
        end
        if State.AutoRainbowHaki then
            local npc = findNPC("Rainbow Haki")
            if npc then teleport(npc.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4)); task.wait(1) end
            invoke("BuyRainbowHaki")
        end
    end
end)

-- ===== SERVER HOP =====
local function hopServer()
    pcall(function()
        local raw = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
        local data = HttpService:JSONDecode(raw)
        if data and data.data then
            for _, s in ipairs(data.data) do
                if s.playing and s.maxPlayers and s.playing < s.maxPlayers and s.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP); return
                end
            end
        end
    end)
end

task.spawn(function()
    while task.wait(1) do
        if State.AutoHop then task.wait(tonumber(State.HopDelay) or 30) * 60; hopServer() end
    end
end)

task.spawn(function()
    while task.wait(2) do
        if State.AntiAdminHop then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p:GetRankInGroup(0) ~= 0 then hopServer(); break end
            end
        end
    end
end)

-- ===== ESP + BOX =====
local espFolder = Instance.new("Folder"); espFolder.Name = "CCHESP"; espFolder.Parent = Workspace
local espMap, espBoxMap, espThreads = {}, {}, {}

local function ensureESP()
    if not espFolder.Parent then
        espFolder = Instance.new("Folder"); espFolder.Name = "CCHESP"; espFolder.Parent = Workspace
    end
end

local function addESP(model)
    if espMap[model] then return end
    local hrp = model:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    ensureESP()
    local bb = Instance.new("BillboardGui")
    bb.Adornee = hrp; bb.Size = UDim2.new(4,0,2,0); bb.AlwaysOnTop = true; bb.Parent = espFolder
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1,0,1,0); text.BackgroundTransparency = 1
    text.TextColor3 = Color3.fromRGB(255,220,80); text.Font = Enum.Font.GothamBold
    text.TextSize = 13; text.Parent = bb
    espMap[model] = bb
    local t = task.spawn(function()
        while State.ESP and bb.Parent and model.Parent do
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                text.Text = string.format("%s\n%d HP", model.Name, math.floor(hum.Health))
            else text.Text = "" end
            task.wait(0.25)
        end
    end)
    table.insert(espThreads, t)
end

local function addESPBox(model)
    if espBoxMap[model] then return end
    local hrp = model:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    ensureESP()
    local box = Instance.new("BoxHandleAdornment")
    box.Size = Vector3.new(5, 6, 5)
    box.Color3 = Color3.fromRGB(255, 100, 100)
    box.Transparency = 0.6
    box.AlwaysOnTop = true
    box.Adornee = hrp
    box.ZIndex = 5
    box.Parent = espFolder
    espBoxMap[model] = box
end

local function clearESP()
    for _, bb in pairs(espMap) do pcall(function() bb:Destroy() end) end
    for _, box in pairs(espBoxMap) do pcall(function() box:Destroy() end) end
    for _, t in ipairs(espThreads) do pcall(function() task.cancel(t) end) end
    espMap, espBoxMap, espThreads = {}, {}, {}
end

task.spawn(function()
    while task.wait(1) do
        if State.ESP then
            for _, e in ipairs(getEnemies()) do addESP(e) end
            for model, bb in pairs(espMap) do
                if not model.Parent then pcall(function() bb:Destroy() end); espMap[model] = nil end
            end
        elseif next(espMap) then clearESP() end
        if State.ESPBox then
            for _, e in ipairs(getEnemies()) do addESPBox(e) end
            for model, box in pairs(espBoxMap) do
                if not model.Parent then pcall(function() box:Destroy() end); espBoxMap[model] = nil end
            end
        elseif next(espBoxMap) then
            for _, box in pairs(espBoxMap) do pcall(function() box:Destroy() end) end
            espBoxMap = {}
        end
    end
end)

-- ===== UI =====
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
            local test = Instance.new("Folder"); test.Parent = p; test:Destroy()
        end)
        if ok then return p end
    end
    return LP:WaitForChild("PlayerGui")
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CCHubGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = pickParent()
getgenv().CCHGui = ScreenGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0.88, 0, 0.82, 0)
Main.Position = UDim2.new(0.06, 0, 0.09, 0)
Main.BackgroundColor3 = Color3.fromRGB(255, 245, 200)
Main.BackgroundTransparency = 0.05
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local ms = Instance.new("UIStroke", Main); ms.Color = Color3.fromRGB(200,175,90); ms.Thickness = 2

if BG_ASSET_ID ~= "" then
    local bg = Instance.new("ImageLabel")
    bg.Size = UDim2.new(1,0,1,0); bg.BackgroundTransparency = 1
    bg.Image = "rbxassetid://" .. BG_ASSET_ID; bg.ScaleType = Enum.ScaleType.Crop
    bg.ZIndex = 1; bg.Parent = Main
else
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1,0,1,0); bg.BorderSizePixel = 0; bg.ZIndex = 1; bg.Parent = Main
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255,250,180)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255,225,100)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(180,230,150)),
    }
    g.Rotation = 45; g.Parent = bg
    for i = 1, 5 do
        local cl = Instance.new("Frame")
        cl.Size = UDim2.new(0.18 + i*0.02, 0, 0.08, 0)
        cl.Position = UDim2.new(0.1 + i*0.15, 0, 0.05 + (i%2)*0.12, 0)
        cl.BackgroundColor3 = Color3.fromRGB(255,255,255); cl.BackgroundTransparency = 0.25
        cl.BorderSizePixel = 0; cl.ZIndex = 2; cl.Parent = bg
        Instance.new("UICorner", cl).CornerRadius = UDim.new(1, 0)
    end
end

local Glass = Instance.new("Frame")
Glass.Size = UDim2.new(1,0,1,0); Glass.BackgroundColor3 = Color3.fromRGB(25,22,12)
Glass.BackgroundTransparency = 0.55; Glass.BorderSizePixel = 0; Glass.ZIndex = 5; Glass.Parent = Main

local TOPBAR_H, SIDEBAR_W = 44, 128

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1,0,0,TOPBAR_H); TopBar.BackgroundColor3 = Color3.fromRGB(60,48,18)
TopBar.BackgroundTransparency = 0.15; TopBar.BorderSizePixel = 0; TopBar.ZIndex = 10; TopBar.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,-90,1,0); Title.Position = UDim2.new(0,14,0,0)
Title.BackgroundTransparency = 1; Title.Text = "🍌 Củ Chuối Hub | Owner: m53_"
Title.TextColor3 = Color3.fromRGB(255,240,170); Title.Font = Enum.Font.GothamBold
Title.TextSize = 15; Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Active = false; Title.ZIndex = 11; Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0,34,0,34); MinBtn.Position = UDim2.new(1,-80,0,5)
MinBtn.BackgroundColor3 = Color3.fromRGB(120,100,30); MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(255,245,190); MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 18; MinBtn.ZIndex = 12; MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0,8)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0,34,0,34); CloseBtn.Position = UDim2.new(1,-40,0,5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180,60,60); CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255); CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 20; CloseBtn.ZIndex = 12; CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0,8)

local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local d = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local origSize, minimized = Main.Size, false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Main.Size = minimized and UDim2.new(0, 240, 0, TOPBAR_H) or origSize
end)

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0,SIDEBAR_W,1,-TOPBAR_H); Sidebar.Position = UDim2.new(0,0,0,TOPBAR_H)
Sidebar.BackgroundColor3 = Color3.fromRGB(35,28,10); Sidebar.BackgroundTransparency = 0.25
Sidebar.BorderSizePixel = 0; Sidebar.ScrollBarThickness = 2
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y; Sidebar.CanvasSize = UDim2.new()
Sidebar.ZIndex = 10; Sidebar.Parent = Main
local sl = Instance.new("UIListLayout"); sl.Padding = UDim.new(0,6); sl.SortOrder = Enum.SortOrder.LayoutOrder; sl.Parent = Sidebar
local sp = Instance.new("UIPadding"); sp.PaddingTop = UDim.new(0,8); sp.PaddingLeft = UDim.new(0,8); sp.PaddingRight = UDim.new(0,8); sp.Parent = Sidebar

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1,-SIDEBAR_W-8,1,-TOPBAR_H-10); Content.Position = UDim2.new(0,SIDEBAR_W+6,0,TOPBAR_H+6)
Content.BackgroundTransparency = 1; Content.BorderSizePixel = 0; Content.ScrollBarThickness = 3
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y; Content.CanvasSize = UDim2.new()
Content.ZIndex = 10; Content.Parent = Main
local cl2 = Instance.new("UIListLayout"); cl2.Padding = UDim.new(0,8); cl2.SortOrder = Enum.SortOrder.LayoutOrder; cl2.Parent = Content

local Pages, pageButtons = {}, {}
local function openTab(name)
    for k, page in pairs(Pages) do page.Visible = (k == name) end
    for k, btn in pairs(pageButtons) do
        btn.BackgroundColor3 = (k == name) and Color3.fromRGB(230,190,60) or Color3.fromRGB(60,48,18)
    end
    Content.CanvasPosition = Vector2.new(0, 0)
end

local function makePage(name)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(1,0,0,34); tabBtn.BackgroundColor3 = Color3.fromRGB(60,48,18)
    tabBtn.Text = name; tabBtn.TextColor3 = Color3.fromRGB(255,245,200)
    tabBtn.Font = Enum.Font.GothamMedium; tabBtn.TextSize = 12
    tabBtn.TextXAlignment = Enum.TextXAlignment.Left; tabBtn.Parent = Sidebar
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0,8)
    local p = Instance.new("UIPadding", tabBtn); p.PaddingLeft = UDim.new(0,10)

    local page = Instance.new("Frame")
    page.Size = UDim2.new(1,-6,0,0); page.AutomaticSize = Enum.AutomaticSize.Y
    page.BackgroundTransparency = 1; page.Visible = false; page.Parent = Content
    local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0,8); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Parent = page

    Pages[name] = page; pageButtons[name] = tabBtn
    tabBtn.MouseButton1Click:Connect(function() openTab(name) end)
    return page
end

local function addSection(page, title)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1,0,0,0); card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Color3.fromRGB(45,35,12); card.BackgroundTransparency = 0.15
    card.Parent = page
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,10)
    local cs = Instance.new("UIStroke", card); cs.Color = Color3.fromRGB(230,190,60); cs.Transparency = 0.5
    local pad = Instance.new("UIPadding", card)
    pad.PaddingTop = UDim.new(0,8); pad.PaddingBottom = UDim.new(0,8)
    pad.PaddingLeft = UDim.new(0,10); pad.PaddingRight = UDim.new(0,10)
    local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0,6); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Parent = card

    local hdr = Instance.new("TextLabel")
    hdr.Size = UDim2.new(1,0,0,22); hdr.BackgroundTransparency = 1
    hdr.Text = "🍌 " .. title; hdr.TextColor3 = Color3.fromRGB(255,225,110)
    hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 14
    hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Active = false; hdr.Parent = card
    return card
end

local function addToggle(card, label, key)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1,0,0,32); row.BackgroundTransparency = 1; row.Text = ""
    row.AutoButtonColor = false; row.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,-56,1,0); lbl.BackgroundTransparency = 1
    lbl.Text = label; lbl.TextColor3 = Color3.fromRGB(255,248,215)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Active = false; lbl.Parent = row

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0,42,0,22); sw.Position = UDim2.new(1,-42,0.5,-11)
    sw.BackgroundColor3 = State[key] and Color3.fromRGB(230,190,60) or Color3.fromRGB(80,68,40)
    sw.Parent = row
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1,0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0,16,0,16)
    knob.Position = State[key] and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,3,0.5,-8)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255); knob.Parent = sw
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

    row.MouseButton1Click:Connect(function()
        State[key] = not State[key]
        sw.BackgroundColor3 = State[key] and Color3.fromRGB(230,190,60) or Color3.fromRGB(80,68,40)
        knob.Position = State[key] and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,3,0.5,-8)
        log(label .. ": " .. (State[key] and "ON" or "OFF"))
    end)
end

local function addCycle(card, label, values, key, formatter)
    local idx = 1
    local cur = State[key]
    for i, v in ipairs(values) do
        if type(v) == "number" and type(cur) == "number" then
            if math.abs(v - cur) < 0.0001 then idx = i break end
        elseif tostring(v) == tostring(cur) then idx = i break end
    end
    State[key] = values[idx]

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,32); row.BackgroundTransparency = 1; row.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5,0,1,0); lbl.BackgroundTransparency = 1
    lbl.Text = label; lbl.TextColor3 = Color3.fromRGB(255,248,215)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Active = false; lbl.Parent = row

    local valBtn = Instance.new("TextButton")
    valBtn.Size = UDim2.new(0.48,0,0,26); valBtn.Position = UDim2.new(0.52,0,0,3)
    valBtn.BackgroundColor3 = Color3.fromRGB(70,55,20); valBtn.TextColor3 = Color3.fromRGB(255,225,120)
    valBtn.Font = Enum.Font.GothamMedium; valBtn.TextSize = 12
    valBtn.Text = formatter and formatter(State[key]) or tostring(State[key]); valBtn.Parent = row
    Instance.new("UICorner", valBtn).CornerRadius = UDim.new(0,6)

    valBtn.MouseButton1Click:Connect(function()
        idx = idx % #values + 1
        State[key] = values[idx]
        valBtn.Text = formatter and formatter(State[key]) or tostring(State[key])
        log(label .. " = " .. tostring(State[key]))
    end)
end

local function addButton(card, label, fn)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,0,32); btn.BackgroundColor3 = Color3.fromRGB(180,140,40)
    btn.Text = label; btn.TextColor3 = Color3.fromRGB(30,22,8)
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 12; btn.Parent = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
    btn.MouseButton1Click:Connect(function()
        local ok, err = pcall(fn)
        if not ok then log("Button " .. label .. " lỗi: " .. tostring(err)) end
    end)
end

local function addTextbox(card, placeholder, key)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1,0,0,28); box.BackgroundColor3 = Color3.fromRGB(70,55,20)
    box.TextColor3 = Color3.fromRGB(255,225,120); box.Text = State[key] or ""
    box.PlaceholderText = placeholder; box.PlaceholderColor3 = Color3.fromRGB(150,130,80)
    box.Font = Enum.Font.Gotham; box.TextSize = 12; box.Parent = card
    Instance.new("UICorner", box).CornerRadius = UDim.new(0,6)
    box.FocusLost:Connect(function() State[key] = box.Text end)
end

-- ===== TABS =====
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
addToggle(s2, "Auto Katakuri", "AutoKatakuri")
addToggle(s2, "Auto Tyrant", "AutoTyrant")
local s3 = addSection(pFarm, "Collect")
addToggle(s3, "Auto Collect Berry", "AutoCollectBerry")
addToggle(s3, "Auto Collect Egg", "AutoCollectEgg")

local pQuest = makePage("Quests")
local sq = addSection(pQuest, "Quest Automation")
addToggle(sq, "Auto Accept Quest", "AutoQuest")
addCycle(sq, "Quest Level", {1,15,30,60,90,120,150,200,300,600,900,1200}, "QuestLevel")
addButton(sq, "Force Accept Now", function()
    invoke("StartQuest", "Level", tonumber(State.QuestLevel) or 1)
    log("StartQuest gửi đi, level=" .. tostring(State.QuestLevel))
end)
local sq2 = addSection(pQuest, "Redeem Codes")
addButton(sq2, "Redeem All Codes", function()
    local codes = {"EASTEREXP","BANEXPLOIT","NOMOREHACKS","WildDares","BossBuild","GetPranked","EARN_FRUITS","Sub2UncleKizaru","FIGHT4FRUIT","kittgaming","TRIPLEABUSE","Sub2CaptainMaui","Sub2Fer999","Enyu_is_Pro","Magicbus","JCWK","Starcodeheo","Bluxxy","SUB2GAMERROBOT_EXP1","Sub2NoobMaster123","Sub2Daigrock","Axiore","TantaiGaming","StrawHatMaine","Sub2OfficialNoobie","TheGreatAce","SEATROLLIN","24NOADMIN","ADMIN_TROLL","NEWTROLL","SECRET_ADMIN","staffbattle","NOEXPLOIT","NOOB2ADMIN","CODESLIDE","fruitconcepts"}
    for _, c in ipairs(codes) do pcall(function() Redeem:InvokeServer(c) end); task.wait(0.3) end
    log("Đã redeem " .. #codes .. " codes")
end)

local pCombat = makePage("Combat")
local sc = addSection(pCombat, "Combat")
addToggle(sc, "Fast Attack", "FastAttack")
addToggle(sc, "Auto Haki (Buso + Ken)", "AutoHaki")
addToggle(sc, "Auto Train", "AutoTrain")
addCycle(sc, "Attack Delay", {0.05,0.08,0.1,0.12,0.15,0.2,0.3,0.5}, "AttackDelay", function(v) return tostring(v).."s" end)
local sc2 = addSection(pCombat, "Survival")
addToggle(sc2, "Safe Mode (TP khi HP thấp)", "SafeMode")
addToggle(sc2, "Anti AFK", "AutoAFK")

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
addButton(sr, "Force Start Raid", function() invoke("RaidsNpc", "Start"); log("RaidsNpc Start") end)

local pRace = makePage("Race V4")
local sra = addSection(pRace, "Race")
addToggle(sra, "Auto Race V3 (Ability)", "AutoRaceV3")
addToggle(sra, "Auto Race V4 (Trial)", "AutoRaceV4")
addToggle(sra, "Auto Upgrade Race V2-V3", "AutoRaceV2V3")
addButton(sra, "Force Race V4 Trial", function() invoke("RaceV4Progress", "StartTrial"); log("RaceV4 StartTrial") end)
addButton(sra, "Check Race Upgrade", function() invoke("UpgradeRace", "Check"); log("UpgradeRace Check") end)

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
local function getKeys(t) local k = {}; for n in pairs(t) do table.insert(k,n) end; table.sort(k); return k end

local st1 = addSection(pTp, "Sea 1")
addCycle(st1, "Island", getKeys(Sea1), "Sea1Pick")
addButton(st1, "Teleport Sea 1", function() log("TP Sea1 -> "..State.Sea1Pick); teleport(Sea1[State.Sea1Pick]) end)

local st2 = addSection(pTp, "Sea 2")
addCycle(st2, "Island", getKeys(Sea2), "Sea2Pick")
addButton(st2, "Teleport Sea 2", function() log("TP Sea2 -> "..State.Sea2Pick); teleport(Sea2[State.Sea2Pick]) end)

local st3 = addSection(pTp, "Sea 3")
addCycle(st3, "Island", getKeys(Sea3), "Sea3Pick")
addButton(st3, "Teleport Sea 3", function() log("TP Sea3 -> "..State.Sea3Pick); teleport(Sea3[State.Sea3Pick]) end)

local pShop = makePage("Shops")
local ssh1 = addSection(pShop, "Abilities")
addButton(ssh1, "Buy All Haki (Geppo+Buso+Soru+Ken)", function()
    invoke("BuyHaki", "Geppo"); task.wait(0.4)
    invoke("BuyHaki", "Buso"); task.wait(0.4)
    invoke("BuyHaki", "Soru"); task.wait(0.4)
    invoke("KenTalk", "Buy")
    log("Buy All Haki done")
end)
addButton(ssh1, "Buy Geppo (Skyjump)", function() invoke("BuyHaki", "Geppo") end)
addButton(ssh1, "Buy Buso Haki", function() invoke("BuyHaki", "Buso") end)
addButton(ssh1, "Buy Soru", function() invoke("BuyHaki", "Soru") end)
addButton(ssh1, "Buy Observation (Ken)", function() invoke("KenTalk", "Buy") end)
addButton(ssh1, "Reroll Race", function() invoke("BlackbeardReward", "Reroll", "2") end)
addButton(ssh1, "Reset Stats", function() invoke("BlackbeardReward", "Refund", "1"); invoke("BlackbeardReward", "Refund", "2") end)
addButton(ssh1, "Buy Race Cyborg", function() invoke("CyborgTrainer", "Buy") end)
addButton(ssh1, "Buy Race Ghoul", function() invoke("Ectoplasm", "BuyCheck", 4); invoke("Ectoplasm", "Change", 4) end)
addButton(ssh1, "Buy Dual Flintlock", function() invoke("BuyItem", "Dual Flintlock") end)
addButton(ssh1, "Buy Cannon", function() invoke("BuyItem", "Cannon") end)

local ssh2 = addSection(pShop, "Fighting Styles")
addButton(ssh2, "Black Leg", function() buyFromNPC("Dark Step Teacher", "BuyBlackLeg") end)
addButton(ssh2, "Fishman Karate", function() buyFromNPC("Water Kung-fu Teacher", "BuyFishmanKarate") end)
addButton(ssh2, "Electro", function() buyFromNPC("Mad Scientist", "BuyElectro") end)
addButton(ssh2, "Superhuman", function() buyFromNPC("Martial Arts Master", "BuySuperhuman") end)
addButton(ssh2, "Death Step", function() buyFromNPC("Phoeyu, the Reformed", "BuyDeathStep") end)
addButton(ssh2, "Sharkman Karate", function() buyFromNPC("Sharkman Teacher", "BuySharkmanKarate") end)
addButton(ssh2, "Electric Claw", function() buyFromNPC("Previous Hero", "BuyElectricClaw") end)
addButton(ssh2, "Dragon Talon", function() buyFromNPC("Uzoth", "BuyDragonTalon") end)
addButton(ssh2, "Godhuman", function() buyFromNPC("Ancient Monk", "BuyGodhuman") end)
addButton(ssh2, "Sanguine Art", function() buyFromNPC("Shafi", "BuySanguineArt") end)

local pSword = makePage("Swords")
local ssw = addSection(pSword, "Auto Swords")
addToggle(ssw, "Auto Saber", "AutoSaber")
addToggle(ssw, "Auto Pole", "AutoPole")
addToggle(ssw, "Auto Tushita", "AutoTushita")
addToggle(ssw, "Auto Yama", "AutoYama")
addToggle(ssw, "Auto CDK", "AutoCDK")
addToggle(ssw, "Auto Soul Guitar", "AutoSoulGuitar")
addToggle(ssw, "Auto TTK", "AutoTTK")
addToggle(ssw, "Auto Yoru Mini", "AutoYoruMini")
addToggle(ssw, "Auto Observation V2", "AutoObsV2")
addToggle(ssw, "Auto Rainbow Haki", "AutoRainbowHaki")

local pStats = makePage("Stats")
local sst = addSection(pStats, "Stat Allocation")
addCycle(sst, "Stat", {"Melee","Defense","Sword","Gun","Demon Fruit"}, "SelectedStat")
addCycle(sst, "Points per call", {1,2,5,10,20}, "StatAmount")
addButton(sst, "Allocate Now", function()
    invoke("AddPoint", State.SelectedStat, State.StatAmount)
    log("AddPoint " .. State.SelectedStat .. " +" .. tostring(State.StatAmount))
end)

local pMisc = makePage("Misc")
local sm1 = addSection(pMisc, "Server Hop")
addToggle(sm1, "Auto Server Hop", "AutoHop")
addCycle(sm1, "Hop Delay (min)", {5,10,15,30,45,60,90,120}, "HopDelay")
addToggle(sm1, "Anti-Admin Hop", "AntiAdminHop")
addButton(sm1, "Hop Now", function() hopServer(); log("Hop") end)
addButton(sm1, "Copy JobId", function() pcall(function() toclipboard(tostring(game.JobId)) end); log("Đã copy JobId") end)
local sm2 = addSection(pMisc, "Visual")
addToggle(sm2, "Enemy ESP", "ESP")
addToggle(sm2, "ESP Box", "ESPBox")
addToggle(sm2, "FPS Boost (tắt particle)", "FPSBoost")
addToggle(sm2, "Remove Hit VFX", "RemoveHitVFX")
addToggle(sm2, "Noclip", "Noclip")
local sm3 = addSection(pMisc, "Misc Buy & Chat")
addToggle(sm3, "Auto Buy Geppo", "AutoBuyHaki")
addToggle(sm3, "Auto Buy Buso", "AutoBuyEnergy")
addToggle(sm3, "Auto Buy Fragments", "AutoBuyFragments")
addToggle(sm3, "Auto Buy Legendary Swords", "AutoSwordBuy")
addToggle(sm3, "Auto Spawn Boat", "AutoBoat")
addToggle(sm3, "Auto Rejoin on Disconnect", "AutoRejoinDisconnect")
addToggle(sm3, "Auto Chat", "AutoChat")
addTextbox(sm3, "Chat message...", "ChatMessage")

local pSet = makePage("Settings")
local sset = addSection(pSet, "Gameplay")
addToggle(sset, "Auto Set Spawn", "AutoSpawn")

local serverInfo = addSection(pSet, "Server Info")
local ServerInfoLabel = Instance.new("TextLabel")
ServerInfoLabel.Size = UDim2.new(1,0,0,60); ServerInfoLabel.BackgroundColor3 = Color3.fromRGB(25,20,8)
ServerInfoLabel.BackgroundTransparency = 0.3
ServerInfoLabel.Text = "Loading..."
ServerInfoLabel.TextColor3 = Color3.fromRGB(200,255,180); ServerInfoLabel.Font = Enum.Font.Code
ServerInfoLabel.TextSize = 11; ServerInfoLabel.TextWrapped = true
ServerInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
ServerInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
ServerInfoLabel.Active = false; ServerInfoLabel.Parent = serverInfo
Instance.new("UICorner", ServerInfoLabel).CornerRadius = UDim.new(0,6)

task.spawn(function()
    while task.wait(2) do
        pcall(function()
            local ping = math.floor(LP:GetNetworkPing() * 1000)
            local players = #Players:GetPlayers()
            local nmobs = #getEnemies()
            ServerInfoLabel.Text = string.format(
                "PlaceId: %d\nJobId: %s\nPlayers: %d\nPing: %dms\nEnemies alive: %d",
                game.PlaceId, string.sub(tostring(game.JobId), 1, 8), players, ping, nmobs
            )
        end)
    end
end)

local diag = addSection(pSet, "Debug")
addButton(diag, "Test CommF", function()
    local r = invoke("StartQuest", "Level", 1); log("Test StartQuest -> " .. tostring(r))
end)
addButton(diag, "Test GetFruits", function()
    local r = invoke("GetFruits"); log("GetFruits: " .. (type(r) == "table" and (#r .. " fruit") or tostring(r)))
end)

LogLabel = Instance.new("TextLabel")
LogLabel.Size = UDim2.new(1,0,0,160); LogLabel.BackgroundColor3 = Color3.fromRGB(25,20,8)
LogLabel.BackgroundTransparency = 0.3; LogLabel.Text = "(chưa có log)"
LogLabel.TextColor3 = Color3.fromRGB(200,255,180); LogLabel.Font = Enum.Font.Code
LogLabel.TextSize = 11; LogLabel.TextWrapped = true
LogLabel.TextXAlignment = Enum.TextXAlignment.Left; LogLabel.TextYAlignment = Enum.TextYAlignment.Top
LogLabel.Active = false; LogLabel.Parent = diag
Instance.new("UICorner", LogLabel).CornerRadius = UDim.new(0,6)

local about = addSection(pSet, "About")
local lblInfo = Instance.new("TextLabel")
lblInfo.Size = UDim2.new(1,0,0,40); lblInfo.BackgroundTransparency = 1
lblInfo.Text = "🍌 Củ Chuối Hub v12 | Owner: m53_\nBG_ASSET_ID: " .. (BG_ASSET_ID == "" and "(chưa có - nền vẽ)" or BG_ASSET_ID)
lblInfo.TextColor3 = Color3.fromRGB(255,240,190); lblInfo.Font = Enum.Font.Gotham
lblInfo.TextSize = 12; lblInfo.TextWrapped = true; lblInfo.Parent = about

-- FIX: AutoAFK with task.spawn (non-blocking)
LP.Idled:Connect(function()
    if State.AutoAFK then
        task.spawn(function()
            pcall(function()
                VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                task.wait(1)
                VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            end)
        end)
    end
end)

openTab("Farming")

getgenv().CCHCleanup = function()
    pcall(clearESP)
    pcall(function() if espFolder and espFolder.Parent then espFolder:Destroy() end end)
    pcall(function() if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end end)
    getgenv().CCHLoaded = nil
    getgenv().CCHGui = nil
end

CloseBtn.MouseButton1Click:Connect(function()
    if getgenv().CCHCleanup then pcall(getgenv().CCHCleanup) end
end)

getgenv().CCHLoaded = true
log("🍌 Củ Chuối Hub v12 loaded. Owner: m53_ | CommF=" .. tostring(CommF ~= nil))
