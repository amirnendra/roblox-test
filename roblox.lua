--// DRAXX v4.5 | Multi-Game & Universal Hub (Delta)
if getgenv and getgenv().DRAXX_UNLOAD then pcall(getgenv().DRAXX_UNLOAD) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local VIM = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--// THEME
local C = {
    BG = Color3.fromRGB(12, 12, 16), Panel = Color3.fromRGB(18, 18, 24),
    Item = Color3.fromRGB(25, 25, 33), Item2 = Color3.fromRGB(40, 40, 53),
    Border = Color3.fromRGB(44, 44, 58), Accent = Color3.fromRGB(235, 60, 90),
    Text = Color3.fromRGB(228, 228, 238), Dim = Color3.fromRGB(125, 125, 148),
}
local THEMES = {
    {"Crimson", Color3.fromRGB(235, 60, 90)}, {"Violet", Color3.fromRGB(150, 100, 255)},
    {"Ocean", Color3.fromRGB(60, 150, 255)}, {"Mint", Color3.fromRGB(60, 220, 150)},
    {"Cyan", Color3.fromRGB(40, 210, 230)}, {"Sunset", Color3.fromRGB(255, 140, 50)},
    {"Gold", Color3.fromRGB(255, 205, 50)}, {"Pink", Color3.fromRGB(255, 100, 200)},
}
local accentFns = {}
local function reg(fn) fn(C.Accent) table.insert(accentFns, fn) end
local function setAccent(c)
    C.Accent = c
    for _, fn in ipairs(accentFns) do pcall(fn, c) end
end

--// GAME DATABASE & DETECTION
local GAME_DB = {
    [92723157678288] = {
        id = "RhythmV3",
        name = "Rhythm System V3",
        creator = "anomalliiiii",
        defaultTab = "Rhythm",
    },
}

local GI = {Name = "loading...", Creator = "-"}
local ActiveGame = {id = "Universal", name = "Universal", defaultTab = "Player", isUniversal = true}

do
    local entry = GAME_DB[game.PlaceId]
    if entry then
        ActiveGame = {id = entry.id, name = entry.name, defaultTab = entry.defaultTab, isUniversal = false}
    end
end

--// SETTINGS
local function charCfg(col)
    return {Enabled = true, Box3D = true, Box2D = false, Fill = false, Name = true, Health = true,
        HealthText = false, Distance = true, Tool = false, Tracer = false, Skeleton = false,
        HeadDot = false, Chams = false, HideDead = true, Color = col}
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
local G = {Enabled = true, TeamCheck = false, TeamColor = false, Rainbow = false, MaxDistance = 2000,
    TextSize = 13, Thickness = 1, TracerOrigin = "Bottom"}
local baseScale = math.clamp(Camera.ViewportSize.X / 960, 0.65, 1)
local M = {Crosshair = false, Watermark = true, FOV = false, FOVValue = 90, Fullbright = false, NoFog = false,
    TimeOn = false, TimeValue = 12, Radar = true, RadarSize = 130, RadarRange = 250,
    Speed = false, SpeedValue = 32, Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    JumpOn = false, JumpValue = 80, GravityOn = false, GravityValue = 60, AntiAFK = true,
    UnlimitedZoom = false, JoinNotify = true, ClickTP = false, UIScale = baseScale}

