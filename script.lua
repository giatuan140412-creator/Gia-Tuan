-- COPY TỪ DÒNG NÀY ĐẾN HẾT
local Fluent = loadstring(game:HttpGet("https://github.com"))()

local function Svc(n)
    local ok, s = pcall(function() local r = game:GetService(n) return (type(cloneref)=="function") and cloneref(r) or r end)
    return ok and s or game:GetService(n)
end

local Players, RunService, TweenService, ReplicatedStorage, VirtualUser, TeleportService, VirtualInputManager =
    Svc("Players"), Svc("RunService"), Svc("TweenService"), Svc("ReplicatedStorage"), Svc("VirtualUser"), Svc("TeleportService"), Svc("VirtualInputManager")
local LP = Players.LocalPlayer

--// NHẬN DIỆN SEA HIỆN TẠI
local PlaceId = game.PlaceId
local World = (PlaceId == 2753915549 and 1) or (PlaceId == 4442272183 and 2) or (PlaceId == 7449423635 and 3) or 3

local Hub = {
    Running = true, Conns = {}, Tween = nil,
    Cfg = {
        -- 1. Farm
        FarmNear = false, FarmLevel = false, FarmBone = false, FarmKata = false,
        FarmMat = false, SelectedMat = "Scrap Metal",
        FarmBoss = false, SelectedBoss = "rip_indra True Form",
        FarmPirate = false, -- Đánh hải tặc tập kích (Castle on Sea)
        Weapon = "Melee", FarmDist = 14, TweenSpeed = 280, BringMobs = true, FastAttack = true,
        -- 5. ESP
        EspPlayer = false, EspFruit = false, EspChest = false,
        -- 6. Fruit & Raid
        AutoRandomFruit = false, AutoStoreFruit = false, AutoGrabAll = false,
        AutoRaid = false, SelectedChip = "Flame",
        -- 8. Cài đặt Script
        AutoHaki = true, AutoKen = false, AutoV3 = false, AutoV4 = false,
        WalkSpeed = 16, CustomSpeed = false,
        -- 9. Sự Kiện (Event)
        EventGift = false, EventCandy = false, EventAutoSpin = false
    }
}

local function GetChar() local c = LP.Character if not c then return nil, nil, nil end return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart") end
local function StopTw() if Hub.Tween then pcall(function() Hub.Tween:Cancel() end) Hub.Tween = nil end end

local function FlyTo(cf, cb)
    local _, hum, root = GetChar()
    if not root or not hum or hum.Health <= 0 then return end
    StopTw()
    local d = (cf.Position - root.Position).Magnitude
    if d < 6 then root.CFrame = cf if cb then cb() end return end
    local t = TweenService:Create(root, TweenInfo.new(math.clamp(d / Hub.Cfg.TweenSpeed, 0.1, 35), Enum.EasingStyle.Linear), {CFrame = cf})
    Hub.Tween = t t:Play()
    local cn cn = t.Completed:Connect(function(st)
        if cn then cn:Disconnect() end
        if Hub.Tween == t then Hub.Tween = nil end
        if st == Enum.PlaybackState.Completed and cb then cb() end
    end)
end

--// HỆ THỐNG ĐÁNH NHANH & TUNG CHIÊU (MELEE / SWORD / FRUIT / GUN)
local NetAtk, NetHit = nil, nil
pcall(function()
    local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
    if net then NetAtk = net:FindFirstChild("RE/RegisterAttack") NetHit = net:FindFirstChild("RE/RegisterHit") end
end)

local function UseSkills()
    if Hub.Cfg.Weapon == "Blox Fruit" or Hub.Cfg.Weapon == "Gun" then
        for _, key in ipairs({"Z", "X", "C"}) do
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[key], false, game)
                task.wait(0.03)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[key], false, game)
            end)
        end
    end
end

