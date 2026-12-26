local Hub = {Running = true, Conns = {}, Tween = nil, Config = {AutoFarm = false, BringMobs = true, AutoHaki = true, FastAttack = true, Weapon = "Melee", TweenSpeed = 280, AutoStats = false, StatMelee = true, StatDefense = true, StatSword = false, StatFruit = false, AutoEvent = false}}

local function GetSvc(n) local ok, s = pcall(function() local r = game:GetService(n) return (type(cloneref)=="function") and cloneref(r) or r end) return ok and s or game:GetService(n) end
local Players, RunService, TweenService, ReplicatedStorage, VirtualUser = GetSvc("Players"), GetSvc("RunService"), GetSvc("TweenService"), GetSvc("ReplicatedStorage"), GetSvc("VirtualUser")
local LP = Players.LocalPlayer

local function GetSafeGui()
    if type(gethui)=="function" then local ok, h = pcall(gethui) if ok and h then return h end end
    local core = GetSvc("CoreGui")
    local ok = pcall(function() local t = Instance.new("Folder", core) t:Destroy() end)
    return ok and core or LP:WaitForChild("PlayerGui")
end

local StatusText = function(_) end
local function GetChar() local c = LP.Character if not c then return nil, nil, nil end return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart") end
local function StopTween() if Hub.Tween then pcall(function() Hub.Tween:Cancel() end) Hub.Tween = nil end end

local function FlyTo(targetCF, cb)
    local _, hum, root = GetChar()
    if not root or not hum or hum.Health <= 0 then return end
    StopTween()
    local dist = (targetCF.Position - root.Position).Magnitude
    if dist < 6 then root.CFrame = targetCF if cb then cb() end return end
    local t = TweenService:Create(root, TweenInfo.new(math.clamp(dist / Hub.Config.TweenSpeed, 0.1, 35), Enum.EasingStyle.Linear), {CFrame = targetCF})
    Hub.Tween = t t:Play()
    local c c = t.Completed:Connect(function(st) if c then c:Disconnect() end if Hub.Tween == t then Hub.Tween = nil end if st == Enum.PlaybackState.Completed and cb then cb() end end)
end

local function CheckHaki() if Hub.Config.AutoHaki and LP.Character and not LP.Character:FindFirstChild("HasBuso") then pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso") end) end end
local function EquipWeapon()
    local char, hum = GetChar() if not char or not hum then return end
    local cur = char:FindFirstChildOfClass("Tool") if cur and cur.ToolTip == Hub.Config.Weapon then return end
    for _, tool in ipairs(LP.Backpack:GetChildren()) do if tool:IsA("Tool") and tool.ToolTip == Hub.Config.Weapon then pcall(function() hum:EquipTool(tool) end) break end end
end

local function BringNearbyMobs(targetMob)
    if not Hub.Config.BringMobs or not targetMob then return end
    local tRoot = targetMob:FindFirstChild("HumanoidRootPart") if not tRoot then return end
    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        if mob ~= targetMob and mob.Name == targetMob.Name then
            local mHum, mRoot = mob:FindFirstChildOfClass("Humanoid"), mob:FindFirstChild("HumanoidRootPart")
            if mHum and mRoot and mHum.Health > 0 and (mRoot.Position - tRoot.Position).Magnitude <= 220 then
                pcall(function() mRoot.CFrame = tRoot.CFrame mRoot.CanCollide = false mRoot.AssemblyLinearVelocity = Vector3.zero mHum.WalkSpeed = 0 end)
            end
        end
    end
end

local function GetNearestMob()
    local _, _, root = GetChar() if not root then return nil end
    local best, dist = nil, math.huge
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        local h, r = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
        if h and r and h.Health > 0 then local d = (r.Position - root.Position).Magnitude if d < dist then dist, best = d, m end end
    end
    return best
end

local AttackCtrl = nil
pcall(function() local cf = LP.PlayerScripts:FindFirstChild("CombatFramework") if cf and type(debug)=="table" and type(debug.getupvalues)=="function" then AttackCtrl = debug.getupvalues(require(cf))[2] end end)