-- Rhythm System V3 Settings
local R = {
    Autoplay = false,
    Accuracy = 98,        -- Target accuracy % (50-100)
    Offset = 0,           -- Timing offset in px (-50 to +50)
    HitWindow = 32,       -- Hitbox window in px (10-80)
    HoldNotes = true,     -- Support sustain/long notes
    Humanize = true,      -- Add subtle human jitter when Accuracy < 100
    TouchFallback = true, -- Simulate touch/click on receptor if mobile/no keybind
    LaneMode = "Auto",    -- Auto, 4K, 5K, 6K, 7K
    Direction = "Auto",   -- Auto, Down, Up
    KeyPreset = "DFJK",   -- DFJK, ASDF, Arrows, 5K_DFSpaceJK, 6K_SDFJKL, 7K_SDFSpaceJKL
}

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
local function tw(o, props, t)
    TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function corner(o, r) return make("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end

--// ROOT GUI
local gui = make("ScreenGui", {Name = "DRAXX", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, nil)
local okp = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okp or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
local ChamFolder = make("Folder", {Name = "Chams"}, gui)

--// TOAST
local toast = make("TextLabel", {Size = UDim2.fromOffset(300, 26), AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 48), BackgroundColor3 = C.Panel, TextColor3 = C.Text,
    Font = Enum.Font.GothamMedium, TextSize = 12, Visible = false, BorderSizePixel = 0, ZIndex = 30, Text = ""}, gui)
corner(toast, 13)
local toastStroke = make("UIStroke", {Color = C.Accent, Thickness = 1.2}, toast)
reg(function(c) toastStroke.Color = c end)
local toastId = 0
local function notify(t)
    toastId = toastId + 1
    local id = toastId
    toast.Text = t toast.Visible = true toast.TextTransparency = 1
    tw(toast, {TextTransparency = 0}, 0.15)
    task.delay(2.2, function() if toastId == id then toast.Visible = false end end)
end
local function copy(t)
    if setclipboard then setclipboard(t) notify("Berhasil dicopy") else notify("Clipboard tidak support") end
end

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
    local any = false
    for i = 0, 7 do
        local off = Vector3.new(((i % 2 == 0) and -1 or 1) * size.X / 2,
            ((math.floor(i / 2) % 2 == 0) and -1 or 1) * size.Y / 2,
            ((i < 4) and -1 or 1) * size.Z / 2)
        local p = Camera:WorldToViewportPoint(cf:PointToWorldSpace(off))
        if p.Z > 0 then
            any = true
            pts[i + 1] = Vector2.new(p.X, p.Y)
            if p.X < x1 then x1 = p.X end
            if p.X > x2 then x2 = p.X end
            if p.Y < y1 then y1 = p.Y end
            if p.Y > y2 then y2 = p.Y end
        end
    end
    if not any then return nil end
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
        local a, b = pts[e[1]], pts[e[2]]
        local vis = cfg.Box3D and a ~= nil and b ~= nil
        l.Visible = vis
        if vis then l.From = a l.To = b l.Color = col l.Thickness = th end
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
    d.Tool.Visible = showTool and true or false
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

--// ENTITY MANAGEMENT (IMPROVED WALKING NPC DETECTION)
local function addPlayer(p) if p ~= LP and not PEnts[p] then PEnts[p] = newObj() end end
local function removePlayer(p) if PEnts[p] then destroyObj(PEnts[p]) PEnts[p] = nil end end
local function removeEnt(m) if Ents[m] then destroyObj(Ents[m].d) Ents[m] = nil end end

local Rejected = setmetatable({}, {__mode = "k"})
local scanning = false

local function carRoot(v)
    local m = v:FindFirstAncestorOfClass("Model")
    if not m then return nil end
    while true do
        local p = m.Parent
        if p and p:IsA("Model") and not p:FindFirstChildOfClass("Humanoid") then
            local ok, sz = pcall(p.GetExtentsSize, p)
            if ok and sz.Magnitude < 90 then m = p else break end
        else break end
    end
    return m
end

local function looksLikeCar(m)
    for _, x in ipairs(m:GetDescendants()) do
        if x:IsA("VehicleSeat") then return true, x end
        if x:IsA("BasePart") then
            local n = x.Name:lower()
            if n:find("wheel") or n:find("tire") then return true, x end
        end
        if x:IsA("Seat") and x.Name:lower():find("driv") then return true, x end
    end
    return false
end

local NPC_FOLDER_KEYS = {"npc", "ped", "civilian", "citizen", "walker", "crowd", "people", "bot", "ai", "ai_"}
local function isNPCFolder(inst)
    if not inst then return false end
    local n = inst.Name:lower()
    for _, k in ipairs(NPC_FOLDER_KEYS) do
        if n:find(k) then return true end
    end
    return false
end

local function isValidCharSize(m)
    local ok, sz = pcall(m.GetExtentsSize, m)
    if not ok then return true end
    return sz.Y >= 1.5 and sz.Y <= 18 and sz.X <= 15 and sz.Z <= 15
end

local function trackNPC(m, hum)
    if not (m and m:IsA("Model") and not Ents[m] and not Players:GetPlayerFromCharacter(m)) then return end
    if m == LP.Character then return end
    if looksLikeCar(m) then return end
    Ents[m] = {kind = "NPC", hum = hum, d = newObj()}
end

local function consider(v)
    if not v or not v.Parent then return end
    if v:IsA("Humanoid") then
        if S.NPC.Enabled then trackNPC(v.Parent, v) end
    elseif v:IsA("AnimationController") then
        if S.NPC.Enabled then
            local m = v:FindFirstAncestorOfClass("Model")
            if m and not Ents[m] and isValidCharSize(m) then
                trackNPC(m, m:FindFirstChildOfClass("Humanoid"))
            end
        end
    elseif v:IsA("Animator") then
        if S.NPC.Enabled then
            local m = v:FindFirstAncestorOfClass("Model")
            if m and not Ents[m] and isValidCharSize(m) then
                trackNPC(m, m:FindFirstChildOfClass("Humanoid"))
            end
        end
    elseif v:IsA("Model") then
        if S.NPC.Enabled and not Ents[v] and not Players:GetPlayerFromCharacter(v) then
            local hum = v:FindFirstChildOfClass("Humanoid")
            if hum then
                trackNPC(v, hum)
            elseif v:FindFirstChildOfClass("AnimationController") and isValidCharSize(v) then
                trackNPC(v, nil)
            elseif (isNPCFolder(v.Parent) or isNPCFolder(v.Parent and v.Parent.Parent)) and v:FindFirstChildWhichIsA("BasePart", true) and isValidCharSize(v) then
                trackNPC(v, nil)
            end
        end
    elseif v:IsA("BasePart") then
        local nm = v.Name
        if S.NPC.Enabled and (nm == "HumanoidRootPart" or nm == "Head" or nm == "Torso" or nm == "UpperTorso" or nm == "LowerTorso" or nm == "RootPart") then
            local m = v:FindFirstAncestorOfClass("Model")
            if m and not Ents[m] then
                local hum = m:FindFirstChildOfClass("Humanoid")
                if hum then
                    trackNPC(m, hum)
                elseif m:FindFirstChildOfClass("AnimationController") and isValidCharSize(m) then
                    trackNPC(m, nil)
                elseif (m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("RootPart"))
                    and (m:FindFirstChild("Torso") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("LowerTorso") or m:FindFirstChild("LeftFoot") or m:FindFirstChild("Left Leg")) then
                    trackNPC(m, nil)
                end
            end
        end
        if S.Car.Enabled then
            local cand = v:IsA("VehicleSeat") or v:IsA("Seat") or (nm:lower():find("wheel") ~= nil)
            if cand then
                local m = carRoot(v)
                if m and not Ents[m] then
                    local rj = Rejected[m]
                    if not rj or tick() - rj > 15 then
                        if m:FindFirstChildOfClass("Humanoid") or Players:GetPlayerFromCharacter(m) then
                            Rejected[m] = tick()
                        else
                            local ok, ref = looksLikeCar(m)
                            local okS, sz = pcall(m.GetExtentsSize, m)
                            if ok and okS and sz.Magnitude < 150 then
                                Ents[m] = {kind = "Car", ref = ref, d = newObj()}
                            else
                                Rejected[m] = tick()
                            end
                        end
                    end
                end
            end
        end
    end
end

local function scan()
    if scanning then return end
    scanning = true
    pcall(function()
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            if not running then break end
            n = n + 1
            if n % 1500 == 0 then task.wait() end
            pcall(consider, v)
        end
    end)
    scanning = false
end

local function isDead(hum)
    return hum and hum.Health <= 0 and hum:GetState() == Enum.HumanoidStateType.Dead
end
local function npcBox(m, root)
    local ok, cf, sz = pcall(m.GetBoundingBox, m)
    if ok and sz.Y > 2 and sz.Y < 25 and sz.X < 25 and sz.Z < 25 then return cf, sz end
    return root.CFrame * CFrame.new(0, -0.2, 0), CHAR_SIZE
end

--// RADAR
local radarBG = draw("Circle", {Filled = true, NumSides = 40, Transparency = 0.5, Color = Color3.fromRGB(10, 10, 14), Visible = false})
local radarOut = draw("Circle", {Filled = false, NumSides = 40, Thickness = 1.5, Color = C.Accent, Visible = false})
local radarH = draw("Line", {Thickness = 1, Color = C.Border, Visible = false})
local radarV = draw("Line", {Thickness = 1, Color = C.Border, Visible = false})
local radarSelf = draw("Circle", {Filled = true, NumSides = 10, Radius = 3, Color = Color3.new(1, 1, 1), Visible = false})
local radarDots = {}
for i = 1, 80 do radarDots[i] = draw("Circle", {Filled = true, NumSides = 10, Radius = 3, Visible = false}) end
reg(function(c) radarOut.Color = c end)

local function updateRadar()
    local on = M.Radar
    radarBG.Visible = on radarOut.Visible = on radarSelf.Visible = on radarH.Visible = on radarV.Visible = on
    local used = 0
    if on then
        local r = M.RadarSize / 2
        local c = Vector2.new(20 + r, 80 + r)
        radarBG.Position = c radarBG.Radius = r radarOut.Position = c radarOut.Radius = r radarSelf.Position = c
        radarH.From = Vector2.new(c.X - r, c.Y) radarH.To = Vector2.new(c.X + r, c.Y)
        radarV.From = Vector2.new(c.X, c.Y - r) radarV.To = Vector2.new(c.X, c.Y + r)
        local cf = Camera.CFrame
        local function add(pos, col)
            if used >= #radarDots then return end
            local rel = cf:PointToObjectSpace(pos)
            local v = Vector2.new(rel.X, rel.Z) / M.RadarRange * r
            if v.Magnitude > r - 3 then v = v.Unit * (r - 3) end
            used = used + 1
            local dd = radarDots[used]
            dd.Position = c + v dd.Color = col dd.Visible = true
        end
        if S.Player.Enabled then
            for plr in pairs(PEnts) do
                local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if h then add(h.Position, S.Player.Color) end
            end
        end
        for m, e in pairs(Ents) do
            if S[e.kind].Enabled and m.Parent then
                if e.kind == "NPC" then
                    local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
                    if h then add(h.Position, S.NPC.Color) end
                elseif e.ref and e.ref.Parent then
                    add(e.ref.Position, S.Car.Color)
                end
            end
        end
    end
    for i = used + 1, #radarDots do radarDots[i].Visible = false end
end

--// VISUAL EXTRAS
local cross = {}
for i = 1, 4 do cross[i] = draw("Line", {Thickness = 1, Color = Color3.new(1, 1, 1), Visible = false}) end
local wm = draw("Text", {Outline = true, Size = 14, Color = C.Accent, Visible = false})
reg(function(c) wm.Color = c end)
local fps = 60
local orig = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, FogEnd = Lighting.FogEnd}
local origGravity = Workspace.Gravity
local origZoom = LP.CameraMaxZoomDistance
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
        if not m:IsDescendantOf(Workspace) then removeEnt(m) continue end
        local cfg = S[e.kind]
        local d = e.d
        if not (G.Enabled and cfg.Enabled) then hide(d) continue end
        if e.kind == "NPC" then
            local hum = e.hum
            if hum and not hum:IsDescendantOf(m) then hum = m:FindFirstChildOfClass("Humanoid") e.hum = hum end
            local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Torso")
                or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Head") or m:FindFirstChildWhichIsA("BasePart", true)
            if not root then hide(d) continue end
            if cfg.HideDead and isDead(hum) then hide(d) continue end
            local dist = (camPos - root.Position).Magnitude
            if dist > G.MaxDistance then hide(d) continue end
            local nm = (hum and hum.DisplayName ~= "" and hum.DisplayName) or m.Name
            local cf, sz = npcBox(m, root)
            render(d, cfg, m, cf, sz, hum, rainbow or cfg.Color, dist, nm, true)
        else
            local ok, cf, size = pcall(m.GetBoundingBox, m)
            if not ok then hide(d) continue end
            local dist = (camPos - cf.Position).Magnitude
            if dist > G.MaxDistance then hide(d) continue end
            render(d, cfg, m, cf, size, nil, rainbow or cfg.Color, dist, m.Name, false)
        end
    end

    updateRadar()

    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local segs = {{cx - 12, cy, cx - 4, cy}, {cx + 4, cy, cx + 12, cy}, {cx, cy - 12, cx, cy - 4}, {cx, cy + 4, cx, cy + 12}}
    for i, l in ipairs(cross) do
        l.Visible = M.Crosshair
        if M.Crosshair then l.From = Vector2.new(segs[i][1], segs[i][2]) l.To = Vector2.new(segs[i][3], segs[i][4]) end
    end
    wm.Visible = M.Watermark
    if M.Watermark then
        wm.Text = "DRAXX [" .. ActiveGame.name .. "] | " .. math.floor(fps) .. " FPS | " .. #Players:GetPlayers() .. " players"
        wm.Position = Vector2.new(vp.X - 310, 40)
    end

    if M.FOV then Camera.FieldOfView = M.FOVValue end
    if M.Fullbright then
        Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1) Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    end
    if M.TimeOn then Lighting.ClockTime = M.TimeValue end
    if M.NoFog then
        Lighting.FogEnd = 1e9
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if atm then atm.Density = 0 end
    end
    if M.UnlimitedZoom then LP.CameraMaxZoomDistance = 100000 end
