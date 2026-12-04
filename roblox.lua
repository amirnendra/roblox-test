--// DARXX | Patrol Sim ESP Hub (Delta)
if getgenv and getgenv().DARXX_UNLOAD then pcall(getgenv().DARXX_UNLOAD) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--// THEME
local C = {
    BG = Color3.fromRGB(13, 13, 17), Panel = Color3.fromRGB(19, 19, 25),
    Item = Color3.fromRGB(26, 26, 34), Item2 = Color3.fromRGB(40, 40, 52),
    Border = Color3.fromRGB(46, 46, 60), Accent = Color3.fromRGB(235, 60, 90),
    Text = Color3.fromRGB(225, 225, 235), Dim = Color3.fromRGB(130, 130, 150),
}

--// SETTINGS
local function charCfg(col)
    return {Enabled = true, Box3D = true, Box2D = false, Fill = false, Name = true, Health = true,
        HealthText = false, Distance = true, Tool = false, Tracer = false, Skeleton = false,
        HeadDot = false, Chams = false, Color = col}
end
local S = {
    Player = charCfg(Color3.fromRGB(255, 70, 70)),
    NPC = charCfg(Color3.fromRGB(255, 170, 40)),
    Car = {Enabled = true, Box3D = true, Box2D = false, Fill = false, Name = true, Distance = true,
        Tracer = false, Chams = false, Color = Color3.fromRGB(70, 170, 255)},
}
S.Player.Tool = true
S.Player.Skeleton = true
S.NPC.Health = false
local G = {Enabled = true, TeamCheck = false, TeamColor = false, Rainbow = false, MaxDistance = 1500,
    TextSize = 13, Thickness = 1, TracerOrigin = "Bottom"}
local M = {Crosshair = false, Watermark = true, FOV = false, FOVValue = 90, Fullbright = false, NoFog = false,
    Speed = false, SpeedValue = 32, Fly = false, FlySpeed = 60, Noclip = false, InfJump = false, AntiAFK = true}

local Conn, PEnts, Ents = {}, {}, {}
local running = true
local function conn(sig, fn) local c = sig:Connect(fn) table.insert(Conn, c) return c end

