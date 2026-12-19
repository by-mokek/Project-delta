--[[ by mokek | PROJECT DELTA | v29.0 (NPC + EXITS) ]]
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Lighting     = game:GetService("Lighting")

local LP           = Players.LocalPlayer
local Camera       = workspace.CurrentCamera

local CORRECT_KEY  = "1234%"
local unlocked     = false
local Lang         = "RU"

local Config = {
    -- AIM
    Aimbot = false, LockAim = true, ShowFOV = true, ShowAimBtn = true,
    FOV = 250, Smoothness = 0.5, TargetPart = "Head",
    AimbotRange = 300, WallCheck = false, TeamCheck = false,
    NPCAim = false, NPCAimRange = 300,

    -- ESP
    ESP = false, ShowBox = true, ShowName = true, ShowDist = true,
    ShowHealth = true, ShowSkeleton = false, ShowArrows = false,
    ESPRange = 300,
    NPCESP = false, NPCESPRange = 300,

    -- LOOT
    LootESP = false, LootContainers = true, LootItems = true, LootKeys = true,
    LootExtraction = true, LootRange = 300,

    -- WEAPON
    NoRecoil = false, NoSpread = false,

    -- OPT
    NoGrass = false, NoLeaves = false, NoEffects = false,
    NoParticles = false, NoShadows = false,

    -- MENU
    MenuSize = 1.0, MenuTransparency = 0,
}

local T = {
    RU = {
        keyTitle="BY MOKEK", keySub="Введите ключ", keyPh="Ключ...", enter="ВОЙТИ", wrong="Неверный ключ!",
        aimTab="АИМ", espTab="ЕСП", lootTab="ЛУТ", wpnTab="ОРУЖИЕ", optTab="ОПТ", setTab="НАСТР",
        aimbot="Аимбот", lockAim="Жёсткий лок", wallCheck="Сквозь стены", teamCheck="Проверка команды",
        showFOV="FOV круг", showAimBtn="Кнопка Аима", fov="FOV", smooth="Плавность", target="Часть тела",
        aimbotRange="Дальность аима", npcAim="Аим на ботов", npcAimRange="Дальность NPC аима",
        playerESP="ЕСП игроков", showBox="Рамка", showName="Имя", showDist="Дистанция",
        showHealth="Здоровье", showSkeleton="Скелет", showArrows="Стрелки", espRange="Дальность ЕСП",
        npcESP="ЕСП ботов", npcESPRange="Дальность NPC ЕСП",
        lootESP="ЕСП лута", lootContainers="Кейсы / Сундуки", lootItems="Предметы", lootKeys="Ключи",
        lootExtraction="Выходы (эвакуация)", lootRange="Дальность лута",
        noRecoil="Нет отдачи", noSpread="Нет разброса",
        noGrass="Убрать траву", noLeaves="Листья / кусты", noEffects="Эффекты",
        noParticles="Частицы", noShadows="Тени",
        menuSize="Размер меню", menuTransp="Прозрачность", language="Язык",
        undetected="UNDETECTED",
    },
    EN = {
        keyTitle="BY MOKEK", keySub="Enter key", keyPh="Key...", enter="ENTER", wrong="Wrong key!",
        aimTab="AIM", espTab="ESP", lootTab="LOOT", wpnTab="WEAPON", optTab="OPT", setTab="SETTINGS",
        aimbot="Aimbot", lockAim="Hard Lock", wallCheck="Through Walls", teamCheck="Team Check",
        showFOV="FOV Circle", showAimBtn="Aim Button", fov="FOV", smooth="Smoothness", target="Target Part",
        aimbotRange="Aimbot Range", npcAim="NPC Aimbot", npcAimRange="NPC Aim Range",
        playerESP="Player ESP", showBox="Box", showName="Name", showDist="Distance",
        showHealth="Health", showSkeleton="Skeleton", showArrows="Arrows", espRange="ESP Range",
        npcESP="NPC ESP", npcESPRange="NPC ESP Range",
        lootESP="Loot ESP", lootContainers="Cases / Chests", lootItems="Items", lootKeys="Keys",
        lootExtraction="Exits (Extraction)", lootRange="Loot Range",
        noRecoil="No Recoil", noSpread="No Spread",
        noGrass="No Grass", noLeaves="Leaves / Bushes", noEffects="Effects",
        noParticles="Particles", noShadows="Shadows",
        menuSize="Menu Size", menuTransp="Transparency", language="Language",
        undetected="UNDETECTED",
    },
}
local function L(k) return T[Lang][k] or k end

local hasDrawing = pcall(function() local t=Drawing.new("Circle"); t:Remove(); return true end)
local function safeRemove(o) if o then pcall(function() o:Remove() end) end end

local GUI = Instance.new("ScreenGui")
GUI.Name = "MokekPD29"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 999999
local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
GUI.Parent = (okCore and coreGui) or LP:WaitForChild("PlayerGui")

local function corner(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 8); c.Parent=o; return c end
local function label(p,t,pos,sz,f,col,al,ts)
    local l=Instance.new("TextLabel")
    l.BackgroundTransparency=1 l.Position=pos l.Size=sz l.Text=t
    l.TextColor3=col or Color3.new(1,1,1) l.Font=f or Enum.Font.Gotham
    l.TextSize=ts or 13 l.TextXAlignment=al or Enum.TextXAlignment.Left
    l.Parent=p return l
end

-- ================= DRAG =================
local dragTarget=nil dragStart=nil startPos=nil dragMoved=false dragOnTap=nil dragIsTapDrag=false
local function bindDrag(obj,isTapDrag,onTap)
    obj.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
            dragTarget=obj dragStart=input.Position startPos=obj.Position dragMoved=false dragOnTap=onTap dragIsTapDrag=isTapDrag
        end
    end)
end
UIS.InputChanged:Connect(function(input)
    if not dragTarget then return end
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement then
        local delta=input.Position-dragStart
        if dragIsTapDrag then
            if math.abs(delta.X)>8 or math.abs(delta.Y)>8 then dragMoved=true end
            if dragMoved then
                dragTarget.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
            end
        else
            if math.abs(delta.X)>2 or math.abs(delta.Y)>2 then
                dragTarget.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
            end
        end
    end
end)
UIS.InputEnded:Connect(function(input)
    if not dragTarget then return end
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        if dragIsTapDrag and not dragMoved and dragOnTap then pcall(dragOnTap) end
        dragTarget=nil dragOnTap=nil
    end
end)

local function closeScript()
    unlocked=false
    pcall(function() if GUI and GUI.Parent then GUI:Destroy() end end)
    print("[by mokek] Script closed (undetected)")
end

