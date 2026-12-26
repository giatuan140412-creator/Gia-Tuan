-- COPY TỪ DÒNG NÀY ĐẾN HẾT
local Hub={Running=true,Conns={},Tween=nil,Cfg={AutoFarm=false,AutoBoss=false,BringMobs=true,AutoHaki=true,AutoKen=false,FastAttack=true,Weapon="Melee",FarmDist=14,TweenSpeed=280,AutoEventGift=false,AutoEventCandy=false,AutoChest=false,AutoFruit=false,EspPlayer=false,EspFruit=false,AutoStats=false,StMelee=true,StDef=true,StSword=false,StFruit=false,WalkSpeed=16,JumpPower=50,CustomMove=false}}
local function Svc(n) local ok,s=pcall(function() local r=game:GetService(n) return (type(cloneref)=="function") and cloneref(r) or r end) return ok and s or game:GetService(n) end
local Players,RunService,TweenService,ReplicatedStorage,VirtualUser,TeleportService=Svc("Players"),Svc("RunService"),Svc("TweenService"),Svc("ReplicatedStorage"),Svc("VirtualUser"),Svc("TeleportService")
local LP=Players.LocalPlayer
local function SafeGui() if type(gethui)=="function" then local ok,h=pcall(gethui) if ok and h then return h end end local c=Svc("CoreGui") local ok=pcall(function() local f=Instance.new("Folder",c) f:Destroy() end) return ok and c or LP:WaitForChild("PlayerGui") end
local SetLog=function(_) end
local function GetChar() local c=LP.Character if not c then return nil,nil,nil end return c,c:FindFirstChildOfClass("Humanoid"),c:FindFirstChild("HumanoidRootPart") end
local function StopTw() if Hub.Tween then pcall(function() Hub.Tween:Cancel() end) Hub.Tween=nil end end
local function FlyTo(cf,cb) local _,hum,root=GetChar() if not root or not hum or hum.Health<=0 then return end StopTw() local d=(cf.Position-root.Position).Magnitude if d<6 then root.CFrame=cf if cb then cb() end return end local t=TweenService:Create(root,TweenInfo.new(math.clamp(d/Hub.Cfg.TweenSpeed,0.1,35),Enum.EasingStyle.Linear),{CFrame=cf}) Hub.Tween=t t:Play() local cn cn=t.Completed:Connect(function(st) if cn then cn:Disconnect() end if Hub.Tween==t then Hub.Tween=nil end if st==Enum.PlaybackState.Completed and cb then cb() end end) end

local NetAtk,NetHit=nil,nil
pcall(function() local net=ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net") if net then NetAtk=net:FindFirstChild("RE/RegisterAttack") NetHit=net:FindFirstChild("RE/RegisterHit") end end)

local function PerformAttack(mob)
    local char,_,root=GetChar() if not char or not root then return end
    local tool=char:FindFirstChildOfClass("Tool") if not tool then return end
    pcall(function() tool:Activate() end)
    if NetAtk and NetHit and mob then
        pcall(function()
            local mr=mob:FindFirstChild("HumanoidRootPart") or mob:FindFirstChild("Head")
            if mr then
                NetAtk:FireServer(0)
                local hits={}
                for _,m in ipairs(workspace.Enemies:GetChildren()) do
                    local r,h=m:FindFirstChild("HumanoidRootPart"),m:FindFirstChildOfClass("Humanoid")
                    if r and h and h.Health>0 and (r.Position-root.Position).Magnitude<=65 then table.insert(hits,{m,r}) end
                end
                if #hits>0 then NetHit:FireServer(mr,hits) end
            end
        end)
    end
    pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton1(Vector2.new(999,500)) end)
end