end

--// ================= RHYTHM SYSTEM V3 MODULE =================
local Rhythm = {
    guiName = "-",
    lanes = {},       -- {{obj, center, size, key, container, holding, holdUntil}}
    hitNotes = setmetatable({}, {__mode = "k"}),
    stats = {hits = 0, perfect = 0, great = 0, misses = 0, combo = 0, lastOffset = 0},
    lastScan = 0,
}

local KEY_MAP = {
    ["A"] = Enum.KeyCode.A, ["B"] = Enum.KeyCode.B, ["C"] = Enum.KeyCode.C, ["D"] = Enum.KeyCode.D,
    ["E"] = Enum.KeyCode.E, ["F"] = Enum.KeyCode.F, ["G"] = Enum.KeyCode.G, ["H"] = Enum.KeyCode.H,
    ["I"] = Enum.KeyCode.I, ["J"] = Enum.KeyCode.J, ["K"] = Enum.KeyCode.K, ["L"] = Enum.KeyCode.L,
    ["M"] = Enum.KeyCode.M, ["N"] = Enum.KeyCode.N, ["O"] = Enum.KeyCode.O, ["P"] = Enum.KeyCode.P,
    ["Q"] = Enum.KeyCode.Q, ["R"] = Enum.KeyCode.R, ["S"] = Enum.KeyCode.S, ["T"] = Enum.KeyCode.T,
    ["U"] = Enum.KeyCode.U, ["V"] = Enum.KeyCode.V, ["W"] = Enum.KeyCode.W, ["X"] = Enum.KeyCode.X,
    ["Y"] = Enum.KeyCode.Y, ["Z"] = Enum.KeyCode.Z,
    ["SPACE"] = Enum.KeyCode.Space, [" "] = Enum.KeyCode.Space,
    ["LEFT"] = Enum.KeyCode.Left, ["DOWN"] = Enum.KeyCode.Down, ["UP"] = Enum.KeyCode.Up, ["RIGHT"] = Enum.KeyCode.Right,
    ["1"] = Enum.KeyCode.One, ["2"] = Enum.KeyCode.Two, ["3"] = Enum.KeyCode.Three, ["4"] = Enum.KeyCode.Four,
    ["5"] = Enum.KeyCode.Five, ["6"] = Enum.KeyCode.Six, ["7"] = Enum.KeyCode.Seven,
}

local PRESETS = {
    DFJK = {Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K},
    ASDF = {Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F},
    Arrows = {Enum.KeyCode.Left, Enum.KeyCode.Down, Enum.KeyCode.Up, Enum.KeyCode.Right},
    ["5K_DFSpaceJK"] = {Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.Space, Enum.KeyCode.J, Enum.KeyCode.K},
    ["6K_SDFJKL"] = {Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L},
    ["7K_SDFSpaceJKL"] = {Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.Space, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L},
}

local function sendKey(kc, down)
    if not kc then return end
    if VIM then
        pcall(function() VIM:SendKeyEvent(down, kc, false, game) end)
    elseif keypress and keyrelease then
        pcall(function() if down then keypress(kc.Value) else keyrelease(kc.Value) end end)
    end
end

local function tapScreen(pos)
    if VIM then
        pcall(function()
            VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
            task.defer(function()
                pcall(function() VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1) end)
            end)
        end)
    end
end

local function releaseAllRhythm()
    for _, ln in ipairs(Rhythm.lanes) do
        if ln.holding then
            ln.holding = false
            sendKey(ln.key, false)
        end
    end
end

local function detectKeyFromObj(obj)
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local t = d.Text:upper():gsub("%s+", "")
            if KEY_MAP[t] then return KEY_MAP[t] end
        end
    end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
        local t = obj.Text:upper():gsub("%s+", "")
        if KEY_MAP[t] then return KEY_MAP[t] end
    end
    return nil
end

local function isVisibleGui(obj)
    local cur = obj
    while cur and cur:IsA("GuiBase2d") do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        cur = cur.Parent
    end
    if cur and cur:IsA("ScreenGui") and not cur.Enabled then return false end
    return true
end