--// UTIL
local function make(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end
local function draw(t, p)
    local o = Drawing.new(t)
    for k, v in pairs(p) do o[k] = v end
    return o
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

--// ROOT GUI
local gui = make("ScreenGui", {Name = "DARXX", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, nil)
local okp = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okp or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
local ChamFolder = make("Folder", {Name = "Chams"}, gui)

--// ESP CORE
local R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local R6 = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}

local EDGES = {}
for i = 0, 7 do
    if i % 2 == 0 then table.insert(EDGES, {i + 1, i + 2}) end
    if math.floor(i / 2) % 2 == 0 then table.insert(EDGES, {i + 1, i + 3}) end
    if i < 4 then table.insert(EDGES, {i + 1, i + 5}) end
end
local CHAR_SIZE = Vector3.new(4, 5.6, 2)

local function newObj()
    local d = {shown = false, skelOn = false, Edges = {}, Skel = {}}
    for i = 1, 12 do d.Edges[i] = draw("Line", {Visible = false}) end
    for i = 1, 14 do d.Skel[i] = draw("Line", {Visible = false}) end
    d.Box = draw("Square", {Filled = false, Visible = false})
    d.Fill = draw("Square", {Filled = true, Transparency = 0.25, Visible = false})
    d.Name = draw("Text", {Center = true, Outline = true, Visible = false})
    d.Info = draw("Text", {Center = true, Outline = true, Visible = false})
    d.Tool = draw("Text", {Center = true, Outline = true, Visible = false})
    d.HpText = draw("Text", {Outline = true, Visible = false})
    d.HpBg = draw("Line", {Thickness = 4, Color = Color3.new(0, 0, 0), Visible = false})
    d.Hp = draw("Line", {Thickness = 2, Visible = false})
    d.Tracer = draw("Line", {Visible = false})
    d.Head = draw("Circle", {NumSides = 20, Filled = false, Visible = false})
    d.Cham = make("Highlight", {FillTransparency = 0.5, OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false}, ChamFolder)
    return d
end

local function hide(d)
    if not d.shown then return end
    d.shown = false
    for _, l in ipairs(d.Edges) do l.Visible = false end
    for _, l in ipairs(d.Skel) do l.Visible = false end
    d.skelOn = false
    d.Box.Visible = false d.Fill.Visible = false d.Name.Visible = false d.Info.Visible = false
    d.Tool.Visible = false d.HpBg.Visible = false d.Hp.Visible = false d.HpText.Visible = false
    d.Tracer.Visible = false d.Head.Visible = false d.Cham.Enabled = false
end

local function destroyObj(d)
    for k, v in pairs(d) do
        if k == "Edges" or k == "Skel" then for _, l in ipairs(v) do pcall(function() l:Remove() end) end
        elseif k == "Cham" then v:Destroy()
        elseif type(v) == "table" or type(v) == "userdata" then pcall(function() v:Remove() end) end
    end
end

local function project(cf, size)
    local pts = {}
    local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
    for i = 0, 7 do
        local off = Vector3.new(((i % 2 == 0) and -1 or 1) * size.X / 2,
            ((math.floor(i / 2) % 2 == 0) and -1 or 1) * size.Y / 2,
            ((i < 4) and -1 or 1) * size.Z / 2)
        local p = Camera:WorldToViewportPoint(cf:PointToWorldSpace(off))
        if p.Z <= 0 then return nil end
        pts[i + 1] = Vector2.new(p.X, p.Y)
        if p.X < x1 then x1 = p.X end
        if p.X > x2 then x2 = p.X end
        if p.Y < y1 then y1 = p.Y end
        if p.Y > y2 then y2 = p.Y end
    end
    return pts, x1, y1, x2, y2
end

local function render(d, cfg, model, cf, size, hum, col, dist, nameText, isChar)
    local pts, x1, y1, x2, y2 = project(cf, size)
    if not pts then hide(d) return end
    d.shown = true
    local th, ts = G.Thickness, G.TextSize
    local w, h = x2 - x1, y2 - y1
    local cx = (x1 + x2) / 2

    for i, e in ipairs(EDGES) do
        local l = d.Edges[i]
        l.Visible = cfg.Box3D
        if cfg.Box3D then l.From = pts[e[1]] l.To = pts[e[2]] l.Color = col l.Thickness = th end
    end
    d.Box.Visible = cfg.Box2D
    if cfg.Box2D then d.Box.Position = Vector2.new(x1, y1) d.Box.Size = Vector2.new(w, h) d.Box.Color = col d.Box.Thickness = th end
    d.Fill.Visible = cfg.Fill
    if cfg.Fill then d.Fill.Position = Vector2.new(x1, y1) d.Fill.Size = Vector2.new(w, h) d.Fill.Color = col end

    d.Name.Visible = cfg.Name
    if cfg.Name then
        d.Name.Text = nameText d.Name.Size = ts d.Name.Color = Color3.new(1, 1, 1)
        d.Name.Position = Vector2.new(cx, y1 - ts - 3)
    end
    d.Info.Visible = cfg.Distance
    if cfg.Distance then
        d.Info.Text = "[" .. math.floor(dist) .. "m]" d.Info.Size = ts - 1
        d.Info.Color = Color3.fromRGB(200, 200, 200) d.Info.Position = Vector2.new(cx, y2 + 2)
    end
    local showTool = cfg.Tool and isChar
    d.Tool.Visible = showTool
    if showTool then
        local t = model:FindFirstChildOfClass("Tool")
        d.Tool.Text = t and t.Name or "-" d.Tool.Size = ts - 2 d.Tool.Color = Color3.fromRGB(255, 220, 120)
        d.Tool.Position = Vector2.new(cx, y2 + 2 + (cfg.Distance and ts or 0))
    end

    local showHp = cfg.Health and hum
    d.HpBg.Visible = showHp and true or false
    d.Hp.Visible = showHp and true or false
    d.HpText.Visible = (showHp and cfg.HealthText) and true or false
    if showHp then
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        local bx = x1 - 5
        d.HpBg.From = Vector2.new(bx, y2 + 1) d.HpBg.To = Vector2.new(bx, y1 - 1)
        d.Hp.From = Vector2.new(bx, y2) d.Hp.To = Vector2.new(bx, y2 - h * pct)
        d.Hp.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 90), pct)
        if cfg.HealthText then
            d.HpText.Text = tostring(math.floor(hum.Health)) d.HpText.Size = ts - 3
            d.HpText.Color = Color3.new(1, 1, 1) d.HpText.Position = Vector2.new(bx - 22, y1 + h * (1 - pct) - 4)
        end
    end

    d.Tracer.Visible = cfg.Tracer
    if cfg.Tracer then
        local vp = Camera.ViewportSize
        local o = G.TracerOrigin == "Top" and Vector2.new(vp.X / 2, 0)
            or G.TracerOrigin == "Center" and Vector2.new(vp.X / 2, vp.Y / 2) or Vector2.new(vp.X / 2, vp.Y)
        d.Tracer.From = o d.Tracer.To = Vector2.new(cx, y2) d.Tracer.Color = col d.Tracer.Thickness = th
    end

    local head = isChar and cfg.HeadDot and model:FindFirstChild("Head")
    d.Head.Visible = false
    if head then
        local hp, vis = Camera:WorldToViewportPoint(head.Position)
        if vis then
            d.Head.Visible = true d.Head.Position = Vector2.new(hp.X, hp.Y)
            d.Head.Radius = math.max(2, h / 12) d.Head.Color = col d.Head.Thickness = th
        end
    end

    if cfg.Skeleton and isChar then
        d.skelOn = true
        local bones = model:FindFirstChild("UpperTorso") and R15 or R6
        for i, line in ipairs(d.Skel) do
            local show = false
            local pr = bones[i]
            if pr then
                local a, b = model:FindFirstChild(pr[1]), model:FindFirstChild(pr[2])
                if a and b then
                    local pa, va = Camera:WorldToViewportPoint(a.Position)
                    local pb, vb = Camera:WorldToViewportPoint(b.Position)
                    if va and vb then
                        line.From = Vector2.new(pa.X, pa.Y) line.To = Vector2.new(pb.X, pb.Y)
                        line.Color = col line.Thickness = 1 show = true
                    end
                end
            end
            line.Visible = show
        end
    elseif d.skelOn then
        for _, l in ipairs(d.Skel) do l.Visible = false end
        d.skelOn = false
    end

    d.Cham.Enabled = cfg.Chams and true or false
    if cfg.Chams then d.Cham.Adornee = model d.Cham.FillColor = col d.Cham.OutlineColor = Color3.new(1, 1, 1) end