local function PerformAttack(mob)
    local char, _, root = GetChar() if not char or not root then return end
    local tool = char:FindFirstChildOfClass("Tool") if not tool then return end
    pcall(function() tool:Activate() end)
    if NetAtk and NetHit and mob then
        pcall(function()
            local mr = mob:FindFirstChild("HumanoidRootPart") or mob:FindFirstChild("Head")
            if mr then
                NetAtk:FireServer(0)
                local hits = {}
                for _, m in ipairs(workspace.Enemies:GetChildren()) do
                    local r, h = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
                    if r and h and h.Health > 0 and (r.Position - root.Position).Magnitude <= 65 then table.insert(hits, {m, r}) end
                end
                if #hits > 0 then NetHit:FireServer(mr, hits) end
            end
        end)
    end
    UseSkills()
    pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton1(Vector2.new(999, 500)) end)
end

local function EquipWeapon()
    local char, hum = GetChar() if not char or not hum then return end
    local cur = char:FindFirstChildOfClass("Tool") if cur and cur.ToolTip == Hub.Cfg.Weapon then return end
    for _, t in ipairs(LP.Backpack:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == Hub.Cfg.Weapon then pcall(function() hum:EquipTool(t) end) break end
    end
end

local function BringMobs(tg)
    if not Hub.Cfg.BringMobs or not tg then return end
    local tr = tg:FindFirstChild("HumanoidRootPart") if not tr then return end
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        if m ~= tg and m.Name == tg.Name then
            local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
            if mh and mr and mh.Health > 0 and (mr.Position - tr.Position).Magnitude <= 250 then
                pcall(function() mr.CFrame = tr.CFrame mr.CanCollide = false mr.AssemblyLinearVelocity = Vector3.zero mh.WalkSpeed = 0 end)
            end
        end
    end
end

local function FindMobByName(nameList)
    local _, _, root = GetChar() if not root then return nil end
    local best, minD = nil, math.huge
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
        if mh and mr and mh.Health > 0 then
            local matched = (#nameList == 0)
            for _, kw in ipairs(nameList) do
                if m.Name:lower():find(kw:lower(), 1, true) then matched = true break end
            end
            if matched then
                local d = (mr.Position - root.Position).Magnitude
                if d < minD then minD, best = d, m end
            end
        end
    end
    return best
end

--// DỮ LIỆU ĐẢO THEO TỪNG SEA (KHÔNG GỘP)
local SeaIslands = {
    [1] = {
        ["Đảo Khởi Đầu (Pirate)"] = Vector3.new(1041, 16, 1425), ["Đảo Khỉ (Jungle)"] = Vector3.new(-1612, 36, 149),
        ["Làng Hải Tặc"] = Vector3.new(-1141, 4, 3826), ["Sa Mạc (Desert)"] = Vector3.new(944, 20, 4373),
        ["Đảo Tuyết (Frozen)"] = Vector3.new(1198, 27, -1211), ["Tổng Bộ Hải Quân"] = Vector3.new(-4855, 20, 4262),
        ["Đảo Trời (Skylands)"] = Vector3.new(-4970, 717, -2622), ["Nhà Tù (Prison)"] = Vector3.new(4854, 5, 740),
        ["Đảo Dung Nham (Magma)"] = Vector3.new(-5231, 8, 8467), ["Thành Phố Dưới Nước"] = Vector3.new(61163, 11, 1819)
    },
    [2] = {
        ["Vương Quốc Hoa Hồng (Cafe)"] = Vector3.new(-385, 73, 297), ["Khu Vực Xanh (Green Zone)"] = Vector3.new(-2448, 73, -3210),
        ["Nghĩa Địa (Graveyard)"] = Vector3.new(-5411, 48, -721), ["Núi Tuyết (Snow Mountain)"] = Vector3.new(548, 401, -5372),
        ["Đảo Nóng Lạnh (Hot & Cold)"] = Vector3.new(-5924, 15, -5097), ["Lâu Đài Băng (Ice Castle)"] = Vector3.new(5448, 28, -6219),
        ["Đảo Đầu Lâu (Forgotten)"] = Vector3.new(-3032, 317, -10075)
    },
    [3] = {
        ["Cảng Thành Phố (Port Town)"] = Vector3.new(-290, 44, 5368), ["Đảo Hydra (Hydra Island)"] = Vector3.new(5229, 603, 345),
        ["Cây Đại Thụ (Great Tree)"] = Vector3.new(2251, 25, -6473), ["Đảo Rùa (Floating Turtle)"] = Vector3.new(-13274, 332, -7769),
        ["Lâu Đài Trên Biển (Castle)"] = Vector3.new(-5075, 314, -3150), ["Đảo Xương (Haunted Castle)"] = Vector3.new(-9515, 142, 5535),
        ["Đảo Bánh (Sea of Treats)"] = Vector3.new(-2092, 38, -10185), ["Đảo Kẹo Ngọt (Event)"] = Vector3.new(-1060, 65, -14250),
        ["Đảo Tiki (Tiki Outpost)"] = Vector3.new(-16220, 9, 439)
    }
}

--// BẢNG NGUYÊN LIỆU & BÃI FARM TƯƠNG ỨNG
local MaterialData = {
    ["Scrap Metal (Sắt Vụn)"] = {Mobs = {"Pirate", "Brute", "Mercenary"}, Pos = Vector3.new(-1141, 15, 3826)},
    ["Leather (Da Thú)"] = {Mobs = {"Pirate", "Brute", "Forest Pirate"}, Pos = Vector3.new(-13274, 332, -7769)},
    ["Angel Wings (Cánh Thiên Thần)"] = {Mobs = {"God's Guard", "Shanda", "Royal Squad"}, Pos = Vector3.new(-4970, 717, -2622)},
    ["Magma Ore (Quặng Dung Nham)"] = {Mobs = {"Military Soldier", "Military Spy", "Magma Ninja"}, Pos = Vector3.new(-5231, 8, 8467)},
    ["Fish Tail (Đuôi Cá)"] = {Mobs = {"Fishman Warrior", "Fishman Commando", "Fishman Captain"}, Pos = Vector3.new(61163, 11, 1819)},
    ["Mystic Droplet (Giọt Nước Huyền Bí)"] = {Mobs = {"Water Fighter", "Sea Soldier"}, Pos = Vector3.new(-3350, 280, -10500)},
    ["Vampire Fang (Nanh Ma Cà Rồng)"] = {Mobs = {"Vampire"}, Pos = Vector3.new(-6030, 10, -1300)},
    ["Radioactive Material (Phóng Xạ)"] = {Mobs = {"Factory Staff"}, Pos = Vector3.new(-500, 73, -50)},
    ["Ectoplasm (Linh Hồn)"] = {Mobs = {"Ship Deckhand", "Ship Engineer", "Ship Steward"}, Pos = Vector3.new(911, 125, 33150)},
    ["Demonic Wisp (Lửa Ma Quái)"] = {Mobs = {"Demonic Soul"}, Pos = Vector3.new(-9515, 142, 5535)},
    ["Conjured Cocoa (Ca Cao)"] = {Mobs = {"Cocoa Warrior", "Chocolate Bar Battler"}, Pos = Vector3.new(200, 25, -12200)},
    ["Dragon Scale (Vảy Rồng)"] = {Mobs = {"Dragon Crew Warrior", "Dragon Crew Archer"}, Pos = Vector3.new(6600, 380, -700)},
    ["Gunpowder (Thuốc Súng)"] = {Mobs = {"Pistol Billionaire"}, Pos = Vector3.new(-400, 75, 5800)},
    ["Mini Tusk (Ngà Voi Nhỏ)"] = {Mobs = {"Mythological Pirate"}, Pos = Vector3.new(-13500, 470, -6900)},
}

--// BẢNG TOÀN BỘ BOSS TRONG GAME
local BossList = {
    -- Sea 1
"The Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Saber Expert",
-- Sea 2
"Diamond", "Jeremy", "Fajita", "Don Swan", "Smoke Admiral", "Cursed Captain", "Darkbeard", "Order", "Awakened Ice Admiral", "Tide Keeper",
-- Sea 3
"Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma", "Soul Reaper", "Cake Prince", "Dough King", "rip_indra True Form", "Tyrant of the Skies"
}
--// VÒNG LẶP HỖ TRỢ (HAKI, TỘC V3/V4, NOCLIP, AFK)
table.insert(Hub.Conns, RunService.Stepped:Connect(function()
if not Hub.Running then return end
local c, hum = GetChar()
if c and hum then
if Hub.Cfg.CustomSpeed then hum.WalkSpeed = Hub.Cfg.WalkSpeed end
if Hub.Cfg.FarmNear or Hub.Cfg.FarmLevel or Hub.Cfg.FarmBone or Hub.Cfg.FarmKata or Hub.Cfg.FarmMat or Hub.Cfg.FarmBoss or Hub.Cfg.FarmPirate or Hub.Cfg.AutoGrabAll or Hub.Cfg.AutoRaid or Hub.Cfg.EventGift or Hub.Cfg.EventCandy or Hub.Tween ~= nil then
for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end
end
end
end))
table.insert(Hub.Conns, LP.Idled:Connect(function() pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end) end))
-- Tự bật Haki, Tộc V3, V4
task.spawn(function()
while Hub.Running do
local c = LP.Character
if c then
if Hub.Cfg.AutoHaki and not c:FindFirstChild("HasBuso") then pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso") end) end
if Hub.Cfg.AutoKen then pcall(function() ReplicatedStorage.Remotes.CommE:FireServer("Ken", true) end) end
if Hub.Cfg.AutoV3 then pcall(function() ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility") end) end
if Hub.Cfg.AutoV4 then
pcall(function()
local aw = LP.Backpack:FindFirstChild("Awakening") or c:FindFirstChild("Awakening")
if aw then
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
task.wait(0.05)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
end
end)
end
end
task.wait(1)
end
end)
--// VÒNG LẶP FARM CHÍNH TỔNG HỢP
task.spawn(function()
while Hub.Running do
local _, hum, root = GetChar()
if hum and root and hum.Health > 0 then
-- Nhặt quà sự kiện
if Hub.Cfg.EventGift then
local g = nil for _, o in ipairs(workspace:GetDescendants()) do if o:IsA("BasePart") and (o.Name:lower():find("present") or o.Name:lower():find("gift")) then g = o break end end
if g then FlyTo(g.CFrame) task.wait(0.3) continue end
end
-- Tự động nhặt tất cả (Trái ác quỷ + Rương trên map)
if Hub.Cfg.AutoGrabAll then
local item = nil
for _, o in ipairs(workspace:GetChildren()) do
if o:IsA("Tool") or (o:IsA("Model") and o.Name:find("Fruit")) then
item = o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart") break
end
end
if not item then
local minD = math.huge
for _, o in ipairs(workspace:GetDescendants()) do
if o:IsA("BasePart") and o.Name:find("Chest") and o:FindFirstChild("TouchInterest") then
local d = (o.Position - root.Position).Magnitude
if d < minD then minD, item = d, o end
end
end
end
if item then FlyTo(item.CFrame) task.wait(0.25) continue end
end
-- Xác định mục tiêu quái theo chế độ đang bật
local target = nil
if Hub.Cfg.EventCandy then
target = FindMobByName({"Candy", "Cookie", "Snow"}) or FindMobByName({})
elseif Hub.Cfg.FarmPirate then
if (Vector3.new(-5075, 314, -3150) - root.Position).Magnitude > 1500 then
FlyTo(CFrame.new(-5075, 314, -3150)) task.wait(0.5) continue
end
target = FindMobByName({"Galley", "Raider", "Pirate"}) or FindMobByName({})
elseif Hub.Cfg.FarmKata then
target = FindMobByName({"Cake Prince", "Dough King", "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker"})
if not target then FlyTo(CFrame.new(-2092, 70, -12150)) task.wait(0.5) continue end
elseif Hub.Cfg.FarmBone then
target = FindMobByName({"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"})
if not target then FlyTo(CFrame.new(-9515, 160, 5535)) task.wait(0.5) continue end
elseif Hub.Cfg.FarmMat then
local mInfo = MaterialData[Hub.Cfg.SelectedMat]
if mInfo then
target = FindMobByName(mInfo.Mobs)
if not target then FlyTo(CFrame.new(mInfo.Pos)) task.wait(0.5) continue end
end
elseif Hub.Cfg.FarmBoss then
target = FindMobByName({Hub.Cfg.SelectedBoss})
elseif Hub.Cfg.FarmNear or Hub.Cfg.FarmLevel then
target = FindMobByName({})
end
if target then
local mr, mh = target:FindFirstChild("HumanoidRootPart"), target:FindFirstChildOfClass("Humanoid")
if mr and mh and mh.Health > 0 then
EquipWeapon()
BringMobs(target)
local cf = CFrame.new(mr.Position + Vector3.new(0, Hub.Cfg.FarmDist, 0)) * CFrame.Angles(math.rad(-90), 0, 0)
if (cf.Position - root.Position).Magnitude > 28 then
FlyTo(cf)
else
StopTw()
root.CFrame = cf
root.AssemblyLinearVelocity = Vector3.zero
if Hub.Cfg.FastAttack then PerformAttack(target) end
end
end
end
end
task.wait(0.1)
end
end)
--// VÒNG LẶP FRUIT & SỰ KIỆN TỰ ĐỘNG
task.spawn(function()
while Hub.Running do
if Hub.Cfg.AutoRandomFruit then
pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Cousin", "Buy") end)
end
if Hub.Cfg.AutoStoreFruit then
pcall(function()
for , item in ipairs(LP.Backpack:GetChildren()) do
if item:IsA("Tool") and item.Name:find("Fruit") then
local fName = item:GetAttribute("OriginalName") or item.Name
ReplicatedStorage.Remotes.CommF:InvokeServer("StoreFruit", fName, item)
end
end
end)
end
if Hub.Cfg.EventAutoSpin then
pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Candies", "Check") end)
end
task.wait(1.5)
end
end)
--// HỆ THỐNG ESP
local EspFolder = Instance.new("Folder") EspFolder.Name = "CdevESP"
pcall(function() EspFolder.Parent = (type(gethui)=="function" and gethui()) or Svc("CoreGui") end)
task.spawn(function()
while Hub.Running do
EspFolder:ClearAllChildren()
if Hub.Cfg.EspPlayer then
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LP and p.Character then
local hl = Instance.new("Highlight", EspFolder) hl.Adornee = p.Character hl.FillColor = Color3.fromRGB(255, 65, 65)
end
end
end
if Hub.Cfg.EspFruit then
for _, o in ipairs(workspace:GetChildren()) do
if o:IsA("Tool") or (o:IsA("Model") and o.Name:find("Fruit")) then
local hl = Instance.new("Highlight", EspFolder) hl.Adornee = o hl.FillColor = Color3.fromRGB(255, 220, 40)
end
end
end
if Hub.Cfg.EspChest then
for _, o in ipairs(workspace:GetDescendants()) do
if o:IsA("BasePart") and o.Name:find("Chest") and o:FindFirstChild("TouchInterest") then
local hl = Instance.new("Highlight", EspFolder) hl.Adornee = o hl.FillColor = Color3.fromRGB(60, 230, 120)
end
end
end
task.wait(2)
end
end)
--// =========================================================================
--// GIAO DIỆN FLUENT UI ĐẦY ĐỦ 9 PHÂN MỤC (CHUẨN REALKID HUB)
--// =========================================================================
local Window = Fluent:CreateWindow({
Title = "CDEV HUB | Blox Fruits [Sea " .. World .. "]",
SubTitle = "Full Chức Năng • Tiếng Việt",
TabWidth = 135,
Size = UDim2.fromOffset(510, 325),
Acrylic = false,
Theme = "Darker",
MinimizeKey = Enum.KeyCode.LeftControl
})
local ToggleGui = Instance.new("ScreenGui", (type(gethui)=="function" and gethui()) or Svc("CoreGui"))
local ToggleBtn = Instance.new("ImageButton", ToggleGui)
ToggleBtn.Size = UDim2.fromOffset(48, 48) ToggleBtn.Position = UDim2.new(0, 15, 0.25, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(18, 20, 28) ToggleBtn.Image = "rbxassetid://6031094678"
ToggleBtn.Active = true ToggleBtn.Draggable = true
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 14)
local tStroke = Instance.new("UIStroke", ToggleBtn) tStroke.Color = Color3.fromRGB(0, 175, 255) tStroke.Thickness = 1.8
ToggleBtn.MouseButton1Click:Connect(function() Window:Minimize() end)
local Tabs = {
Farm = Window:AddTab({ Title = "1. Farm Chính", Icon = "swords" }),
Tele = Window:AddTab({ Title = "2. Di Chuyển", Icon = "map-pin" }),
SubFarm = Window:AddTab({ Title = "3. Farm Phụ", Icon = "shield" }),
Items = Window:AddTab({ Title = "4. Vật Phẩm", Icon = "sword" }),
Esp = Window:AddTab({ Title = "5. ESP Map", Icon = "eye" }),
Fruit = Window:AddTab({ Title = "6. Trái & Raid", Icon = "apple" }),
Perf = Window:AddTab({ Title = "7. Đồ Họa", Icon = "cpu" }),
Cfg = Window:AddTab({ Title = "8. Cài Đặt", Icon = "settings" }),
Event = Window:AddTab({ Title = "9. Sự Kiện", Icon = "gift" })
}
-- TAB 1: FARM CHÍNH (XUNG QUANH, NGUYÊN LIỆU, BOSS, XƯƠNG, LEVEL, KATAKURI)
Tabs.Farm:AddDropdown("Wpn", { Title = "Chọn Vũ Khí Farm", Values = {"Melee", "Sword", "Blox Fruit", "Gun"}, Default = "Melee", Callback = function(v) Hub.Cfg.Weapon = v end })
Tabs.Farm:AddToggle("FNear", { Title = "Farm Quái Xung Quanh", Default = false, Callback = function(v) Hub.Cfg.FarmNear = v if not v then StopTw() end end })
Tabs.Farm:AddToggle("FLvl", { Title = "Farm Level (Cày Cấp)", Default = false, Callback = function(v) Hub.Cfg.FarmLevel = v if not v then StopTw() end end })
Tabs.Farm:AddToggle("FBone", { Title = "Farm Xương (Haunted Castle)", Default = false, Callback = function(v) Hub.Cfg.FarmBone = v if not v then StopTw() end end })
Tabs.Farm:AddToggle("FKata", { Title = "Farm Katakuri / Cake Prince", Default = false, Callback = function(v) Hub.Cfg.FarmKata = v if not v then StopTw() end end })
local MatNames = {} for k, _ in pairs(MaterialData) do table.insert(MatNames, k) end table.sort(MatNames)
Tabs.Farm:AddDropdown("MatDrop", { Title = "Chọn Nguyên Liệu Cần Farm", Values = MatNames, Default = MatNames[1], Callback = function(v) Hub.Cfg.SelectedMat = v end })
Tabs.Farm:AddToggle("FMat", { Title = "Bắt Đầu Farm Nguyên Liệu Đã Chọn", Default = false, Callback = function(v) Hub.Cfg.FarmMat = v if not v then StopTw() end end })
Tabs.Farm:AddDropdown("BossDrop", { Title = "Chọn Boss Muốn Săn", Values = BossList, Default = "rip_indra True Form", Callback = function(v) Hub.Cfg.SelectedBoss = v end })
Tabs.Farm:AddToggle("FBoss", { Title = "Bắt Đầu Săn Boss Đã Chọn", Default = false, Callback = function(v) Hub.Cfg.FarmBoss = v if not v then StopTw() end end })
-- TAB 2: DI CHUYỂN (CHỈ HIỆN ĐẢO CỦA SEA HIỆN TẠI)
local CurrentSeaMap = SeaIslands[World] or SeaIslands[3]
local CurrentIslNames = {} for k, _ in pairs(CurrentSeaMap) do table.insert(CurrentIslNames, k) end table.sort(CurrentIslNames)
local SelIsl = CurrentIslNames[1]
Tabs.Tele:AddDropdown("IslDrop", { Title = "Chọn Đảo (Chỉ Sea " .. World .. ")", Values = CurrentIslNames, Default = SelIsl, Callback = function(v) SelIsl = v end })
Tabs.Tele:AddButton({ Title = "Bay Tới Đảo Đã Chọn", Callback = function() if CurrentSeaMap[SelIsl] then FlyTo(CFrame.new(CurrentSeaMap[SelIsl])) end end })
Tabs.Tele:AddButton({ Title = "Dừng Bay Khẩn Cấp", Callback = function() StopTw() end })
-- TAB 3: FARM PHỤ (HẢI TẶC TẬP KÍCH, ĐỔI XƯƠNG...)
Tabs.SubFarm:AddToggle("FPirate", { Title = "Auto Đánh Hải Tặc Tập Kích (Castle)", Default = false, Callback = function(v) Hub.Cfg.FarmPirate = v if not v then StopTw() end end })
Tabs.SubFarm:AddButton({ Title = "Đổi Xương Ngẫu Nhiên (Death King)", Callback = function() pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1) end) end })
Tabs.SubFarm:AddButton({ Title = "Triệu Hồi Cake Prince", Callback = function() pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("CakePrinceSpawner") end) end })
-- TAB 4: VẬT PHẨM NỔI BẬT (KIẾM, SÚNG, MELEE)
Tabs.Items:AddButton({ Title = "Mua Võ Godhuman (Nếu Đủ ĐK)", Callback = function() pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyGodhuman") end) end })
Tabs.Items:AddButton({ Title = "Mua Võ Sharkman Karate", Callback = function() pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("BuySharkmanKarate") end) end })
Tabs.Items:AddButton({ Title = "Mua Võ Electric Claw", Callback = function() pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyElectricClaw") end) end })
Tabs.Items:AddButton({ Title = "Mua Võ Dragon Talon", Callback = function() pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyDragonTalon") end) end })
Tabs.Items:AddButton({ Title = "Mở Cửa Lấy Kiếm Saber (Sea 1)", Callback = function() FlyTo(CFrame.new(-1405, 30, 10)) end })
Tabs.Items:AddButton({ Title = "Bay Tới Đền Lấy Yama / Tushita", Callback = function() FlyTo(CFrame.new(5229, 603, 345)) end })
Tabs.Items:AddButton({ Title = "Bay Tới NPC Chế Tạo Soul Guitar", Callback = function() FlyTo(CFrame.new(-9680, 6, 6340)) end })
-- TAB 5: ESP TRÊN MAP
Tabs.Esp:AddToggle("EspPlr", { Title = "ESP Người Chơi (Đỏ)", Default = false, Callback = function(v) Hub.Cfg.EspPlayer = v end })
Tabs.Esp:AddToggle("EspFrt", { Title = "ESP Trái Ác Quỷ (Vàng)", Default = false, Callback = function(v) Hub.Cfg.EspFruit = v end })
Tabs.Esp:AddToggle("EspChs", { Title = "ESP Rương Tiền (Xanh Lá)", Default = false, Callback = function(v) Hub.Cfg.EspChest = v end })
-- TAB 6: FRUIT & RAID
Tabs.Fruit:AddToggle("AutoRand", { Title = "Tự Động Mua Trái Ngẫu Nhiên (Random)", Default = false, Callback = function(v) Hub.Cfg.AutoRandom