-- ================= KEY WINDOW =================
local KeyFrame = Instance.new("Frame")
KeyFrame.Size = UDim2.fromOffset(310, 270)
KeyFrame.Position = UDim2.new(0.5, -155, 0.5, -135)
KeyFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
KeyFrame.Active = true
KeyFrame.Parent = GUI
corner(KeyFrame, 14)
local ks = Instance.new("UIStroke", KeyFrame); ks.Color=Color3.fromRGB(220,25,45); ks.Thickness=1.6

label(KeyFrame, L("keyTitle"), UDim2.fromOffset(0,12), UDim2.new(1,0,0,30), Enum.Font.GothamBold, Color3.new(1,1,1), Enum.TextXAlignment.Center, 22)
local keySub = label(KeyFrame, L("keySub"), UDim2.fromOffset(0,44), UDim2.new(1,0,0,18), Enum.Font.Gotham, Color3.fromRGB(180,180,190), Enum.TextXAlignment.Center, 11)

local langRow = Instance.new("Frame")
langRow.Size = UDim2.new(1,-28,0,32)
langRow.Position = UDim2.fromOffset(14,72)
langRow.BackgroundColor3 = Color3.fromRGB(20,20,26)
langRow.Parent = KeyFrame
corner(langRow,8)
local ruBtn = Instance.new("TextButton")
ruBtn.Size = UDim2.new(0.5,-4,1,-6)
ruBtn.Position = UDim2.fromOffset(2,3)
ruBtn.BackgroundColor3 = Color3.fromRGB(220,25,45)
ruBtn.Text = "RU"
ruBtn.TextColor3 = Color3.new(1,1,1)
ruBtn.Font = Enum.Font.GothamBold
ruBtn.TextSize = 12
ruBtn.Parent = langRow
corner(ruBtn,6)
local enBtn = Instance.new("TextButton")
enBtn.Size = UDim2.new(0.5,-4,1,-6)
enBtn.Position = UDim2.new(0.5,0,0,3)
enBtn.BackgroundColor3 = Color3.fromRGB(32,32,40)
enBtn.Text = "EN"
enBtn.TextColor3 = Color3.new(1,1,1)
enBtn.Font = Enum.Font.GothamBold
enBtn.TextSize = 12
enBtn.Parent = langRow
corner(enBtn,6)

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1,-28,0,38)
keyBox.Position = UDim2.fromOffset(14,112)
keyBox.BackgroundColor3 = Color3.fromRGB(20,20,26)
keyBox.PlaceholderText = L("keyPh")
keyBox.PlaceholderColor3 = Color3.fromRGB(120,120,130)
keyBox.Text = ""
keyBox.TextColor3 = Color3.new(1,1,1)
keyBox.Font = Enum.Font.Gotham
keyBox.TextSize = 14
keyBox.ClearTextOnFocus = false
keyBox.Parent = KeyFrame
corner(keyBox,8)

local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(1,-28,0,38)
keyBtn.Position = UDim2.fromOffset(14,158)
keyBtn.BackgroundColor3 = Color3.fromRGB(220,25,45)
keyBtn.Text = L("enter")
keyBtn.TextColor3 = Color3.new(1,1,1)
keyBtn.Font = Enum.Font.GothamBold
keyBtn.TextSize = 14
keyBtn.Parent = KeyFrame
corner(keyBtn,8)

local undetectedKeyBtn = Instance.new("TextButton")
undetectedKeyBtn.Size = UDim2.new(1,-28,0,32)
undetectedKeyBtn.Position = UDim2.fromOffset(14,204)
undetectedKeyBtn.BackgroundColor3 = Color3.fromRGB(180,20,35)
undetectedKeyBtn.Text = L("undetected")
undetectedKeyBtn.TextColor3 = Color3.new(1,1,1)
undetectedKeyBtn.Font = Enum.Font.GothamBold
undetectedKeyBtn.TextSize = 12
undetectedKeyBtn.Parent = KeyFrame
corner(undetectedKeyBtn,8)
undetectedKeyBtn.Activated:Connect(closeScript)

local keyHint = label(KeyFrame, "", UDim2.fromOffset(0,240), UDim2.new(1,0,0,18), Enum.Font.Gotham, Color3.fromRGB(255,70,70), Enum.TextXAlignment.Center, 11)

local function refreshKeyLang()
    keySub.Text = L("keySub")
    keyBox.PlaceholderText = L("keyPh")
    keyBtn.Text = L("enter")
    undetectedKeyBtn.Text = L("undetected")
    ruBtn.BackgroundColor3 = (Lang=="RU") and Color3.fromRGB(220,25,45) or Color3.fromRGB(32,32,40)
    enBtn.BackgroundColor3 = (Lang=="EN") and Color3.fromRGB(220,25,45) or Color3.fromRGB(32,32,40)
end
ruBtn.Activated:Connect(function() Lang="RU"; refreshKeyLang() end)
enBtn.Activated:Connect(function() Lang="EN"; refreshKeyLang() end)
bindDrag(KeyFrame, false)

-- ================= FLOATING BUTTONS =================
local MenuBtn = Instance.new("TextButton")
MenuBtn.Size = UDim2.fromOffset(52,52)
MenuBtn.Position = UDim2.new(0,14,0.5,-56)
MenuBtn.BackgroundColor3 = Color3.fromRGB(14,14,18)
MenuBtn.Text = ""
MenuBtn.Visible = false
MenuBtn.Parent = GUI
corner(MenuBtn,12)
local mStroke = Instance.new("UIStroke", MenuBtn); mStroke.Color=Color3.fromRGB(220,25,45); mStroke.Thickness=1.6
local il = Instance.new("UIListLayout", MenuBtn)
il.FillDirection = Enum.FillDirection.Vertical
il.Padding = UDim.new(0,3)
il.HorizontalAlignment = Enum.HorizontalAlignment.Center
il.VerticalAlignment = Enum.VerticalAlignment.Center
for i=1,3 do
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(24,3)
    bar.BackgroundColor3 = Color3.new(1,1,1)
    bar.BorderSizePixel = 0
    bar.Parent = MenuBtn
    corner(bar,2)
end

local AimQuickBtn = Instance.new("TextButton")
AimQuickBtn.Size = UDim2.fromOffset(52,52)
AimQuickBtn.Position = UDim2.new(0,14,0.5,2)
AimQuickBtn.BackgroundColor3 = Color3.fromRGB(16,20,30)
AimQuickBtn.Text = "AIM"
AimQuickBtn.TextColor3 = Color3.fromRGB(200,220,255)
AimQuickBtn.Font = Enum.Font.GothamBold
AimQuickBtn.TextSize = 12
AimQuickBtn.Visible = false
AimQuickBtn.Parent = GUI
corner(AimQuickBtn,12)
local aqStroke = Instance.new("UIStroke", AimQuickBtn); aqStroke.Color=Color3.fromRGB(70,130,210); aqStroke.Thickness=1.6; aqStroke.Transparency=0.25
local aqGlow = Instance.new("UIStroke", AimQuickBtn); aqGlow.Color=Color3.fromRGB(90,160,240); aqGlow.Thickness=3; aqGlow.Transparency=0.8