end

--// ENTITY MANAGEMENT
local function addPlayer(p) if p ~= LP and not PEnts[p] then PEnts[p] = newObj() end end
local function removePlayer(p) if PEnts[p] then destroyObj(PEnts[p]) PEnts[p] = nil end end
local function removeEnt(m) if Ents[m] then destroyObj(Ents[m].d) Ents[m] = nil end end

local function scan()
    local n = 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        n = n + 1
        if n % 1500 == 0 then task.wait() end
        if S.NPC.Enabled and v:IsA("Humanoid") then
            local m = v.Parent
            if m and m:IsA("Model") and not Ents[m] and not Players:GetPlayerFromCharacter(m) then
                Ents[m] = {kind = "NPC", hum = v, d = newObj()}
            end
        elseif S.Car.Enabled and (v:IsA("VehicleSeat") or (v:IsA("Seat") and v.Name:lower():find("driver"))) then
            local m = v:FindFirstAncestorOfClass("Model")
            if m then
                while m.Parent and m.Parent:IsA("Model") and m.Parent:GetExtentsSize().Magnitude < 40 do m = m.Parent end
                if not Ents[m] and not m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) then
                    Ents[m] = {kind = "Car", d = newObj()}
                end
            end
        end
    end
end

--// VISUAL EXTRAS
local cross = {}
for i = 1, 4 do cross[i] = draw("Line", {Thickness = 1, Color = Color3.new(1, 1, 1), Visible = false}) end
local wm = draw("Text", {Outline = true, Size = 14, Color = Color3.fromRGB(235, 60, 90), Visible = false})
local fps = 60
local orig = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, FogEnd = Lighting.FogEnd}
local function restoreLighting() for k, v in pairs(orig) do pcall(function() Lighting[k] = v end) end end