local function EquipWeapon() local char,hum=GetChar() if not char or not hum then return end local cur=char:FindFirstChildOfClass("Tool") if cur and cur.ToolTip==Hub.Cfg.Weapon then return end for _,t in ipairs(LP.Backpack:GetChildren()) do if t:IsA("Tool") and t.ToolTip==Hub.Cfg.Weapon then pcall(function() hum:EquipTool(t) end) break end end end
local function CheckHaki() local c=LP.Character if not c then return end if Hub.Cfg.AutoHaki and not c:FindFirstChild("HasBuso") then pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso") end) end if Hub.Cfg.AutoKen then pcall(function() ReplicatedStorage.Remotes.CommE:FireServer("Ken",true) end) end end
local function BringMobs(tg) if not Hub.Cfg.BringMobs or not tg then return end local tr=tg:FindFirstChild("HumanoidRootPart") if not tr then return end for _,m in ipairs(workspace.Enemies:GetChildren()) do if m~=tg and m.Name==tg.Name then local mh,mr=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart") if mh and mr and mh.Health>0 and (mr.Position-tr.Position).Magnitude<=250 then pcall(function() mr.CFrame=tr.CFrame mr.CanCollide=false mr.AssemblyLinearVelocity=Vector3.zero mh.WalkSpeed=0 end) end end end end
local function FindMob(boss,flt) local _,_,root=GetChar() if not root then return nil end local best,minD=nil,math.huge for _,m in ipairs(workspace.Enemies:GetChildren()) do local mh,mr=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart") if mh and mr and mh.Health>0 then local ok=true if boss and not m.Name:find("%[Boss%]") and mh.MaxHealth<25000 then ok=false end if flt and not m.Name:lower():find(flt:lower(),1,true) then ok=false end if ok then local d=(mr.Position-root.Position).Magnitude if d<minD then minD,best=d,m end end end end return best end

table.insert(Hub.Conns,RunService.Stepped:Connect(function()
    if not Hub.Running then return end
    local c,hum=GetChar()
    if c and hum then
        if Hub.Cfg.CustomMove then hum.WalkSpeed=Hub.Cfg.WalkSpeed hum.JumpPower=Hub.Cfg.JumpPower end
        if Hub.Cfg.AutoFarm or Hub.Cfg.AutoBoss or Hub.Cfg.AutoEventGift or Hub.Cfg.AutoEventCandy or Hub.Cfg.AutoChest or Hub.Cfg.AutoFruit or Hub.Tween~=nil then
            for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end
        end
    end
end))
table.insert(Hub.Conns,LP.Idled:Connect(function() pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end) end))

task.spawn(function()
    while Hub.Running do
        local _,hum,root=GetChar()
        if hum and root and hum.Health>0 then
            if Hub.Cfg.AutoEventGift then
                local g=nil for _,o in ipairs(workspace:GetDescendants()) do if o:IsA("BasePart") and (o.Name:lower():find("present") or o.Name:lower():find("gift")) then g=o break end end
                if g then SetLog("Đang nhặt Hộp Quà Sự Kiện!") FlyTo(g.CFrame) task.wait(0.3) continue end
            end
            if Hub.Cfg.AutoFruit then
                local fr=nil for _,o in ipairs(workspace:GetChildren()) do if o:IsA("Tool") or (o:IsA("Model") and o.Name:find("Fruit")) then local h=o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart") if h then fr=h break end end end
                if fr then SetLog("Phát hiện Trái Ác Quỷ!") FlyTo(fr.CFrame) task.wait(0.3) continue end
            end
            if Hub.Cfg.AutoChest then
                local ch,md=nil,math.huge for _,o in ipairs(workspace:GetDescendants()) do if o:IsA("BasePart") and o.Name:find("Chest") and o:FindFirstChild("TouchInterest") then local d=(o.Position-root.Position).Magnitude if d<md then md,ch=d,o end end end
                if ch then SetLog("Nhặt rương ("..math.floor(md).."m)") FlyTo(ch.CFrame) task.wait(0.25) continue end
            end
            local tg=nil
            if Hub.Cfg.AutoEventCandy then tg=FindMob(false,"Candy") or FindMob(false,"Cookie") or FindMob(false,"Snow") or FindMob(false)
            elseif Hub.Cfg.AutoBoss then tg=FindMob(true)
            elseif Hub.Cfg.AutoFarm then tg=FindMob(false) end
            if tg then
                local mr,mh=tg:FindFirstChild("HumanoidRootPart"),tg:FindFirstChildOfClass("Humanoid")
                if mr and mh and mh.Health>0 then
                    CheckHaki() EquipWeapon() BringMobs(tg)
                    local cf=CFrame.new(mr.Position+Vector3.new(0,Hub.Cfg.FarmDist,0))*CFrame.Angles(math.rad(-90),0,0)
                    if (cf.Position-root.Position).Magnitude>28 then SetLog("Đang bay tới: "..tg.Name) FlyTo(cf)
                    else StopTw() root.CFrame=cf root.AssemblyLinearVelocity=Vector3.zero SetLog("Đang đánh: "..tg.Name) if Hub.Cfg.FastAttack then PerformAttack(tg) end end
                end
            end
        end
        task.wait(0.1)
    end
end)