local function updateQuickAimBtn()
    if Config.Aimbot then
        AimQuickBtn.BackgroundColor3 = Color3.fromRGB(30,60,110)
        AimQuickBtn.TextColor3 = Color3.new(1,1,1)
        aqStroke.Color = Color3.fromRGB(100,180,255)
        aqStroke.Transparency = 0
        aqGlow.Transparency = 0.5
    else
        AimQuickBtn.BackgroundColor3 = Color3.fromRGB(16,20,30)
        AimQuickBtn.TextColor3 = Color3.fromRGB(200,220,255)
        aqStroke.Color = Color3.fromRGB(70,130,210)
        aqStroke.Transparency = 0.25
        aqGlow.Transparency = 0.8
    end
end
bindDrag(AimQuickBtn, true, function()
    Config.Aimbot = not Config.Aimbot
    updateQuickAimBtn()
end)

-- ================= TARGETS (игроки + NPC) =================
local cachedTargets = {}
local lastTargetScan = 0

local function collectTargets()
    local list = {}
    local camPos = Camera.CFrame.Position
    local seen = {}

    -- 1) Игроки
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            if not (Config.TeamCheck and LP.Team and p.Team == LP.Team) then
                local char = p.Character
                if char and not seen[char] then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and root and (root.Position - camPos).Magnitude <= 500 then
                        list[#list+1] = {character=char, humanoid=hum, root=root, head=char:FindFirstChild("Head"), name=p.Name, isNPC=false}
                        seen[char] = true
                    end
                end
            end
        end
    end

    -- 2) NPC (если включён NPCESP или NPCAim)
    if Config.NPCESP or Config.NPCAim then
        local maxDist = math.max(Config.NPCESPRange, Config.NPCAimRange)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Humanoid") and obj.Health > 0 then
                local char = obj.Parent
                if char and char:IsA("Model") and not seen[char] and not Players:GetPlayerFromCharacter(char) then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if root and (root.Position - camPos).Magnitude <= maxDist then
                        list[#list+1] = {character=char, humanoid=obj, root=root, head=char:FindFirstChild("Head"), name=char.Name, isNPC=true}
                        seen[char] = true
                    end
                end
            end
        end
    end

    return list
end

local function getTargets()
    local now = os.clock()
    if now - lastTargetScan >= 0.5 then
        cachedTargets = collectTargets()
        lastTargetScan = now
    end
    return cachedTargets
end

local rayParams = RaycastParams.new()
do
    local ok, ft = pcall(function() return Enum.RaycastFilterType.Exclude end)
    rayParams.FilterType = ok and ft or Enum.RaycastFilterType.Blacklist
end

local function isVisible(char, part)
    if Config.WallCheck then return true end
    rayParams.FilterDescendantsInstances = {char, Camera}
    return workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, rayParams) == nil
end

local cachedAimTarget = nil

local function getAimTarget()
    local center = Camera.ViewportSize / 2
    local best, bestDelta = nil, math.huge
    for _, t in ipairs(getTargets()) do
        -- фильтр по типу
        local allowType = true
        if t.isNPC and not Config.NPCAim then allowType = false end
        if not t.isNPC and not Config.Aimbot then allowType = false end

        if allowType then
            local maxRange = t.isNPC and Config.NPCAimRange or Config.AimbotRange
            local part = t.character:FindFirstChild(Config.TargetPart) or t.head or t.root
            if part and (part.Position - Camera.CFrame.Position).Magnitude <= maxRange then
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local delta = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if delta <= Config.FOV and delta < bestDelta then
                        if isVisible(t.character, part) then
                            bestDelta = delta
                            best = {part=part, target=t}
                        end
                    end
                end
            end
        end
    end
    return best
end

-- ================= ESP =================
local fovCircle = nil
if hasDrawing then
    fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.4
    fovCircle.NumSides = 48
    fovCircle.Transparency = 0.7
    fovCircle.Color = Color3.fromRGB(220,25,45)
    fovCircle.Filled = false
    fovCircle.Visible = false
end

local espData = {}
local arrowData = {}

local function clearESPFor(char)
    local d = espData[char]
    if d then
        for _, o in pairs(d) do safeRemove(o) end
        espData[char] = nil
    end
end

local SKEL_R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"LowerTorso","HumanoidRootPart"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local SKEL_R6 = {
    {"Head","Torso"},{"Torso","HumanoidRootPart"},
    {"Torso","Left Arm"},{"Torso","Right Arm"},
    {"Torso","Left Leg"},{"Torso","Right Leg"},
}

local function createSkel(char)
    local lines = {}
    local skel = char:FindFirstChild("UpperTorso") and SKEL_R15 or SKEL_R6
    for i = 1, #skel do
        local l = Drawing.new("Line")
        l.Thickness = 1.5
        l.Color = Color3.fromRGB(255,50,70)
        l.Transparency = 1
        l.Visible = false
        table.insert(lines, {line=l, parts=skel[i]})
    end
    return lines
end