local function frame(dt)
    Camera = Workspace.CurrentCamera
    fps = fps + ((1 / math.max(dt, 0.001)) - fps) * 0.1
    local camPos = Camera.CFrame.Position
    local rainbow = G.Rainbow and Color3.fromHSV(tick() % 5 / 5, 1, 1) or nil

    for plr, d in pairs(PEnts) do
        local ch = plr.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local cfg = S.Player
        if not (G.Enabled and cfg.Enabled and hrp and hum and hum.Health > 0) then hide(d) continue end
        if G.TeamCheck and plr.Team and plr.Team == LP.Team then hide(d) continue end
        local dist = (camPos - hrp.Position).Magnitude
        if dist > G.MaxDistance then hide(d) continue end
        local col = rainbow or ((G.TeamColor and plr.Team) and plr.TeamColor.Color or cfg.Color)
        render(d, cfg, ch, hrp.CFrame * CFrame.new(0, -0.2, 0), CHAR_SIZE, hum, col, dist, plr.DisplayName, true)
    end

    for m, e in pairs(Ents) do
        if not m.Parent then removeEnt(m) continue end
        local cfg = S[e.kind]
        local d = e.d
        if not (G.Enabled and cfg.Enabled) then hide(d) continue end
        if e.kind == "NPC" then
            local hum = e.hum
            local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
            if not (root and hum and hum.Parent and hum.Health > 0) then hide(d) continue end
            local dist = (camPos - root.Position).Magnitude
            if dist > G.MaxDistance then hide(d) continue end
            render(d, cfg, m, root.CFrame * CFrame.new(0, -0.2, 0), CHAR_SIZE, hum, rainbow or cfg.Color, dist, m.Name, true)
        else
            local ok, cf, size = pcall(m.GetBoundingBox, m)
            if not ok or size.Magnitude > 60 then hide(d) continue end
            local dist = (camPos - cf.Position).Magnitude
            if dist > G.MaxDistance then hide(d) continue end
            render(d, cfg, m, cf, size, nil, rainbow or cfg.Color, dist, m.Name, false)
        end
    end

    -- crosshair
    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local show = M.Crosshair
    local segs = {{cx - 12, cy, cx - 4, cy}, {cx + 4, cy, cx + 12, cy}, {cx, cy - 12, cx, cy - 4}, {cx, cy + 4, cx, cy + 12}}
    for i, l in ipairs(cross) do
        l.Visible = show
        if show then l.From = Vector2.new(segs[i][1], segs[i][2]) l.To = Vector2.new(segs[i][3], segs[i][4]) end
    end
    wm.Visible = M.Watermark
    if M.Watermark then
        wm.Text = "DARXX | " .. math.floor(fps) .. " FPS | " .. #Players:GetPlayers() .. " players"
        wm.Position = Vector2.new(vp.X - 230, 40)
    end

    if M.FOV then Camera.FieldOfView = M.FOVValue end
    if M.Fullbright then
        Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1) Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    end
    if M.NoFog then
        Lighting.FogEnd = 1e9
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if atm then atm.Density = 0 end
    end
end

--// MOVEMENT
conn(RunService.Heartbeat, function()
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end
    if M.Speed then hum.WalkSpeed = M.SpeedValue end
    if M.Fly then
        local md = hum.MoveDirection
        if md.Magnitude > 0 then
            local look = Camera.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            local fwd = flat.Magnitude > 0 and md:Dot(flat.Unit) or 0
            root.AssemblyLinearVelocity = md * M.FlySpeed + Vector3.new(0, look.Y * M.FlySpeed * fwd, 0)
        else
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end
end)
conn(RunService.Stepped, function()
    if M.Noclip and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)
conn(UIS.JumpRequest, function()
    if M.InfJump then
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
conn(LP.Idled, function()
    if M.AntiAFK then VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end
end)

--// ================= UI (ImGui style) =================
local main = make("Frame", {Name = "Main", Size = UDim2.fromOffset(500, 310), Position = UDim2.new(0.5, -250, 0.5, -155),
    BackgroundColor3 = C.BG, BorderSizePixel = 0, ClipsDescendants = true, Active = true}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 4)}, main)
make("UIStroke", {Color = C.Border, Thickness = 1}, main)

local titleBar = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Panel, BorderSizePixel = 0, Active = true}, main)
make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, titleBar)
make("TextLabel", {Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
    RichText = true, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.Text,
    Text = '<font color="rgb(235,60,90)"><b>DARXX</b></font>  <font color="rgb(120,120,140)">|  Patrol Sim  |  v2.0</font>'}, titleBar)

