--========================================================
-- BLOX FRUITS — ULTIMATE HUB (Loader Format)
-- Host this at your raw URL, call with loadstring(HttpGet)
--========================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local VirtualUser       = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui           = game:GetService("CoreGui")
local TeleportService   = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Orion/main/source"))()
local Window  = Library:MakeWindow({
    Name = "Blox Fruits | Ultimate Hub",
    HidePremium = false,
    SaveConfig = true,
    ConfigFolder = "BFU_Hub"
})

local Settings = {
    AutoFarm = false, AutoQuest = false, FastAttack = false,
    BringMob = false, AutoBountyHunt = false, AutoRaid = false,
    ESPPlayers = false, ESPFruits = false, ESPChests = false, ESPNPCs = false,
    AutoBuyFruit = false, AutoStats = false,
    SelectedStat = "Melee", SelectedIsland = "Auto", TweenSpeed = 150,
}

local FarmConnection, ESPConnections = {}, {}

-- ════════ ISLAND DATABASE ════════
local Islands = {
    StarterIsland    = {Pos = Vector3.new(1062, 18, 1548),   Level = {1, 10}},
    Jungle           = {Pos = Vector3.new(-1238, 18, 485),    Level = {10, 30}},
    PirateVillage    = {Pos = Vector3.new(-1123, 18, 3850),   Level = {30, 60}},
    Desert           = {Pos = Vector3.new(935, 18, 4050),     Level = {60, 90}},
    FrozenVillage    = {Pos = Vector3.new(1023, 18, -3250),   Level = {90, 120}},
    MarineFortress   = {Pos = Vector3.new(-4550, 18, -2750),  Level = {120, 150}},
    SkyIsland        = {Pos = Vector3.new(-4850, 730, -2650), Level = {150, 200}},
    Prison           = {Pos = Vector3.new(5280, 18, 1450),    Level = {200, 250}},
    MagmaVillage     = {Pos = Vector3.new(-5450, 18, -2750),  Level = {250, 300}},
    UnderwaterGate   = {Pos = Vector3.new(3620, 18, -1200),   Level = {300, 350}},
    FountainCity     = {Pos = Vector3.new(5120, 18, -450),    Level = {350, 425}},
    Café             = {Pos = Vector3.new(-380, 75, 300),     Level = {425, 450}},
    Mansion          = {Pos = Vector3.new(-280, 330, -850),   Level = {450, 500}},
    PortTown         = {Pos = Vector3.new(-610, 75, 280),     Level = {500, 575}},
    GreatTree        = {Pos = Vector3.new(2200, 75, -700),    Level = {575, 625}},
    CastleOnTheSea   = {Pos = Vector3.new(-5500, 75, 8000),   Level = {625, 700}},
    HydraIsland      = {Pos = Vector3.new(5750, 75, -500),    Level = {700, 775}},
    FloatingTurtle   = {Pos = Vector3.new(-10750, 335, 9000), Level = {775, 850}},
    HauntedCastle    = {Pos = Vector3.new(-9600, 140, 5800),  Level = {850, 925}},
    SeaBeastsLair    = {Pos = Vector3.new(3420, 75, -4800),   Level = {925, 1000}},
    PrehistoricIsland= {Pos = Vector3.new(-5000, 75, -5000),  Level = {1000, 1100}},
    SeaOfTowns       = {Pos = Vector3.new(10000, 75, -10000), Level = {1100, 1200}},
    TikiOutpost      = {Pos = Vector3.new(-16000, 75, 8000),  Level = {1200, 1300}},
    TurtleFinal      = {Pos = Vector3.new(-10750, 335, 9000), Level = {1300, 2550}},
}