local function DoAttack()
    local ok = false
    if AttackCtrl and AttackCtrl.activeController then
        pcall(function() local ac = AttackCtrl.activeController ac.timeToNextAttack = 0 ac.hitboxMagnitude = 65 ac.increment = 3 ac:attack() ok = true end)
    end
    if not ok then pcall(function() VirtualUser:CaptureController() VirtualUser:Button1Down(Vector2.new(999, 500)) end) end
end

table.insert(Hub.Conns, RunService.Stepped:Connect(function()
    if Hub.Running and (Hub.Config.AutoFarm or Hub.Config.AutoEvent or Hub.Tween ~= nil) and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end
    end
end))

task.spawn(function() while Hub.Running do if (Hub.Config.AutoFarm or Hub.Config.AutoEvent) and Hub.Config.FastAttack then DoAttack() end task.wait(0.12) end end)

task.spawn(function()
    while Hub.Running do
        if Hub.Config.AutoFarm then
            local _, hum, root = GetChar()
            if hum and root and hum.Health > 0 then
                CheckHaki()
                local mob = GetNearestMob()
                if mob then
                    local mRoot, mHum = mob:FindFirstChild("HumanoidRootPart"), mob:FindFirstChildOfClass("Humanoid")
                    if mRoot and mHum and mHum.Health > 0 then
                        EquipWeapon() BringNearbyMobs(mob)
                        local farmCF = CFrame.new(mRoot.Position + Vector3.new(0, 14, 0)) * CFrame.Angles(math.rad(-90), 0, 0)
                        if (farmCF.Position - root.Position).Magnitude > 25 then StatusText("Đang bay tới: " .. mob.Name) FlyTo(farmCF)
                        else StopTween() root.CFrame = farmCF root.AssemblyLinearVelocity = Vector3.zero StatusText("Đang đánh & gom: " .. mob.Name) end
                    end
                else StatusText("Đang tìm quái xung quanh...") end
            end
        end
        task.wait(0.15)
    end
end)

task.spawn(function()
    while Hub.Running do
        if Hub.Config.AutoStats then
            pcall(function()
                local pts = LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Points")
                if pts and pts.Value > 0 then
                    local r = ReplicatedStorage.Remotes.CommF_
                    if Hub.Config.StatMelee then r:InvokeServer("AddPoint", "Melee", 1) end
                    if Hub.Config.StatDefense then r:InvokeServer("AddPoint", "Defense", 1) end
                    if Hub.Config.StatSword then r:InvokeServer("AddPoint", "Sword", 1) end
                    if Hub.Config.StatFruit then r:InvokeServer("AddPoint", "Demon Fruit", 1) end
                end
            end)
        end
        task.wait(0.5)
    end
end)

task.spawn(function() while Hub.Running do if Hub.Config.AutoEvent then StatusText("Đang chạy chế độ Sự Kiện...") end task.wait(0.3) end end)

local Islands = {
    {"[S1] Đảo Khởi Đầu", Vector3.new(1041, 16, 1425)}, {"[S1] Đảo Khỉ", Vector3.new(-1612, 36, 149)},
    {"[S1] Sa Mạc", Vector3.new(944, 20, 4373)}, {"[S1] Đảo Tuyết", Vector3.new(1198, 27, -1211)},
    {"[S1] Tổng Bộ Hải Quân", Vector3.new(-4855, 20, 4262)}, {"[S1] Đảo Trời", Vector3.new(-4970, 717, -2622)},
    {"[S1] Nhà Tù", Vector3.new(4854, 5, 740)}, {"[S1] Đảo Dung Nham", Vector3.new(-5231, 8, 8467)},
    {"[S2] Vương Quốc Hoa Hồng", Vector3.new(-385, 73, 297)}, {"[S2] Khu Vực Xanh", Vector3.new(-2448, 73, -3210)},
    {"[S2] Nghĩa Địa", Vector3.new(-5411, 48, -721)}, {"[S2] Đảo Nóng Lạnh", Vector3.new(-5924, 15, -5097)},
    {"[S3] Cảng Thành Phố", Vector3.new(-290, 44, 5368)}, {"[S3] Đảo Hydra", Vector3.new(5229, 603, 345)},
    {"[S3] Lâu Đài Trên Biển", Vector3.new(-5075, 314, -3150)}, {"[S3] Đảo Bánh", Vector3.new(-2092, 38, -10185)}
}