local body = make("Frame", {Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1}, main)
local minimized = false
local function setMin(v)
    minimized = v
    body.Visible = not v
    main.Size = v and UDim2.fromOffset(500, 28) or UDim2.fromOffset(500, 310)
end
local function titleBtn(txt, xoff, cb)
    local b = make("TextButton", {Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, xoff, 0, 0), BackgroundTransparency = 1,
        Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Dim, AutoButtonColor = false}, titleBar)
    b.MouseEnter:Connect(function() b.TextColor3 = C.Accent end)
    b.MouseLeave:Connect(function() b.TextColor3 = C.Dim end)
    b.MouseButton1Click:Connect(cb)
end
titleBtn("-", -56, function() setMin(not minimized) end)
titleBtn("X", -28, function() main.Visible = false end)

-- floating bar (panjang)
local float = make("Frame", {Size = UDim2.fromOffset(200, 30), Position = UDim2.new(0.5, -100, 0, 8),
    BackgroundColor3 = C.Panel, BorderSizePixel = 0, Active = true}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 15)}, float)
make("UIStroke", {Color = C.Accent, Thickness = 1.5}, float)
local dot = make("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(12, 11), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, float)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
make("TextLabel", {Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(28, 0), BackgroundTransparency = 1, RichText = true,
    Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.Text,
    Text = 'DARXX  <font color="rgb(130,130,150)">|  tap to open / close</font>'}, float)

local function drag(handle, target, onTap)
    local dragging, moved, startIn, startPos = false, false, nil, nil
    handle.InputBegan:Connect(function(i)
        if isPress(i) then dragging = true moved = false startIn = i.Position startPos = target.Position end
    end)
    conn(UIS.InputChanged, function(i)
        if dragging and isMove(i) then
            local dl = i.Position - startIn
            if dl.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + dl.X, startPos.Y.Scale, startPos.Y.Offset + dl.Y)
            end
        end
    end)
    conn(UIS.InputEnded, function(i)
        if dragging and isPress(i) then
            dragging = false
            if not moved and onTap then onTap() end
        end
    end)
end
drag(titleBar, main)
local function toggleMenu()
    if main.Visible then main.Visible = false else main.Visible = true setMin(false) end
end
drag(float, float, toggleMenu)
conn(UIS.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end)

-- sidebar + content
local sidebar = make("Frame", {Size = UDim2.new(0, 104, 1, 0), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, body)
make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Border, BorderSizePixel = 0}, sidebar)
make("UIListLayout", {Padding = UDim.new(0, 2)}, sidebar)
make("UIPadding", {PaddingTop = UDim.new(0, 6)}, sidebar)
local content = make("Frame", {Size = UDim2.new(1, -104, 1, 0), Position = UDim2.fromOffset(104, 0), BackgroundTransparency = 1}, body)

local tabs = {}
local function selectTab(name)
    for n, t in pairs(tabs) do
        local on = n == name
        t.page.Visible = on
        t.btn.BackgroundTransparency = on and 0 or 1
        t.btn.TextColor3 = on and C.Accent or C.Dim
        t.bar.Visible = on
    end