local function updateESP()
    local hasWork = Config.ESP or Config.NPCESP
    if not (hasWork and hasDrawing) then
        if next(espData) then
            for char in pairs(espData) do clearESPFor(char) end
        end
        return
    end

    local seen = {}
    local camPos = Camera.CFrame.Position

    for _, t in ipairs(getTargets()) do
        local char = t.character

        local shouldShow = false
        if t.isNPC and Config.NPCESP and (t.root.Position - camPos).Magnitude <= Config.NPCESPRange then
            shouldShow = true
        elseif not t.isNPC and Config.ESP and (t.root.Position - camPos).Magnitude <= Config.ESPRange then
            shouldShow = true
        end

        if not shouldShow then
            clearESPFor(char)
            goto continue
        end

        seen[char] = true
        if t.head and t.root then
            local top, o1 = Camera:WorldToViewportPoint(t.head.Position + Vector3.new(0,0.5,0))
            local bot, o2 = Camera:WorldToViewportPoint(t.root.Position - Vector3.new(0,3,0))
            if o1 and o2 then
                local h = math.abs(bot.Y - top.Y)
                local w = h * 0.55
                local x = top.X - w/2
                local y = top.Y
                local d = espData[char]
                local boxColor = t.isNPC and Color3.fromRGB(180, 0, 255) or Color3.fromRGB(220, 25, 45)
                local displayName = t.isNPC and ("[BOT] "..t.name) or t.name

                if not d then
                    d = {
                        box=Drawing.new("Square"), name=Drawing.new("Text"),
                        dist=Drawing.new("Text"), hpBg=Drawing.new("Square"),
                        hpFill=Drawing.new("Square"), skeleton=createSkel(char),
                    }
                    d.box.Thickness = 1.5
                    d.box.Filled = false
                    d.name.Size = 12
                    d.name.Center = true
                    d.name.Outline = true
                    d.name.Color = Color3.new(1,1,1)
                    d.dist.Size = 10
                    d.dist.Center = true
                    d.dist.Outline = true
                    d.dist.Color = Color3.fromRGB(220,220,220)
                    d.hpBg.Color = Color3.fromRGB(20,20,20)
                    d.hpBg.Filled = true
                    d.hpFill.Filled = true
                    espData[char] = d
                end
                d.box.Color = boxColor

                d.box.Visible = Config.ShowBox
                if Config.ShowBox then d.box.Size = Vector2.new(w,h); d.box.Position = Vector2.new(x,y) end
                d.name.Visible = Config.ShowName
                if Config.ShowName then d.name.Text = displayName; d.name.Position = Vector2.new(top.X, y-15) end
                d.dist.Visible = Config.ShowDist
                if Config.ShowDist then
                    local dist = (t.root.Position - camPos).Magnitude
                    d.dist.Text = string.format("[%d]", math.floor(dist))
                    d.dist.Position = Vector2.new(top.X, y+h+2)
                end
                d.hpBg.Visible = Config.ShowHealth
                d.hpFill.Visible = Config.ShowHealth
                if Config.ShowHealth then
                    local hp = math.clamp(t.humanoid.Health/t.humanoid.MaxHealth, 0, 1)
                    d.hpBg.Size = Vector2.new(3,h); d.hpBg.Position = Vector2.new(x-5,y)
                    d.hpFill.Size = Vector2.new(3,h*hp); d.hpFill.Position = Vector2.new(x-5,y+h*(1-hp))
                    d.hpFill.Color = Color3.fromRGB(math.floor(255*(1-hp)), math.floor(255*hp), 60)
                end
                if d.skeleton then
                    for _, sk in ipairs(d.skeleton) do
                        local p1 = char:FindFirstChild(sk.parts[1])
                        local p2 = char:FindFirstChild(sk.parts[2])
                        if Config.ShowSkeleton and p1 and p2 then
                            local s1, so1 = Camera:WorldToViewportPoint(p1.Position)
                            local s2, so2 = Camera:WorldToViewportPoint(p2.Position)
                            if so1 and so2 then
                                sk.line.Visible = true
                                sk.line.From = Vector2.new(s1.X, s1.Y)
                                sk.line.To = Vector2.new(s2.X, s2.Y)
                            else sk.line.Visible = false end
                        else sk.line.Visible = false end
                    end
                end
            else
                clearESPFor(char)
            end
        end
        ::continue::
    end

    local toRemove = {}
    for char in pairs(espData) do
        if not seen[char] then table.insert(toRemove, char) end
    end
    for _, char in ipairs(toRemove) do clearESPFor(char) end
end

local function updateArrows()
    if not (Config.ESP and Config.ShowArrows and hasDrawing) then
        if next(arrowData) then
            for char, a in pairs(arrowData) do safeRemove(a.tri) end
            arrowData = {}
        end
        return
    end
    local vs = Camera.ViewportSize
    local center = vs/2
    local alive = {}
    for _, t in ipairs(getTargets()) do
        if not t.isNPC or Config.NPCESP then
            local char = t.character
            local root = t.root
            if root then
                alive[char] = true
                local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                local a = arrowData[char]
                if not a then
                    a = {tri=Drawing.new("Triangle")}
                    a.tri.Filled = true
                    a.tri.Color = t.isNPC and Color3.fromRGB(180, 0, 255) or Color3.fromRGB(255, 45, 65)
                    arrowData[char] = a
                end
                if not onScreen then
                    local dir = Vector2.new(pos.X, pos.Y) - center
                    if dir.Magnitude > 0 then dir = dir.Unit else dir = Vector2.new(1,0) end
                    local margin = 40
                    local maxX = vs.X/2 - margin
                    local maxY = vs.Y/2 - margin
                    local scX = maxX / math.max(math.abs(dir.X), 0.001)
                    local scY = maxY / math.max(math.abs(dir.Y), 0.001)
                    local sc = math.min(scX, scY)
                    local ap = center + dir*sc
                    local perp = Vector2.new(-dir.Y, dir.X)
                    a.tri.Visible = true
                    a.tri.PointA = ap + dir*14
                    a.tri.PointB = ap - dir*2 + perp*9
                    a.tri.PointC = ap - dir*2 - perp*9
                else a.tri.Visible = false end
            end
        end
    end
    local toRemove = {}
    for char in pairs(arrowData) do
        if not alive[char] then table.insert(toRemove, char) end
    end
    for _, char in ipairs(toRemove) do
        safeRemove(arrowData[char].tri)
        arrowData[char] = nil
    end
end

-- ================= LOOT ESP (расширенный) =================
local lootData = {}
local lootTargets = {containers={}, items={}, keys={}, exits={}}
local lastLootScan = 0

local function clearLootFor(obj)
    local d = lootData[obj]
    if d then
        for _, o in pairs(d) do safeRemove(o) end
        lootData[obj] = nil
    end
end

local function isContainerName(name)
    local n = name:lower()
    local words = {"case","crate","chest","bag","box","safe","container","loot","supply","stash","locker",
        "cache","drop","pickup","vault","coffer","strongbox","trunk","footlocker","armory","armoury",
        "reward","prize","treasure","briefcase","suitcase","register","medbag","cash"}
    for _, w in ipairs(words) do
        if n:find(w, 1, true) then return true end
    end
    return false
end

local function hasLootPrompt(obj)
    -- у настоящих кейсов часто есть ProximityPrompt
    local function check(inst)
        if inst:IsA("ProximityPrompt") then
            local txt = ((inst.ActionText or "").." "..(inst.ObjectText or "")):lower()
            if txt:find("open") or txt:find("loot") or txt:find("search") or txt:find("take")
            or txt:find("grab") or txt:find("use") or txt:find("steal") then
                return true
            end
        end
        return false
    end
    if check(obj) then return true end
    for _, d in ipairs(obj:GetDescendants()) do
        if check(d) then return true end
    end
    return false
end

local function isItemName(name)
    local n = name:lower()
    return n:find("item") or n:find("weapon") or n:find("armor") or n:find("med")
        or n:find("ammo") or n:find("loot") or n:find("collect")
end

local function isKeyName(name)
    local n = name:lower()
    return n:find("key") or n:find("keycard")