local function BuildHubUI()
    local parent = GetSafeGui()
    if parent:FindFirstChild("CustomVNHub") then parent.CustomVNHub:Destroy() end
    local sg = Instance.new("ScreenGui", parent) sg.Name = "CustomVNHub" sg.ResetOnSpawn = false

    local ToggleIcon = Instance.new("TextButton", sg)
    ToggleIcon.Size = UDim2.new(0, 44, 0, 44) ToggleIcon.Position = UDim2.new(0, 15, 0.35, 0) ToggleIcon.BackgroundColor3 = Color3.fromRGB(30, 110, 230)
    ToggleIcon.Text = "HUB" ToggleIcon.TextColor3 = Color3.new(1, 1, 1) ToggleIcon.Font = Enum.Font.GothamBold ToggleIcon.TextSize = 13 ToggleIcon.Active = true ToggleIcon.Draggable = true
    Instance.new("UICorner", ToggleIcon).CornerRadius = UDim.new(1, 0)

    local Main = Instance.new("Frame", sg)
    Main.Size = UDim2.new(0, 380, 0, 250) Main.Position = UDim2.new(0.5, -190, 0.5, -125) Main.BackgroundColor3 = Color3.fromRGB(18, 20, 26) Main.Active = true Main.Draggable = true
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke", Main) stroke.Color = Color3.fromRGB(50, 110, 220) stroke.Thickness = 1.2
    ToggleIcon.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

    local Header = Instance.new("Frame", Main) Header.Size = UDim2.new(1, 0, 0, 32) Header.BackgroundColor3 = Color3.fromRGB(26, 30, 40) Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)
    local Title = Instance.new("TextLabel", Header) Title.Size = UDim2.new(1, -90, 1, 0) Title.Position = UDim2.new(0, 10, 0, 0) Title.BackgroundTransparency = 1 Title.Text = "CDEV HUB • Blox Fruits Tiếng Việt" Title.TextColor3 = Color3.fromRGB(240, 245, 255) Title.Font = Enum.Font.GothamBold Title.TextSize = 12 Title.TextXAlignment = Enum.TextXAlignment.Left

    local StopAllBtn = Instance.new("TextButton", Header) StopAllBtn.Size = UDim2.new(0, 50, 0, 22) StopAllBtn.Position = UDim2.new(1, -82, 0, 5) StopAllBtn.BackgroundColor3 = Color3.fromRGB(210, 55, 55) StopAllBtn.Text = "DỪNG" StopAllBtn.TextColor3 = Color3.new(1, 1, 1) StopAllBtn.Font = Enum.Font.GothamBold StopAllBtn.TextSize = 11 Instance.new("UICorner", StopAllBtn).CornerRadius = UDim.new(0, 5)
  local CloseBtn = Instance.new("TextButton", Header) CloseBtn.Size = UDim2.new(0, 24, 0, 22) CloseBtn.Position = UDim2.new(1, -28, 0, 5) CloseBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 65) CloseBtn.Text = "X" CloseBtn.TextColor3 = Color3.new(1, 1, 1) CloseBtn.Font = Enum.Font.GothamBold CloseBtn.TextSize = 11 Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)