end
local function addTab(name)
    local btn = make("TextButton", {Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.Item, BackgroundTransparency = 1, Text = name,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Dim, AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left}, sidebar)
    make("UIPadding", {PaddingLeft = UDim.new(0, 14)}, btn)
    local bar = make("Frame", {Size = UDim2.new(0, 2, 1, 0), Position = UDim2.fromOffset(-14, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Visible = false}, btn)
    local page = make("ScrollingFrame", {Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, content)
    make("UIListLayout", {Padding = UDim.new(0, 3)}, page)
    make("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4)}, page)
    tabs[name] = {btn = btn, page = page, bar = bar}
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return page
end

local function row(page, h)
    return make("Frame", {Size = UDim2.new(1, 0, 0, h or 26), BackgroundColor3 = C.Item, BorderSizePixel = 0}, page)
end
local function label(parent, text, size, pos)
    return make("TextLabel", {Size = size or UDim2.new(1, -40, 1, 0), Position = pos or UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
        Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left}, parent)
end
local function addSection(page, text)
    local r = make("Frame", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1}, page)
    make("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = string.upper(text), Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left}, r)
    make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = C.Border, BorderSizePixel = 0}, r)
end
local function addToggle(page, text, tbl, key, cb)
    local r = row(page)
    local box = make("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 8, 0.5, -7),
        BackgroundColor3 = tbl[key] and C.Accent or C.Item2, BorderSizePixel = 0}, r)
    make("UIStroke", {Color = C.Border, Thickness = 1}, box)
    label(r, text, UDim2.new(1, -34, 1, 0), UDim2.fromOffset(30, 0))
    local hit = make("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 3}, r)
    hit.MouseButton1Click:Connect(function()
        tbl[key] = not tbl[key]
        box.BackgroundColor3 = tbl[key] and C.Accent or C.Item2
        if cb then cb(tbl[key]) end
    end)
end
local function addSlider(page, text, tbl, key, min, max, step)
    step = step or 1
    local function fmt(v) return step < 1 and string.format("%.2f", v) or tostring(math.floor(v)) end
    local r = row(page, 38)
    label(r, text, UDim2.new(1, -70, 0, 18), UDim2.fromOffset(10, 3))
    local val = make("TextLabel", {Size = UDim2.fromOffset(60, 18), Position = UDim2.new(1, -68, 0, 3), BackgroundTransparency = 1,
        Text = fmt(tbl[key]), Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right}, r)
    local bar = make("Frame", {Size = UDim2.new(1, -20, 0, 8), Position = UDim2.new(0, 10, 0, 25), BackgroundColor3 = C.Item2, BorderSizePixel = 0}, r)
    local fill = make("Frame", {Size = UDim2.new((tbl[key] - min) / (max - min), 0, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, bar)
    local dragging = false
    local function set(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.clamp(math.floor((min + (max - min) * rel) / step + 0.5) * step, min, max)
        tbl[key] = v
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        val.Text = fmt(v)
    end
    r.InputBegan:Connect(function(i)
        if isPress(i) then dragging = true page.ScrollingEnabled = false set(i.Position.X) end
    end)
    conn(UIS.InputChanged, function(i) if dragging and isMove(i) then set(i.Position.X) end end)
    conn(UIS.InputEnded, function(i) if dragging and isPress(i) then dragging = false page.ScrollingEnabled = true end end)
end
local function addCycle(page, text, tbl, key, options)
    local r = row(page)
    label(r, text)
    local b = make("TextButton", {Size = UDim2.fromOffset(70, 18), Position = UDim2.new(1, -78, 0.5, -9), BackgroundColor3 = C.Item2,
        Text = tbl[key], Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false}, r)
    make("UIStroke", {Color = C.Border, Thickness = 1}, b)
    b.MouseButton1Click:Connect(function()
        local idx = table.find(options, tbl[key]) or 1
        tbl[key] = options[idx % #options + 1]
        b.Text = tbl[key]
    end)
end
local PALETTE = {Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 255, 120), Color3.fromRGB(80, 170, 255),
    Color3.fromRGB(255, 220, 60), Color3.fromRGB(200, 90, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 150, 40)}
local function addColors(page, text, tbl, key)
    local r = row(page)
    label(r, text, UDim2.fromOffset(60, 26))
    local swatches = {}
    local function refresh()
        for c, s in pairs(swatches) do s.Thickness = (tbl[key] == c) and 2 or 0 end
    end
    for i, c in ipairs(PALETTE) do
        local b = make("TextButton", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 72 + (i - 1) * 22, 0.5, -8),
            BackgroundColor3 = c, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, r)
        swatches[c] = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 0}, b)
        b.MouseButton1Click:Connect(function() tbl[key] = c refresh() end)
    end
    refresh()
end
local function addButton(page, text, cb)
    local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Accent, Text = text, Font = Enum.Font.GothamBold,
        TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = true, BorderSizePixel = 0}, page)
    b.MouseButton1Click:Connect(cb)
end