end

local function isExitName(name)
    local n = name:lower()
    local words = {"extract","extraction","evac","evacuate","escape","exit","exfil",
        "departure","endzone","extractpoint","portal","transition","gate"}
    for _, w in ipairs(words) do
        if n:find(w, 1, true) then return true end
    end
    return false
end

local function scanLoot()
    if not Config.LootESP then return end
    task.spawn(function()
        local containers, items, keys, exits = {}, {}, {}, {}
        local camPos = Camera.CFrame.Position
        local maxD = Config.LootRange
        local count = 0
        for _, obj in ipairs(workspace:GetDescendants()) do
            count = count + 1
            if count % 500 == 0 then task.wait() end
            if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("MeshPart") or obj:IsA("UnionOperation") then
                local name = obj.Name
                local pos = nil
                if obj:IsA("Model") then
                    local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                    if primary then pos = primary.Position end
                elseif obj:IsA("BasePart") then
                    pos = obj.Position
                end
                if pos and (pos - camPos).Magnitude <= maxD then
                    -- Выходы проверяем всегда (имя модели/части)
                    if Config.LootExtraction and isExitName(name) then
                        table.insert(exits, obj)
                    else
                        -- Кейсы: по имени ИЛИ по ProximityPrompt
                        if Config.LootContainers and (isContainerName(name) or hasLootPrompt(obj)) then
                            table.insert(containers, obj)
                        end
                        if Config.LootItems and isItemName(name) then table.insert(items, obj) end
                        if Config.LootKeys and isKeyName(name) then table.insert(keys, obj) end
                    end
                end
            end
        end
        lootTargets.containers = containers
        lootTargets.items = items
        lootTargets.keys = keys
        lootTargets.exits = exits
    end)
end

local function updateLootESP()
    if not (Config.LootESP and hasDrawing) then
        if next(lootData) then
            for obj in pairs(lootData) do clearLootFor(obj) end
        end
        return
    end
    local alive = {}
    local camPos = Camera.CFrame.Position
    local function process(list, color, labelText, size)
        local sz = size or 16
        for _, obj in ipairs(list) do
            if obj and obj.Parent then
                alive[obj] = true
                local pos
                if obj:IsA("Model") then
                    local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                    if not primary then continue end
                    pos = primary.Position
                else
                    pos = obj.Position
                end
                local screenPos, onScreen = Camera:WorldToViewportPoint(pos)
                if onScreen then
                    local d = lootData[obj]
                    if not d then
                        d = {box=Drawing.new("Square"), name=Drawing.new("Text")}
                        d.box.Thickness = 1.5
                        d.box.Color = color
                        d.box.Filled = false
                        d.name.Size = 11
                        d.name.Center = true
                        d.name.Outline = true
                        d.name.Color = color
                        lootData[obj] = d
                    end
                    d.box.Visible = true
                    d.box.Size = Vector2.new(sz, sz)
                    d.box.Position = Vector2.new(screenPos.X - sz/2, screenPos.Y - sz/2)
                    d.name.Visible = true
                    d.name.Text = labelText
                    d.name.Position = Vector2.new(screenPos.X, screenPos.Y - sz/2 - 15)
                else
                    local d = lootData[obj]
                    if d then d.box.Visible=false; d.name.Visible=false end
                end
            end
        end
    end
    process(lootTargets.containers, Color3.fromRGB(255,215,0), "CASE")
    process(lootTargets.items, Color3.fromRGB(255,165,0), "ITEM")
    process(lootTargets.keys, Color3.fromRGB(200,100,255), "KEY")
    process(lootTargets.exits, Color3.fromRGB(0,255,0), "EXIT", 22)

    local toRemove = {}
    for obj in pairs(lootData) do
        if not alive[obj] then table.insert(toRemove, obj) end
    end
    for _, obj in ipairs(toRemove) do clearLootFor(obj) end
end

-- ================= HOOKS (NoRecoil / NoSpread) =================
local hooksInstalled = false
local lastShotTime = 0

UIS.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        lastShotTime = os.clock()
    end
end)

local function installHooks()
    if hooksInstalled or not hookmetamethod then return end
    hooksInstalled = true

    pcall(function()
        local preShotCF = Camera.CFrame
        local oldNewIndex = hookmetamethod(game, "__newindex", function(self, key, value)
            if not unlocked then return oldNewIndex(self, key, value) end
            if Config.NoRecoil and self == Camera and key == "CFrame" and typeof(value) == "CFrame" then
                if (os.clock() - lastShotTime) < 0.15 then
                    return oldNewIndex(self, key, CFrame.new(value.Position) * preShotCF.Rotation)
                end
                preShotCF = value
            end
            return oldNewIndex(self, key, value)
        end)
    end)

    pcall(function()
        local oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            if not unlocked then return oldNamecall(self, ...) end
            if not Config.NoSpread then return oldNamecall(self, ...) end
            local method = getnamecallmethod and getnamecallmethod() or nil
            if method == "Raycast" and self == workspace then
                local origin, direction, params = ...
                if cachedAimTarget and cachedAimTarget.part then
                    local newDir = cachedAimTarget.part.Position - origin
                    if newDir.Magnitude > 0.1 then
                        return oldNamecall(self, origin, newDir.Unit * direction.Magnitude, params)
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
    end)
end

-- ================= OPTIMIZATION =================
local savedOpt = {
    grass = nil, shadows = nil, fogEnd = nil,
    parts = setmetatable({}, {__mode="k"}),
    particles = setmetatable({}, {__mode="k"}),
    effects = setmetatable({}, {__mode="k"}),
}

local function applyGrass(on)
    pcall(function()
        if on then
            if savedOpt.grass == nil then savedOpt.grass = workspace.Terrain.Decoration end
            workspace.Terrain.Decoration = false
        else
            if savedOpt.grass ~= nil then workspace.Terrain.Decoration = savedOpt.grass; savedOpt.grass = nil end
        end
    end)
end

local function applyShadows(on)
    pcall(function()
        if on then
            if savedOpt.shadows == nil then savedOpt.shadows = Lighting.GlobalShadows end
            if savedOpt.fogEnd == nil then savedOpt.fogEnd = Lighting.FogEnd end
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 1e6
        else
            if savedOpt.shadows ~= nil then Lighting.GlobalShadows = savedOpt.shadows; savedOpt.shadows = nil end
            if savedOpt.fogEnd ~= nil then Lighting.FogEnd = savedOpt.fogEnd; savedOpt.fogEnd = nil end
        end
    end)
end