local StatusBar = Instance.new("TextLabel", Main) StatusBar.Size = UDim2.new(1, -16, 0, 20) StatusBar.Position = UDim2.new(0, 8, 1, -24) StatusBar.BackgroundColor3 = Color3.fromRGB(12, 14, 18) StatusBar.Text = "Trạng thái: Sẵn sàng chiến!" StatusBar.TextColor3 = Color3.fromRGB(90, 210, 130) StatusBar.Font = Enum.Font.GothamSemibold StatusBar.TextSize = 11 Instance.new("UICorner", StatusBar).CornerRadius = UDim.new(0, 5)
StatusText = function(t) StatusBar.Text = "Trạng thái: " .. tostring(t) end
local TabList = Instance.new("Frame", Main) TabList.Size = UDim2.new(0, 95, 1, -64) TabList.Position = UDim2.new(0, 8, 0, 36) TabList.BackgroundColor3 = Color3.fromRGB(24, 27, 36) Instance.new("UICorner", TabList).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", TabList).Padding = UDim.new(0, 4)
local tPad = Instance.new("UIPadding", TabList) tPad.PaddingTop = UDim.new(0, 6) tPad.PaddingLeft = UDim.new(0, 5) tPad.PaddingRight = UDim.new(0, 5)
local ContentHolder = Instance.new("Frame", Main) ContentHolder.Size = UDim2.new(1, -116, 1, -64) ContentHolder.Position = UDim2.new(0, 108, 0, 36) ContentHolder.BackgroundColor3 = Color3.fromRGB(24, 27, 36) Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 8)
local Pages, TabBtns = {}, {}
local function CreatePage(name)
local btn = Instance.new("TextButton", TabList) btn.Size = UDim2.new(1, 0, 0, 30) btn.BackgroundColor3 = Color3.fromRGB(34, 38, 50) btn.Text = name btn.TextColor3 = Color3.fromRGB(200, 205, 220) btn.Font = Enum.Font.GothamBold btn.TextSize = 11 Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
local page = Instance.new("ScrollingFrame", ContentHolder) page.Size = UDim2.new(1, -10, 1, -10) page.Position = UDim2.new(0, 5, 0, 5) page.BackgroundTransparency = 1 page.BorderSizePixel = 0 page.ScrollBarThickness = 4 page.Visible = false page.AutomaticCanvasSize = Enum.AutomaticSize.Y
Instance.new("UIListLayout", page).Padding = UDim.new(0, 5)
btn.MouseButton1Click:Connect(function()
for _, p in pairs(Pages) do p.Visible = false end
for _, b in pairs(TabBtns) do b.BackgroundColor3 = Color3.fromRGB(34, 38, 50) b.TextColor3 = Color3.fromRGB(200, 205, 220) end
page.Visible = true btn.BackgroundColor3 = Color3.fromRGB(45, 115, 230) btn.TextColor3 = Color3.new(1, 1, 1)
end)
table.insert(Pages, page) table.insert(TabBtns, btn) return page, btn
end
local function AddToggle(page, label, def, cb)
local st = def
local b = Instance.new("TextButton", page) b.Size = UDim2.new(1, -4, 0, 28) b.BackgroundColor3 = st and Color3.fromRGB(40, 165, 95) or Color3.fromRGB(36, 40, 52) b.Text = label .. ": " .. (st and "BẬT" or "TẮT") b.TextColor3 = Color3.new(1, 1, 1) b.Font = Enum.Font.GothamSemibold b.TextSize = 11 Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
b.MouseButton1Click:Connect(function() st = not st b.BackgroundColor3 = st and Color3.fromRGB(40, 165, 95) or Color3.fromRGB(36, 40, 52) b.Text = label .. ": " .. (st and "BẬT" or "TẮT") cb(st, b) end)
return b
end
local pFarm, bFarmTab = CreatePage("Farm Chính")
local pStats = CreatePage("Chỉ Số")
local pTele = CreatePage("Dịch Chuyển")
local pEvent = CreatePage("Sự Kiện")
pFarm.Visible = true bFarmTab.BackgroundColor3 = Color3.fromRGB(45, 115, 230) bFarmTab.TextColor3 = Color3.new(1, 1, 1)
local farmBtnRef = AddToggle(pFarm, "Auto Farm Quái Gần", false, function(v) Hub.Config.AutoFarm = v if not v then StopTween() StatusText("Đã tắt Auto Farm") end end)
AddToggle(pFarm, "Gom Quái (Bring Mobs)", true, function(v) Hub.Config.BringMobs = v end)
AddToggle(pFarm, "Tự Bật Haki Vũ Trang", true, function(v) Hub.Config.AutoHaki = v end)
AddToggle(pFarm, "Đánh Nhanh (Fast Attack)", true, function(v) Hub.Config.FastAttack = v end)
local wBtn = Instance.new("TextButton", pFarm) wBtn.Size = UDim2.new(1, -4, 0, 28) wBtn.BackgroundColor3 = Color3.fromRGB(50, 95, 180) wBtn.Text = "Vũ Khí Đang Chọn: Melee" wBtn.TextColor3 = Color3.new(1, 1, 1) wBtn.Font = Enum.Font.GothamBold wBtn.TextSize = 11 Instance.new("UICorner", wBtn).CornerRadius = UDim.new(0, 6)
local weapons, wIdx = {"Melee", "Sword", "Blox Fruit"}, 1
wBtn.MouseButton1Click:Connect(function() wIdx = (wIdx % #weapons) + 1 Hub.Config.Weapon = weapons[wIdx] wBtn.Text = "Vũ Khí Đang Chọn: " .. Hub.Config.Weapon end)
AddToggle(pStats, "Tự Động Cộng Điểm", false, function(v) Hub.Config.AutoStats = v end)
AddToggle(pStats, "Cộng Melee (Đấm)", true, function(v) Hub.Config.StatMelee = v end)
AddToggle(pStats, "Cộng Defense (Máu)", true, function(v) Hub.Config.StatDefense = v end)
AddToggle(pStats, "Cộng Sword (Kiếm)", false, function(v) Hub.Config.StatSword = v end)
AddToggle(pStats, "Cộng Blox Fruit (Trái)", false, function(v) Hub.Config.StatFruit = v end)
for _, isl in ipairs(Islands) do
local ib = Instance.new("TextButton", pTele) ib.Size = UDim2.new(1, -4, 0, 26) ib.BackgroundColor3 = Color3.fromRGB(34, 38, 50) ib.Text = "  " .. isl[1] ib.TextColor3 = Color3.fromRGB(230, 235, 245) ib.Font = Enum.Font.Gotham ib.TextSize = 11 ib.TextXAlignment = Enum.TextXAlignment.Left Instance.new("UICorner", ib).CornerRadius = UDim.new(0, 6)
ib.MouseButton1Click:Connect(function() Hub.Config.AutoFarm = false farmBtnRef.BackgroundColor3 = Color3.fromRGB(36, 40, 52) farmBtnRef.Text = "Auto Farm Quái Gần: TẮT" StatusText("Đang bay tới " .. isl[1]) FlyTo(CFrame.new(isl[2]), function() StatusText("Đã đến " .. isl[1]) end) end)
end
local eventBtnRef = AddToggle(pEvent, "Tự Động Cày Sự Kiện", false, function(v) Hub.Config.AutoEvent = v if not v then StopTween() StatusText("Đã tắt Auto Sự Kiện") end end)
local evNote = Instance.new("TextLabel", pEvent) evNote.Size = UDim2.new(1, -4, 0, 50) evNote.BackgroundColor3 = Color3.fromRGB(30, 34, 45) evNote.Text = "Khung Sự Kiện đã sẵn sàng!\nĐại ca nói tên Event là Cdev nhét logic vào đây." evNote.TextColor3 = Color3.fromRGB(180, 190, 210) evNote.Font = Enum.Font.Gotham evNote.TextSize = 11 evNote.TextWrapped = true Instance.new("UICorner", evNote).CornerRadius = UDim.new(0, 6)
StopAllBtn.MouseButton1Click:Connect(function() Hub.Config.AutoFarm = false Hub.Config.AutoEvent = false farmBtnRef.BackgroundColor3 = Color3.fromRGB(36, 40, 52) farmBtnRef.Text = "Auto Farm Quái Gần: TẮT" eventBtnRef.BackgroundColor3 = Color3.fromRGB(36, 40, 52) eventBtnRef.Text = "Tự Động Cày Sự Kiện: TẮT" StopTween() StatusText("ĐÃ DỪNG TOÀN BỘ HOẠT ĐỘNG!") end)
CloseBtn.MouseButton1Click:Connect(function() Hub.Running = false StopTween() for _, c in ipairs(Hub.Conns) do pcall(function() c:Disconnect() end) end sg:Destroy() end)
end
pcall(BuildHubUI)