--// TABS
local function buildChar(page, cfg, title)
    addSection(page, title)
    addToggle(page, "Enable", cfg, "Enabled")
    addSection(page, "Box")
    addToggle(page, "3D Box", cfg, "Box3D")
    addToggle(page, "2D Box", cfg, "Box2D")
    addToggle(page, "Box Fill", cfg, "Fill")
    addSection(page, "Info")
    addToggle(page, "Name", cfg, "Name")
    addToggle(page, "Health Bar", cfg, "Health")
    addToggle(page, "Health Text", cfg, "HealthText")
    addToggle(page, "Distance", cfg, "Distance")
    addToggle(page, "Held Tool", cfg, "Tool")
    addSection(page, "Extras")
    addToggle(page, "Tracer", cfg, "Tracer")
    addToggle(page, "Skeleton", cfg, "Skeleton")
    addToggle(page, "Head Dot", cfg, "HeadDot")
    addToggle(page, "Chams", cfg, "Chams")
    addColors(page, "Color", cfg, "Color")
end
buildChar(addTab("Player"), S.Player, "Player ESP")
buildChar(addTab("NPC"), S.NPC, "NPC ESP")

local pCar = addTab("Car")
addSection(pCar, "Car ESP")
addToggle(pCar, "Enable", S.Car, "Enabled")
addToggle(pCar, "3D Box", S.Car, "Box3D")
addToggle(pCar, "2D Box", S.Car, "Box2D")
addToggle(pCar, "Box Fill", S.Car, "Fill")
addToggle(pCar, "Name", S.Car, "Name")
addToggle(pCar, "Distance", S.Car, "Distance")
addToggle(pCar, "Tracer", S.Car, "Tracer")
addToggle(pCar, "Chams", S.Car, "Chams")
addColors(pCar, "Color", S.Car, "Color")

local pVis = addTab("Visual")
addSection(pVis, "HUD")
addToggle(pVis, "Crosshair", M, "Crosshair")
addToggle(pVis, "Watermark + FPS", M, "Watermark")
addSection(pVis, "World")
addToggle(pVis, "Custom FOV", M, "FOV")
addSlider(pVis, "FOV Value", M, "FOVValue", 40, 120, 1)
addToggle(pVis, "Fullbright", M, "Fullbright", function(on) if not on then restoreLighting() end end)
addToggle(pVis, "No Fog", M, "NoFog", function(on) if not on then restoreLighting() end end)

local pCfg = addTab("Config")
addSection(pCfg, "ESP Global")
addToggle(pCfg, "Master Switch", G, "Enabled")
addToggle(pCfg, "Team Check (Player)", G, "TeamCheck")
addToggle(pCfg, "Team Color", G, "TeamColor")
addToggle(pCfg, "Rainbow ESP", G, "Rainbow")
addSlider(pCfg, "Max Distance", G, "MaxDistance", 100, 5000, 50)
addSlider(pCfg, "Text Size", G, "TextSize", 10, 24, 1)
addSlider(pCfg, "Line Thickness", G, "Thickness", 1, 5, 1)
addCycle(pCfg, "Tracer Origin", G, "TracerOrigin", {"Bottom", "Center", "Top"})

local pMisc = addTab("Misc")
addSection(pMisc, "Movement")
addToggle(pMisc, "Speed Hack", M, "Speed", function(on)
    if not on then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed = 16 end end
end)
addSlider(pMisc, "Walk Speed", M, "SpeedValue", 16, 150, 1)
addToggle(pMisc, "Fly", M, "Fly")
addSlider(pMisc, "Fly Speed", M, "FlySpeed", 20, 200, 1)
addToggle(pMisc, "Noclip", M, "Noclip")
addToggle(pMisc, "Infinite Jump", M, "InfJump")
addSection(pMisc, "Other")
addToggle(pMisc, "Anti AFK", M, "AntiAFK")

local function unload()
    running = false
    for _, c in ipairs(Conn) do pcall(function() c:Disconnect() end) end
    for p in pairs(PEnts) do removePlayer(p) end
    for m in pairs(Ents) do removeEnt(m) end
    for _, l in ipairs(cross) do l:Remove() end
    wm:Remove()
    restoreLighting()
    gui:Destroy()
end
addButton(pMisc, "UNLOAD DARXX", unload)
if getgenv then getgenv().DARXX_UNLOAD = unload end

selectTab("Player")

--// INIT
for _, p in ipairs(Players:GetPlayers()) do addPlayer(p) end
conn(Players.PlayerAdded, addPlayer)
conn(Players.PlayerRemoving, removePlayer)
conn(RunService.RenderStepped, frame)
task.spawn(function()
    while running do
        if S.NPC.Enabled or S.Car.Enabled then pcall(scan) end
        task.wait(3)
    end
end)