local function scanRhythmTrack()
    Rhythm.lastScan = tick()
    releaseAllRhythm()
    Rhythm.lanes = {}
    Rhythm.guiName = "Tidak ditemukan"

    local pgui = LP:FindFirstChild("PlayerGui")
    if not pgui then return false end

    local wantCount = R.LaneMode == "4K" and 4 or R.LaneMode == "5K" and 5 or R.LaneMode == "6K" and 6 or R.LaneMode == "7K" and 7 or nil
    local bestGroup, bestScore = nil, -1

    for _, sg in ipairs(pgui:GetChildren()) do
        if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= "DRAXX" then
            for _, container in ipairs(sg:GetDescendants()) do
                if container:IsA("GuiObject") and isVisibleGui(container) then
                    local children = {}
                    for _, ch in ipairs(container:GetChildren()) do
                        if ch:IsA("GuiObject") and ch.Visible and ch.AbsoluteSize.X >= 18 and ch.AbsoluteSize.Y >= 18 then
                            table.insert(children, ch)
                        end
                    end
                    local n = #children
                    if (wantCount and n == wantCount) or (not wantCount and n >= 4 and n <= 7) then
                        -- Check horizontal alignment (same Y row, similar sizes)
                        local y0, w0, h0 = children[1].AbsolutePosition.Y, children[1].AbsoluteSize.X, children[1].AbsoluteSize.Y
                        local aligned = true
                        for i = 2, n do
                            local c = children[i]
                            if math.abs(c.AbsolutePosition.Y - y0) > 25 or math.abs(c.AbsoluteSize.X - w0) > 30 then
                                aligned = false
                                break
                            end
                        end
                        if aligned then
                            local score = n * 10
                            local nm = container.Name:lower()
                            if nm:find("receptor") or nm:find("hit") or nm:find("lane") or nm:find("key") or nm:find("note") or nm:find("fret") or nm:find("track") then
                                score = score + 50
                            end
                            local sgNm = sg.Name:lower()
                            if sgNm:find("rhythm") or sgNm:find("band") or sgNm:find("music") or sgNm:find("song") or sgNm:find("game") then
                                score = score + 30
                            end
                            -- Receptors are usually near bottom (>55% screen height) or top (<35% screen height)
                            local vpY = Camera.ViewportSize.Y
                            if y0 > vpY * 0.55 or y0 < vpY * 0.35 then score = score + 15 end
                            if score > bestScore then
                                bestScore = score
                                bestGroup = {sg = sg, container = container, children = children}
                            end
                        end
                    end
                end
            end
        end
    end

    if not bestGroup then return false end

    table.sort(bestGroup.children, function(a, b) return a.AbsolutePosition.X < b.AbsolutePosition.X end)
    local preset = PRESETS[R.KeyPreset] or PRESETS.DFJK
    Rhythm.guiName = bestGroup.sg.Name .. "." .. bestGroup.container.Name

    for i, obj in ipairs(bestGroup.children) do
        local detectedKey = detectKeyFromObj(obj)
        local key = detectedKey or preset[i] or preset[((i - 1) % #preset) + 1]
        local pos = obj.AbsolutePosition
        local sz = obj.AbsoluteSize
        table.insert(Rhythm.lanes, {
            obj = obj,
            center = Vector2.new(pos.X + sz.X / 2, pos.Y + sz.Y / 2),
            size = sz,
            key = key,
            holding = false,
            holdUntil = 0,
        })
    end
    return true
end

local function updateRhythm()
    if not R.Autoplay then
        releaseAllRhythm()
        return
    end
    if #Rhythm.lanes == 0 or not Rhythm.lanes[1].obj:IsDescendantOf(LP.PlayerGui) then
        if tick() - Rhythm.lastScan > 1 then scanRhythmTrack() end
        if #Rhythm.lanes == 0 then return end
    end

    local now = tick()
    -- Release expired holds
    for _, ln in ipairs(Rhythm.lanes) do
        local pos = ln.obj.AbsolutePosition
        local sz = ln.obj.AbsoluteSize
        ln.center = Vector2.new(pos.X + sz.X / 2, pos.Y + sz.Y / 2)
        ln.size = sz
        if ln.holding and now >= ln.holdUntil then
            ln.holding = false
            sendKey(ln.key, false)
        end
    end

    -- Find track root to scan incoming notes
    local laneParent = Rhythm.lanes[1].obj.Parent
    local trackRoot = laneParent and laneParent.Parent or laneParent
    if not trackRoot then return end

    -- Humanized accuracy jitter
    local missChance = math.max(0, (100 - R.Accuracy) * 0.008)
    local jitter = R.Humanize and ((100 - R.Accuracy) * 0.65) or 0

    for _, obj in ipairs(trackRoot:GetDescendants()) do
        if obj:IsA("GuiObject") and obj.Visible and not Rhythm.hitNotes[obj] then
            -- Skip receptors themselves and tiny/huge background frames
            local isReceptor = false
            for _, ln in ipairs(Rhythm.lanes) do
                if obj == ln.obj or obj:IsDescendantOf(ln.obj) or ln.obj:IsDescendantOf(obj) then
                    isReceptor = true
                    break
                end
            end
            if not isReceptor then
                local nPos = obj.AbsolutePosition
                local nSz = obj.AbsoluteSize
                if nSz.X >= 12 and nSz.X <= 160 and nSz.Y >= 8 and nSz.Y <= 400 and obj.BackgroundTransparency < 0.98 then
                    local nCx = nPos.X + nSz.X / 2
                    local nCy = nPos.Y + nSz.Y / 2
                    for _, ln in ipairs(Rhythm.lanes) do
                        if math.abs(nCx - ln.center.X) <= math.max(ln.size.X * 0.6, 25) then
                            local offset = (nCy - ln.center.Y) + R.Offset
                            if jitter > 0 then
                                offset = offset + (math.random() * 2 - 1) * jitter
                            end
                            if math.abs(offset) <= R.HitWindow then
                                Rhythm.hitNotes[obj] = true
                                if missChance > 0 and math.random() < missChance then
                                    Rhythm.stats.misses = Rhythm.stats.misses + 1
                                    Rhythm.stats.combo = 0
                                    break
                                end

                                Rhythm.stats.hits = Rhythm.stats.hits + 1
                                Rhythm.stats.combo = Rhythm.stats.combo + 1
                                Rhythm.stats.lastOffset = math.floor(offset)
                                if math.abs(offset) <= 10 then
                                    Rhythm.stats.perfect = Rhythm.stats.perfect + 1
                                else
                                    Rhythm.stats.great = Rhythm.stats.great + 1
                                end

                                local isHold = R.HoldNotes and (nSz.Y > ln.size.Y * 1.45)
                                if isHold then
                                    local dur = math.clamp((nSz.Y / math.max(ln.size.Y, 20)) * 0.14, 0.08, 1.5)
                                    ln.holding = true
                                    ln.holdUntil = now + dur
                                    sendKey(ln.key, true)
                                else
                                    sendKey(ln.key, true)
                                    task.delay(0.03, function() sendKey(ln.key, false) end)
                                    if R.TouchFallback and not VIM then tapScreen(ln.center) end
                                end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end

--// TELEPORT / MOVEMENT HELPERS
local savedPos, specTarget, followTarget
local waypoints = {}
local flyBV
local flyUp, flyDown = false, false

local function myRoot()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function tpPos(pos)
    local r = myRoot()
    if not r then return false end
    r.AssemblyLinearVelocity = Vector3.zero
    r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    return true
end
local function tpPlayer(p)
    local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if h and tpPos(h.Position - h.CFrame.LookVector * 3) then notify("TP ke " .. p.DisplayName) else notify("Target tidak ditemukan") end
end
local function nearest(kind)
    local r = myRoot()
    if not r then return end
    local best, bd
    if kind == "Player" then
        for p in pairs(PEnts) do
            local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if h then
                local d = (h.Position - r.Position).Magnitude
                if not bd or d < bd then bd = d best = h.Position end
            end
        end
    else
        for m, e in pairs(Ents) do
            if e.kind == kind and m.Parent then
                local ok, cf = pcall(m.GetPivot, m)
                if ok then
                    local d = (cf.Position - r.Position).Magnitude
                    if d > 5 and (not bd or d < bd) then bd = d best = cf.Position end
                end
            end
        end
    end
    return best
end
local function tpNearest(kind)
    local pos = nearest(kind)
    if pos and tpPos(pos) then notify("TP ke " .. kind .. " terdekat") else notify(kind .. " tidak ketemu") end
end
local function rayFrom(x, y)
    local ray = Camera:ViewportPointToRay(x, y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    return Workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
end
local function spectate(p)
    local own = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if not p or specTarget == p then
        specTarget = nil
        if own then Camera.CameraSubject = own end
        notify("Spectate off")
        return
    end
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if h then specTarget = p Camera.CameraSubject = h notify("Spectate " .. p.DisplayName) end
end
local function follow(p)
    if followTarget == p then followTarget = nil notify("Follow off") else followTarget = p notify("Follow " .. p.DisplayName) end
end

local function flyBtn(txt, y, setter)
    local b = make("TextButton", {Size = UDim2.fromOffset(48, 48), Position = UDim2.new(1, -66, 0.5, y),
        BackgroundColor3 = C.Panel, BackgroundTransparency = 0.1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = C.Accent, Visible = false, AutoButtonColor = false}, gui)
    corner(b, 24)
    local st = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, b)
    reg(function(c) b.TextColor3 = c st.Color = c end)
    b.InputBegan:Connect(function(i) if isPress(i) then setter(true) tw(b, {BackgroundTransparency = 0.5}, 0.08) end end)
    b.InputEnded:Connect(function(i) if isPress(i) then setter(false) tw(b, {BackgroundTransparency = 0.1}, 0.1) end end)
    return b
end
local upBtn = flyBtn("UP", -54, function(v) flyUp = v end)
local dnBtn = flyBtn("DN", 4, function(v) flyDown = v end)
local function stopFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    upBtn.Visible = false dnBtn.Visible = false
    flyUp, flyDown = false, false
end

conn(RunService.Heartbeat, function()
    if specTarget then
        local h = specTarget.Character and specTarget.Character:FindFirstChildOfClass("Humanoid")
        if h and Camera.CameraSubject ~= h then Camera.CameraSubject = h end
    end
    if followTarget and not followTarget.Parent then followTarget = nil end
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end

    if followTarget then
        local h = followTarget.Character and followTarget.Character:FindFirstChild("HumanoidRootPart")
        if h then root.CFrame = h.CFrame * CFrame.new(0, 0, 4) end
    end
    if M.Speed then hum.WalkSpeed = M.SpeedValue end
    if M.JumpOn then hum.UseJumpPower = true hum.JumpPower = M.JumpValue end
    if M.GravityOn then Workspace.Gravity = M.GravityValue end

    if M.Fly then
        if not flyBV or flyBV.Parent ~= root then
            if flyBV then flyBV:Destroy() end
            flyBV = make("BodyVelocity", {Name = "DRAXXFly", MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero}, root)
        end
        upBtn.Visible = true dnBtn.Visible = true
        local md = hum.MoveDirection
        local look = Camera.CFrame.LookVector
        local vel = Vector3.zero
        if md.Magnitude > 0 then
            local flat = Vector3.new(look.X, 0, look.Z)
            local fwd = flat.Magnitude > 0 and md:Dot(flat.Unit) or 0
            vel = md * M.FlySpeed + Vector3.new(0, look.Y * M.FlySpeed * fwd, 0)
        end
        local up = flyUp or UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space)
        local dn = flyDown or UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftShift)
        vel = vel + Vector3.new(0, ((up and 1 or 0) - (dn and 1 or 0)) * M.FlySpeed, 0)
        flyBV.Velocity = vel
    elseif flyBV then
        stopFly()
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
conn(UIS.InputBegan, function(i, gp)
    if gp or not M.ClickTP then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local res = rayFrom(i.Position.X, i.Position.Y)
        if res then tpPos(res.Position) notify("Click TP") end
    end
end)

--// GAME INFO DATA
local function detectMap()
    for _, n in ipairs({"Map", "map", "MAP", "World", "City", "Town", "Level", "Environment"}) do
        local o = Workspace:FindFirstChild(n)
        if o then return o.Name .. " (" .. o.ClassName .. ")" end
    end
    return GI.Name
end
local function getPing()
    local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    return ok and (math.floor(v) .. " ms") or "-"
end
local function fmtTime(s)
    s = math.floor(s)
    return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
end

--// CONFIG SAVE/LOAD
local CFG_FILE = "DRAXX_config.json"
local function flat(t)
    local o = {}
    for k, v in pairs(t) do
        local ty = type(v)
        if ty == "boolean" or ty == "number" or ty == "string" then o[k] = v end
    end
    return o
end
local function saveCfg()
    if not writefile then notify("writefile tidak support") return end
    local data = {G = flat(G), M = flat(M), R = flat(R), Player = flat(S.Player), NPC = flat(S.NPC), Car = flat(S.Car)}
    local ok = pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(data)) end)
    notify(ok and "Config disimpan" or "Gagal simpan")