local QuestData = {
    StarterIsland  = {NPC = "Boat Dealer",    Mob = "Bandit",          Quest = "Bandit"},
    Jungle         = {NPC = "Buggy",          Mob = "Gorilla",         Quest = "Gorilla"},
    PirateVillage  = {NPC = "Sword Dealer",   Mob = "Pirate",          Quest = "Pirate"},
    Desert         = {NPC = "Desert Quest",   Mob = "Desert Bandit",   Quest = "Desert Bandit"},
    FrozenVillage  = {NPC = "Frozen Quest",   Mob = "Snow Bandit",     Quest = "Snow Bandit"},
    MarineFortress = {NPC = "Marine Quest",   Mob = "Marine",          Quest = "Marine"},
    SkyIsland      = {NPC = "Sky Quest",      Mob = "God's Guard",     Quest = "God's Guard"},
    Prison         = {NPC = "Prison Quest",   Mob = "Prisoner",        Quest = "Prisoner"},
    MagmaVillage   = {NPC = "Magma Quest",    Mob = "Military Spy",    Quest = "Military Spy"},
    FountainCity   = {NPC = "Fountain Quest", Mob = "Fishman Warrior", Quest = "Fishman Warrior"},
    Café           = {NPC = "Café Quest",     Mob = "Raider",          Quest = "Raider"},
    Mansion        = {NPC = "Mansion Quest",  Mob = "Mercenary",       Quest = "Mercenary"},
    PortTown       = {NPC = "Port Quest",     Mob = "Swan Pirate",     Quest = "Swan Pirate"},
    GreatTree      = {NPC = "Tree Quest",     Mob = "Marine Commodore",Quest = "Marine Commodore"},
    CastleOnTheSea = {NPC = "Castle Quest",   Mob = "Marine Captain",  Quest = "Marine Captain"},
    HauntedCastle  = {NPC = "Haunted Quest",  Mob = "Reborn Skeleton", Quest = "Reborn Skeleton"},
}

-- ════════ UTILITIES ════════
local function getLevel()
    local d = LocalPlayer:FindFirstChild("Data")
    if d and d.Level then return d.Level.Value end
    return 1
end

local function getBestIsland()
    local lvl = getLevel()
    for name, data in pairs(Islands) do
        if lvl >= data.Level[1] and lvl <= data.Level[2] then return name end
    end
    return "StarterIsland"
end

local function tweenTo(pos, speed)
    speed = speed or Settings.TweenSpeed
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local dist = (hrp.Position - pos).Magnitude
    local t = math.clamp(dist / speed, 0.1, 30)
    TweenService:Create(hrp, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)}):Play()
end

local function teleportTo(pos)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(0, 25, 0))
    end
end

local function getNearestMob(mobName)
    local nearest, dist = nil, math.huge
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local hrp = char.HumanoidRootPart
    if not Workspace:FindFirstChild("Enemies") then return nil end
    for _, obj in pairs(Workspace.Enemies:GetChildren()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj.Humanoid.Health > 0 then
            if not mobName or obj.Name == mobName or obj.Name:match(mobName) then
                local eHrp = obj:FindFirstChild("HumanoidRootPart")
                if eHrp then
                    local d = (hrp.Position - eHrp.Position).Magnitude
                    if d < dist then nearest = obj; dist = d end
                end
            end
        end
    end
    return nearest, dist
end

local function bringMob(mob)
    if not mob or not mob:FindFirstChild("HumanoidRootPart") then return end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    mob.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
    mob.HumanoidRootPart.CanCollide = false
end

local function fastAttack(target)
    if not target then return end
    VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2, 0, true, game, 1)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2, 0, false, game, 1)
    for _, key in pairs({"Z", "X", "C", "V"}) do
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[key], false, game)
        task.wait(0.03)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[key], false, game)
        task.wait(0.02)
    end
end

local function takeQuest(islandName)
    local info = QuestData[islandName]
    if not info then return false end
    if not Workspace:FindFirstChild("NPCs") then return false end
    for _, npc in pairs(Workspace.NPCs:GetChildren()) do
        if npc.Name:match(info.NPC) or npc:FindFirstChild(info.NPC) then
            local hrp = npc:FindFirstChild("HumanoidRootPart")
            if hrp then
                tweenTo(hrp.Position + Vector3.new(0, 5, 10))
                task.wait(0.5)
                pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", info.Quest, 1) end)
                return true
            end
        end
    end
    return false
end

local function checkQuestActive()
    local q = LocalPlayer.PlayerGui:FindFirstChild("Quest")
    if q then
        local holder = q:FindFirstChild("QuestContainer") or q:FindFirstChild("Frame")
        if holder and holder.Visible then return true end
    end
    return false
end

