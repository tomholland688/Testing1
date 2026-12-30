-- CNP PANEL v.1.0
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

if _G.CNPCleanup then pcall(_G.CNPCleanup) end

local rgb = Color3.fromRGB
local CYAN, CARD, CARD_ON, BG = rgb(0,210,240), rgb(34,48,76), rgb(14,130,185), rgb(20,26,44)
local DARK, GREEN, GREY, WHITE = rgb(20,20,24), rgb(35,175,80), rgb(90,90,100), rgb(255,255,255)

local function new(class, props, parent, radius)
    local o = Instance.new(class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    if radius then
        new("UICorner", {CornerRadius = UDim.new(0, radius)}, o)
    end
    return o
end

local function label(class, str, x, y, w, h, parent, bg, size)
    return new(class, {Text=str, Position=UDim2.new(0,x,0,y), Size=UDim2.new(0,w,0,h),
        BackgroundColor3=bg or BG, BackgroundTransparency=bg and 0 or 1,
        TextColor3=WHITE, Font=Enum.Font.GothamBold, TextSize=size or 12}, parent, 6)
end

local function screen(name)
    return new("ScreenGui", {Name=name, ResetOnSpawn=false}, LP:WaitForChild("PlayerGui"))
end

local function connect(list, sig, fn) table.insert(list, sig:Connect(fn)) end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end
local function isMove(i, active)
    return active and (i == active or i.UserInputType == Enum.UserInputType.MouseMovement)
end

local function draggable(list, handle, target, onTap)
    local active, start, origin, moved
    handle.Active = true
    connect(list, handle.InputBegan, function(i)
        if isPress(i) then active, start, origin, moved = i, i.Position, target.Position, false end
    end)
    connect(list, UIS.InputChanged, function(i)
        if not isMove(i, active) then return end
        local d = i.Position - start
        if d.Magnitude > 8 then moved = true end
        if moved then
            target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
    connect(list, UIS.InputEnded, function(i)
        if i == active then
            active = nil
            if not moved and onTap then onTap() end
        end
    end)
end

local function getHum()
    local c = LP.Character
    if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart"), c
end

local function window(list, gui, title, w, h)
    local f = new("Frame", {Size=UDim2.new(0,w,0,h), Position=UDim2.new(0.5,-w/2,0.4,0), BackgroundColor3=DARK}, gui, 10)
    local head = label("TextLabel", "   " .. title, 0, 0, w - 34, 28, f)
    head.TextXAlignment = Enum.TextXAlignment.Left
    local min = label("TextButton", "-", w - 30, 4, 24, 20, f, rgb(45,45,50))
    local body = new("Frame", {Size=UDim2.new(1,0,1,-28), Position=UDim2.new(0,0,0,28), BackgroundTransparency=1}, f)
    draggable(list, head, f)
    connect(list, min.Activated, function()
        body.Visible = not body.Visible
        f.Size = UDim2.new(0, w, 0, body.Visible and h or 28)
        min.Text = body.Visible and "-" or "+"
    end)
    return body
end

local function stopper(list, gui)
    return function()
        for _, c in ipairs(list) do c:Disconnect() end
        gui:Destroy()
        local hum = getHum()
        if hum then hum.WalkSpeed = 17 end
    end
end

-- ========== AIR SPEED ==========
local function startAir()
    local list, gui = {}, screen("AirSpeedGui")
    local body = window(list, gui, "Air Speed", 240, 130)
    local on, speed, sliding = true, 50, nil

    local toggle = label("TextButton", "ON", 10, 4, 220, 32, body, GREEN, 14)
    local track = new("Frame", {Position=UDim2.new(0,10,0,54), Size=UDim2.new(0,220,0,8), BackgroundColor3=rgb(60,60,60), Active=true}, body, 4)
    local fill = new("Frame", {BackgroundColor3=rgb(50,130,255)}, track, 4)
    local knob = new("Frame", {Size=UDim2.new(0,18,0,18), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=WHITE}, track, 9)
    local info = label("TextLabel", "", 0, 72, 240, 20, body)

    local function setAlpha(a)
        a = math.clamp(a, 0, 1)
        speed = math.floor(17 + 83 * a + 0.5)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        info.Text = "Speed: " .. speed
    end
    local function fromInput(i) setAlpha((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X) end
    setAlpha(33 / 83)

    local function begin(i)
        if isPress(i) then sliding = i; fromInput(i) end
    end
    connect(list, track.InputBegan, begin)
    connect(list, knob.InputBegan, begin)
    connect(list, UIS.InputChanged, function(i) if isMove(i, sliding) then fromInput(i) end end)
    connect(list, UIS.InputEnded, function(i) if i == sliding then sliding = nil end end)

    connect(list, toggle.Activated, function()
        on = not on
        toggle.Text = on and "ON" or "OFF"
        toggle.BackgroundColor3 = on and GREEN or rgb(190,50,50)
    end)

    connect(list, RunService.Heartbeat, function()
        local hum = getHum()
        if not hum then return end
        local fly = hum.FloorMaterial == Enum.Material.Air and hum.MoveDirection.Magnitude > 0
        hum.WalkSpeed = (on and fly) and speed or 17
    end)

    return stopper(list, gui)
end

-- ========== CNP SG V1 ==========
local function startSG()
    local list, gui = {}, screen("DeltaSGCNP")
    local body = window(list, gui, "DELTA SG CNP", 200, 108)
    local on, cur, flickUntil, lastCam = true, 17, 0, nil

    local info = label("TextLabel", "SG: 0%  |  17", 12, 0, 176, 22, body)
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextColor3 = rgb(120,220,160)
    local bar = new("Frame", {Position=UDim2.new(0,12,0,28), Size=UDim2.new(0,176,0,6), BackgroundColor3=rgb(40,40,48)}, body, 3)
    local fill = new("Frame", {Size=UDim2.new(0,0,1,0), BackgroundColor3=GREEN}, bar, 3)
    local btn = label("TextButton", "ON", 12, 42, 176, 32, body, GREEN, 13)

    connect(list, btn.Activated, function()
        on = not on
        btn.Text = on and "ON" or "OFF"
        btn.BackgroundColor3 = on and GREEN or GREY
        local hum = getHum()
        if not on and hum then hum.WalkSpeed = 17; cur = 17 end
    end)

    connect(list, UIS.InputChanged, function(i, gp)
        if gp or not on then return end
        if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local look = workspace.CurrentCamera.CFrame.LookVector
        if lastCam and math.deg(math.acos(math.clamp(lastCam:Dot(look), -1, 1))) >= 25 then
            flickUntil = os.clock() + 0.35
        end
        lastCam = look
    end)

    local function onStairs(root, char)
        if not root then return false end
        local p = RaycastParams.new()
        p.FilterType = Enum.RaycastFilterType.Exclude
        p.FilterDescendantsInstances = {char}
        local hit = workspace:Raycast(root.Position - Vector3.new(0,2,0), root.CFrame.LookVector * 3, p)
        if not hit then return false end
        local y = math.abs(hit.Normal.Y)
        return y > 0.15 and y < 0.95
    end

    connect(list, RunService.Heartbeat, function()
        local hum, root, char = getHum()
        if not hum or not on then
            info.Text = "SG: OFF"
            fill.Size = UDim2.new(0,0,1,0)
            return
        end
        local s = hum:GetState()
        local air = s == Enum.HumanoidStateType.Jumping or s == Enum.HumanoidStateType.Freefall
            or s == Enum.HumanoidStateType.Landed
        local target = 17
        if hum.MoveDirection.Magnitude > 0.1 then
            if air then target = onStairs(root, char) and 65 or 24 end
            if os.clock() < flickUntil then
                target = air and 75 or math.max(target, 24)
            end
        end
        cur = cur + (target - cur) * 0.25
        hum.WalkSpeed = cur
        local pct = math.clamp(math.floor((cur - 17) / 58 * 100), 0, 100)
        info.Text = string.format("SG: %d%%  |  %.0f", pct, cur)
        fill.Size = UDim2.new(pct / 100, 0, 1, 0)
    end)

    return stopper(list, gui)
end

-- ========== PANEL ==========
local hubList, hub = {}, screen("DeltaCNPPanel")
local panel = new("Frame", {Size=UDim2.new(0,420,0,240), AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.new(0.5,0,0.15,120), BackgroundColor3=BG}, hub, 8)
local scale = new("UIScale", {Scale=1}, panel)

local head = label("TextLabel", "", 0, 0, 380, 40, panel, nil, 16)
head.RichText = true
head.Text = '   CNP PANEL\n   <font size="11" color="#00D2F0">v.1.0</font>'
head.TextXAlignment = Enum.TextXAlignment.Left
local close = label("TextButton", "-", 384, 7, 28, 26, panel, CARD)
new("Frame", {Position=UDim2.new(0,0,0,40), Size=UDim2.new(1,0,0,2), BackgroundColor3=CYAN}, panel)

local tabs, pages = {}, {speed={}, avatar={}, gear={}, move={}}
local function showTab(name)
    for key, list in pairs(pages) do
        for _, b in ipairs(list) do b.Visible = key == name end
        tabs[key].BackgroundColor3 = key == name and CARD_ON or CARD
    end
end
local function makeTab(key, text, x)
    tabs[key] = label("TextButton", text, x, 50, 98, 24, panel, CARD, 11)
    connect(hubList, tabs[key].Activated, function() showTab(key) end)
end
makeTab("speed", "SPEED GLITCH", 8)
makeTab("avatar", "AVATAR", 110)
makeTab("gear", "GEAR/TOYS", 212)
makeTab("move", "MOVEMENT", 314)

local function pageCard(page, text, x, y)
    local b = label("TextButton", text, x, y, 198, 44, panel, CARD)
    table.insert(pages[page], b)
    return b
end
local function setCard(b, name, on)
    b.Text = name .. "      ●  " .. (on and "ON" or "OFF")
    b.BackgroundColor3 = on and CARD_ON or CARD
end

-- tombol yang memuat script luar
local function loader(b, name, url, before)
    local state = {done=false}
    b.Text = name .. "      ▶"
    connect(hubList, b.Activated, function()
        if state.done then return end
        state.done = true
        if before then before() end
        b.Text = "MEMUAT..."
        task.spawn(function()
            local ok = pcall(function() loadstring(game:HttpGet(url))() end)
            state.done = ok
            b.Text = name .. (ok and "      ✓" or " GAGAL")
        end)
    end)
    return function()
        state.done = false
        b.Text = name .. "      ▶"
    end
end

-- ----- SPEED GLITCH -----
local current, stop = nil, nil
local cards = {}
local coilSpeed = false

local function select(key)
    if stop then stop(); stop = nil end
    current = (current ~= key) and key or nil
    if current then
        local hum = getHum()
        if coilSpeed and hum then hum:UnequipTools() end
        stop = cards[current].start()
    end
    for k, c in pairs(cards) do setCard(c.button, c.name, current == k) end
end

local function card(key, name, x, start)
    local b = pageCard("speed", "", x, 82)
    cards[key] = {button=b, name=name, start=start}
    setCard(b, name, false)
    connect(hubList, b.Activated, function() select(key) end)
end

card("air", "AIR SPEED", 8, startAir)
card("sg", "CNP SG V1", 214, startSG)

local sg12Btn = pageCard("speed", "", 8, 132)
loader(sg12Btn, "SG V1.2", "https://scriptblox.com/raw/Universal-Script-Speed-Glitch-REVAMP-204580",
    function() if current then select(current) end end)

-- ----- AVATAR -----
local headBtn = pageCard("avatar", "HEADLESS      ●  OFF", 8, 82)
local korBtn = pageCard("avatar", "KORBLOX      ●  OFF", 214, 82)
local copyBtn = pageCard("avatar", "", 8, 132)
loader(copyBtn, "AVATAR COPIER", "https://scriptblox.com/raw/Universal-Script-Avatar-Copier-231547")
local emoteBtn = pageCard("avatar", "", 214, 132)
loader(emoteBtn, "EMOTE", "https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua")

local headOn, headSaved = false, {}
local function hideHead()
    local h = LP.Character and LP.Character:FindFirstChild("Head")
    if not h then return end
    local items = {h}
    for _, d in ipairs(h:GetChildren()) do
        if d:IsA("Decal") then table.insert(items, d) end
    end
    for _, o in ipairs(items) do
        if headSaved[o] == nil then headSaved[o] = o.Transparency end
        o.Transparency = 1
    end
end
local function showHead()
    for o, t in pairs(headSaved) do o.Transparency = t end
    headSaved = {}
end
connect(hubList, headBtn.Activated, function()
    headOn = not headOn
    if not headOn then showHead() end
    setCard(headBtn, "HEADLESS", headOn)
end)

local korOn, korSaved = false, {}
local function change(part, props)
    if not korSaved[part] then
        local old = {}
        for k in pairs(props) do old[k] = part[k] end
        korSaved[part] = old
    end
    for k, v in pairs(props) do part[k] = v end
end
local function applyKorblox()
    return pcall(function()
        local c = LP.Character
        change(c.RightFoot, {MeshId="rbxassetid://902942089", Transparency=1})
        change(c.RightLowerLeg, {MeshId="rbxassetid://902942093", Transparency=1})
        change(c.RightUpperLeg, {MeshId="rbxassetid://902942096", TextureID="rbxassetid://902843398"})
    end)
end
local function removeKorblox()
    for part, old in pairs(korSaved) do
        for k, v in pairs(old) do pcall(function() part[k] = v end) end
    end
    korSaved = {}
end
connect(hubList, korBtn.Activated, function()
    korOn = not korOn
    if korOn and not applyKorblox() then
        korOn = false
        removeKorblox()
        setCard(korBtn, "KORBLOX", false)
        korBtn.Text = "KORBLOX GAGAL"
        return
    end
    if not korOn then removeKorblox() end
    setCard(korBtn, "KORBLOX", korOn)
end)

-- ----- GEAR/TOYS -----
local carpetBtn = pageCard("gear", "", 8, 82)
local resetCarpet = loader(carpetBtn, "MAGIC CARPET", "https://scriptblox.com/raw/Universal-Script-Open-Source-227632")

local gravSaved = nil
local speedCoil = {
    name="SPEED COIL", button=pageCard("gear", "SPEED COIL      ●  OFF", 214, 82),
    color=rgb(255,60,60),
    equip=function()
        if current then select(current) end
        coilSpeed = true
    end,
    unequip=function()
        if not coilSpeed then return end
        coilSpeed = false
        local hum = getHum()
        if hum and not current then hum.WalkSpeed = 17 end
    end
}
local gravCoil = {
    name="GRAVITY COIL", button=pageCard("gear", "GRAVITY COIL      ●  OFF", 8, 132),
    color=rgb(60,140,255),
    equip=function()
        if not gravSaved then gravSaved = workspace.Gravity end
        workspace.Gravity = 60
    end,
    unequip=function()
        if gravSaved then workspace.Gravity = gravSaved; gravSaved = nil end
    end
}

local function removeCoil(c)
    if c.tool then
        c.unequip()
        c.tool:Destroy()
        c.tool = nil
    end
end
local function giveCoil(c)
    removeCoil(c)
    local tool = new("Tool", {Name=c.name, CanBeDropped=false})
    local handle = new("Part", {Name="Handle", Size=Vector3.new(1,1.6,1), Color=c.color,
        Material=Enum.Material.Neon, CanCollide=false, Massless=true}, tool)
    new("CylinderMesh", {}, handle)
    tool.Equipped:Connect(c.equip)
    tool.Unequipped:Connect(c.unequip)
    tool.Parent = LP:WaitForChild("Backpack")
    c.tool = tool
end
for _, c in ipairs({speedCoil, gravCoil}) do
    connect(hubList, c.button.Activated, function()
        c.on = not c.on
        if c.on then giveCoil(c) else removeCoil(c) end
        setCard(c.button, c.name, c.on)
    end)
end

local bombBtn = pageCard("gear", "", 214, 132)
local resetBomb = loader(bombBtn, "GOLD BOMB", "https://scriptblox.com/raw/Universal-Script-Gold-bomb-jump-222888")

-- ----- MOVEMENT -----
local oldBtn = pageCard("move", "OLD ANIMATIONS      ●  OFF", 8, 82)
local oldOn, oldValue = false, nil

local function setAnims(restore)
    local ok = pcall(function()
        if restore then
            if oldValue then workspace.Retargeting = oldValue end
        else
            if not oldValue then oldValue = workspace.Retargeting end
            loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Old-2021-Roblox-Animations-241246"))()
        end
    end)
    return ok
end

connect(hubList, oldBtn.Activated, function()
    oldOn = not oldOn
    local ok = setAnims(not oldOn)
    if not ok then oldOn = false end
    setCard(oldBtn, "OLD ANIMATIONS", oldOn)
    if not ok then oldBtn.Text = "OLD ANIMATIONS GAGAL" end
end)

local shiftBtn = pageCard("move", "2023 SHIFTLOCK      ●  OFF", 214, 82)
local shiftOn, shiftSaved = false, {}
local function applyShift()
    local hum = getHum()
    if not hum then return end
    if shiftSaved[hum] == nil then shiftSaved[hum] = hum.AutomaticScalingEnabled end
    hum.AutomaticScalingEnabled = false
end
local function removeShift()
    for hum, value in pairs(shiftSaved) do hum.AutomaticScalingEnabled = value end
    shiftSaved = {}
end
connect(hubList, shiftBtn.Activated, function()
    shiftOn = not shiftOn
    if not shiftOn then removeShift() end
    setCard(shiftBtn, "2023 SHIFTLOCK", shiftOn)
end)

local shaderBtn = pageCard("move", "", 8, 132)
loader(shaderBtn, "SIMPLE SHADER", "https://scriptblox.com/raw/Universal-Script-Simple-Shader-37434")

local fontBtn = pageCard("move", "", 214, 132)
loader(fontBtn, "STARBORN FONT", "https://scriptblox.com/raw/Universal-Script-Starborn-Font-82787")

-- ----- TTF FONT (pakai link .ttf sendiri) -----
local ttfBtn = pageCard("move", "TTF FONT      ●  OFF", 8, 182)
local ttfList, ttfGui, ttfConn, ttfSaved = {}, nil, nil, {}

local function restoreFont()
    if ttfConn then ttfConn:Disconnect(); ttfConn = nil end
    for o, face in pairs(ttfSaved) do pcall(function() o.FontFace = face end) end
    ttfSaved = {}
end

local function applyFont(url)
    return pcall(function()
        local id = "cnp_font_" .. os.time()
        writefile(id .. ".ttf", game:HttpGet(url))
        writefile(id .. ".json", HttpService:JSONEncode({
            name = "CNPFont",
            faces = {{name="Regular", weight=400, style="normal", assetId=getcustomasset(id .. ".ttf")}}
        }))
        local font = Font.new(getcustomasset(id .. ".json"))
        restoreFont()
        local function set(o)
            if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox"))
            and not string.find(tostring(o.FontFace), "BuilderIcons") then
                ttfSaved[o] = o.FontFace
                o.FontFace = font
            end
        end
        local pg = LP:WaitForChild("PlayerGui")
        for _, o in ipairs(pg:GetDescendants()) do set(o) end
        ttfConn = pg.DescendantAdded:Connect(set)
    end)
end

local function closeFont()
    for _, c in ipairs(ttfList) do c:Disconnect() end
    ttfList = {}
    if ttfGui then ttfGui:Destroy(); ttfGui = nil end
    restoreFont()
end

local function openFont()
    ttfGui = screen("CNPFontGui")
    local body = window(ttfList, ttfGui, "TTF Font", 260, 112)
    local box = label("TextBox", "", 10, 4, 240, 32, body, CARD, 11)
    box.PlaceholderText = "Tempel link .ttf di sini"
    box.ClearTextOnFocus = false
    box.TextTruncate = Enum.TextTruncate.AtEnd
    local apply = label("TextButton", "PASANG", 10, 44, 240, 32, body, GREEN, 13)
    connect(ttfList, apply.Activated, function()
        apply.Text = "MEMUAT..."
        task.spawn(function()
            local ok = applyFont(box.Text)
            apply.Text = ok and "TERPASANG ✓" or "GAGAL, CEK LINK"
        end)
    end)
end

connect(hubList, ttfBtn.Activated, function()
    local on = not ttfGui
    if on then openFont() else closeFont() end
    setCard(ttfBtn, "TTF FONT", on)
end)

-- ----- LOOP & RESPAWN -----
connect(hubList, RunService.Heartbeat, function()
    if headOn then hideHead() end
    if shiftOn then applyShift() end
    local hum = getHum()
    if coilSpeed and 