end
local function loadCfg()
    if not (readfile and isfile and isfile(CFG_FILE)) then notify("Config belum ada") return end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CFG_FILE)) end)
    if not ok then notify("Config rusak") return end
    local function apply(dst, src) if src then for k, v in pairs(src) do if dst[k] ~= nil then dst[k] = v end end end end
    apply(G, data.G) apply(M, data.M) apply(R, data.R) apply(S.Player, data.Player) apply(S.NPC, data.NPC) apply(S.Car, data.Car)
    notify("Config dimuat (buka ulang menu buat refresh tampilan)")
end

local unload

--// ================= UI =================
do
    local W, H = 560, 350
    local main = make("Frame", {Name = "Main", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = C.BG, BorderSizePixel = 0, ClipsDescendants = true, Active = true}, gui)
    corner(main, 10)
    local mainStroke = make("UIStroke", {Color = C.Border, Thickness = 1}, main)
    local mainScale = make("UIScale", {Scale = M.UIScale}, main)

    local titleBar = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Panel, BorderSizePixel = 0, Active = true}, main)
    local grad = make("UIGradient", {Rotation = 0}, titleBar)
    reg(function(c)
        grad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.Panel:Lerp(c, 0.32)), ColorSequenceKeypoint.new(1, C.Panel)})
    end)
    local tline = make("Frame", {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BorderSizePixel = 0, BackgroundColor3 = C.Accent}, titleBar)
    reg(function(c) tline.BackgroundColor3 = c end)
    local titleLabel = make("TextLabel", {Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1,
        RichText = true, Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.Text,
        Text = 'DRAXX  <font size="11" color="rgb(140,140,165)">' .. ActiveGame.name .. '  •  v4.5</font>'}, titleBar)

    local body = make("Frame", {Size = UDim2.new(1, 0, 1, -34), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1}, main)
    local minimized = false
    local function setMin(v)
        minimized = v
        body.Visible = not v
        tw(main, {Size = v and UDim2.fromOffset(W, 34) or UDim2.fromOffset(W, H)}, 0.18)
    end
    local function titleBtn(txt, xoff, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, xoff, 0, 2), BackgroundTransparency = 1,
            Text = txt, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Dim, AutoButtonColor = false}, titleBar)
        corner(b, 6)
        b.MouseEnter:Connect(function() b.TextColor3 = C.Text tw(b, {BackgroundTransparency = 0.8}, 0.1) b.BackgroundColor3 = C.Accent end)
        b.MouseLeave:Connect(function() b.TextColor3 = C.Dim tw(b, {BackgroundTransparency = 1}, 0.1) end)
        b.MouseButton1Click:Connect(cb)
    end
    titleBtn("–", -64, function() setMin(not minimized) end)
    titleBtn("✕", -32, function() main.Visible = false end)

    local float = make("Frame", {Size = UDim2.fromOffset(250, 32), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
        BackgroundColor3 = C.Panel, BorderSizePixel = 0, Active = true}, gui)
    corner(float, 16)
    local floatStroke = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, float)
    local floatScale = make("UIScale", {Scale = math.clamp(M.UIScale, 0.8, 1.1)}, float)
    local dot = make("Frame", {Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(13, 11), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, float)
    corner(dot, 5)
    reg(function(c) floatStroke.Color = c dot.BackgroundColor3 = c end)
    make("TextLabel", {Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(30, 0), BackgroundTransparency = 1, RichText = true,
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.Text,
        Text = 'DRAXX  <font color="rgb(130,130,150)">|  tap to open / close</font>'}, float)
    task.spawn(function()
        while running do
            tw(dot, {BackgroundTransparency = 0.6}, 0.8) task.wait(0.8)
            tw(dot, {BackgroundTransparency = 0}, 0.8) task.wait(0.8)
        end
    end)

    local function drag(handle, target, scaleObj, onTap)
        local dragging, moved, startIn, startPos = false, false, nil, nil
        handle.InputBegan:Connect(function(i)
            if isPress(i) then dragging = true moved = false startIn = i.Position startPos = target.Position end
        end)
        conn(UIS.InputChanged, function(i)
            if dragging and isMove(i) then
                local dl = (i.Position - startIn)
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
    drag(titleBar, main, mainScale)
    local function toggleMenu()
        if main.Visible then main.Visible = false else main.Visible = true if minimized then setMin(false) end end
    end
    drag(float, float, floatScale, toggleMenu)
    conn(UIS.InputBegan, function(i, gp)
        if not gp and i.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
    end)

    local sidebar = make("Frame", {Size = UDim2.new(0, 124, 1, 0), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, body)
    make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Border, BorderSizePixel = 0, ZIndex = 2}, sidebar)

    local prof = make("Frame", {Size = UDim2.new(1, -12, 0, 46), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Item, BorderSizePixel = 0}, sidebar)
    corner(prof, 8)
    local av = make("ImageLabel", {Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Item2,
        Image = headshot(LP.UserId), BorderSizePixel = 0}, prof)
    corner(av, 17)
    local avStroke = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, av)
    reg(function(c) avStroke.Color = c end)
    make("TextLabel", {Size = UDim2.new(1, -46, 0, 18), Position = UDim2.fromOffset(44, 6), BackgroundTransparency = 1, Text = LP.DisplayName,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, prof)
    make("TextLabel", {Size = UDim2.new(1, -46, 0, 14), Position = UDim2.fromOffset(44, 22), BackgroundTransparency = 1, Text = "@" .. LP.Name,
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, prof)

    local tabList = make("ScrollingFrame", {Size = UDim2.new(1, -1, 1, -58), Position = UDim2.fromOffset(0, 58), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, sidebar)
    make("UIListLayout", {Padding = UDim.new(0, 2)}, tabList)
    make("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, tabList)
    local content = make("Frame", {Size = UDim2.new(1, -124, 1, 0), Position = UDim2.fromOffset(124, 0), BackgroundTransparency = 1}, body)

    local tabs = {}
    local function selectTab(name)
        for n, t in pairs(tabs) do
            local on = n == name
            t.page.Visible = on
            t.on = on
            tw(t.btn, {BackgroundTransparency = on and 0.75 or 1}, 0.12)
            t.btn.TextColor3 = on and C.Text or C.Dim
            t.bar.Visible = on
        end
    end
    local function addTab(icon, name)
        if tabs[name] then return tabs[name].page end
        local btn = make("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
            Text = icon .. "  " .. name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Dim, AutoButtonColor = false,
            TextXAlignment = Enum.TextXAlignment.Left}, tabList)
        corner(btn, 6)
        make("UIPadding", {PaddingLeft = UDim.new(0, 12)}, btn)
        local bar = make("Frame", {Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, -10, 0.5, -8), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Visible = false}, btn)
        corner(bar, 2)
        reg(function(c) bar.BackgroundColor3 = c btn.BackgroundColor3 = c end)
        local page = make("ScrollingFrame", {Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, content)
        make("UIListLayout", {Padding = UDim.new(0, 4)}, page)
        make("UIPadding", {PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6)}, page)
        local t = {btn = btn, page = page, bar = bar, on = false}
        tabs[name] = t
        btn.MouseEnter:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 0.9}, 0.1) end end)
        btn.MouseLeave:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 1}, 0.1) end end)
        btn.MouseButton1Click:Connect(function() selectTab(name) end)
        return page
    end

    -- components
    local function row(page, h)
        local r = make("Frame", {Size = UDim2.new(1, 0, 0, h or 28), BackgroundColor3 = C.Item, BorderSizePixel = 0}, page)
        corner(r, 6)
        return r
    end
    local function label(parent, text, size, pos)
        return make("TextLabel", {Size = size or UDim2.new(1, -60, 1, 0), Position = pos or UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
            Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, parent)
    end
    local function addSection(page, text)
        local r = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, page)
        local t = make("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = string.upper(text), Font = Enum.Font.GothamBold,
            TextSize = 11, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left}, r)
        local ln = make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.7, BorderSizePixel = 0}, r)
        reg(function(c) t.TextColor3 = c ln.BackgroundColor3 = c end)
    end
    local function addToggle(page, text, tbl, key, cb)
        local r = row(page)
        label(r, text)
        local track = make("Frame", {Size = UDim2.fromOffset(34, 17), Position = UDim2.new(1, -44, 0.5, -8), BorderSizePixel = 0,
            BackgroundColor3 = tbl[key] and C.Accent or C.Item2}, r)
        corner(track, 9)
        local knob = make("Frame", {Size = UDim2.fromOffset(13, 13), Position = tbl[key] and UDim2.fromOffset(19, 2) or UDim2.fromOffset(2, 2),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, track)
        corner(knob, 7)
        reg(function(c) if tbl[key] then track.BackgroundColor3 = c end end)
        local hit = make("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 3}, r)
        hit.MouseButton1Click:Connect(function()
            tbl[key] = not tbl[key]
            tw(track, {BackgroundColor3 = tbl[key] and C.Accent or C.Item2}, 0.15)
            tw(knob, {Position = tbl[key] and UDim2.fromOffset(19, 2) or UDim2.fromOffset(2, 2)}, 0.15)
            if cb then cb(tbl[key]) end
        end)
        hit.MouseEnter:Connect(function() tw(r, {BackgroundColor3 = C.Item2:Lerp(C.Item, 0.5)}, 0.1) end)
        hit.MouseLeave:Connect(function() tw(r, {BackgroundColor3 = C.Item}, 0.1) end)
    end
    local function addSlider(page, text, tbl, key, min, max, step, cb)
        step = step or 1
        local function fmt(v) return step < 0.1 and string.format("%.2f", v) or (step < 1 and string.format("%.1f", v) or tostring(math.floor(v))) end
        local r = row(page, 40)
        label(r, text, UDim2.new(1, -74, 0, 18), UDim2.fromOffset(10, 3))
        local val = make("TextLabel", {Size = UDim2.fromOffset(60, 18), Position = UDim2.new(1, -68, 0, 3), BackgroundTransparency = 1,
            Text = fmt(tbl[key]), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right}, r)
        local bar = make("Frame", {Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 28), BackgroundColor3 = C.Item2, BorderSizePixel = 0}, r)
        corner(bar, 3)
        local fill = make("Frame", {Size = UDim2.new((tbl[key] - min) / (max - min), 0, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, bar)
        corner(fill, 3)
        local knob = make("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, fill)
        corner(knob, 6)
        reg(function(c) fill.BackgroundColor3 = c val.TextColor3 = c end)
        local dragging = false
        local function set(x)
            local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            local v = math.clamp(math.floor((min + (max - min) * rel) / step + 0.5) * step, min, max)
            tbl[key] = v
            fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
            val.Text = fmt(v)
            if cb then cb(v) end
        end
        r.InputBegan:Connect(function(i)
            if isPress(i) then dragging = true page.ScrollingEnabled = false set(i.Position.X) end
        end)
        conn(UIS.InputChanged, function(i) if dragging and isMove(i) then set(i.Position.X) end end)
        conn(UIS.InputEnded, function(i) if dragging and isPress(i) then dragging = false page.ScrollingEnabled = true end end)
    end
    local function addCycle(page, text, tbl, key, options, cb)
        local r = row(page)
        label(r, text)
        local b = make("TextButton", {Size = UDim2.fromOffset(96, 20), Position = UDim2.new(1, -104, 0.5, -10), BackgroundColor3 = C.Item2,
            Text = tbl[key], Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Text, AutoButtonColor = false}, r)
        corner(b, 5)
        b.MouseButton1Click:Connect(function()
            local idx = table.find(options, tbl[key]) or 1
            tbl[key] = options[idx % #options + 1]
            b.Text = tbl[key]
            if cb then cb(tbl[key]) end
        end)
    end
    local PALETTE = {Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 255, 120), Color3.fromRGB(80, 170, 255),
        Color3.fromRGB(255, 220, 60), Color3.fromRGB(200, 90, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 150, 40)}
    local function addColors(page, text, tbl, key)
        local r = row(page)
        label(r, text, UDim2.fromOffset(50, 28))
        local swatches = {}
        local function refresh() for c, s in pairs(swatches) do s.Thickness = (tbl[key] == c) and 2 or 0 end end
        for i, c in ipairs(PALETTE) do
            local b = make("TextButton", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 62 + (i - 1) * 24, 0.5, -9),
                BackgroundColor3 = c, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, r)
            corner(b, 9)
            swatches[c] = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 0}, b)
            b.MouseButton1Click:Connect(function() tbl[key] = c refresh() end)
        end
        refresh()
    end
    local function addButton(page, text, cb)
        local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Accent, Text = text, Font = Enum.Font.GothamBold,
            TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0}, page)
        corner(b, 6)
        reg(function(c) b.BackgroundColor3 = c end)
        b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0.2}, 0.1) end)
        b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.1) end)
        b.MouseButton1Down:Connect(function() tw(b, {BackgroundTransparency = 0.45}, 0.05) end)
        b.MouseButton1Click:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.12) cb() end)
        return b
    end
    local function addInfo(page, text)
        local r = row(page)
        label(r, text, UDim2.new(0.4, 0, 1, 0))
        return make("TextLabel", {Size = UDim2.new(0.6, -10, 1, 0), Position = UDim2.new(0.4, 0, 0, 0), BackgroundTransparency = 1,
            Text = "-", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd}, r)
    end
    local function smallBtn(parent, text, x, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(34, 20), Position = UDim2.new(1, x, 0.5, -10), BackgroundColor3 = C.Item2,
            Text = text, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, parent)
        corner(b, 5)
        b.MouseEnter:Connect(function() tw(b, {BackgroundColor3 = C.Accent}, 0.1) end)
        b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = C.Item2}, 0.1) end)
        b.MouseButton1Click:Connect(cb)
    end
    local function note(page, text, h)
        local r = row(page, h or 40)
        make("TextLabel", {Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, TextWrapped = true,
            Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
    end
    local function userRow(parent, p, h)
        local r = make("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.Item, BorderSizePixel = 0}, parent)
        corner(r, 6)
        local img = make("ImageLabel", {Size = UDim2.fromOffset(h - 10, h - 10), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Item2,
            Image = headshot(p.UserId), BorderSizePixel = 0}, r)
        corner(img, (h - 10) / 2)
        return r
    end

    --// RHYTHM TAB BUILDER (Auto-loaded for Rhythm System V3 or forced via Misc)
    local rGuiInfo, rLanesInfo, rHitsInfo, rAccInfo, rComboInfo
    local function buildRhythmTab()
        if tabs["Rhythm"] then return end
        local pRhy = addTab("🎵", "Rhythm")
        addSection(pRhy, "Rhythm System V3 Autoplay")
        addToggle(pRhy, "Enable Autoplay", R, "Autoplay", function(on)
            if on then
                if #Rhythm.lanes == 0 then scanRhythmTrack() end
                notify(#Rhythm.lanes > 0 and ("Autoplay ON (" .. #Rhythm.lanes .. " lanes)") or "Autoplay ON (menunggu track)")
            else
                releaseAllRhythm()
                notify("Autoplay OFF")
            end
        end)
        addToggle(pRhy, "Hold / Sustain Notes", R, "HoldNotes")
        addToggle(pRhy, "Humanize Accuracy", R, "Humanize")
        addToggle(pRhy, "Touch/Tap Fallback (Mobile)", R, "TouchFallback")
        addSection(pRhy, "Accuracy & Timing")
        addSlider(pRhy, "Target Accuracy %", R, "Accuracy", 50, 100, 1)
        addSlider(pRhy, "Timing Offset (px)", R, "Offset", -50, 50, 1)
        addSlider(pRhy, "Hit Window (px)", R, "HitWindow", 10, 80, 2)
        addSection(pRhy, "Track & Keybinds")
        addCycle(pRhy, "Lane Count", R, "LaneMode", {"Auto", "4K", "5K", "6K", "7K"}, function() scanRhythmTrack() end)
        addCycle(pRhy, "Keybind Preset", R, "KeyPreset", {"DFJK", "ASDF", "Arrows", "5K_DFSpaceJK", "6K_SDFJKL", "7K_SDFSpaceJKL"}, function() scanRhythmTrack() end)
        addButton(pRhy, "SCAN / RE-DETECT TRACK", function()
            local ok = scanRhythmTrack()
            notify(ok and ("Track ketemu: " .. #Rhythm.lanes .. " lanes") or "Track belum muncul (mulai lagu dulu)")
        end)
        addButton(pRhy, "RESET STATS", function()
            Rhythm.stats = {hits = 0, perfect = 0, great = 0, misses = 0, combo = 0, lastOffset = 0}
            notify("Stats direset")
        end)
        addSection(pRhy, "Live Rhythm Status")
        rGuiInfo = addInfo(pRhy, "Detected Track")
        rLanesInfo = addInfo(pRhy, "Lanes")
        rHitsInfo = addInfo(pRhy, "Hits / Miss")
        rAccInfo = addInfo(pRhy, "Real Accuracy")
        rComboInfo = addInfo(pRhy, "Combo / Offset")
        note(pRhy, "Mulai lagu di Rhythm System V3 lalu klik SCAN TRACK jika lane belum terdeteksi otomatis.", 36)
    end

    -- Load Rhythm tab immediately if detected in GAME_DB
    if ActiveGame.id == "RhythmV3" then
        buildRhythmTab()
    end

    --// UNIVERSAL TABS
    local function buildChar(page, cfg, title, npc)
        addSection(page, title)
        addToggle(page, "Enable", cfg, "Enabled")
        if npc then addToggle(page, "Hide Dead NPC", cfg, "HideDead") end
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
    buildChar(addTab("👤", "Player"), S.Player, "Player ESP")
    local pNPC = addTab("🤖", "NPC")
    buildChar(pNPC, S.NPC, "NPC ESP", true)
    addButton(pNPC, "RESCAN NPC + CAR", function() task.spawn(scan) notify("Scanning...") end)

    local pCar = addTab("🚗", "Car")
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
    addButton(pCar, "RESCAN NPC + CAR", function() task.spawn(scan) notify("Scanning...") end)

    local pVis = addTab("👁", "Visual")
    addSection(pVis, "Radar")
    addToggle(pVis, "Radar", M, "Radar")
    addSlider(pVis, "Radar Size", M, "RadarSize", 80, 200, 5)
    addSlider(pVis, "Radar Range", M, "RadarRange", 50, 1000, 10)
    addSection(pVis, "HUD")
    addToggle(pVis, "Crosshair", M, "Crosshair")
    addToggle(pVis, "Watermark + FPS", M, "Watermark")
    addSection(pVis, "World")
    addToggle(pVis, "Custom FOV", M, "FOV", function(on) if not on then Camera.FieldOfView = 70 end end)
    addSlider(pVis, "FOV Value", M, "FOVValue", 40, 120, 1)
    addToggle(pVis, "Fullbright", M, "Fullbright", function(on) if not on then restoreLighting() end end)
    addToggle(pVis, "No Fog", M, "NoFog", function(on) if not on then restoreLighting() end end)
    addToggle(pVis, "Custom Time", M, "TimeOn", function(on) if not on then restoreLighting() end end)
    addSlider(pVis, "Time of Day", M, "TimeValue", 0, 24, 0.5)
    addToggle(pVis, "Unlimited Zoom", M, "UnlimitedZoom", function(on) if not on then LP.CameraMaxZoomDistance = origZoom end end)

    local pFly = addTab("🕊", "Fly")
    addSection(pFly, "Fly Hack")
    addToggle(pFly, "Enable Fly", M, "Fly", function(on) notify(on and "Fly ON (tombol UP/DN muncul)" or "Fly OFF") end)
    addSlider(pFly, "Fly Speed", M, "FlySpeed", 20, 250, 1)
    addToggle(pFly, "Noclip", M, "Noclip")
    note(pFly, "Joystick = arah terbang. Tombol UP/DN di kanan layar = naik/turun. PC: E/Space naik, Q/Shift turun.", 44)

    -- TELEPORT
    local pTP = addTab("📍", "Teleport")
    addSection(pTP, "Quick Teleport")
    addButton(pTP, "TP NEAREST PLAYER", function() tpNearest("Player") end)
    addButton(pTP, "TP NEAREST NPC", function() tpNearest("NPC") end)
    addButton(pTP, "TP NEAREST CAR", function() tpNearest("Car") end)
    addButton(pTP, "TP TO CROSSHAIR", function()
        local vp = Camera.ViewportSize
        local res = rayFrom(vp.X / 2, vp.Y / 2)
        if res then tpPos(res.Position) notify("TP ke crosshair") else notify("Tidak ada target") end
    end)
    addToggle(pTP, "Ctrl + Click TP (PC)", M, "ClickTP")
    addButton(pTP, "STOP SPECTATE / FOLLOW", function()
        followTarget = nil
        if specTarget then spectate(nil) else notify("Stopped") end
    end)
    addSection(pTP, "Waypoints")
    local wlist = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, pTP)
    make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, wlist)
    local function rebuildWP()
        for _, c in ipairs(wlist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for idx, wp in ipairs(waypoints) do
            local r = row(wlist, 28)
            r.LayoutOrder = idx
            label(r, "📌 " .. wp.name .. string.format("  (%d, %d, %d)", wp.pos.X, wp.pos.Y, wp.pos.Z), UDim2.new(1, -90, 1, 0), UDim2.fromOffset(8, 0))
            smallBtn(r, "TP", -78, function() tpPos(wp.pos) notify("TP " .. wp.name) end)
            smallBtn(r, "DEL", -40, function() table.remove(waypoints, idx) rebuildWP() end)
        end
    end
    addButton(pTP, "ADD WAYPOINT (posisi sekarang)", function()
        local r = myRoot()
        if r then table.insert(waypoints, {name = "WP" .. (#waypoints + 1), pos = r.Position}) rebuildWP() notify("Waypoint ditambah") end
    end)
    addSection(pTP, "Player List")
    local plist = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, pTP)
    make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, plist)
    local function rebuild()
        for _, c in ipairs(plist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local list = Players:GetPlayers()
        table.sort(list, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
        for _, p in ipairs(list) do
            if p ~= LP then
                local r = userRow(plist, p, 34)
                label(r, p.DisplayName, UDim2.new(1, -170, 1, 0), UDim2.fromOffset(40, 0))
                smallBtn(r, "TP", -118, function() tpPlayer(p) end)
                smallBtn(r, "SPEC", -80, function() spectate(p) end)
                smallBtn(r, "FLW", -42, function() follow(p) end)
            end
        end
    end
    addButton(pTP, "REFRESH PLAYER LIST", function() rebuild() notify("List diperbarui") end)
    rebuild()

    -- GAME
    local pGame = addTab("🎮", "Game")
    addSection(pGame, "Game Info")
    local card = make("Frame", {Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = C.Item, BorderSizePixel = 0}, pGame)
    corner(card, 8)
    local gicon = make("ImageLabel", {Size = UDim2.fromOffset(52, 52), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
        Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150"}, card)
    corner(gicon, 8)
    local gTitle = make("TextLabel", {Size = UDim2.new(1, -72, 0, 22), Position = UDim2.fromOffset(66, 8), BackgroundTransparency = 1, Text = "...",
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local gSub = make("TextLabel", {Size = UDim2.new(1, -72, 0, 16), Position = UDim2.fromOffset(66, 32), BackgroundTransparency = 1, Text = "-",
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local gMode = addInfo(pGame, "Hub Mode")
    local gMap = addInfo(pGame, "Map")
    local gPlace = addInfo(pGame, "Place ID")
    local gUni = addInfo(pGame, "Game ID")
    local gJob = addInfo(pGame, "Job ID")
    local gPl = addInfo(pGame, "Players")
    local gPing = addInfo(pGame, "Ping")
    local gUp = addInfo(pGame, "Server Uptime")
    gMode.Text = ActiveGame.name
    gPlace.Text = tostring(game.PlaceId)
    gUni.Text = tostring(game.GameId)
    gJob.Text = game.JobId ~= "" and game.JobId or "Studio"
    addButton(pGame, "COPY JOB ID", function() copy(game.JobId) end)
    addButton(pGame, "COPY PLACE ID", function() copy(tostring(game.PlaceId)) end)
    addSection(pGame, "Users in Server")
    local ulist = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, pGame)
    make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, ulist)
    local function rebuildUsers()
        for _, c in ipairs(ulist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local list = Players:GetPlayers()
        table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
        for _, p in ipairs(list) do
            local r = userRow(ulist, p, 42)
            make("TextLabel", {Size = UDim2.new(1, -56, 0, 18), Position = UDim2.fromOffset(50, 4), BackgroundTransparency = 1,
                Text = p.DisplayName .. "  (@" .. p.Name .. ")" .. (p == LP and "  [YOU]" or ""),
                Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = p == LP and C.Accent or C.Text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            make("TextLabel", {Size = UDim2.new(1, -56, 0, 14), Position = UDim2.fromOffset(50, 23), BackgroundTransparency = 1,
                Text = "ID: " .. p.UserId .. "  |  Akun: " .. p.AccountAge .. " hari" .. (p.Team and ("  |  " .. p.Team.Name) or ""),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end
    end
    addButton(pGame, "COPY USER LIST", function()
        local out = {}
        for _, p in ipairs(Players:GetPlayers()) do
            table.insert(out, p.DisplayName .. " (@" .. p.Name .. ") ID:" .. p.UserId)
        end
        copy(table.concat(out, "\n"))
    end)
    addButton(pGame, "REFRESH USERS", function() rebuildUsers() notify("User list diperbarui") end)
    rebuildUsers()

    conn(Players.PlayerAdded, function(p)
        if M.JoinNotify then notify("➕ " .. p.DisplayName .. " join") end
        task.delay(0.5, function() rebuild() rebuildUsers() end)
    end)
    conn(Players.PlayerRemoving, function(p)
        if M.JoinNotify then notify("➖ " .. p.DisplayName .. " leave") end
        if specTarget == p then spectate(nil) end
        if followTarget == p then followTarget = nil end
        task.delay(0.3, function() rebuild() rebuildUsers() end)
    end)

    -- CONFIG
    local pCfg = addTab("⚙", "Config")
    addSection(pCfg, "ESP Global")
    addToggle(pCfg, "Master Switch", G, "Enabled")
    addToggle(pCfg, "Team Check (Player)", G, "TeamCheck")
    addToggle(pCfg, "Team Color", G, "TeamColor")
    addToggle(pCfg, "Rainbow ESP", G, "Rainbow")
    addSlider(pCfg, "Max Distance", G, "MaxDistance", 100, 5000, 50)
    addSlider(pCfg, "Text Size", G, "TextSize", 10, 24, 1)
    addSlider(pCfg, "Line Thickness", G, "Thickness", 1, 5, 1)
    addCycle(pCfg, "Tracer Origin", G, "TracerOrigin", {"Bottom", "Center", "Top"})
    addSection(pCfg, "Config File")
    addButton(pCfg, "SAVE CONFIG", saveCfg)
    addButton(pCfg, "LOAD CONFIG", loadCfg)

    -- MISC
    local pMisc = addTab("🧰", "Misc")
    addSection(pMisc, "Movement")
    addToggle(pMisc, "Speed Hack", M, "Speed", function(on)
        if not on then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed = 16 end end
    end)
    addSlider(pMisc, "Walk Speed", M, "SpeedValue", 16, 200, 1)
    addToggle(pMisc, "Jump Power", M, "JumpOn", function(on)
        if not on then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.JumpPower = 50 end end
    end)
    addSlider(pMisc, "Jump Value", M, "JumpValue", 50, 300, 1)
    addToggle(pMisc, "Custom Gravity", M, "GravityOn", function(on) if not on then Workspace.Gravity = origGravity end end)
    addSlider(pMisc, "Gravity", M, "GravityValue", 0, 196, 1)
    addToggle(pMisc, "Infinite Jump", M, "InfJump")
    addSection(pMisc, "Modules & Other")
    addToggle(pMisc, "Anti AFK", M, "AntiAFK")
    addToggle(pMisc, "Join / Leave Notif", M, "JoinNotify")
    addButton(pMisc, "LOAD RHYTHM MODULE", function()
        buildRhythmTab()
        selectTab("Rhythm")
        notify("Rhythm module dimuat")
    end)
    addButton(pMisc, "SERVER HOP", function()
        notify("Mencari server...")
        pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
    end)

    -- THEME
    local pTheme = addTab("🎨", "Theme")
    addSection(pTheme, "Accent Color")
    local tr = row(pTheme, 74)
    for i, t in ipairs(THEMES) do
        local col, rw = (i - 1) % 4, math.floor((i - 1) / 4)
        local b = make("TextButton", {Size = UDim2.new(0.25, -8, 0, 26), Position = UDim2.new((col) * 0.25, 5, 0, 6 + rw * 32),
            BackgroundColor3 = t[2], Text = t[1], Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.new(1, 1, 1),
            AutoButtonColor = false, BorderSizePixel = 0}, tr)
        corner(b, 6)
        b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0.25}, 0.1) end)
        b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.1) end)
        b.MouseButton1Click:Connect(function() setAccent(t[2]) notify("Tema: " .. t[1]) end)
    end
    addSection(pTheme, "Interface")
    addSlider(pTheme, "UI Scale", M, "UIScale", 0.5, 1.5, 0.05, function(v)
        mainScale.Scale = v floatScale.Scale = math.clamp(v, 0.8, 1.1)
    end)

    -- INFO
    local pInfo = addTab("📊", "Info")
    addSection(pInfo, "Status")
    local iMode = addInfo(pInfo, "Active Mode")
    local iFps = addInfo(pInfo, "FPS")
    local iPl = addInfo(pInfo, "Players")
    local iNpc = addInfo(pInfo, "NPC tracked")
    local iNpcD = addInfo(pInfo, "NPC drawn")
    local iCar = addInfo(pInfo, "Car tracked")
    local iCarD = addInfo(pInfo, "Car drawn")
    local iPos = addInfo(pInfo, "Position")
    addSection(pInfo, "Actions")
    addButton(pInfo, "RESCAN NPC + CAR", function() task.spawn(scan) notify("Scanning...") end)
    addButton(pInfo, "COPY POSITION", function()
        local r = myRoot()
        if r then copy(string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z)) end
    end)
    addButton(pInfo, "REJOIN SERVER", function() TeleportService:Teleport(game.PlaceId, LP) end)
    addButton(pInfo, "UNLOAD DRAXX", function() unload() end)

    -- Fetch Marketplace Info & Fallback Name Detection
    task.spawn(function()
        local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        if ok and info then
            GI.Name = info.Name or "-"
            GI.Creator = (info.Creator and info.Creator.Name) or "-"
            if ActiveGame.isUniversal and GI.Name:lower():find("rhythm system v3") then
                ActiveGame = {id = "RhythmV3", name = "Rhythm System V3", defaultTab = "Rhythm", isUniversal = false}
                titleLabel.Text = 'DRAXX  <font size="11" color="rgb(140,140,165)">' .. ActiveGame.name .. '  •  v4.5</font>'
                gMode.Text = ActiveGame.name
                buildRhythmTab()
                selectTab("Rhythm")
                notify("Detected: Rhythm System V3")
            end
        else
            GI.Name = "tidak bisa diambil"
        end
    end)

    task.spawn(function()
        while running do
            local np, nc, npd, ncd = 0, 0, 0, 0
            for _, e in pairs(Ents) do
                if e.kind == "NPC" then np = np + 1 if e.d.shown then npd = npd + 1 end
                else nc = nc + 1 if e.d.shown then ncd = ncd + 1 end end
            end
            local r = myRoot()
            iMode.Text = ActiveGame.name
            iFps.Text = tostring(math.floor(fps))
            iPl.Text = tostring(#Players:GetPlayers())
            iNpc.Text = tostring(np) iNpcD.Text = tostring(npd)
            iCar.Text = tostring(nc) iCarD.Text = tostring(ncd)
            iPos.Text = r and string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z) or "-"
            gTitle.Text = GI.Name
            gSub.Text = "by " .. GI.Creator
            gMap.Text = detectMap()
            gPl.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
            gPing.Text = getPing()
            gUp.Text = fmtTime(Workspace.DistributedGameTime)

            if rGuiInfo then
                rGuiInfo.Text = Rhythm.guiName
                rLanesInfo.Text = tostring(#Rhythm.lanes) .. " lanes"
                rHitsInfo.Text = Rhythm.stats.hits .. " / " .. Rhythm.stats.misses
                local tot = Rhythm.stats.hits + Rhythm.stats.misses
                local acc = tot > 0 and ((Rhythm.stats.perfect + Rhythm.stats.great * 0.75) / tot * 100) or 100
                rAccInfo.Text = string.format("%.1f%%", acc)
                rComboInfo.Text = Rhythm.stats.combo .. " (" .. Rhythm.stats.lastOffset .. "px)"
            end
            task.wait(0.5)
        end
    end)

    reg(function(c) mainStroke.Color = C.Border end)
    setAccent(C.Accent)
    selectTab(ActiveGame.defaultTab)

    main.Size = UDim2.fromOffset(W, H - 40)
    tw(main, {Size = UDim2.fromOffset(W, H)}, 0.25)
end

unload = function()
    running = false
    R.Autoplay = false
    releaseAllRhythm()
    for _, c in ipairs(Conn) do pcall(function() c:Disconnect() end) end
    stopFly()
    for p in pairs(PEnts) do removePlayer(p) end
    for m in pairs(Ents) do removeEnt(m) end
    for _, l in ipairs(cross) do l:Remove() end
    for _, o in ipairs(radarDots) do o:Remove() end
    radarBG:Remove() radarOut:Remove() radarH:Remove() radarV:Remove() radarSelf:Remove()
    wm:Remove()
    restoreLighting()
    Workspace.Gravity = origGravity
    LP.CameraMaxZoomDistance = origZoom
    local own = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if own then Camera.CameraSubject = own end
    gui:Destroy()
end
if getgenv then getgenv().DRAXX_UNLOAD = unload end

--// INIT
for _, p in ipairs(Players:GetPlayers()) do addPlayer(p) end
conn(Players.PlayerAdded, addPlayer)
conn(Players.PlayerRemoving, removePlayer)
conn(RunService.RenderStepped, function(dt)
    frame(dt)
    updateRhythm()
end)
conn(Workspace.DescendantAdded, function(v)
    pcall(consider, v)
    task.defer(function() pcall(consider, v) end)
end)
task.spawn(function()
    while running do
        if S.NPC.Enabled or S.Car.Enabled then scan() end
        task.wait(1.5)
    end
end)
notify("DRAXX v4.5 loaded | Mode: " .. ActiveGame.name)