-- ════════ AUTO FARM ════════
local function startAutoFarm()
    if FarmConnection then FarmConnection:Disconnect() end
    FarmConnection = RunService.Heartbeat:Connect(function()
        if not Settings.AutoFarm then return end
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local islandName = Settings.SelectedIsland == "Auto" and getBestIsland() or Settings.SelectedIsland
        local island = Islands[islandName]
        if not island then return end
        if Settings.AutoQuest and not checkQuestActive() then
            takeQuest(islandName)
            task.wait(0.5)
        end
        local mobName = QuestData[islandName] and QuestData[islandName].Mob or nil
        local target, dist = getNearestMob(mobName)
        if target then
            if Settings.BringMob then bringMob(target)
            elseif dist and dist > 30 then tweenTo(target.HumanoidRootPart.Position + Vector3.new(0, 10, 0)) end
            if Settings.FastAttack then fastAttack(target)
            else
                VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2, 0, true, game, 1)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2, 0, false, game, 1)
            end
        else
            local hrp = char.HumanoidRootPart
            if (hrp.Position - island.Pos).Magnitude > 50 then tweenTo(island.Pos + Vector3.new(0, 50, 0)) end
        end
    end)
end

-- ════════ ESP ════════
local function createESP(target, color, name)
    local hl = Instance.new("Highlight")
    hl.Name = "ESP_" .. name
    hl.FillColor = color
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.5
    hl.Adornee = target
    hl.Parent = target
    local bb = Instance.new("BillboardGui")
    bb.Name = "ESP_Label_" .. name
    bb.Size = UDim2.new(0, 200, 0, 50)
    bb.AlwaysOnTop = true
    bb.Adornee = target
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.Parent = bb
    bb.Parent = target
end

local function removeESP(target)
    for _, obj in pairs(target:GetChildren()) do
        if obj.Name:match("ESP_") then obj:Destroy() end
    end
end

local function togglePlayerESP(state)
    if state then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then createESP(p.Character, Color3.fromRGB(255, 50, 50), p.Name) end
        end
        ESPConnections.Players = Players.PlayerAdded:Connect(function(p)
            p.CharacterAdded:Connect(function(c)
                if Settings.ESPPlayers then task.wait(1); createESP(c, Color3.fromRGB(255, 50, 50), p.Name) end
            end)
        end)
    else
        if ESPConnections.Players then ESPConnections.Players:Disconnect(); ESPConnections.Players = nil end
        for _, p in pairs(Players:GetPlayers()) do if p.Character then removeESP(p.Character) end end
    end
end

local function toggleFruitESP(state)
    if state then
        ESPConnections.Fruits = RunService.Heartbeat:Connect(function()
            if not Settings.ESPFruits then return end
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and obj.Name:match("Fruit") and not obj:FindFirstChild("ESP_Fruit") then
                    createESP(obj, Color3.fromRGB(255, 215, 0), obj.Name)
                end
            end
        end)
    else
        if ESPConnections.Fruits then ESPConnections.Fruits:Disconnect(); ESPConnections.Fruits = nil end
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:match("Fruit") then removeESP(obj) end
        end
    end
end

local function toggleChestESP(state)
    if state then
        ESPConnections.Chests = RunService.Heartbeat:Connect(function()
            if not Settings.ESPChests then return end
            for _, obj in pairs(Workspace:GetChildren()) do
                if obj:IsA("Model") and obj.Name:match("Chest") and not obj:FindFirstChild("ESP_Chest") then
                    createESP(obj, Color3.fromRGB(0, 255, 100), obj.Name)
                end
            end
        end)
    else
        if ESPConnections.Chests then ESPConnections.Chests:Disconnect(); ESPConnections.Chests = nil end
        for _, obj in pairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj.Name:match("Chest") then removeESP(obj) end
        end
    end
end

local function toggleNPCESP(state)
    if state then
        if not Workspace:FindFirstChild("NPCs") then return end
        for _, npc in pairs(Workspace.NPCs:GetChildren()) do createESP(npc, Color3.fromRGB(100, 200, 255), npc.Name) end
        ESPConnections.NPCs = Workspace.NPCs.ChildAdded:Connect(function(npc)
            if Settings.ESPNPCs then task.wait(1); createESP(npc, Color3.fromRGB(100, 200, 255), npc.Name) end
        end)
    else
        if ESPConnections.NPCs then ESPConnections.NPCs:Disconnect(); ESPConnections.NPCs = nil end
        if Workspace:FindFirstChild("NPCs") then
            for _, npc in pairs(Workspace.NPCs:GetChildren()) do removeESP(npc) end
        end
    end
end