task.spawn(function() while Hub.Running do if Hub.Cfg.AutoStats then pcall(function() local pts=LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Points") if pts and pts.Value>0 then local r=ReplicatedStorage.Remotes.CommF_ if Hub.Cfg.StMelee then r:InvokeServer("AddPoint","Melee",1) end if Hub.Cfg.StDef then r:InvokeServer("AddPoint","Defense",1) end if Hub.Cfg.StSword then r:InvokeServer("AddPoint","Sword",1) end if Hub.Cfg.StFruit then r:InvokeServer("AddPoint","Demon Fruit",1) end end end) end task.wait(0.4) end end)

local EspFolder=Instance.new("Folder") EspFolder.Name="CdevESP" pcall(function() EspFolder.Parent=SafeGui() end)
task.spawn(function()
    while Hub.Running do
        EspFolder:ClearAllChildren()
        if Hub.Cfg.EspPlayer then for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Character then local hl=Instance.new("Highlight",EspFolder) hl.Adornee=p.Character hl.FillColor=Color3.fromRGB(255,70,70) end end end
        if Hub.Cfg.EspFruit then for _,o in ipairs(workspace:GetChildren()) do if o:IsA("Tool") or (o:IsA("Model") and o.Name:find("Fruit")) then local hl=Instance.new("Highlight",EspFolder) hl.Adornee=o hl.FillColor=Color3.fromRGB(255,220,40) end end end
        task.wait(1.5)
    end
end)

local Islands={
    {"[S1] Đảo Khởi Đầu",Vector3.new(1041,16,1425)},{"[S1] Đảo Khỉ",Vector3.new(-1612,36,149)},{"[S1] Làng Hải Tặc",Vector3.new(-1141,4,3826)},
    {"[S1] Sa Mạc",Vector3.new(944,20,4373)},{"[S1] Đảo Tuyết",Vector3.new(1198,27,-1211)},{"[S1] Tổng Bộ",Vector3.new(-4855,20,4262)},
    {"[S1] Đảo Trời",Vector3.new(-4970,717,-2622)},{"[S1] Nhà Tù",Vector3.new(4854,5,740)},{"[S1] Dung Nham",Vector3.new(-5231,8,8467)},
    {"[S2] Cafe (Hoa Hồng)",Vector3.new(-385,73,297)},{"[S2] Green Zone",Vector3.new(-2448,73,-3210)},{"[S2] Nghĩa Địa",Vector3.new(-5411,48,-721)},
{"[S2] Nóng Lạnh",Vector3.new(-5924,15,-5097)},{"[S2] Lâu Đài Băng",Vector3.new(5448,28,-6219)},{"[S3] Cảng",Vector3.new(-290,44,5368)},
{"[S3] Đảo Hydra",Vector3.new(5229,603,345)},{"[S3] Cây Đại Thụ",Vector3.new(2251,25,-6473)},{"[S3] Lâu Đài Biển",Vector3.new(-5075,314,-3150)},
{"[S3] Đảo Bánh",Vector3.new(-2092,38,-10185)},{"[S3] Đảo Kẹo (Event)",Vector3.new(-1060,65,-14250)}
}
local function BuildUI()
local parent=SafeGui() if parent:FindFirstChild("RealkidStyleHub") then parent.RealkidStyleHub:Destroy() end
local sg=Instance.new("ScreenGui",parent) sg.Name="RealkidStyleHub" sg.ResetOnSpawn=false
local OpenBtn=Instance.new("ImageButton",sg) OpenBtn.Size=UDim2.new(0,46,0,46) OpenBtn.Position=UDim2.new(0,14,0.25,0) OpenBtn.BackgroundColor3=Color3.fromRGB(20,22,30) OpenBtn.Image="rbxassetid://6031094678" OpenBtn.Active=true OpenBtn.Draggable=true
Instance.new("UICorner",OpenBtn).CornerRadius=UDim.new(0,12) local oS=Instance.new("UIStroke",OpenBtn) oS.Color=Color3.fromRGB(0,170,255) oS.Thickness=1.5
local Main=Instance.new("Frame",sg) Main.Size=UDim2.new(0,450,0,285) Main.Position=UDim2.new(0.5,-225,0.5,-142) Main.BackgroundColor3=Color3.fromRGB(14,16,22) Main.Active=true Main.Draggable=true
Instance.new("UICorner",Main).CornerRadius=UDim.new(0,10) local mS=Instance.new("UIStroke",Main) mS.Color=Color3.fromRGB(45,52,72) mS.Thickness=1.2
OpenBtn.MouseButton1Click:Connect(function() Main.Visible=not Main.Visible end)
local Top=Instance.new("Frame",Main) Top.Size=UDim2.new(1,0,0,34) Top.BackgroundColor3=Color3.fromRGB(20,23,32) Instance.new("UICorner",Top).CornerRadius=UDim.new(0,10)
local Title=Instance.new("TextLabel",Top) Title.Size=UDim2.new(1,-110,1,0) Title.Position=UDim2.new(0,12,0,0) Title.BackgroundTransparency=1 Title.Text="CDEV HUB • Blox Fruits V2 [VN]" Title.TextColor3=Color3.fromRGB(0,185,255) Title.Font=Enum.Font.GothamBold Title.TextSize=13 Title.TextXAlignment=Enum.TextXAlignment.Left
local StopBtn=Instance.new("TextButton",Top) StopBtn.Size=UDim2.new(0,58,0,22) StopBtn.Position=UDim2.new(1,-92,0,6) StopBtn.BackgroundColor3=Color3.fromRGB(215,55,55) StopBtn.Text="DỪNG HẾT" StopBtn.TextColor3=Color3.new(1,1,1) StopBtn.Font=Enum.Font.GothamBold StopBtn.TextSize=10 Instance.new("UICorner",StopBtn).CornerRadius=UDim.new(0,5)
local CloseBtn=Instance.new("TextButton",Top) CloseBtn.Size=UDim2.new(0,24,0,22) CloseBtn.Position=UDim2.new(1,-30,0,6) CloseBtn.BackgroundColor3=Color3.fromRGB(40,45,60) CloseBtn.Text="X" CloseBtn.TextColor3=Color3.new(1,1,1) CloseBtn.Font=Enum.Font.GothamBold CloseBtn.TextSize=11 Instance.new("UICorner",CloseBtn).CornerRadius=UDim.new(0,5)
local Footer=Instance.new("TextLabel",Main) Footer.Size=UDim2.new(1,-16,0,20) Footer.Position=UDim2.new(0,8,1,-24) Footer.BackgroundColor3=Color3.fromRGB(10,12,16) Footer.Text="Trạng thái: Đã sẵn sàng chiến đấu!" Footer.TextColor3=Color3.fromRGB(80,220,140) Footer.Font=Enum.Font.GothamSemibold Footer.TextSize=11 Instance.new("UICorner",Footer).CornerRadius=UDim.new(0,5)
SetLog=function(s) Footer.Text="Trạng thái: "..tostring(s) end
local Side=Instance.new("ScrollingFrame",Main) Side.Size=UDim2.new(0,115,1,-66) Side.Position=UDim2.new(0,8,0,38) Side.BackgroundColor3=Color3.fromRGB(19,22,30) Side.BorderSizePixel=0 Side.ScrollBarThickness=2 Side.AutomaticCanvasSize=Enum.AutomaticSize.Y Instance.new("UICorner",Side).CornerRadius=UDim.new(0,8)
Instance.new("UIListLayout",Side).Padding=UDim.new(0,4) local sP=Instance.new("UIPadding",Side) sP.PaddingTop=UDim.new(0,5) sP.PaddingLeft=UDim.new(0,5) sP.PaddingRight=UDim.new(0,5)
local Body=Instance.new("Frame",Main) Body.Size=UDim2.new(1,-135,1,-66) Body.Position=UDim2.new(0,127,0,38) Body.BackgroundColor3=Color3.fromRGB(19,22,30) Instance.new("UICorner",Body).CornerRadius=UDim.new(0,8)
local Pages,Btns,ResetToggles={},{},{}
local function NewTab(name)
local b=Instance.new("TextButton",Side) b.Size=UDim2.new(1,0,0,30) b.BackgroundColor3=Color3.fromRGB(28,32,44) b.Text=name b.TextColor3=Color3.fromRGB(185,195,215) b.Font=Enum.Font.GothamBold b.TextSize=11 Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
local p=Instance.new("ScrollingFrame",Body) p.Size=UDim2.new(1,-10,1,-10) p.Position=UDim2.new(0,5,0,5) p.BackgroundTransparency=1 p.BorderSizePixel=0 p.ScrollBarThickness=4 p.Visible=false p.AutomaticCanvasSize=Enum.AutomaticSize.Y Instance.new("UIListLayout",p).Padding=UDim.new(0,5)
b.MouseButton1Click:Connect(function() for _,pg in pairs(Pages) do pg.Visible=false end for _,bt in pairs(Btns) do bt.BackgroundColor3=Color3.fromRGB(28,32,44) bt.TextColor3=Color3.fromRGB(185,195,215) end p.Visible=true b.BackgroundColor3=Color3.fromRGB(0,145,235) b.TextColor3=Color3.new(1,1,1) end)
table.insert(Pages,p) table.insert(Btns,b) return p,b
end
local function NewToggle(page,text,def,cb,isAct)
local st=def local row=Instance.new("TextButton",page) row.Size=UDim2.new(1,-4,0,30) row.BackgroundColor3=Color3.fromRGB(26,30,42) row.Text="" Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
local lbl=Instance.new("TextLabel",row) lbl.Size=UDim2.new(1,-55,1,0) lbl.Position=UDim2.new(0,10,0,0) lbl.BackgroundTransparency=1 lbl.Text=text lbl.TextColor3=Color3.fromRGB(230,235,245) lbl.Font=Enum.Font.GothamSemibold lbl.TextSize=11 lbl.TextXAlignment=Enum.TextXAlignment.Left
local pill=Instance.new("Frame",row) pill.Size=UDim2.new(0,38,0,18) pill.Position=UDim2.new(1,-46,0.5,-9) pill.BackgroundColor3=st and Color3.fromRGB(0,175,110) or Color3.fromRGB(55,60,75) Instance.new("UICorner",pill).CornerRadius=UDim.new(1,0)
local dot=Instance.new("Frame",pill) dot.Size=UDim2.new(0,14,0,14) dot.Position=st and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7) dot.BackgroundColor3=Color3.new(1,1,1) Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
local function SetS(v) st=v pill.BackgroundColor3=st and Color3.fromRGB(0,175,110) or Color3.fromRGB(55,60,75) dot.Position=st and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7) cb(st) end
row.MouseButton1Click:Connect(function() SetS(not st) end) if isAct then table.insert(ResetToggles,function() SetS(false) end) end return SetS
end
local function NewBtn(page,text,col,cb) local b=Instance.new("TextButton",page) b.Size=UDim2.new(1,-4,0,28) b.BackgroundColor3=col or Color3.fromRGB(35,85,175) b.Text=text b.TextColor3=Color3.new(1,1,1) b.Font=Enum.Font.GothamBold b.TextSize=11 Instance.new("UICorner",b).CornerRadius=UDim.new(0,6) b.MouseButton1Click:Connect(cb) return b end
local tFarm,bFarm=NewTab("⚔️ Farm Chính") local tEvent=NewTab("🎄 Sự Kiện") local tItem=NewTab("💎 Săn Đồ & ESP") local tStat=NewTab("📊 Chỉ Số") local tTele=NewTab("🗺️ Dịch Chuyển") local tMisc=NewTab("⚙️ Tiện Ích")
tFarm.Visible=true bFarm.BackgroundColor3=Color3.fromRGB(0,145,235) bFarm.TextColor3=Color3.new(1,1,1)
NewToggle(tFarm,"Auto Farm Quái Gần Nhất",false,function(v) Hub.Cfg.AutoFarm=v if not v then StopTw() end end,true)
NewToggle(tFarm,"Auto Farm Boss Gần Nhất",false,function(v) Hub.Cfg.AutoBoss=v if not v then StopTw() end end,true)
NewToggle(tFarm,"Gom Quái (Bring Mobs)",true,function(v) Hub.Cfg.BringMobs=v end)
NewToggle(tFarm,"Đánh Siêu Nhanh (Fast Attack)",true,function(v) Hub.Cfg.FastAttack=v end)
NewToggle(tFarm,"Tự Bật Haki Vũ Trang",true,function(v) Hub.Cfg.AutoHaki=v end)
NewToggle(tFarm,"Tự Bật Haki Quan Sát",false,function(v) Hub.Cfg.AutoKen=v end)
local wList,wI={"Melee","Sword","Blox Fruit"},1
local wBtn=NewBtn(tFarm,"Vũ Khí: Melee (Bấm để đổi)",Color3.fromRGB(40,100,190),function() wI=(wI%#wList)+1 Hub.Cfg.Weapon=wList[wI] wBtn.Text="Vũ Khí: "..Hub.Cfg.Weapon.." (Bấm để đổi)" end)
NewToggle(tEvent,"Auto Nhặt Hộp Quà Sự Kiện",false,function(v) Hub.Cfg.AutoEventGift=v if not v then StopTw() end end,true)
NewToggle(tEvent,"Auto Farm Quái Sự Kiện (Kẹo)",false,function(v) Hub.Cfg.AutoEventCandy=v if not v then StopTw() end end,true)
NewBtn(tEvent,"Bay Tới Đảo Kẹo Ngọt (Sea 3)",Color3.fromRGB(180,65,110),function() FlyTo(CFrame.new(-1060,65,-14250),function() SetLog("Đã đến Đảo Kẹo Ngọt!") end) end)
NewToggle(tItem,"Auto Nhặt Rương (Chest Farm)",false,function(v) Hub.Cfg.AutoChest=v if not v then StopTw() end end,true)
NewToggle(tItem,"Auto Nhặt Trái Ác Quỷ Rơi",false,function(v) Hub.Cfg.AutoFruit=v if not v then StopTw() end end,true)
NewToggle(tItem,"ESP Định Vị Người Chơi",false,function(v) Hub.Cfg.EspPlayer=v end)
NewToggle(tItem,"ESP Định Vị Trái Ác Quỷ",false,function(v) Hub.Cfg.EspFruit=v end)
NewToggle(tStat,"Tự Động Cộng Điểm",false,function(v) Hub.Cfg.AutoStats=v end)
NewToggle(tStat,"Cộng Melee (Đấm)",true,function(v) Hub.Cfg.StMelee=v end)
NewToggle(tStat,"Cộng Defense (Máu)",true,function(v) Hub.Cfg.StDef=v end)
NewToggle(tStat,"Cộng Sword (Kiếm)",false,function(v) Hub.Cfg.StSword=v end)
NewToggle(tStat,"Cộng Blox Fruit (Trái)",false,function(v) Hub.Cfg.StFruit=v end)
for _,isl in ipairs(Islands) do NewBtn(tTele,isl[1],Color3.fromRGB(30,35,48),function() for _,fn in ipairs(ResetToggles) do fn() end SetLog("Đang bay tới "..isl[1]) FlyTo(CFrame.new(isl[2]),function() SetLog("Đã đến "..isl[1]) end) end) end
NewToggle(tMisc,"Bật Chỉnh Tốc Độ / Nhảy Cao",false,function(v) Hub.Cfg.CustomMove=v end)
NewBtn(tMisc,"Tăng Tốc Độ Chạy (+20)",Color3.fromRGB(35,95,165),function() Hub.Cfg.WalkSpeed=math.min(Hub.Cfg.WalkSpeed+20,150) SetLog("Tốc độ: "..Hub.Cfg.WalkSpeed) end)
NewBtn(tMisc,"Giảm Lag Tối Đa (Fix Lag)",Color3.fromRGB(45,135,90),function() pcall(function() for _,v in ipairs(workspace:GetDescendants()) do if v:IsA("BasePart") then v.Material=Enum.Material.SmoothPlastic elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled=false end end end) SetLog("Đã bật Giảm Lag!") end)
NewBtn(tMisc,"Đổi Server Mới (Hop Server)",Color3.fromRGB(165,105,35),function() SetLog("Đang tìm server khác...") pcall(function() TeleportService:Teleport(game.PlaceId,LP) end) end)
StopBtn.MouseButton1Click:Connect(function() for _,fn in ipairs(ResetToggles) do fn() end StopTw() SetLog("ĐÃ DỪNG TOÀN BỘ HOẠT ĐỘNG!") end)
CloseBtn.MouseButton1Click:Connect(function() Hub.Running=false StopTw() EspFolder:Destroy() for _,c in ipairs(Hub.Conns) do pcall(function() c:Disconnect() end) end sg:Destroy() end)
end
pcall(BuildUI)