local function applyEffects(on)
    pcall(function()
        if on then
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") then
                    if savedOpt.effects[v] == nil then savedOpt.effects[v] = v.Enabled end
                    v.Enabled = false
                end
            end
        else
            for obj, was in pairs(savedOpt.effects) do
                pcall(function() if obj.Parent then obj.Enabled = was end end)
            end
            savedOpt.effects = setmetatable({}, {__mode="k"})
        end
    end)
end

local function applyParticles(on)
    task.spawn(function()
        local count = 0
        if on then
            for _, obj in ipairs(workspace:GetDescendants()) do
                count = count + 1
                if count % 500 == 0 then task.wait() end
                if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
                or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("Trail") then
                    if savedOpt.particles[obj] == nil then savedOpt.particles[obj] = obj.Enabled end
                    obj.Enabled = false
                end
            end
        else
            for obj, was in pairs(savedOpt.particles) do
                pcall(function() if obj.Parent then obj.Enabled = was end end)
            end
            savedOpt.particles = setmetatable({}, {__mode="k"})
        end
    end)
end

local function isLeafOrBush(obj)
    if not (obj:IsA("BasePart") or obj:IsA("UnionOperation") or obj:IsA("MeshPart")) then return false end
    local n = obj.Name:lower()
    if n:find("trunk") or n:find("wood") or n:find("branch") or n:find("log") or n:find("bark") then return false end
    if n:find("fabric") or n:find("cloth") or n:find("cotton") or n:find("thread")
    or n:find("wool") or n:find("linen") then return false end
    if n:find("leaf") or n:find("leaves") or n:find("foliage")
    or n:find("bush") or n:find("shrub") or n:find("hedge")
    or n:find("plant") or n:find("fern") or n:find("vine")
    or n:find("petal") or n:find("pollen") or n:find("spring")
    or n:find("flower") or n:find("weed") then return true end
    return false
end

local function applyLeaves(on)
    task.spawn(function()
        local count = 0
        if on then
            pcall(function()
                if savedOpt.grass == nil then savedOpt.grass = workspace.Terrain.Decoration end
                workspace.Terrain.Decoration = false
            end)
            for _, obj in ipairs(workspace:GetDescendants()) do
                count = count + 1
                if count % 500 == 0 then task.wait() end
                if isLeafOrBush(obj) then
                    if savedOpt.parts[obj] == nil then savedOpt.parts[obj] = obj.Transparency end
                    obj.Transparency = 1
                end
                if obj:IsA("ParticleEmitter") then
                    local n = obj.Name:lower()
                    if n:find("leaf") or n:find("leaves") or n:find("petal") or n:find("pollen")
                    or n:find("spring") or n:find("flower") or n:find("foliage") then
                        if savedOpt.particles[obj] == nil then savedOpt.particles[obj] = obj.Enabled end
                        obj.Enabled = false
                    end
                end
            end
        else
            for obj, tr in pairs(savedOpt.parts) do
                pcall(function() if obj.Parent then obj.Transparency = tr end end)
            end
            savedOpt.parts = setmetatable({}, {__mode="k"})
            pcall(function()
                if savedOpt.grass ~= nil then
                    workspace.Terrain.Decoration = savedOpt.grass
                    savedOpt.grass = nil
                end
            end)
            for obj, was in pairs(savedOpt.particles) do
                pcall(function() if obj.Parent then obj.Enabled = was end end)
            end
            savedOpt.particles = setmetatable({}, {__mode="k"})
        end
    end)
end

-- ================= MAIN MENU =================
local MENU_W, MENU_H, MENU_H_COLLAPSED = 460, 370, 54
local Main, MenuBody, collapsed, uiscale, activeSlider = nil, nil, false, nil, nil