-- ════════ AUTO RAID ════════
local function startAutoRaid()
    task.spawn(function()
        while Settings.AutoRaid do
            task.wait(0.5)
            local target, dist = getNearestMob(nil)
            if target then
                if Settings.BringMob then bringMob(target) end
                if dist and dist > 30 then tweenTo(target.HumanoidRootPart.Position + Vector3.new(0, 10, 0)) end
                fastAttack(target)
            end
            for _, obj in pairs(Workspace:GetChildren()) do
                if obj:IsA("Model") and obj.Name:match("Fragment") then
                    local part = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                    if part then tweenTo(part.Position); task.wait(0.3) end
                end
            end
        end
    end)
end

-- ════════ AUTO BOUNTY ════════
local function startBountyHunt()
    task.spawn(function()
        while Settings.AutoBountyHunt do
            task.wait(0.5)
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local nearest, dist = nil, math.huge
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    if p.Character.Humanoid.Health > 0 then
                        local d = (char.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                        if d < dist then nearest = p; dist = d end
                    end
                end
            end
            if nearest and dist < 500 then
                if dist > 20 then tweenTo(nearest.Character.HumanoidRootPart.Position + Vector3.new(0, 15, 0)) end
                fastAttack(nearest.Character)
            end
        end
    end)
end

-- ════════ AUTO STATS ════════
local function doAutoStats()
    task.spawn(function()
        while Settings.AutoStats do
            task.wait(1)
            pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", Settings.SelectedStat, 1) end)
        end
    end)
end

-- ════════ AUTO BUY FRUIT ════════
local function autoBuyFruit()
    task.spawn(function()
        while Settings.AutoBuyFruit do
            task.wait(2)
            pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyDevilFruit", "Random", 1) end)
        end
    end)
end

-- ════════ ANTI AFK ════════
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- ════════ UI: FARM TAB ════════
local FarmTab = Window:MakeTab({Name = "🌾 Farm", Icon = "rbxassetid://4483362458", PremiumOnly = false})

FarmTab:AddToggle({Name = "Auto Farm", Default = false, Callback = function(v)
    Settings.AutoFarm = v; if v then startAutoFarm() end end})
FarmTab:AddToggle({Name = "Auto Quest", Default = false, Callback = function(v) Settings.AutoQuest = v end})
FarmTab:AddToggle({Name = "Fast Attack", Default = false, Callback = function(v) Settings.FastAttack = v end})
FarmTab:AddToggle({Name = "Bring Mob", Default = false, Callback = function(v) Settings.BringMob = v end})

local islandOpts = {"Auto"}
for name in pairs(Islands) do table.insert(islandOpts, name) end
FarmTab:AddDropdown({Name = "Select Island", Default = "Auto", Options = islandOpts,
    Callback = function(v) Settings.SelectedIsland = v end})
FarmTab:AddSlider({Name = "Tween Speed", Default = 150, Min = 50, Max = 500,
    Color = Color3.fromRGB(255,255,255), Increment = 10, Callback = function(v) Settings.TweenSpeed = v end})

-- ════════ UI: ESP TAB ════════
local ESPTab = Window:MakeTab({Name = "👁 ESP", Icon = "rbxassetid://4483362458", PremiumOnly = false})
ESPTab:AddToggle({Name = "Player ESP", Default = false, Callback = function(v) Settings.ESPPlayers = v; togglePlayerESP(v) end})
ESPTab:AddToggle({Name = "Devil Fruit ESP", Default = false, Callback = function(v) Settings.ESPFruits = v; toggleFruitESP(v) end})
ESPTab:AddToggle({Name = "Chest ESP", Default = false, Callback = function(v) Settings.ESPChests = v; toggleChestESP(v) end})
ESPTab:AddToggle({Name = "NPC ESP", Default = false, Callback = function(v) Settings.ESPNPCs = v; toggleNPCESP(v) end})

-- ════════ UI: COMBAT TAB ════════
local CombatTab = Window:MakeTab({Name = "⚔ Combat", Icon = "rbxassetid://4483362458", PremiumOnly = false})
CombatTab:AddToggle({Name = "Auto Bounty Hunt", Default = false, Callback = function(v)
    Settings.AutoBountyHunt = v; if v then startBountyHunt() end end})
CombatTab:AddToggle({Name = "Auto Raid", Default = false, Callback = function(v)
    Settings.AutoRaid = v; if v then startAutoRaid() end end})
CombatTab:AddButton({Name = "Kill Aura Toggle", Callback = function()
    _G.KillAura = not _G.KillAura
    task.spawn(function()
        while _G.KillAura do
            task.wait(0.1)
            local t = getNearestMob(nil)
            if t and t:FindFirstChild("HumanoidRootPart") then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    if (char.HumanoidRootPart.Position - t.HumanoidRootPart.Position).Magnitude < 60 then fastAttack(t) end
                end
            end
        end
    end)
end})

-- ════════ UI: STATS TAB ════════
local StatsTab = Window:MakeTab({Name = "📊 Stats", Icon = "rbxassetid://4483362458", PremiumOnly = false})
StatsTab:AddToggle({Name = "Auto Allocate Stats", Default = false, Callback = function(v)
    Settings.AutoStats = v; if v then doAutoStats() end end})
StatsTab:AddDropdown({Name = "Stat Target", Default = "Melee",
    Options = {"Melee", "Defense", "Sword", "Gun", "Devil Fruit"},
    Callback = function(v) Settings.SelectedStat = v end})
StatsTab:AddButton({Name = "Dump All Points", Callback = function()
    for _, s in pairs({"Melee", "Defense", "Sword", "Gun", "Devil Fruit"}) do
        pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", s, 100) end)
    end
end})

-- ════════ UI: TELEPORT TAB ════════
local TPTab = Window:MakeTab({Name = "📍 Teleport", Icon = "rbxassetid://4483362458", PremiumOnly = false})
local sortedIslands = {}
for n in pairs(Islands) do table.insert(sortedIslands, n) end
table.sort(sortedIslands)
TPTab:AddDropdown({Name = "TP to Island", Default = "StarterIsland", Options = sortedIslands,
    Callback = function(v) if Islands[v] then tweenTo(Islands[v].Pos + Vector3.new(0, 30, 0)) end end})
TPTab:AddButton({Name = "TP to Sea Beast", Callback = function()
    for _, obj in pairs(Workspace:GetChildren()) do
        if obj.Name:match("SeaBeast") or obj.Name:match("Sea Beast") then
            local p = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
            if p then teleportTo(p.Position + Vector3.new(0, 50, 0)); return end
        end
    end
end})
TPTab:AddButton({Name = "TP to Nearest Player", Callback = function()
    local near, dist = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (LocalPlayer.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < dist then near = p; dist = d end
        end
    end
    if near then teleportTo(near.Character.HumanoidRootPart.Position + Vector3.new(0, 10, 0)) end
end})

-- ════════ UI: MISC TAB ════════
local MiscTab = Window:MakeTab({Name = "⚙ Misc", Icon = "rbxassetid://4483362458", PremiumOnly = false})
MiscTab:AddToggle({Name = "Auto Buy Random Fruit", Default = false, Callback = function(v)
    Settings.AutoBuyFruit = v; if v then autoBuyFruit() end end})
MiscTab:AddButton({Name = "Store Current Fruit", Callback = function()
    pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit",
        LocalPlayer.Data.DevilFruit.Value) end)
end})
MiscTab:AddButton({Name = "Rejoin Server", Callback = function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer) end})
MiscTab:AddButton({Name = "Server Hop", Callback = function()
    local res = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId ..
        "/servers/Public?sortOrder=Asc&limit=100")
    local pages = HttpService:JSONDecode(res)
    for _, srv in pairs(pages.data) do
        if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
            break
        end
    end
end})

-- ════════ UI: SETTINGS TAB ════════
local SetTab = Window:MakeTab({Name = "💾 Settings", Icon = "rbxassetid://4483362458", PremiumOnly = false})
SetTab:AddButton({Name = "Destroy UI", Callback = function()
    for _, c in pairs(ESPConnections) do if c then c:Disconnect() end end
    if FarmConnection then FarmConnection:Disconnect() end
    Library:Destroy()
end})
SetTab:AddButton({Name = "Copy Job ID", Callback = function()
    if setclipboard then setclipboard(game.JobId) end end})

-- ════════ INIT ════════
Library:Init()
Library:MakeNotification({Name = "Blox Fruits Hub", Content = "Loaded. ⚡",
    Image = "rbxassetid://4483362458", Time = 5})

task.spawn(function()
    while true do
        task.wait(5)
        if Settings.AutoFarm and not FarmConnection then startAutoFarm() end
    end
end)