local function buildMenu()
    if Main then Main:Destroy() end
    Main = Instance.new("Frame")
    Main.Size = UDim2.fromOffset(MENU_W, MENU_H)
    Main.Position = UDim2.new(0.5, -MENU_W/2, 0.5, -MENU_H/2)
    Main.BackgroundColor3 = Color3.fromRGB(10,10,12)
    Main.BackgroundTransparency = Config.MenuTransparency
    Main.Active = true
    Main.ClipsDescendants = false
    Main.Visible = false
    Main.Parent = GUI
    corner(Main, 14)

    uiscale = Instance.new("UIScale", Main)
    uiscale.Scale = Config.MenuSize
    local ms = Instance.new("UIStroke", Main)
    ms.Color = Color3.fromRGB(220,25,45)
    ms.Thickness = 1.6

    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1,0,0,54)
    Header.BackgroundColor3 = Color3.fromRGB(18,18,22)
    Header.BorderSizePixel = 0
    Header.Parent = Main
    corner(Header, 14)
    local hLine = Instance.new("Frame")
    hLine.Size = UDim2.new(1,0,0,2)
    hLine.Position = UDim2.new(0,0,1,-2)
    hLine.BackgroundColor3 = Color3.fromRGB(220,25,45)
    hLine.BorderSizePixel = 0
    hLine.Parent = Header

    label(Header, "BY MOKEK", UDim2.fromOffset(14,6), UDim2.new(1,-90,0,22), Enum.Font.GothamBold, Color3.new(1,1,1), Enum.TextXAlignment.Left, 17)
    label(Header, "PROJECT DELTA v29.0", UDim2.fromOffset(14,28), UDim2.new(1,-90,0,14), Enum.Font.Gotham, Color3.fromRGB(220,45,65), Enum.TextXAlignment.Left, 10)

    local collapseBtn = Instance.new("TextButton")
    collapseBtn.Size = UDim2.fromOffset(26,26)
    collapseBtn.Position = UDim2.new(1,-64,0,14)
    collapseBtn.BackgroundColor3 = Color3.fromRGB(28,28,34)
    collapseBtn.Text = "-"
    collapseBtn.TextColor3 = Color3.new(1,1,1)
    collapseBtn.Font = Enum.Font.GothamBold
    collapseBtn.TextSize = 16
    collapseBtn.Parent = Header
    corner(collapseBtn, 6)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(26,26)
    closeBtn.Position = UDim2.new(1,-34,0,14)
    closeBtn.BackgroundColor3 = Color3.fromRGB(220,25,45)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.Parent = Header
    corner(closeBtn, 6)

    MenuBody = Instance.new("Frame")
    MenuBody.Size = UDim2.new(1,0,1,-54)
    MenuBody.Position = UDim2.new(0,0,0,54)
    MenuBody.BackgroundTransparency = 1
    MenuBody.Parent = Main

    collapseBtn.Activated:Connect(function()
        collapsed = not collapsed
        MenuBody.Visible = not collapsed
        Main.Size = collapsed and UDim2.fromOffset(MENU_W, MENU_H_COLLAPSED) or UDim2.fromOffset(MENU_W, MENU_H)
        collapseBtn.Text = collapsed and "+" or "-"
    end)
    closeBtn.Activated:Connect(function() Main.Visible=false; MenuBtn.Visible=true end)

    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(1,-20,0,32)
    TabBar.Position = UDim2.fromOffset(10,60)
    TabBar.BackgroundColor3 = Color3.fromRGB(18,18,22)
    TabBar.Parent = MenuBody
    corner(TabBar, 8)
    local tbl = Instance.new("UIListLayout", TabBar)
    tbl.FillDirection = Enum.FillDirection.Horizontal
    tbl.Padding = UDim.new(0,2)
    tbl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    tbl.VerticalAlignment = Enum.VerticalAlignment.Center

    local pages, tabs = {}, {}
    local function makePage()
        local p = Instance.new("ScrollingFrame")
        p.Size = UDim2.new(1,-20,1,-104)
        p.Position = UDim2.fromOffset(10,96)
        p.BackgroundTransparency = 1
        p.BorderSizePixel = 0
        p.ScrollBarThickness = 2
        p.ScrollBarImageColor3 = Color3.fromRGB(220,25,45)
        p.AutomaticCanvasSize = Enum.AutomaticSize.Y
        p.CanvasSize = UDim2.new(0,0,0,0)
        p.Visible = false
        p.Parent = MenuBody
        local l = Instance.new("UIListLayout", p)
        l.Padding = UDim.new(0,6)
        l.SortOrder = Enum.SortOrder.LayoutOrder
        return p
    end

    pages.AIM = makePage()
    pages.ESP = makePage()
    pages.LOOT = makePage()
    pages.WPN = makePage()
    pages.OPT = makePage()
    pages.SET = makePage()

    local function selectTab(id)
        for tid, btn in pairs(tabs) do
            btn.BackgroundColor3 = (tid==id) and Color3.fromRGB(220,25,45) or Color3.fromRGB(26,26,32)
        end
        for pid, page in pairs(pages) do page.Visible = (pid==id) end
    end

    for _, tab in ipairs({
        {id="AIM", txt=L("aimTab")}, {id="ESP", txt=L("espTab")}, {id="LOOT", txt=L("lootTab")},
        {id="WPN", txt=L("wpnTab")}, {id="OPT", txt=L("optTab")}, {id="SET", txt=L("setTab")},
    }) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1/6,-3,1,-6)
        b.BackgroundColor3 = Color3.fromRGB(26,26,32)
        b.Text = tab.txt
        b.TextColor3 = Color3.new(1,1,1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.Parent = TabBar
        corner(b, 6)
        tabs[tab.id] = b
        b.Activated:Connect(function() selectTab(tab.id) end)
    end
    selectTab("AIM")

    local function addToggle(parent, text, key, onChange)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1,-4,0,40)
        row.BackgroundColor3 = Color3.fromRGB(18,18,22)
        row.Parent = parent
        corner(row, 8)
        label(row, text, UDim2.fromOffset(12,0), UDim2.new(1,-70,1,0), Enum.Font.Gotham, Color3.new(1,1,1), Enum.TextXAlignment.Left, 13)
        local track = Instance.new("Frame")
        track.Size = UDim2.fromOffset(38,20)
        track.Position = UDim2.new(1,-50,0.5,-10)
        track.BackgroundColor3 = Color3.fromRGB(38,38,46)
        track.Parent = row
        corner(track, 10)
        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(16,16)
        knob.Position = UDim2.fromOffset(2,2)
        knob.BackgroundColor3 = Color3.new(1,1,1)
        knob.Parent = track
        corner(knob, 8)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromScale(1,1)
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.Parent = row
        local function refresh()
            local on = Config[key]
            track.BackgroundColor3 = on and Color3.fromRGB(220,25,45) or Color3.fromRGB(38,38,46)
            knob.Position = on and UDim2.fromOffset(20,2) or UDim2.fromOffset(2,2)
            row.BackgroundColor3 = on and Color3.fromRGB(32,12,18) or Color3.fromRGB(18,18,22)
            if key == "Aimbot" then updateQuickAimBtn() end
            if key == "ShowAimBtn" then AimQuickBtn.Visible = unlocked and Config.ShowAimBtn end
        end
        refresh()
        btn.Activated:Connect(function()
            Config[key] = not Config[key]
            refresh()
            if onChange then onChange(Config[key]) end
        end)
    end

    local function addSlider(parent, text, key, min, max, step, fmt)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1,-4,0,56)
        row.BackgroundColor3 = Color3.fromRGB(18,18,22)
        row.Parent = parent
        corner(row, 8)
        label(row, text, UDim2.fromOffset(12,5), UDim2.new(1,-100,0,18), Enum.Font.Gotham, Color3.new(1,1,1), Enum.TextXAlignment.Left, 13)
        local valLbl = label(row, fmt and fmt(Config[key]) or tostring(Config[key]), UDim2.new(1,-96,0,5), UDim2.fromOffset(84,18), Enum.Font.GothamBold, Color3.fromRGB(230,50,70), Enum.TextXAlignment.Right, 13)
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1,-24,0,5)
        bar.Position = UDim2.new(0,12,1,-16)
        bar.BackgroundColor3 = Color3.fromRGB(38,38,46)
        bar.Parent = row
        corner(bar, 3)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((Config[key]-min)/(max-min),0,1,0)
        fill.BackgroundColor3 = Color3.fromRGB(220,25,45)
        fill.Parent = bar
        corner(fill, 3)
        local hit = Instance.new("TextButton")
        hit.Size = UDim2.new(1,0,0,28)
        hit.Position = UDim2.new(0,0,0.5,-14)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.Parent = bar
        local function setFromX(x)
            local ratio = math.clamp((x - bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1), 0, 1)
            local v = min + (max-min)*ratio
            if step>0 then v = math.floor(v/step+0.5)*step end
            Config[key] = v
            fill.Size = UDim2.new(ratio,0,1,0)
            valLbl.Text = fmt and fmt(v) or tostring(v)
            if key=="MenuSize" and uiscale then uiscale.Scale = v end
            if key=="MenuTransparency" and Main then Main.BackgroundTransparency = v end
        end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
                activeSlider = setFromX
                setFromX(input.Position.X)
            end
        end)
    end

    local function addButton(parent, text, cb, isRed)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1,-4,0,38)
        b.BackgroundColor3 = isRed and Color3.fromRGB(200,20,40) or Color3.fromRGB(24,24,30)
        b.Text = text
        b.TextColor3 = Color3.new(1,1,1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.Parent = parent
        corner(b, 8)
        local bStroke = Instance.new("UIStroke", b)
        bStroke.Color = isRed and Color3.fromRGB(255,80,90) or Color3.fromRGB(220,25,45)
        bStroke.Thickness = 1
        b.Activated:Connect(function() cb(b) end)
        return b
    end

    -- AIM
    addToggle(pages.AIM, L("aimbot"), "Aimbot")
    addToggle(pages.AIM, L("showAimBtn"), "ShowAimBtn")
    addToggle(pages.AIM, L("lockAim"), "LockAim")
    addToggle(pages.AIM, L("wallCheck"), "WallCheck")
    addToggle(pages.AIM, L("teamCheck"), "TeamCheck")
    addToggle(pages.AIM, L("npcAim"), "NPCAim")
    addToggle(pages.AIM, L("showFOV"), "ShowFOV")
    addSlider(pages.AIM, L("fov"), "FOV", 30, 400, 5)
    addSlider(pages.AIM, L("smooth"), "Smoothness", 0.05, 0.6, 0.01, function(v) return string.format("%.2f",v) end)
    addSlider(pages.AIM, L("aimbotRange"), "AimbotRange", 50, 500, 25)
    addSlider(pages.AIM, L("npcAimRange"), "NPCAimRange", 50, 500, 25)
    addButton(pages.AIM, L("target")..": "..Config.TargetPart, function(b)
        local opts = {"Head","HumanoidRootPart","UpperTorso","Torso"}
        local i=1
        for j,k in ipairs(opts) do if k==Config.TargetPart then i=j break end end
        i = (i%#opts)+1
        Config.TargetPart = opts[i]
        b.Text = L("target")..": "..Config.TargetPart
    end)
    addButton(pages.AIM, L("undetected").." (CLOSE)", closeScript, true)

    -- ESP
    addToggle(pages.ESP, L("playerESP"), "ESP")
    addToggle(pages.ESP, L("showBox"), "ShowBox")
    addToggle(pages.ESP, L("showName"), "ShowName")
    addToggle(pages.ESP, L("showDist"), "ShowDist")
    addToggle(pages.ESP, L("showHealth"), "ShowHealth")
    addToggle(pages.ESP, L("showSkeleton"), "ShowSkeleton")
    addToggle(pages.ESP, L("showArrows"), "ShowArrows")
    addSlider(pages.ESP, L("espRange"), "ESPRange", 50, 500, 25)
    addToggle(pages.ESP, L("npcESP"), "NPCESP")
    addSlider(pages.ESP, L("npcESPRange"), "NPCESPRange", 50, 500, 25)

    -- LOOT
    addToggle(pages.LOOT, L("lootESP"), "LootESP")
    addToggle(pages.LOOT, L("lootContainers"), "LootContainers")
    addToggle(pages.LOOT, L("lootItems"), "LootItems")
    addToggle(pages.LOOT, L("lootKeys"), "LootKeys")
    addToggle(pages.LOOT, L("lootExtraction"), "LootExtraction")
    addSlider(pages.LOOT, L("lootRange"), "LootRange", 50, 500, 25)

    -- WEAPON
    addToggle(pages.WPN, L("noRecoil"), "NoRecoil", function(on) if on then installHooks() end end)
    addToggle(pages.WPN, L("noSpread"), "NoSpread", function(on) if on then installHooks() end end)

    -- OPT
    addToggle(pages.OPT, L("noGrass"), "NoGrass", applyGrass)
    addToggle(pages.OPT, L("noShadows"), "NoShadows", applyShadows)
    addToggle(pages.OPT, L("noEffects"), "NoEffects", applyEffects)
    addToggle(pages.OPT, L("noParticles"), "NoParticles", applyParticles)
    addToggle(pages.OPT, L("noLeaves"), "NoLeaves", applyLeaves)

    -- SET
    addButton(pages.SET, L("undetected").." (CLOSE)", closeScript, true)
    addSlider(pages.SET, L("menuSize"), "MenuSize", 0.6, 1.4, 0.05, function(v) return string.format("%.2f",v) end)
    addSlider(pages.SET, L("menuTransp"), "MenuTransparency", 0, 0.7, 0.05, function(v) return string.format("%.2f",v) end)
    addButton(pages.SET, L("language")..": "..Lang, function()
        Lang = (Lang=="RU") and "EN" or "RU"
        buildMenu()
        Main.Visible = true
        MenuBtn.Visible = false
        refreshKeyLang()
    end)

    Header.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
            if input.Target and input.Target:IsA("TextButton") then return end
            dragTarget = Main
            dragStart = input.Position
            startPos = Main.Position
            dragMoved = false
            dragOnTap = nil
            dragIsTapDrag = false
        end
    end)
end

UIS.InputChanged:Connect(function(input)
    if activeSlider and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement) then
        activeSlider(input.Position.X)
    end
end)
UIS.InputEnded:Connect(function(input)
    if activeSlider and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1) then
        activeSlider = nil
    end
end)

bindDrag(MenuBtn, true, function()
    if unlocked and Main then Main.Visible=true; MenuBtn.Visible=false end
end)

local function tryUnlock()
    if keyBox.Text == CORRECT_KEY then
        unlocked = true
        KeyFrame:Destroy()
        buildMenu()
        Main.Visible = true
        MenuBtn.Visible = true
        AimQuickBtn.Visible = Config.ShowAimBtn
        updateQuickAimBtn()
    else
        keyBox.Text = ""
        keyHint.Text = L("wrong")
        task.delay(2, function() if keyHint and keyHint.Parent then keyHint.Text="" end end)
    end
end
keyBtn.Activated:Connect(tryUnlock)
keyBox.FocusLost:Connect(function(enter) if enter then tryUnlock() end end)

-- ================= MAIN LOOP =================
local frame = 0

RunService.RenderStepped:Connect(function()
    if not unlocked then return end
    frame = frame + 1

    -- ESP / стрелки / лут раз в 4 кадра
    if frame % 4 == 0 then
        updateESP()
        updateArrows()
        updateLootESP()
    end

    -- Пересчёт цели раз в 3 кадра
    if frame % 3 == 0 then
        cachedAimTarget = getAimTarget()
    end

    if cachedAimTarget and cachedAimTarget.part then
        local goal = CFrame.new(Camera.CFrame.Position, cachedAimTarget.part.Position)
        if Config.LockAim then
            Camera.CFrame = goal
        else
            Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(Config.Smoothness, 0.01, 1))
        end
    end

    if fovCircle then
        fovCircle.Visible = (Config.Aimbot or Config.NPCAim) and Config.ShowFOV
        if fovCircle.Visible then
            fovCircle.Position = Camera.ViewportSize/2
            fovCircle.Radius = Config.FOV
        end
    end

    -- Loot scan раз в 1.5 сек
    if Config.LootESP and os.clock() - lastLootScan > 1.5 then
        lastLootScan = os.clock()
        scanLoot()
    end
end)

print("[by mokek] PROJECT DELTA v29.0 loaded")
