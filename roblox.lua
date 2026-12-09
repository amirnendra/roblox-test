--// DRAXX v9.5 + ESP Engine v10 (zero-freeze) | Multi-Game Hub + Patrol Helper (Delta) | ESP Card Collection + Theme System
--// Profil: Patrol Sim (disesuaikan dgn scan map 99890824883215), Lifeguard, Universal (auto detect)
if getgenv and getgenv().DRAXX_UNLOAD then pcall(getgenv().DRAXX_UNLOAD) end

local X = {STRICT = false, boloNorm = "", t0 = os.clock()}
X.B = (getgenv and getgenv().DRAXX_B) or {} -- [bisect] flag uji: place / scan / cfg = false untuk mematikan bagian itu -- semua helper data-map ditaruh di sini (hemat jatah 200 local top-level)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
X.VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
X.TeleportService = game:GetService("TeleportService")
X.MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
X.HttpService = game:GetService("HttpService")
X.GuiService = game:GetService("GuiService")
X.Stats = game:GetService("Stats")
pcall(function() X.VIM = game:GetService("VirtualInputManager") end)
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--// LOADING SCREEN (tampil sebelum script selesai dimuat)
X.loadUI = function() end
X.loadDone = function() end
pcall(function()
    local g = Instance.new("ScreenGui")
    g.Name = "DRAXXLoad" g.ResetOnSpawn = false g.IgnoreGuiInset = true g.DisplayOrder = 1000
    g.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    local dim = Instance.new("Frame", g)
    dim.Size = UDim2.fromScale(1, 1) dim.BackgroundColor3 = Color3.new(0, 0, 0) dim.BackgroundTransparency = 0.06 dim.Active = true dim.BorderSizePixel = 0
    local card = Instance.new("Frame", dim)
    card.Size = UDim2.fromOffset(300, 124) card.AnchorPoint = Vector2.new(0.5, 0.5) card.Position = UDim2.fromScale(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(12, 12, 16) card.BorderSizePixel = 0
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
    local st = Instance.new("UIStroke", card) st.Color = Color3.fromRGB(60, 60, 70) st.Thickness = 1
    local t1 = Instance.new("TextLabel", card)
    t1.Size = UDim2.new(1, 0, 0, 34) t1.Position = UDim2.fromOffset(0, 12) t1.BackgroundTransparency = 1 t1.Text = "DRAXX"
    t1.Font = Enum.Font.Gotham t1.TextSize = 24 t1.TextColor3 = Color3.fromRGB(235, 235, 240)
    local t2 = Instance.new("TextLabel", card)
    t2.Size = UDim2.new(1, -24, 0, 16) t2.Position = UDim2.fromOffset(12, 58) t2.BackgroundTransparency = 1 t2.Text = "Memuat..."
    t2.Font = Enum.Font.Gotham t2.TextSize = 11 t2.TextColor3 = Color3.fromRGB(150, 150, 160)
    local track = Instance.new("Frame", card)
    track.Size = UDim2.new(1, -36, 0, 6) track.Position = UDim2.fromOffset(18, 92) track.BackgroundColor3 = Color3.fromRGB(34, 34, 40) track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(0, 3)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.fromScale(0.05, 1) fill.BackgroundColor3 = Color3.fromRGB(220, 220, 228) fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)
    X.loadUI = function(p, txt)
        pcall(function()
            t2.Text = (txt or "") .. "  " .. math.floor(math.clamp(p, 0, 1) * 100) .. "%"
            fill:TweenSize(UDim2.fromScale(math.clamp(p, 0, 1), 1), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.25, true)
        end)
    end
    X.loadStart = os.clock()
    task.delay(30, function() pcall(function() if X.guiRoot then X.guiRoot.Enabled = true end g:Destroy() end) end) -- jaga-jaga kalau build error, UI tetap muncul
    X.loadDone = function()
        local left = 1.4 - (os.clock() - X.loadStart)
        if left > 0 then task.wait(left) end
        pcall(function() if X.guiRoot then X.guiRoot.Enabled = true end end) -- UI utama baru tampil SETELAH loading selesai
        pcall(function()
            for _, o in ipairs({dim, card, t1, t2, track, fill}) do pcall(function() game:GetService("TweenService"):Create(o, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play() end) end
            game:GetService("TweenService"):Create(t1, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
            game:GetService("TweenService"):Create(t2, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
            task.delay(0.4, function() g:Destroy() end)
        end)
    end
    X.loadUI(0.1, "Memulai")
end)
task.wait()

X.RS = game:GetService("ReplicatedStorage")
--// THEME (kotak, gelap, aksen hijau ala Phantom)
local C = {
    BG = Color3.fromRGB(10, 15, 25), Panel = Color3.fromRGB(14, 21, 34),
    Item = Color3.fromRGB(19, 28, 44), Item2 = Color3.fromRGB(29, 41, 62),
    Border = Color3.fromRGB(38, 54, 80), Accent = Color3.fromRGB(40, 205, 230),
    Text = Color3.fromRGB(226, 233, 243), Dim = Color3.fromRGB(125, 140, 162),
    Card = Color3.fromRGB(10, 15, 25), -- warna kartu selalu ikut tema (bukan setelan aksen terpisah)
}
--// Accent Color berdiri sendiri DIHAPUS. Aksen hanya berasal dari palet tema.
local accentFns = {}
local function reg(fn) fn(C.Accent) table.insert(accentFns, fn) end
local function setAccent(c)
    local old = C.Accent
    C.Accent = c
    for _, fn in ipairs(accentFns) do pcall(fn, c) end
    -- sapu semua elemen GUI yang masih berwarna aksen lama (yang lupa didaftarkan ikut berubah)
    if X.guiRoot and old ~= c then
        for _, o in ipairs(X.guiRoot:GetDescendants()) do
            for _, pn in ipairs({"BackgroundColor3", "TextColor3", "ImageColor3", "ScrollBarImageColor3", "Color"}) do
                pcall(function() if o[pn] == old then o[pn] = c end end)
            end
        end
    end
end

--// ================= TEMA LENGKAP (ganti seluruh palet UI + kartu ESP + Smart Floating) =================
local function P(bg, panel, item, item2, border, acc, text, dim, card)
    local function c(t) return Color3.fromRGB(t[1], t[2], t[3]) end
    return {BG = c(bg), Panel = c(panel), Item = c(item), Item2 = c(item2), Border = c(border), Accent = c(acc), Text = c(text), Dim = c(dim), Card = c(card or bg)}
end
X.FULL = {
    {name = "DRAXX", pal = P({10, 15, 25}, {14, 21, 34}, {19, 28, 44}, {29, 41, 62}, {38, 54, 80}, {40, 205, 230}, {226, 233, 243}, {125, 140, 162})},
    {name = "Midnight Blue", pal = P({8, 12, 30}, {12, 18, 44}, {18, 27, 60}, {28, 42, 88}, {42, 64, 118}, {80, 150, 255}, {225, 232, 252}, {120, 138, 178})},
    {name = "Barcelona", pal = P({6, 16, 42}, {10, 24, 62}, {14, 34, 88}, {26, 52, 126}, {120, 24, 80}, {245, 190, 30}, {240, 240, 252}, {150, 165, 205})},
    {name = "Doctor Strange", pal = P({13, 10, 24}, {21, 14, 36}, {31, 20, 50}, {50, 31, 78}, {150, 44, 44}, {255, 122, 42}, {242, 232, 255}, {162, 150, 192})},
    {name = "Iron Man", pal = P({20, 8, 8}, {32, 12, 12}, {46, 17, 17}, {72, 25, 23}, {150, 112, 30}, {255, 198, 32}, {255, 240, 220}, {202, 162, 150})},
    {name = "Spider-Man", pal = P({10, 13, 34}, {16, 21, 52}, {24, 31, 74}, {40, 52, 114}, {196, 30, 42}, {232, 42, 54}, {242, 242, 252}, {150, 160, 200})},
    {name = "Cyberpunk", pal = P({11, 6, 22}, {19, 10, 36}, {30, 14, 54}, {48, 20, 84}, {200, 30, 140}, {252, 238, 10}, {244, 240, 255}, {176, 132, 196})},
    {name = "AMOLED Black", pal = P({0, 0, 0}, {7, 7, 9}, {15, 15, 18}, {27, 27, 32}, {44, 44, 50}, {0, 230, 160}, {236, 236, 238}, {132, 132, 138})},
    {name = "Arctic", pal = P({10, 23, 31}, {14, 33, 45}, {20, 45, 61}, {31, 66, 88}, {62, 112, 142}, {130, 226, 255}, {232, 248, 255}, {132, 172, 192})},
    {name = "Emerald", pal = P({6, 20, 14}, {10, 30, 22}, {14, 43, 31}, {22, 65, 47}, {42, 112, 82}, {40, 220, 130}, {226, 250, 240}, {122, 172, 152})},
    {name = "Crimson", pal = P({20, 6, 8}, {32, 10, 12}, {47, 14, 18}, {71, 22, 28}, {132, 40, 50}, {236, 40, 62}, {250, 226, 230}, {182, 132, 138})},
    {name = "Purple Nebula", pal = P({14, 8, 29}, {22, 12, 45}, {33, 18, 66}, {51, 28, 100}, {102, 62, 172}, {192, 112, 255}, {242, 232, 255}, {162, 142, 202}, nil)},
    {name = "Ghost White", pal = P({240, 242, 247}, {248, 249, 252}, {255, 255, 255}, {222, 226, 236}, {196, 202, 216}, {88, 98, 240}, {24, 28, 40}, {108, 114, 134}, {30, 34, 50})},
}
X.ovl = {}
local function pk(c) return math.floor(c.R * 255 + 0.5) * 65536 + math.floor(c.G * 255 + 0.5) * 256 + math.floor(c.B * 255 + 0.5) end
function X.applyTheme(name)
    local t
    for _, v in ipairs(X.FULL) do if v.name == name then t = v end end
    if not (t and X.guiRoot) then return false end
    local p = t.pal
    local keys = {"BG", "Panel", "Item", "Item2", "Border", "Text", "Dim"}
    local map, oldC = {}, {}
    for _, k in ipairs(keys) do oldC[k] = C[k] map[pk(C[k])] = p[k] end
    local card = p.Card
    local card2 = card:Lerp(Color3.new(1, 1, 1), 0.08)
    local ovMap = {[pk(Color3.fromRGB(30, 30, 33))] = card2, [pk(Color3.fromRGB(28, 28, 32))] = card2, [pk(Color3.fromRGB(6, 6, 8))] = card, [pk(Color3.fromRGB(8, 8, 10))] = card,
        [pk(oldC.BG)] = card, [pk(oldC.Panel)] = card, [pk(oldC.Item)] = card2, [pk(oldC.Item2)] = card2, [pk(oldC.Border)] = p.Border}
    local ovText, ovDim = Color3.fromRGB(232, 238, 248), Color3.fromRGB(150, 160, 180)
    local kText, kDim = pk(oldC.Text), pk(oldC.Dim)
    for _, k in ipairs(keys) do C[k] = p[k] end
    local ovSet = {}
    for _, o in ipairs(X.ovl) do ovSet[o] = true end
    local props = {"BackgroundColor3", "TextColor3", "ImageColor3", "ScrollBarImageColor3", "Color"}
    for _, o in ipairs(X.guiRoot:GetDescendants()) do
        local ov, skip, a = false, false, o
        while a and a ~= X.guiRoot do
            if ovSet[a] then ov = true end
            if a:GetAttribute("NoTheme") then skip = true break end
            a = a.Parent
        end
        if not skip then
            for _, pn in ipairs(props) do
                pcall(function()
                    local v = o[pn]
                    if typeof(v) ~= "Color3" then return end
                    local key = pk(v)
                    if ov then
                        if pn == "TextColor3" then
                            if key == kText then o[pn] = ovText elseif key == kDim then o[pn] = ovDim end
                        elseif ovMap[key] then o[pn] = ovMap[key] end
                    elseif map[key] then o[pn] = map[key] end
                end)
            end
        end
    end
    C.Card = card
    setAccent(p.Accent) -- aksen TIDAK berdiri sendiri: selalu mengikuti palet tema
    M.Theme = name
    G.CardColor = card
    if X.bannerPaint then pcall(X.bannerPaint) end
    if Win.current and Win.Select then pcall(Win.Select, Win.current) end
    return true
end

--// SETTINGS
local function charCfg(col)
    return {Enabled = true, Box3D = true, Box2D = false, Fill = false, Name = true, Health = true,
        HealthText = false, Distance = true, Tool = false, Tracer = false, Skeleton = false,
        HeadDot = false, Chams = false, HideDead = true, ShowArmed = true, ArmedAlert = true, Color = col,
        ArmedColor = Color3.fromRGB(255, 40, 40),
        Corner = true, Card = true, Look = false, Arrow = true, Pulse = true, ArmedChams = true, VisCheck = false,
        Speed = true, Outline = true, Connect = true, Style = "Modern", CardStyle = "Modern"}
end
local S = {
    Player = charCfg(Color3.fromRGB(255, 70, 70)),
    NPC = charCfg(Color3.fromRGB(255, 170, 40)),
    Car = {Enabled = true, Box3D = false, Box2D = false, Fill = false, Name = true, Distance = true,
        Tracer = false, Chams = false, Color = Color3.fromRGB(70, 170, 255),
        ShowPolice = true, PoliceColor = Color3.fromRGB(80, 255, 140),
        Corner = true, Card = true, Arrow = true, Pulse = true, ThreatChams = true, Speed = true, Flags = true, Grappler = true, Outline = true, Connect = true,
        Style = "Modern", CardStyle = "Modern"},
}
S.Player.Tool = true
S.Player.Skeleton = true
S.Player.Look = true
S.Player.VisCheck = true
S.NPC.Health = false
S.NPC.Tool = true
S.NPC.Box3D = false
local G = {CardAlpha = 0.92, CardColor = Color3.fromRGB(10, 17, 30), Enabled = true, TeamCheck = false, TeamColor = false, Rainbow = false, MaxDistance = 2000,
    TextSize = 13, Thickness = 1, TracerOrigin = "Bottom", ThreatHUD = true, ArrowRange = 300, Tf_SWAT_POLICE = true, Tf_SWAT_SHERIFF = true, Tf_K9_POLICE = true, Tf_K9_SHERIFF = true, Tf_K9_HWY = true, Tf_HWY = true, Tf_SHERIFF = true, Tf_POLICE = true, Tf_OTHER = true, TeamBadge = true, NpcKeywords = "townsperson,npc,civilian,pedestrian,citizen"}
local M = {Theme = "DRAXX", PerfHud = false, Banner = true, ProfilePick = "Auto", APFloat = true, TextOutline = false, Island = true, IslandAuto = false, IslandPop = true, Telemetry = true, CallAlert = true, FloatBtn = true, AutoScan = true, ScanEvery = 15, Crosshair = false, Watermark = true, FOV = false, FOVValue = 90, Fullbright = false, NoFog = false,
    TimeOn = false, TimeValue = 12, Radar = true, RadarSize = 130, RadarRange = 250,
    RadarPosX = 9, RadarPosY = 26, RadarAlpha = 0.5, RadarDot = 5, RadarRotate = true, RadarDrag = false,
    Speed = false, SpeedValue = 32, SpeedMode = "CFrame", Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    JumpOn = false, JumpValue = 80, GravityOn = false, GravityValue = 60, AntiAFK = true,
    UnlimitedZoom = false, JoinNotify = true, ClickTP = false, UIScale = 1,
    --// ESP Card density / display (dipakai semua jenis ESP)
    EspMode = "Balanced", EspDetail = true, EspSmart = true, EspCompact = false, EspOverlap = true,
    EspDensity = 65, EspMaxCards = 0, EspAdaptive = true, EspMaxDraw = 0, GlobalCardStyle = "Modern"}

--// ESP CARD COLLECTION -------------------------------------------------------
--// Desain kartu lama tetap ada (Biasa, Modern, Holo, Neon). Ditambah 10 desain
--// baru. Gaya ESP = preset kotak + desain kartu. Desain kartu juga bisa dipilih
--// sendiri lewat "Desain Kartu" di tab ESP atau Settings > ESP Appearance.
X.CARD_STYLES = {
    "Biasa", "Modern", "Holo", "Neon",
    "Minimal", "Glass", "Tactical", "Cyber", "Compact",
    "Medical", "Nameplate", "Premium", "Corner", "Outline",
}
X.CARD_STYLE_SET = {}
for _, n in ipairs(X.CARD_STYLES) do X.CARD_STYLE_SET[n] = true end

--// GAYA ESP: pilih satu, tiap ESP (Player, NPC, Car) punya pilihan sendiri
X.STYLES = {
    Box = {Neon = false, Box2D = true, Outline = true, Box3D = false, Corner = true, Card = false, Pulse = false, Arrow = false, Look = false, Fill = true, FillAlpha = 0.9, BoxCombo = true, CardStyle = "Modern"},
    Biasa = {Neon = false, Plain = true, Holo = false, Box3D = true, Box2D = false, Corner = false, Outline = false, Card = false, Pulse = false, Arrow = false, Look = false, Fill = false, BoxCombo = false, CardStyle = "Biasa"},
    Holo = {Neon = false, Plain = false, Holo = true, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Holo"},
    Neon = {Neon = true, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Neon"},
    Modern = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Modern"},
    -- 10 desain kartu baru
    Minimal = {Neon = false, Plain = false, Holo = false, Corner = false, Box2D = true, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = true, CardStyle = "Minimal"},
    Glass = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Glass"},
    Tactical = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Tactical"},
    Cyber = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Cyber"},
    Compact = {Neon = false, Plain = false, Holo = false, Corner = false, Box2D = true, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = true, CardStyle = "Compact"},
    Medical = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Medical"},
    Nameplate = {Neon = false, Plain = false, Holo = false, Corner = false, Box2D = false, Box3D = false, Outline = false, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Nameplate"},
    Premium = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false, CardStyle = "Premium"},
    Corner = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = false, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Corner"},
    Outline = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = false, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Outline"},
}
function X.applyStyle(cfg)
    if cfg.Style == "Box" or not X.STYLES[cfg.Style or ""] then cfg.Style = "Modern" end
    local st = X.STYLES[cfg.Style]
    if st then for k, v in pairs(st) do cfg[k] = v end end
    cfg.CardStyle = (st and st.CardStyle) or cfg.Style or "Modern"
    if not X.CARD_STYLE_SET[cfg.CardStyle] then cfg.CardStyle = "Modern" end
end
function X.applyCardStyle(cfg, name)
    if not X.CARD_STYLE_SET[name or ""] then name = "Modern" end
    cfg.CardStyle = name
    -- desain kartu tidak mematikan fitur lama: hanya menentukan tampilan kartu
    if name == "Biasa" then cfg.Plain = true cfg.Card = false
    else cfg.Plain = false cfg.Card = true end
end
for _, c in ipairs({S.Player, S.NPC, S.Car}) do c.Style = "Modern" X.applyStyle(c) end
S.Player.Look = true S.NPC.Look = false

local Conn = {}
local running = true
local function conn(sig, fn) local c = sig:Connect(fn) table.insert(Conn, c) return c end
local modConns, modToken = {}, 0
local function mconn(sig, fn) local c = sig:Connect(fn) table.insert(modConns, c) return c end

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
    if t == "Text" then
        X.texts = X.texts or setmetatable({}, {__mode = "k"})
        X.texts[o] = true
        pcall(function() o.Font = 2 o.Outline = M.TextOutline == true end) -- Plex + tanpa outline tebal (teks jadi tipis & bersih)
    end
    return o
end
local function tw(o, props, t, style, dir)
    local tween = TweenService:Create(o, TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end
local function corner(o, r) return make("UICorner", {CornerRadius = UDim.new(0, 5)}, o) end -- sudut sedikit membulat, seragam di semua kontrol
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end
local function parseKw(s) local t = {} for w in tostring(s):gmatch("[^,%s]+") do t[#t + 1] = w:lower() end return t end
local function kwMatch(name, list)
    name = name:lower()
    for _, k in ipairs(list) do if name:find(k, 1, true) then return true end end
    return false
end


X.loadUI(0.2, "Membangun jendela") task.wait()
--// ROOT GUI
local gui = make("ScreenGui", {Name = "DRAXX", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, nil)
local okp = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okp or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
X.guiRoot = gui
gui.Enabled = false -- disembunyikan sampai loading selesai
local ChamFolder = make("Folder", {Name = "Chams"}, gui)

--// NOTIFICATIONS (stack, fade)
local toastHost = make("Frame", {Size = UDim2.fromOffset(250, 300), AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 10), BackgroundTransparency = 1, ZIndex = 50}, gui)
make("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder}, toastHost)
local toastN = 0
local function notify(text)
    X.lastNote = tostring(text)
    toastN = toastN + 1
    local t = make("CanvasGroup", {Size = UDim2.fromOffset(240, 30), BackgroundColor3 = C.Panel, BorderSizePixel = 0,
        GroupTransparency = 1, LayoutOrder = toastN}, toastHost)
    corner(t, 7)
    make("UIStroke", {Color = C.Border, Thickness = 1}, t)
    local bar = make("Frame", {Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, t)
    reg(function(c) bar.BackgroundColor3 = c end)
    make("TextLabel", {Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd}, t)
    tw(t, {GroupTransparency = 0}, 0.2)
    task.delay(2.4, function()
        if t.Parent then tw(t, {GroupTransparency = 1}, 0.25) task.wait(0.28) t:Destroy() end
    end)
    local kids = {}
    for _, c in ipairs(toastHost:GetChildren()) do if c:IsA("CanvasGroup") then table.insert(kids, c) end end
    if #kids > 5 then kids[1]:Destroy() end
end
local function copy(t)
    if setclipboard then setclipboard(t) notify("Berhasil dicopy") else notify("Clipboard tidak support") end
end

--// DRAG DISPATCHER (satu handler global, anti numpuk)
local activeDrag
conn(UIS.InputChanged, function(i) if activeDrag and isMove(i) then activeDrag.move(i.Position) end end)
conn(UIS.InputEnded, function(i)
    if activeDrag and isPress(i) then
        local d = activeDrag
        activeDrag = nil
        if d.stop then d.stop() end
    end
end)
local function startDrag(move, stop) activeDrag = {move = move, stop = stop} end

--// ================= WINDOW (gaya Phantom: sidebar ikon, header, kartu 2 kolom, footer + Dynamic Island) =================
local Win = {tabs = {}, current = nil}
local main, mscale, content, subLabel
local W, H, userSized, compact, minimized = 600, 380, false, false, false
X.SW, X.HH, X.FH = 78, 54, 22 -- lebar sidebar, tinggi header, tinggi footer
-- ikon sidebar digambar dari bentuk sederhana (tanpa emoji / tanpa font simbol)
function X.tabIcon(box, name)
    local WH = Color3.new(1, 1, 1)
    local function sh(x, y, w, h, round, ring)
        local o = make("Frame", {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y), BackgroundColor3 = WH, BorderSizePixel = 0,
            BackgroundTransparency = ring and 1 or 0}, box)
        if round then make("UICorner", {CornerRadius = UDim.new(round, 0)}, o) end
        if ring then make("UIStroke", {Color = WH, Thickness = ring}, o) end
        return o
    end
    if name == "HOME" then sh(9, 4, 6, 6, 0.2) sh(17, 4, 6, 6, 0.2) sh(9, 12, 6, 6, 0.2) sh(17, 12, 6, 6, 0.2)
    elseif name == "Patrol" then sh(9, 3, 14, 14, 1, 2) sh(14.5, 8.5, 3, 3, 1)
    elseif name == "Lifeguard" then sh(9, 3, 14, 14, 1, 3)
    elseif name == "ESP" then sh(9, 5, 14, 11, 0.3, 2) sh(14.5, 8.5, 3, 4, 1)
    elseif name == "Hack" then sh(9, 4, 14, 2, 0.5) sh(9, 9, 9, 2, 0.5) sh(9, 14, 12, 2, 0.5)
    elseif name == "Akun" then sh(12.5, 3, 7, 7, 1) sh(9, 12, 14, 5, 0.5)
    elseif name == "Setelan" then sh(9, 6, 14, 2, 0.5) sh(9, 13, 14, 2, 0.5) sh(11, 4, 5, 6, 1) sh(17, 11, 5, 6, 1)
    else local d = sh(12, 6, 8, 8, 0) d.Rotation = 45 end
end
X.CODE = {home = "HM", player = "PL", npc = "NP", car = "CR", helper = "HP", teleport = "TP", loc = "LC", visual = "VS", fly = "FL",
    misc = "MS", game = "SV", profile = "PF", config = "ST"}
local function calcSize()
    local vp = Camera.ViewportSize
    return math.clamp(vp.X * 0.92, 420, 720), math.clamp(vp.Y * 0.82, 280, 430)
end
local function layout(animate)
    compact = W < 470
    local h = minimized and X.HH or H
    if animate then tw(main, {Size = UDim2.fromOffset(W, h)}, 0.18) else main.Size = UDim2.fromOffset(W, h) end
    if X.chip then X.chip.Visible = W >= 500 end
    if X.chip2 then X.chip2.Visible = W >= 560 end
    local bh = (M.Banner and not minimized and H >= 300) and 50 or 0
    if X.banner then X.banner.Visible = bh > 0 end
    if content then
        content.Position = UDim2.fromOffset(X.SW, X.HH + bh)
        content.Size = UDim2.new(1, -X.SW, 1, -(X.HH + bh + X.FH))
        content.Visible = not minimized
    end
    if Win.reflowAll then Win.reflowAll() end
end

do
    local SW, HH, FH = X.SW, X.HH, X.FH
    local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
    W, H = calcSize()
    main = make("Frame", {Name = "Main", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.BG, BorderSizePixel = 0, ClipsDescendants = true, Visible = false}, gui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, main)
    local mstroke = make("UIStroke", {Color = C.Border, Thickness = 1}, main)
    reg(function(c) mstroke.Color = C.Border:Lerp(c, 0.25) end)
    mscale = make("UIScale", {Scale = M.UIScale}, main)

    ---------------------------------------------------------------- sidebar (logo + tab ikon)
    local sidebar = make("Frame", {Size = UDim2.new(0, SW, 1, 0), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, main)
    make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Border, BorderSizePixel = 0}, sidebar)
    local logoT = make("TextLabel", {Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 8), BackgroundTransparency = 1, Text = "DRAXX", Font = Enum.Font.GothamBold,
        TextSize = 14, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Center}, sidebar)
    reg(function(c) logoT.TextColor3 = c end)
    make("Frame", {Size = UDim2.new(1, -20, 0, 1), Position = UDim2.fromOffset(10, HH - 8), BackgroundColor3 = C.Border, BorderSizePixel = 0}, sidebar)
    local tabList = make("ScrollingFrame", {Size = UDim2.new(1, -1, 1, -(HH + 30)), Position = UDim2.fromOffset(0, HH), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, sidebar)
    make("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center}, tabList)
    make("UIPadding", {PaddingTop = UDim.new(0, 4)}, tabList)
    local sver = make("TextLabel", {Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -26), BackgroundTransparency = 1, Text = "v9.5", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim}, sidebar)
    local sdot = make("Frame", {Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0.5, -3, 1, -11), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, sidebar)
    reg(function(c) sdot.BackgroundColor3 = c end)

    ---------------------------------------------------------------- header
    local header = make("Frame", {Size = UDim2.new(1, -SW, 0, HH), Position = UDim2.fromOffset(SW, 0), BackgroundColor3 = C.BG, BorderSizePixel = 0, Active = true}, main)
    make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Border, BorderSizePixel = 0}, header)
    make("TextLabel", {Size = UDim2.new(1, -250, 0, 20), Position = UDim2.fromOffset(14, 8), BackgroundTransparency = 1, Text = "DRAXX",
        Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.Text, TextXAlignment = LEFT}, header)
    subLabel = make("TextLabel", {Size = UDim2.new(1, -250, 0, 12), Position = UDim2.fromOffset(14, 31), BackgroundTransparency = 1, Text = "DETECTING...",
        Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, header)
    do -- chip user (kanan atas)
        local nm = LP.DisplayName
        local cw = math.clamp(#nm * 6 + 36, 80, 160)
        local chip = make("Frame", {Size = UDim2.fromOffset(cw, 20), Position = UDim2.new(1, -(cw + 98), 0, 17), BackgroundColor3 = C.Item, BorderSizePixel = 0}, header)
        make("UIStroke", {Color = C.Border, Thickness = 1}, chip)
        local cd = make("ImageLabel", {Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 2), BackgroundColor3 = C.Item2, BorderSizePixel = 0, Image = headshot(LP.UserId)}, chip)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, cd)
        make("TextLabel", {Size = UDim2.new(1, -26, 1, 0), Position = UDim2.fromOffset(24, 0), BackgroundTransparency = 1, Text = nm,
            Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, chip)
        X.chip = chip
        local pc = make("Frame", {Size = UDim2.fromOffset(74, 20), Position = UDim2.new(1, -(cw + 98) - 80, 0, 17), BackgroundColor3 = C.Item, BorderSizePixel = 0}, header)
        make("UIStroke", {Color = C.Border, Thickness = 1}, pc)
        corner(pc, 5)
        local pl = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Accent}, pc)
        X.chip2 = pc
        task.spawn(function()
            while running do
                if pc.Visible and main.Visible then pcall(function() pl.Text = "PING " .. tostring(X.getPing and X.getPing() or "-"):gsub(" ms", "") end) end
                task.wait(2)
            end
        end)
        corner(chip, 5)
    end
    local function titleBtn(txt, xoff, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, xoff, 0, 12), BackgroundColor3 = C.Item2,
            BackgroundTransparency = 1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Dim, AutoButtonColor = false}, header)
        corner(b, 2)
        b.MouseEnter:Connect(function() b.TextColor3 = C.Text tw(b, {BackgroundTransparency = 0}, 0.1) end)
        b.MouseLeave:Connect(function() b.TextColor3 = C.Dim tw(b, {BackgroundTransparency = 1}, 0.1) end)
        b.MouseButton1Click:Connect(cb)
    end

    local function setOpen(v) main.Visible = v and true or false end
    local function isOpen() return main.Visible end
    X.setOpen, X.isOpen = setOpen, isOpen
    function X.toggleMenu() setOpen(not isOpen()) end
    titleBtn("x", -34, function() setOpen(false) end)
    titleBtn("□", -64, function()
        X.maxed = not X.maxed
        local vp = Camera.ViewportSize
        if X.maxed then W, H = math.clamp(vp.X * 0.97, 420, 900), math.clamp(vp.Y * 0.94, 280, 640) else W, H = calcSize() end
        userSized = true layout(true)
    end)
    titleBtn("?", -94, function() notify("Smart Floating: tap untuk buka panel pintasan, geser untuk pindah. Dashboard dibuka/ditutup dari pintasan Open Dashboard") end)

    ---------------------------------------------------------------- banner game (persisten di semua tab)
    do
        local bn = make("Frame", {Size = UDim2.new(1, -SW, 0, 50), Position = UDim2.fromOffset(SW, HH), BackgroundColor3 = C.Panel, BorderSizePixel = 0, ClipsDescendants = true}, main)
        local gimg = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=256&h=256"
        local bbg = make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = gimg, ImageTransparency = 0.6, ScaleType = Enum.ScaleType.Crop, ZIndex = 1}, bn)
        make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 2}, bn)
        task.delay(8, function() if bbg.Parent and not bbg.IsLoaded then bbg.Image = "" end end)
        make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Border, BorderSizePixel = 0, ZIndex = 3}, bn)
        local bic = make("ImageLabel", {Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(8, 6), BackgroundColor3 = C.Item2, BorderSizePixel = 0, Image = gimg, ScaleType = Enum.ScaleType.Crop, ZIndex = 3}, bn)
        corner(bic, 6)
        local bst = make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 0.5}, bic)
        reg(function(c) bst.Color = c end)
        local bt = make("TextLabel", {Size = UDim2.new(1, -190, 0, 20), Position = UDim2.fromOffset(54, 6), BackgroundTransparency = 1, Text = "DRAXX", Font = Enum.Font.GothamBold,
            TextSize = 15, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, bn)
        local bs = make("TextLabel", {Size = UDim2.new(1, -190, 0, 14), Position = UDim2.fromOffset(54, 28), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code,
            TextSize = 10, TextColor3 = C.Accent, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, bn)
        reg(function(c) bs.TextColor3 = c end)
        local sb = make("TextButton", {Size = UDim2.fromOffset(112, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = C.Accent,
            Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 4}, bn)
        corner(sb, 6)
        local sbt = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.BG, ZIndex = 5}, sb)
        reg(function(c) sb.BackgroundColor3 = M.Island and c or C.Item2 end)
        local function paintB()
            sb.BackgroundColor3 = M.Island and C.Accent or C.Item2
            sbt.Text = M.Island and "SMART: ON" or "SMART: OFF"
            sbt.TextColor3 = M.Island and C.BG or C.Dim
        end
        paintB()
        sb.MouseButton1Click:Connect(function() M.Island = not M.Island if X.islandSet then X.islandSet(M.Island) end paintB() end)
        X.banner, X.bannerPaint = bn, paintB
        task.spawn(function()
            while running do
                if bn.Visible and main.Visible then pcall(function()
                    local g = X.GI
                    bt.Text = tostring(g and g.Name or "DRAXX")
                    bs.Text = "ID " .. tostring(game.PlaceId) .. "  |  " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. " pemain  |  " .. (X.getPing and X.getPing() or "-")
                    sb.Visible = W >= 520
                    paintB()
                end) end
                task.wait(2)
            end
        end)
    end

    ---------------------------------------------------------------- content + footer
    content = make("Frame", {Size = UDim2.new(1, -SW, 1, -(HH + FH)), Position = UDim2.fromOffset(SW, HH), BackgroundTransparency = 1, ClipsDescendants = true}, main)
    local footer = make("Frame", {Size = UDim2.new(1, -SW, 0, FH), Position = UDim2.new(0, SW, 1, -FH), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, main)
    make("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Border, BorderSizePixel = 0}, footer)
    local fdot = make("Frame", {Size = UDim2.fromOffset(5, 5), Position = UDim2.fromOffset(10, 9), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, footer)
    local frun = make("TextLabel", {Size = UDim2.fromOffset(60, FH), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Text = "RUNNING",
        Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Accent, TextXAlignment = LEFT}, footer)
    reg(function(c) fdot.BackgroundColor3 = c frun.TextColor3 = c end)
    local footL = make("TextLabel", {Size = UDim2.new(0.5, -80, 1, 0), Position = UDim2.fromOffset(82, 0), BackgroundTransparency = 1, Text = "",
        Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, footer)
    local footR = make("TextLabel", {Size = UDim2.new(0.5, -26, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 1, Text = "",
        Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = RIGHT, TextTruncate = Enum.TextTruncate.AtEnd}, footer)

    ---------------------------------------------------------------- resize + drag
    local grip = make("TextButton", {Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2),
        BackgroundTransparency = 1, Text = "◢", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Dim, ZIndex = 10}, main)
    grip.InputBegan:Connect(function(i)
        if isPress(i) then
            local sx, sy, sw0, sh0 = i.Position.X, i.Position.Y, W, H
            userSized = true
            startDrag(function(p)
                local s = mscale.Scale
                W = math.clamp(sw0 + (p.X - sx) / s, 380, 760)
                H = math.clamp(sh0 + (p.Y - sy) / s, 260, 520)
                layout(false)
            end)
        end
    end)
    grip.MouseEnter:Connect(function() grip.TextColor3 = C.Accent end)
    grip.MouseLeave:Connect(function() grip.TextColor3 = C.Dim end)
    header.InputBegan:Connect(function(i)
        if isPress(i) then
            local start, sp = i.Position, main.Position
            startDrag(function(p)
                local d = p - start
                local vp = Camera.ViewportSize
                main.Position = UDim2.new(sp.X.Scale, math.clamp(sp.X.Offset + d.X, -vp.X / 2 + 70, vp.X / 2 - 70),
                    sp.Y.Scale, math.clamp(sp.Y.Offset + d.Y, -vp.Y / 2 + 20, vp.Y / 2 - 40))
            end)
        end
    end)

    ---------------------------------------------------------------- DYNAMIC ISLAND (bisa digeser, tap = buka/tutup info)
    local IW, IH, EW, EH = 176, 30, 322, 196
    local CW, CH = 276, 40
    local posC, posE = UDim2.fromOffset(CW / 2 + 12, 150), nil
    local ipage = 1
    local isl = make("Frame", {Name = "Island", Size = UDim2.fromOffset(CW, CH), AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromOffset(CW / 2 + 12, 150), BackgroundColor3 = Color3.fromRGB(6, 6, 8), BackgroundTransparency = 0.04, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 40}, gui)
    table.insert(X.ovl, isl)
    local icorner = make("UICorner", {CornerRadius = UDim.new(0, 10)}, isl)
    local ist = make("UIStroke", {Color = C.Border, Thickness = 1, Transparency = 0.1}, isl)
    reg(function(c) ist.Color = C.Border:Lerp(c, 0.35) end)
    local ihit = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 1}, isl)
    local cL = make("Frame", {Size = UDim2.new(1, 0, 0, IH), BackgroundTransparency = 1, ZIndex = 2, Visible = false}, isl)
    -- chip ringkas (keadaan tertutup): kotak kecil dengan angka besar + caption, bar warna di kiri
    local chipF = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2}, isl)
    local chipBar = make("Frame", {Size = UDim2.new(0, 3, 1, -14), Position = UDim2.fromOffset(6, 7), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 3}, chipF)
    make("UICorner", {CornerRadius = UDim.new(0, 2)}, chipBar)
    reg(function(c) chipBar.BackgroundColor3 = c end)
    local chipDot = make("Frame", {Size = UDim2.fromOffset(6, 6), Position = UDim2.new(1, -12, 0, 6), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 3}, chipF)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, chipDot)
    local chipR1 = make("TextLabel", {Size = UDim2.new(1, -30, 0, 14), Position = UDim2.fromOffset(14, 4), BackgroundTransparency = 1, Text = "DRAXX", Font = Enum.Font.GothamMedium,
        TextSize = 10, TextColor3 = Color3.fromRGB(235, 240, 250), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, chipF)
    local chipR2 = make("TextLabel", {Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(14, 21), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, RichText = true,
        TextSize = 9, TextColor3 = Color3.fromRGB(150, 160, 180), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, chipF)
    local idot = make("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(13, 11), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, cL)
    make("UICorner", {CornerRadius = UDim.new(0, 4)}, idot)
    local nameL = make("TextLabel", {Size = UDim2.new(1, -92, 1, 0), Position = UDim2.fromOffset(28, 0), BackgroundTransparency = 1, Text = "DRAXX",
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, cL)
    local rightL = make("TextLabel", {Size = UDim2.fromOffset(62, IH), Position = UDim2.new(1, -70, 0, 0), BackgroundTransparency = 1, Text = "",
        Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = RIGHT}, cL)
    local eL = make("Frame", {Size = UDim2.new(1, 0, 1, -IH), Position = UDim2.fromOffset(0, IH + 2), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, isl)
    local expanded, idleAt = false, tick()
    local function tabBtnStyle(b) b.BackgroundColor3 = Color3.fromRGB(30, 30, 33) end
    local pg1 = make("Frame", {Size = UDim2.new(1, 0, 1, -22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg2 = make("Frame", {Size = UDim2.new(1, 0, 1, -22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg3 = make("Frame", {Size = UDim2.new(1, 0, 1, -22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg4 = make("Frame", {Size = UDim2.new(1, 0, 1, -22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg5 = make("Frame", {Size = UDim2.new(1, 0, 1, -22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg6 = make("Frame", {Size = UDim2.new(1, 0, 1, -22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg7 = make("Frame", {Size = UDim2.new(1, 0, 1, -22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, ZIndex = 2}, eL)
    local pgs = {pg7, pg1, pg2, pg3, pg4, pg5, pg6}
    local ptab = {}
    local function smallBtn(parent, text, x, y, w, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(w, 20), Position = UDim2.fromOffset(x, y), BackgroundColor3 = Color3.fromRGB(30, 30, 33), Text = text,
            Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5}, parent)
        local bs = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
        b.MouseButton1Click:Connect(function() idleAt = tick() cb() if X.uiTick then X.uiTick() end end)
        return b, bs
    end
    local function islLbl(parent, x, y, w, size, col)
        return make("TextLabel", {Size = UDim2.fromOffset(w, 14), Position = UDim2.fromOffset(x, y), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.Code,
            TextSize = size or 9, TextColor3 = col or C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, parent)
    end
    local function setPage(n)
        ipage = n
        for k, pgf in ipairs(pgs) do pgf.Visible = k == n end
        for k, t in ipairs(ptab) do t.b.TextColor3 = k == n and C.Accent or C.Dim t.st.Color = k == n and C.Accent or C.Border end
        if X.uiTick then X.uiTick() end
    end
    for k, nm in ipairs({"PINTAS", "INFO", "CALL", "UNIT", "ALAT", "ESP", "AKSI"}) do
        local b, bs = smallBtn(eL, nm, 8 + (k - 1) * 44, 0, 42, function() setPage(k) end)
        b.Size = UDim2.fromOffset(42, 18)
        ptab[k] = {b = b, st = bs}
    end
    setPage(1)
    -- halaman CALL: 4 call terdekat + tombol TP tiap baris
    local crow = {}
    for k = 1, 4 do
        local y = (k - 1) * 26
        local lb = islLbl(pg2, 14, y + 4, 230, 9)
        local tb = smallBtn(pg2, "TP", 262, y + 1, 44, function()
            local e = crow[k].e
            if e then task.spawn(function()
                local p, ex = X.incPos(e)
                if p and X.tpTo(p, ex) then notify("TP: " .. X.cut(e.label, 26)) else notify("Posisi belum ke-load") end
            end) end
        end)
        crow[k] = {lb = lb, tb = tb}
    end
    local cInfo = islLbl(pg2, 14, 108, 290, 8, C.Dim)
    -- halaman UNIT: hitungan team + status duty + unit/backup terdekat
    local u1, u2, u3, u4 = islLbl(pg3, 14, 2, 290, 10), islLbl(pg3, 14, 18, 290, 10), islLbl(pg3, 14, 38, 290, 9, C.Dim), islLbl(pg3, 14, 54, 290, 9)
    local bkL = islLbl(pg3, 14, 70, 290, 9, Color3.fromRGB(255, 110, 90))
    smallBtn(pg3, "TP BACKUP", 14, 92, 92, function()
        local best, bd
        local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        for _, e in ipairs(X.Inc.list) do
            if e.tag == "BACKUP" then
                local p = X.incPosFast(e)
                if p and rr then local d = (p - rr.Position).Magnitude if not bd or d < bd then best, bd = p, d end end
            end
        end
        if best then X.tpTo(best, true) notify("TP ke backup") else notify("Tidak ada yang minta backup") end
    end)
    smallBtn(pg3, "TP UNIT", 112, 92, 92, function()
        local tgt = X.nearUnit and X.nearUnit()
        local h = tgt and tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
        if h then X.tpTo(h.Position, true) notify("TP ke " .. tgt.DisplayName) else notify("Tidak ada unit di sekitar") end
    end)
    -- halaman ESP: saklar cepat semua ESP / visual
    local etog = {}
    local function eTog(text, x, y, targets, cb)
        local b, bs = smallBtn(pg5, text, x, y, 72, function()
            local on = not targets[1][1][targets[1][2]]
            for _, t in ipairs(targets) do t[1][t[2]] = on end
            if cb then cb(on) end
        end)
        b.Size = UDim2.fromOffset(72, 22)
        etog[#etog + 1] = {b = b, st = bs, t = targets[1]}
    end
    local function X4(i) return 14 + (i - 1) * 76 end
    eTog("PLAYER", X4(1), 2, {{S.Player, "Enabled"}}) eTog("NPC", X4(2), 2, {{S.NPC, "Enabled"}})
    eTog("MOBIL", X4(3), 2, {{S.Car, "Enabled"}}) eTog("TEAM WARNA", X4(4), 2, {{G, "TeamColor"}})
    eTog("TRACER", X4(1), 28, {{S.Player, "Tracer"}, {S.NPC, "Tracer"}, {S.Car, "Tracer"}}) eTog("SKELETON", X4(2), 28, {{S.Player, "Skeleton"}})
    eTog("HEALTH", X4(3), 28, {{S.Player, "Health"}, {S.NPC, "Health"}}) eTog("CHAMS", X4(4), 28, {{S.Player, "Chams"}, {S.NPC, "Chams"}, {S.Car, "Chams"}})
    local styleBtn = smallBtn(pg5, "STYLE", 14, 54, 72, function()
        local order = X.CARD_STYLES
        local cur = S.Player.CardStyle or S.Player.Style or "Modern"
        local nxt = order[(table.find(order, cur) or 0) % #order + 1]
        for _, c in ipairs({S.Player, S.NPC, S.Car}) do c.Style = nxt X.applyStyle(c) end
        notify("Desain kartu ESP: " .. nxt)
    end)
    styleBtn.Size = UDim2.fromOffset(72, 22)
    eTog("FULLBRIGHT", X4(2), 54, {{M, "Fullbright"}}, function(on) if not on then X.restoreLighting() end end)
    eTog("NO FOG", X4(3), 54, {{M, "NoFog"}}, function(on) if not on then X.restoreLighting() end end)
    -- halaman AKSI: god mode, tembus dinding, auto taser, ambil objek, spectator bebas
    local abtn = {}
    local function aBtn(text, x, y, getOn, cb)
        local b, bs = smallBtn(pg6, text, x, y, 72, cb)
        b.Size = UDim2.fromOffset(72, 22)
        abtn[#abtn + 1] = {b = b, st = bs, get = getOn}
    end
    local AKo = function(k) return function() return X.AK and X.AK[k] end end
    aBtn("GOD MODE", X4(1), 2, AKo("God"), function() X.AK.God = not X.AK.God notify(X.AK.God and "God Mode ON" or "God Mode OFF") end)
    aBtn("TEMBUS", X4(2), 2, AKo("Wall"), function() X.AK.Wall = not X.AK.Wall notify(X.AK.Wall and "Tembus dinding ON" or "Tembus dinding OFF") end)
    aBtn("AUTO TASER", X4(3), 2, AKo("Taser"), function() X.AK.Taser = not X.AK.Taser notify(X.AK.Taser and "Auto taser ON" or "Auto taser OFF") end)
    aBtn("AMBIL OBJ", X4(4), 2, function() return X.grab ~= nil end, function() X.grabToggle() end)
    aBtn("SPEC CALL", X4(1), 28, function() return X.SP and X.SP.on and X.SP.label ~= nil end, function() if X.SP.on then X.specStop() else X.specNearestInc() end end)
    aBtn("SPEC UNIT", X4(2), 28, nil, function() X.specNearestUnit() end)
    aBtn("OBJ BALIK", X4(3), 28, nil, function() X.grabRestore() end)
    aBtn("STOP SPEC", X4(4), 28, nil, function() X.specStop() end)
    local aInfo = islLbl(pg6, 14, 58, 290, 9, C.Dim)
    local aInfo2 = islLbl(pg6, 14, 74, 290, 9, C.Dim)
    -- halaman ALAT: speedometer, kompas, koordinat + toggle cepat
    local a1, a2 = islLbl(pg4, 14, 2, 140, 13, Color3.new(1, 1, 1)), islLbl(pg4, 160, 2, 150, 13, Color3.new(1, 1, 1))
    local a3 = islLbl(pg4, 14, 22, 290, 9, C.Dim)
    local tbtn = {}
    for k, df in ipairs({{"FLY", "Fly"}, {"NOCLIP", "Noclip"}, {"SPEED", "Speed"}, {"ANTI AFK", "AntiAFK"}}) do
        local b, bs = smallBtn(pg4, df[1], 14 + (k - 1) * 76, 46, 72, function() M[df[2]] = not M[df[2]] end)
        b.Size = UDim2.fromOffset(72, 22)
        tbtn[k] = {b = b, st = bs, key = df[2]}
    end
    smallBtn(pg4, "COPY POSISI", 14, 76, 92, function()
        local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if rr and setclipboard then setclipboard(string.format("%d, %d, %d", rr.Position.X, rr.Position.Y, rr.Position.Z)) notify("Posisi disalin") end
    end)
    smallBtn(pg4, "TP WP", 210, 76, 92, function()
        local wp = X.waypoints and X.waypoints[#X.waypoints]
        if wp then X.tpTo(wp.pos, true) notify("TP ke " .. wp.name) else notify("Belum ada waypoint") end
    end)
    smallBtn(pg4, "WAYPOINT", 112, 76, 92, function()
        local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if rr and X.waypoints then table.insert(X.waypoints, {name = "WP" .. (#X.waypoints + 1), pos = rr.Position}) notify("Waypoint ditambah") end
    end)
    make("TextLabel", {Size = UDim2.fromOffset(30, 14), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, Text = "MAP", Font = Enum.Font.Code,
        TextSize = 8, TextColor3 = C.Dim, TextXAlignment = LEFT}, pg1)
    local mapV = make("TextLabel", {Size = UDim2.new(1, -62, 0, 14), Position = UDim2.fromOffset(44, 0), BackgroundTransparency = 1, Text = "-",
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, pg1)
    local cellV = {}
    for i, cap in ipairs({"FPS", "PING", "PLAYER", "SESI"}) do
        local x0 = 14 + (i - 1) * 69
        make("TextLabel", {Size = UDim2.fromOffset(66, 10), Position = UDim2.fromOffset(x0, 20), BackgroundTransparency = 1, Text = cap, Font = Enum.Font.Code,
            TextSize = 8, TextColor3 = C.Dim, TextXAlignment = LEFT}, pg1)
        cellV[i] = make("TextLabel", {Size = UDim2.fromOffset(66, 16), Position = UDim2.fromOffset(x0, 29), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.Code,
            TextSize = 13, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = LEFT}, pg1)
    end
    local thrL = make("TextLabel", {Size = UDim2.new(1, -28, 0, 12), Position = UDim2.fromOffset(14, 53), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.Code,
        TextSize = 9, TextColor3 = C.Dim, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, pg1)
    local callL = make("TextLabel", {Size = UDim2.new(1, -28, 0, 12), Position = UDim2.fromOffset(14, 67), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.Code,
        TextSize = 9, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, pg1)
    local ibtn = {}
    local defs = {
        {"MENU", function() X.toggleMenu() end, function() return X.isOpen() end},
        {"ESP", function() G.Enabled = not G.Enabled end, function() return G.Enabled end},
        {"RADAR", function() M.Radar = not M.Radar end, function() return M.Radar end},
        {"TP CALL", function() task.spawn(X.tpNearestIncident) end, nil},
    }
    for i, df in ipairs(defs) do
        local b = make("TextButton", {Size = UDim2.fromOffset(65, 22), Position = UDim2.fromOffset(14 + (i - 1) * 70, 86), BackgroundColor3 = Color3.fromRGB(30, 30, 33),
            Text = df[1], Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5}, pg1)
        corner(b, 2)
        local bs = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
        b.MouseButton1Click:Connect(function() idleAt = tick() df[2]() if X.uiTick then X.uiTick() end end)
        ibtn[i] = {b = b, st = bs, get = df[3]}
    end
    -- halaman PINTAS: 8 pintasan, semuanya terhubung ke fungsi aslinya
    local function ensureOpen() if not X.isOpen() then X.toggleMenu() end end
    local function pBtn(text, col, row, getOn, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(148, 28), Position = UDim2.fromOffset(9 + col * 156, 2 + row * 33), BackgroundColor3 = Color3.fromRGB(30, 30, 33), Text = text,
            Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5}, pg7)
        corner(b, 6)
        local bs = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
        b.MouseButton1Click:Connect(function() idleAt = tick() pcall(cb) if X.uiTick then X.uiTick() end end)
        X.pintas = X.pintas or {}
        table.insert(X.pintas, {b = b, st = bs, get = getOn})
        return b
    end
    pBtn("Open Dashboard", 0, 0, function() return X.isOpen() end, function() X.toggleMenu() end)
    pBtn("Player Information", 1, 0, nil, function() ensureOpen() Win.Select(Win.tabs["Akun"] and "Akun" or "HOME") end)
    pBtn("ESP Control", 0, 1, function() return G.Enabled end, function() setPage(6) end)
    pBtn("Vehicle Control (Autopilot)", 1, 1, function() return X.AP and X.AP.On end, function()
        local AP = X.AP
        AP.On = not AP.On
        if AP.On then X.apInit() else X.apStop() AP.status = "OFF" end
        AP.idx, AP.pathT = nil, nil
        notify(AP.On and "Autopilot ON" or "Autopilot OFF")
    end)
    pBtn("Quick Settings", 0, 2, nil, function() ensureOpen() Win.Select("Setelan") end)
    pBtn("Performance Monitor", 1, 2, function() return M.PerfHud end, function() M.PerfHud = not M.PerfHud X.perfSet(M.PerfHud) end)
    pBtn("Auto Save (simpan sekarang)", 0, 3, function() return (X.saveFail or 0) == 0 and X.lastSaved ~= nil end, function()
        if X.saveCfg then X.saveCfg(true) end
        if (X.saveFail or 0) > 0 then notify("Setelan gagal disimpan") else notify("Setelan disimpan " .. os.date("%H:%M:%S")) end
    end)
    pBtn("Reset UI Position", 1, 3, nil, function()
        X.islandReset() userSized = false W, H = calcSize() main.Position = UDim2.fromScale(0.5, 0.5) layout(true) X.perfReset()
        notify("Posisi dashboard, Smart Floating, dan monitor direset")
    end)
    setPage(1)
    local function setExpanded(v)
        if v == expanded then return end
        expanded, idleAt = v, tick()
        local w, h = v and EW or CW, v and EH or CH
        chipF.Visible = not v cL.Visible = v
        local vp = Camera.ViewportSize
        if v then posC = isl.Position else posE = isl.Position end
        local from = v and (posE or isl.Position) or (posC or isl.Position)
        local nx = math.clamp(from.X.Offset, w / 2 + 6, vp.X - w / 2 - 6)
        local ny = math.clamp(from.Y.Offset, 4, math.max(4, vp.Y - h - 4))
        tw(isl, {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(nx, ny)}, 0.34, Enum.EasingStyle.Back)
        tw(icorner, {CornerRadius = UDim.new(0, v and 8 or 10)}, 0.25)
        if v then
            task.delay(0.1, function() if expanded then eL.Visible = true end end)
            if X.uiTick then X.uiTick() end
        else
            eL.Visible = false
        end
    end
    ihit.InputBegan:Connect(function(i)
        if not isPress(i) then return end
        idleAt = tick()
        local start = i.Position
        local sx, sy = isl.Position.X.Offset, isl.Position.Y.Offset
        local moved = false
        startDrag(function(p)
            local d = p - start
            if d.Magnitude > 7 then moved = true end
            if moved then
                local vp = Camera.ViewportSize
                local w, h = expanded and EW or CW, expanded and EH or CH
                isl.Position = UDim2.fromOffset(math.clamp(sx + d.X, w / 2 + 4, vp.X - w / 2 - 4), math.clamp(sy + d.Y, 4, math.max(4, vp.Y - h - 4)))
            end
        end, function()
            if not moved then setExpanded(not expanded) end
            if expanded then posE = isl.Position else posC = isl.Position end
            idleAt = tick()
        end)
    end)
    task.spawn(function()
        while running do
            task.wait(0.6)
            if isl.Visible and chipF.Visible then pcall(function()
                local function seg(k, v, col) return "<font color=\"" .. (col or "#8fa0bd") .. "\">" .. k .. "</font> " .. v end
                local nm = LP.DisplayName
                local gnm = tostring(X.GI and X.GI.Name or "DRAXX")
                chipR1.Text = X.cut(nm, 14) .. "  |  " .. X.cut(gnm, 24)
                local fpsv = math.floor((X.fps or 0) + 0.5)
                local ping = tostring(X.getPing and X.getPing() or "-"):gsub(" ms", "")
                local alert = (X.threatN or 0) > 0
                local status = (X.saveFail or 0) >= 3 and "SAVE!" or (alert and ("ALERT " .. X.threatN) or ((X.AP and X.AP.On) and "AP" or "OK"))
                local scol = (alert or (X.saveFail or 0) >= 3) and "#ff6b6b" or "#6bffb0"
                chipR2.Text = seg("FPS", fpsv) .. "  " .. seg("PING", ping) .. "  " .. seg("PL", #Players:GetPlayers()) .. "  " .. seg("ESP", G.Enabled and "ON" or "OFF") ..
                    "  " .. X.cut(M.Theme or "DRAXX", 9) .. "  <font color=\"" .. scol .. "\">" .. status .. "</font>"
                chipDot.BackgroundColor3 = (alert or (X.saveFail or 0) >= 3) and Color3.fromRGB(255, 80, 80) or C.Accent
            end) end
            if isl.Visible and expanded and ipage == 1 and X.pintas then pcall(function()
                for _, p in ipairs(X.pintas) do
                    local on = p.get and p.get() or false
                    p.st.Color = on and C.Accent or C.Border
                    p.b.TextColor3 = on and C.Accent or C.Text
                end
            end) end
        end
    end)
    do -- monitor performa kecil (bisa digeser, posisi tersimpan), hanya update 2x/dtk saat tampil
        local vp0 = Camera.ViewportSize
        local pf = make("Frame", {Name = "PerfHud", Size = UDim2.fromOffset(140, 42), Position = UDim2.fromOffset(vp0.X - 150, 8), BackgroundColor3 = Color3.fromRGB(6, 6, 8),
            BackgroundTransparency = 0.08, BorderSizePixel = 0, Active = true, Visible = M.PerfHud == true, ZIndex = 45}, gui)
        corner(pf, 6)
        local pst = make("UIStroke", {Color = C.Border, Thickness = 1}, pf)
        reg(function(c) pst.Color = C.Border:Lerp(c, 0.35) end)
        table.insert(X.ovl, pf)
        local function pl(y) return make("TextLabel", {Size = UDim2.new(1, -12, 0, 14), Position = UDim2.fromOffset(8, y), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, RichText = true,
            TextSize = 10, TextColor3 = Color3.fromRGB(232, 238, 248), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46}, pf) end
        local p1, p2 = pl(5), pl(22)
        X.perfFrame = pf
        function X.perfSet(on) pf.Visible = on and true or false end
        function X.perfReset() local v = Camera.ViewportSize pf.Position = UDim2.fromOffset(v.X - 150, 8) X.perfMoved = false end
        pf.InputBegan:Connect(function(i)
            if not isPress(i) then return end
            local start, sp = i.Position, pf.Position
            startDrag(function(p)
                local d, v = p - start, Camera.ViewportSize
                pf.Position = UDim2.fromOffset(math.clamp(sp.X.Offset + d.X, 0, v.X - 140), math.clamp(sp.Y.Offset + d.Y, 0, v.Y - 42))
                X.perfMoved = true
            end)
        end)
        task.spawn(function()
            while running do
                task.wait(0.5)
                if pf.Visible then pcall(function()
                    local f = math.floor((X.fps or 0) + 0.5)
                    local fc = f >= 50 and "#6bffb0" or (f >= 30 and "#ffd36b" or "#ff6b6b")
                    p1.Text = "<font color=\"" .. fc .. "\">FPS " .. f .. "</font>   PING " .. tostring(X.getPing and X.getPing() or "-"):gsub(" ms", "")
                    local mem = 0
                    local okm, mv = pcall(function() return game:GetService("Stats"):GetTotalMemoryUsageMb() end)
                    mem = okm and mv or collectgarbage("count") / 1024
                    local n = 0
                    for _ in pairs(X.Ents or {}) do n = n + 1 end
                    p2.Text = "MEM " .. math.floor(mem) .. "MB   OBJ " .. n
                end) end
            end
        end)
    end
    function X.islandSet(on) isl.Visible = on and true or false end
    function X.islandReset()
        local vp = Camera.ViewportSize
        posC, posE = UDim2.fromOffset(CW / 2 + 12, 150), nil
        local w, h = expanded and EW or CW, expanded and EH or CH
        isl.Position = UDim2.fromOffset(math.clamp(CW / 2 + 12, w / 2 + 4, vp.X - w / 2 - 4), 150)
        X.islPosC, X.islPosE = nil, nil
    end
    function X.uiTick()
        if main.Visible and Win.current and Win.tabs[Win.current] and Win.tabs[Win.current].sync then Win.tabs[Win.current].sync() end
        local fpsv = math.floor((X.fps or 0) + 0.5)
        local ping = X.getPing and X.getPing() or "-"
        footL.Text = "Build: 9.0    Profil: " .. (X.profileName or "-")
        footR.Text = "Ping: " .. ping .. "    FPS: " .. fpsv .. "    RShift = sembunyi"
        local n = X.threatN or 0
        local gi = X.GI
        do
            local tg = {}
            local A = X.AK
            if A then
                if A.God then tg[#tg + 1] = "GOD" end
                if A.Wall then tg[#tg + 1] = "WALL" end
                if A.Taser then tg[#tg + 1] = "TASER" end
            end
            if X.grab then tg[#tg + 1] = "GRAB" end
            if X.SP and X.SP.on then tg[#tg + 1] = "SPEC" end
            nameL.Text = #tg > 0 and table.concat(tg, " ") or X.cut((gi and gi.Name) or "DRAXX", 20)
        end
        do -- island muncul sendiri kalau ada call baru
            local niNow = X.Inc and #X.Inc.list or 0
            local prev = X.islNi
            X.islNi = niNow
            if prev and niNow > prev and M.IslandPop ~= false and M.Island ~= false and os.clock() - (X.t0 or 0) > 20 then
                X.islPop = tick()
                setPage(3) setExpanded(true) idleAt = tick()
            end
            if X.islPop and expanded and tick() - X.islPop > 9 and idleAt <= X.islPop + 0.5 then X.islPop = nil setExpanded(false) return end
        end
        if X.floatDot then X.floatDot.BackgroundColor3 = n > 0 and Color3.fromRGB(255, 70, 70) or C.Accent end
        if n > 0 then
            rightL.Text = n .. " ALERT" rightL.TextColor3 = Color3.fromRGB(255, 120, 120) idot.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
        else
            local ni = X.Inc and #X.Inc.list or 0
            rightL.Text = ni > 0 and (ni .. " CALL") or (fpsv .. " FPS") rightL.TextColor3 = ni > 0 and C.Accent:Lerp(Color3.new(1, 1, 1), 0.3) or C.Dim idot.BackgroundColor3 = C.Accent
        end
        if expanded then
            if M.IslandAuto and tick() - idleAt > 7 then setExpanded(false) return end
            X.islandPage(ipage, fpsv, ping, n, gi)
        end
    end
    function X.islandPage(page, fpsv, ping, n, gi)
        local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if page == 1 then
            mapV.Text = X.cut(((gi and gi.Name) or "-") .. "  |  " .. (X.profileName or "-"), 34)
            cellV[1].Text = tostring(fpsv) cellV[2].Text = ping
            cellV[3].Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers
            local s = math.floor(os.clock() - (X.t0 or os.clock()))
            cellV[4].Text = string.format("%02d:%02d", math.floor(s / 60) % 100, s % 60)
            local c = X.cnt
            thrL.Text = c and string.format("ARMED %d  SHOOT %d  CURIAN %d  BOLO %d", c.armed, c.shooting, c.stolen, c.bolo) or "-"
            thrL.TextColor3 = n > 0 and Color3.fromRGB(255, 110, 90) or C.Dim
            local e, d
            if X.nearestInc then e, d = X.nearestInc() end
            callL.Text = e and ("CALL  " .. X.cut(e.label, 30) .. "  " .. math.floor(d) .. "m") or "CALL  belum ada kejadian terdeteksi"
            for _, ib in ipairs(ibtn) do
                local on = ib.get and ib.get()
                ib.b.TextColor3 = on and C.Accent or C.Dim
                ib.st.Color = on and C.Accent or C.Border
            end
        elseif page == 2 then
            local rows = {}
            for _, e in ipairs(X.Inc.list) do
                local p = X.incPosFast(e)
                if p and rr then rows[#rows + 1] = {e = e, d = (p - rr.Position).Magnitude} end
            end
            table.sort(rows, function(x, y) return x.d < y.d end)
            for k = 1, 4 do
                local rw, cr = rows[k], crow[k]
                cr.e = rw and rw.e or nil
                cr.lb.Text = rw and string.format("%s  %s  %dm", rw.e.tag, X.cut(rw.e.label, 28), math.floor(rw.d)) or (k == 1 and "belum ada kejadian terdeteksi" or "")
                cr.tb.Visible = rw ~= nil
            end
            cInfo.Text = #X.Inc.list .. " kejadian aktif (otomatis, tanpa buka MDT)"
        elseif page == 3 then
            local tc, duty, nb = {}, {}, 0
            local near, nd
            for _, pl in ipairs(Players:GetPlayers()) do
                local tm = X.teamOf(pl)
                tc[tm.key] = (tc[tm.key] or 0) + 1
                local ds = pl:GetAttribute("DutyStatus")
                if ds and ds ~= "" then duty[ds] = (duty[ds] or 0) + 1 end
                if pl:GetAttribute("NeedBackup") then nb = nb + 1 end
            end
            u1.Text = string.format("SWAT %d   K9 %d   HWY %d", tc.SWAT or 0, tc.K9 or 0, tc.HWY or 0)
            u2.Text = string.format("SHERIFF %d   POLICE %d   SIPIL %d", tc.SHERIFF or 0, tc.POLICE or 0, tc.OTHER or 0)
            u3.Text = string.format("ON CALL %d   AVAILABLE %d   DOWN %d", duty["ON CALL"] or 0, duty["AVAILABLE"] or 0, duty["DOWN"] or 0)
            local nu = X.nearUnit and X.nearUnit()
            if nu and rr and nu.Character and nu.Character:FindFirstChild("HumanoidRootPart") then
                local tm = X.teamOf(nu)
                u4.Text = string.format("TERDEKAT  %s [%s]  %dm", X.cut(nu.DisplayName, 14), tm.full, math.floor((nu.Character.HumanoidRootPart.Position - rr.Position).Magnitude))
            else u4.Text = "TERDEKAT  -" end
            bkL.Text = nb > 0 and (nb .. " UNIT MINTA BACKUP") or ""
        elseif page == 6 then
            for _, t in ipairs(abtn) do
                local on = t.get and t.get()
                t.b.TextColor3 = on and C.Accent or C.Dim
                t.st.Color = on and C.Accent or C.Border
            end
            aInfo.Text = X.grab and ("OBJEK: " .. X.cut(X.grab.name, 28)) or "OBJEK: arahkan crosshair lalu AMBIL OBJ"
            aInfo2.Text = (X.SP and X.SP.on) and ("SPEC: " .. X.cut(X.SP.label or "-", 28) .. " (karakter tetap)") or "SPEC: mati"
        elseif page == 5 then
            for _, t in ipairs(etog) do
                local on = t.t[1][t.t[2]]
                t.b.TextColor3 = on and C.Accent or C.Dim
                t.st.Color = on and C.Accent or C.Border
            end
            styleBtn.Text = "CARD: " .. string.upper(tostring(S.Player.CardStyle or S.Player.Style or "Modern"))
            styleBtn.TextColor3 = C.Accent
        elseif page == 4 then
            if rr then
                local v = rr.AssemblyLinearVelocity
                local sp = Vector3.new(v.X, 0, v.Z).Magnitude
                a1.Text = string.format("%d MPH", math.floor(sp * 0.626))
                local lv = Camera.CFrame.LookVector
                local hd = math.deg(math.atan2(lv.X, -lv.Z)) % 360
                local dirs = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"}
                a2.Text = string.format("%s  %d deg", dirs[math.floor((hd + 22.5) / 45) % 8 + 1], math.floor(hd))
                a3.Text = string.format("POS  %d, %d, %d", rr.Position.X, rr.Position.Y, rr.Position.Z)
            end
            for _, tb in ipairs(tbtn) do
                local on = M[tb.key]
                tb.b.TextColor3 = on and C.Accent or C.Dim
                tb.st.Color = on and C.Accent or C.Border
            end
        end
    end

    ---------------------------------------------------------------- keybind + responsif
    conn(UIS.InputBegan, function(i, gp) if not gp and i.KeyCode == Enum.KeyCode.RightShift then X.toggleMenu() end end)
    local function refit() if not userSized then W, H = calcSize() layout(true) end end
    local function hookCam()
        Camera = Workspace.CurrentCamera
        if Camera then conn(Camera:GetPropertyChangedSignal("ViewportSize"), refit) end
    end
    hookCam()
    conn(Workspace:GetPropertyChangedSignal("CurrentCamera"), function() hookCam() refit() end)

    function X.getUI()
        local mp = main.Position
        local pc, pe = posC or isl.Position, posE
        if expanded then pe = isl.Position else pc = isl.Position end
        local u = {wx = mp.X.Offset, wy = mp.Y.Offset, ix = pc.X.Offset, iy = pc.Y.Offset, W = W, H = H, us = userSized,
            tab = Win.current, open = main.Visible, pg = ipage, maxed = X.maxed and true or false}
        if pe then u.ex = pe.X.Offset u.ey = pe.Y.Offset end
        if X.perfFrame then u.px = X.perfFrame.Position.X.Offset u.py = X.perfFrame.Position.Y.Offset u.pset = X.perfMoved and true or false end
        return u
    end
    function X.setUI(u)
        if type(u) ~= "table" then return end
        local vp = Camera.ViewportSize
        if u.wx and u.wy then
            main.Position = UDim2.new(0.5, math.clamp(u.wx, -vp.X / 2 + 70, vp.X / 2 - 70), 0.5, math.clamp(u.wy, -vp.Y / 2 + 20, vp.Y / 2 - 40))
        end
        if u.ix and u.iy then
            posC = UDim2.fromOffset(math.clamp(u.ix, CW / 2 + 4, vp.X - CW / 2 - 4), math.clamp(u.iy, 4, math.max(4, vp.Y - CH - 4)))
            if not expanded then isl.Position = posC end
        end
        if u.ex and u.ey then posE = UDim2.fromOffset(math.clamp(u.ex, EW / 2 + 4, vp.X - EW / 2 - 4), math.clamp(u.ey, 4, math.max(4, vp.Y - EH - 4))) end
        if u.px and u.py and u.pset and X.perfFrame then X.perfFrame.Position = UDim2.fromOffset(math.clamp(u.px, 0, vp.X - 140), math.clamp(u.py, 0, vp.Y - 50)) X.perfMoved = true end
        if tonumber(u.pg) and u.pg >= 1 and u.pg <= 7 then pcall(setPage, math.floor(u.pg)) end
        if u.maxed then X.maxed = true end
        if u.tab and Win.tabs[u.tab] then pcall(Win.Select, u.tab) end
        if u.open == false then main.Visible = false end
        if u.us and u.W and u.H then userSized = true W, H = math.clamp(u.W, 380, 760), math.clamp(u.H, 260, 520) layout(false) end
    end
    ---------------------------------------------------------------- tombol floating biasa (kotak polos, bisa digeser, tap = buka/tutup menu)
    do
        local FS = 46
        local fb = make("TextButton", {Name = "FloatBtn", Size = UDim2.fromOffset(FS, FS), Position = UDim2.new(0, 8, 0.5, -23), BackgroundColor3 = Color3.fromRGB(8, 8, 10),
            BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 30, Visible = M.FloatBtn ~= false}, gui)
        local fst = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, fb)
        local fav = make("ImageLabel", {Size = UDim2.fromOffset(FS - 8, FS - 18), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
            Image = headshot(LP.UserId), ImageTransparency = 0.12, ZIndex = 31}, fb)
        local ftag = make("TextLabel", {Size = UDim2.fromOffset(FS - 8, 11), Position = UDim2.fromOffset(4, FS - 14), BackgroundColor3 = C.Accent, BorderSizePixel = 0,
            Text = "DRAXX", Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = Color3.fromRGB(230, 230, 235), BackgroundTransparency = 0.35, ZIndex = 32}, fb)
        local fdot = make("Frame", {Size = UDim2.fromOffset(9, 9), Position = UDim2.new(1, -7, 0, -2), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 33}, fb)
        make("UIStroke", {Color = Color3.fromRGB(8, 8, 10), Thickness = 1.5}, fdot)
        reg(function(c) fst.Color = c ftag.BackgroundColor3 = Color3.fromRGB(8, 8, 10) fdot.BackgroundColor3 = c end)
        X.floatDot = fdot
        fb.MouseEnter:Connect(function() tw(fav, {ImageTransparency = 0}, 0.1) end)
        fb.MouseLeave:Connect(function() tw(fav, {ImageTransparency = 0.12}, 0.1) end)
        fb.InputBegan:Connect(function(i)
            if not isPress(i) then return end
            local start, sp = i.Position, fb.Position
            local moved = false
            startDrag(function(p)
                local d = p - start
                if d.Magnitude > 7 then moved = true end
                if moved then
                    local vp = Camera.ViewportSize
                    fb.Position = UDim2.fromOffset(math.clamp(sp.X.Offset + d.X, 0, vp.X - FS), math.clamp(sp.Y.Offset + d.Y + (sp.Y.Scale * vp.Y), 0, vp.Y - FS))
                end
            end, function()
                if not moved then X.toggleMenu() end
            end)
        end)
        function X.floatSet(on) fb.Visible = on and true or false end
    end
    layout(false)
    task.defer(function() setOpen(true) end)

    ---------------------------------------------------------------- TABS
    function Win.Select(name)
        local nt = Win.tabs[name]
        if not nt then return end
        for n, t in pairs(Win.tabs) do
            local on = n == name
            t.on = on
            if on then
                t.page.Visible = true
                t.page.Position = UDim2.fromOffset(4, 16)
                tw(t.page, {Position = UDim2.fromOffset(4, 4)}, 0.22, Enum.EasingStyle.Quint)
                if t.flow then t.flow() end
                if t.sync then t.sync() end
            else
                t.page.Visible = false
            end
            tw(t.btn, {BackgroundTransparency = on and 0.9 or 1}, 0.15)
            t.code.TextColor3 = Color3.new(1, 1, 1)
            t.label.TextColor3 = on and C.Text or C.Dim
            if t.box then tw(t.box, {BackgroundColor3 = on and C.Accent or C.Item2}, 0.15) end
            t.bar.Visible = on
        end
        Win.current = name
    end
    function Win.RemoveGroup(group)
        for n, t in pairs(Win.tabs) do
            if t.group == group then t.btn:Destroy() t.page:Destroy() Win.tabs[n] = nil end
        end
    end
    function Win.reflowAll()
        for _, t in pairs(Win.tabs) do if t.flow then t.flow() end end
    end

    function Win.AddTab(name, iconKey, order, group, defCollapsed)
    if Win.tabs[name] and Win.tabs[name].T then return Win.tabs[name].T end
        local btn = make("TextButton", {Size = UDim2.new(1, -10, 0, 50), BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
            Text = "", AutoButtonColor = false, LayoutOrder = order or 50}, tabList)
        corner(btn, 7)
        local box = make("Frame", {Size = UDim2.fromOffset(32, 21), Position = UDim2.new(0.5, -16, 0, 6), BackgroundColor3 = C.Item2, BorderSizePixel = 0}, btn)
        corner(box, 6)
        local code = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Dim}, box)
        X.tabIcon(box, name)
        local label = make("TextLabel", {Size = UDim2.new(1, -4, 0, 14), Position = UDim2.fromOffset(2, 31), BackgroundTransparency = 1, Text = name,
            Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Dim, TextTruncate = Enum.TextTruncate.AtEnd}, btn)
        local bar = make("Frame", {Size = UDim2.fromOffset(3, 26), Position = UDim2.fromOffset(0, 12), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Visible = false}, btn)
        reg(function(c) bar.BackgroundColor3 = c btn.BackgroundColor3 = c end)
        local page = make("ScrollingFrame", {Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, content)
        make("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 14), PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4)}, page)
        local holder = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, page)
        local cols = {}
        for i = 1, 2 do
            cols[i] = make("Frame", {Size = UDim2.new(0.5, -4, 0, 0), Position = UDim2.new((i - 1) * 0.5, (i - 1) * 4, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, holder)
            make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, cols[i])
        end
        local t = {btn = btn, box = box, page = page, bar = bar, label = label, code = code, on = false, group = group, defCollapsed = defCollapsed, secN = 0}
        Win.tabs[name] = t
        btn.MouseEnter:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 0.94}, 0.1) end end)
        btn.MouseLeave:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 1}, 0.1) end end)
        btn.MouseButton1Click:Connect(function() Win.Select(name) end)

        ------------------------------------------------------------- kartu (Section = kartu baru) + alur 2 kolom
        local cards, cur, nOrd, syncs = {}, nil, 0, {}
        local lastTwo, flowedN, pending = nil, 0, false
        local function flow(force)
            local two = (W - X.SW) >= 440
            if not force and two == lastTwo and flowedN == #cards then return end
            lastTwo, flowedN = two, #cards
            cols[2].Visible = two
            cols[1].Size = two and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0)
            local hts = {0, 0}
            for _, c in ipairs(cards) do
                if t.activeCat and c.cat and c.cat ~= t.activeCat then
                    c.frame.Parent = nil
                else
                    local k = (two and hts[2] < hts[1]) and 2 or 1
                    c.frame.Parent = cols[k]
                    hts[k] = hts[k] + (c.open and c.est or 30) + 8
                end
            end
        end
        t.flow = flow
        t.sync = function() for _, f in ipairs(syncs) do pcall(f) end end
        local function schedule()
            if pending then return end
            pending = true
            task.defer(function() pending = false flow(true) end)
        end
        local function newCard(title, collapsed)
            nOrd = nOrd + 1
            local f = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Item, BorderSizePixel = 0, LayoutOrder = nOrd}, nil)
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, f)
            make("UIStroke", {Color = C.Border, Thickness = 1}, f)
            make("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, f)
            local c = {frame = f, open = not collapsed, cat = t.curCat}
            if title ~= "" then
                local hd = make("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Item2, BackgroundTransparency = 0.6, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = 0}, f)
                local hb = make("Frame", {Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(8, 5), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0}, hd)
                corner(hb, 5)
                local hl = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = string.upper(string.sub(title, 1, 1)), Font = Enum.Font.GothamBold,
                    TextSize = 11, TextColor3 = C.Accent}, hb)
                reg(function(cc) hb.BackgroundColor3 = cc hl.TextColor3 = cc end)
                make("TextLabel", {Size = UDim2.new(1, -66, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundTransparency = 1, Text = string.upper(title),
                    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, hd)
                local arrow = make("TextLabel", {Size = UDim2.fromOffset(24, 30), Position = UDim2.new(1, -28, 0, 0), BackgroundTransparency = 1,
                    Text = c.open and "▾" or "▸", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Dim}, hd)
                hd.MouseButton1Click:Connect(function()
                    c.open = not c.open
                    arrow.Text = c.open and "▾" or "▸"
                    c.body.Visible = c.open
                end)
            end
            c.body = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Visible = c.open}, f)
            make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, c.body)
            make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 9),
                PaddingTop = UDim.new(0, title == "" and 9 or 0)}, c.body)
            c.est = (title ~= "" and 28 or 9) + 9
            table.insert(cards, c)
            cur = c
            schedule()
            return c
        end

        ------------------------------------------------------------- komponen
        local T = {page = page}
        local n = 0
        local function nextOrder() n = n + 1 return n end
        local function row(h)
            local c = cur or newCard("", false)
            c.est = c.est + h + 3
            return make("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.Item2, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrder()}, c.body)
        end
        local function lbl(parent, text, size, pos)
            return make("TextLabel", {Size = size or UDim2.new(1, -60, 1, 0), Position = pos or UDim2.fromOffset(0, 0), BackgroundTransparency = 1,
                Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Text, TextXAlignment = LEFT,
                TextTruncate = Enum.TextTruncate.AtEnd}, parent)
        end
        local function hover(r, hit)
            hit.MouseEnter:Connect(function() tw(r, {BackgroundTransparency = 0.75}, 0.1) end)
            hit.MouseLeave:Connect(function() tw(r, {BackgroundTransparency = 1}, 0.12) end)
        end

        -- kategori: tombol di atas halaman, tiap kategori menampilkan kartunya sendiri
        function T:Cat(name)
            if not t.catBar then
                t.cats, t.catBtns = {}, {}
                t.catBar = make("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1}, page)
                holder.Position = UDim2.fromOffset(0, 32)
            end
            t.curCat = name
            table.insert(t.cats, name)
            if not t.activeCat then t.activeCat = name end
            local n = #t.cats
            for i, b in ipairs(t.catBtns) do b.btn.Size = UDim2.new(1 / n, -4, 1, 0) b.btn.Position = UDim2.new((i - 1) / n, 0, 0, 0) end
            local b = make("TextButton", {Size = UDim2.new(1 / n, -4, 1, 0), Position = UDim2.new((n - 1) / n, 0, 0, 0), BackgroundColor3 = C.Item, Text = name,
                Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Dim, AutoButtonColor = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, t.catBar)
            local st = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
            t.catBtns[n] = {btn = b, st = st}
            local function paintC()
                for i, cb in ipairs(t.catBtns) do
                    local on = t.cats[i] == t.activeCat
                    cb.btn.TextColor3 = on and C.Accent or C.Dim
                    cb.st.Color = on and C.Accent or C.Border
                end
            end
            b.MouseButton1Click:Connect(function() t.activeCat = name paintC() flow(true) page.CanvasPosition = Vector2.zero end)
            reg(function() paintC() end)
            paintC()
        end
        function T:Section(text, collapsed)
            if collapsed == nil and t.defCollapsed then collapsed = t.secN > 0 end
            t.secN = t.secN + 1
            newCard(text, collapsed)
        end

        function T:Toggle(text, tbl, key, cb)
            local r = row(30)
            lbl(r, text, UDim2.new(1, -52, 1, 0))
            local OFFK = Color3.fromRGB(120, 132, 152)
            local track = make("Frame", {Size = UDim2.fromOffset(44, 20), Position = UDim2.new(1, -44, 0.5, -10), BorderSizePixel = 0,
                BackgroundColor3 = tbl[key] and C.Accent or C.Item2}, r)
            make("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
            local knob = make("Frame", {Size = UDim2.fromOffset(14, 14), Position = tbl[key] and UDim2.fromOffset(28, 3) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = tbl[key] and Color3.new(1, 1, 1) or OFFK, BorderSizePixel = 0}, track)
            make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
            local ttx = make("TextLabel", {Size = UDim2.fromOffset(24, 20), Position = tbl[key] and UDim2.fromOffset(4, 0) or UDim2.fromOffset(18, 0), BackgroundTransparency = 1,
                Text = tbl[key] and "ON" or "OFF", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = tbl[key] and C.BG or C.Dim}, track)
            reg(function(c) if tbl[key] then track.BackgroundColor3 = c end end)
            local hit = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3}, r)
            hover(r, hit)
            local function paint(anim)
                local on = tbl[key] and true or false
                local pos = on and UDim2.fromOffset(28, 3) or UDim2.fromOffset(3, 3)
                ttx.Text = on and "ON" or "OFF"
                ttx.TextColor3 = on and C.BG or C.Dim
                ttx.Position = on and UDim2.fromOffset(4, 0) or UDim2.fromOffset(18, 0)
                if anim then
                    tw(track, {BackgroundColor3 = on and C.Accent or C.Item2}, 0.15)
                    tw(knob, {Position = pos, BackgroundColor3 = on and Color3.new(1, 1, 1) or OFFK}, 0.15)
                else
                    track.BackgroundColor3 = on and C.Accent or C.Item2 knob.Position = pos knob.BackgroundColor3 = on and Color3.new(1, 1, 1) or OFFK
                end
            end
            table.insert(syncs, function() paint(false) end)
            hit.MouseButton1Click:Connect(function()
                tbl[key] = not tbl[key]
                paint(true)
                if cb then cb(tbl[key]) end
            end)
        end

        function T:Slider(text, tbl, key, min, max, step, cb)
            step = step or 1
            local function fmt(v) return step < 0.1 and string.format("%.2f", v) or (step < 1 and string.format("%.1f", v) or tostring(math.floor(v + 0.5))) end
            local function rel(v) return math.clamp((v - min) / (max - min), 0, 1) end
            local r = row(36)
            lbl(r, text, UDim2.new(1, -112, 0, 16), UDim2.fromOffset(0, 2))
            local val = make("TextLabel", {Size = UDim2.fromOffset(52, 16), Position = UDim2.new(1, -96, 0, 2), BackgroundTransparency = 1,
                Text = fmt(tbl[key]), Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.Accent, TextXAlignment = RIGHT}, r)
            local bar = make("Frame", {Size = UDim2.new(1, 0, 0, 3), Position = UDim2.fromOffset(0, 27), BackgroundColor3 = C.Item2, BorderSizePixel = 0}, r)
            local fill = make("Frame", {Size = UDim2.new(rel(tbl[key]), 0, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, bar)
            local knob = make("Frame", {Size = UDim2.fromOffset(9, 9), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                BackgroundColor3 = C.Accent, BorderSizePixel = 0}, fill)
            make("UICorner", {CornerRadius = UDim.new(0, 5)}, knob)
            reg(function(c) fill.BackgroundColor3 = c val.TextColor3 = c knob.BackgroundColor3 = c end)
            local function apply(v, fire)
                v = math.clamp(v, min, max)
                tbl[key] = v
                tw(fill, {Size = UDim2.new(rel(v), 0, 1, 0)}, 0.06)
                val.Text = fmt(v)
                if fire and cb then cb(v) end
            end
            for si, sg in ipairs({{"-", -1}, {"+", 1}}) do
                local sbn = make("TextButton", {Size = UDim2.fromOffset(20, 17), Position = UDim2.new(1, -44 + (si - 1) * 22, 0, 1), BackgroundColor3 = C.Item2, Text = sg[1],
                    Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 4}, r)
                corner(sbn, 4)
                sbn.MouseButton1Click:Connect(function() apply(math.floor((tbl[key] + sg[2] * step) / step + 0.5) * step, true) end)
            end
            local function fromX(x)
                local rl = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                apply(math.floor((min + (max - min) * rl) / step + 0.5) * step, true)
            end
            r.InputBegan:Connect(function(i)
                if isPress(i) and i.Position.Y >= bar.AbsolutePosition.Y - 10 then
                    page.ScrollingEnabled = false
                    tw(knob, {Size = UDim2.fromOffset(13, 13)}, 0.1)
                    fromX(i.Position.X)
                    startDrag(function(p) fromX(p.X) end, function()
                        page.ScrollingEnabled = true
                        tw(knob, {Size = UDim2.fromOffset(9, 9)}, 0.1)
                    end)
                end
            end)
            table.insert(syncs, function()
                local v = tonumber(tbl[key]) or min
                fill.Size = UDim2.new(rel(v), 0, 1, 0) val.Text = fmt(v)
            end)
            return function(v) apply(v, false) end
        end

        function T:Segment(text, tbl, key, options, cb)
            local nopt = #options
            local ncol = (nopt == 2 or nopt == 3) and nopt or (nopt == 1 and 1 or 2)
            local nrow = math.ceil(nopt / ncol)
            local r = row(20 + nrow * 26)
            lbl(r, text, UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 0))
            local btns, sel = {}, table.find(options, tbl[key]) or 1
            local function paint()
                for i, b in ipairs(btns) do
                    local on = i == sel
                    b.btn.TextColor3 = on and C.Accent or C.Dim
                    b.st.Color = on and C.Accent or C.Border
                end
            end
            for i, opt in ipairs(options) do
                local b = make("TextButton", {Size = UDim2.new(1 / ncol, -4, 0, 22), Position = UDim2.new(((i - 1) % ncol) / ncol, 0, 0, 20 + math.floor((i - 1) / ncol) * 26),
                    BackgroundColor3 = C.Item2, Text = opt, Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Dim, AutoButtonColor = false, BorderSizePixel = 0}, r)
                corner(b, 2)
                local st = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
                btns[i] = {btn = b, st = st}
                b.MouseButton1Click:Connect(function()
                    sel = i
                    tbl[key] = opt
                    paint()
                    if cb then cb(opt) end
                end)
            end
            reg(function() paint() end)
            table.insert(syncs, function() sel = table.find(options, tbl[key]) or sel paint() end)
        end

        function T:Cycle(text, tbl, key, options, cb)
            local r = row(26)
            lbl(r, text, UDim2.new(1, -108, 1, 0))
            local b = make("TextButton", {Size = UDim2.fromOffset(104, 20), Position = UDim2.new(1, -104, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = "", AutoButtonColor = false, BorderSizePixel = 0}, r)
            corner(b, 2)
            local bst = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
            local vl = make("TextLabel", {Size = UDim2.new(1, -18, 1, 0), Position = UDim2.fromOffset(7, 0), BackgroundTransparency = 1, Text = tostring(tbl[key]),
                Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, b)
            make("TextLabel", {Size = UDim2.fromOffset(14, 20), Position = UDim2.new(1, -15, 0, 0), BackgroundTransparency = 1, Text = "v",
                Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim}, b)
            table.insert(syncs, function() vl.Text = tostring(tbl[key]) end)
            b.MouseEnter:Connect(function() bst.Color = C.Accent end)
            b.MouseLeave:Connect(function() bst.Color = C.Border end)
            b.MouseButton1Click:Connect(function()
                local idx = table.find(options, tbl[key]) or 0
                tbl[key] = options[idx % #options + 1]
                vl.Text = tostring(tbl[key])
                if cb then cb(tbl[key]) end
            end)
        end

        function T:Input(text, tbl, key, cb)
            local r = row(26)
            lbl(r, text, UDim2.new(0.4, 0, 1, 0))
            local box = make("TextBox", {Size = UDim2.new(0.6, -4, 0, 20), Position = UDim2.new(0.4, 4, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = tostring(tbl[key]), PlaceholderText = "...", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text,
                ClearTextOnFocus = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            corner(box, 2)
            local st = make("UIStroke", {Color = C.Border, Thickness = 1}, box)
            box.Focused:Connect(function() st.Color = C.Accent end)
            box.FocusLost:Connect(function()
                st.Color = C.Border
                tbl[key] = box.Text
                if cb then cb(box.Text) end
            end)
        end

        local PALETTE = {Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 255, 120), Color3.fromRGB(80, 170, 255),
            Color3.fromRGB(255, 220, 60), Color3.fromRGB(200, 90, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 150, 40)}
        function T:Colors(text, tbl, key)
            local r = row(26)
            lbl(r, text, UDim2.fromOffset(52, 26))
            local sw = {}
            local function refresh() for c, s in pairs(sw) do s.Thickness = (tbl[key] == c) and 2 or 0 end end
            for i, c in ipairs(PALETTE) do
                local b = make("TextButton", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 56 + (i - 1) * 21, 0.5, -8),
                    BackgroundColor3 = c, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, r)
                sw[c] = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 0}, b)
                b.MouseButton1Click:Connect(function() tbl[key] = c refresh() end)
            end
            refresh()
        end

        function T:Button(text, cb, kind)
            local primary = kind == "primary"
            local h = primary and 32 or 30
            local c = cur or newCard("", false)
            c.est = c.est + h + 3
            local b = make("TextButton", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = primary and C.Accent or C.Item2, Text = text, Font = Enum.Font.GothamBold,
                TextSize = 10, TextColor3 = primary and Color3.fromRGB(10, 10, 10) or C.Text, AutoButtonColor = false, BorderSizePixel = 0,
                LayoutOrder = nextOrder(), ClipsDescendants = true}, c.body)
            corner(b, 2)
            local st = make("UIStroke", {Color = primary and C.Accent or C.Border, Thickness = 1}, b)
            reg(function(cc) if primary then b.BackgroundColor3 = cc st.Color = cc end end)
            b.MouseEnter:Connect(function()
                if primary then tw(b, {BackgroundTransparency = 0.2}, 0.1) else st.Color = C.Accent end
            end)
            b.MouseLeave:Connect(function()
                if primary then tw(b, {BackgroundTransparency = 0}, 0.1) else st.Color = C.Border end
            end)
            b.MouseButton1Down:Connect(function() tw(b, {BackgroundTransparency = primary and 0.4 or 0.3}, 0.05) end)
            b.MouseButton1Click:Connect(function()
                tw(b, {BackgroundTransparency = 0}, 0.15)
                cb()
            end)
            return b
        end

        function T:Info(text)
            local r = row(20)
            lbl(r, text, UDim2.new(0.5, 0, 1, 0))
            return make("TextLabel", {Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 1,
                Text = "-", Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.Accent, TextXAlignment = RIGHT, TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end

        function T:Note(text, h)
            local r = row(h or 40)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextWrapped = true, Text = text, Font = Enum.Font.Gotham,
                TextSize = 10, TextColor3 = C.Dim, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top}, r)
        end

        function T:List()
            local c = cur or newCard("", false)
            c.est = c.est + 110
            local f = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder()}, c.body)
            make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, f)
            return f
        end

        function T:Raw(h) return row(h) end
        function T:Lbl(parent, text, size, pos) return lbl(parent, text, size, pos) end
        function T:Small(parent, text, x, cb)
            local b = make("TextButton", {Size = UDim2.fromOffset(30, 18), Position = UDim2.new(1, x, 0.5, -9), BackgroundColor3 = C.Item,
                Text = text, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, parent)
            corner(b, 2)
            local st = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
            b.MouseEnter:Connect(function() st.Color = C.Accent b.TextColor3 = C.Accent end)
            b.MouseLeave:Connect(function() st.Color = C.Border b.TextColor3 = C.Text end)
            b.MouseButton1Click:Connect(cb)
        end
        t.T = T
        return T
    end
end

--// ================= ESP CORE =================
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
X.EDGE_ALPHA = {}
for i, e in ipairs(EDGES) do
    local ya, yb = math.floor((e[1] - 1) / 2) % 2, math.floor((e[2] - 1) / 2) % 2
    X.EDGE_ALPHA[i] = (ya == 0 and yb == 0) and 1 or ((ya == 1 and yb == 1) and 0.7 or 0.85) -- alas paling tegas, atap lebih tipis
end
local CHAR_SIZE = Vector3.new(4, 5.6, 2)
local PEnts, Ents = {}, {}
X.Ents = Ents

--// helper teks yang masih dipakai bagian lain script (dipertahankan dari versi lama)
function X.killDraw(o)
    if type(o) == "table" then for _, v in pairs(o) do X.killDraw(v) end
    else pcall(function() o:Remove() end) end
end
function X.cut(s, n)
    s = tostring(s)
    if #s > n then return s:sub(1, n - 2) .. ".." end
    return s
end
function X.clean(t)
    t = tostring(t):gsub("\194\183", "|"):gsub("[\128-\255]", "")
    return t
end

--// ================= ESP ENGINE v10 -- DITULIS ULANG DARI NOL (anti-freeze) =================
--// Pemisahan tugas (tiap bagian satu tanggung jawab):
--//   Drawing Pool Manager : E.acq / E.put / E.grp / E.relGrp  (objek Drawing dipakai ulang, dibuat bertahap dgn anggaran waktu)
--//   Entity Manager       : E.add / E.remove / E.unlink       (registry record; hapus ditunda aman saat frame berjalan)
--//   Update Scheduler     : E.slice / E.refresh               (data entity dihitung bertahap, bukan semua dalam 1 frame)
--//   Visibility Manager   : E.cull                            (culling numerik murah + batas jumlah gambar adaptif + hysteresis)
--//   ESP Renderer         : E.renderRec (+ kartu data-driven) (hanya menggambar dari data yang sudah dihitung)
--//   Cleanup Manager      : E.flush / E.sweep / E.destroyAll  (lepas slot, trim pool, buang record mati)
--// Satu-satunya koneksi render adalah RenderStepped utama script (memanggil E.step); engine TIDAK membuat koneksi sendiri.
do
local E = {}
X.E = E
E.VER = "10.0"
local floor, max, min, abs, sqrt, clamp = math.floor, math.max, math.min, math.abs, math.sqrt, math.clamp
local V2, V3 = Vector2.new, Vector3.new
local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
local CLOCK = os.clock

--// ---------------------------------------------------------------- state
E.list, E.nList = {}, 0          -- semua record (array, untuk iterasi cepat tanpa pairs)
E.pend = {}                      -- antrean hapus yang ditunda sampai akhir frame
E.cand, E.nCand = {}, 0          -- kandidat gambar frame ini (sudah urut jarak)
E.arrows, E.nArrows = {}, 0      -- kandidat panah offscreen
E.uidN, E.cur, E.frameId = 0, 0, 0
E.inStep, E.idle = false, true
E.quality = 3                    -- 3 penuh ... 0 minimal (adaptif)
E.cap = 40                       -- batas entity yang digambar (adaptif)
E.mk, E.mkDeadline = 0, 0        -- anggaran pembuatan Drawing frame ini
E.pool, E.all, E.gfree = {}, {}, {}
E.hlFree, E.hlN, E.hlLive = {}, 0, 0
E.rects, E.nRects = {}, 0
E.px, E.py, E.pv = {}, {}, {}    -- hasil proyeksi 8 sudut (angka, tanpa alokasi)
E.st = {made = 0, removed = 0, drawn = 0, cards = 0, errs = 0, stepMs = 0, renderMs = 0, sliceMs = 0, starved = 0, flushes = 0}
for _, k in ipairs({"Line", "Square", "Text", "Circle", "Triangle", "Quad"}) do E.pool[k] = {n = 0} end
E.INIT = {Visible = false}
local INIT = E.INIT

--// ---------------------------------------------------------------- Drawing Pool Manager
local function rmObj(o) if o.Remove then o:Remove() else o:Destroy() end end
local function zProbe(o) o.ZIndex = 0 end
local function getBounds(o) return o.TextBounds.X end

--// ambil objek dari pool; kalau kosong, buat BARU hanya selama anggaran frame (hitungan + waktu) masih ada
function E.acq(kind)
    local p = E.pool[kind]
    local n = p.n
    if n > 0 then
        local o = p[n]
        p[n] = nil
        p.n = n - 1
        return o
    end
    if E.mk <= 0 or CLOCK() > E.mkDeadline then E.starved = true return nil end
    E.mk = E.mk - 1
    local ok, o = pcall(draw, kind, INIT)
    if not ok or not o then
        E.st.errs = E.st.errs + 1
        if kind == "Quad" then E.noQuad = true elseif kind == "Triangle" then E.noTri = true end
        return nil
    end
    E.all[o] = kind
    E.st.made = E.st.made + 1
    if E.hasZ == nil then E.hasZ = pcall(zProbe, o) end
    if kind == "Text" then o.Center = false end
    return o
end
function E.put(kind, o)
    o.Visible = false
    local p = E.pool[kind]
    local n = p.n + 1
    p[n] = o
    p.n = n
end

local GK = {b2 = "Square", fill = "Square", cor = "Line", b3 = "Line", sk = "Line", tr = "Line", hd = "Circle", lk = "Line",
    hp = "Line", hpt = "Text", nmT = "Text", nmB = "Square", ifT = "Text", ifB = "Square", tlT = "Text", tlB = "Square",
    cbg = "Square", cbd = "Square", cbr = "Square", ctx = "Text", cdv = "Line", cl2 = "Line", cld = "Line", cbk = "Line",
    ctk = "Line", csc = "Line", cdt = "Circle", hdr = "Quad", dia = "Quad", ar = "Triangle", arT = "Text"}
local GN = {}
for k in pairs(GK) do GN[#GN + 1] = k E.gfree[k] = {} end

--// grup = sekumpulan objek Drawing satu peran (mis. 12 garis box 3D). Semua-atau-tidak: gagal -> kembalikan ke pool.
function E.grp(rec, name, n)
    local s = rec.s
    local g = s[name]
    if g then
        if g.n == n then return g end
        E.relGrp(s, name)
    end
    local kind = GK[name]
    local fl = E.gfree[name]
    local fn = #fl
    g = fl[fn]
    if g then fl[fn] = nil else g = {} end
    g.n, g.k, g.fresh, g.sig, g.col, g.ver, g.vis, g.dk, g.tt, g.wb, g.wt = n, kind, true, nil, nil, nil, nil, nil, nil, nil, nil
    for i = 1, n do
        local o = E.acq(kind)
        if not o then
            for j = 1, i - 1 do E.put(kind, g[j]) g[j] = nil end
            fl[#fl + 1] = g
            return nil
        end
        g[i] = o
    end
    s[name] = g
    rec.hasSlot = true
    return g
end
function E.relGrp(s, name)
    local g = s[name]
    if not g then return end
    s[name] = nil
    local k = g.k
    for i = 1, g.n do E.put(k, g[i]) g[i] = nil end
    local fl = E.gfree[name]
    fl[#fl + 1] = g
end
--// lepas SEMUA grup milik entity (dipanggil saat entity tak lagi digambar / dihapus / ESP off)
function E.relAll(rec)
    local s = rec.s
    if s and rec.hasSlot then
        for i = 1, #GN do
            local nm = GN[i]
            if s[nm] then E.relGrp(s, nm) end
        end
        if s.hl then E.hlPut(s.hl) s.hl = nil end
    end
    rec.hasSlot, rec.shown, rec.arrowOnly, rec.cmSig, rec.cardKey = false, false, false, nil, nil
end

--// Highlight (chams) juga dipool: Roblox hanya merender ~31 sekaligus, jadi jangan buat satu per entity
function E.hlGet()
    local n = E.hlN
    if n > 0 then
        local h = E.hlFree[n]
        E.hlFree[n] = nil
        E.hlN = n - 1
        return h
    end
    if E.hlLive >= (E.HL_MAX or 28) or E.mk <= 0 or CLOCK() > E.mkDeadline then return nil end
    E.mk = E.mk - 1
    local ok, h = pcall(make, "Highlight", {FillTransparency = 0.5, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false}, ChamFolder)
    if not ok or not h then return nil end
    E.hlLive = E.hlLive + 1
    return h
end
function E.hlPut(h)
    h.Enabled = false
    h.Adornee = nil
    local n = E.hlN + 1
    E.hlFree[n] = h
    E.hlN = n
end

--// ---------------------------------------------------------------- Cleanup Manager
--// trim pool: objek bebas berlebih dibuang bertahap (maks 12 per sapuan) supaya memori tidak membengkak setelah lonjakan entity
function E.trim()
    local keep = E.POOL_KEEP or 90
    local budget = 40
    for kind, p in pairs(E.pool) do
        while p.n > keep and budget > 0 do
            local o = p[p.n]
            p[p.n] = nil
            p.n = p.n - 1
            E.all[o] = nil
            pcall(rmObj, o)
            budget = budget - 1
        end
    end
    while E.hlN > 12 and budget > 0 do
        local h = E.hlFree[E.hlN]
        E.hlFree[E.hlN] = nil
        E.hlN = E.hlN - 1
        E.hlLive = E.hlLive - 1
        pcall(function() h:Destroy() end)
        budget = budget - 1
    end
end
--// ESP OFF / semua visual mati: lepas semua slot, hapus daftar kandidat. Aman dipanggil berulang.
function E.flush()
    for i = 1, E.nList do
        local rec = E.list[i]
        if rec.hasSlot then E.relAll(rec) end
        rec.shown = false
    end
    E.nCand, E.nArrows, E.nRects = 0, 0, 0
    E.st.drawn, E.st.cards = 0, 0
    X.espLoad = 0
    E.st.flushes = E.st.flushes + 1
end
--// total: dipakai saat unload. Tidak menyisakan 1 pun objek Drawing / Highlight / koneksi.
function E.destroyAll()
    E.inStep = false
    for i = E.nList, 1, -1 do
        local rec = E.list[i]
        if rec then E.relAll(rec) rec.dead = true E.list[i] = nil end
    end
    E.nList, E.nCand, E.nArrows, E.nRects, E.cur = 0, 0, 0, 0, 0
    E.pend = {}
    for o in pairs(E.all) do pcall(rmObj, o) end
    E.all = {}
    for _, p in pairs(E.pool) do for i = 1, p.n do p[i] = nil end p.n = 0 end
    for i = 1, E.hlN do local h = E.hlFree[i] E.hlFree[i] = nil pcall(function() h:Destroy() end) end
    E.hlN, E.hlLive, E.scr = 0, 0, nil
    for _, fl in pairs(E.gfree) do for i = #fl, 1, -1 do fl[i] = nil end end
end
--// statistik untuk audit: jumlah Drawing hidup / bebas / yatim
function E.audit()
    local free, live = 0, 0
    for _, p in pairs(E.pool) do free = free + p.n end
    for _ in pairs(E.all) do live = live + 1 end
    local held = 0
    for i = 1, E.nList do
        local s = E.list[i].s
        for j = 1, #GN do local g = s[GN[j]] if g then held = held + g.n end end
    end
    return {total = live, free = free, held = held, orphan = live - free - held - (E.scr and 1 or 0), hl = E.hlLive, hlFree = E.hlN}
end

--// ---------------------------------------------------------------- util teks (ukuran diukur pakai SATU objek scratch, di-cache per teks)
function E.txtW(text, size)
    local est = #text * size * 0.56
    local o = E.scr
    if not o and E.mk > 0 then
        local ok, t = pcall(draw, "Text", INIT)
        if ok and t then t.Center = false E.scr, E.all[t] = t, "Text" o = t E.mk = E.mk - 1 end
    end
    if o then
        o.Text = text
        o.Size = size
        local okb, bw = pcall(getBounds, o)
        if okb and bw and bw > 0 then return max(bw, est * 0.9), bw end
    end
    return est, est
end
function E.measure(rec, key, text, size)
    local wc = rec.wc
    if not wc then wc = {} rec.wc = wc end
    local c = wc[key]
    if c and c.t == text and c.s == size then return c.wb, c.wt end
    local wb, wt = E.txtW(text, size)
    if c then c.t, c.s, c.wb, c.wt = text, size, wb, wt else wc[key] = {t = text, s = size, wb = wb, wt = wt} end
    return wb, wt
end
local function setZ(o, z) if E.hasZ then o.ZIndex = z end end
E.setZ = setZ
--// hash angka murah untuk deteksi "tidak berubah" (hindari menulis properti Drawing yang sama tiap frame)
local function mix(a, b) return (a * 1000003 + b) % 2147483629 end
local function sig4(a, b, c, d) return mix(mix(mix(a, b), c), d) end
E.mix = mix
E.sig4 = sig4
local function pk(c) return floor(c.R * 255 + 0.5) * 65536 + floor(c.G * 255 + 0.5) * 256 + floor(c.B * 255 + 0.5) end
E.pk = pk

--// ---------------------------------------------------------------- Kartu ESP: 14 desain sebagai DATA (bukan cabang kode panjang)
--// bg = {mode, lim, add}: 0 tanpa latar | 1 = cardT+add | 2 = min(lim, cardT+add) | 3 = max(lim, cardT+add)   (nilai sama dgn desain lama)
--// anc: L = rata kiri kotak, C = tengah, S = di samping kotak.   hp = {dx, dyBawah, kurangLebar} posisi health bar di bawah kartu
local CS = {
    Modern    = {anc = "L", wp = 22, wmin = 116, hx = 2,  gy = 5, bg = {1, 0, 0},       bd = {"A", 0.55}, br = {"L3", "B", 1},    dv = {8, 6, 0.7},  pad = 9,  rs = 2, gap = true,  hp = {8, 4, 16}},
    Minimal   = {anc = "C", wp = 14, wmin = 64,  hx = 2,  gy = 6, bg = {2, 0.94, 0.10}, br = {"B1", "A", 0.5},                           pad = 7,  rs = 3, gap = true,  hp = {5, 4, 10}},
    Glass     = {anc = "L", wp = 28, wmin = 108, hx = 6,  gy = 7, bg = {3, 0.18, -0.10}, bd = {"A", 0.45}, br = {"T2i", "A", 0.25}, tk = "glass", dv = {9, 9, 0.72}, pad = 10, rs = 4, gap = true, hp = {7, 4, 14}},
    Tactical  = {anc = "S", sg = 14, wp = 34, wmin = 132, hx = 8, bg = {3, 0.05, -0.04}, bd = {"B", 0.5}, br = {"L3", "A", 0.1}, bk = {10, 1.5, 0.15}, tk = "tact", dv = {10, 10, 0.55}, pad = 11, rs = 5, gap = true, hp = {9, 4, 18}},
    Cyber     = {anc = "S", sg = 16, wp = 30, wmin = 126, hx = 8, bg = {3, 0.06, -0.02}, bd = {"A", 0.62}, br = {"T2", "A", 0.25}, bk = {8, 1, 0.1}, tk = "cyber", dot = {7, 7, 2, 0.15}, scan = {0.68, 0.78}, pad = 13, rs = 6, gap = true, hp = {8, 4, 16}},
    Compact   = {anc = "C", wp = 10, wmin = 50,  hx = 1,  hxHp = 4, gy = 4, bg = {2, 0.92, 0.05}, br = {"B1", "B", 0.2},               pad = 5,  rs = 2, gap = false, hp = {4, 3, 8}},
    Medical   = {anc = "S", sg = 16, wp = 42, wmin = 142, hx = 10, bg = {3, 0.05, -0.06}, bd = {"A", 0.5}, br = {"L3", "A", 0.1}, tk = "med", dv = {23, 10, 0.6}, pad = 25, rs = 5, gap = true, hp = {9, 5, 18}},
    Nameplate = {anc = "C", wp = 12, wmin = 60,  hx = 2,  gy = 5, bg = {2, 0.92, 0.16}, br = {"NP", "A", 0.35}, dot = {4, 6, 1.5, 0.3}, pad = 8, rs = 2, gap = false, hp = {5, 3, 10}},
    Premium   = {anc = "L", wp = 32, wmin = 150, hx = 12, gy = 8, bg = {3, 0.04, -0.05}, bd = {"A", 0.35}, br = {"T2", "A", 0.05}, bk = {12, 1.5, 0.25}, tk = "prem", dv = {11, 11, 0.5}, l2 = true, pad = 12, rs = 6, gap = true, hp = {11, 4, 22}},
    Corner    = {anc = "L", wp = 22, wmin = 96,  hx = 8,  gy = 6, bg = {2, 0.9, 0.14},  br = {"CB", "A", 0.4}, bk = {14, 1.5, 0.1},         pad = 10, rs = 5, gap = true,  hp = {9, 4, 18}},
    Outline   = {anc = "L", wp = 22, wmin = 92,  hx = 6,  gy = 6, bg = {0, 0, 0},       bd = {"A", 0.35}, br = {"L2", "A", 0.25},          pad = 10, rs = 4, gap = true,  hp = {9, 4, 18}},
}
E.CS = CS

--// ---------------------------------------------------------------- model baris kartu (di-cache; hanya dibangun ulang kalau data/setting berubah)
local CARD_DIM, DIST_COL = Color3.fromRGB(176, 190, 210), Color3.fromRGB(170, 185, 205)
local function cutTxt(s, n) return X.clean(X.cut(s, n)) end
function E.cardModel(rec, vm, cfg, dens, style, dist)
    local cm = rec.cm
    if not cm then cm = {t = {}, c = {}, z = {}, w = {}, wt = {}, n = 0} rec.cm = cm end
    local ts = G.TextSize
    local newLayout = style ~= "Holo" and style ~= "Neon" and style ~= "Modern"
    local baseTs = ts
    if M.EspCompact or style == "Compact" then baseTs = max(8, ts - 2) end
    local maxRows = dens >= 3 and 4 or (dens >= 2 and 3 or 1)
    if style == "Compact" then maxRows = min(maxRows, 2) elseif style == "Minimal" then maxRows = min(maxRows, 3) end
    local t, c, z = cm.t, cm.c, cm.z
    local n = 1
    local nm1 = cutTxt(vm.name, dens >= 2 and 30 or 18)
    t[1], c[1], z[1] = nm1, WHITE, baseTs + (newLayout and 0 or 1)
    if dens >= 2 and vm.sub then
        n = n + 1
        t[n], c[n], z[n] = cutTxt(vm.sub, 38), vm.subCol or CARD_DIM, max(8, baseTs - 2)
    end
    if style == "Medical" and vm.hum and cfg.Health then
        n = n + 1
        t[n], c[n], z[n] = string.format("HP %d%%", floor(clamp(vm.hpPct or 0, 0, 1) * 100)), C.Accent, max(8, baseTs - 1)
    end
    local maxLn = dens >= 3 and (dist > 140 and 2 or 4) or (dens >= 2 and 1 or 0)
    local hasDist = false
    if cfg.Distance and newLayout then
        local dtxt = floor(dist) .. "m"
        if cfg.Speed ~= false and dens >= 2 and vm.speedText then dtxt = dtxt .. " | " .. vm.speedText end
        n = n + 1
        t[n], c[n], z[n] = dtxt, DIST_COL, max(8, baseTs - 2)
        hasDist = true
    end
    local lines = vm.lines
    if lines then
        for li = 1, #lines do
            if n >= maxRows + 2 or li > maxLn then break end
            local ln = lines[li]
            local txt = cutTxt(ln[1], 38)
            local dup = false
            for k = 1, n do if t[k] == txt then dup = true break end end
            if not dup then
                n = n + 1
                t[n], c[n], z[n] = txt, ln[2] or CARD_DIM, max(8, baseTs - 1)
            end
        end
    end
    if hasDist then
        local maxTotal = (style == "Compact" and 3) or (style == "Minimal" and 4) or 6
        if n > maxTotal then n = maxTotal end
    end
    if n > 6 then n = 6 end
    local maxW, total = 0, 4
    for i = 1, n do
        local wb, wt = E.measure(rec, i, t[i], z[i])
        cm.w[i], cm.wt[i] = wb, wt
        if wb > maxW then maxW = wb end
        total = total + z[i] + 1
    end
    cm.n, cm.maxW, cm.total, cm.hasDist = n, maxW, total, hasDist
    return cm
end

--// ---------------------------------------------------------------- Layout Engine: anti-tumpuk + batas layar (urut dari yang TERDEKAT; hanya cek rect frame ini)
local function rectHit(l, t, w, h, maxX, maxY)
    if l < 2 then l = 2 elseif l > maxX then l = maxX end
    if t < 2 then t = 2 elseif t > maxY then t = maxY end
    local R = E.rects
    for i = 1, E.nRects do
        local r = R[i]
        if l < r.x + r.w + 2 and l + w + 2 > r.x and t < r.y + r.h + 2 and t + h + 2 > r.y then return true end
    end
    return false
end
function E.place(rec, left, top, w, h)
    if X.B.place == false then return left, top end
    -- [anti-freeze] NaN / tak hingga / ekstrem tidak boleh sampai ke Drawing
    if not (left == left and top == top and w == w and h == h) or abs(left) > 1e5 or abs(top) > 1e5 or w > 3000 or h > 3000 then return 2, 2 end
    local vpX, vpY = E.vpX, E.vpY
    local maxX, maxY = max(2, vpX - w - 2), max(2, vpY - h - 2)
    local offY, offX = rec.rOffY or 0, rec.rOffX or 0
    local tx, ty = rec.tgtX, rec.tgtY
    if M.EspOverlap == false or X.B.ovl == false then
        tx, ty = 0, 0
    elseif tx == nil or (E.frameId + rec.uid) % 3 == 0 then
        tx, ty = 0, 0
        if rectHit(left, top, w, h, maxX, maxY) then
            if (offX ~= 0 or offY ~= 0) and not rectHit(left + offX, top + offY, w, h, maxX, maxY) then
                tx, ty = offX, offY -- posisi sebelumnya masih bebas: tetap di situ (anti goyang)
            else
                local step = max(7, floor(h * 0.62))
                local dir = offY > 0 and 1 or (offY < 0 and -1 or ((top - 2 >= maxY - top) and -1 or 1))
                local found = false
                for i = 1, 3 do
                    local a1 = dir * step * i
                    if not rectHit(left, top + a1, w, h, maxX, maxY) then ty, found = a1, true break end
                    if not rectHit(left, top - a1, w, h, maxX, maxY) then ty, found = -a1, true break end
                end
                if not found then
                    local dx = floor(w * 0.6)
                    if not rectHit(left + dx, top, w, h, maxX, maxY) then tx, found = dx, true
                    elseif not rectHit(left - dx, top, w, h, maxX, maxY) then tx, found = -dx, true end
                end
                if not found then tx, ty = offX, offY end
            end
        end
        rec.tgtX, rec.tgtY = tx, ty
    end
    offY = offY + (ty - offY) * 0.35
    offX = offX + (tx - offX) * 0.35
    if abs(offY - ty) < 0.4 then offY = ty end
    if abs(offX - tx) < 0.4 then offX = tx end
    local lx, ly = clamp(left + offX, 2, maxX), clamp(top + offY, 2, maxY)
    if lx ~= lx or ly ~= ly then lx, ly, offX, offY, rec.tgtX, rec.tgtY = 2, 2, 0, 0, 0, 0 end
    rec.rOffX, rec.rOffY = offX, offY
    local nr = E.nRects
    if nr < 40 then
        nr = nr + 1
        local r = E.rects[nr]
        if not r then r = {} E.rects[nr] = r end
        r.x, r.y, r.w, r.h = lx, ly, w, h
        E.nRects = nr
    end
    return lx, ly
end

--// tampilkan / sembunyikan satu grup tanpa menulis ulang kalau status sama
local function gvis(g, v)
    if g.vis == v then return end
    g.vis = v
    for i = 1, g.n do g[i].Visible = v end
end
E.gvis = gvis
--// tulis warna satu grup hanya kalau berubah
local function gcol(g, col, key)
    if g.col == key then return end
    g.col = key
    for i = 1, g.n do g[i].Color = col end
end
E.gcol = gcol

--// ---------------------------------------------------------------- ESP Renderer
--// Hanya menggambar dari data yang sudah dihitung (vm). Tidak ada Drawing.new, tidak ada FindFirstChild/GetBoundingBox di sini.
--// Properti Drawing hanya ditulis kalau nilainya berubah (kunci signature) -> kamera diam = hampir nol penulisan.
local SX = {-1, 1, -1, 1, -1, 1, -1, 1}
local SY = {-1, -1, 1, 1, -1, -1, 1, 1}
local SZ = {-1, -1, -1, -1, 1, 1, 1, 1}
local OFF_Y = CFrame.new(0, -0.2, 0)
local DARK = Color3.fromRGB(10, 10, 14)
local HP_RED, HP_GRN = Color3.fromRGB(255, 40, 40), Color3.fromRGB(60, 255, 110)
local INFO_COL, TOOL_COL = Color3.fromRGB(215, 215, 225), Color3.fromRGB(255, 220, 120)
local CARD_FALLBACK = Color3.fromRGB(10, 17, 32)
E.OFF_Y = OFF_Y

function E.geom(rec)
    local root = rec.root
    if not root then return nil end
    local k = rec.kind
    if k == "Player" then return root.CFrame * OFF_Y, CHAR_SIZE end
    local rel = rec.boxRel
    if not rel then return nil end
    if k == "NPC" then return root.CFrame * rel, rec.boxSize end
    return rec.key:GetPivot() * rel, rec.boxSize
end

--// 8 sudut box 3D -> layar (angka masuk E.px/E.py/E.pv, tanpa tabel baru). nil kalau semua di belakang kamera.
function E.project8(cf, size)
    local px, py, pv = E.px, E.py, E.pv
    local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
    local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
    local any = false
    local cam = Camera
    for i = 1, 8 do
        local p = cam:WorldToViewportPoint(cf:PointToWorldSpace(V3(SX[i] * hx, SY[i] * hy, SZ[i] * hz)))
        if p.Z > 0 then
            any = true
            local a, b = p.X, p.Y
            px[i], py[i], pv[i] = a, b, true
            if a < x1 then x1 = a end
            if a > x2 then x2 = a end
            if b < y1 then y1 = b end
            if b > y2 then y2 = b end
        else
            pv[i] = false
        end
    end
    if not any then return nil end
    return x1, y1, x2, y2
end
--// kotak tegak 2 titik (kepala-kaki): murah, dipakai Box2D dan entity jauh
function E.projectUpright(pos, hh)
    local cam = Camera
    local tp = cam:WorldToViewportPoint(pos + V3(0, hh, 0))
    local bp = cam:WorldToViewportPoint(pos - V3(0, hh, 0))
    if tp.Z > 0 and bp.Z > 0 then
        local hgt = abs(bp.Y - tp.Y)
        local mx = (tp.X + bp.X) / 2
        return mx - hgt * 0.26, min(tp.Y, bp.Y), mx + hgt * 0.26, max(tp.Y, bp.Y)
    end
    return nil
end

local function want(rec, name, n, on)
    if not on then
        if rec.s[name] then E.relGrp(rec.s, name) end
        return nil
    end
    local g = E.grp(rec, name, n)
    if g and g.fresh then E.fresh = true end
    return g
end
E.want = want

--// panah di tepi layar buat ancaman offscreen
function E.arrow(rec, pos, col, dist, pulse)
    if E.noTri then return false end
    local ga, gt = want(rec, "ar", 1, true), want(rec, "arT", 1, true)
    if not ga or not gt then return false end
    local vpX, vpY = E.vpX, E.vpY
    local rel = E.camCF:PointToObjectSpace(pos)
    local dx, dy = rel.X, rel.Z
    local m = sqrt(dx * dx + dy * dy)
    if m > 1e-3 then dx, dy = dx / m, dy / m else dx, dy = 0, 1 end
    local rad = min(vpX, vpY) * 0.5 - 85
    local cx, cy = vpX / 2 + dx * rad, vpY / 2 + dy * rad
    local qx, qy = -dy, dx
    local tri, tx = ga[1], gt[1]
    if ga.fresh then tri.Filled = true setZ(tri, 4) ga.fresh = false end
    tri.PointA = V2(cx + dx * 17, cy + dy * 17)
    tri.PointB = V2(cx - dx * 8 + qx * 11, cy - dy * 8 + qy * 11)
    tri.PointC = V2(cx - dx * 8 - qx * 11, cy - dy * 8 - qy * 11)
    tri.Color = col:Lerp(WHITE, pulse * 0.5)
    tri.Transparency = 0.7 + 0.3 * pulse
    gvis(ga, true)
    local dk = floor(dist / 2)
    if gt.fresh then tx.Color = WHITE setZ(tx, 4) gt.fresh = false gt.ver = nil end
    if gt.ver ~= dk then gt.ver = dk tx.Text = "[" .. floor(dist) .. "m]" tx.Size = G.TextSize - 2 end
    tx.Position = V2(cx - dx * 26, cy - dy * 26 - 6)
    gvis(gt, true)
    return true
end

--// garis penghubung kartu -> kotak target (independen: cfg.Connect). Tidak digambar bila kartu menempel / ekstrem.
function E.connect(rec, left, top, cw, ch, x1, y1, x2, y2, col)
    local g = want(rec, "cld", 1, true)
    if not g then return end
    local tcx, tcy = left + cw / 2, top + ch / 2
    local ax, ay = clamp(tcx, x1, x2), clamp(tcy, y1, y2)
    local bx, by = clamp(ax, left, left + cw), clamp(ay, top, top + ch)
    local dx, dy = ax - bx, ay - by
    local len2 = dx * dx + dy * dy
    if not (len2 == len2) or len2 <= 16 or len2 > 62500 or ax < -20 or ax > E.vpX + 20 or ay < -20 or ay > E.vpY + 20 then
        gvis(g, false)
        return
    end
    local l = g[1]
    if g.fresh then l.Thickness = 1 l.Transparency = 0.7 setZ(l, 1) g.fresh = false end
    l.From = V2(bx, by)
    l.To = V2(ax, ay)
    l.Color = col
    gvis(g, true)
end

--// ----- tulis kartu desain generik (12 desain data-driven)
local CARD_NAMES = {"cbg", "cbd", "cbr", "ctx", "cdv", "cl2", "cbk", "ctk", "csc", "cdt", "hdr", "dia"}
local function bracketPts(g, left, top, w, h, len, col, thick, tr)
    local r, b = left + w, top + h
    for i = 1, 8 do
        local l = g[i]
        local fx, fy, tx, ty
        if i == 1 then fx, fy, tx, ty = left, top, left + len, top
        elseif i == 2 then fx, fy, tx, ty = left, top, left, top + len
        elseif i == 3 then fx, fy, tx, ty = r, top, r - len, top
        elseif i == 4 then fx, fy, tx, ty = r, top, r, top + len
        elseif i == 5 then fx, fy, tx, ty = left, b, left + len, b
        elseif i == 6 then fx, fy, tx, ty = left, b, left, b - len
        elseif i == 7 then fx, fy, tx, ty = r, b, r - len, b
        else fx, fy, tx, ty = r, b, r, b - len end
        l.From = V2(fx, fy) l.To = V2(tx, ty) l.Color = col l.Thickness = thick l.Transparency = tr
    end
end
local function tick(l, fx, fy, tx, ty, col, tr, th)
    l.From = V2(fx, fy) l.To = V2(tx, ty) l.Color = col l.Transparency = tr l.Thickness = th
end

function E.cardGeneric(rec, cm, spec, x1, y1, x2, y2, cx, bcol, bkey, cardT, hpOn)
    local vpX, vpY = E.vpX, E.vpY
    local n, total, t, c, z = cm.n, cm.total, cm.t, cm.c, cm.z
    local hpSpace = hpOn and 5 or 0
    local cw = max(cm.maxW + spec.wp, spec.wmin)
    local cardH = spec.hxHp and (total + (hpOn and spec.hxHp or spec.hx)) or (total + hpSpace + spec.hx)
    local anc, left, top = spec.anc, nil, nil
    local maxL = max(4, vpX - cw - 4)
    if anc == "L" then left = clamp(x1, 4, maxL)
    elseif anc == "C" then left = clamp(cx - cw / 2, 4, maxL)
    else
        local px = x2 + spec.sg
        if px + cw > vpX - 4 then px = x1 - spec.sg - cw end
        left = clamp(px, 4, maxL)
    end
    if anc == "S" then top = clamp(y1, 2, max(2, vpY - cardH - 2))
    elseif spec.tt then top = max(2, y1 - spec.gy - total)
    else top = max(2, y1 - spec.gy - cardH) end
    left, top = E.place(rec, left, top, cw, cardH)
    left, top = floor(left + 0.5), floor(top + 0.5)
    rec.cardL, rec.cardT, rec.cardW, rec.cardH = left, top, cw, cardH
    rec.hpU = hpOn
    if hpOn then local hp = spec.hp rec.hux, rec.huy, rec.huw = left + hp[1], top + cardH - hp[2], cw - hp[3] end

    E.fresh = false
    local s = rec.s
    local bgm, bd, br = spec.bg, spec.bd, spec.br
    local gbg = want(rec, "cbg", 1, bgm[1] ~= 0)
    local gbd = want(rec, "cbd", 1, bd ~= nil)
    local gbr = want(rec, "cbr", 1, br ~= nil)
    local gtx = want(rec, "ctx", n, true)
    local gdv = want(rec, "cdv", 1, spec.dv ~= nil and n > 1)
    local gl2 = want(rec, "cl2", 1, spec.l2 == true and n > 2)
    local gbk = want(rec, "cbk", 8, spec.bk ~= nil)
    local tk = spec.tk
    local gtk = want(rec, "ctk", (tk == "cyber" and 4) or (tk == "tact" or tk == "glass") and 3 or 2, tk ~= nil)
    local gsc = want(rec, "csc", 1, spec.scan ~= nil)
    local gdt = want(rec, "cdt", 1, spec.dot ~= nil)
    if not gtx or (bgm[1] ~= 0 and not gbg) then rec.cardKey = nil return false end
    local complete = (not bd or gbd) and (not br or gbr) and (not spec.dv or n <= 1 or gdv) and (not spec.bk or gbk)
        and (not tk or gtk) and (not spec.scan or gsc) and (not spec.dot or gdt) and (not (spec.l2 and n > 2) or gl2)

    local key = E.mix(E.mix(E.sig4(left, top, floor(cw), floor(cardH)), bkey), cm.ver)
    if not E.fresh and rec.cardKey == key then return true end
    rec.cardKey = complete and key or nil
    local acc = C.Accent
    if gbg then
        local mode, lim, add = bgm[1], bgm[2], bgm[3]
        local tr = cardT + add
        if mode == 2 then tr = min(lim, tr) elseif mode == 3 then tr = max(lim, tr) end
        local o = gbg[1]
        o.Filled = true o.Color = E.cardC o.Transparency = tr o.Position = V2(left, top) o.Size = V2(cw, cardH) setZ(o, 2) o.Visible = true
    end
    if gbd then
        local o = gbd[1]
        o.Filled = false o.Thickness = 1 o.Color = bd[1] == "A" and acc or C.Border o.Transparency = bd[2]
        o.Position = V2(left, top) o.Size = V2(cw, cardH) setZ(o, 3) o.Visible = true
    end
    if gbr then
        local o, kd = gbr[1], br[1]
        local bx, by, bw, bh = left, top, 3, cardH
        if kd == "T2" then bw, bh = cw, 2
        elseif kd == "T2i" then bx, bw, bh = left + 1, cw - 2, 2
        elseif kd == "B1" then by, bw, bh = top + cardH - 1, cw, 1
        elseif kd == "L2" then bw = 2
        elseif kd == "CB" then bx, by, bw, bh = left + cw / 2 - 8, top + cardH - 1, 16, 1
        elseif kd == "NP" then bx, by, bw, bh = left + 4, top + z[1] + 2, max(8, cw - 8), 1 end
        o.Filled = true o.Color = br[2] == "B" and bcol or acc o.Transparency = br[3]
        o.Position = V2(bx, by) o.Size = V2(bw, bh) setZ(o, 3) o.Visible = true
    end
    if gtx.ver ~= cm.ver or gtx.fresh then
        gtx.ver = cm.ver
        for i = 1, n do
            local o = gtx[i]
            o.Text = t[i] o.Size = z[i] o.Color = c[i] setZ(o, 4)
        end
    end
    do
        local yy, pad = top + spec.rs, left + spec.pad
        for i = 1, n do
            local o = gtx[i]
            o.Position = V2(pad, yy)
            o.Visible = true
            yy = yy + z[i] + 1
            if spec.gap and i == 1 and n > 1 then yy = yy + 3 end
        end
    end
    if gdv then
        local dv, o = spec.dv, gdv[1]
        local y = top + spec.rs + z[1] + 2
        o.From = V2(left + dv[1], y) o.To = V2(left + cw - dv[2], y) o.Color = acc o.Transparency = dv[3] o.Thickness = 1 setZ(o, 4) o.Visible = true
    end
    if gl2 then
        local o, y = gl2[1], top + cardH - hpSpace - 8
        o.From = V2(left + 11, y) o.To = V2(left + cw - 11, y) o.Color = C.Border o.Transparency = 0.55 o.Thickness = 1 o.Visible = true
    end
    if gbk then
        local bk = spec.bk
        bracketPts(gbk, left, top, cw, cardH, bk[1], acc, bk[2], bk[3])
        gvis(gbk, true)
    end
    if gtk then
        if tk == "glass" then
            for i = 1, 3 do tick(gtk[i], left + cw - 10 - i * 3, top + 3, left + cw - 8 - i * 3, top + 3, acc, 0.45, 1) end
        elseif tk == "tact" then
            for i = 1, 3 do
                local ty = top + 7 + (cardH - 16) * (i / 4)
                tick(gtk[i], left + cw - 7, ty, left + cw - (i % 2 == 0 and 3 or 4), ty, acc, 0.55, 1)
            end
        elseif tk == "cyber" then
            for i = 1, 4 do
                local ty = top + 8 + i * 4
                tick(gtk[i], left + cw - 6, ty, left + cw - (i % 2 == 0 and 8 or 10), ty, acc, 0.35, 1)
            end
        elseif tk == "med" then
            local cxm, cym = left + 13, top + 11
            tick(gtk[1], cxm, cym - 5, cxm, cym + 5, acc, 0.05, 1.5)
            tick(gtk[2], cxm - 5, cym, cxm + 5, cym, acc, 0.05, 1.5)
        else -- prem
            for i = 1, 2 do
                local ty = top + 8 + i * 5
                tick(gtk[i], left + cw - 9, ty, left + cw - 15, ty, acc, 0.3, 1)
            end
        end
        gvis(gtk, true)
    end
    if gsc then
        local o, y = gsc[1], top + cardH * spec.scan[1]
        o.From = V2(left + 6, y) o.To = V2(left + cw - 6, y) o.Color = acc o.Transparency = spec.scan[2] o.Thickness = 1 o.Visible = true
    end
    if gdt then
        local d, o = spec.dot, gdt[1]
        o.Filled = true o.NumSides = 10 o.Position = V2(left + d[1], top + d[2]) o.Radius = d[3] o.Color = acc o.Transparency = d[4] o.Visible = true
    end
    for i = 1, #CARD_NAMES do local g = s[CARD_NAMES[i]] if g then g.fresh = false end end
    return true
end

--// ----- HOLO: panel di samping kotak + garis penghubung + strip aksen
function E.cardHolo(rec, cm, x1, y1, x2, y2, bcol, bkey, cardT, hpOn)
    local vpX, vpY = E.vpX, E.vpY
    local n, total, t, c, z = cm.n, cm.total, cm.t, cm.c, cm.z
    local cw = max(cm.maxW + 22, 116)
    local px, side = x2 + 18, 1
    if px + cw > vpX - 4 then px, side = x1 - 18 - cw, -1 end
    local top = clamp(y1, 2, max(2, vpY - total - 6))
    px, top = E.place(rec, px, top, cw, total + 4)
    px, top = floor(px + 0.5), floor(top + 0.5)
    rec.hpU = false
    local hh = total + 4
    do -- tinggi akhir panel (sama dgn perhitungan lama: tambahan pemisah 3px)
        local yy = top + 5
        for i = 1, n do yy = yy + z[i] + 1 if i == 1 and n > 1 then yy = yy + 3 end end
        hh = yy - top + 2
    end
    rec.cardL, rec.cardT, rec.cardW, rec.cardH = px, top, cw, hh
    E.fresh = false
    local gbg, gbd, gbr = want(rec, "cbg", 1, true), want(rec, "cbd", 1, true), want(rec, "cbr", 1, true)
    local gtx, gdv, gld = want(rec, "ctx", n, true), want(rec, "cdv", 1, n > 1), want(rec, "cld", 1, true)
    if not (gbg and gbd and gbr and gtx and gld) then rec.cardKey = nil return false end
    local key = E.mix(E.mix(E.sig4(px, top, floor(cw), floor(hh)), bkey), E.mix(cm.ver, floor(clamp(y1 + 10, top + 2, top + total))))
    if not E.fresh and rec.cardKey == key then return true end
    rec.cardKey = key
    local acc = C.Accent
    local o = gbg[1]
    o.Filled = true o.Color = E.cardC o.Transparency = cardT o.Position = V2(px, top) o.Size = V2(cw, hh) setZ(o, 2) o.Visible = true
    o = gbd[1]
    o.Filled = false o.Thickness = 1 o.Color = bcol o.Transparency = 0.85 o.Position = V2(px, top) o.Size = V2(cw, hh) setZ(o, 3) o.Visible = true
    o = gbr[1]
    o.Filled = true o.Color = bcol o.Transparency = 1 o.Position = V2(px, top) o.Size = V2(cw, 2) setZ(o, 3) o.Visible = true
    local ly = clamp(y1 + 10, top + 2, top + total)
    o = gld[1]
    o.From = V2(side == 1 and x2 or x1, ly) o.To = V2(side == 1 and px or px + cw, ly) o.Color = bcol o.Transparency = 0.8 o.Thickness = 1 setZ(o, 1) o.Visible = true
    if gtx.ver ~= cm.ver or gtx.fresh then
        gtx.ver = cm.ver
        for i = 1, n do o = gtx[i] o.Text = t[i] o.Size = z[i] o.Color = c[i] setZ(o, 4) end
    end
    local yy = top + 5
    for i = 1, n do
        gtx[i].Position = V2(px + 9, yy) gtx[i].Visible = true
        yy = yy + z[i] + 1
        if i == 1 and n > 1 then
            if gdv then
                o = gdv[1]
                o.From = V2(px + 8, yy + 1) o.To = V2(px + cw - 6, yy + 1) o.Color = acc o.Transparency = 0.7 o.Thickness = 1 setZ(o, 4) o.Visible = true
            end
            yy = yy + 3
        end
    end
    for _, nm in ipairs(CARD_NAMES) do local g = rec.s[nm] if g then g.fresh = false end end
    rec.s.cld.fresh = false
    return true
end

--// ----- NEON: callout diagonal + chip nama miring
function E.cardNeon(rec, cm, x1, y1, x2, y2, bcol, bkey, cardT, hpOn)
    if E.noQuad then return false end
    local vpX = E.vpX
    local n, total, t, c, z = cm.n, cm.total, cm.t, cm.c, cm.z
    local nameW = cm.wt[1] or 40
    local hh = z[1] + 5
    local maxW = cm.maxW
    local tagW = max(maxW + 16, nameW + 30)
    local dirx, ax = 1, x2
    if x2 + 18 + tagW > vpX - 4 then dirx, ax = -1, x1 end
    local ly = max(hh + 6, y1 - 16)
    local sx = ax + dirx * 18
    local ex2 = sx + dirx * tagW
    local left = min(sx, ex2)
    local hpH = hpOn and 9 or 0
    local nl, nly = E.place(rec, left, ly, tagW, total + hpH + 4)
    nl, nly = floor(nl + 0.5), floor(nly + 0.5)
    local ox, oy = nl - left, nly - ly
    left, ly = nl, nly
    sx, ex2 = sx + ox, ex2 + ox
    rec.cardL, rec.cardT, rec.cardW, rec.cardH = left, ly, tagW, total + hpH + 4
    if hpH > 0 then rec.hpU, rec.hux, rec.huy, rec.huw = true, left, ly + 5, tagW else rec.hpU = false end
    E.fresh = false
    local gl, gl2 = want(rec, "cld", 1, true), want(rec, "cl2", 1, true)
    local ghd, gdi = want(rec, "hdr", 1, true), want(rec, "dia", 1, true)
    local gtx = want(rec, "ctx", n, true)
    local gbg, gbr = want(rec, "cbg", 1, n > 1), want(rec, "cbr", 1, n > 1)
    if not (gl and gl2 and ghd and gdi and gtx) then rec.cardKey = nil return false end
    local key = E.mix(E.mix(E.sig4(left, ly, floor(tagW), floor(ax)), bkey), E.mix(cm.ver, floor(y1) * 3 + dirx))
    if not E.fresh and rec.cardKey == key then return true end
    rec.cardKey = key
    local o = gl[1]
    o.From = V2(ax, y1) o.To = V2(sx, ly) o.Color = bcol o.Transparency = 0.95 o.Thickness = 1.5 setZ(o, 1) o.Visible = true
    o = gl2[1]
    o.From = V2(sx, ly) o.To = V2(ex2, ly) o.Color = bcol o.Transparency = 0.95 o.Thickness = 1.5 setZ(o, 1) o.Visible = true
    local cwid = nameW + 18
    local chipL = dirx == 1 and sx or (sx - cwid)
    o = ghd[1]
    o.Filled = true
    o.PointA = V2(chipL, ly - hh) o.PointB = V2(chipL + cwid, ly - hh) o.PointC = V2(chipL + cwid, ly - 1) o.PointD = V2(chipL, ly - 1)
    o.Color = bcol o.Transparency = 1 setZ(o, 3) o.Visible = true
    o = gdi[1]
    o.Filled = true
    o.PointA = V2(ax, y1 - 4) o.PointB = V2(ax + 4, y1) o.PointC = V2(ax, y1 + 4) o.PointD = V2(ax - 4, y1)
    o.Color = bcol o.Transparency = 1 setZ(o, 3) o.Visible = true
    if gtx.ver ~= cm.ver or gtx.fresh then
        gtx.ver = cm.ver
        for i = 1, n do o = gtx[i] o.Text = t[i] o.Size = z[i] o.Color = (i == 1) and DARK or c[i] setZ(o, 4) end
    end
    gtx[1].Position = V2(chipL + 9, ly - hh + 2) gtx[1].Visible = true
    if n > 1 and gbg and gbr then
        local bodyH = total - 4 - z[1] - 1 + 4 + hpH
        o = gbg[1]
        o.Filled = true o.Color = E.cardC o.Transparency = cardT o.Position = V2(left, ly + 2) o.Size = V2(tagW, bodyH) setZ(o, 2) o.Visible = true
        o = gbr[1]
        o.Filled = true o.Color = bcol o.Transparency = 1 o.Position = V2(dirx == 1 and left or (left + tagW - 2), ly + 2) o.Size = V2(2, bodyH) setZ(o, 3) o.Visible = true
        local yy = ly + 5 + hpH
        for i = 2, n do gtx[i].Position = V2(left + 9, yy) gtx[i].Visible = true yy = yy + z[i] + 1 end
    end
    for _, nm in ipairs(CARD_NAMES) do local g = rec.s[nm] if g then g.fresh = false end end
    rec.s.cld.fresh = false
    return true
end

--// ----- tulang karakter: 15 titik diproyeksikan sekali per frame (bukan 28 FindFirstChild + 28 proyeksi)
function E.buildBones(rec, model)
    local bones = model:FindFirstChild("UpperTorso") and R15 or R6
    local parts, bi, nameIdx, np = {}, {}, {}, 0
    for i = 1, #bones do
        local pr = bones[i]
        local a, b = pr[1], pr[2]
        if not nameIdx[a] then np = np + 1 nameIdx[a] = np parts[np] = model:FindFirstChild(a) or false end
        if not nameIdx[b] then np = np + 1 nameIdx[b] = np parts[np] = model:FindFirstChild(b) or false end
        bi[#bi + 1] = nameIdx[a]
        bi[#bi + 1] = nameIdx[b]
    end
    rec.parts, rec.bi, rec.nParts, rec.boneModel, rec.boneT = parts, bi, np, model, E.now
end
local SKX, SKY, SKV = {}, {}, {}
local function drawSkeleton(rec, bcol, bkey)
    local g = want(rec, "sk", 14, true)
    if not g then return end
    local parts, bi, np = rec.parts, rec.bi, rec.nParts
    if not parts then gvis(g, false) return end
    local cam = Camera
    local sg = 0
    for j = 1, np do
        local part = parts[j]
        if part then
            local p, vis = cam:WorldToViewportPoint(part.Position)
            SKX[j], SKY[j], SKV[j] = p.X, p.Y, vis
            sg = E.mix(sg, vis and (floor(p.X) * 4099 + floor(p.Y)) or 5)
        else
            SKV[j] = false
        end
    end
    sg = E.mix(sg, bkey)
    if not g.fresh and g.sig == sg then return end
    g.sig = sg
    g.fresh = false
    for i = 1, 14 do
        local l = g[i]
        local a, b = bi[i * 2 - 1], bi[i * 2]
        if a and b and SKV[a] and SKV[b] then
            l.From = V2(SKX[a], SKY[a]) l.To = V2(SKX[b], SKY[b]) l.Color = bcol l.Thickness = 1 l.Visible = true
        else
            l.Visible = false
        end
    end
    g.vis = true
end

--// ----- pill teks di bawah kotak (jarak / senjata), dipakai bila info tidak ada di dalam kartu
local function pill(rec, nT, nB, text, size, color, cx, below, plain, vmver, force)
    local gT = rec.s[nT]
    local gB = rec.s[nB]
    if not gT then return below end
    local o = gT[1]
    if gT.fresh or force or gT.ver ~= vmver then
        gT.ver = vmver
        gT.fresh = false
        local wb, wt = E.measure(rec, nT, text, size)
        gT.wb, gT.wt = wb, wt
        o.Text = text o.Size = size o.Color = color setZ(o, 4)
    end
    o.Position = V2(cx - gT.wt / 2, below)
    o.Visible = true
    gT.vis = true
    if gB then
        local b = gB[1]
        if gB.fresh then
            b.Filled = true b.Color = E.cardC b.Transparency = min(0.95, E.cardT + 0.06) setZ(b, 2)
            gB.fresh = false
        end
        b.Position = V2(cx - gT.wb / 2 - 4, below - 1)
        b.Size = V2(gT.wb + 8, size + 3)
        b.Visible = true
    end
    return below + size + 4
end

local CARD_REL = {"cbg", "cbd", "cbr", "ctx", "cdv", "cl2", "cbk", "ctk", "csc", "cdt", "hdr", "dia", "cld"}

--// ================= RENDER SATU ENTITY =================
--// rank = urutan jarak (1 = terdekat); entity di luar E.fullCards otomatis memakai label ringan (bukan kartu penuh)
function E.renderRec(rec, rank)
    local vm, cfg = rec.vm, rec.cfg
    local cf, size = E.geom(rec)
    if not cf then return false end
    local now, q = E.now, E.quality
    local pos = cf.Position
    local px0, py0, pz0 = pos.X, pos.Y, pos.Z
    if not (px0 == px0 and py0 == py0 and pz0 == pz0) then return false end
    rec.px, rec.py, rec.pz = px0, py0, pz0
    local dist = (E.camPos - pos).Magnitude
    local isChar = rec.isChar
    local thr = vm.threat or 0
    local pulse = 0
    if cfg.Pulse ~= false and thr > 0 then pulse = 0.5 + 0.5 * math.sin(now * (thr >= 2 and 14 or 7)) end

    --// 1) proyeksi
    local x1, y1, x2, y2, have8
    if cfg.Box3D or not isChar or (cfg.Corner and not cfg.Box2D and dist < 140 and q >= 2) then
        x1, y1, x2, y2 = E.project8(cf, size)
        have8 = x1 ~= nil
        if have8 and cfg.Box2D and isChar then
            local a, b, c, d = E.projectUpright(pos, size.Y / 2)
            if a then x1, y1, x2, y2 = a, b, c, d end
        end
    else
        x1, y1, x2, y2 = E.projectUpright(pos, size.Y / 2)
    end
    local vpX, vpY = E.vpX, E.vpY
    if not x1 or not (x1 == x1 and y1 == y1 and x2 == x2 and y2 == y2) or x2 < 0 or x1 > vpX or y2 < 0 or y1 > vpY then
        --// offscreen: badan dilepas, panah (kalau ancaman) saja yang digambar
        local wantArrow = cfg.Arrow ~= false and vm.arrow and dist <= G.ArrowRange
        if rec.hasSlot and not rec.arrowOnly then E.relAll(rec) end
        if wantArrow and E.arrow(rec, pos, vm.cham or E.rainbow or vm.col, dist, pulse) then
            rec.shown, rec.arrowOnly = true, true
            return true
        end
        if rec.hasSlot then E.relAll(rec) end
        return false
    end
    if rec.arrowOnly then E.relGrp(rec.s, "ar") E.relGrp(rec.s, "arT") rec.arrowOnly = false end
    x1, y1, x2, y2 = floor(x1 + 0.5), floor(y1 + 0.5), floor(x2 + 0.5), floor(y2 + 0.5)
    local w, h = x2 - x1, y2 - y1
    if w > 20000 or h > 20000 then return false end
    rec.shown = true
    local cx = (x1 + x2) / 2
    local ts = G.TextSize
    local th = G.Thickness + (dist < 45 and 1 or 0)
    local col = E.rainbow or vm.col
    local bcol = pulse > 0 and col:Lerp(WHITE, pulse * 0.55) or col
    local bkey = pk(bcol)
    local thk = floor(th * 4)
    local s = rec.s

    --// 2) kotak: Box3D / Box2D / Corner / Fill  (masing-masing independen)
    local g3 = want(rec, "b3", 12, (cfg.Box3D and have8) and true or false)
    if g3 then
        local px, py, pv = E.px, E.py, E.pv
        local sg = 0
        for i = 1, 8 do sg = E.mix(sg, pv[i] and (floor(px[i]) * 4099 + floor(py[i])) or 7) end
        local k = E.mix(sg, E.mix(bkey, thk))
        if g3.fresh or g3.sig ~= k then
            g3.sig, g3.fresh, g3.vis = k, false, true
            local EA = X.EDGE_ALPHA
            for i = 1, 12 do
                local e = EDGES[i]
                local a, b = e[1], e[2]
                local l = g3[i]
                if pv[a] and pv[b] then
                    l.From = V2(px[a], py[a]) l.To = V2(px[b], py[b]) l.Color = bcol l.Thickness = th l.Transparency = EA[i] l.Visible = true
                else
                    l.Visible = false
                end
            end
        end
    end
    local gb2 = want(rec, "b2", 2, cfg.Box2D and true or false)
    if gb2 then
        local outOn = cfg.Outline ~= false
        local k = E.mix(E.sig4(x1, y1, w, h), E.mix(bkey, thk * 2 + (outOn and 1 or 0)))
        if gb2.fresh or gb2.sig ~= k then
            local ob, bx = gb2[1], gb2[2]
            if gb2.fresh then
                ob.Filled = false ob.Color = BLACK setZ(ob, 1)
                bx.Filled = false bx.Transparency = 1 setZ(bx, 2)
                gb2.fresh = false
            end
            gb2.sig, gb2.vis = k, true
            ob.Position = V2(x1, y1) ob.Size = V2(w, h) ob.Thickness = th + 2 ob.Visible = outOn
            bx.Position = V2(x1, y1) bx.Size = V2(w, h) bx.Color = bcol bx.Thickness = th bx.Visible = true
        end
    end
    local gco = want(rec, "cor", 8, (cfg.Corner and not cfg.Box2D) and true or false)
    if gco then
        local k = E.mix(E.sig4(x1, y1, w, h), E.mix(bkey, thk + (cfg.Holo and 1 or 0)))
        if gco.fresh or gco.sig ~= k then
            gco.sig, gco.fresh, gco.vis = k, false, true
            local cl = cfg.Holo and clamp(min(w, h) * 0.2, 4, 22) or clamp(min(w, h) * 0.28, 4, 32)
            bracketPts(gco, x1, y1, w, h, cl, bcol, th + 0.5, 1)
            for i = 1, 8 do gco[i].Visible = true end
        end
    end
    local fillOn = cfg.Fill or (pulse > 0 and thr >= 2)
    local gf = want(rec, "fill", 1, fillOn and true or false)
    if gf then
        local k = E.mix(E.sig4(x1, y1, w, h), E.mix(pk(col), floor(pulse * 100)))
        if gf.fresh or gf.sig ~= k then
            gf.sig, gf.fresh, gf.vis = k, false, true
            local o = gf[1]
            o.Filled = true o.Position = V2(x1, y1) o.Size = V2(w, h) o.Color = col
            o.Transparency = cfg.Fill and (cfg.FillAlpha or 0.25) or (0.08 + 0.22 * pulse)
            o.Visible = true
        end
    end

    --// 3) kartu / label nama
    local cardStyle = cfg.CardStyle or cfg.Style or "Modern"
    if not X.CARD_STYLE_SET[cardStyle] then cardStyle = "Modern" end
    local plain = cfg.Plain and true or false
    if plain then cardStyle = "Biasa" end
    local useCard = (cfg.Name and vm.name and cfg.Card and not plain and cardStyle ~= "Biasa" and rank <= E.fullCards) and true or false
    if useCard and cardStyle == "Neon" and E.noQuad then cardStyle = "Modern" end
    local styleKey = useCard and cardStyle or false
    if rec.cardStyle ~= styleKey then
        for i = 1, #CARD_REL do if s[CARD_REL[i]] then E.relGrp(s, CARD_REL[i]) end end
        for _, nm in ipairs({"nmT", "nmB"}) do if s[nm] then E.relGrp(s, nm) end end
        rec.cardStyle, rec.cardKey, rec.cmSig = styleKey, nil, nil
    end

    --// density & prioritas informasi (Name > Health > Distance > status tambahan)
    local mode = M.EspMode or "Balanced"
    local dens = 3
    if M.EspDetail ~= false then
        if dist > 230 then dens = 1 elseif dist > 115 then dens = 2 end
    end
    if mode == "Minimal" then dens = min(dens, 1) elseif mode == "Balanced" then dens = min(dens, 2) end
    if M.EspCompact then dens = min(dens, 1) end
    if M.EspSmart ~= false then
        local loadNow = E.loadPrev
        local cap = max(3, floor((tonumber(M.EspDensity) or 65) * 0.30))
        if loadNow > cap then dens = 1 elseif loadNow > cap * 0.65 then dens = min(dens, 2) end
        local maxCards = tonumber(M.EspMaxCards) or 0
        if maxCards > 0 and loadNow > maxCards then dens = 1 end
    end
    if q <= 1 then dens = min(dens, 2) end
    if q <= 0 then dens = 1 end

    local hpOn = (cfg.Health and vm.hum) and true or false
    local hasDist, placed = false, false
    rec.hpU = false
    local cm
    if useCard then
        E.st.cards = E.st.cards + 1
        local cmSig = E.mix(E.mix(E.mix(vm.ver, dens), E.mix(E.cardSig, styleKey == "Medical" and E.accSig or 0)), floor(dist / 3))
        if rec.cmSig ~= cmSig then
            rec.cmSig = cmSig
            cm = E.cardModel(rec, vm, cfg, dens, cardStyle, dist)
            E.cmVer = E.cmVer + 1
            cm.ver = E.cmVer
        else
            cm = rec.cm
        end
        hasDist = cm.hasDist
        local ok
        if cardStyle == "Holo" then ok = E.cardHolo(rec, cm, x1, y1, x2, y2, bcol, bkey, E.cardT, hpOn)
        elseif cardStyle == "Neon" then ok = E.cardNeon(rec, cm, x1, y1, x2, y2, bcol, bkey, E.cardT, hpOn)
        else ok = E.cardGeneric(rec, cm, CS[cardStyle] or CS.Modern, x1, y1, x2, y2, cx, bcol, bkey, E.cardT, hpOn) end
        placed = ok and cardStyle ~= "Holo" and cardStyle ~= "Neon"
    elseif cfg.Name then
        local gT = want(rec, "nmT", 1, true)
        local gB = want(rec, "nmB", 1, not plain)
        if gT then
            local o = gT[1]
            if gT.fresh or gT.ver ~= vm.ver or gT.ts ~= ts then
                gT.ver, gT.ts, gT.fresh = vm.ver, ts, false
                local txt = X.clean(X.cut(vm.flat or vm.name or "?", 46))
                local wb, wt = E.measure(rec, "nm", txt, ts)
                gT.wb, gT.wt = wb, wt
                o.Text = txt o.Size = ts o.Color = WHITE setZ(o, 4)
                gT.sig = nil
            end
            local nw = gT.wb
            local bl, bt, bw, bh = cx - nw / 2 - 4, y1 - ts - 6, nw + 8, ts + 3
            local nl, nt = bl, bt
            if X.B.name ~= false then nl, nt = E.place(rec, bl, bt, bw, bh) end
            nl, nt = floor(nl + 0.5), floor(nt + 0.5)
            local k = E.mix(E.sig4(nl, nt, floor(bw), floor(cx)), plain and 1 or 2)
            if gT.sig ~= k then
                gT.sig = k
                o.Position = V2(cx - gT.wt / 2 + (nl - bl), y1 - ts - 5 + (nt - bt))
                o.Visible = true
                if gB then
                    local b = gB[1]
                    b.Filled = true b.Color = E.cardC b.Transparency = min(0.95, E.cardT + 0.06) setZ(b, 2)
                    b.Position = V2(nl, nt) b.Size = V2(bw, bh) b.Visible = true
                    gB.fresh = false
                end
            end
            rec.cardL, rec.cardT, rec.cardW, rec.cardH = nl, nt, bw, bh
            placed = true
        end
    else
        if s.nmT then E.relGrp(s, "nmT") end
        if s.nmB then E.relGrp(s, "nmB") end
    end
    --// garis penghubung (independen: cfg.Connect)
    if placed and cfg.Connect ~= false and X.B.place ~= false and X.B.conn ~= false and q >= 1 then
        E.connect(rec, rec.cardL, rec.cardT, rec.cardW, rec.cardH, x1, y1, x2, y2, bcol)
    elseif cardStyle ~= "Holo" and cardStyle ~= "Neon" or not useCard then
        if s.cld then E.relGrp(s, "cld") end
    end

    --// 4) pill di bawah kotak: jarak + senjata
    local below = y2 + 3
    local showDist = cfg.Distance and not hasDist and dens >= 1
    local gI = want(rec, "ifT", 1, showDist and true or false)
    want(rec, "ifB", 1, (showDist and not plain) and true or false)
    if gI then
        local dk = floor(dist)
        local force = false
        if gI.fresh or gI.dk ~= dk and now - (gI.tt or 0) > 0.15 then
            gI.dk, gI.tt, force = dk, now, true
            local txt = dk .. "m"
            if cfg.Speed ~= false and dens >= 2 and vm.speedText then txt = txt .. "  |  " .. vm.speedText end
            gI.txt = txt
        end
        below = pill(rec, "ifT", "ifB", gI.txt or "", ts - 1, INFO_COL, cx, below, plain, vm.ver, force)
    end
    local wt = vm.weapon
    local showTool = (cfg.Tool and wt and dens >= 2 and not M.EspCompact) and true or false
    local gTl = want(rec, "tlT", 1, showTool)
    want(rec, "tlB", 1, (showTool and not plain) and true or false)
    if gTl then
        below = pill(rec, "tlT", "tlB", X.clean(X.cut(wt, 46)), ts - 1, vm.weaponCol or TOOL_COL, cx, below, plain, vm.ver, false)
    end

    --// 5) health bar (di bawah kartu / rusuk box 3D / sisi kiri kotak)
    local ghp = want(rec, "hp", 2, hpOn)
    local ghpT = want(rec, "hpt", 1, hpOn and cfg.HealthText and true or false)
    if ghp then
        local pct = clamp(vm.hpPct or 0, 0, 1)
        local bgF, bgT, fgF, fgT, tX, tY, shiftTxt
        if rec.hpU then
            local ux, uy, uw = rec.hux, rec.huy, rec.huw
            bgF, bgT = V2(ux + 8, uy), V2(ux + uw - 8, uy)
            fgF, fgT = V2(ux + 9, uy), V2(ux + 9 + (uw - 18) * pct, uy)
            tX, tY, shiftTxt = ux + uw - 8, uy - 5, 0
        else
            local ea, eb
            if cfg.Box3D and not cfg.Box2D and have8 then
                local bestX
                local px, py, pv = E.px, E.py, E.pv
                for vi = 1, 6 do
                    if vi == 1 or vi == 2 or vi == 5 or vi == 6 then
                        if pv[vi] and pv[vi + 2] then
                            local mx = (px[vi] + px[vi + 2]) / 2
                            if not bestX or mx < bestX then bestX, ea, eb = mx, vi, vi + 2 end
                        end
                    end
                end
                if ea then
                    local ax, ay, bx, by = px[ea], py[ea], px[eb], py[eb]
                    if ay < by then ax, ay, bx, by = bx, by, ax, ay end
                    ax, bx = ax - 5, bx - 5
                    bgF, bgT = V2(ax, ay), V2(bx, by)
                    fgF, fgT = V2(ax, ay), V2(ax + (bx - ax) * pct, ay + (by - ay) * pct)
                    tX, tY, shiftTxt = bx, by, 5
                end
            end
            if not ea then
                local bx = x1 - 4
                bgF, bgT = V2(bx, y2 + 1.5), V2(bx, y1 - 1.5)
                fgF, fgT = V2(bx, y2), V2(bx, y2 - h * pct)
                tX, tY, shiftTxt = bx, y1 + h * (1 - pct), 5
            end
        end
        local k = E.mix(E.mix(E.sig4(floor(bgF.X), floor(bgF.Y), floor(bgT.X), floor(bgT.Y)), floor(pct * 200)), rec.hpU and 1 or 2)
        if ghp.fresh or ghp.sig ~= k then
            ghp.sig, ghp.vis = k, true
            local bg, fg = ghp[1], ghp[2]
            if ghp.fresh then bg.Color = BLACK bg.Transparency = 1 fg.Transparency = 1 ghp.fresh = false end
            bg.Thickness, fg.Thickness = 5, 3
            bg.From, bg.To, fg.From, fg.To = bgF, bgT, fgF, fgT
            fg.Color = HP_RED:Lerp(HP_GRN, pct)
            bg.Visible, fg.Visible = true, true
            if ghpT then
                local o = ghpT[1]
                local txt = tostring(vm.hpVal or 0)
                local _, hw = E.measure(rec, "hpt", txt, ts - 3)
                if ghpT.fresh then o.Color = WHITE setZ(o, 4) ghpT.fresh = false end
                o.Text = txt o.Size = ts - 3
                o.Position = V2(tX - shiftTxt - hw, tY - 4)
                o.Visible = true
            end
        end
    end

    --// 6) tracer / head dot / garis pandang / skeleton (opsional; dipangkas otomatis saat FPS turun)
    local gtr = want(rec, "tr", 1, cfg.Tracer and true or false)
    if gtr then
        local k = E.mix(E.sig4(floor(cx), y2, vpX, vpY), E.mix(pk(col), thk))
        if gtr.fresh or gtr.sig ~= k then
            gtr.sig, gtr.fresh, gtr.vis = k, false, true
            local o = G.TracerOrigin == "Top" and V2(vpX / 2, 0) or G.TracerOrigin == "Center" and V2(vpX / 2, vpY / 2) or V2(vpX / 2, vpY)
            local l = gtr[1]
            l.From = o l.To = V2(cx, y2) l.Color = col l.Thickness = th l.Visible = true
        end
    end
    local head = vm.head
    local headOn = head and isChar and cfg.HeadDot and q >= 1
    local ghd = want(rec, "hd", 1, headOn and true or false)
    if ghd then
        local hp, vis = Camera:WorldToViewportPoint(head.Position)
        if vis then
            local o = ghd[1]
            if ghd.fresh then o.Filled = false o.NumSides = 20 ghd.fresh = false end
            o.Position = V2(hp.X, hp.Y) o.Radius = max(2, h / 12) o.Color = col o.Thickness = th
            gvis(ghd, true)
        else
            gvis(ghd, false)
        end
    end
    local lookOn = head and cfg.Look and vm.look and dist < 220 and q >= 2
    local glk = want(rec, "lk", 1, lookOn and true or false)
    if glk then
        local cam = Camera
        local a, va = cam:WorldToViewportPoint(head.Position)
        local b, vb = cam:WorldToViewportPoint(head.Position + head.CFrame.LookVector * 7)
        if va and vb then
            local l = glk[1]
            l.From = V2(a.X, a.Y) l.To = V2(b.X, b.Y) l.Color = bcol l.Thickness = 1.5
            gvis(glk, true)
        else
            gvis(glk, false)
        end
    end
    local skOn = cfg.Skeleton and isChar and dist <= 200 and (q >= 2 or (q >= 1 and rank <= 6))
    if skOn then
        if rec.boneModel ~= rec.model or not rec.parts or now - (rec.boneT or 0) > 2 then E.buildBones(rec, rec.model) end
        drawSkeleton(rec, bcol, bkey)
    elseif s.sk then
        E.relGrp(s, "sk")
    end
    --// gaya HOLO: titik tengah + tanda skala di sisi kanan
    local holoDeco = cfg.Holo and q >= 1
    local gdt = holoDeco and want(rec, "cdt", 1, true) or nil
    if not holoDeco and cardStyle ~= "Cyber" and cardStyle ~= "Nameplate" and not (useCard and CS[cardStyle] and CS[cardStyle].dot) and s.cdt then E.relGrp(s, "cdt") end
    if gdt and not (useCard and CS[cardStyle] and CS[cardStyle].dot) then
        local o = gdt[1]
        o.Filled = true o.NumSides = 12
        o.Position = V2(cx, (y1 + y2) / 2) o.Color = bcol o.Radius = clamp(h / 40, 1.5, 3) o.Transparency = 1 gdt.fresh = false
        gvis(gdt, true)
    end

    --// 7) chams (Highlight dari pool, maks ~28)
    local chamCol = vm.cham or (cfg.Chams and col) or nil
    if chamCol and rank <= (E.HL_MAX or 28) then
        local hl = s.hl
        if not hl then
            hl = E.hlGet()
            if hl then s.hl, rec.hasSlot, rec.chK = hl, true, nil end
        end
        if hl then
            local ck = E.mix(pk(chamCol), vm.cham and floor(pulse * 50) or 99)
            if rec.chK ~= ck then
                rec.chK = ck
                hl.Adornee = rec.model hl.FillColor = chamCol hl.OutlineColor = WHITE
                hl.FillTransparency = vm.cham and (0.55 - 0.3 * pulse) or 0.5
                hl.Enabled = true
            end
        end
    elseif s.hl then
        E.hlPut(s.hl)
        s.hl, rec.chK = nil, nil
    end
    return true
end

end -- do (ESP core)


--// ENTITY MANAGEMENT
local function addPlayer(p) if p ~= LP and not PEnts[p] then X.E.add(PEnts, p, {kind = "Player", plr = p}) end end
local function removePlayer(p) X.E.remove(PEnts, p) end
local function removeEnt(m) X.E.remove(Ents, m) end
local Rejected = setmetatable({}, {__mode = "k"})
local scanning = false
local npcKw = parseKw(G.NpcKeywords)

--// ===== DATA DARI SCAN MAP (PlaceId 99890824883215, Patrol Sim) =====
--// Semua nama di bawah ini diambil dari database scan, bukan tebakan:
--//  * NPC = Model "Townsperson" (AnimationController + MeshPart Body/Legs/Head + Bone). TIDAK ADA Humanoid.
--//    Lokasi: Workspace.CivilianCrowd, Workspace.Scenes.staff_* / lot_*, Workspace.ArmoryClerk
--//  * Mobil = Model dgn child DriveSeat (Seat) + Wheels (Model) + Chassis (Part)
--//    Traffic sipil: Workspace.CivilianCars.CivCar | Mobil polisi: "Interceptor Sedan", "Explorer PIU (2016)" (punya DashCamUnit)
--//    Plat nomor: Body.Plate.Face.Frame.Number (+State) atau Body.LicensePlate.PlateGui.Left/Right
--//  * State NPC dibaca dari animasi yg lagi jalan (nama = ReplicatedStorage.Civilians.SceneAnims)
-- (X dideklarasi di atas, dekat tabel G/M)
X.NPC_GROUP = {CivilianCrowd = "Civilian", ArmoryClerk = "Armory Clerk", Scenes = "Scene", K9Units = "K9 Unit"}
X.ANIMAL_AREA = {ParkLife = true, WildlifeGulls = true, RiverLife = true, Wildlife = true, Animals = true}
X.POLICE_CARS = {["Interceptor Sedan"] = true, ["Explorer PIU (2016)"] = true,
    ["Charger PPV"] = true, ["Tahoe PPV (2015)"] = true, ["Caprice PPV"] = true, ["Charger15FHP"] = true}
--// Update FHP / K9 (scan 2026-12-06): mobil FHP = nama mengandung "FHP"; K9 = Workspace.K9Units (dog rig ber-AnimationController)
function X.inK9(m)
    local p = m.Parent
    while p and p ~= Workspace do
        if p.Name == "K9Units" then return true end
        p = p.Parent
    end
    return false
end

function X.isTownsperson(m)
    if m == nil or not m:IsA("Model") or m:FindFirstChildOfClass("AnimationController") == nil then return false end
    if m:FindFirstChild("Body") ~= nil and m:FindFirstChild("Head") ~= nil then return true end
    return X.inK9(m) -- anjing K9 (Workspace.K9Units)
end
function X.inAnimalArea(o)
    local p = o.Parent
    while p and p ~= Workspace do
        if X.ANIMAL_AREA[p.Name] then return true end
        p = p.Parent
    end
    return false
end
function X.npcGroup(m)
    if X.NPC_GROUP[m.Name] then return X.NPC_GROUP[m.Name] end
    local p = m.Parent
    while p and p ~= Workspace do
        if p.Name:find("^staff_") then return "Staff" end
        if p.Name:find("^lot_") then return "Lot" end
        if X.NPC_GROUP[p.Name] then return X.NPC_GROUP[p.Name] end
        p = p.Parent
    end
    return "NPC"
end

--// Nama animasi (SceneAnims) -> status. Dicek dgn Animator:GetPlayingAnimationTracks()
X.ANIM = {}
do
    local function set(tag, list) for _, n in ipairs(list) do X.ANIM[n:lower()] = tag end end
    set("Cuffed", {"CuffOn", "CuffOnResist", "CuffedIdle", "CuffedNervous", "CuffedWalk"})
    set("Surrender", {"HandsUp", "KneelHandsHead", "ProneSurrender", "PatDown", "HelpKneel"})
    set("Fire", {"OneHandFire", "FirePistol", "BlindFire", "CoverPeekFire", "WalkFire"})
    set("Aim", {"AimPistol", "OneHandAim", "AimCover", "AimKnife", "KneelGrabGun"})
    set("Stab", {"StabKnife"})
    set("Fight", {"MX_Angry", "MX_Combo", "MX_Cross", "MX_Hook", "MX_Jab", "MX_Taunt", "MX_Taunt2", "MX_Idle", "ShoveOfficer", "TackleOfficer"})
    set("Down", {"DownStill", "DownRoll", "DownHoldLeg", "DownSitRub", "CrawlDragL", "CrawlDragR", "CrawlGrabL", "CrawlGrabR", "MX_Down"})
    set("Injured", {"InjuredRun", "InjuredRunL", "LimpWalk", "LimpWalkR"})
    set("Panic", {"PanicRun", "CrouchRun", "DiveClear", "DuckCover", "Cower"})
end
function X.animTag(n)
    n = n:lower()
    local t = X.ANIM[n]
    if t then return t end
    if n:find("^shot") then return "Shot" end      -- ShotTorso, ShotHead, ShotLeg, ShotArm, ShotJolt (kena tembak)
    if n:find("^hit") then return "Hit" end        -- HitHood, HitLaunch, HitKnock (ditabrak mobil)
    return nil
end
--// Aktivitas NPC (nama animasi SceneAnims -> teks singkat Indonesia)
X.ACT = {
    {"^walkcall", "Jalan sambil telepon"}, {"^walktext", "Jalan sambil chat"}, {"^walkbag", "Jalan bawa tas"}, {"^walksip", "Jalan sambil minum"},
    {"^walkfire", "Jalan sambil nembak"}, {"^walk", "Jalan"}, {"^dance", "Joget"}, {"^news", "Kru berita"}, {"^volley", "Main voli"},
    {"^chalk", "Gambar kapur"}, {"^roadflag", "Atur lalu lintas"}, {"^road", "Kerja perbaikan jalan"}, {"^petition", "Minta tanda tangan"},
    {"^busker", "Ngamen"}, {"^cafe", "Di kafe"}, {"^lunch", "Makan siang"}, {"^eat", "Makan"}, {"^icecream", "Makan es krim"},
    {"^tour", "Wisata / tur"}, {"^tourist", "Turis"}, {"^home_", "Kerja rumah"}, {"^can", "Minum kaleng"}, {"^sit", "Duduk"},
    {"^lean", "Bersandar"}, {"^ride", "Naik sepeda/skuter"}, {"^skate", "Main skate"}, {"^rollerblade", "Sepatu roda"}, {"^yoga", "Yoga"},
    {"^fish", "Mancing"}, {"^read", "Baca"}, {"^scroll", "Main HP"}, {"^sleep", "Tidur"}, {"^sunbathe", "Berjemur"}, {"^photo", "Foto"},
    {"^takephoto", "Foto"}, {"^film", "Merekam"}, {"^vend", "Jualan"}, {"^watersell", "Jual air"}, {"^beg", "Minta-minta"}, {"^lifeguard", "Penjaga pantai"},
    {"^bouncer", "Satpam"}, {"^valet", "Valet parkir"}, {"^fuel", "Isi bensin"}, {"^orderwait", "Antre pesan"}, {"^pushcart", "Dorong troli"},
    {"^carrybox", "Bawa kotak"}, {"^carry", "Bawa barang"}, {"^suitcase", "Bawa koper"}, {"^domino", "Main domino"}, {"^statue", "Patung hidup"},
    {"^pose", "Pose"}, {"^carscrub", "Cuci mobil"}, {"^mowpush", "Potong rumput"}, {"^hose", "Nyiram"}, {"^throw", "Lempar barang"},
    {"^pryopen", "Bobol pintu"}, {"^cutlock", "Potong gembok"}, {"^vault", "Lompat pagar"}, {"^ladder", "Naik tangga"}, {"^kneel", "Berlutut"},
    {"^handsup", "Angkat tangan"}, {"^patdown", "Digeledah"}, {"^cuff", "Diborgol"}, {"^uncuff", "Dilepas borgol"}, {"^onehandfire", "Menembak"},
    {"^firepistol", "Menembak"}, {"^blindfire", "Nembak buta"}, {"^coverpeekfire", "Nembak dari cover"}, {"^aim", "Membidik senjata"},
    {"^onehandaim", "Membidik senjata"}, {"^stabknife", "Menusuk pakai pisau"}, {"^mx_", "Berkelahi"}, {"^shove", "Mendorong"},
    {"^tackle", "Menerjang polisi"}, {"^panicrun", "Lari panik"}, {"^crouchrun", "Lari menunduk"}, {"^cower", "Meringkuk ketakutan"},
    {"^duckcover", "Berlindung"}, {"^diveclear", "Menghindar"}, {"^shot", "Tertembak"}, {"^hit", "Tertabrak"}, {"^down", "Tergeletak"},
    {"^crawl", "Merangkak"}, {"^limp", "Jalan pincang"}, {"^injured", "Terluka"}, {"^getup", "Bangun"}, {"^callafterhit", "Telepon setelah tabrakan"},
    {"^surfcarry", "Bawa papan selancar"}, {"^gasp", "Kaget"}, {"^clap", "Tepuk tangan"}, {"^shoo", "Mengusir"},
}
X.ACT_SKIP = {turnl90 = true, turnr90 = true, walkstart = true, walkstop = true}
function X.activity(n)
    if not n or n == "" then return nil end
    local l = n:lower()
    for _, a in ipairs(X.ACT) do if l:find(a[1]) then return a[2] end end
    return (n:gsub("_", " "):gsub("(%l)(%u)", "%1 %2"))
end
--// Pangkat / callsign pemain (dibaca dari atribut, leaderstats, Rank_Sleeve; hasil dicache 2 dtk)
X.rankCache = setmetatable({}, {__mode = "k"})
X.RANK_KEYS = {"rank", "pangkat", "grade", "callsign", "badge", "dept", "department", "division", "unit", "title", "level"}
function X.rankOf(plr)
    local c = X.rankCache[plr]
    local now = tick()
    if c and now - c.t < 2 then return c.v end
    local out = {}
    local function chk(k, v)
        if type(v) ~= "string" and type(v) ~= "number" then return end
        if v == "" or v == 0 then return end
        local kl = tostring(k):lower()
        for _, kw in ipairs(X.RANK_KEYS) do
            if kl:find(kw, 1, true) then out[#out + 1] = (kl:find("callsign", 1, true) and "#" or "") .. tostring(v) return end
        end
    end
    pcall(function()
        for k, v in pairs(plr:GetAttributes()) do chk(k, v) end
        if plr.Character then for k, v in pairs(plr.Character:GetAttributes()) do chk(k, v) end end
        local ls = plr:FindFirstChild("leaderstats")
        if ls then for _, c2 in ipairs(ls:GetChildren()) do if c2:IsA("ValueBase") then chk(c2.Name, c2.Value) end end end
        for _, ch in ipairs(plr:GetChildren()) do if ch:IsA("StringValue") then chk(ch.Name, ch.Value) end end
        local ch = plr.Character
        local sl = ch and ch:FindFirstChild("Rank_Sleeve", true)
        if sl then for _, t in ipairs(sl:GetDescendants()) do if t:IsA("TextLabel") and t.Text ~= "" then out[#out + 1] = t.Text break end end end
    end)
    local v = #out > 0 and table.concat(out, " · ", 1, math.min(#out, 2)) or nil
    X.rankCache[plr] = {t = now, v = v}
    return v
end
--// Cache kotak mobil (utk deteksi orang di dalam mobil) + daftar penumpang per mobil (digabung ke ESP mobil)
X.carCache, X.carCacheT = {}, 0
X.occ, X.occNew = {}, {}
function X.refreshCarCache(now)
    if now - X.carCacheT < 0.25 then return end
    X.carCacheT = now
    local list = {}
    for m, e in pairs(Ents) do
        if e.kind == "Car" and m.Parent then
            local ok, cf, sz = pcall(m.GetBoundingBox, m)
            if ok then list[#list + 1] = {m = m, cf = cf, sz = sz} end
        end
    end
    X.carCache = list
end
function X.carAtPos(pos)
    for _, c in ipairs(X.carCache) do
        local lp = c.cf:PointToObjectSpace(pos)
        if math.abs(lp.X) < c.sz.X / 2 - 0.2 and math.abs(lp.Y) < c.sz.Y / 2 and math.abs(lp.Z) < c.sz.Z / 2 - 0.2 then return c.m end
    end
end
function X.entCarOf(part)
    local p = part
    for _ = 1, 8 do
        p = p and p.Parent
        if not p or p == Workspace then return nil end
        local e = Ents[p]
        if e and e.kind == "Car" then return p end
    end
end
function X.carMergeOk(cm)
    local ce = Ents[cm]
    if not ce or not cm.Parent or not S.Car.Enabled then return false end
    if ce.sub == "Police" and not S.Car.ShowPolice then return false end
    return true
end
function X.occAdd(car, text, col, driver)
    local t = X.occNew[car]
    if not t then t = {} X.occNew[car] = t end
    local row = {text, col}
    if driver then table.insert(t, 1, row) else t[#t + 1] = row end
end
function X.readAnim(e, m)
    local an = e.animator
    if not an or not an:IsDescendantOf(m) then
        an = m:FindFirstChildWhichIsA("Animator", true)
        e.animator = an
    end
    local out
    if an then
        local ok, tracks = pcall(an.GetPlayingAnimationTracks, an)
        if ok then
            local bw, bn = 0.25, nil
            for _, tr in ipairs(tracks) do
                local t = X.animTag(tr.Name) or (tr.Animation and X.animTag(tr.Animation.Name))
                if t then out = out or {} out[t] = tr.Animation and tr.Animation.Name ~= "" and tr.Animation.Name or tr.Name end
                local nm = (tr.Animation and tr.Animation.Name ~= "" and tr.Animation.Name) or tr.Name
                if nm and not X.ACT_SKIP[nm:lower()] and tr.IsPlaying and tr.WeightCurrent > bw then bw, bn = tr.WeightCurrent, nm end
            end
            e.actRaw, e.act = bn, X.activity(bn)
        end
    end
    e.anim = out or {}
end

--// Plat nomor mobil (teks di SurfaceGui)
X.plateCache = setmetatable({}, {__mode = "k"})
function X.plateGui(m)
    local c = X.plateCache[m]
    if c and c.g and c.g:IsDescendantOf(m) then return c.g end
    if c and c.t and tick() - c.t < 4 then return nil end
    local found
    for _, d in ipairs(m:GetDescendants()) do
        if d.Name == "PlateGui" and d:IsA("SurfaceGui") then found = d break end
    end
    X.plateCache[m] = {g = found, t = tick()}
    return found
end
function X.plateOf(m)
    -- 0) atribut di mobil (kalau game nyimpen plat di sana)
    for k, v in pairs(m:GetAttributes()) do
        local kl = tostring(k):lower()
        if type(v) == "string" and v ~= "" and (kl == "plate" or kl == "platenumber" or kl == "licenseplate" or kl == "plate_text") then return v end
    end
    -- 1) format lama: Body.Plate.*.Number
    local body = m:FindFirstChild("Body")
    local pl = body and body:FindFirstChild("Plate")
    if pl then
        local num = pl:FindFirstChild("Number", true)
        if num and num:IsA("TextLabel") and num.Text ~= "" then
            local st = pl:FindFirstChild("State", true)
            return num.Text, (st and st:IsA("TextLabel") and st.Text ~= "") and st.Text or nil
        end
    end
    -- 2) format DB: ...LicensePlate.PlateGui (bisa di Body, Body.Lights, Body.Liftgate, Body.Shell dst.)
    local gui = X.plateGui(m)
    if gui then
        local l, r = gui:FindFirstChild("Left"), gui:FindFirstChild("Right")
        local s2 = ((l and l:IsA("TextLabel") and l.Text or "") .. " " .. (r and r:IsA("TextLabel") and r.Text or "")):match("^%s*(.-)%s*$")
        local gov = gui:FindFirstChild("Gov")
        local plate = gov and gov:FindFirstChild("Plate")
        local ser = plate and plate:FindFirstChild("Serial")
        local st = plate and plate:FindFirstChild("State")
        local stT = (st and st:IsA("TextLabel") and st.Text ~= "") and st.Text or nil
        if ser and ser:IsA("TextLabel") and ser.Text ~= "" then return ser.Text, stT end
        if s2 ~= "" then return s2, stT end
        -- fallback: gabung semua teks non-kosong di PlateGui selain State/Legend
        local parts = {}
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("TextLabel") and d.Text ~= "" and d.Name ~= "State" and d.Name ~= "Legend" then parts[#parts + 1] = d.Text end
        end
        if #parts > 0 then return table.concat(parts, " "), stT end
    end
end
function X.carSub(m)
    if m.Name:find("FHP", 1, true) then return "Highway Patrol" end
    if X.POLICE_CARS[m.Name] or m:FindFirstChild("DashCamUnit") then return "Police" end
    local p = m.Parent
    if p and p.Name == "CivilianCars" then return "Civilian" end
    return "Car"
end
--// mobil persis: Model yg punya DriveSeat + Wheels (naik max 4 level dari Seat)
function X.exactCar(v)
    local m = v.Parent
    for _ = 1, 4 do
        if not m or m == Workspace then return nil end
        if m:IsA("Model") and m:FindFirstChild("DriveSeat") and m:FindFirstChild("Wheels") then return m end
        m = m.Parent
    end
end

--// ===== SENJATA NPC: cari prop senjata di mana pun dalam model, jadi tetap ketahuan walau NPC lagi jalan =====
X.WEAPON_SUB = {"handgun", "pistol", "revolver", "glock", "rifle", "shotgun", "firearm", "knife", "machete", "taser"}
X.WEAPON_EXACT = {gun = true, weapon = true, blade = true, bat = true, smg = true, uzi = true}
function X.findWeapon(m)
    local n = 0
    for _, o in ipairs(m:GetDescendants()) do
        n = n + 1
        if n > 160 then break end
        local nm = o.Name:lower()
        if X.WEAPON_EXACT[nm] then return o.Name end
        for _, k in ipairs(X.WEAPON_SUB) do if nm:find(k, 1, true) then return o.Name end end
    end
end

--// ===== STATUS MOBIL (curian / registrasi expired / asuransi / suspend / warrant, dll) =====
--// Nama atribut asli belum ada di scan (cuma ada saat game jalan), jadi dibaca dgn pola. Tombol "DUMP MOBIL TERDEKAT" buat nemuin nama aslinya.
X.CAR_BAD = {
    {"Stolen", {"stolen", "theft"}}, {"Expired", {"expired", "lapsed"}}, {"Suspended", {"suspended", "revoked"}},
    {"NoIns", {"uninsured", "noinsurance"}}, {"Warrant", {"warrant", "wanted"}},
    {"FakePlate", {"fakeplate", "clonedplate", "plateswap", "badplate", "stolenplate"}},
    {"Contraband", {"contraband", "narcotic", "drugs", "illegalitems"}}, {"Impaired", {"drunk", "intox", "impaired", "dui"}},
}
X.CAR_GOOD = {{"Expired", {"registered", "validreg", "validlicense", "licensed"}}, {"NoIns", {"insured", "validinsurance"}}}
X.STATUS_KEY = {"status", "state", "flag", "reason", "violation", "record", "issue", "note", "regist", "licen", "insur", "dmv", "check", "alert", "wanted"}
local function has(s, list) for _, w in ipairs(list) do if s:find(w, 1, true) then return true end end return false end
function X.truthy(v)
    if v == nil or v == false or v == 0 or v == "" then return false end
    if type(v) == "string" then
        local s = v:lower()
        if s == "false" or s == "no" or s == "none" or s == "valid" or s == "ok" or s == "clear" or s == "active" or s == "current" or s == "legit" then return false end
    end
    return true
end
function X.carFlag(k, v, tags)
    local key = (tostring(k):lower():gsub("[%s_%-%.]", ""))
    local sv = type(v) == "string" and (v:lower():gsub("[%s_%-%.]", "")) or ""
    local on = X.truthy(v)
    if on then for _, r in ipairs(X.CAR_BAD) do if has(key, r[2]) then tags[r[1]] = true end end end
    if not key:find("^un") and not key:find("^no") and not key:find("^not") then
        local falsy = v == false or v == 0 or sv == "false" or sv == "no" or sv == "none" or sv == "invalid" or sv == "expired" or sv == "lapsed"
        if falsy then for _, r in ipairs(X.CAR_GOOD) do if has(key, r[2]) then tags[r[1]] = true end end end
    end
    if type(v) == "string" and has(key, X.STATUS_KEY) then
        local insur = key:find("insur", 1, true)
        if sv:find("stolen", 1, true) then tags.Stolen = true end
        if sv:find("expir", 1, true) or sv:find("lapse", 1, true) then tags[insur and "NoIns" or "Expired"] = true end
        if sv:find("suspend", 1, true) or sv:find("revok", 1, true) then tags.Suspended = true end
        if sv:find("uninsured", 1, true) or (insur and (sv == "none" or sv == "invalid")) then tags.NoIns = true end
        if sv:find("warrant", 1, true) then tags.Warrant = true end
        if sv:find("fakeplate", 1, true) or sv:find("cloned", 1, true) then tags.FakePlate = true end
        if sv:find("drunk", 1, true) or sv:find("intox", 1, true) or sv:find("dui", 1, true) then tags.Impaired = true end
    end
end
function X.scanCar(o, tags)
    if not o then return end
    for k, v in pairs(o:GetAttributes()) do X.carFlag(k, v, tags) end
    for _, c in ipairs(o:GetChildren()) do
        if c:IsA("ValueBase") and not c:IsA("ObjectValue") then X.carFlag(c.Name, c.Value, tags) end
    end
end

--// ===== TANGKAP REMOTE TRAFFIC STOP / PURSUIT (ReplicatedStorage.Traffic.*) =====
--// Cuma LISTEN (OnClientEvent), nggak ngirim apa-apa. Isi payload dicatat; kalau ada plat mobil yg lagi ke-track, flag-nya ditempel.
X.StopLog, X.PlateFlags, X.PlateSeen = {}, {}, {}
X.PursuitUntil = setmetatable({}, {__mode = "k"})
function X.ser(v, depth)
    local t = typeof(v)
    if t == "table" then
        if depth >= 2 then return "{...}" end
        local o, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 12 then o[#o + 1] = "..." break end
            o[#o + 1] = tostring(k) .. "=" .. X.ser(x, depth + 1)
        end
        return "{" .. table.concat(o, ", ") .. "}"
    elseif t == "Instance" then return "<" .. v.ClassName .. " " .. v:GetFullName() .. ">"
    else return tostring(v) end
end
function X.onStop(name, ...)
    local args = table.pack(...)
    local parts = {}
    for i = 1, args.n do parts[#parts + 1] = X.ser(args[i], 0) end
    table.insert(X.StopLog, 1, os.date("%H:%M:%S") .. " " .. name .. ": " .. table.concat(parts, " | "):sub(1, 700))
    if #X.StopLog > 25 then table.remove(X.StopLog) end
    local kvs = {}
    local function walk(v, depth, key)
        if depth > 4 then return end
        local tv = typeof(v)
        if tv == "table" then
            for k, x in pairs(v) do walk(x, depth + 1, type(k) == "number" and "status" or k) end
        elseif tv == "string" or tv == "boolean" or tv == "number" then
            kvs[#kvs + 1] = {key, v}
        elseif tv == "Instance" and name == "Pursuit" then
            local m = v:IsA("Model") and v or v:FindFirstAncestorOfClass("Model")
            if m and Ents[m] and Ents[m].kind == "Car" then X.PursuitUntil[m] = tick() + 40 end
        end
    end
    for i = 1, args.n do walk(args[i], 0, "status") end
    local pn
    for _, kv in ipairs(kvs) do
        if type(kv[2]) == "string" then
            local n = X.normStr(kv[2])
            if X.PlateSeen[n] then pn = n break end
        end
    end
    if pn then
        local tags = X.PlateFlags[pn] or {}
        for _, kv in ipairs(kvs) do X.carFlag(kv[1], kv[2], tags) end
        X.PlateFlags[pn] = tags
    end
end
function X.hookRemotes()
    if X.hooked then return end
    X.hooked = true
    task.spawn(function()
        local t = game:GetService("ReplicatedStorage"):WaitForChild("Traffic", 20)
        if not t then return end
        for _, n in ipairs({"StopLive", "StopEvent", "StopAction", "Pursuit"}) do
            local r = t:FindFirstChild(n)
            if r and r:IsA("RemoteEvent") then conn(r.OnClientEvent, function(...) pcall(X.onStop, n, ...) end) end
        end
    end)
end
function X.nearestCar()
    local best, bd
    local cp = Camera.CFrame.Position
    for m, e in pairs(Ents) do
        if e.kind == "Car" and m.Parent then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then local d = (cf.Position - cp).Magnitude if not bd or d < bd then bd, best = d, m end end
        end
    end
    return best, bd
end
function X.dumpCar()
    local m, d = X.nearestCar()
    if not m then notify("Gak ada mobil ke-track") return end
    local out = {"MOBIL: " .. m:GetFullName() .. " (" .. math.floor(d) .. "m) plat=" .. tostring(select(1, X.plateOf(m)))}
    local n = 0
    local function dumpObj(o, rel)
        local at = o:GetAttributes()
        for k, v in pairs(at) do n = n + 1 if n < 120 then out[#out + 1] = rel .. " @" .. k .. " = " .. tostring(v) end end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") then n = n + 1 if n < 120 then out[#out + 1] = rel .. "/" .. c.Name .. " [" .. c.ClassName .. "] = " .. tostring(c.Value) end end
        end
    end
    dumpObj(m, "car")
    for _, c in ipairs(m:GetDescendants()) do
        if c:IsA("Configuration") or c:IsA("Seat") or c.Name == "Plate" or c.Name == "LicensePlate" then dumpObj(c, c.Name) end
    end
    out[#out + 1] = "-- tags terdeteksi: " .. (function() local t = {} for k in pairs(Ents[m].tags or {}) do t[#t + 1] = k end return table.concat(t, ",") end)()
    copy(table.concat(out, "\n"))
    notify("Dump mobil di-copy (" .. #out .. " baris)")
end
function X.dumpStop()
    copy(#X.StopLog > 0 and table.concat(X.StopLog, "\n") or "(belum ada event Traffic/StopLive/Pursuit yang masuk)")
    notify("Log traffic stop di-copy (" .. #X.StopLog .. ")")
end

local function carRoot(v)
    local m = v:FindFirstAncestorOfClass("Model")
    if not m then return nil end
    while true do
        local p = m.Parent
        if p and p ~= Workspace and p:IsA("Model") and not p:FindFirstChildOfClass("Humanoid") then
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
local function trackNPC(m, hum)
    if m and m:IsA("Model") and m ~= Workspace and not Ents[m] and not Players:GetPlayerFromCharacter(m) and not (Camera and m:IsDescendantOf(Camera)) and not (LP.Character and m:IsDescendantOf(LP.Character)) and m.Name ~= "K9_" .. LP.Name then
        X.E.add(Ents, m, {kind = "NPC", hum = hum, group = X.npcGroup(m)})
    end
end

--// NPC bersenjata / menembak (NpcShot, NpcMuzzle)
local function markShoot(v)
    local p = v.Parent
    while p and p ~= Workspace do
        if Ents[p] then Ents[p].shootUntil = tick() + 4 return end
        p = p.Parent
    end
    local pos = v:IsA("BasePart") and v.Position or (v:IsA("Attachment") and v.WorldPosition)
    if not pos then return end
    local best, bd
    for m, e in pairs(Ents) do
        if e.kind == "NPC" then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then
                local d = (cf.Position - pos).Magnitude
                if d < 25 and (not bd or d < bd) then bd, best = d, e end
            end
        end
    end
    if best then best.shootUntil = tick() + 4 end
end
local function refreshArmed(m, e)
    local now = tick()
    local armedNow, wname = false, nil
    local tool = m:FindFirstChildOfClass("Tool")
    if tool then armedNow, wname = true, tool.Name end
    if not wname and m:FindFirstChild("NpcShot", true) then armedNow, wname = true, "Weapon" end
    local muzzle = m:FindFirstChild("NpcMuzzle", true)
    if muzzle then armedNow = true end
    -- prop senjata di tubuh NPC (Handgun/KitchenKnife/dll), discan tiap ~1 detik biar murah. Tetap kedetek walau NPC lagi jalan.
    if not e.wpnT or now - e.wpnT > (e.wpnEvery or 1) then
        e.wpnT = now
        e.wpnFound = X.findWeapon(m)
    end
    if e.wpnFound then armedNow, wname = true, e.wpnFound end
    -- animasi bersenjata (aim/fire/knife/kneel grab gun)
    if e.anim and (e.anim.Fire or e.anim.Aim or e.anim.Stab) then
        armedNow = true
        wname = wname or (e.anim.Stab and "Knife") or "Gun"
        if e.anim.Fire then e.shootUntil = now + 1.5 end
    end
    if armedNow then
        if not e.armed and S.NPC.ArmedAlert and S.NPC.ShowArmed then
            local ok, pv = pcall(m.GetPivot, m)
            local dist = ok and (Camera.CFrame.Position - pv.Position).Magnitude or 0
            if dist < 300 then notify("NPC bersenjata: " .. (wname or "?") .. " (" .. math.floor(dist) .. "m)") end
        end
        e.armed, e.armedT, e.weaponName = true, now, wname
    elseif e.armed and now - (e.armedT or 0) > 6 then
        e.armed, e.weaponName = false, nil -- senjata disimpan / dibuang
    end
    if muzzle then
        for _, x in ipairs(muzzle:GetDescendants()) do
            if (x:IsA("PointLight") or x:IsA("ParticleEmitter")) and x.Enabled then e.shootUntil = now + 1.5 break end
        end
    end
end

--// ===== HELPER PATROL: bukti, status NPC, mobil, BOLO =====
--// EvKw = nama prop dari database: ReplicatedStorage.Civilians.Props (Handgun, FakeID, KitchenKnife, CashBag, BoltCutters),
--// BankHeist.Props (Duffel, Briefcase1, Jewels, Gold1, Painting), PackageCall.Package (ShippingLabel).
--// Keyword lama (casing/clue/evidence) dibuang: kena ratusan "Window Casing" + furniture "Evidence_*" di HQ.
local HLP = {Evidence = true, EvKw = "handgun,fakeid,kitchenknife,cashbag,boltcutters,duffel,jewels,briefcase1,gold1,painting,shippinglabel", EvMax = 250,
    Tags = true, ShowRaw = false, Bolo = true, BoloKw = "bolo"}
X.EV_SKIP = {["Sarasota PD Headquarters"] = true, ["HQFurniture (local)"] = true, Camera = true, Interiors = true}
local HK = {Arrest = "arrest,wanted,warrant,cuff,borgol,guilty,criminal", Detain = "detain,tahan,witness,questioning",
    Attack = "attack,hostile,aggressive,threat", Stolen = "stolen,theft,curi", Search = "wanted,dicari,pursuit,chase,apb"}
local TAGKW = {}
local function rebuildTagKw() for k, v in pairs(HK) do TAGKW[k] = parseKw(v) end end
rebuildTagKw()
local evKw = parseKw(HLP.EvKw)
local Evs = {}
local EvSeen = setmetatable({}, {__mode = "k"})
local boloBlob, boloCount = "", 0
X.BoloTVs = setmetatable({}, {__mode = "k"})
function X.normStr(s) return (tostring(s):lower():gsub("[%s%-_%.]", "")) end
local GENERIC = {npc = true, model = true, civilian = true, rig = true, vehicle = true, humanoid = true, character = true,
    ["true"] = true, ["false"] = true, none = true, null = true}

local function trackEvidence(v)
    if EvSeen[v] then return end
    local isPrompt = v:IsA("ProximityPrompt")
    if not (isPrompt or v:IsA("Tool") or v:IsA("Model") or v:IsA("BasePart")) then return end
    EvSeen[v] = true
    -- abaikan dekorasi HQ / objek lokal kamera / prop yg lagi dipegang NPC (NPC-nya sudah ditandai ARMED)
    do
        local p, n = v.Parent, 0
        while p and p ~= Workspace and n < 14 do
            if X.EV_SKIP[p.Name] then return end
            if X.STRICT and X.isTownsperson(p) then return end
            p = p.Parent n = n + 1
        end
    end
    local target, label
    if isPrompt then
        local p = v.Parent
        if p and p:IsA("Attachment") then p = p.Parent end
        if p and (kwMatch(v.ActionText .. " " .. v.ObjectText, evKw) or kwMatch(p.Name, evKw)) then
            target = p
            label = (v.ObjectText ~= "" and v.ObjectText) or p.Name
        end
    elseif kwMatch(v.Name, evKw) then
        if v:IsA("BasePart") then
            local pm = v:FindFirstAncestorOfClass("Model")
            if pm and kwMatch(pm.Name, evKw) then return end
        end
        if v:IsA("Model") and Players:GetPlayerFromCharacter(v) then return end
        if v:IsA("Model") and v:FindFirstChildOfClass("Humanoid") then return end
        target, label = v, v.Name
    end
    if target then Evs[target] = label end
end
local function evPos(o)
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Model") then local ok, cf = pcall(o.GetPivot, o) return ok and cf.Position or nil end
    if o:IsA("Tool") then local h = o:FindFirstChild("Handle") return h and h.Position end
end

local evText, evLine = {}, draw("Line", {Thickness = 1, Color = Color3.fromRGB(255, 215, 0), Transparency = 0.6, Visible = false})
for i = 1, 40 do evText[i] = draw("Text", {Center = true, Outline = true, Size = 13, Color = Color3.fromRGB(255, 215, 0), Visible = false}) end
local function drawEvidence(camPos)
    local used, bestPos, bd = 0, nil, nil
    if HLP.Evidence and G.Enabled then
        for o, label in pairs(Evs) do
            if not o:IsDescendantOf(Workspace) then Evs[o] = nil continue end
            local pos = evPos(o)
            if pos then
                local dist = (camPos - pos).Magnitude
                if dist <= HLP.EvMax then
                    local p, on = Camera:WorldToViewportPoint(pos)
                    if on and used < #evText then
                        used = used + 1
                        local t = evText[used]
                        t.Text = "[BUKTI] " .. label .. "  [" .. math.floor(dist) .. "m]"
                        t.Position = Vector2.new(p.X, p.Y)
                        t.Visible = true
                        if not bd or dist < bd then bd, bestPos = dist, Vector2.new(p.X, p.Y) end
                    end
                end
            end
        end
    end
    for i = used + 1, #evText do evText[i].Visible = false end
    evLine.Visible = bestPos ~= nil
    if bestPos then
        local vp = Camera.ViewportSize
        evLine.From = Vector2.new(vp.X / 2, vp.Y) evLine.To = bestPos
    end
end

local function checkStr(s, tags, raw)
    for cat, list in pairs(TAGKW) do
        if kwMatch(s, list) then tags[cat] = true if #raw < 3 then raw[#raw + 1] = s end end
    end
end
local function refreshTags(m, e, hum)
    local tags, raw, ids = {}, {}, {}
    local function addId(s)
        s = tostring(s):lower()
        if #s >= 4 and #s <= 32 and not GENERIC[s] then ids[#ids + 1] = s end
    end
    local function scanObj(o)
        if not o then return end
        for k, v in pairs(o:GetAttributes()) do
            if type(v) == "string" then addId(v) end
            if not (v == false or v == 0 or v == "") then checkStr((tostring(k) .. "=" .. tostring(v)):lower(), tags, raw) end
        end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") and not c:IsA("ObjectValue") then
                local v = c.Value
                if type(v) == "string" then addId(v) end
                if not (v == false or v == 0 or v == "") then checkStr((c.Name .. "=" .. tostring(v)):lower(), tags, raw) end
            end
        end
    end
    scanObj(m) scanObj(hum)
    checkStr(m.Name:lower(), tags, raw)
    addId(m.Name)
    if hum then addId(hum.DisplayName) end
    if e.kind == "Car" then
        -- plat nomor persis dari SurfaceGui (Body.Plate.Face.Frame.Number / Body.LicensePlate.PlateGui)
        local plate, state = X.plateOf(m)
        e.plate, e.plateState = plate, state
        if plate then ids[#ids + 1] = plate:lower() end
        -- tanpa plat terbaca: JANGAN tebak dari teks/nama model (bikin mobil tak bersalah kena BOLO)
        local seat = m:FindFirstChild("DriveSeat") or m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
        e.driver = nil
        if seat then
            local occ = seat.Occupant
            if occ then
                local pl = Players:GetPlayerFromCharacter(occ.Parent)
                if pl then e.driver = pl.DisplayName else tags.NpcDriver = true end
            elseif X.STRICT then
                -- NPC Townsperson gak punya Humanoid -> Seat.Occupant selalu nil, jadi cek posisi: NPC duduk di DriveSeat
                for nm, ne in pairs(Ents) do
                    if ne.kind == "NPC" and nm.Parent then
                        local b = nm:FindFirstChild("Body")
                        if b and (b.Position - seat.Position).Magnitude < 3.5 then tags.NpcDriver = true break end
                    end
                end
            end
        end
        -- flag mobil: atribut/value di mobil, Tuning, DriveSeat, Plate + hasil tangkapan remote Traffic
        if plate then X.PlateSeen[X.normStr(plate)] = m end
        local body = m:FindFirstChild("Body")
        X.scanCar(m, tags) X.scanCar(m:FindFirstChild("Tuning"), tags) X.scanCar(seat, tags)
        X.scanCar(body and body:FindFirstChild("Plate"), tags) X.scanCar(body and body:FindFirstChild("LicensePlate"), tags)
        local pf = plate and X.PlateFlags[X.normStr(plate)]
        if pf then for k in pairs(pf) do tags[k] = true end end
        if (X.PursuitUntil[m] or 0) > tick() then tags.Pursuit = true end
    else
        -- status dari animasi yg lagi jalan (nama animasi = ReplicatedStorage.Civilians.SceneAnims)
        local an = e.anim
        if an then
            if an.Cuffed then tags.Arrest = true raw[#raw + 1] = an.Cuffed end
            if an.Surrender then tags.Surrender = true raw[#raw + 1] = an.Surrender end
            if an.Fight then tags.Fight = true end
            if an.Shot then tags.Shot = true end
            if an.Down then tags.Down = true end
            if an.Hit then tags.Hit = true end
            if an.Panic then tags.Panic = true end
            if an.Injured then tags.Injured = true end
            if (an.Fire or an.Aim or an.Stab) and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                local ok, pv = pcall(m.GetPivot, m)
                if ok and (LP.Character.HumanoidRootPart.Position - pv.Position).Magnitude < 60 then tags.Attack = true end
            end
        end
        local myr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local root = m:FindFirstChild("HumanoidRootPart")
        if e.armed and myr and root and hum then
            local to = myr.Position - root.Position
            local d = to.Magnitude
            if d < 45 and (d < 18 or hum.MoveDirection:Dot(to.Unit) > 0.4) then tags.Attack = true end
        end
        if tags.Attack and S.NPC.ArmedAlert and (not e.atkT or tick() - e.atkT > 8) then
            e.atkT = tick()
            notify("NPC menyerang / mendekat sambil bersenjata!")
        end
    end
    if HLP.Bolo and X.boloNorm ~= "" and e.kind == "Car" and e.plate then
        -- hanya PLAT NOMOR (huruf+angka, >=5 karakter) yg dibandingkan; nama model/atribut lain TIDAK dipakai
        local nid = X.normStr(e.plate)
        if #nid >= 5 and nid:find("%d") and nid:find("%a") and X.boloNorm:find(nid, 1, true) then tags.Bolo = true end
    end
    e.tags, e.raw = tags, raw
end
local function updateBolo()
    local out = {}
    local function take(o) out[#out + 1] = (o.Text:gsub("<[^>]+>", "")):lower() end
    local mdt = LP.PlayerGui:FindFirstChild("MDT")
    local list = mdt
    for _, nm in ipairs({"Terminal", "Screen", "Content", "Work", "BOLO", "List"}) do
        list = list and list:FindFirstChild(nm)
    end
    if list then
        -- halaman BOLO bisa lagi tersembunyi (tab lain aktif); yg dicek cuma visibilitas isi entri di bawah List
        for _, o in ipairs(list:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and o.Visible then
                local p, vis = o.Parent, true
                while p and p ~= list do
                    if p:IsA("GuiObject") and not p.Visible then vis = false break end
                    p = p.Parent
                end
                if vis then take(o) end
            end
        end
    end
    -- layar BOLO fisik di HQ (Model "Wall_TV BOLO" / "Wall_TV R1C1 bolo" / "TV_Wall_BOLO"): baca teks SurfaceGui kalau ada
    for o in pairs(X.BoloTVs) do
        if o:IsDescendantOf(Workspace) then
            for _, x in ipairs(o:GetDescendants()) do
                if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" then take(x) end
            end
        else
            X.BoloTVs[o] = nil
        end
    end
    boloBlob = table.concat(out, "\n")
    X.boloNorm = X.normStr(boloBlob)
    boloCount = #out
end

local function consider(v)
    if X.B.scan == false then return end
    if HLP.Evidence then pcall(trackEvidence, v) end
    if v.Name == "NpcMuzzle" then markShoot(v) end
    if v:IsA("Humanoid") then
        -- anjing/serigala/hewan lain di ParkLife dll punya Humanoid -> bukan NPC orang
        if S.NPC.Enabled and not (X.STRICT and X.inAnimalArea(v)) then trackNPC(v.Parent, v) end
    elseif v:IsA("Animator") then
        if S.NPC.Enabled then
            local m = v:FindFirstAncestorOfClass("Model")
            if m then
                if X.isTownsperson(m) then trackNPC(m, nil)
                elseif not X.STRICT then trackNPC(m, m:FindFirstChildOfClass("Humanoid")) end
            end
        end
    elseif v:IsA("Model") then
        if v.Name:lower():find("bolo", 1, true) then X.BoloTVs[v] = true end
        if S.NPC.Enabled and X.STRICT then
            if not Ents[v] and X.isTownsperson(v) then trackNPC(v, nil) end
        elseif S.NPC.Enabled and not Ents[v] and kwMatch(v.Name, npcKw) and v:FindFirstChildWhichIsA("BasePart") then
            local ok, sz = pcall(v.GetExtentsSize, v)
            if ok and sz.Magnitude < 14 and not Players:GetPlayerFromCharacter(v) then trackNPC(v, v:FindFirstChildOfClass("Humanoid")) end
        end
    elseif v:IsA("BasePart") then
        local nm = v.Name
        if S.NPC.Enabled and X.STRICT then
            if nm == "Body" then
                local m = v.Parent
                if m and not Ents[m] and X.isTownsperson(m) then trackNPC(m, nil) end
            end
        elseif S.NPC.Enabled and (nm == "HumanoidRootPart" or nm == "Head" or nm == "Torso" or nm == "UpperTorso") then
            local m = v.Parent
            if m and m:IsA("Model") and not Ents[m] then
                local hum = m:FindFirstChildOfClass("Humanoid")
                if hum then trackNPC(m, hum)
                elseif m:FindFirstChild("Head") and (m:FindFirstChild("Torso") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart")) then trackNPC(m, nil) end
            end
        end
        if S.Car.Enabled and v:IsA("Seat") and (nm == "DriveSeat" or nm:find("^Seat_")) then
            -- jalur persis (DriveSeat + Wheels)
            local m = X.exactCar(v)
            if m and not Ents[m] then
                local seat = m:FindFirstChild("DriveSeat") or v
                X.E.add(Ents, m, {kind = "Car", ref = seat, sub = X.carSub(m)})
                return
            end
        end
        -- jalur lama (tebakan wheel/seat) cuma buat game lain; di Patrol Sim kursi kantor/bangku bisa salah kedetek jadi mobil
        if S.Car.Enabled and not X.STRICT then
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
                            if ok and okS and sz.Magnitude < 150 then X.E.add(Ents, m, {kind = "Car", ref = ref}) else Rejected[m] = tick() end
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
            if n % 500 == 0 then task.wait() end
            pcall(consider, v)
        end
    end)
    scanning = false
end
local function isDead(hum) return hum and hum.Health <= 0 and hum:GetState() == Enum.HumanoidStateType.Dead end
local function npcBox(m, root)
    local ok, cf, sz = pcall(m.GetBoundingBox, m)
    if ok and sz.Y > 2 and sz.Y < 25 and sz.X < 25 and sz.Z < 25 then return cf, sz end
    return root.CFrame * CFrame.new(0, -0.2, 0), CHAR_SIZE
end

--// RADAR
X.radarBG = draw("Circle", {Filled = true, NumSides = 64, Transparency = 0.5, Color = Color3.fromRGB(10, 10, 14), Visible = false})
X.radarRing = draw("Circle", {Filled = false, NumSides = 48, Thickness = 1, Color = C.Border, Transparency = 0.6, Visible = false})
X.radarSweep = draw("Line", {Thickness = 1.5, Color = C.Accent, Transparency = 0.5, Visible = false})
X.radarOut = draw("Circle", {Filled = false, NumSides = 64, Thickness = 1.5, Color = C.Accent, Visible = false})
X.radarH = draw("Line", {Thickness = 1, Color = C.Border, Visible = false})
X.radarV = draw("Line", {Thickness = 1, Color = C.Border, Visible = false})
X.radarSelf = draw("Square", {Filled = true, Size = Vector2.new(6, 6), Color = Color3.new(1, 1, 1), Visible = false})
X.radarDots = {}
for i = 1, 80 do X.radarDots[i] = draw("Circle", {Filled = true, NumSides = 12, Radius = 3, Visible = false}) end
reg(function(c) X.radarOut.Color = c X.radarSweep.Color = c end)
function X.radarCenter()
    local vp = Camera.ViewportSize
    local r = M.RadarSize / 2
    return Vector2.new(math.clamp(vp.X * M.RadarPosX / 100, r, vp.X - r), math.clamp(vp.Y * M.RadarPosY / 100, r, vp.Y - r)), r
end
local function updateRadar()
    local on = M.Radar and G.Enabled
    X.radarRing.Visible = on X.radarSweep.Visible = on X.radarBG.Visible = on X.radarOut.Visible = on X.radarSelf.Visible = on X.radarH.Visible = on X.radarV.Visible = on
    local used = 0
    if on then
        local c, r = X.radarCenter()
        X.radarBG.Position = c X.radarBG.Radius = r X.radarBG.Transparency = M.RadarAlpha
        X.radarRing.Position = c X.radarRing.Radius = r * 0.5
        local sa = (tick() * 2.4) % (math.pi * 2)
        X.radarSweep.From = c X.radarSweep.To = c + Vector2.new(math.sin(sa), -math.cos(sa)) * r
        X.radarOut.Position = c X.radarOut.Radius = r
        X.radarSelf.Position = c - Vector2.new(3, 3)
        X.radarH.From = Vector2.new(c.X - r, c.Y) X.radarH.To = Vector2.new(c.X + r, c.Y)
        X.radarV.From = Vector2.new(c.X, c.Y - r) X.radarV.To = Vector2.new(c.X, c.Y + r)
        local cf = Camera.CFrame
        local ds = M.RadarDot
        local function add(pos, col)
            if used >= #X.radarDots then return end
            local v
            if M.RadarRotate then
                local rel = cf:PointToObjectSpace(pos)
                v = Vector2.new(rel.X, rel.Z)
            else
                local rel = pos - cf.Position
                v = Vector2.new(rel.X, rel.Z)
            end
            v = v / M.RadarRange * r
            local m = v.Magnitude
            if m > r - 4 then v = v * ((r - 4) / m) end -- tahan di dalam lingkaran radar
            used = used + 1
            local dd = X.radarDots[used]
            dd.Radius = ds / 2 dd.Position = c + v dd.Color = col dd.Visible = true
        end
        if S.Player.Enabled then
            for plr in pairs(PEnts) do
                local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if h then local tmr = X.teamOf(plr) add(h.Position, tmr.key ~= "OTHER" and tmr.col or S.Player.Color) end
            end
        end
        for m, e in pairs(Ents) do
            if used >= #X.radarDots then break end
            if S[e.kind].Enabled and e.px then -- posisi di-cache engine ESP (tanpa FindFirstChild per entity per frame)
                if e.kind == "NPC" then add(Vector3.new(e.px, e.py, e.pz), (e.armed and S.NPC.ShowArmed) and S.NPC.ArmedColor or S.NPC.Color)
                else add(Vector3.new(e.px, e.py, e.pz), e.sub == "Police" and S.Car.PoliceColor or S.Car.Color) end
            end
        end
    end
    for i = used + 1, #X.radarDots do X.radarDots[i].Visible = false end
end
--// geser radar pakai drag (aktifkan "Geser radar" di tab Visual)
conn(UIS.InputBegan, function(i)
    if not M.RadarDrag or not M.Radar then return end
    if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
    local c, r = X.radarCenter()
    local p = Vector2.new(i.Position.X, i.Position.Y)
    if math.abs(p.X - c.X) <= r and math.abs(p.Y - c.Y) <= r then X.radarDragging = true end
end)
conn(UIS.InputChanged, function(i)
    if not X.radarDragging then return end
    if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
    local vp = Camera.ViewportSize
    M.RadarPosX = math.clamp(i.Position.X / vp.X * 100, 0, 100)
    M.RadarPosY = math.clamp(i.Position.Y / vp.Y * 100, 0, 100)
end)
conn(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then X.radarDragging = false end
end)

--// VISUAL EXTRAS
local cross = {}
for i = 1, 4 do cross[i] = draw("Line", {Thickness = 1, Color = Color3.new(1, 1, 1), Visible = false}) end
local wm = draw("Text", {Outline = true, Size = 14, Color = C.Accent, Visible = false})
reg(function(c) wm.Color = c end)
local fps = 60
local orig = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, FogEnd = Lighting.FogEnd}
X.origGravity = Workspace.Gravity
X.origZoom = LP.CameraMaxZoomDistance
function X.restoreLighting() for k, v in pairs(orig) do pcall(function() Lighting[k] = v end) end end

X.COL = {red = Color3.fromRGB(255, 55, 55), orange = Color3.fromRGB(255, 150, 45), blue = Color3.fromRGB(80, 200, 255),
    yellow = Color3.fromRGB(255, 230, 60), purple = Color3.fromRGB(200, 90, 255), green = Color3.fromRGB(80, 255, 140),
    pink = Color3.fromRGB(255, 130, 170), grey = Color3.fromRGB(175, 175, 190), vis = Color3.fromRGB(90, 255, 120)}
function X.visible(from, to, ch)
    local rp = X.rayParams
    if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude X.rayParams = rp end
    rp.FilterDescendantsInstances = {LP.Character, Camera}
    local r = Workspace:Raycast(from, to - from, rp)
    return r == nil or r.Instance:IsDescendantOf(ch)
end
--// HUD ancaman di atas layar: jumlah NPC bersenjata / tembakan / mobil curian / BOLO + jarak terdekat
function X.drawHud(c)
    local h = X.hud
    if not h then
        h = {bg = draw("Square", {Filled = true, Color = Color3.fromRGB(12, 12, 18), Transparency = 0.68, Visible = false}),
            bar = draw("Square", {Filled = true, Visible = false}),
            txt = draw("Text", {Center = true, Outline = true, Size = 14, Visible = false})}
        X.hud = h
    end
    local total = c.armed + c.shooting + c.stolen + c.bolo
    local on = G.ThreatHUD and G.Enabled and total > 0
    h.bg.Visible, h.bar.Visible, h.txt.Visible = on, on, on
    if not on then return end
    local parts = {}
    if c.shooting > 0 then parts[#parts + 1] = "SHOOTING " .. c.shooting end
    if c.armed > 0 then parts[#parts + 1] = "ARMED " .. c.armed end
    if c.stolen > 0 then parts[#parts + 1] = "CURIAN " .. c.stolen end
    if c.bolo > 0 then parts[#parts + 1] = "BOLO " .. c.bolo end
    local txt = table.concat(parts, "   ") .. (c.near and ("   |   terdekat " .. math.floor(c.near) .. "m") or "")
    local vp = Camera.ViewportSize
    local okb, bw = pcall(function() return h.txt.TextBounds.X end)
    local w = ((okb and bw and bw > 0) and bw or #txt * 7.5) + 28
    local pulse = 0.5 + 0.5 * math.sin(tick() * 8)
    local col = (c.shooting > 0 or c.stolen > 0) and X.COL.red or X.COL.orange
    h.bg.Position = Vector2.new(vp.X / 2 - w / 2, 44) h.bg.Size = Vector2.new(w, 26)
    h.bar.Position = Vector2.new(vp.X / 2 - w / 2, 44) h.bar.Size = Vector2.new(3, 26) h.bar.Color = col:Lerp(Color3.new(1, 1, 1), pulse * 0.5)
    h.txt.Text = txt h.txt.Color = Color3.new(1, 1, 1) h.txt.Position = Vector2.new(vp.X / 2 + 1, 49)
end


--// ================= ESP ENGINE v10 -- bagian 2: entity manager, scheduler, visibility, step =================
do
local E = X.E
local floor, max, min, abs, clamp = math.floor, math.max, math.min, math.abs, math.clamp
local CLOCK = os.clock
local pk = E.pk
local CARD_FALLBACK = Color3.fromRGB(10, 17, 32)

--// ---------------------------------------------------------------- Entity Manager
--// registry TANPA objek Drawing: record murni data. Drawing baru dipegang saat entity benar-benar digambar (lewat pool).
E.cmVer, E.loadPrev, E.slow, E.fullCards, E.frameBudget = 0, 0, 1, 22, 0.007
E.cnt = {armed = 0, shooting = 0, stolen = 0, bolo = 0, near = nil}
E.tcnt = {SWAT = 0, K9 = 0, HWY = 0, SHERIFF = 0, POLICE = 0, OTHER = 0}
E.pd, E.nPd, E.pd2 = {}, 0, {}
E.avis = {Player = true, NPC = true, Car = true}

function E.add(reg, key, rec)
    local old = reg[key]
    if old then return old end
    E.uidN = E.uidN + 1
    rec.uid, rec.key, rec.reg, rec.s, rec.nextT, rec.shown = E.uidN, key, reg, {}, 0, false
    rec.isChar = rec.kind ~= "Car"
    rec.cfg = S[rec.kind]
    E.nList = E.nList + 1
    rec.li = E.nList
    E.list[E.nList] = rec
    reg[key] = rec
    return rec
end
function E.unlink(rec)
    E.relAll(rec)
    local i, n = rec.li, E.nList
    if i and E.list[i] == rec then
        local last = E.list[n]
        E.list[i] = last
        last.li = i
        E.list[n] = nil
        E.nList = n - 1
    end
    rec.li, rec.vm, rec.vmS, rec.root, rec.model, rec.hum, rec.occ, rec.parts, rec.boneModel, rec.animator = nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
    rec.cm, rec.wc = nil, nil
    E.st.removed = E.st.removed + 1
end
--// hapus aman: kalau frame sedang berjalan, ditunda sampai akhir frame (loop tidak pernah memegang record yang dibuang)
function E.remove(reg, key)
    local rec = reg[key]
    if not rec then return end
    reg[key] = nil
    if rec.dead then return end
    rec.dead, rec.vm = true, nil
    if E.inStep then E.pend[#E.pend + 1] = rec else E.unlink(rec) end
end
function E.flushPend()
    local p = E.pend
    for i = #p, 1, -1 do
        local rec = p[i]
        p[i] = nil
        if rec.li then E.unlink(rec) end
    end
end
--// penumpang mobil: disimpan di record mobil (dengan cap waktu), bukan tabel global per frame
function E.occSet(carModel, prec, text, col, driver, now)
    local car = Ents[carModel]
    if not car then return end
    local occ = car.occ
    if not occ then occ = {} car.occ = occ end
    local o = occ[prec]
    if not o then o = {} occ[prec] = o end
    o[1], o[2], o[3], o[4] = text, col, driver, now
end
local function Bp(parts, lines, text, c) parts[#parts + 1] = text lines[#lines + 1] = {text, c} end

local function newVm(rec)
    local vm = rec.vmS
    if not vm then vm = {ver = 0} rec.vmS = vm end
    vm.ver = vm.ver + 1
    vm.sub, vm.subCol, vm.cham, vm.weapon, vm.weaponCol, vm.speedText, vm.head, vm.look, vm.hum, vm.arrow = nil, nil, nil, nil, nil, nil, nil, nil, nil, false
    vm.threat = 0
    return vm
end

--// ---------------------------------------------------------------- builder data: PLAYER
function E.refPlayer(rec, now)
    local plr, cfg, CL = rec.plr, S.Player, X.COL
    local ch = plr.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    rec.cA, rec.cS, rec.cSt, rec.cB, rec.cNd, rec.tkey = 0, 0, 0, 0, nil, nil
    if not (G.Enabled and cfg.Enabled and hrp and hum and hum.Health > 0) then rec.vm = nil return end
    if G.TeamCheck and plr.Team and plr.Team == LP.Team then rec.vm = nil return end
    local tm = X.teamOf(plr)
    rec.tkey = tm.key
    if not X.teamShown(tm) then rec.vm = nil return end
    local pos = hrp.Position
    local dist = (E.camPos - pos).Magnitude
    rec.root, rec.model, rec.px, rec.py, rec.pz, rec.dist, rec.rad = hrp, ch, pos.X, pos.Y, pos.Z, dist, 4
    if dist > G.MaxDistance then rec.vm = nil return end
    local rank = X.rankOf(plr)
    local seatPart = hum.SeatPart
    if seatPart then
        local cm = X.entCarOf(seatPart)
        if cm and X.carMergeOk(cm) then
            -- orang di dalam mobil: ESP digabung ke ESP mobil (muncul terpisah lagi begitu turun)
            E.occSet(cm, rec, (seatPart.Name == "DriveSeat" and "Sopir: " or "Penumpang: ") .. plr.DisplayName .. (rank and (" · " .. rank) or ""), CL.blue, seatPart.Name == "DriveSeat", now)
            rec.vm = nil
            return
        end
    end
    local vm = newVm(rec)
    vm.name, vm.flat, vm.head, vm.look, vm.hum = plr.DisplayName, plr.DisplayName, ch:FindFirstChild("Head"), true, hum
    vm.hpPct, vm.hpVal = hum.Health / math.max(hum.MaxHealth, 1), floor(hum.Health)
    local teamN = plr.Team and plr.Team.Name
    local unitTxt = plr:GetAttribute("Unit")
    local sp = {}
    if G.TeamBadge and tm.key ~= "OTHER" then sp[#sp + 1] = tm.full elseif teamN then sp[#sp + 1] = teamN end
    if rank then table.insert(sp, 1, rank) end
    if unitTxt and unitTxt ~= "" and tm.key ~= "SWAT" and tm.key ~= "K9" then sp[#sp + 1] = tostring(unitTxt) end
    local duty = plr:GetAttribute("DutyStatus")
    if duty and duty ~= "" and duty ~= "AVAILABLE" then sp[#sp + 1] = tostring(duty) end
    if plr:GetAttribute("NeedBackup") then sp[#sp + 1] = "BACKUP!" end
    if #sp > 0 then vm.sub, vm.subCol = table.concat(sp, " · "), tm.col end
    local lines = {}
    if plr.Name ~= plr.DisplayName then lines[#lines + 1] = {"@" .. plr.Name, CL.grey} end
    if seatPart then
        local cm = seatPart:FindFirstAncestorOfClass("Model")
        local cp = cm and X.plateOf(cm)
        lines[#lines + 1] = {"Di mobil: " .. (cm and cm.Name or "?") .. (cp and (" · " .. cp) or ""), CL.blue}
    end
    local tool = ch:FindFirstChildOfClass("Tool")
    if tool then
        local am = tool:GetAttribute("Ammo")
        vm.weapon = tool.Name .. (am and (" " .. tostring(am)) or "")
    end
    local v = hrp.AssemblyLinearVelocity
    local spd = Vector3.new(v.X, 0, v.Z).Magnitude
    if spd > 2 then vm.speedText = floor(spd * 0.626) .. "mph" end
    local col = G.TeamColor and tm.col or cfg.Color
    if cfg.VisCheck then
        if not rec.visT or now - rec.visT > 0.2 then rec.visT = now rec.vis = X.visible(E.camPos, pos, ch) end
        if rec.vis then col = CL.vis end
    end
    vm.col, vm.lines = col, lines
    rec.vm, rec.vmT = vm, now
end

--// ---------------------------------------------------------------- builder data: NPC (port persis logika lama, dijalankan bertahap)
function E.refNPC(rec, now, hot)
    local m, cfg, CL = rec.key, S.NPC, X.COL
    rec.cA, rec.cS, rec.cSt, rec.cB, rec.cNd = 0, 0, 0, 0, nil
    if not m:IsDescendantOf(Workspace) then E.remove(Ents, m) return end
    if Camera and m:IsDescendantOf(Camera) then E.remove(Ents, m) return end
    local myCh = LP.Character
    if m == myCh or m == E.myCarM or (myCh and m:IsDescendantOf(myCh)) then rec.vm = nil return end
    if not (G.Enabled and cfg.Enabled) then rec.vm = nil return end
    local hum = rec.hum
    if hum and not hum:IsDescendantOf(m) then hum = m:FindFirstChildOfClass("Humanoid") rec.hum = hum end
    local root = rec.root
    if not root or not root:IsDescendantOf(m) then
        root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Torso")
            or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Body") or m:FindFirstChild("Head") or m:FindFirstChildWhichIsA("BasePart")
        rec.root = root
    end
    rec.model = m
    if not root then rec.vm = nil return end
    if cfg.HideDead and isDead(hum) then rec.vm = nil return end
    local pos = root.Position
    local dist = (E.camPos - pos).Magnitude
    rec.px, rec.py, rec.pz, rec.dist = pos.X, pos.Y, pos.Z, dist
    if dist > G.MaxDistance then rec.vm = nil return end
    if rec.boxRel == nil or (hot and now - (rec.boxT or 0) > 0.7) then
        rec.boxT = now
        local ok, cf, sz = pcall(m.GetBoundingBox, m)
        if ok and sz.Y > 2 and sz.Y < 25 and sz.X < 25 and sz.Z < 25 then rec.boxRel, rec.boxSize = root.CFrame:ToObjectSpace(cf), sz
        else rec.boxRel, rec.boxSize = E.OFF_Y, CHAR_SIZE end
        rec.rad = rec.boxSize.Magnitude / 2 + 1
    end
    local lpT = rec.lpT
    if lpT and now > lpT then
        local dtt = now - lpT
        local a = 1 - math.exp(-dtt / 0.08)
        rec.spd = (rec.spd or 0) * (1 - a) + ((pos - rec.lpP).Magnitude / dtt) * a
    end
    rec.lpP, rec.lpT = pos, now
    if not rec.nextArm or now > rec.nextArm then
        rec.nextArm = now + (hot and 0.4 or 1.0)
        rec.wpnEvery = hot and 1 or 3
        rec.inCar = X.carAtPos(pos)
        pcall(X.readAnim, rec, m)
        pcall(refreshArmed, m, rec)
        pcall(refreshTags, m, rec, hum)
    end
    local pname = (hum and hum.DisplayName ~= "" and hum.DisplayName) or rec.pname
    if rec.pname == nil then
        rec.pname = false
        for k, v in pairs(m:GetAttributes()) do
            local kl = tostring(k):lower()
            if type(v) == "string" and v ~= "" and (kl == "displayname" or kl == "fullname" or kl == "name" or kl == "npcname") then rec.pname = v break end
        end
        pname = pname or (rec.pname or nil)
    end
    local spd = rec.spd or 0
    local mv = spd > 11 and "Lari" or (spd > 2.5 and "Jalan" or "Diam")
    local act = rec.act
    if not act and spd > 11 then act = "Berlari" elseif not act and spd > 2.5 then act = "Jalan" elseif not act then act = "Berdiri" end
    local nm = X.npcId(m, rec, pname)
    pname = nm
    local col = cfg.Color
    local t = rec.tags or {}
    local parts, lines = {}, {}
    local shooting = rec.shootUntil and now < rec.shootUntil
    local threat = 0
    if cfg.ShowArmed then
        if shooting then Bp(parts, lines, "SHOOTING", CL.red) threat = 2 end
        if rec.armed then Bp(parts, lines, "ARMED", CL.orange) threat = math.max(threat, 1) end
        if t.Attack and not shooting then Bp(parts, lines, "MENYERANG", CL.red) threat = 2 end
    end
    if HLP.Tags then
        if t.Arrest then Bp(parts, lines, "BORGOL", CL.blue) end
        if t.Surrender then Bp(parts, lines, "MENYERAH", CL.yellow) end
        if t.Detain then Bp(parts, lines, "TAHAN", CL.yellow) end
        if t.Fight then Bp(parts, lines, "BERKELAHI", CL.orange) threat = math.max(threat, 1) end
        if t.Shot then Bp(parts, lines, "KENA TEMBAK", CL.pink)
        elseif t.Down then Bp(parts, lines, "ROBOH", CL.pink)
        elseif t.Injured then Bp(parts, lines, "LUKA", CL.pink) end
        if t.Hit then Bp(parts, lines, "DITABRAK", CL.pink) end
        if t.Panic then Bp(parts, lines, "PANIK", CL.grey) end
        if t.Bolo then Bp(parts, lines, "BOLO", CL.purple) threat = math.max(threat, 2) end
    end
    if rec.inCar and X.carMergeOk(rec.inCar) then
        local cs = rec.inCar:FindFirstChild("DriveSeat")
        local drv = cs and (pos - cs.Position).Magnitude < 3.5
        E.occSet(rec.inCar, rec, (drv and "Sopir NPC" or "Penumpang NPC") .. (#parts > 0 and (" [" .. table.concat(parts, "|") .. "]") or ""), CL.grey, drv, now)
        rec.vm = nil
        return
    end
    local flat = nm .. " · " .. mv
    if pname then flat = pname .. " (" .. act .. ") · " .. mv end
    if #parts > 0 then flat = flat .. " [" .. table.concat(parts, "|") .. "]" end
    if HLP.ShowRaw and rec.raw and rec.raw[1] then flat = flat .. " {" .. rec.raw[1] .. "}" lines[#lines + 1] = {"{" .. rec.raw[1] .. "}", CL.grey} end
    while #lines > 4 do table.remove(lines) end
    if cfg.ShowArmed and shooting then col = CL.red
    elseif cfg.ShowArmed and (t.Attack or rec.armed) then col = cfg.ArmedColor
    elseif HLP.Tags and (t.Fight or t.Stab) then col = cfg.ArmedColor
    elseif HLP.Tags and t.Arrest then col = CL.blue
    elseif HLP.Tags and (t.Detain or t.Surrender) then col = CL.yellow
    elseif HLP.Tags and (t.Shot or t.Down) then col = Color3.fromRGB(255, 120, 120)
    elseif HLP.Tags and t.Bolo then col = CL.purple end
    local vm = newVm(rec)
    vm.name, vm.flat, vm.lines, vm.threat, vm.arrow, vm.col = nm, flat, lines, threat, (threat >= 1 and cfg.ShowArmed) and true or false, col
    vm.sub = act .. " · " .. mv
    vm.subCol = spd > 11 and CL.orange or CL.grey
    if threat >= 1 then vm.subCol = col end
    if cfg.ShowArmed and rec.armed then
        vm.weapon = rec.weaponName or "Armed"
        vm.weaponCol = shooting and CL.red or CL.orange
        if cfg.ArmedChams then vm.cham = (shooting or t.Attack) and CL.red or cfg.ArmedColor end
        rec.cA, rec.cNd = 1, dist
    end
    if not vm.weapon and cfg.Tool then
        local tool = m:FindFirstChildOfClass("Tool")
        if tool then vm.weapon = tool.Name end
    end
    if shooting then rec.cS = 1 end
    if t.Bolo then rec.cB = 1 end
    vm.head = m:FindFirstChild("Head")
    vm.hum = hum
    if hum then vm.hpPct, vm.hpVal = hum.Health / math.max(hum.MaxHealth, 1), floor(hum.Health) end
    rec.vm, rec.vmT = vm, now
end

--// ---------------------------------------------------------------- builder data: CAR
function E.refCar(rec, now, hot)
    local m, cfg, CL = rec.key, S.Car, X.COL
    rec.cA, rec.cS, rec.cSt, rec.cB, rec.cNd = 0, 0, 0, 0, nil
    if not m:IsDescendantOf(Workspace) then E.remove(Ents, m) return end
    if Camera and m:IsDescendantOf(Camera) then E.remove(Ents, m) return end
    local myCh = LP.Character
    if m == myCh or m == E.myCarM or (myCh and m:IsDescendantOf(myCh)) then rec.vm = nil return end
    if not (G.Enabled and cfg.Enabled) then rec.vm = nil return end
    rec.model, rec.root = m, rec.ref or m
    local pv = m:GetPivot()
    if rec.boxRel == nil or (hot and now - (rec.boxT or 0) > 1.5) then
        rec.boxT = now
        local ok, cf, size = pcall(m.GetBoundingBox, m)
        if not ok then rec.vm = nil return end
        rec.boxRel, rec.boxSize = pv:ToObjectSpace(cf), size
        rec.rad = size.Magnitude / 2 + 1
    end
    local pos = (pv * rec.boxRel).Position
    local dist = (E.camPos - pos).Magnitude
    rec.px, rec.py, rec.pz, rec.dist = pos.X, pos.Y, pos.Z, dist
    if dist > G.MaxDistance then rec.vm = nil return end
    if rec.sub == "Police" and not cfg.ShowPolice then rec.vm = nil return end
    if not rec.nextArm or now > rec.nextArm then rec.nextArm = now + (hot and 0.8 or 1.6) pcall(refreshTags, m, rec, nil) end
    local police = rec.sub == "Police"
    if not rec.titleT or now - rec.titleT > 1.5 then
        rec.titleT = now
        local title = (m.Name == "CivCar" and "Mobil sipil") or m.Name
        for k, v in pairs(m:GetAttributes()) do
            local kl = tostring(k):lower()
            if type(v) == "string" and v ~= "" and (kl == "displayname" or kl == "carname" or kl == "vehiclename" or kl == "model" or kl == "make") then title = v break end
        end
        rec.title = title
    end
    local title = rec.title
    local nm, col = title, cfg.Color
    if police then col = cfg.PoliceColor nm = title .. (rec.subName and (" [" .. rec.subName .. "]") or " [POLISI]") end
    if rec.plate then nm = nm .. " · " .. rec.plate .. (rec.plateState and (" " .. rec.plateState) or "") end
    local t = rec.tags or {}
    local parts, lines = {}, {}
    local threat, tcol = 0, nil
    if HLP.Tags and cfg.Flags ~= false then
        local function T(level, c) if level > threat then threat, tcol = level, c end end
        if t.Stolen then Bp(parts, lines, "MOBIL CURIAN", CL.red) T(2, CL.red) rec.cSt = 1 end
        if t.Warrant then Bp(parts, lines, "WARRANT", CL.red) T(2, CL.red) end
        if t.Pursuit then Bp(parts, lines, "PURSUIT", CL.red) T(2, CL.red) end
        if t.Search then Bp(parts, lines, "DICARI", CL.orange) T(1.5, CL.orange) end
        if t.Bolo then Bp(parts, lines, "BOLO", CL.purple) T(2, CL.purple) rec.cB = 1 end
        if t.FakePlate then Bp(parts, lines, "PLAT PALSU", CL.orange) T(1, CL.orange) end
        if t.Suspended then Bp(parts, lines, "SUSPEND", CL.orange) T(1, CL.orange) end
        if t.Expired then Bp(parts, lines, "LISENSI/REG EXPIRED", CL.yellow) T(1, CL.yellow) end
        if t.NoIns then Bp(parts, lines, "TANPA ASURANSI", CL.yellow) T(1, CL.yellow) end
        if t.Impaired then Bp(parts, lines, "SOPIR MABUK", CL.orange) T(1, CL.orange) end
        if t.Contraband then Bp(parts, lines, "BARANG ILEGAL", CL.orange) T(1, CL.orange) end
        if t.NpcDriver then Bp(parts, lines, "SOPIR NPC", CL.grey) end
    end
    local gcol
    if cfg.Grappler ~= false then
        if not rec.nextGr or now > rec.nextGr then rec.nextGr = now + 0.4 rec.gr = X.grapplerStatus(m) end
        local gr = rec.gr
        if gr then
            local gc = gr.kind == "hit" and CL.red or CL.orange
            Bp(parts, lines, gr.text, gc)
            gcol = gc
            if gr.kind == "hit" and 2 > threat then threat, tcol = 2, gc end
        end
    end
    if m:GetAttribute("CivParked") == true then Bp(parts, lines, "PARKIR", CL.grey) end
    local flat = nm
    if #parts > 0 then flat = nm .. " [" .. table.concat(parts, "|") .. "]" end
    if gcol then col = gcol end
    if tcol then col = tcol end
    if HLP.ShowRaw and rec.raw and rec.raw[1] then flat = flat .. " {" .. rec.raw[1] .. "}" lines[#lines + 1] = {"{" .. rec.raw[1] .. "}", CL.grey} end
    local vm = newVm(rec)
    vm.name, vm.flat, vm.threat, vm.arrow, vm.col = title, flat, threat, threat >= 2, col
    local pstr = rec.plate and ("Plat/Seri: " .. rec.plate .. (rec.plateState and (" " .. rec.plateState) or "")) or "Plat tidak terbaca"
    if police then vm.sub, vm.subCol = (rec.subName or "Unit polisi") .. " · " .. pstr, CL.green
    else vm.sub, vm.subCol = pstr, rec.plate and Color3.fromRGB(235, 235, 245) or CL.grey end
    -- penumpang (dikumpulkan dari record orang yang duduk di mobil ini; entri basi > 1.5 dtk dibuang)
    local occ = rec.occ
    local occRows
    if occ then
        local drv, oth
        for prec, o in pairs(occ) do
            if prec.dead or now - o[4] > 1.5 then occ[prec] = nil
            elseif o[3] then drv = drv or {} drv[#drv + 1] = o
            else oth = oth or {} oth[#oth + 1] = o end
        end
        if drv or oth then
            occRows = {}
            if drv then for i = 1, #drv do occRows[#occRows + 1] = drv[i] end end
            if oth then for i = 1, #oth do occRows[#occRows + 1] = oth[i] end end
        end
    end
    if occRows then
        for i = #occRows, 1, -1 do table.insert(lines, 1, {occRows[i][1], occRows[i][2]}) end
    elseif rec.driver then table.insert(lines, 1, {"Sopir: " .. rec.driver, CL.grey}) end
    while #lines > 4 do table.remove(lines) end
    vm.lines = lines
    local ref = rec.ref
    if ref and ref.Parent then
        local sp = ref.AssemblyLinearVelocity.Magnitude * 0.626
        if sp > 1 then vm.speedText = floor(sp) .. "mph" end
    end
    if cfg.ThreatChams ~= false and threat >= 2 then vm.cham = tcol end
    if threat >= 2 then rec.cNd = dist end
    rec.vm, rec.vmT = vm, now
end

--// ---------------------------------------------------------------- Update Scheduler (bertahap, dibatasi waktu)
local function isHot(rec, now) return now - (rec.hotT or -9) < 0.6 end
function E.refresh(rec, now)
    local hot = isHot(rec, now)
    local k = rec.kind
    local ok, err
    if k == "Player" then ok, err = pcall(E.refPlayer, rec, now)
    elseif k == "NPC" then ok, err = pcall(E.refNPC, rec, now, hot)
    else ok, err = pcall(E.refCar, rec, now, hot) end
    if not ok then
        E.st.errs = E.st.errs + 1
        rec.vm = nil
        if not X.warnE then X.warnE = true warn("[DRAXX] ESP data: " .. tostring(err)) end
        rec.nextT = now + 2
        return
    end
    local base = hot and 0.12 or ((rec.dist or 0) < G.MaxDistance and 0.8 or 1.6)
    rec.nextT = now + base * E.slow + (rec.uid % 7) * 0.01
end
--// putar daftar entity; hentikan begitu anggaran waktu habis (sisanya frame berikut). Tidak ada scan penuh per frame.
function E.slice(now, budget)
    local n = E.nList
    if n == 0 then return end
    local list, i, t0 = E.list, E.cur, CLOCK()
    for _ = 1, n do
        i = i + 1
        if i > n then i = 1 end
        local rec = list[i]
        if rec and not rec.dead and now >= rec.nextT then
            E.refresh(rec, now)
            if CLOCK() - t0 > budget then break end
        end
    end
    E.cur = i
    E.st.sliceMs = (CLOCK() - t0) * 1000
end

--// ---------------------------------------------------------------- Visibility Manager
local function byKey(a, b) return a.ck < b.ck end
local function anyVisual(c)
    return (c.Box3D or c.Box2D or c.Corner or c.Fill or c.Name or c.Distance or c.Health or c.Tool or c.Tracer
        or c.Skeleton or c.HeadDot or c.Chams or c.Look or c.ArmedChams or c.ThreatChams ~= false) and true or false
end
local HB = {}
function E.cull(now, cx, cy, cz)
    local list, cand, arrows = E.list, E.cand, E.arrows
    local maxD = G.MaxDistance
    local maxD2, arrR = maxD * maxD, G.ArrowRange
    local arr2 = arrR * arrR
    local lx, ly, lz, rx, ry, rz, ux, uy, uz = E.lx, E.ly, E.lz, E.rx, E.ry, E.rz, E.ux, E.uy, E.uz
    local tanH, tanV = E.tanH, E.tanV
    local avis = E.avis
    local nC, nA = 0, 0
    for i = 1, E.nList do
        local rec = list[i]
        local vm = rec.vm
        if vm and not rec.dead and rec.cfg.Enabled and (rec.hideUntil or 0) < now then
            local dx, dy, dz = rec.px - cx, rec.py - cy, rec.pz - cz
            local d2 = dx * dx + dy * dy + dz * dz
            if d2 <= maxD2 then
                local R = rec.rad or 4
                local f = dx * lx + dy * ly + dz * lz
                local inView = false
                if avis[rec.kind] and f + R > 0 then
                    local mg = rec.pdrawn and 1.35 or 1.15
                    local fr = f + R
                    if abs(dx * rx + dy * ry + dz * rz) <= fr * tanH * mg + R and abs(dx * ux + dy * uy + dz * uz) <= fr * tanV * mg + R then inView = true end
                end
                if inView then
                    rec.hotT = now
                    rec.ck = rec.pdrawn and d2 * 0.8 or d2   -- sticky: yang sedang digambar sedikit diprioritaskan (anti kedip)
                    nC = nC + 1
                    cand[nC] = rec
                elseif vm.arrow and rec.cfg.Arrow ~= false and d2 <= arr2 and nA < 12 then
                    nA = nA + 1
                    arrows[nA] = rec
                end
            end
        end
    end
    -- kalau kandidat sangat banyak, buang yang paling jauh dengan histogram (murah) sebelum sort
    if nC > 200 then
        for b = 1, 64 do HB[b] = 0 end
        local bw = maxD2 / 64
        for i = 1, nC do local b = floor(cand[i].ck / bw) + 1 if b > 64 then b = 64 end HB[b] = HB[b] + 1 end
        local cum, cut = 0, 64
        for b = 1, 64 do cum = cum + HB[b] if cum >= 160 then cut = b break end end
        local w = 0
        for i = 1, nC do
            local rec = cand[i]
            if floor(rec.ck / bw) + 1 <= cut then w = w + 1 cand[w] = rec end
        end
        for i = w + 1, nC do cand[i] = nil end
        nC = w
    end
    for i = nC + 1, #cand do cand[i] = nil end
    for i = nA + 1, #arrows do arrows[i] = nil end
    if nC > 1 then table.sort(cand, byKey) end
    E.nCand, E.nArrows = nC, nA
end

--// ---------------------------------------------------------------- Governor adaptif (FPS -> kualitas, batas gambar, anggaran waktu)
function E.panic() E.panicUntil = (E.now or 0) + 4 E.quality, E.cap, E.degT, E.upT = 0, 10, 0, 0 end
function E.govern(dt)
    dt = math.min(dt, 0.1)
    E.dtEma = (E.dtEma or 0.0167) * 0.92 + dt * 0.08
    local fps = 1 / E.dtEma
    local target = fps >= 52 and 3 or (fps >= 40 and 2 or (fps >= 28 and 1 or 0))
    local user = tonumber(M.EspMaxDraw) or 0
    if M.EspAdaptive == false then
        E.quality = 3
        E.cap = user > 0 and user or 56
        E.slow, E.fullCards, E.frameBudget = 1, 22, 0.012
        return
    end
    if (E.now or 0) < (E.panicUntil or 0) then E.quality = 0 end
    if target < E.quality then
        E.degT, E.upT = (E.degT or 0) + dt, 0
        if E.degT > 0.5 then E.quality, E.degT = E.quality - 1, 0 end
    elseif target > E.quality then
        E.upT, E.degT = (E.upT or 0) + dt, 0
        if E.upT > 2.5 then E.quality, E.upT = E.quality + 1, 0 end
    else
        E.degT, E.upT = 0, 0
    end
    local q = E.quality
    local capT = (q >= 3 and 56) or (q == 2 and 40) or (q == 1 and 26) or 14
    if user > 0 then capT = min(capT, user) end
    if (E.msEma or 0) > 7 then capT = min(capT, 20) end  -- engine sendiri terlalu mahal -> kurangi
    if E.cap < capT then E.cap = min(capT, E.cap + 2) elseif E.cap > capT then E.cap = max(capT, E.cap - 4) end
    E.fullCards = (q >= 3 and 22) or (q == 2 and 14) or (q == 1 and 8) or 4
    E.slow = (q >= 3 and 1) or (q == 2 and 1.3) or (q == 1 and 2) or 3
    E.frameBudget = (q >= 2 and 0.007) or 0.005
end

--// ---------------------------------------------------------------- agregasi HUD (jumlah ancaman) -- 5x per detik, bukan per frame
function E.agg(now)
    local c, tc = E.cnt, E.tcnt
    c.armed, c.shooting, c.stolen, c.bolo, c.near = 0, 0, 0, 0, nil
    for k in pairs(tc) do tc[k] = 0 end
    for i = 1, E.nList do
        local rec = E.list[i]
        if rec.vm and not rec.dead and now - (rec.vmT or -9) < 3 then
            c.armed, c.shooting, c.stolen, c.bolo = c.armed + (rec.cA or 0), c.shooting + (rec.cS or 0), c.stolen + (rec.cSt or 0), c.bolo + (rec.cB or 0)
            local nd = rec.cNd
            if nd and (not c.near or nd < c.near) then c.near = nd end
            local tk = rec.tkey
            if tk then tc[tk] = tc[tk] + 1 end
        end
    end
    X.threatN = c.armed + c.shooting + c.stolen + c.bolo
    X.cnt, X.tcnt = c, tc
end

--// ---------------------------------------------------------------- STEP: satu panggilan per frame dari RenderStepped utama
function E.stepInner(dt, camPos, now, rainbow)
    local t0 = CLOCK()
    local cam = Camera
    local vp = cam.ViewportSize
    local cf = cam.CFrame
    local look, right, up = cf.LookVector, cf.RightVector, cf.UpVector
    E.vpX, E.vpY, E.camPos, E.camCF, E.now, E.rainbow = vp.X, vp.Y, camPos, cf, now, rainbow
    E.lx, E.ly, E.lz, E.rx, E.ry, E.rz, E.ux, E.uy, E.uz = look.X, look.Y, look.Z, right.X, right.Y, right.Z, up.X, up.Y, up.Z
    local tv = math.tan(math.rad(cam.FieldOfView) / 2)
    E.tanV, E.tanH = tv, tv * (vp.X / math.max(vp.Y, 1))
    E.frameId = E.frameId + 1
    E.govern(dt)
    E.mk, E.mkDeadline, E.starved = (E.quality >= 2) and 48 or 16, t0 + 0.003, false
    E.nRects = 0
    E.loadPrev = E.st.cards
    E.st.cards = 0
    E.cardC = C.Card or G.CardColor or CARD_FALLBACK
    E.cardT = 1 - clamp(G.CardAlpha or 0.92, 0.05, 1)
    E.accSig = pk(C.Accent)
    E.cardSig = E.mix(E.mix(G.TextSize, M.EspCompact and 1 or 0), E.mix(floor(E.cardT * 100), E.mix(tonumber(M.EspDensity) or 65, (M.EspDetail ~= false and 1 or 0) + (M.EspSmart ~= false and 2 or 0) + (tonumber(M.EspMaxCards) or 0) * 4)))
    E.cardSig = E.mix(E.cardSig, (M.EspMode == "Full" and 1) or (M.EspMode == "Minimal" and 3) or 2)
    E.avis.Player, E.avis.NPC, E.avis.Car = anyVisual(S.Player), anyVisual(S.NPC), anyVisual(S.Car)
    E.myCarM = X.myCar()
    if E.myCarT ~= now then E.myCarT = now end

    X.refreshCarCache(now)
    E.slice(now, (E.quality >= 2) and 0.0012 or 0.0008)
    E.cull(now, camPos.X, camPos.Y, camPos.Z)

    local nC = E.nCand
    local cap = min(E.cap, nC)
    local fid = E.frameId
    local cand = E.cand
    for i = 1, cap do cand[i].sel = fid end
    local core = min(cap, 14)
    local drawn = 0
    local tr0 = CLOCK()
    local nPd = 0
    local pd = E.pd2
    for i = 1, cap do
        local rec = cand[i]
        if i > core and CLOCK() - t0 > E.frameBudget then E.st.late = (E.st.late or 0) + 1 break end
        if not rec.dead then
            local ok, res = pcall(E.renderRec, rec, i)
            if ok then
                if res then drawn = drawn + 1 end
            else
                E.st.errs = E.st.errs + 1
                rec.errN = (rec.errN or 0) + 1
                if not X.warnE then X.warnE = true warn("[DRAXX] ESP render: " .. tostring(res)) end
                if rec.errN >= 3 then rec.hideUntil, rec.errN = now + 5, 0 end
                E.relAll(rec)
            end
            if rec.shown then rec.pdrawn = true nPd = nPd + 1 pd[nPd] = rec end
        end
    end
    -- panah ancaman offscreen (maks 12)
    for i = 1, E.nArrows do
        local rec = E.arrows[i]
        if not rec.dead and rec.sel ~= fid then
            rec.sel = fid
            local ok, res = pcall(E.renderRec, rec, 999)
            if not ok then E.st.errs = E.st.errs + 1 E.relAll(rec) end
            if rec.shown then rec.pdrawn = true nPd = nPd + 1 pd[nPd] = rec end
        end
    end
    -- yang frame lalu digambar tapi sekarang tidak terpilih: lepas slotnya (kembali ke pool)
    local old = E.pd
    for i = 1, E.nPd do
        local rec = old[i]
        if rec.sel ~= fid then
            rec.pdrawn = false
            if rec.hasSlot then E.relAll(rec) end
        end
        old[i] = nil
    end
    for i = nPd + 1, #pd do pd[i] = nil end
    E.pd, E.pd2, E.nPd = pd, old, nPd
    E.st.drawn = drawn
    E.st.renderMs = (CLOCK() - tr0) * 1000

    E.flushPend()
    if now - (E.aggT or 0) > 0.2 then E.aggT = now E.agg(now) end
    if now - (E.trimT or 0) > 3 then E.trimT = now E.trim() end
    if E.starved then E.st.starved = E.st.starved + 1 end
    local ms = (CLOCK() - t0) * 1000
    E.st.stepMs = ms
    E.msEma = (E.msEma or ms) * 0.95 + ms * 0.05
    X.espLoad = E.st.cards
end
function E.step(dt, camPos, now, rainbow)
    if not G.Enabled then
        if not E.idle then E.flush() E.idle = true end   -- ESP OFF: lepas semua, lalu tidak ada pekerjaan lagi
        return
    end
    if E.inStep then return end
    E.idle = false
    E.inStep = true
    local ok, err = pcall(E.stepInner, dt, camPos, now, rainbow)
    E.inStep = false
    if not ok then
        E.st.errs = E.st.errs + 1
        E.flushPend()
        if not X.warnE then X.warnE = true warn("[DRAXX] ESP: " .. tostring(err)) end
    end
end
function E.stats()
    local a = E.audit()
    return string.format("E q%d cap%d ent%d cand%d drawn%d cards%d | draw %d free %d | step %.1fms (render %.1f)", E.quality, E.cap, E.nList, E.nCand, E.st.drawn, E.st.cards, a.total, a.free, E.st.stepMs, E.st.renderMs)
end
X.cnt, X.tcnt = E.cnt, E.tcnt
end -- do (ESP ENGINE v10 bagian 2)

local function frame(dt)
    Camera = Workspace.CurrentCamera
    fps = fps + ((1 / math.max(dt, 0.001)) - fps) * 0.1
    X.fps = fps
    local camPos = Camera.CFrame.Position
    local rainbow = G.Rainbow and Color3.fromHSV(tick() % 5 / 5, 1, 1) or nil
    local now = tick()
    --// ESP: satu panggilan engine (scan/proses/render dipisah & dibatasi waktu di dalamnya)
    X.E.step(dt, camPos, now, rainbow)
    X.drawHud(X.E.cnt)
    updateRadar()
    drawEvidence(camPos)

    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local segs = {{cx - 12, cy, cx - 4, cy}, {cx + 4, cy, cx + 12, cy}, {cx, cy - 12, cx, cy - 4}, {cx, cy + 4, cx, cy + 12}}
    for i, l in ipairs(cross) do
        l.Visible = M.Crosshair
        if M.Crosshair then l.From = Vector2.new(segs[i][1], segs[i][2]) l.To = Vector2.new(segs[i][3], segs[i][4]) end
    end
    wm.Visible = M.Watermark
    if M.Watermark then
        wm.Text = "DRAXX | " .. math.floor(fps) .. " FPS | " .. #Players:GetPlayers() .. " players"
        wm.Position = Vector2.new(vp.X - 240, 40)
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

--// TELEPORT / MOVEMENT HELPERS
X.waypoints = {}
X.flyUp, X.flyDown = false, false
local function myRoot() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
--// mobil yg lagi dikendarai (Humanoid.SeatPart -> Model yg punya DriveSeat)
function X.myCar()
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local seat = h and h.SeatPart
    if not seat then return nil end
    local m = seat:FindFirstAncestorOfClass("Model")
    while m do
        if m:FindFirstChild("DriveSeat") or m:FindFirstChild("Wheels") then return m end
        m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
    end
    return seat:FindFirstAncestorOfClass("Model")
end
function X.vecOf(o)
    if typeof(o) == "Vector3" then return o end
    if typeof(o) == "CFrame" then return o.Position end
end
local function tpPos(pos)
    local r = myRoot()
    if not r then return false end
    local car = X.myCar()
    if car and car.Parent then
        -- mobil ikut ke-TP: pindahkan seluruh model, pemain tetap duduk
        local ok = pcall(function()
            local cf = car:GetPivot()
            local target = CFrame.new(pos + Vector3.new(0, 4, 0)) * (cf - cf.Position)
            for _, d in ipairs(car:GetDescendants()) do
                if d:IsA("BasePart") then d.AssemblyLinearVelocity = Vector3.zero d.AssemblyAngularVelocity = Vector3.zero end
            end
            car:PivotTo(target)
        end)
        if ok then return true end
    end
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
            if h then local d = (h.Position - r.Position).Magnitude if not bd or d < bd then bd = d best = h.Position end end
        end
    else
        for m, e in pairs(Ents) do
            if e.kind == kind and m.Parent then
                local ok, cf = pcall(m.GetPivot, m)
                if ok then local d = (cf.Position - r.Position).Magnitude if d > 5 and (not bd or d < bd) then bd = d best = cf.Position end end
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
    if not p or X.specTarget == p then
        X.specTarget = nil
        if own then Camera.CameraSubject = own end
        notify("Spectate off")
        return
    end
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if h then X.specTarget = p Camera.CameraSubject = h notify("Spectate " .. p.DisplayName) end
end
local function follow(p)
    if X.followTarget == p then X.followTarget = nil notify("Follow off") else X.followTarget = p notify("Follow " .. p.DisplayName) end
end
function X.flyBtn(txt, y, setter)
    local b = make("TextButton", {Size = UDim2.fromOffset(48, 48), Position = UDim2.new(1, -66, 0.5, y), BackgroundColor3 = C.Panel,
        BackgroundTransparency = 0.1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Accent, Visible = false, AutoButtonColor = false}, gui)
    corner(b, 24)
    local st = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, b)
    reg(function(c) b.TextColor3 = c st.Color = c end)
    b.InputBegan:Connect(function(i) if isPress(i) then setter(true) tw(b, {BackgroundTransparency = 0.5}, 0.08) end end)
    b.InputEnded:Connect(function(i) if isPress(i) then setter(false) tw(b, {BackgroundTransparency = 0.1}, 0.1) end end)
    return b
end
X.upBtn = X.flyBtn("UP", -54, function(v) X.flyUp = v end)
X.dnBtn = X.flyBtn("DN", 4, function(v) X.flyDown = v end)
function X.stopFly()
    if X.flyBV then X.flyBV:Destroy() X.flyBV = nil end
    X.upBtn.Visible = false X.dnBtn.Visible = false
    X.flyUp, X.flyDown = false, false
end

--// SPEED HACK. Game sering nimpa WalkSpeed tiap frame (script sprint dll), jadi ada 3 metode:
--//  CFrame    : geser karakter sesuai arah jalan (gak peduli WalkSpeed ditimpa) <- default
--//  Velocity  : set kecepatan horizontal langsung
--//  WalkSpeed : set WalkSpeed di Stepped + Heartbeat + RenderStepped (3x per frame biar susah ditimpa)
function X.speedTick(dt, physics)
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end
    if not M.Speed then
        if X.origWS then hum.WalkSpeed = X.origWS X.origWS = nil end
        return
    end
    local mode = M.SpeedMode
    if mode == "WalkSpeed" then
        if not X.origWS then X.origWS = hum.WalkSpeed end
        if hum.WalkSpeed ~= M.SpeedValue then hum.WalkSpeed = M.SpeedValue end
        return
    end
    if X.origWS then hum.WalkSpeed = X.origWS X.origWS = nil end -- ganti metode: balikin WalkSpeed asli
    if not physics or hum.Sit or hum.Health <= 0 or M.Fly then return end
    local md = hum.MoveDirection
    if md.Magnitude < 0.05 then return end
    md = md.Unit
    if mode == "Velocity" then
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(md.X * M.SpeedValue, v.Y, md.Z * M.SpeedValue)
    else -- CFrame: tambah selisih antara target dan WalkSpeed bawaan game
        local extra = M.SpeedValue - hum.WalkSpeed
        if extra > 0 then root.CFrame = root.CFrame + md * extra * math.min(dt or 0.016, 0.1) end
    end
end

conn(RunService.Heartbeat, function(dt)
    if X.specTarget then
        local h = X.specTarget.Character and X.specTarget.Character:FindFirstChildOfClass("Humanoid")
        if h and Camera.CameraSubject ~= h then Camera.CameraSubject = h end
    end
    if X.followTarget and not X.followTarget.Parent then X.followTarget = nil end
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end
    if X.followTarget then
        local h = X.followTarget.Character and X.followTarget.Character:FindFirstChild("HumanoidRootPart")
        if h then root.CFrame = h.CFrame * CFrame.new(0, 0, 4) end
    end
    X.speedTick(dt, true)
    if M.JumpOn then hum.UseJumpPower = true hum.JumpPower = M.JumpValue end
    if M.GravityOn then Workspace.Gravity = M.GravityValue end
    if M.Fly then
        if not X.flyBV or X.flyBV.Parent ~= root then
            if X.flyBV then X.flyBV:Destroy() end
            X.flyBV = make("BodyVelocity", {Name = "DRAXXFly", MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero}, root)
        end
        X.upBtn.Visible = true X.dnBtn.Visible = true
        local md = hum.MoveDirection
        local look = Camera.CFrame.LookVector
        local vel = Vector3.zero
        if md.Magnitude > 0 then
            local flat = Vector3.new(look.X, 0, look.Z)
            local fwd = flat.Magnitude > 0 and md:Dot(flat.Unit) or 0
            vel = md * M.FlySpeed + Vector3.new(0, look.Y * M.FlySpeed * fwd, 0)
        end
        local up = X.flyUp or UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space)
        local dn = X.flyDown or UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftShift)
        vel = vel + Vector3.new(0, ((up and 1 or 0) - (dn and 1 or 0)) * M.FlySpeed, 0)
        X.flyBV.Velocity = vel
    elseif X.flyBV then X.stopFly() end
end)
conn(RunService.Stepped, function(_, dt)
    if M.Speed and M.SpeedMode == "WalkSpeed" then X.speedTick(dt, false) end
    if M.Noclip and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
    end
end)
conn(UIS.JumpRequest, function()
    if M.InfJump then
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
conn(LP.Idled, function() if M.AntiAFK then X.VirtualUser:CaptureController() X.VirtualUser:ClickButton2(Vector2.new()) end end)
conn(UIS.InputBegan, function(i, gp)
    if gp or not M.ClickTP then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local res = rayFrom(i.Position.X, i.Position.Y)
        if res then tpPos(res.Position) notify("Click TP") end
    end
end)

--// GAME INFO
local GI = {Name = "loading...", Creator = "-", Ready = false}
task.spawn(function()
    local ok, info = pcall(function() return X.MarketplaceService:GetProductInfo(game.PlaceId) end)
    if ok and info then
        GI.Name = info.Name or game.Name
        GI.Creator = (info.Creator and info.Creator.Name) or "-"
    else
        GI.Name = game.Name ~= "" and game.Name or "tidak bisa diambil"
    end
    GI.Ready = true
end)
local function detectMap()
    for _, n in ipairs({"Map", "map", "MAP", "World", "City", "Town", "Level", "Environment"}) do
        local o = Workspace:FindFirstChild(n)
        if o then return o.Name .. " (" .. o.ClassName .. ")" end
    end
    return GI.Name
end
local function getPing()
    local ok, v = pcall(function() return X.Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    return ok and (math.floor(v) .. " ms") or "-"
end
X.GI, X.getPing = GI, getPing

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
        if ty == "number" and (v ~= v or v == math.huge or v == -math.huge) then -- NaN/inf bikin JSONEncode gagal total
        elseif ty == "string" and utf8 and utf8.len(v) == nil then -- UTF-8 rusak: lewati, jangan sampai seluruh config gagal
        elseif ty == "boolean" or ty == "number" or ty == "string" then o[k] = v
        elseif typeof(v) == "Color3" then o[k] = {__c = {math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5)}} end
    end
    return o
end
X.AdminMsgs = {}
function X.cfgData()
    local U = {G = flat(G), M = flat(M), Player = flat(S.Player), NPC = flat(S.NPC), Car = flat(S.Car), H = flat(HLP), K = flat(HK),
        AIM = flat(X.AIM or {}), AK = flat(X.AK or {}), U = X.getUI and X.getUI() or nil, Ver = "9.5", Msgs = X.AdminMsgs, LG = flat(X.LGS or {}), AP = flat(X.AP or {}), OBJ = {pick = X.OBJ and X.OBJ.pick or false}}
    return U
end
local function saveCfg(silent)
    if not writefile then if silent ~= true then notify("writefile tidak support") end return end
    local okD, d = pcall(X.cfgData)
    if not okD then if silent ~= true then notify("Gagal susun config: " .. tostring(d):sub(1, 60)) end return end
    local okE, json = pcall(function() return X.HttpService:JSONEncode(d) end)
    if not okE then -- buang bagian yang bermasalah satu-satu, simpan sisanya
        local keep = {}
        for k, v in pairs(d) do if pcall(function() X.HttpService:JSONEncode(v) end) then keep[k] = v end end
        okE, json = pcall(function() return X.HttpService:JSONEncode(keep) end)
    end
    local ok = okE and pcall(function() writefile(CFG_FILE .. ".bak", json) writefile(CFG_FILE, json) end)
    if ok then X.lastSaved = json X.saveFail = 0 else X.saveFail = (X.saveFail or 0) + 1 end
    if silent ~= true then notify(ok and ("Config disimpan (" .. #json .. " byte)") or "Gagal simpan (writefile/JSON)") end
end
local function loadCfg(silent)
    if X.B.cfg == false then return false end
    X.cfgStatus = nil
    if not readfile then X.cfgStatus = "executor tidak punya readfile" return false end
    local data, existed, bad
    for _, fn in ipairs({CFG_FILE, CFG_FILE .. ".bak"}) do
        local has = false
        if isfile then has = isfile(fn) else has = pcall(readfile, fn) end
        if has then
            existed = true
            local okR, raw = pcall(readfile, fn)
            local okJ, dec = false, nil
            if okR and type(raw) == "string" and #raw > 2 then okJ, dec = pcall(function() return X.HttpService:JSONDecode(raw) end) end
            if okJ and type(dec) == "table" then data = dec X.cfgFrom = fn break end
            bad = okR and raw or bad
        end
    end
    if not data then
        if existed then
            X.cfgStatus = "file setelan rusak (disalin ke .bad)"
            if bad and writefile then pcall(writefile, CFG_FILE .. ".bad", bad) end
        else
            X.cfgStatus = "belum ada setelan tersimpan"
        end
        if silent ~= true then notify(X.cfgStatus) end
        return false
    end
    local function apply(dst, src)
        if not (src and dst) then return end
        for k, v in pairs(src) do
            if typeof(dst[k]) == "Color3" and type(v) == "table" and type(v.__c) == "table" then dst[k] = Color3.fromRGB(v.__c[1] or 255, v.__c[2] or 255, v.__c[3] or 255)
            elseif (dst[k] == nil or type(dst[k]) == type(v)) and (type(v) == "boolean" or type(v) == "number" or type(v) == "string") then dst[k] = v end
        end
    end
    -- tiap bagian diterapkan sendiri-sendiri: bagian yang rusak/tidak lengkap cukup pakai default, bagian lain tetap dipulihkan
    local function part(dst, src) local ok = pcall(apply, dst, src) if not ok then X.cfgPartial = true end end
    part(G, data.G) part(M, data.M) part(S.Player, data.Player) part(S.NPC, data.NPC) part(S.Car, data.Car) part(HLP, data.H) part(HK, data.K)
    part(X.AIM, data.AIM)
    part(X.AK, data.AK)
    part(X.LGS, data.LG) part(X.AP, data.AP)
    if X.AIM then X.AIM.On = false end -- auto aim jangan nyala sendiri
    if X.AP then X.AP.On = false end
    if X.OBJ and type(data.OBJ) == "table" then X.OBJ.pick = data.OBJ.pick == true end
    if M.TextOutline ~= nil and X.texts then for o in pairs(X.texts) do pcall(function() o.Outline = M.TextOutline == true end) end end
    npcKw = parseKw(G.NpcKeywords) rebuildTagKw() evKw = parseKw(HLP.EvKw)
    for _, c in ipairs({S.Player, S.NPC, S.Car}) do
        if not X.STYLES[c.Style or ""] then c.Style = "Modern" end
        if not X.CARD_STYLE_SET[c.CardStyle or ""] then
            c.CardStyle = (X.STYLES[c.Style or ""] and X.STYLES[c.Style].CardStyle) or "Modern"
        end
        if not X.CARD_STYLE_SET[c.CardStyle or ""] then c.CardStyle = "Modern" end
        if X.STYLES[c.CardStyle] then c.Style = c.CardStyle end -- config lama punya dua pilihan: yang tampil dipertahankan
    end
    if not X.CARD_STYLE_SET[M.GlobalCardStyle or ""] then M.GlobalCardStyle = "Modern" end
    if not ({Full = true, Balanced = true, Minimal = true})[M.EspMode or ""] then M.EspMode = "Balanced" end
    M.EspDensity = math.clamp(tonumber(M.EspDensity) or 65, 0, 100)
    M.EspMaxCards = math.clamp(math.floor(tonumber(M.EspMaxCards) or 0), 0, 80)
    M.EspMaxDraw = math.clamp(math.floor(tonumber(M.EspMaxDraw) or 0), 0, 80)
    X.cfgLoaded = true
    --// migrasi: file lama yang masih menyimpan Accent diabaikan total.
    --// Warna aksen sekarang HANYA berasal dari tema aktif.
    X.pendingUI = data.U
    if type(M.Theme) ~= "string" then M.Theme = "DRAXX" end
    G.CardColor = C.Card or G.CardColor
    if type(data.Msgs) == "table" then X.AdminMsgs = data.Msgs end
    if silent ~= true then notify("Config dimuat (ganti tab buat refresh tampilan)") end
    return true
end

X.saveCfg = function(sl) return saveCfg(sl) end

--// ================= PROFIL GAME =================
local PROFILES = {}
local currentProfile
local unload
local loadProfile

--// ---- shared builders ----
function X.colorPick(T, text, tbl, key)
    local c = tbl[key]
    if typeof(c) ~= "Color3" then c = Color3.new(1, 1, 1) end
    local P = {R = math.floor(c.R * 255 + 0.5), G = math.floor(c.G * 255 + 0.5), B = math.floor(c.B * 255 + 0.5)}
    local function upd() tbl[key] = Color3.fromRGB(P.R, P.G, P.B) end
    T:Colors(text, tbl, key)
    T:Slider("   merah (custom)", P, "R", 0, 255, 1, upd)
    T:Slider("   hijau (custom)", P, "G", 0, 255, 1, upd)
    T:Slider("   biru (custom)", P, "B", 0, 255, 1, upd)
end
function X.cardUI(T, cfg)
    T:Section("Kartu ESP")
    T:Slider("Opacity kartu", G, "CardAlpha", 0.1, 1, 0.02)
    T:Note("Opacity 1 = kartu pekat, kecil = tembus pandang. Warna kartu otomatis mengikuti tema aktif (tidak ada warna aksen terpisah).", 34)
end
local function buildCharTab(T, cfg, title, npc)
    T:Section(title)
    T:Toggle("Enable", cfg, "Enabled")
    T:Segment("Gaya ESP", cfg, "Style", {"Biasa", "Modern", "Holo", "Neon", "Minimal", "Glass", "Tactical", "Cyber", "Compact", "Medical", "Nameplate", "Premium", "Corner", "Outline"}, function() X.applyStyle(cfg) end)
    T:Note("Satu pilihan gaya per ESP (kotak + kartu). Posisi kartu diatur Layout Engine global: anti-tumpuk, dalam layar, ada garis penghubung ke target.", 40)
    X.cardUI(T, cfg)
    T:Section("Kotak ESP (kustom, bebas kombinasi)")
    T:Toggle("Box 2D (kotak penuh)", cfg, "Box2D") T:Toggle("Box 3D", cfg, "Box3D") T:Toggle("Corner box", cfg, "Corner")
    T:Toggle("Isi kotak (fill)", cfg, "Fill") T:Toggle("Outline hitam", cfg, "Outline")
    T:Note("Memilih gaya ESP akan mereset pilihan kotak ke bawaan gaya itu; atur lagi setelahnya.", 30)
    if npc then
        T:Toggle("Hide Dead NPC", cfg, "HideDead")
        T:Toggle("Tandai NPC bersenjata", cfg, "ShowArmed")
        T:Toggle("Chams otomatis (bersenjata)", cfg, "ArmedChams")
        T:Toggle("Notif NPC bersenjata", cfg, "ArmedAlert")
    else
        T:Toggle("Warna hijau kalau terlihat", cfg, "VisCheck")
        T:Section("Team (SWAT / K9 / Highway / Police / Sheriff)")
        T:Toggle("Badge team + rank di kartu", G, "TeamBadge")
        T:Toggle("Warna sesuai team", G, "TeamColor")
        T:Section("SWAT")
        T:Toggle("SWAT Police", G, "Tf_SWAT_POLICE") T:Toggle("SWAT Sheriff", G, "Tf_SWAT_SHERIFF")
        T:Section("K9")
        T:Toggle("K9 Police", G, "Tf_K9_POLICE") T:Toggle("K9 Sheriff", G, "Tf_K9_SHERIFF") T:Toggle("K9 Highway", G, "Tf_K9_HWY")
        T:Section("Team lain")
        T:Toggle("Highway Patrol", G, "Tf_HWY") T:Toggle("Sheriff", G, "Tf_SHERIFF")
        T:Toggle("Police", G, "Tf_POLICE") T:Toggle("Sipil / lain", G, "Tf_OTHER")
        T:Note("SWAT dibaca dari atribut Unit / part Swat_* di karakter, K9 dari atribut Unit, sisanya dari Team + atribut Agency (MBPD / MDSO / FHP).", 52)
    end
    T:Section("Info")
    T:Toggle("Name", cfg, "Name") T:Toggle("Health Bar", cfg, "Health") T:Toggle("Health Text", cfg, "HealthText")
    T:Toggle("Distance", cfg, "Distance") T:Toggle("Kecepatan", cfg, "Speed") T:Toggle("Senjata / Tool", cfg, "Tool")
    T:Toggle("Kartu ESP (card)", cfg, "Card") T:Toggle("Garis penghubung kartu", cfg, "Connect")
    T:Section("Extras")
    T:Toggle("Tracer", cfg, "Tracer") T:Toggle("Skeleton", cfg, "Skeleton") T:Toggle("Head Dot", cfg, "HeadDot") T:Toggle("Chams", cfg, "Chams")
    T:Toggle("Box Fill", cfg, "Fill")
    T:Section("Lanjutan (override gaya)", true)
    T:Toggle("Garis arah pandang", cfg, "Look") T:Toggle("Panah ancaman (offscreen)", cfg, "Arrow") T:Toggle("Pulse ancaman", cfg, "Pulse")
    T:Toggle("Box Outline", cfg, "Outline")
    X.colorPick(T, "Color", cfg, "Color")
    if npc then T:Colors("Armed", cfg, "ArmedColor") end
end

local function debugNPC()
    local lines = {}
    local tracked, drawn, groups, states = 0, 0, {}, {}
    for _, e in pairs(Ents) do
        if e.kind == "NPC" then
            tracked = tracked + 1
            if e.shown then drawn = drawn + 1 end
            groups[e.group or "?"] = (groups[e.group or "?"] or 0) + 1
            for k in pairs(e.anim or {}) do states[k] = (states[k] or 0) + 1 end
        end
    end
    local function tbl(t) local o = {} for k, v in pairs(t) do o[#o + 1] = k .. "=" .. v end table.sort(o) return table.concat(o, ", ") end
    table.insert(lines, "STRICT=" .. tostring(X.STRICT) .. " | StreamingEnabled: " .. tostring(Workspace.StreamingEnabled))
    table.insert(lines, "NPC tracked: " .. tracked .. " | drawn: " .. drawn .. " | grup: " .. tbl(groups))
    table.insert(lines, "State animasi aktif: " .. (next(states) and tbl(states) or "(belum ada)"))
    local cars, police = 0, 0
    for _, e in pairs(Ents) do if e.kind == "Car" then cars = cars + 1 if e.sub == "Police" then police = police + 1 end end end
    table.insert(lines, "Car tracked: " .. cars .. " (polisi " .. police .. ")")
    -- kandidat yang TIDAK ke-track: model dgn AnimationController / Humanoid di Workspace
    local n = 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        if (v:IsA("AnimationController") or v:IsA("Humanoid")) and n < 40 then
            local m = v.Parent
            if v:IsA("AnimationController") and m and m.Parent == nil then continue end
            if m and not Ents[m] and not Players:GetPlayerFromCharacter(m) then
                n = n + 1
                table.insert(lines, "TIDAK TRACK: " .. m:GetFullName() .. " [" .. v.ClassName .. "] townsperson=" .. tostring(X.isTownsperson(m)))
            end
        end
    end
    -- sample animasi yg sedang jalan (buat nyocokin nama animasi asli)
    local sn = 0
    for m, e in pairs(Ents) do
        if e.kind == "NPC" and e.animator and sn < 8 then
            local ok, tracks = pcall(e.animator.GetPlayingAnimationTracks, e.animator)
            if ok then
                local names = {}
                for _, tr in ipairs(tracks) do names[#names + 1] = tr.Name .. "/" .. (tr.Animation and tr.Animation.Name or "?") end
                if #names > 0 then sn = sn + 1 table.insert(lines, "ANIM " .. m:GetFullName() .. ": " .. table.concat(names, ", ")) end
            end
        end
    end
    local out = table.concat(lines, "\n")
    copy(out)
    print(out)
end

--// ===== DETEKSI TEAM / UNIT (dari database game) =====
--// Team Roblox: "Miami Beach Police" (MBPD), "Miami-Dade Sheriff" (MDSO), "Highway Patrol" (FHP).
--// Atribut Player: Agency (MBPD/MDSO/FHP), Unit (mis. SWAT/K9), Rank, DutyStatus. Karakter SWAT punya part Swat_* (Swat_Armor, Swat_Rank).
X.TEAMS = {
    SWAT = {label = "SWAT", col = Color3.fromRGB(255, 150, 30)},
    K9 = {label = "K9", col = Color3.fromRGB(190, 120, 255)},
    HWY = {label = "HIGHWAY", col = Color3.fromRGB(255, 205, 70)},
    SHERIFF = {label = "SHERIFF", col = Color3.fromRGB(60, 210, 130)},
    POLICE = {label = "POLICE", col = Color3.fromRGB(80, 160, 255)},
    OTHER = {label = "SIPIL", col = Color3.fromRGB(190, 190, 190)},
}
X.TORDER = {"SWAT", "K9", "HWY", "SHERIFF", "POLICE", "OTHER"}
X.tcache = setmetatable({}, {__mode = "k"})
function X.teamOf(plr)
    local c = X.tcache[plr]
    local now = tick()
    if c and now - c.t < 1.5 then return c.v end
    local base = "OTHER"
    local k9f = Workspace:FindFirstChild("K9Units")
    local dog = k9f and k9f:FindFirstChild("K9_" .. plr.Name)
    local tn = plr.Team and plr.Team.Name:lower() or ""
    local ag = tostring(plr:GetAttribute("Agency") or ""):upper()
    local unit = tostring(plr:GetAttribute("Unit") or ""):upper()
    if ag == "" and dog then ag = tostring(dog:GetAttribute("K9Agency") or ""):upper() end
    if tn:find("highway") or tn:find("trooper") or ag == "FHP" then base = "HWY"
    elseif tn:find("sheriff") or ag == "MDSO" then base = "SHERIFF"
    elseif tn:find("police") or ag == "MBPD" then base = "POLICE" end
    local key = base
    local ch = plr.Character
    if unit:find("SWAT", 1, true) or (ch and (ch:FindFirstChild("Swat_Armor") or ch:FindFirstChild("Swat_Rank", true))) then key = "SWAT"
    elseif dog or unit:find("K9", 1, true) or unit:find("K-9", 1, true) or unit:find("CANINE", 1, true) then key = "K9" end
    local info = X.TEAMS[key]
    local fk, full = key, info.label
    if key == "SWAT" or key == "K9" then
        local sb = base
        if key == "SWAT" and (sb == "HWY" or sb == "OTHER") then sb = "POLICE" end
        if key == "K9" and sb == "OTHER" then sb = "POLICE" end
        base = sb
        fk = key .. "_" .. sb
        full = info.label .. " " .. X.TEAMS[sb].label
    end
    local v = {key = key, base = base, fk = fk, label = info.label, full = full, col = info.col, baseLabel = X.TEAMS[base].label}
    X.tcache[plr] = {t = now, v = v}
    return v
end
--// filter tampil per team (G.Tf_<KEY>): SWAT_POLICE, SWAT_SHERIFF, K9_POLICE, K9_SHERIFF, K9_HWY, HWY, SHERIFF, POLICE, OTHER
function X.teamShown(tm)
    return G["Tf_" .. tm.fk] ~= false
end
--// unit polisi terdekat (bukan sipil, bukan diri sendiri)
function X.nearUnit()
    local c = LP.Character
    local me = c and c:FindFirstChild("HumanoidRootPart")
    if not me then return nil end
    local best, bd
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and X.teamOf(pl).key ~= "OTHER" then
            local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
            if h then
                local d = (h.Position - me.Position).Magnitude
                if not bd or d < bd then best, bd = pl, d end
            end
        end
    end
    return best, bd
end

--// ===== LOKASI KEJADIAN =====
--// BUG LAMA: 'ReplicatedStorage' tidak pernah dideklarasikan (nil) -> X.landmarks() error di dalam handler tombol TP, jadi klik TP
--// diam saja (tidak pindah, tidak ada notif). Sekarang pakai X.RS.
--// Deteksi OTOMATIS (tanpa harus buka MDT), digabung dari beberapa sumber, di-refresh tiap 3 detik:
--//  CALL  = baris call di MDT (kalau panel ada; di-cache 90 dtk setelah MDT ditutup)
--//  LIVE  = objek call di Workspace (CallProps, TowScenes, PlungeCall*, TeeterCallCars, HighwayEndCars)
--//  MARK  = marker BillboardGui di PlayerGui yg punya Adornee (pola yg sama dgn PursuitSuspect)
--//  STATE = ReplicatedStorage.IncidentState + atribut/value berisi posisi
--//  FEED  = event RemoteEvent dispatch/call/incident/radio dll yang masuk (cuma didengar, tidak dikirim apa-apa)
--//  PURS  = suspek pursuit yang lagi ditandai game
X.Inc = {list = {}, sig = "", seen = {}, feed = {}, placeCache = {}, hookedR = {}, log = {}, busy = false}
X.LOC = {q = ""}
X.LIVE = {"CallProps", "TowScenes", "PlungeCallCars", "PlungeCallPeople", "TeeterCallCars", "HighwayEndCars"}
X.PLACES = {
    {"Sarasota PD HQ", "Sarasota PD Headquarters"}, {"FHP HQ (Highway Patrol)", "FHP HQ Draft B"},
    {"Police Marine Unit", "Police Marine Unit"}, {"Motor Pool", "Motor Pool"},
    {"Hotel Marisol", "Hotel Marisol"}, {"Biscayne Lot", "Biscayne Lot"}, {"Bayside Church", "Bayside Church"},
    {"Manatee Bend Park", "Manatee Bend Park"}, {"Bayshore Skate Park", "Bayshore Skate Park"},
    {"Dog Park", "Dog Park"}, {"Downtown Bayfront", "Downtown Bayfront"}, {"Brickell Residences", "Brickell Residences"},
    {"Brisa Bayfront", "Brisa Bayfront"}, {"Brisa Row", "Brisa Row"}, {"Hibiscus Village", "Hibiscus Village"},
    {"Uptown Plaza", "Uptown Plaza"}, {"Spinnaker Center", "Spinnaker Center"}, {"Mango Corner", "Mango Corner"},
    {"Dade County Courthouse", "Dade County Courthouse"}, {"Courthouse Square", "Courthouse Square"},
    {"Proa Residences", "Proa Residences"}, {"The Altura", "The Altura"}, {"Torre Nueve", "Torre Nueve"},
}

function X.cleanPlace(t)
    t = (t or ""):gsub("<[^>]+>", ""):gsub("%s+[%d%.,]+%s*[MmFf][IiTt]%s*$", "")
    return (t:gsub("^%s+", ""):gsub("%s+$", ""))
end
function X.instPos(o)
    if typeof(o) ~= "Instance" then return nil end
    if o:IsA("Attachment") then return o.WorldPosition end
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Model") then local ok, cf = pcall(o.GetPivot, o) return ok and cf.Position or nil end
    if o:IsA("Tool") then local h = o:FindFirstChild("Handle") return h and h.Position end
end
--// Landmark (nama + koordinat x,z) dari ReplicatedStorage.MapPlusLive.Landmarks (JSON), di-cache 20 dtk
function X.landmarks()
    local I = X.Inc
    if I.lm and tick() - I.lmT < 20 then return I.lm end
    local out = {}
    local sv = X.RS:FindFirstChild("MapPlusLive")
    sv = sv and sv:FindFirstChild("Landmarks")
    if sv and sv:IsA("StringValue") then
        local ok, arr = pcall(function() return X.HttpService:JSONDecode(sv.Value) end)
        if ok and type(arr) == "table" then
            for _, it in ipairs(arr) do
                if type(it) == "table" and it.n and it.x and it.z then out[#out + 1] = {n = it.n, x = it.x, z = it.z, k = it.k} end
            end
        end
    end
    table.sort(out, function(a, b) return a.n < b.n end)
    I.lm, I.lmT = out, tick()
    return out
end
--// tanah di (x,z): minta streaming dulu (kalau StreamingEnabled) biar raycast ketemu, baru turun dari atas
function X.rayGround(x, z)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character, Workspace.CurrentCamera}
    for _, y0 in ipairs({12, 60, 400}) do -- mulai dari rendah dulu supaya tidak mendarat di atap gedung
        local res = Workspace:Raycast(Vector3.new(x, y0, z), Vector3.new(0, -1200, 0), params)
        if res then return res.Position end
    end
end
function X.groundAt(x, z)
    if Workspace.StreamingEnabled then task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(Vector3.new(x, 20, z), 1.5) end) end) end
    local g = X.rayGround(x, z)
    return g and (g + Vector3.new(0, 1, 0)) or Vector3.new(x, 3, z)
end
--// TP aman: minta streaming area tujuan, pakai tanah asli (atau posisi data kalau exact), tahan di tempat sampai tanah ke-load
function X.tpTo(pos, exact)
    local r = myRoot()
    if not r then notify("Karakter belum siap") return false end
    if typeof(pos) ~= "Vector3" then notify("Posisi tidak valid") return false end
    if Workspace.StreamingEnabled then task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(pos, 3) end) end) end
    local seated = X.myCar() ~= nil
    local function best()
        local g = X.rayGround(pos.X, pos.Z)
        if g then return g, true end
        return pos, false
    end
    local t0, ok0 = best()
    local up = t0 + Vector3.new(0, ok0 and 3 or 6, 0)
    local done = false
    local okc = pcall(function()
        if seated then tpPos(t0) else r.AssemblyLinearVelocity = Vector3.zero r.CFrame = CFrame.new(up) end
    end)
    if not okc then notify("TP gagal (karakter)") return false end
    if not seated then
        -- tahan di posisi sampai tanah ke-load (maks 6 dtk), lalu turunkan ke tanah asli
        task.spawn(function()
            local hrp = myRoot()
            if not hrp then return end
            pcall(function() hrp.Anchored = true end)
            local gt
            for _ = 1, 60 do
                hrp = myRoot()
                if not hrp then return end
                local g = X.rayGround(pos.X, pos.Z)
                if g then gt = g break end
                pcall(function() hrp.CFrame = CFrame.new(up) end)
                task.wait(0.1)
            end
            hrp = myRoot()
            if not hrp then return end
            pcall(function()
                hrp.CFrame = CFrame.new((gt or pos) + Vector3.new(0, 3, 0))
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.Anchored = false
            end)
        end)
    end
    return true
end
--// landmark terdekat (nama) dalam radius r dari posisi p
function X.nearLandmark(p, r)
    local best, bd = nil, r or 220
    for _, l in ipairs(X.landmarks()) do
        local d = math.sqrt((l.x - p.X) ^ 2 + (l.z - p.Z) ^ 2)
        if d < bd then best, bd = l.n, d end
    end
    return best
end
function X.placePos(inst)
    local ok, cf, size = pcall(inst.GetBoundingBox, inst)
    if not ok then
        local ok2, pv = pcall(inst.GetPivot, inst)
        return ok2 and pv.Position or nil
    end
    local base = Vector3.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    local res = Workspace:Raycast(base + Vector3.new(0, 80, 0), Vector3.new(0, -160, 0), params)
    return res and res.Position or (base + Vector3.new(0, 2, 0))
end
--// indeks nama Model/Folder di Workspace (semua kedalaman), di-cache 30 dtk, dibangun bertahap biar tidak lag
function X.nameIndex()
    local I = X.Inc
    if I.idx and tick() - I.idxT < 30 then return I.idx end
    local idx, n = {}, 0
    for _, o in ipairs(Workspace:GetDescendants()) do
        n = n + 1
        if n % 2500 == 0 then task.wait() end
        if o:IsA("Model") or o:IsA("Folder") then
            local k = o.Name:lower()
            if #k >= 4 and not idx[k] then idx[k] = o end
        end
    end
    I.idx, I.idxT = idx, tick()
    return idx
end
--// nama tempat -> posisi: landmark persis -> landmark mengandung -> daftar PLACES -> indeks Workspace. Hasil di-cache.
function X.resolvePlace(text)
    local name = X.cleanPlace(text):lower()
    if name == "" then return nil end
    local I = X.Inc
    local pc = I.placeCache[name]
    if pc then
        if pc.pos then return pc.pos, pc.src end
        if tick() - pc.t < 20 then return nil end
    end
    local pos, src
    local lms = X.landmarks()
    for _, l in ipairs(lms) do
        if l.n:lower() == name then pos, src = X.groundAt(l.x, l.z), "landmark" break end
    end
    if not pos then
        for _, pl in ipairs(X.PLACES) do
            if pl[1]:lower() == name or pl[2]:lower() == name then
                local inst = Workspace:FindFirstChild(pl[2], true)
                if inst then pos, src = X.placePos(inst), "place" break end
            end
        end
    end
    if not pos then
        local idx = X.nameIndex()
        local inst = idx[name]
        if inst then pos, src = X.placePos(inst), "workspace" end
    end
    I.placeCache[name] = {pos = pos, src = src, t = tick()}
    return pos, src
end
--// ambil posisi dari nilai apa pun (Vector3/CFrame/Instance/tabel {x,y,z}/JSON string)
function X.posFrom(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "Vector3" then return v end
    if t == "CFrame" then return v.Position end
    if t == "Instance" then return X.instPos(v) end
    if depth > 3 then return nil end
    if t == "string" then
        local c = v:sub(1, 1)
        local sx, sy, sz = v:match("^%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)")
        if sx and #v < 120 then
            local nx, ny, nz = tonumber(sx), tonumber(sy), tonumber(sz)
            if nx and ny and nz then return Vector3.new(nx, ny, nz) end
        end
        if (c == "{" or c == "[") and #v < 20000 then
            local ok, d = pcall(function() return X.HttpService:JSONDecode(v) end)
            if ok then return X.posFrom(d, depth + 1) end
        end
    elseif t == "table" then
        local x, y, z = v.x or v.X, v.y or v.Y, v.z or v.Z
        if type(x) == "number" and type(z) == "number" then
            if type(y) == "number" then return Vector3.new(x, y, z) end
            return X.groundAt(x, z)
        end
        if type(v[1]) == "number" and type(v[3]) == "number" then return Vector3.new(v[1], type(v[2]) == "number" and v[2] or 20, v[3]) end
        for _, k in ipairs({"pos", "position", "Position", "loc", "location", "cf", "target", "at", "where"}) do
            if v[k] ~= nil then
                local p = X.posFrom(v[k], depth + 1)
                if p then return p end
            end
        end
    end
    return nil
end
--// call aktif dari MDT. Jalur cepat MDT.Terminal.Screen.Content.Work.CALLS.List; kalau kosong cari entri Call* di seluruh MDT
function X.mdtCalls()
    local out = {}
    local pg = LP:FindFirstChild("PlayerGui")
    local mdt = pg and pg:FindFirstChild("MDT")
    if not mdt then return out, false end
    local l = mdt
    for _, nm in ipairs({"Terminal", "Screen", "Content", "Work", "CALLS", "List"}) do l = l and l:FindFirstChild(nm) end
    local frames = {}
    if l then
        for _, c in ipairs(l:GetChildren()) do
            if c:IsA("GuiObject") and c.Name:match("^Call%d*$") then frames[#frames + 1] = c end
        end
    end
    if #frames == 0 then
        for _, c in ipairs(mdt:GetDescendants()) do
            if c:IsA("GuiObject") and c.Name:match("^Call%d*$") then frames[#frames + 1] = c end
        end
    end
    for _, c in ipairs(frames) do
        local function tx(n)
            local o = c:FindFirstChild(n, true)
            return (o and (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text) or ""
        end
        local place = tx("Place")
        if place ~= "" then out[#out + 1] = {title = X.cleanPlace(tx("Title")), place = place, state = X.cleanPlace(tx("State")), units = tx("Units")} end
    end
    local readable = #frames > 0
    if not readable and l then
        readable = true
        local o = l
        while o and o ~= pg do
            if o:IsA("GuiObject") and not o.Visible then readable = false break end
            if o:IsA("ScreenGui") and not o.Enabled then readable = false break end
            o = o.Parent
        end
    end
    return out, readable
end
--// target pursuit: BillboardGui PursuitSuspect di PlayerGui punya Adornee = suspek yg dikejar
function X.pursuitTarget()
    for _, g in ipairs(LP.PlayerGui:GetChildren()) do
        if g:IsA("BillboardGui") and g.Name:find("PursuitSuspect", 1, true) and g.Enabled then
            local a = g.Adornee
            if a and a:IsDescendantOf(Workspace) then
                local m = a:IsA("Model") and a or a:FindFirstAncestorOfClass("Model")
                local pos = X.instPos(m or a)
                if pos then return m or a, pos end
            end
        end
    end
end

function X.incPosFast(e)
    if e.inst and e.inst.Parent then
        local p = X.instPos(e.inst)
        if p then return p, e.exact end
    end
    if e.pos then return e.pos, e.exact end
    if e.place then
        local pc = X.Inc.placeCache[X.cleanPlace(e.place):lower()]
        return pc and pc.pos, false
    end
end
function X.incPos(e) -- boleh yield (resolve nama tempat); panggil dari thread sendiri
    local p, ex = X.incPosFast(e)
    if p then return p, ex end
    if e.place then return (X.resolvePlace(e.place)), false end
end
function X.nearestInc()
    local r = myRoot()
    if not r then return nil end
    local best, bd
    for _, e in ipairs(X.Inc.list) do
        local p = X.incPosFast(e)
        if p then
            local d = (p - r.Position).Magnitude
            if d > 20 and (not bd or d < bd) then best, bd = e, d end
        end
    end
    return best, bd
end
function X.tpBackup()
    local r = myRoot()
    if not r then return end
    local best, bd
    for _, e in ipairs(X.Inc.list) do
        if e.tag == "BACKUP" then
            local p = X.incPosFast(e)
            if p then local d = (p - r.Position).Magnitude if not bd or d < bd then best, bd = p, d end end
        end
    end
    if best and X.tpTo(best, true) then notify("TP ke backup") else notify("Tidak ada yang minta backup") end
end
function X.tpNearestIncident()
    local e = X.nearestInc()
    if not e then notify("Belum ada kejadian terdeteksi (otomatis, tunggu call masuk)") return end
    local p, ex = X.incPos(e)
    if p and X.tpTo(p, ex) then notify("TP kejadian: " .. X.cut(e.label, 28)) else notify("Posisi kejadian belum ke-load") end
end

--// kumpulkan semua sumber -> X.Inc.list
function X.scanIncidents()
    local I = X.Inc
    if I.busy then return end
    I.busy = true
    pcall(function()
        local out, keys = {}, {}
        local function add(label, tag, pos, inst, place, exact)
            if not (pos or inst or place) then return end
            local key = tag .. ":" .. label
            if keys[key] then return end
            keys[key] = true
            out[#out + 1] = {label = label, tag = tag, pos = pos, inst = inst, place = place, exact = exact}
        end
        local now = tick()
        -- unit yang lagi di call (atribut CallId milik pemain) -> jumlah unit per call
        local units = {}
        for _, pl in ipairs(Players:GetPlayers()) do
            local cid = pl:GetAttribute("CallId")
            if type(cid) == "number" and cid > 0 then units[cid] = (units[cid] or 0) + 1 end
        end
        -- SCENE: posisi PASTI dari ReplicatedStorage.Calls (atribut Scene_<id> = "x, y, z") -> sumber utama
        local scenePos = {}
        local cf = X.RS:FindFirstChild("Calls")
        if cf then
            for k, v in pairs(cf:GetAttributes()) do
                if tostring(k):sub(1, 6) == "Scene_" then
                    local p = X.posFrom(v)
                    if p then
                        local id = tonumber(tostring(k):sub(7))
                        local lm = X.nearLandmark(p)
                        local u = id and units[id]
                        scenePos[#scenePos + 1] = p
                        add("Call #" .. tostring(k):sub(7) .. (lm and (" - " .. lm) or "") .. (u and (" [" .. u .. " unit]") or ""), "SCENE", p, nil, nil, true)
                    end
                end
            end
        end
        local function nearScene(p, r)
            for _, sp in ipairs(scenePos) do if (sp - p).Magnitude < r then return true end end
            return false
        end
        -- CALL (MDT) + cache; kalau sudah ada scene di dekat tempat itu -> lewati (scene lebih akurat)
        local mcalls, mread = X.mdtCalls()
        if mread then I.seen = {} if #mcalls == 0 then I.feed = {} end end -- MDT kebaca: call yg sudah hilang dari MDT ikut dihapus
        for _, c in ipairs(mcalls) do
            local key = c.title .. "|" .. c.place
            local s = I.seen[key]
            if not s then s = {} I.seen[key] = s end
            s.c, s.t = c, now
        end
        for key, s in pairs(I.seen) do
            if now - s.t > 90 then
                I.seen[key] = nil
            else
                local c = s.c
                local pos = X.resolvePlace(c.place)
                if not (pos and nearScene(pos, 200)) then
                    add((c.title ~= "" and c.title or "Call") .. " - " .. X.cleanPlace(c.place) .. (c.state ~= "" and (" [" .. c.state .. "]") or ""), "CALL", pos, nil, c.place)
                end
            end
        end
        -- MARK game: cincin pintu call (Workspace.Camera.CallDoorPulse) = lokasi call yang lagi kamu ikuti
        local cam = Workspace.CurrentCamera
        local dp = cam and cam:FindFirstChild("CallDoorPulse")
        if dp then
            for _, rp in ipairs(dp:GetChildren()) do
                if rp:IsA("BasePart") and rp.Transparency < 0.98 then
                    if not nearScene(rp.Position, 40) then add("Call aktif (marker game)", "MARK", rp.Position, nil, nil, true) end
                    break
                end
            end
        end
        -- LIVE (objek call di Workspace)
        for _, fn in ipairs(X.LIVE) do
            local f = Workspace:FindFirstChild(fn)
            if f then
                for _, c in ipairs(f:GetChildren()) do
                    if c:IsA("Model") or c:IsA("BasePart") then add(fn .. " / " .. c.Name, "LIVE", nil, c) end
                end
            end
        end
        -- MARK (marker BillboardGui bertarget) - khusus Patrol Sim
        local pg = LP:FindFirstChild("PlayerGui")
        if pg and X.STRICT then
            for _, g in ipairs(pg:GetChildren()) do
                if g:IsA("BillboardGui") and g ~= gui and g.Enabled and not g.Name:find("PursuitSuspect", 1, true) then
                    local a = g.Adornee
                    if a and a:IsDescendantOf(Workspace) then
                        local txt
                        for _, o in ipairs(g:GetDescendants()) do
                            if o:IsA("TextLabel") and o.Text ~= "" then txt = (o.Text:gsub("<[^>]+>", "")) break end
                        end
                        add("Marker: " .. X.cut(txt or g.Name, 26), "MARK", nil, a)
                    end
                end
            end
        end
        -- EVENT (IncidentState: arrest/takedown/stop, Pos berupa "x, y, z"; lewati yg sudah habis Ends)
        local sn = Workspace:GetServerTimeNow()
        local st = X.RS:FindFirstChild("IncidentState")
        if st then
            for _, c in ipairs(st:GetChildren()) do
                local ends = c:GetAttribute("Ends")
                if not (type(ends) == "number" and ends > 0 and ends < sn) then
                    local p = X.posFrom(c:GetAttribute("Pos"))
                    if not p then
                        for _, v in pairs(c:GetAttributes()) do p = X.posFrom(v) if p then break end end
                    end
                    if p then
                        local kind = tostring(c:GetAttribute("Kind") or "event")
                        add(kind:sub(1, 1):upper() .. kind:sub(2) .. " #" .. c.Name, "EVENT", p, nil, nil, true)
                    end
                end
            end
        end
        -- BACKUP (pemain NeedBackup=true; posisi dari karakter, kalau jauh/belum ke-stream pakai atribut MapPos)
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP and pl:GetAttribute("NeedBackup") then
                local ch = pl.Character
                local hr = ch and ch:FindFirstChild("HumanoidRootPart")
                local p = hr and hr.Position or X.posFrom(pl:GetAttribute("MapPos"))
                if p then add("BACKUP " .. pl.DisplayName, "BACKUP", p, nil, nil, true) end
            end
        end
        for _, src in ipairs({LP, LP.Character}) do
            if src then
                for k, v in pairs(src:GetAttributes()) do
                    local nk = tostring(k):lower()
                    if nk:find("call") or nk:find("incident") or nk:find("waypoint") or nk:find("scene") then
                        local p = X.posFrom(v)
                        if p then add("Atribut: " .. tostring(k), "ATTR", p) end
                    end
                end
            end
        end
        -- PURS + FEED
        local pm, pp = X.pursuitTarget()
        if pp then add("Pursuit suspect", "PURS", pp, pm) end
        for i = #I.feed, 1, -1 do
            local f = I.feed[i]
            if now - f.t > 600 then table.remove(I.feed, i) else add(f.title, "FEED", f.pos, nil, f.place) end
        end
        -- notifikasi call baru / backup baru (cuma yang muncul setelah scan pertama)
        I.known = I.known or {}
        local first = I.knownInit == nil
        I.knownInit = true
        for _, e in ipairs(out) do
            local kk = e.tag .. (e.label:match("^Call #%d+") or e.label)
            if (e.tag == "SCENE" or e.tag == "BACKUP") and not I.known[kk] then
                I.known[kk] = true
                if not first and M.CallAlert ~= false then notify((e.tag == "BACKUP" and "BACKUP minta bantuan: " or "Call baru: ") .. X.cut(e.label, 34)) end
            end
        end
        local order = {BACKUP = 0, CALL = 1, SCENE = 2, PURS = 3, EVENT = 4, FEED = 5, LIVE = 6, ATTR = 7, MARK = 8}
        table.sort(out, function(a, b)
            if order[a.tag] ~= order[b.tag] then return order[a.tag] < order[b.tag] end
            return a.label < b.label
        end)
        local parts = {}
        for _, e in ipairs(out) do parts[#parts + 1] = e.tag .. e.label end
        local sig = table.concat(parts, "|")
        I.list = out
        if sig ~= I.sig then
            I.sig = sig
            if I.onChange then pcall(I.onChange) end
        end
    end)
    I.busy = false
end

--// dengar event dispatch (tanpa mengirim apa-apa). Payload dibedah: posisi / nama tempat / judul.
function X.onDispatch(name, args)
    local I = X.Inc
    local strs, pos = {}, nil
    local function walk(v, depth)
        if depth > 4 then return end
        local t = typeof(v)
        if t == "Vector3" or t == "CFrame" or t == "Instance" then
            pos = pos or X.posFrom(v)
        elseif t == "string" then
            if #v >= 3 and #v <= 80 then strs[#strs + 1] = v end
        elseif t == "table" then
            local n = 0
            for _, x in pairs(v) do
                n = n + 1
                if n > 25 then break end
                walk(x, depth + 1)
            end
            if not pos then pos = X.posFrom(v, 2) end
        end
    end
    for i = 1, args.n do walk(args[i], 0) end
    local parts = {}
    for i = 1, args.n do parts[#parts + 1] = X.ser(args[i], 0) end
    table.insert(I.log, 1, os.date("%H:%M:%S") .. " " .. name .. ": " .. table.concat(parts, " | "):sub(1, 500))
    if #I.log > 30 then table.remove(I.log) end
    local place, title
    for _, s in ipairs(strs) do
        local p = X.resolvePlace(s)
        if p then place, pos = place or s, pos or p end
    end
    for _, s in ipairs(strs) do
        if s ~= place then title = s break end
    end
    if pos or place then
        table.insert(I.feed, {title = X.cut((title or name) .. (place and (" - " .. place) or ""), 44), place = place, pos = pos, t = tick()})
        while #I.feed > 15 do table.remove(I.feed, 1) end
        task.spawn(X.scanIncidents)
    end
end
function X.hookDispatch()
    local I = X.Inc
    if I.hooked then return end
    I.hooked = true
    local KW = {"call", "dispatch", "incident", "mdt", "radio", "alert", "scene", "crime", "report", "backup", "pursuit", "bolo", "911"}
    local function hook(r)
        if not r:IsA("RemoteEvent") or I.hookedR[r] then return end
        local nl = r.Name:lower()
        for _, k in ipairs(KW) do
            if nl:find(k, 1, true) then
                I.hookedR[r] = true
                conn(r.OnClientEvent, function(...)
                    local args = table.pack(...)
                    task.spawn(function() pcall(X.onDispatch, r.Name, args) end)
                end)
                break
            end
        end
    end
    task.spawn(function()
        for _, o in ipairs(X.RS:GetDescendants()) do hook(o) end
        conn(X.RS.DescendantAdded, hook)
    end)
end
function X.dumpIncidents()
    local I = X.Inc
    local out = {"MDT ada: " .. tostring(LP.PlayerGui:FindFirstChild("MDT") ~= nil) .. " | call terbaca: " .. #X.mdtCalls()}
    out[#out + 1] = "IncidentState: " .. tostring(X.RS:FindFirstChild("IncidentState") ~= nil) .. " | landmark: " .. #X.landmarks()
    out[#out + 1] = "-- terdeteksi (" .. #I.list .. ") --"
    local r = myRoot()
    for _, e in ipairs(I.list) do
        local p = X.incPosFast(e)
        out[#out + 1] = e.tag .. " | " .. e.label .. " | " .. (p and (math.floor(p.X) .. "," .. math.floor(p.Y) .. "," .. math.floor(p.Z)) or "posisi?")
            .. ((p and r) and (" | " .. math.floor((p - r.Position).Magnitude) .. "m") or "")
    end
    out[#out + 1] = "-- remote yang didengar --"
    for rm in pairs(I.hookedR) do out[#out + 1] = rm:GetFullName() end
    out[#out + 1] = "-- log event --"
    for _, l in ipairs(I.log) do out[#out + 1] = l end
    out[#out + 1] = "-- semua RemoteEvent --"
    local n = 0
    for _, o in ipairs(X.RS:GetDescendants()) do
        if o:IsA("RemoteEvent") then n = n + 1 if n <= 80 then out[#out + 1] = o:GetFullName() end end
    end
    copy(table.concat(out, "\n"))
    notify("Data kejadian di-copy (" .. #out .. " baris)")
end

function X.buildIncidents(T)
    local token = modToken
    local I = X.Inc
    T:Section("Kejadian Aktif (otomatis)")
    T:Note("Terdeteksi sendiri tanpa buka MDT: call di MDT, objek call di map, marker, state, dan event dispatch. Daftar update otomatis.", 44)
    T:Input("Cari lokasi", X.LOC, "q", function() if I.rebuild then I.rebuild() end end)
    T:Button("TP KE KEJADIAN TERDEKAT", function() task.spawn(X.tpNearestIncident) end, "primary")
    T:Button("TP KE BACKUP TERDEKAT", function() task.spawn(X.tpBackup) end)
    T:Button("TP KE UNIT POLISI TERDEKAT", function()
        local pl = X.nearUnit()
        local h = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        if h then X.tpTo(h.Position, true) notify("TP ke " .. pl.DisplayName) else notify("Tidak ada unit di sekitar") end
    end)
    T:Button("SALIN KOORDINAT KEJADIAN TERDEKAT", function()
        local e = X.nearestInc()
        local p = e and X.incPosFast(e)
        if p and setclipboard then setclipboard(string.format("%d, %d, %d", p.X, p.Y, p.Z)) notify("Koordinat disalin") else notify("Belum ada kejadian") end
    end)
    T:Toggle("Notif call / backup baru", M, "CallAlert")
    local list = T:List()
    T:Button("DUMP DATA KEJADIAN (copy)", X.dumpIncidents)
    T:Section("Landmark Kota")
    local lmList = T:List()
    local live = {}
    local function mkRow(parent, order, label, tag, getPos, e)
        local r = make("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = order}, parent)
        local x0 = 6
        if tag then
            local tg = make("TextLabel", {Size = UDim2.fromOffset(44, 14), Position = UDim2.fromOffset(5, 6), BackgroundColor3 = C.Accent, Text = tag,
                Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = Color3.fromRGB(10, 10, 10), BorderSizePixel = 0}, r)
            reg(function(c) tg.BackgroundColor3 = c end)
            x0 = 54
        end
        local lb = T:Lbl(r, label, UDim2.new(1, -(x0 + 40), 1, 0), UDim2.fromOffset(x0, 0))
        lb.TextSize = 10
        T:Small(r, "TP", -36, function()
            task.spawn(function()
                local pos, ex = getPos()
                if pos and X.tpTo(pos, ex) then notify("TP: " .. X.cut(label, 28)) else notify("Lokasi belum ketemu / belum ke-load") end
            end)
        end)
        if e then live[#live + 1] = {lb = lb, e = e, base = label} end
        return lb
    end
    local function rebuild()
        if token ~= modToken then return end
        live = {}
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for _, c in ipairs(lmList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local q = (X.LOC.q or ""):lower()
        local shown = 0
        for i, e in ipairs(I.list) do
            if q == "" or e.label:lower():find(q, 1, true) then
                shown = shown + 1
                mkRow(list, i, e.label, e.tag, function() return X.incPos(e) end, e)
            end
        end
        if shown == 0 then
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, list)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(belum ada kejadian - menunggu call masuk)", Font = Enum.Font.Gotham,
                TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end
        local order = 0
        for _, l in ipairs(X.landmarks()) do
            if q == "" or l.n:lower():find(q, 1, true) then
                order = order + 1
                mkRow(lmList, order, l.n, nil, function() return X.groundAt(l.x, l.z) end)
            end
        end
        for _, pl in ipairs(X.PLACES) do
            if q == "" or pl[1]:lower():find(q, 1, true) then
                order = order + 1
                mkRow(lmList, order, pl[1], nil, function()
                    local inst = Workspace:FindFirstChild(pl[2], true)
                    return inst and X.placePos(inst)
                end)
            end
        end
    end
    I.rebuild, I.onChange = rebuild, rebuild
    rebuild()
    task.spawn(function() -- jarak di tiap baris update sendiri
        while running and token == modToken do
            local r = myRoot()
            for _, it in ipairs(live) do
                if it.lb.Parent then
                    local p = X.incPosFast(it.e)
                    it.lb.Text = (r and p) and (it.base .. "  |  " .. math.floor((p - r.Position).Magnitude) .. "m") or it.base
                end
            end
            task.wait(1)
        end
    end)
end
--// ===== NAMA NPC SESUAI KTP =====
--// Urutan: (1) nama hasil BACA KARTU ID asli (UI IdCard / CitationPed) -> disimpan per NPC + per CivSeed,
--//         (2) atribut / value nama di model, (3) ProximityPrompt / BillboardGui di model,
--//         (4) cadangan: nama manusia yang dibuat stabil dari CivSeed (sama terus untuk NPC yang sama).
X.ktpSeed, X.ktpLog = {}, {}
X.FIRST = {"James", "Maria", "Carlos", "Linda", "Michael", "Sofia", "David", "Ana", "Robert", "Elena", "Luis", "Karen", "Daniel", "Isabel", "Kevin",
    "Laura", "Jorge", "Nicole", "Brian", "Camila", "Marcus", "Jasmine", "Tyler", "Valeria", "Andre", "Hannah", "Victor", "Grace", "Omar", "Rachel",
    "Eric", "Diana", "Samuel", "Monica", "Anthony", "Teresa", "Nathan", "Gloria", "Derek", "Alicia"}
X.LAST = {"Smith", "Garcia", "Johnson", "Martinez", "Brown", "Rodriguez", "Davis", "Lopez", "Wilson", "Hernandez", "Miller", "Gonzalez", "Moore", "Perez",
    "Taylor", "Sanchez", "Anderson", "Ramirez", "Thomas", "Torres", "Jackson", "Flores", "White", "Rivera", "Harris", "Gomez", "Clark", "Diaz", "Lewis",
    "Morales", "Walker", "Cruz", "Hall", "Reyes", "Allen", "Ortiz", "Young", "Castro", "King", "Vargas"}
X.NOT_NAME = {npc = true, townsperson = true, civilian = true, model = true, rig = true, none = true, name = true, unknown = true}
function X.seedOf(m)
    for _, k in ipairs({"CivSeed", "PresenceSeed", "Seed"}) do
        local v = m:GetAttribute(k)
        if v ~= nil then return tostring(v) end
    end
end
function X.genName(m)
    local s = X.seedOf(m) or m:GetFullName()
    local h = 7
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 2147483629 end
    local f = X.FIRST[h % #X.FIRST + 1]
    local l = X.LAST[math.floor(h / #X.FIRST) % #X.LAST + 1]
    return f .. " " .. l
end
function X.okName(s)
    if type(s) ~= "string" then return false end
    s = s:gsub("<[^>]+>", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #s < 3 or #s > 40 or X.NOT_NAME[s:lower()] then return false end
    return s:find("%a") ~= nil and not s:find("^%u?%l*_") and not s:find("%d%d")
end
function X.npcId(m, e, pname)
    if e.ktp then return e.ktp end
    local seed = X.seedOf(m)
    if seed and X.ktpSeed[seed] then e.ktp = X.ktpSeed[seed] return e.ktp end
    if X.inK9(m) then return "K9 " .. (m.Name:gsub("^K9_", "")) end
    if pname and X.okName(pname) and pname ~= m.Name then e.ktp = pname return pname end
    if e.idChecked == nil or tick() - e.idChecked > 5 then
        e.idChecked = tick()
        local found
        for k, v in pairs(m:GetAttributes()) do
            local kl = tostring(k):lower()
            if type(v) == "string" and kl:find("name", 1, true) and not (kl:find("anim") or kl:find("kit") or kl:find("prop") or kl:find("scene") or kl:find("role") or kl:find("group")) and X.okName(v) then found = v break end
        end
        if not found then
            for _, c in ipairs(m:GetChildren()) do
                if c:IsA("StringValue") and c.Name:lower():find("name", 1, true) and X.okName(c.Value) then found = c.Value break end
            end
        end
        if not found then
            local pp = m:FindFirstChildWhichIsA("ProximityPrompt", true)
            if pp and X.okName(pp.ObjectText) and pp.ObjectText ~= m.Name then found = pp.ObjectText end
        end
        if found then e.ktp = found return found end
    end
    return "NPC"
end
--// dengar kartu ID yang dibuka di UI (IdCard / CitationPed): nama di kartu = nama KTP NPC terdekat
function X.ktpLearn(text)
    text = tostring(text or ""):gsub("<[^>]+>", ""):gsub("^%s*[Nn][Aa][Mm][Ee]%s*:%s*", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if not X.okName(text) then return end
    local r = myRoot()
    if not r then return end
    local best, bd, bm
    for m, e in pairs(Ents) do
        if e.kind == "NPC" and m.Parent then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then
                local d = (cf.Position - r.Position).Magnitude
                if d < 22 and (not bd or d < bd) then best, bd, bm = e, d, m end
            end
        end
    end
    if best then
        best.ktp = text
        local sd = X.seedOf(bm)
        if sd then X.ktpSeed[sd] = text end
        table.insert(X.ktpLog, 1, text)
        if #X.ktpLog > 20 then table.remove(X.ktpLog) end
    end
end
X.KTP_KEYS = {"idcard", "citation", "ped", "identity", "persona", "license", "licence", "card", "ktp", "dmv"}
function X.inCardGui(o, pg)
    local p = o.Parent
    while p and p ~= pg do
        local n = p.Name:lower()
        for _, k in ipairs(X.KTP_KEYS) do if n:find(k, 1, true) then return true end end
        p = p.Parent
    end
    return false
end
function X.nameLabel(o)
    local n = o.Name:lower()
    return n == "name" or n == "fullname" or n == "namelabel" or n == "citizenname" or n == "holder" or n == "pedname"
end
--// tiga jalur: (1) label Name di UI kartu (event + polling), (2) payload RemoteEvent yg bernama id/card/citation/ped, (3) log
function X.hookKtp()
    local pg = LP:WaitForChild("PlayerGui")
    local seen = setmetatable({}, {__mode = "k"})
    local function watch(o)
        if o:IsA("TextLabel") and not seen[o] and X.nameLabel(o) and X.inCardGui(o, pg) then
            seen[o] = true
            conn(o:GetPropertyChangedSignal("Text"), function() pcall(X.ktpLearn, o.Text) end)
            conn(o:GetPropertyChangedSignal("Visible"), function() pcall(X.ktpLearn, o.Text) end)
        end
    end
    for _, o in ipairs(pg:GetDescendants()) do pcall(watch, o) end
    conn(pg.DescendantAdded, function(o) task.defer(function() pcall(watch, o) end) end)
    -- polling ringan: kartu yg lagi kelihatan
    task.spawn(function()
        local last = {}
        while running do
            for o in pairs(seen) do
                if o.Parent and o.Visible and o.Text ~= "" and last[o] ~= o.Text then
                    local vis, p = true, o.Parent
                    while p and p ~= pg do
                        if p:IsA("GuiObject") and not p.Visible then vis = false break end
                        if p:IsA("ScreenGui") and not p.Enabled then vis = false break end
                        p = p.Parent
                    end
                    if vis then last[o] = o.Text pcall(X.ktpLearn, o.Text) end
                end
            end
            task.wait(0.4)
        end
    end)
    -- RemoteEvent kartu ID / citation: bedah payload cari field nama
    local function walk(v, depth)
        if depth > 4 then return end
        if type(v) == "table" then
            local f, l = v.FirstName or v.firstName or v.First, v.LastName or v.lastName or v.Last
            if type(f) == "string" and type(l) == "string" then pcall(X.ktpLearn, f .. " " .. l) end
            for k, x in pairs(v) do
                local kl = tostring(k):lower()
                if type(x) == "string" and (kl == "name" or kl == "fullname" or kl == "citizenname") then pcall(X.ktpLearn, x)
                else walk(x, depth + 1) end
            end
        end
    end
    local hookedR = {}
    local function hookR(r)
        if not r:IsA("RemoteEvent") or hookedR[r] then return end
        local nl = r.Name:lower()
        if nl:find("id", 1, true) or nl:find("card", 1, true) or nl:find("citation", 1, true) or nl:find("ped", 1, true) or nl:find("persona", 1, true) or nl:find("identity", 1, true) then
            hookedR[r] = true
            conn(r.OnClientEvent, function(...)
                local args = table.pack(...)
                for i = 1, args.n do
                    if type(args[i]) == "string" then if args[i]:find("^%a+ %a+") then pcall(X.ktpLearn, args[i]) end else walk(args[i], 0) end
                end
            end)
        end
    end
    for _, o in ipairs(X.RS:GetDescendants()) do pcall(hookR, o) end
    conn(X.RS.DescendantAdded, function(o) pcall(hookR, o) end)
end
function X.dumpKtp()
    local pg = LP.PlayerGui
    local out = {"KTP terbaca: " .. #X.ktpLog}
    for _, t in ipairs(X.ktpLog) do out[#out + 1] = "  " .. t end
    out[#out + 1] = "-- label di UI kartu --"
    local c = 0
    for _, o in ipairs(pg:GetDescendants()) do
        if o:IsA("TextLabel") and X.inCardGui(o, pg) and c < 60 then
            c = c + 1
            out[#out + 1] = o:GetFullName():sub(#pg:GetFullName() + 2) .. " | vis=" .. tostring(o.Visible) .. " | " .. o.Text:sub(1, 40)
        end
    end
    copy(table.concat(out, "\n"))
    notify("Dump kartu ID di-copy (" .. #out .. " baris)")
end
--// ===== AKSI: God mode, Tembus dinding, Auto taser, Pindah objek, Spectator bebas =====
--// Semua CLIENT-SIDE. God mode hanya efektif kalau damage dihitung di client; objek yang dipindah hanya terlihat di layar kamu
--// (kecuali server memberi kamu network ownership atas part itu).
X.AK = {God = false, Wall = false, Taser = false, TaserOnly = true, TaserClick = false, TaserRange = 120, TaserDelay = 0.6, GrabDist = 15, SpecDist = 14}
X.wallOrig = setmetatable({}, {__mode = "k"})
X.grab, X.SP = nil, {on = false, yaw = 0, pitch = 0.35}

---------------------------------------------------------------- GOD MODE
function X.godStep()
    local A = X.AK
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if A.God then
        if X.godHum ~= hum then
            X.godHum = hum
            X.godMax = hum.MaxHealth
            pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
            conn(hum.HealthChanged, function()
                if X.AK.God and hum.Parent and hum.Health < hum.MaxHealth then pcall(function() hum.Health = hum.MaxHealth end) end
            end)
        end
        if hum.MaxHealth < 1e8 then pcall(function() hum.MaxHealth = 1e9 end) end
        if hum.Health < hum.MaxHealth then pcall(function() hum.Health = hum.MaxHealth end) end
        if not ch:FindFirstChild("DRAXXFF") then
            local ff = Instance.new("ForceField") ff.Name = "DRAXXFF" ff.Visible = false ff.Parent = ch
        end
    elseif X.godHum then
        X.godHum = nil
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) hum.MaxHealth = X.godMax or 100 hum.Health = math.min(hum.Health, X.godMax or 100) end)
        local ff = ch:FindFirstChild("DRAXXFF")
        if ff then ff:Destroy() end
    end
end

---------------------------------------------------------------- TEMBUS DINDING
function X.wallStep(dt)
    local A = X.AK
    local ch = LP.Character
    if A.Wall and ch then
        for _, p in ipairs(ch:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then X.wallOrig[p] = true p.CanCollide = false end
        end
        local now = tick()
        local car = X.myCar()
        if car and (not X.wallCarT or now - X.wallCarT > 0.25) then
            X.wallCarT = now
            for _, p in ipairs(car:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then X.wallOrig[p] = true p.CanCollide = false end
            end
        end
        -- jangan jatuh menembus lantai: kalau ada tanah <3.6 studs di bawah, tahan kecepatan jatuh
        local root = ch:FindFirstChild("HumanoidRootPart")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if root and hum and not M.Fly and not car then
            local rp = X.wallRP
            if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude X.wallRP = rp end
            rp.FilterDescendantsInstances = {ch, Camera}
            local res = Workspace:Raycast(root.Position, Vector3.new(0, -3.6, 0), rp)
            if res and root.AssemblyLinearVelocity.Y < 0 then
                local v = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
            end
        end
        X.wallWas = true
    elseif X.wallWas then
        X.wallWas = false
        for p in pairs(X.wallOrig) do
            if p.Parent then p.CanCollide = true end
            X.wallOrig[p] = nil
        end
    end
end

---------------------------------------------------------------- AUTO TASER
--// Tembak (tool:Activate) otomatis begitu crosshair tepat di NPC. Cuma kalau pegang taser (bisa dimatikan), NPC yang belum diborgol.
function X.crossHit(range)
    local vp = Camera.ViewportSize
    local ray = Camera:ViewportPointToRay(vp.X / 2, vp.Y / 2)
    local rp = X.crossRP
    if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude X.crossRP = rp end
    rp.FilterDescendantsInstances = {LP.Character, Camera}
    return Workspace:Raycast(ray.Origin, ray.Direction * range, rp)
end
function X.taserFind(range)
    -- 1) ray tepat di crosshair; 2) cadangan: NPC terdekat dari crosshair (<= 48 px) dengan garis pandang bersih
    local res = X.crossHit(range)
    if res then
        local p = res.Instance
        while p and p ~= Workspace do
            local e = Ents[p]
            if e and e.kind == "NPC" then return p, e end
            p = p.Parent
        end
    end
    local vp = Camera.ViewportSize
    local cp = Camera.CFrame.Position
    local bm, be, bd
    for m, e in pairs(Ents) do
        if e.kind == "NPC" and m.Parent then
            local pos = X.aimPoint(m, e)
            if pos and (pos - cp).Magnitude <= range then
                local sp, on = Camera:WorldToViewportPoint(pos)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - vp / 2).Magnitude
                    if d <= 48 and (not bd or d < bd) then bm, be, bd = m, e, d end
                end
            end
        end
    end
    if bm then
        local pos = X.aimPoint(bm, be)
        local rp = X.crossRP
        rp.FilterDescendantsInstances = {LP.Character, Camera}
        local los = Workspace:Raycast(cp, pos - cp, rp)
        if not los or los.Instance:IsDescendantOf(bm) then return bm, be end
    end
end
function X.taserStep()
    local A = X.AK
    if not A.Taser then X.taserStatus = "OFF" return end
    local now = tick()
    if now - (X.taserT or 0) < A.TaserDelay then return end
    local ch = LP.Character
    local tool = ch and ch:FindFirstChildOfClass("Tool")
    if not tool then X.taserStatus = "menunggu: belum pegang tool" return end
    if A.TaserOnly then
        local n = tool.Name:lower()
        if not (n:find("taser", 1, true) or n:find("stun", 1, true) or n:find("x26", 1, true) or n:find("x2 ", 1, true)) then X.taserStatus = "menunggu: bukan taser" return end
    end
    local m, hit = X.taserFind(A.TaserRange)
    if not hit then X.taserStatus = "siaga" return end
    local t = hit.tags or {}
    if t.Arrest or t.Down or t.Surrender then X.taserStatus = "target sudah aman" return end
    X.taserLast = X.taserLast or {}
    if (X.taserLast[m] or 0) > now - 2.5 then return end -- jangan tembak target yang sama berulang sebelum statusnya sempat berubah
    X.taserLast[m] = now
    X.taserT = now
    X.taserStatus = "tembak"
    pcall(function() tool:Activate() end)
    task.delay(0.12, function() pcall(function() tool:Deactivate() end) end)
    if A.TaserClick and X.VIM then
        local vp = Camera.ViewportSize
        pcall(function() X.VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 0) end)
        task.delay(0.08, function() pcall(function() X.VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 0) end) end)
    end
end

---------------------------------------------------------------- PINDAH OBJEK
function X.grabTarget(part)
    local best = part
    local p = part.Parent
    while p and p ~= Workspace and p:IsA("Model") do
        if Players:GetPlayerFromCharacter(p) then return nil end
        local ok, sz = pcall(p.GetExtentsSize, p)
        if ok and sz.Magnitude < 70 then best = p else break end
        p = p.Parent
    end
    return best
end
function X.grabToggle()
    if X.grab then
        local g = X.grab
        for part, an in pairs(g.anch) do if part.Parent then part.Anchored = an end end
        X.grab = nil
        notify("Objek dilepas: " .. g.name)
        return
    end
    local res = X.crossHit(250)
    if not res or res.Instance:IsA("Terrain") then notify("Arahkan crosshair ke objek") return end
    local part = res.Instance
    if part.Size.Magnitude > 160 and not part.Parent:IsA("Model") then notify("Objek terlalu besar") return end
    local obj = X.grabTarget(part)
    if not obj then notify("Tidak bisa ambil pemain") return end
    local anch, n = {}, 0
    local list = obj:IsA("Model") and obj:GetDescendants() or {obj}
    for _, d in ipairs(list) do
        if d:IsA("BasePart") and n < 400 then n = n + 1 anch[d] = d.Anchored d.Anchored = true end
    end
    local cf = obj:IsA("Model") and obj:GetPivot() or obj.CFrame
    X.grab = {obj = obj, anch = anch, orig = cf, rot = cf - cf.Position, name = obj.Name}
    notify("Objek diambil: " .. obj.Name .. " (atur jarak di slider)")
end
function X.grabRestore()
    local g = X.grab
    if not g then notify("Belum ada objek yang dipegang") return end
    pcall(function() if g.obj:IsA("Model") then g.obj:PivotTo(g.orig) else g.obj.CFrame = g.orig end end)
    for part, an in pairs(g.anch) do if part.Parent then part.Anchored = an end end
    X.grab = nil
    notify("Objek dikembalikan: " .. g.name)
end
function X.grabStep()
    local g = X.grab
    if not g then return end
    if not g.obj.Parent then X.grab = nil return end
    local pos = Camera.CFrame.Position + Camera.CFrame.LookVector * X.AK.GrabDist
    local cf = CFrame.new(pos) * g.rot
    pcall(function() if g.obj:IsA("Model") then g.obj:PivotTo(cf) else g.obj.CFrame = cf end end)
end

--// ===== PILIH OBJEK: sentuh / tap -> MOVE / COPY / PUTAR =====
--// Unanchored: gerakan terlihat orang lain kalau executor bisa ambil network ownership (sethiddenproperty / setsimulationradius).
--// Anchored + COPY: cuma terlihat di layar kamu.
X.OBJ = {sel = nil, mode = nil, rot = 0, pick = false, copy = false}
function X.objMain(o) if o:IsA("BasePart") then return o end return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true) end
function X.objPivot(o) return o:IsA("Model") and o:GetPivot() or o.CFrame end
function X.objSetPivot(o, cf) if o:IsA("Model") then o:PivotTo(cf) else o.CFrame = cf end end
function X.objClaim()
    pcall(function() sethiddenproperty(LP, "SimulationRadius", 1e9) end)
    pcall(function() sethiddenproperty(LP, "MaxSimulationRadius", 1e9) end)
    pcall(function() setsimulationradius(1e9, 1e9) end)
end
function X.objUI()
    local o = X.OBJ
    if o.ui then return o.ui end
    local f = make("Frame", {Size = UDim2.fromOffset(250, 72), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -70),
        BackgroundColor3 = C.Panel, BorderSizePixel = 0, Visible = false, ZIndex = 45}, gui)
    make("UIStroke", {Color = C.Accent, Thickness = 1}, f)
    local lb = make("TextLabel", {Size = UDim2.new(1, -12, 0, 30), Position = UDim2.fromOffset(6, 2), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code,
        TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 46}, f)
    local function btn(txt, i, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(44, 26), Position = UDim2.fromOffset(6 + (i - 1) * 48, 38), BackgroundColor3 = C.Item2, Text = txt,
            Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 46}, f)
        make("UIStroke", {Color = C.Border, Thickness = 1}, b)
        b.MouseButton1Click:Connect(cb)
    end
    btn("MOVE", 1, function() X.objMove() end)
    btn("COPY", 2, function() X.objCopy() end)
    btn("PUTAR", 3, function() X.objRotate() end)
    btn("BALIK", 4, function() X.grabRestore() end)
    btn("TUTUP", 5, function() X.objClose() end)
    o.ui = {f = f, lb = lb}
    o.hl = make("Highlight", {FillTransparency = 0.75, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false}, ChamFolder)
    return o.ui
end
function X.objRefresh()
    local o = X.OBJ
    local ui = X.objUI()
    if not o.sel or not o.sel.Parent then
        ui.f.Visible = false o.hl.Enabled = false X.grab = nil o.sel, o.mode = nil, nil
        return
    end
    local m = X.objMain(o.sel)
    local own
    if m and not m.Anchored and isnetworkowner then local okN, v = pcall(isnetworkowner, m) own = okN and v end
    local st = o.copy and "COPY: cuma kamu yang lihat"
        or ((m and m.Anchored) and "ANCHORED: server yang pegang, gerak cuma terlihat kamu"
        or (own == true and "UNANCHORED + KAMU PEMILIK JARINGAN: orang lain ikut lihat"
        or (own == false and "UNANCHORED tapi BUKAN kamu pemilik: belum terlihat orang lain (dekati objeknya)" or "UNANCHORED: terlihat orang lain kalau kamu pemilik jaringan")))
    ui.lb.Text = o.sel.Name .. "\n" .. st .. (o.mode == "move" and "  |  MEMINDAH" or "")
    ui.f.Visible = true
    o.hl.Adornee = o.sel o.hl.Enabled = true
    X.grab = {name = o.sel.Name}
end
function X.objSelect(part)
    if not part or part:IsA("Terrain") then return end
    local obj = X.grabTarget(part)
    if not obj then notify("Tidak bisa pilih pemain") return end
    if obj:IsA("BasePart") and obj.Size.Magnitude > 120 then return end
    local o = X.OBJ
    if o.sel == obj then return end
    o.sel, o.mode, o.rot, o.copy = obj, nil, 0, false
    o.orig = X.objPivot(obj)
    X.objClaim()
    X.objRefresh()
    notify("Dipilih: " .. obj.Name)
end
function X.objMove()
    local o = X.OBJ
    if not o.sel then return end
    if o.mode == "move" then o.mode = nil X.objRefresh() return end
    local cf = X.objPivot(o.sel)
    o.baseRot, o.rot, o.mode = cf - cf.Position, 0, "move"
    X.objClaim()
    X.objRefresh()
end
function X.objCopy()
    local o = X.OBJ
    if not o.sel then return end
    local okc, cl = pcall(function() return o.sel:Clone() end)
    if not okc or not cl then notify("Gagal copy") return end
    cl.Parent = Workspace
    local pos = Camera.CFrame.Position + Camera.CFrame.LookVector * X.AK.GrabDist
    local cf = X.objPivot(o.sel)
    X.objSetPivot(cl, CFrame.new(pos) * (cf - cf.Position))
    o.sel, o.copy, o.orig = cl, true, X.objPivot(cl)
    o.baseRot, o.rot, o.mode = cf - cf.Position, 0, "move"
    X.objRefresh()
    notify("Copy dibuat (cuma terlihat di layarmu)")
end
function X.objRotate()
    local o = X.OBJ
    if not o.sel then return end
    if o.mode == "move" then o.rot = (o.rot + 15) % 360
    else X.objSetPivot(o.sel, X.objPivot(o.sel) * CFrame.Angles(0, math.rad(15), 0)) end
end
function X.objClose()
    local o = X.OBJ
    o.sel, o.mode = nil, nil
    X.objRefresh()
end
function X.grabToggle()
    local o = X.OBJ
    if o.sel then X.objClose() return end
    local res = X.crossHit(250)
    if res then X.objSelect(res.Instance) else notify("Arahkan crosshair ke objek") end
end
function X.grabRestore()
    local o = X.OBJ
    if not o.sel then notify("Belum ada objek dipilih") return end
    pcall(X.objSetPivot, o.sel, o.orig)
    o.mode = nil
    X.objRefresh()
    notify("Objek dikembalikan")
end
function X.grabStep()
    local o = X.OBJ
    if not o.sel then return end
    if not o.sel.Parent then X.objRefresh() return end
    if o.mode ~= "move" then return end
    local pos = Camera.CFrame.Position + Camera.CFrame.LookVector * X.AK.GrabDist
    pcall(X.objSetPivot, o.sel, CFrame.new(pos) * o.baseRot * CFrame.Angles(0, math.rad(o.rot), 0))
    local m = X.objMain(o.sel)
    if m then pcall(function() m.AssemblyLinearVelocity = Vector3.zero m.AssemblyAngularVelocity = Vector3.zero end) end
    if tick() - (o.claimT or 0) > 1 then o.claimT = tick() X.objClaim() end
end
-- pilih lewat tap / klik (saat "Mode pilih objek" ON)
conn(UIS.InputBegan, function(i, gp)
    if gp or not X.OBJ.pick or not isPress(i) or X.SP.on then return end
    if X.OBJ.mode == "move" then return end
    local res = rayFrom(i.Position.X, i.Position.Y)
    if res then X.objSelect(res.Instance) end
end)
-- pilih lewat sentuh (karakter nabrak objek); diabaikan selama sudah ada objek terpilih
function X.objHookChar(ch)
    local r = ch:WaitForChild("HumanoidRootPart", 5)
    if not r then return end
    conn(r.Touched, function(p)
        local o = X.OBJ
        if not o.pick or o.sel or p:IsDescendantOf(ch) or p:IsA("Terrain") or p.Size.Magnitude > 60 then return end
        X.objSelect(p)
    end)
end
if LP.Character then task.spawn(X.objHookChar, LP.Character) end
conn(LP.CharacterAdded, function(c) task.spawn(X.objHookChar, c) end)

---------------------------------------------------------------- SPECTATOR BEBAS (karakter tetap di tempat)
--// Kamera dipindah ke target (pemain / posisi / objek), karakter kamu TIDAK ikut. Area target di-stream supaya kelihatan.
function X.specPos()
    local g = X.SP.get
    local v = g and g()
    if typeof(v) == "Vector3" then return v end
    if typeof(v) == "Instance" then
        if v:IsA("Player") then
            local h = v.Character and v.Character:FindFirstChild("HumanoidRootPart")
            return h and h.Position
        end
        return X.instPos(v)
    end
end
function X.specStart(label, getter)
    local S2 = X.SP
    S2.get, S2.label, S2.on = getter, label, true
    S2.yaw = 0
    Camera = Workspace.CurrentCamera
    Camera.CameraType = Enum.CameraType.Scriptable
    notify("Spectator: " .. label .. " (karakter tetap di sini)")
end
function X.specStop()
    local S2 = X.SP
    if not S2.on then return end
    S2.on, S2.get = false, nil
    Camera = Workspace.CurrentCamera
    Camera.CameraType = Enum.CameraType.Custom
    local own = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if own then Camera.CameraSubject = own end
    notify("Spectator berhenti")
end
function X.specPlayer(p)
    if X.SP.on and X.SP.label == p.DisplayName then X.specStop() return end
    X.specStart(p.DisplayName, function() return p end)
end
function X.specStep()
    local S2 = X.SP
    if not S2.on then return end
    local pos = X.specPos()
    if not pos then return end
    Camera = Workspace.CurrentCamera
    if Camera.CameraType ~= Enum.CameraType.Scriptable then Camera.CameraType = Enum.CameraType.Scriptable end
    local d = X.AK.SpecDist
    local off = Vector3.new(math.sin(S2.yaw) * math.cos(S2.pitch), math.sin(S2.pitch), math.cos(S2.yaw) * math.cos(S2.pitch)) * d
    Camera.CFrame = CFrame.lookAt(pos + off, pos + Vector3.new(0, 2, 0))
    if Workspace.StreamingEnabled and (not S2.streamT or tick() - S2.streamT > 2) then
        S2.streamT = tick()
        task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(pos, 1.5) end) end)
    end
end
conn(UIS.InputChanged, function(i, gp)
    if not X.SP.on or gp then return end
    if i.UserInputType == Enum.UserInputType.Touch or (i.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then
        X.SP.yaw = X.SP.yaw - i.Delta.X * 0.012
        X.SP.pitch = math.clamp(X.SP.pitch + i.Delta.Y * 0.008, -0.2, 1.3)
    end
end)
function X.specNearestInc()
    local e = X.nearestInc()
    if not e then notify("Belum ada kejadian terdeteksi") return end
    X.specStart(X.cut(e.label, 22), function() return (X.incPosFast(e)) end)
end
function X.specNearestUnit()
    local pl = X.nearUnit()
    if not pl then notify("Tidak ada unit polisi") return end
    X.specPlayer(pl)
end
function X.specNearestEnt(kind)
    local r = myRoot()
    if not r then return end
    local bm, bd
    for m, e in pairs(Ents) do
        if e.kind == kind and m.Parent then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then local d = (cf.Position - r.Position).Magnitude if d > 5 and (not bd or d < bd) then bd, bm = d, m end end
        end
    end
    if not bm then notify(kind .. " tidak ketemu") return end
    X.specStart(kind .. " " .. X.cut(bm.Name, 14), function() return bm.Parent and bm or nil end)
end

---------------------------------------------------------------- loop
conn(RunService.Stepped, function(_, dt) pcall(X.wallStep, dt) end)
conn(RunService.Heartbeat, function()
    pcall(X.godStep)
    pcall(X.taserStep)
end)
RunService:BindToRenderStep("DRAXXAction", Enum.RenderPriority.Camera.Value + 3, function()
    if not running then RunService:UnbindFromRenderStep("DRAXXAction") return end
    pcall(X.specStep)
    pcall(X.grabStep)
end)
function X.actionsOff()
    X.AK.God, X.AK.Wall, X.AK.Taser = false, false, false
    pcall(X.godStep) pcall(X.wallStep)
    if X.grab then pcall(X.grabToggle) end
    pcall(X.specStop)
end

---------------------------------------------------------------- UI (tab Hack > Aksi)
function X.buildActions(T)
    local A = X.AK
    T:Section("Mode Karakter")
    T:Toggle("God Mode (darah penuh terus)", A, "God", function(on) notify(on and "God Mode ON (client-side)" or "God Mode OFF") end)
    T:Toggle("Tembus Dinding (karakter + mobil)", A, "Wall", function(on) notify(on and "Tembus dinding ON" or "Tembus dinding OFF") end)
    T:Note("God Mode cuma efektif kalau damage dihitung di sisi client; kalau server yang menghitung, darah tetap bisa turun. Tembus Dinding menahan kamu supaya tidak jatuh menembus lantai.", 64)
    T:Section("Auto Taser")
    T:Toggle("Auto tembak saat crosshair di NPC", A, "Taser", function(on) notify(on and "Auto taser ON" or "Auto taser OFF") end)
    T:Toggle("Hanya kalau pegang taser", A, "TaserOnly")
    T:Toggle("Tambah klik layar (cadangan)", A, "TaserClick")
    T:Slider("Jarak maksimal", A, "TaserRange", 20, 300, 5)
    T:Slider("Jeda antar tembakan (dtk)", A, "TaserDelay", 0.2, 2, 0.1)
    T:Note("Pegang taser, arahkan crosshair ke NPC (toleransi 48 px): otomatis menembak. NPC yang sudah diborgol / menyerah / roboh dilewati, dan target yang sama tidak ditembak berulang dalam 2,5 dtk.", 56)
    T:Section("Pindahkan Objek")
    T:Toggle("Mode pilih objek (tap / sentuh)", X.OBJ, "pick", function(on) notify(on and "Tap atau sentuh objek untuk memilih" or "Mode pilih OFF") end)
    T:Button("PILIH OBJEK DI CROSSHAIR / TUTUP", X.grabToggle, "primary")
    T:Slider("Jarak objek dari kamera", A, "GrabDist", 5, 100, 1)
    T:Button("KEMBALIKAN KE TEMPAT ASAL", X.grabRestore)
    T:Note("Nyalakan Mode pilih, lalu tap atau sentuh objek. Muncul popup MOVE / COPY / PUTAR / BALIK. Cuma objek unanchored yang gerakannya terlihat orang lain; anchored dan COPY cuma terlihat di layarmu.", 70)
    T:Section("Spectator (karakter tetap)")
    T:Button("SPEC KEJADIAN TERDEKAT", X.specNearestInc, "primary")
    T:Button("SPEC UNIT POLISI TERDEKAT", X.specNearestUnit)
    T:Button("SPEC NPC TERDEKAT", function() X.specNearestEnt("NPC") end)
    T:Button("SPEC MOBIL TERDEKAT", function() X.specNearestEnt("Car") end)
    T:Button("STOP SPECTATE", X.specStop)
    T:Slider("Jarak kamera", A, "SpecDist", 4, 80, 1)
    T:Note("Kamera pindah ke target tanpa memindahkan karakter kamu. Geser layar (HP) / tahan klik kanan + geser (PC) untuk memutar. Area target otomatis di-load.", 56)
end
--// Auto Aim ke target yg lagi dikejar: mobil dgn pursuit aktif, NPC yg lari (kabur) / panik / lawan
X.AIM = {On = false, Range = 250, Smooth = 0.4, Part = "Head", Hold = false, Mode = "Pursuit/BOLO", FOV = 180, ShowFOV = true}
function X.aimPoint(m, e)
    if e.kind == "Car" then
        local r = carRoot(m)
        return r and r.Position
    end
    local pn = X.AIM.Part == "Kaki" and "Legs" or (X.AIM.Part == "Body" and "Body" or "Head")
    local part = m:FindFirstChild(pn) or m:FindFirstChild("Body") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
    if part and X.AIM.Part == "Kaki" and pn == "Legs" then return part.Position - Vector3.new(0, part.Size.Y * 0.25, 0) end
    return part and part.Position
end
--// target valid: suspek pursuit (Adornee PursuitSuspect) / mobil pursuit / tag BOLO; mode "Semua" juga NPC yg lari kabur
function X.isChased(m, e, now, psus)
    if e.kind == "Car" and e.sub == "Police" then return false end
    if m == psus then return true end
    local t = e.tags or {}
    if t.Bolo or t.Pursuit then return true end
    if e.kind == "Car" then return (X.PursuitUntil[m] or 0) > now end
    if X.AIM.Mode ~= "Semua" then return false end
    if t.Arrest or t.Surrender or t.Down or e.inCar then return false end
    local spd = e.spd or 0
    if t.Panic and not (e.armed or t.Fight or t.Attack) then return false end
    return spd > 11 or ((t.Fight or t.Attack) and spd > 3)
end
function X.aimStep()
    local A = X.AIM
    local circ = X.aimCircle
    local vp = Camera.ViewportSize
    if circ then
        circ.Visible = A.On and A.ShowFOV
        if circ.Visible then circ.Position = vp / 2 circ.Radius = A.FOV circ.Color = X.aimTarget and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(255, 255, 255) end
    end
    if not A.On then X.aimTarget = nil return end
    if A.Hold and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then X.aimTarget = nil return end
    local r = myRoot()
    if not r then return end
    local now = tick()
    local mine = X.myCar()
    local psus = X.pursuitTarget()
    local cp = Camera.CFrame.Position
    -- pilih target maks 10x/dtk dan kunci minimal 0.6 dtk (tidak loncat antar target tanpa alasan)
    if now - (X.aimPickT or 0) > 0.1 then
        X.aimPickT = now
        local lock = X.aimLock
        local function inView(m, e)
            if not m.Parent then return false end
            local pos = X.aimPoint(m, e)
            if not pos or (pos - r.Position).Magnitude > A.Range * 1.1 then return false end
            local sp, on = Camera:WorldToViewportPoint(pos)
            if not (on and sp.Z > 0) then return false end
            return (Vector2.new(sp.X, sp.Y) - vp / 2).Magnitude <= A.FOV * 1.25, pos, (Vector2.new(sp.X, sp.Y) - vp / 2).Magnitude
        end
        local keep
        if lock and lock.m ~= mine and Ents[lock.m] and X.isChased(lock.m, Ents[lock.m], now, psus) then
            local okv = inView(lock.m, Ents[lock.m])
            if okv then keep = lock.m end
        end
        if keep and now - lock.t < 0.6 then
            X.aimTarget = keep
        else
            local best, bd
            for m, e in pairs(Ents) do
                if (e.kind == "NPC" or e.kind == "Car") and m ~= mine and m.Parent and X.isChased(m, e, now, psus) then
                    local okv, pos, d = inView(m, e)
                    if okv and d <= A.FOV then
                        if m == keep then d = d * 0.5 end
                        if not bd or d < bd then bd, best = d, m end
                    end
                end
            end
            if best ~= X.aimTarget then X.aimLock = best and {m = best, t = now} or nil end
            X.aimTarget = best
        end
    end
    local tm = X.aimTarget
    if tm and (not tm.Parent or not Ents[tm]) then X.aimTarget = nil tm = nil end
    if tm then
        local bpos = X.aimPoint(tm, Ents[tm])
        if bpos then
            local want = CFrame.lookAt(cp, bpos)
            local ang = math.acos(math.clamp(Camera.CFrame.LookVector:Dot((bpos - cp).Unit), -1, 1))
            if ang > 0.008 then -- deadzone ~0.5 derajat: kamera tidak bergetar saat sudah pas
                local a = 1 - (1 - math.clamp(A.Smooth, 0.05, 1)) ^ (math.min(X.aimDt or 0.016, 0.1) * 60)
                Camera.CFrame = Camera.CFrame:Lerp(want, a)
            end
        end
    end
end
function X.aimStart()
    if X.aimBound then return end
    X.aimBound = true
    if not X.aimCircle and Drawing then
        local okc, c = pcall(Drawing.new, "Circle")
        if okc then c.NumSides = 64 c.Thickness = 1 c.Filled = false c.Transparency = 0.8 c.Visible = false X.aimCircle = c end
    end
    RunService:BindToRenderStep("DRAXXAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if not running then
            RunService:UnbindFromRenderStep("DRAXXAim") X.aimBound = false return
        end
        X.aimDt = dt
        pcall(X.aimStep)
    end)
end
function X.buildAim(T)
    T:Section("Auto Aim - Target Dikejar")
    T:Toggle("Auto Aim ke NPC/mobil yg dikejar", X.AIM, "On", function(on) if on then X.aimStart() end end)
    T:Toggle("Hanya saat tahan klik kanan (PC)", X.AIM, "Hold")
    T:Segment("Target", X.AIM, "Mode", {"Pursuit/BOLO", "Semua"})
    T:Segment("Bagian", X.AIM, "Part", {"Head", "Body", "Kaki"})
    T:Toggle("Tampilkan lingkaran FOV", X.AIM, "ShowFOV")
    T:Slider("FOV aim (px)", X.AIM, "FOV", 40, 600, 10)
    T:Slider("Jarak aim (studs)", X.AIM, "Range", 30, 400, 10)
    T:Slider("Kehalusan (kecil = halus)", X.AIM, "Smooth", 0.05, 1, 0.05)
    T:Note("Pursuit/BOLO = HANYA suspek pursuit yg lagi ditandai game (marker SUSPECT) atau yg kena BOLO. Semua = ditambah NPC yg lagi lari/melawan. Hanya target di dalam lingkaran FOV.", 70)
end
local function buildTeleport(T)
    T:Section("Teleport Cepat")
    T:Button("TP KE KEJADIAN TERDEKAT", X.tpNearestIncident, "primary")
    T:Button("TP NEAREST PLAYER", function() tpNearest("Player") end)
    if S.NPC.Enabled then T:Button("TP NEAREST NPC", function() tpNearest("NPC") end) end
    if S.Car.Enabled then T:Button("TP NEAREST CAR", function() tpNearest("Car") end) end
    T:Button("TP TO CROSSHAIR", function()
        local vp = Camera.ViewportSize
        local res = rayFrom(vp.X / 2, vp.Y / 2)
        if res then tpPos(res.Position) notify("TP ke crosshair") else notify("Tidak ada target") end
    end)
    T:Toggle("Ctrl + Click TP (PC)", M, "ClickTP")
    T:Button("STOP SPECTATE / FOLLOW", function() X.followTarget = nil X.specStop() if X.specTarget then spectate(nil) end end)
    T:Section("Player List")
    local plist = T:List()
    local function rebuild()
        for _, c in ipairs(plist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local list = Players:GetPlayers()
        table.sort(list, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
        for _, p in ipairs(list) do
            if p ~= LP then
                local r = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Item, BorderSizePixel = 0}, plist)
                corner(r, 6)
                local img = make("ImageLabel", {Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Item2, Image = headshot(p.UserId), BorderSizePixel = 0}, r)
                corner(img, 12)
                local tmx = X.teamOf(p)
                T:Lbl(r, p.DisplayName .. (tmx.key ~= "OTHER" and ("  [" .. tmx.full .. "]") or ""), UDim2.new(1, -170, 1, 0), UDim2.fromOffset(36, 0))
                T:Small(r, "TP", -118, function() tpPlayer(p) end)
                T:Small(r, "SPEC", -80, function() X.specPlayer(p) end)
                T:Small(r, "FLW", -42, function() follow(p) end)
            end
        end
    end
    rebuild()
    mconn(Players.PlayerAdded, function() task.delay(0.5, rebuild) end)
    mconn(Players.PlayerRemoving, function() task.delay(0.5, rebuild) end)
    mconn(Players.PlayerRemoving, function(p)
        if X.specTarget == p then spectate(nil) end
        if X.followTarget == p then X.followTarget = nil end
        task.delay(0.3, rebuild)
    end)
    T:Section("Waypoints")
    local wlist = T:List()
    local function rebuildWP()
        for _, c in ipairs(wlist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for idx, wp in ipairs(X.waypoints) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item, BorderSizePixel = 0, LayoutOrder = idx}, wlist)
            corner(r, 6)
            T:Lbl(r, wp.name .. string.format("  (%d, %d, %d)", wp.pos.X, wp.pos.Y, wp.pos.Z), UDim2.new(1, -90, 1, 0), UDim2.fromOffset(8, 0))
            T:Small(r, "TP", -78, function() tpPos(wp.pos) notify("TP " .. wp.name) end)
            T:Small(r, "DEL", -40, function() table.remove(X.waypoints, idx) rebuildWP() end)
        end
    end
    T:Button("ADD WAYPOINT (posisi sekarang)", function()
        local r = myRoot()
        if r then table.insert(X.waypoints, {name = "WP" .. (#X.waypoints + 1), pos = r.Position}) rebuildWP() notify("Waypoint ditambah") end
    end)
    rebuildWP()
end


local function nearestEnt(kind)
    local r = myRoot()
    if not r then return end
    local bm, bd
    for m, e in pairs(Ents) do
        if e.kind == kind and m.Parent then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then
                local d = (cf.Position - r.Position).Magnitude
                if not bd or d < bd then bd, bm = d, m end
            end
        end
    end
    return bm, bd
end
local function dumpAttr(kind)
    local m, d = nearestEnt(kind)
    if not m then notify(kind .. " tidak ketemu") return end
    local out = {m:GetFullName() .. " (" .. math.floor(d) .. "m)"}
    local function dumpObj(o, label)
        if not o then return end
        for k, v in pairs(o:GetAttributes()) do out[#out + 1] = label .. " attr " .. k .. " = " .. tostring(v) end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") then out[#out + 1] = label .. " value " .. c.Name .. " = " .. tostring(c.Value) end
        end
    end
    dumpObj(m, "model") dumpObj(m:FindFirstChildOfClass("Humanoid"), "hum")
    for i, c in ipairs(m:GetChildren()) do
        if i > 50 then break end
        out[#out + 1] = "child " .. c.Name .. " [" .. c.ClassName .. "]"
    end
    copy(table.concat(out, "\n"))
end
local function dumpPrompts()
    local r = myRoot()
    if not r then return end
    local out, n = {}, 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and n < 40 then
            local p = v.Parent
            if p and p:IsA("Attachment") then p = p.Parent end
            local pos = p and evPos(p)
            if pos and (pos - r.Position).Magnitude < 80 then
                n = n + 1
                out[#out + 1] = v:GetFullName() .. " | Object=" .. v.ObjectText .. " | Action=" .. v.ActionText
            end
        end
    end
    copy(#out > 0 and table.concat(out, "\n") or "tidak ada prompt dalam 80 studs")
end
--// Scan database cuma isi Workspace/ReplicatedStorage/Lighting, PlayerGui gak ikut. Tombol ini dump daftar GUI biar panel BOLO/MDT ketemu persis.
function X.dumpGui()
    local out = {}
    for _, g in ipairs(LP.PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and g ~= gui then
            local labels, sample = 0, {}
            for _, o in ipairs(g:GetDescendants()) do
                if o:IsA("TextLabel") or o:IsA("TextButton") then
                    labels = labels + 1
                    if o.Text ~= "" and #sample < 4 then sample[#sample + 1] = o:GetFullName():sub(#g:GetFullName() + 2) .. "=" .. o.Text:sub(1, 24) end
                end
            end
            out[#out + 1] = g.Name .. " | enabled=" .. tostring(g.Enabled) .. " | text=" .. labels .. " | " .. table.concat(sample, " ; ")
        end
    end
    copy(#out > 0 and table.concat(out, "\n") or "(PlayerGui kosong)")
    notify("PlayerGui di-copy (" .. #out .. " gui)")
end
local function buildHelper()
    local token = modToken
    local T = Win.AddTab("Patrol", "loc", 2, "game", true)
    T:Section("Barang Bukti")
    T:Toggle("Evidence ESP", HLP, "Evidence", function(on) if on then task.spawn(scan) end end)
    T:Slider("Jarak bukti (studs)", HLP, "EvMax", 50, 800, 10)
    T:Button("TP KE BUKTI TERDEKAT", function()
        local r = myRoot()
        if not r then return end
        local bp, bd
        for o in pairs(Evs) do
            local pos = o.Parent and evPos(o)
            if pos then local d = (pos - r.Position).Magnitude if not bd or d < bd then bd, bp = d, pos end end
        end
        if bp then tpPos(bp) notify("TP ke bukti terdekat") else notify("Bukti tidak ketemu") end
    end)
    T:Button("DUMP PROMPT TERDEKAT (copy)", dumpPrompts)
    T:Section("Status NPC dan Mobil")
    T:Toggle("Label status (borgol/tahan/dicari)", HLP, "Tags")
    T:Toggle("Tampilkan atribut mentah", HLP, "ShowRaw")
    T:Button("DUMP ATRIBUT NPC TERDEKAT", function() dumpAttr("NPC") end)
    T:Button("DUMP ATRIBUT MOBIL TERDEKAT", function() dumpAttr("Car") end)
    X.buildAim(T)
    T:Section("BOLO")
    T:Toggle("Baca teks BOLO dari layar", HLP, "Bolo")
    local iB = T:Info("Baris BOLO terbaca")
    T:Button("COPY TEKS BOLO", function() copy(boloBlob ~= "" and boloBlob or "(kosong)") end)
    T:Button("DUMP DAFTAR PLAYERGUI (copy)", X.dumpGui)
    T:Note("Status NPC dibaca dari animasi (CuffedIdle, HandsUp, ShotTorso dll), plat mobil dari SurfaceGui Plate. BOLO cuma dibaca dari panel yg namanya mengandung bolo & sedang terlihat; hanya PLAT NOMOR yg dicocokkan. Kalau 0 baris: buka tab BOLO di MDT, lalu DUMP DAFTAR PLAYERGUI dan kirim hasilnya.", 70)
    task.spawn(function()
        while running and token == modToken do
            iB.Text = tostring(boloCount)
            task.wait(0.5)
        end
    end)
end

--// ===== FITUR BARU (dari database Patrol Sim): unit online, statistik dinas, tempat penting =====
X.PSPOIS = {
    {"Sarasota PD HQ", 1412, 2, 87}, {"Motor Pool", 1427, 4, 255}, {"Armory (ArmoryClerk)", 1299, 5.7, 158}, {"Gun Bench", 1296, 6.2, 156},
    {"Tool Picker", 1295.5, 7.9, 155}, {"Car Custom Bay", 1244, 9.4, 202.5}, {"Bandara - Terminal", -880, 31, 110}, {"Bandara - Control Tower", -540, 30, 215},
    {"Bandara - Police Substation", -240, 35, 256}, {"Bandara - Hangar", -274, 32, -53}, {"Rumah Sakit Biscayne", 1768, 28, 3022}, {"Biscayne Mall", 1870, 30, 2576},
    {"Skate Park Bayshore", 2116, 14, -126}, {"Hotel Marisol", 1834, 3, -224}, {"Gereja Bayside", 744, 3, 850}, {"Pasar Palm Street", 705, 3, 1298},
    {"FHP HQ", -1733, 19, -1790}, {"FHP Highway", -3697, -4, -830}, {"Sheriff Motor Pool", -1797, 3.8, 3086}, {"Sheriff Car Custom", -1829, 3, 3175},
    {"Pom Bensin Nirvana", 235, 11.5, -351}, {"Pom Bensin Palm Plaza", 1004, 10, 1846}, {"Pargo Pete's Fish House", 91, 1, 965},
}
function X.psPos(pl)
    local ch = pl.Character
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if r then return r.Position, true end
    local mp = pl:GetAttribute("MapPos")
    return mp and X.posFrom(mp), false
end
function X.buildUnits(T)
    local token = modToken
    T:Section("Unit Online (dari atribut pemain)")
    T:Note("Daftar semua pemain yang lagi dinas: agency, status, unit, jalan, dan siapa yang minta backup. TP pakai posisi karakter, atau atribut MapPos kalau orangnya jauh / belum ke-load.", 52)
    local list = T:List()
    local function rebuild()
        if token ~= modToken then return end
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local arr, me = {}, myRoot()
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP and (pl:GetAttribute("Agency") or pl:GetAttribute("DutyStatus")) then
                local p, near = X.psPos(pl)
                arr[#arr + 1] = {pl = pl, p = p, near = near, d = (p and me) and (p - me.Position).Magnitude or 1e9, bk = pl:GetAttribute("NeedBackup")}
            end
        end
        table.sort(arr, function(a, b) if (a.bk and true or false) ~= (b.bk and true or false) then return a.bk and true or false end return a.d < b.d end)
        for i, e in ipairs(arr) do
            local pl = e.pl
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, list)
            if e.bk then make("Frame", {Size = UDim2.fromOffset(2, 32), BackgroundColor3 = Color3.fromRGB(255, 90, 90), BorderSizePixel = 0}, r) end
            local unit = pl:GetAttribute("Unit")
            local l1 = pl.DisplayName .. "  [" .. tostring(pl:GetAttribute("Agency") or "?") .. (unit and (" " .. tostring(unit) .. " " .. tostring(pl:GetAttribute("UnitNo") or "")) or "") .. "]"
            local l2 = tostring(pl:GetAttribute("DutyStatus") or "-") .. "  |  " .. tostring(pl:GetAttribute("MapStreet") or "-") ..
                (e.p and ("  |  " .. math.floor(e.d) .. " m") or "") .. (e.bk and "  | BACKUP!" or "")
            local lb = T:Lbl(r, l1 .. "\n" .. l2, UDim2.new(1, -44, 1, 0), UDim2.fromOffset(8, 0))
            lb.TextSize = 9
            T:Small(r, "TP", -36, function()
                task.spawn(function()
                    local p = X.psPos(pl)
                    if p and X.tpTo(p) then notify("TP ke " .. pl.DisplayName) else notify("Posisi belum diketahui") end
                end)
            end)
        end
        if #arr == 0 then
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, list)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(belum ada unit lain yang dinas)", Font = Enum.Font.Gotham, TextSize = 10,
                TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end
    end
    rebuild()
    T:Section("Statistik Dinas Kamu (live)")
    local rowsInfo = {}
    for _, d in ipairs({{"Status", "DutyStatus"}, {"Jalan", "MapStreet"}, {"Uang", "CareerCash"}, {"XP", "CareerXP"}, {"SWAT XP", "CareerSwatXP"},
        {"Karma", "Karma"}, {"Poin call", "CallPoints"}, {"Call selesai", "CallsDone"}, {"Penangkapan", "Arrests"}, {"Tilang", "Citations"}}) do
        rowsInfo[#rowsInfo + 1] = {d[2], T:Info(d[1])}
    end
    T:Section("Tempat Penting (dari peta)")
    for _, s in ipairs(X.PSPOIS) do
        local r = T:Raw(26)
        local lb = T:Lbl(r, s[1], UDim2.new(1, -44, 1, 0), UDim2.fromOffset(6, 0))
        lb.TextSize = 10
        T:Small(r, "TP", -36, function() task.spawn(function() if X.tpTo(Vector3.new(s[2], s[3], s[4])) then notify("TP: " .. s[1]) end end) end)
    end
    task.spawn(function()
        local n = 0
        while token == modToken and running do
            task.wait(1)
            n = n + 1
            pcall(function()
                for _, ri in ipairs(rowsInfo) do
                    local v = LP:GetAttribute(ri[1])
                    ri[2].Text = v == nil and "-" or tostring(v)
                end
                if n % 4 == 0 then rebuild() end
            end)
        end
    end)
end

--// ---- PROFIL: Patrol Sim ----
PROFILES.patrol = {name = "Patrol Sim", match = {"patrol"}, ids = {99890824883215}, build = function()
    X.STRICT = true
    for m, e in pairs(Ents) do removeEnt(m) end -- buang entity hasil deteksi profil lain, scan ulang pakai aturan persis
    if not X.cfgLoaded then G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = true S.Car.Enabled = true end
    local te = Win.AddTab("ESP", "player", 1, "game")
    te:Cat("Player")
    buildCharTab(te, S.Player, "Player ESP")
    te:Cat("NPC")
    local tn = te
    buildCharTab(tn, S.NPC, "NPC ESP", true)
    tn:Button("DEBUG NPC (copy hasil)", debugNPC)
    tn:Button("DUMP KARTU ID / KTP (copy)", X.dumpKtp)
    tn:Note("NPC di map ini model 'Townsperson' tanpa Humanoid (jadi gak ada health bar). Status (BORGOL/MENYERAH/KENA TEMBAK dll) dibaca dari animasi yang lagi main. Scan NPC + mobil jalan OTOMATIS (atur di Settings). Kalau StreamingEnabled=true, NPC jauh belum ada di client.", 76)
    local tc = te
    tc:Cat("Car")
    tc:Section("Car ESP")
    tc:Toggle("Enabled", S.Car, "Enabled")
    tc:Segment("Gaya ESP", S.Car, "Style", {"Biasa", "Modern", "Holo", "Neon", "Minimal", "Glass", "Tactical", "Cyber", "Compact", "Medical", "Nameplate", "Premium", "Corner", "Outline"}, function() X.applyStyle(S.Car) end)
    X.cardUI(tc, S.Car)
    tc:Section("Kotak ESP (kustom)")
    tc:Toggle("Box 2D (kotak penuh)", S.Car, "Box2D") tc:Toggle("Box 3D", S.Car, "Box3D") tc:Toggle("Corner box", S.Car, "Corner")
    tc:Toggle("Isi kotak (fill)", S.Car, "Fill")
    tc:Section("Info")
    for _, k in ipairs({"Name", "Distance", "Speed", "Flags", "ShowPolice", "Grappler", "Card", "Connect", "Tracer"}) do tc:Toggle(k, S.Car, k) end
    tc:Button("SALIN STATUS GRAPPLER (debug)", function()
        local r = myRoot()
        local out = {"Status Grappler kendaraan terdekat (hanya atribut asli game):"}
        local best, bd
        for m, e in pairs(Ents) do
            if e.kind ~= "NPC" and m.Parent and r then
                local okp, cf = pcall(m.GetPivot, m)
                if okp then local d = (cf.Position - r.Position).Magnitude if not bd or d < bd then best, bd = m, d end end
            end
        end
        if best then
            out[#out + 1] = best:GetFullName() .. " (" .. math.floor(bd) .. " stud)"
            for k, v in pairs(best:GetAttributes()) do
                local kl = tostring(k):lower()
                if kl:find("grappl") or kl:find("tow") or kl:find("hook") then out[#out + 1] = "  " .. tostring(k) .. " = " .. tostring(v) end
            end
            out[#out + 1] = "status terbaca: " .. tostring((X.grapplerStatus(best) or {}).text or "tidak ada")
        else out[#out + 1] = "tidak ada kendaraan terdeteksi" end
        local fx = Workspace:FindFirstChild("GrapplerFX")
        if fx then for _, c in ipairs(fx:GetChildren()) do out[#out + 1] = "GrapplerFX/" .. c.Name .. " (" .. #c:GetChildren() .. " anak)" end end
        if setclipboard then setclipboard(table.concat(out, "\n")) notify("Status Grappler disalin") else notify("setclipboard tidak ada") end
    end)
    tc:Section("Extras")
    for _, k in ipairs({"Tracer", "Chams", "ThreatChams"}) do tc:Toggle(k, S.Car, k) end
    tc:Section("Lanjutan (override gaya)", true)
    for _, k in ipairs({"Arrow", "Pulse", "Outline"}) do tc:Toggle(k, S.Car, k) end
    tc:Colors("Color", S.Car, "Color")
    tc:Colors("Polisi", S.Car, "PoliceColor")
    tc:Button("DUMP MOBIL TERDEKAT (copy)", X.dumpCar)
    tc:Button("LOG TRAFFIC STOP / PURSUIT (copy)", X.dumpStop)
    tc:Note("Status mobil (CURIAN / EXPIRED / SUSPEND / WARRANT / TANPA ASURANSI) dibaca dari atribut mobil + event Traffic.StopLive/StopEvent/Pursuit.", 60)
    X.hookRemotes()
    local tp = Win.AddTab("Patrol", "loc", 2, "game")
    tp:Cat("Kejadian")
    X.buildIncidents(tp)
    tp:Cat("Teleport")
    buildTeleport(tp)
    tp:Cat("Helper")
    buildHelper()
    tp:Cat("Unit & Info")
    X.buildUnits(tp)
    tp:Cat("Info Server")
    tp:Section("Player di Server (full body + isi tas)")
    X.buildPlayerList(tp, true)
    task.spawn(scan)
end}

--// ---- PROFIL: Universal ----
PROFILES.universal = {name = "Universal", match = {}, ids = {}, build = function()
    X.STRICT = false
    if not X.cfgLoaded then G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = false S.Car.Enabled = false end
    local te = Win.AddTab("ESP", "player", 1, "game")
    te:Cat("Player")
    buildCharTab(te, S.Player, "Player ESP")
    te:Cat("NPC")
    local tn = te
    buildCharTab(tn, S.NPC, "NPC ESP", true)
    local tp = Win.AddTab("Patrol", "loc", 2, "game")
    tp:Cat("Kejadian")
    X.buildIncidents(tp)
    tp:Cat("Teleport")
    buildTeleport(tp)
end}
--// ---- PROFIL: Lifeguard (game 10776249452) ----
--// Disusun dari database game: atribut pemain (Breath, SpinReady, SkinSpins, OnCall), ReplicatedStorage.Calls (C####: Marker/Title/Where/MinRank), GUI Stamina/Breath/Locker.
X.LGS = {Breath = false, Stamina = false, AutoSpin = false, AutoTP = false, AutoAccept = false, CallQ = ""}
X.LG = {stam = {}, stamMax = setmetatable({}, {__mode = "k"}), info = "-", spins = "-"}
X.LG.SPOTS = {
    {"HQ / Markas (Captain)", -4.6, 29.6, 1224.2}, {"Garasi", -48.8, 9.4, 1211.8}, {"Pasir dekat HQ", 30, 1.2, 1101},
    {"Pasir Tower 1", -418.7, 3, 961.9}, {"Pasir Tower 3", 452.4, 3, 1058.9}, {"Dunes Tower 1", -778.6, 13.5, 951.5},
    {"Dermaga (Shopkeeper)", 767.8, 9, 629.5}, {"Pagar Dermaga", 712.5, 9.3, 607.9}, {"Instruktur Surf", 744.8, 7.1, 927},
    {"Tebing Pier Headland", 940.6, 4, -4}, {"Bawah Pier Headland", 958, 3, -51}, {"Bawah Mercusuar", -936, 3, -147},
    {"Pulau kecil (Islet)", -629.3, 3, -158.6}, {"Alat pemadam jatuh", -748.1, 6, 946.1},
}
function X.LG.calls()
    local out, cf = {}, X.RS:FindFirstChild("Calls")
    if not cf then return out end
    local r = myRoot()
    for _, c in ipairs(cf:GetChildren()) do
        local mk = c:GetAttribute("Marker")
        local p = mk and X.posFrom(mk)
        if p then
            local wh = tostring(c:GetAttribute("Where") or "")
            out[#out + 1] = {id = c.Name, pos = p, title = tostring(c:GetAttribute("Title") or c:GetAttribute("Call") or c.Name), where = wh,
                rank = c:GetAttribute("MinRank"), guards = c:GetAttribute("Guards"), sea = p.Y < 1.5 or wh:find("Off ") or wh:find("Out past") or wh:find("Heading"),
                d = r and (r.Position - p).Magnitude or 0}
        end
    end
    table.sort(out, function(a, b) return a.d < b.d end)
    return out
end
function X.LG.tp(p, sea)
    if sea then return X.tpTo(Vector3.new(p.X, 5, p.Z), true) end
    return X.tpTo(p)
end
function X.LG.myCall()
    local id = LP:GetAttribute("OnCall")
    if type(id) ~= "string" or id == "" then return nil end
    for _, c in ipairs(X.LG.calls()) do if c.id == id then return c end end
end
-- stamina: cari tabel state di memori (getgc), kunci diisi terus. Nilai tertinggi yang pernah terlihat dianggap penuh.
function X.LG.stamScan()
    if not getgc then X.LG.info = "getgc tidak ada" return end
    local ok, gc = pcall(getgc, true)
    if not ok then X.LG.info = "getgc gagal" return end
    local found, keys = {}, {"Stamina", "stamina", "CurrentStamina", "StaminaValue"}
    for _, t in ipairs(gc) do
        if type(t) == "table" and #found < 30 then
            local n, big = 0, false
            for _ in next, t do n = n + 1 if n > 40 then big = true break end end
            if not big then
                for _, k in ipairs(keys) do
                    local v = rawget(t, k)
                    if type(v) == "number" then found[#found + 1] = {t = t, k = k} X.LG.stamMax[t] = math.max(X.LG.stamMax[t] or 0, v) end
                end
            end
        end
    end
    X.LG.stam = found
    X.LG.info = "stamina: " .. #found .. " tabel ditemukan"
end
function X.LG.spinBtn()
    local pg = LP:FindFirstChild("PlayerGui")
    local lk = pg and pg:FindFirstChild("Locker")
    if not lk then return nil end
    for _, o in ipairs(lk:GetDescendants()) do
        if o.Name == "SpinButton" and o:IsA("GuiButton") then return o end
    end
end
function X.LG.press(b)
    local done = false
    if getconnections then
        for _, ev in ipairs({"MouseButton1Click", "Activated", "MouseButton1Down", "TouchTap"}) do
            pcall(function()
                for _, c in ipairs(getconnections(b[ev])) do
                    if pcall(function() c:Fire() end) then done = true
                    elseif c.Function and pcall(c.Function) then done = true end
                end
            end)
        end
    end
    if not done and firesignal then
        pcall(firesignal, b.MouseButton1Click) pcall(firesignal, b.Activated) done = true
    end
    return done
end
function X.LG.spinReady()
    local r = LP:GetAttribute("SpinReady")
    local n = LP:GetAttribute("SkinSpins")
    local free = type(r) == "number" and r <= Workspace:GetServerTimeNow()
    return free or (type(n) == "number" and n > 0), free, n
end

PROFILES.lifeguard = {name = "Lifeguard", match = {"lifeguard"}, ids = {10776249452}, build = function()
    X.STRICT = false
    if not X.cfgLoaded then G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = false S.Car.Enabled = false end
    local token = modToken
    local L, S2 = X.LG, X.LGS
    local te = Win.AddTab("ESP", "player", 1, "game")
    te:Cat("Player")
    buildCharTab(te, S.Player, "Player ESP")
    local tl = Win.AddTab("Lifeguard", "loc", 2, "game")
    tl:Cat("Stamina & Oksigen")
    tl:Section("Tanpa batas")
    tl:Toggle("Oksigen tak terbatas (Breath)", S2, "Breath", function(on) notify(on and "Oksigen unlimited ON" or "Oksigen unlimited OFF") end)
    tl:Toggle("Stamina tak terbatas", S2, "Stamina", function(on)
        if on then task.spawn(L.stamScan) end
        notify(on and "Stamina unlimited ON (mencari state di memori)" or "Stamina unlimited OFF")
    end)
    local stLbl = tl:Info("Status")
    tl:Button("CARI ULANG STATE STAMINA", function() task.spawn(L.stamScan) end)
    tl:Note("Oksigen = atribut Breath milik kamu dikunci di 1. Stamina disimpan di script lokal game, jadi dicari lewat getgc; kalau executor tak punya getgc, stamina tidak bisa dikunci.", 52)
    tl:Cat("Spin Skin")
    tl:Section("Auto Spin")
    tl:Toggle("Auto spin kalau sudah siap", S2, "AutoSpin")
    local spLbl = tl:Info("Status spin")
    tl:Button("SPIN SEKARANG", function()
        local b = L.spinBtn()
        if not b then notify("Buka menu Locker sekali dulu (tombol spin belum dibuat)") return end
        notify(L.press(b) and "Spin ditekan" or "Gagal menekan spin")
    end, "primary")
    tl:Note("Spin dianggap siap kalau atribut SpinReady sudah lewat waktu server atau SkinSpins > 0. Tombol spin ada di GUI Locker; buka Locker sekali supaya GUI-nya terbentuk.", 52)
    tl:Cat("Teleport")
    tl:Section("Pantai & Lokasi")
    for _, s in ipairs(L.SPOTS) do
        local r = tl:Raw(26)
        local lb = tl:Lbl(r, s[1], UDim2.new(1, -44, 1, 0), UDim2.fromOffset(6, 0))
        lb.TextSize = 10
        tl:Small(r, "TP", -36, function() task.spawn(function() if X.tpTo(Vector3.new(s[2], s[3], s[4])) then notify("TP: " .. s[1]) end end) end)
    end
    tl:Cat("Kejadian")
    tl:Section("Call / Lokasi Kejadian")
    tl:Button("TP KE CALL SAYA (yang diterima)", function()
        local c = L.myCall()
        if c then L.tp(c.pos, c.sea) notify("TP: " .. c.title) else notify("Kamu belum menerima call") end
    end, "primary")
    tl:Button("TP KE CALL TERDEKAT", function()
        local c = L.calls()[1]
        if c then L.tp(c.pos, c.sea) notify("TP: " .. c.title) else notify("Belum ada call") end
    end)
    tl:Toggle("Auto TP saat terima call", S2, "AutoTP")
    tl:Toggle("Auto terima call (coba-coba)", S2, "AutoAccept")
    tl:Input("Cari call", S2, "CallQ", function() if L.rebuild then L.rebuild() end end)
    local list = tl:List()
    function L.rebuild()
        if token ~= modToken then return end
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local q, n = (S2.CallQ or ""):lower(), 0
        for i, c in ipairs(L.calls()) do
            local label = c.title .. " | " .. c.where
            if q == "" or label:lower():find(q, 1, true) then
                n = n + 1
                local r = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, list)
                local lb = tl:Lbl(r, label .. "\n" .. math.floor(c.d) .. " m  |  rank " .. tostring(c.rank or "-") .. (c.id == LP:GetAttribute("OnCall") and "  | CALL KAMU" or ""),
                    UDim2.new(1, -44, 1, 0), UDim2.fromOffset(6, 0))
                lb.TextSize = 9
                tl:Small(r, "TP", -36, function() task.spawn(function() if L.tp(c.pos, c.sea) then notify("TP: " .. c.title) end end) end)
            end
        end
        if n == 0 then
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, list)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(belum ada call aktif)", Font = Enum.Font.Gotham, TextSize = 10,
                TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end
    end
    L.rebuild()
    local lastOn
    task.spawn(function()
        local acc = 0
        while token == modToken and running do
            task.wait(1)
            acc = acc + 1
            pcall(function()
                local _, free, n = L.spinReady()
                local wait = type(LP:GetAttribute("SpinReady")) == "number" and math.max(0, LP:GetAttribute("SpinReady") - Workspace:GetServerTimeNow()) or 0
                spLbl.Text = "Spin: " .. (free and "SIAP" or ("tunggu " .. math.floor(wait) .. " dtk")) .. "  |  SkinSpins " .. tostring(n or "-")
                stLbl.Text = L.info .. "  |  Breath " .. tostring(LP:GetAttribute("Breath"))
                if acc % 5 == 0 then L.rebuild() end
                if S2.AutoSpin then
                    local ready = L.spinReady()
                    local b = ready and L.spinBtn()
                    if b and tick() - (L.lastSpin or 0) > 6 then L.lastSpin = tick() L.press(b) notify("Auto spin") end
                end
                local cur = LP:GetAttribute("OnCall")
                if S2.AutoTP and cur and cur ~= lastOn then
                    task.wait(0.5)
                    local c = L.myCall()
                    if c then L.tp(c.pos, c.sea) notify("TP ke call: " .. c.title) end
                end
                lastOn = cur
                if S2.AutoAccept and not cur then
                    local rem = X.RS:FindFirstChild("Remotes")
                    local ca = rem and rem:FindFirstChild("CallAccept")
                    local rk = LP:GetAttribute("Rank") or 1
                    for _, c in ipairs(L.calls()) do
                        if ca and (not c.rank or c.rank <= rk) then pcall(function() ca:FireServer(c.id) end) break end
                    end
                end
            end)
        end
    end)
    table.insert(modConns, RunService.Heartbeat:Connect(function()
        if S2.Breath then
            pcall(function() if (LP:GetAttribute("Breath") or 1) < 1 then LP:SetAttribute("Breath", 1) end end)
        end
        if S2.Stamina then
            for _, f in ipairs(L.stam) do
                pcall(function() local m = L.stamMax[f.t] if m and rawget(f.t, f.k) < m then rawset(f.t, f.k, m) end end)
            end
            pcall(function() local ch = LP.Character for _, k in ipairs({"Stamina", "stamina"}) do if ch and ch:GetAttribute(k) then ch:SetAttribute(k, ch:GetAttribute("Max" .. k) or 100) end end end)
        end
    end))
    task.spawn(function() while token == modToken and running do task.wait(25) if S2.Stamina then L.stamScan() end end end)
end}

--// ================= AUTOPILOT MOBIL (ikut garis hijau di jalan) =================
X.AP = {On = false, Speed = 55, Look = 20, Mode = "Auto", Color = false, StayRoad = true, AutoGas = true, Avoid = true, Safe = 10, Smooth = 4, Manual = true, steer = 0, status = "OFF", dots = {}, set = {}, beams = {}, rib = {}, Source = "Auto"}
function X.apIsGreen(p)
    return X.apGreenish(p.Color) and p.Material ~= Enum.Material.Grass and p.Material ~= Enum.Material.LeafyGrass
end
function X.apAdd(o)
    local AP = X.AP
    if o:IsA("Beam") then
        pcall(function()
            local k = o.Color.Keypoints[1].Value
            if X.apGreenish(k) and o.Attachment0 and o.Attachment1 then AP.beams[o] = true end
        end)
    end
    if o:IsA("BasePart") or o:IsA("Texture") or o:IsA("Decal") then pcall(X.apRibbonAdd, o) end
    if o:IsA("BasePart") and (o.Name == "TrailDot" or o.Name:lower():find("trail") and o.Name:lower():find("dot")) then AP.set[o] = true end
end
function X.apInit()
    local AP = X.AP
    if AP.inited then return end
    AP.inited = true
    for _, o in ipairs(Workspace:GetDescendants()) do X.apAdd(o) end
    conn(Workspace.DescendantAdded, X.apAdd)
    conn(Workspace:GetPropertyChangedSignal("CurrentCamera"), function() end)
    local cam = Workspace.CurrentCamera
    if cam then
        for _, o in ipairs(cam:GetDescendants()) do X.apAdd(o) end
        conn(cam.DescendantAdded, X.apAdd)
    end
end
-- titik rute: TrailDot milik game (garis navigasi); cadangan: part tipis berwarna hijau di dekat mobil
function X.apPoints(origin)
    local AP, out = X.AP, {}
    for o in pairs(AP.set) do
        if o.Parent then out[#out + 1] = o.Position else AP.set[o] = nil end
    end
    for o in pairs(AP.beams) do
        if o.Parent and o.Enabled and o.Attachment0 and o.Attachment1 then
            out[#out + 1] = o.Attachment0.WorldPosition out[#out + 1] = o.Attachment1.WorldPosition
        else AP.beams[o] = nil end
    end
    if #out == 0 and AP.Color then
        local now = tick()
        if now - (AP.scanT or 0) > 1.5 then
            AP.scanT = now
            AP.green = {}
            for _, o in ipairs(Workspace:GetDescendants()) do
                if o:IsA("BasePart") and not o.CanCollide and o.Size.Magnitude < 40 and (o.Position - origin).Magnitude < 250 and X.apIsGreen(o) then AP.green[#AP.green + 1] = o end
                if #AP.green > 300 then break end
            end
        end
        for _, o in ipairs(AP.green or {}) do if o.Parent then out[#out + 1] = o.Position end end
    end
    return out
end
--// ===== AUTOPILOT v2: ikut rute GPS =====
--// Patrol Sim: rute GPS = PlayerGui.Minimap...Route (part-part koordinat dunia: bulatan biru = titik belok, urut dari awal ke tujuan).
--// Cadangan: Beam hijau di dunia, part hijau tipis, atau titik TrailDot.
function X.apRoutePath()
    local AP = X.AP
    local now = tick()
    if AP.pathT and now - AP.pathT < 0.5 then return AP.path end
    AP.pathT = now
    AP.path = nil
    local pg = LP:FindFirstChild("PlayerGui")
    local mm = pg and pg:FindFirstChild("Minimap")
    local rt = mm and mm:FindFirstChild("Route", true)
    if not rt then return nil end
    local fills, ws = {}, {}
    for _, p in ipairs(rt:GetChildren()) do
        if p:IsA("BasePart") and p.Color.B > p.Color.R + 0.25 then
            fills[#fills + 1] = p
            local d = {p.Size.X, p.Size.Y, p.Size.Z}
            table.sort(d)
            ws[#ws + 1] = d[2]
        end
    end
    table.sort(ws)
    local w = ws[math.ceil(#ws / 2)] or 7
    local nodes = {}
    local function push(v)
        local last = nodes[#nodes]
        if last and Vector3.new(v.X - last.X, 0, v.Z - last.Z).Magnitude < 2 then return end
        nodes[#nodes + 1] = v
    end
    for _, p in ipairs(fills) do
        local s0 = p.Size
        local m = math.max(s0.X, s0.Y, s0.Z)
        if m > w + 0.4 then
            -- ruas lurus: pakai kedua ujungnya (diurutkan supaya nyambung dengan titik sebelumnya)
            local ax = (s0.X == m) and p.CFrame.RightVector or ((s0.Y == m) and p.CFrame.UpVector or p.CFrame.LookVector)
            local a, b = p.Position - ax * (m / 2), p.Position + ax * (m / 2)
            local last = nodes[#nodes]
            if last and (b - last).Magnitude < (a - last).Magnitude then a, b = b, a end
            push(a) push(b)
        else
            push(p.Position)
        end
    end
    if #nodes >= 2 then AP.path = nodes end
    return AP.path
end
--// garis GPS 3D di jalan (pita hijau muda): part/texture/beam hijau yang tipis dan tidak bertabrakan
-- pita GPS = hijau MUDA (mint, terang, agak pucat); rumput = hijau pekat/gelap -> ditolak
function X.apGreenish(c) return c.G > 0.72 and c.R > 0.3 and c.B > 0.42 and c.G > c.R + 0.12 and c.G > c.B + 0.05 and c.G - math.min(c.R, c.B) < 0.62 end
function X.apGrassy(c) return c.G > 0.3 and c.G > c.R * 1.2 and c.G > c.B * 1.5 end
function X.apRibbonAdd(o)
    local AP = X.AP
    local part = o
    if o:IsA("Texture") or o:IsA("Decal") then
        local okc, c3 = pcall(function() return o.Color3 end)
        if not (okc and X.apGreenish(c3)) then return end
        part = o.Parent
    end
    if not (part and part:IsA("BasePart")) then return end
    if part.CanCollide or part.Size.Magnitude > 120 then return end
    local s = part.Size
    local d = {s.X, s.Y, s.Z}
    table.sort(d)
    if d[1] > 1.2 or d[2] > 14 or d[3] < 3 then return end -- terlalu kecil = efek (mis. TaserFX), bukan pita -- pita: tipis & sempit (rumput = hamparan lebar)
    if part.Material == Enum.Material.Grass or part.Material == Enum.Material.LeafyGrass or part.Material == Enum.Material.Ground then return end
    local n = part.Name:lower()
    for _, bad in ipairs({"light", "lamp", "led", "cash", "sign", "grass", "lawn", "turf", "ground", "park", "garden", "plant", "bush", "leaf", "tree", "hedge", "field", "terrain"}) do
        if n:find(bad, 1, true) then return end
    end
    if part ~= o or X.apGreenish(part.Color) then
        if part:IsDescendantOf(Players) or (LP.Character and part:IsDescendantOf(LP.Character)) then return end
        AP.rib[part] = true
    end
end
function X.apRibbonPath(pos, fwd)
    local AP = X.AP
    local pts = {}
    for o in pairs(AP.rib) do
        if not o.Parent then AP.rib[o] = nil
        else
            local p, s = o.Position, o.Size
            if (p - pos).Magnitude < 300 then
                pts[#pts + 1] = p
                local m = math.max(s.X, s.Y, s.Z)
                if m > 10 then
                    local ax = (s.X == m) and o.CFrame.RightVector or ((s.Y == m) and o.CFrame.UpVector or o.CFrame.LookVector)
                    pts[#pts + 1] = p + ax * (m / 2) pts[#pts + 1] = p - ax * (m / 2)
                end
            end
        end
        if #pts > 500 then break end
    end
    for o in pairs(AP.beams) do
        if o.Parent and o.Enabled and o.Attachment0 and o.Attachment1 then
            local a, b = o.Attachment0.WorldPosition, o.Attachment1.WorldPosition
            if (a - pos).Magnitude < 300 then pts[#pts + 1] = a pts[#pts + 1] = b end
        end
    end
    if #pts < 3 then return nil end
    -- susun jadi jalur berurutan: mulai dari titik terdekat, lalu tetangga terdekat berikutnya
    local used, chain, curI = {}, {}, nil
    local bd = math.huge
    for i, p in ipairs(pts) do local d = (p - pos).Magnitude if d < bd then bd, curI = d, i end end
    if bd > 45 then return nil end
    used[curI] = true chain[1] = pts[curI]
    while true do
        local cur, bi, bdd = chain[#chain], nil, 38
        for i, p in ipairs(pts) do
            if not used[i] then
                local d = (p - cur).Magnitude
                local okDir = #chain > 1 or (p - cur):Dot(fwd) > -2
                if d < bdd and d > 0.3 and okDir then bdd, bi = d, i end
            end
        end
        if not bi then break end
        used[bi] = true chain[#chain + 1] = pts[bi]
    end
    if #chain < 3 then return nil end
    return chain
end
function X.apWalk(path, pos, look, ribbon)
    local AP = X.AP
    AP.cornerAng, AP.cornerDist = nil, nil
    local lo, hi = 1, #path - 1
    if AP.idx and not ribbon then lo, hi = math.max(1, AP.idx - 3), math.min(#path - 1, AP.idx + 30) end
    local bi, bt, bd = nil, 0, math.huge
    for i = lo, hi do
        local a, b = path[i], path[i + 1]
        local abx, abz = b.X - a.X, b.Z - a.Z
        local l2 = abx * abx + abz * abz
        local t = l2 > 0 and math.clamp(((pos.X - a.X) * abx + (pos.Z - a.Z) * abz) / l2, 0, 1) or 0
        local qx, qz = a.X + abx * t, a.Z + abz * t
        local d = math.sqrt((qx - pos.X) ^ 2 + (qz - pos.Z) ^ 2)
        if d < bd then bi, bt, bd = i, t, d end
    end
    if not bi or bd > 250 then AP.idx = nil return nil, bd end
    -- sudah lewat ujung ruas -> pindah ke ruas berikutnya (jangan terus membidik titik di belakang)
    if bt > 0.96 and bi < #path - 1 then
        bi = bi + 1
        local a, b = path[bi], path[bi + 1]
        local abx, abz = b.X - a.X, b.Z - a.Z
        local l2 = abx * abx + abz * abz
        bt = l2 > 0 and math.clamp(((pos.X - a.X) * abx + (pos.Z - a.Z) * abz) / l2, 0, 1) or 0
    end
    if not ribbon then AP.idx = bi end
    if bd > 14 then look = math.max(8, look * 0.55) end -- jauh dari jalur: bidik dekat supaya balik ke jalur
    local cur = path[bi] + (path[bi + 1] - path[bi]) * bt
    local remain, i, walked = look, bi, 0
    while true do
        local nxt = path[i + 1]
        local seg = Vector3.new(nxt.X - cur.X, 0, nxt.Z - cur.Z)
        local sl = seg.Magnitude
        if sl >= remain and sl > 0 then return Vector3.new(cur.X, pos.Y, cur.Z) + seg.Unit * remain, bd end
        remain = remain - sl
        walked = walked + sl
        cur = nxt
        i = i + 1
        if i >= #path then return Vector3.new(path[#path].X, pos.Y, path[#path].Z), bd, true end
        -- belokan tajam di titik ini: bidik titik belokannya dulu (jangan potong jalan lewat rumah/pagar)
        local a = Vector3.new(path[i].X - path[i - 1].X, 0, path[i].Z - path[i - 1].Z)
        local b = Vector3.new(path[i + 1].X - path[i].X, 0, path[i + 1].Z - path[i].Z)
        if a.Magnitude > 0.5 and b.Magnitude > 0.5 then
            local ang = math.acos(math.clamp(a.Unit:Dot(b.Unit), -1, 1))
            local dnode = Vector3.new(path[i].X - pos.X, 0, path[i].Z - pos.Z).Magnitude
            local ahead = Vector3.new(path[i].X - pos.X, 0, path[i].Z - pos.Z):Dot(a.Unit)
            if ang > 0.4 and dnode > 8 and ahead > 4 then
                AP.cornerAng, AP.cornerDist = ang, dnode
                return Vector3.new(path[i].X, pos.Y, path[i].Z), bd
            end
        end
    end
end
function X.apRays(seat, spd)
    local AP = X.AP
    local cf = seat.CFrame
    local fl = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    if fl.Magnitude < 0.01 then return 1e9, 1e9, 1e9, 60 end
    local fwd = fl.Unit
    local rightV = fwd:Cross(Vector3.yAxis)
    local range = math.clamp(14 + spd * 0.9, 20, 90)
    local ch = LP.Character
    local ex = {}
    if ch then ex[#ex + 1] = ch end
    local car = X.myCar()
    if car then ex[#ex + 1] = car end
    local seatModel = seat:FindFirstAncestorOfClass("Model")
    if seatModel and seatModel ~= car then ex[#ex + 1] = seatModel end
    local rp = AP.rp
    if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude AP.rp = rp end
    rp.FilterDescendantsInstances = ex
    local origin = cf.Position + Vector3.new(0, 1.4, 0) + fwd * 3
    local function cast(deg)
        local r = math.rad(deg)
        local dir = (fwd * math.cos(r) + rightV * math.sin(r)) * range
        local hit = Workspace:Raycast(origin, dir, rp)
        local guard = 0
        while hit and guard < 4 do
            local ins = hit.Instance
            -- abaikan permukaan datar (jalan/rumput), part tembus, dan part transparan; sisanya = penghalang
            local solid = ins.CanCollide and ins.Transparency < 0.95 and math.abs(hit.Normal.Y) < 0.65
            if solid then return hit.Distance end
            guard = guard + 1
            ex[#ex + 1] = ins
            rp.FilterDescendantsInstances = ex
            hit = Workspace:Raycast(origin, dir, rp)
        end
        return range
    end
    local c = math.min(cast(0), cast(5), cast(-5))
    local l = math.min(cast(-14), cast(-30))
    local r = math.min(cast(14), cast(30))
    return c, l, r, range
end
function X.apKeys(thr, steer)
    local AP = X.AP
    local vim = X.VIM
    if not vim then return end
    AP.keys = AP.keys or {}
    local pwm = (tick() % 0.25) / 0.25
    local want = {W = thr > 0.15, S = thr < -0.15, A = steer < -0.2 and pwm < -steer, D = steer > 0.2 and pwm < steer}
    for k, on in pairs(want) do
        if (AP.keys[k] or false) ~= on then
            AP.keys[k] = on
            pcall(function() vim:SendKeyEvent(on, Enum.KeyCode[k], false, game) end)
        end
    end
end
function X.apReleaseKeys()
    local AP = X.AP
    if AP.keys and X.VIM then
        for k, on in pairs(AP.keys) do if on then pcall(function() X.VIM:SendKeyEvent(false, Enum.KeyCode[k], false, game) end) end end
    end
    AP.keys = {}
end
-- perencana jalur: nilai 11 arah (-45..+45 derajat) lalu pilih yang paling searah rute, paling lega, dan tetap di aspal
function X.apPrep(seat)
    local AP = X.AP
    local ex = {}
    if LP.Character then ex[#ex + 1] = LP.Character end
    local car = X.myCar()
    if car then ex[#ex + 1] = car end
    local m = seat:FindFirstAncestorOfClass("Model")
    if m and m ~= car then ex[#ex + 1] = m end
    local rp = AP.rp
    if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude AP.rp = rp end
    AP.rpEx = ex
    rp.FilterDescendantsInstances = ex
end
function X.apCast(origin, dir, range)
    local AP = X.AP
    local rp, ex = AP.rp, AP.rpEx
    local n0 = #ex
    local d = dir * range
    local hit = Workspace:Raycast(origin, d, rp)
    local guard = 0
    local res = range
    while hit and guard < 3 do
        local ins = hit.Instance
        if ins.CanCollide and ins.Transparency < 0.95 and math.abs(hit.Normal.Y) < 0.65 and not ins:IsA("Terrain") then res = hit.Distance break end
        if ins:IsA("Terrain") and math.abs(hit.Normal.Y) < 0.5 and hit.Material ~= Enum.Material.Water then res = hit.Distance break end
        guard = guard + 1
        ex[#ex + 1] = ins
        rp.FilterDescendantsInstances = ex
        hit = Workspace:Raycast(origin, d, rp)
    end
    if #ex > n0 then for i = #ex, n0 + 1, -1 do ex[i] = nil end rp.FilterDescendantsInstances = ex end
    return res
end
function X.apProbe(cf, fwd, right, phi, L, range, origin)
    local AP = X.AP
    local dir = fwd * math.cos(phi) + right * math.sin(phi)
    local dObs = AP.Avoid and X.apCast(origin, dir, range) or range
    local off = 0
    if AP.StayRoad then
        for _, f in ipairs({0.5, 1}) do
            if X.apOff(cf.Position + dir * (L * f)) then off = off + 1 end
        end
    end
    return dObs, off
end
-- Perencana: default = ikuti titik rute (pure pursuit, halus). Cari arah lain HANYA kalau arah ke rute terhalang / injak rumput.
function X.apPlan(seat, cf, fwd, spd, ang)
    local AP = X.AP
    local now = tick()
    local phi0 = math.clamp(ang, -0.8, 0.8)
    local P = AP.plan
    if P and now - (AP.planT or 0) < 0.07 then
        if P.clean and not (AP.commit and now < AP.commit.t) then P.phi = phi0 end
        return P
    end
    AP.planT = now
    X.apPrep(seat)
    local range = math.clamp(14 + spd * 0.9, 20, 90)
    local L = math.clamp(12 + spd * 0.8, 14, 55)
    local right = fwd:Cross(Vector3.yAxis)
    local origin = cf.Position + Vector3.new(0, 1.4, 0) + fwd * 3
    local d0, off0 = X.apProbe(cf, fwd, right, phi0, L, range, origin)
    local cD, cOff = d0, off0
    if math.abs(phi0) > 0.05 then cD, cOff = X.apProbe(cf, fwd, right, 0, L, range, origin) end
    local safe = AP.Safe + spd * 0.2
    local clean = off0 == 0 and d0 > math.max(range * 0.35, safe * 1.5)
    local plan = {phi = phi0, clean = clean, cD = cD, lD = range, rD = range, range = range, off = off0, cOff = cOff, bias = 0}
    if not clean then
        if AP.commit and now < AP.commit.t then
            plan.phi = AP.commit.phi
        else
            local best, bs = phi0, -1e9
            local lastPhi = AP.lastPhi or phi0
            for k = -4, 4 do
                local phi = math.rad(k * 8)
                local dObs, off = X.apProbe(cf, fwd, right, phi, L, range, origin)
                local sc = math.cos(phi - phi0) * 2.4 + (dObs / range) * 0.9 - off * 1.4 - math.abs(phi - lastPhi) * 0.6 - math.abs(phi - phi0) * 0.8
                if dObs < safe then sc = sc - 2 end
                if sc > bs then bs, best = sc, phi end
                if k < 0 then plan.lD = math.min(plan.lD, dObs) elseif k > 0 then plan.rD = math.min(plan.rD, dObs) end
            end
            if bs < 1.0 or (off0 > 0 and d0 > safe * 1.5 and select(2, X.apProbe(cf, fwd, right, best, L, range, origin)) >= off0) then best = phi0 end -- jalan sempit: nggak ada alternatif lebih baik, tetap ikuti rute
            plan.phi = best
            AP.commit = {phi = best, t = now + 0.4}
        end
        AP.lastPhi = plan.phi
    else
        AP.lastPhi = phi0
    end
    -- jaga lajur: sisi kiri/kanan mobil rumput -> dorong setir ke sisi aspal (anti injak rumput)
    if AP.StayRoad then
        local pr = cf.Position + fwd * (5 + spd * 0.3)
        local wl = (X.apOff(pr - right * 2.6) and 1 or 0) + (X.apOff(pr - right * 5.2) and 0.5 or 0)
        local wr = (X.apOff(pr + right * 2.6) and 1 or 0) + (X.apOff(pr + right * 5.2) and 0.5 or 0)
        if wl > 0 and wr == 0 then plan.bias = 0.12 elseif wr > 0 and wl == 0 then plan.bias = -0.12 end -- satu sisi rumput: geser tipis ke aspal. dua sisi rumput = jalan sempit, jangan goyang
    end
    AP.plan = plan
    return plan
end
-- ambil alih manual: kalau lo pegang gas / setir sendiri, autopilot diam dulu
X.apTouch = {}
conn(UIS.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.Touch then
        local vp, p = Camera.ViewportSize, i.Position
        if p.Y > vp.Y * 0.6 and (p.X < vp.X * 0.3 or p.X > vp.X * 0.7) then X.apTouch[i] = true end
    end
end)
conn(UIS.InputEnded, function(i) X.apTouch[i] = nil end)
function X.apManual()
    local AP = X.AP
    if not AP.Manual then return false end
    for _ in pairs(X.apTouch) do return true end
    if AP.Mode ~= "Tombol" then
        for _, k in ipairs({Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right}) do
            if UIS:IsKeyDown(k) then return true end
        end
    end
    return false
end
local APOFF = {[Enum.Material.Grass] = true, [Enum.Material.LeafyGrass] = true, [Enum.Material.Ground] = true, [Enum.Material.Sand] = true,
    [Enum.Material.Mud] = true, [Enum.Material.Snow] = true, [Enum.Material.Rock] = true, [Enum.Material.Sandstone] = true,
    [Enum.Material.Water] = true, [Enum.Material.Salt] = true}
function X.apOff(p)
    local AP = X.AP
    local now = tick()
    if not AP.rpg or now - (AP.rpgT or 0) > 1 then
        local rp = AP.rpg or RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        local ex = {}
        if LP.Character then ex[#ex + 1] = LP.Character end
        local car = X.myCar()
        if car then ex[#ex + 1] = car end
        rp.FilterDescendantsInstances = ex
        AP.rpg, AP.rpgT = rp, now
    end
    local hit = Workspace:Raycast(Vector3.new(p.X, p.Y + 8, p.Z), Vector3.new(0, -50, 0), AP.rpg)
    if not hit then return true end -- tidak ada tanah (jurang / luar peta)
    if APOFF[hit.Material] then return true end
    local ins = hit.Instance
    if not ins:IsA("Terrain") then return X.apGrassy(ins.Color) end
    return false
end
-- geser target ke samping sampai ketemu permukaan jalan (bukan rumput/tanah)
function X.apSnap(t, rightV)
    if not X.apOff(t) then return t, false end
    for _, k in ipairs({3, -3, 6, -6, 9, -9, 13, -13}) do
        local q = t + rightV * k
        if not X.apOff(q) then return q, true end
    end
    return t, false
end
function X.apStep(dt)
    dt = dt or 0.016
    local AP = X.AP
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then AP.status = "ON - masuk mobil dulu" X.apReleaseKeys() return end
    local cf = seat.CFrame
    local vel = seat.AssemblyLinearVelocity
    local spd = Vector3.new(vel.X, 0, vel.Z).Magnitude
    AP.spdNow = spd
    if X.apManual() then AP.manualUntil = tick() + 1.2 end
    if tick() < (AP.manualUntil or 0) then
        AP.status = "MANUAL - kamu yang menyetir (autopilot lanjut 1 detik setelah dilepas)"
        X.apReleaseKeys()
        return
    end
    local best, bd
    local path = X.apRoutePath()
    local pts = {}
    local look = AP.Look + spd * 0.22 -- makin cepat makin jauh melihat ke depan
    local arrived = false
    local fwd0 = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    fwd0 = fwd0.Magnitude > 0.01 and fwd0.Unit or Vector3.zAxis
    if AP.Source ~= "Peta GPS" then
        local rb = X.apRibbonPath(cf.Position, fwd0)
        if rb then
            local tgt, off = X.apWalk(rb, cf.Position, look, true)
            if tgt then best = tgt AP.src = "garis hijau 3D (" .. #rb .. " titik)" end
        end
    end
    if not best and path and AP.Source ~= "Garis 3D" then
        local tgt, off, done = X.apWalk(path, cf.Position, look)
        if done and tgt and (cf.Position - tgt).Magnitude < 14 then arrived = true end
        if tgt then best = tgt AP.src = "peta GPS (" .. math.floor(off) .. "m dari jalur)" else AP.src = "peta GPS terlalu jauh dari mobil" end
    end
    if not best then pts = X.apPoints(cf.Position) AP.src = "garis hijau/titik (" .. #pts .. ")" end
    for _, p in ipairs(pts) do
        local rel = cf:PointToObjectSpace(p)
        local d = (p - cf.Position).Magnitude
        if rel.Z < -3 and d > 5 and d < 160 then
            local score = math.abs(d - look)
            if not bd or score < bd then best, bd = p, score end
        end
    end
    local seatDrive = seat:IsA("VehicleSeat") and AP.Mode ~= "Fisika" and AP.Mode ~= "Tombol"
    local function drive(thr, steer)
        if seatDrive then
            pcall(function() seat.SteerFloat = steer if AP.AutoGas then seat.ThrottleFloat = thr end end)
        elseif AP.Mode == "Tombol" then
            X.apKeys(AP.AutoGas and thr or 0, steer)
        else
            local root = seat.AssemblyRootPart or seat
            local fl = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
            if fl.Magnitude > 0.01 then
                fl = fl.Unit
                local rate = steer * 1.7 * math.clamp(spd / 18, 0.25, 1)
                root.AssemblyAngularVelocity = Vector3.new(0, -rate, 0)
                if AP.AutoGas then
                    local sp = thr >= 0 and math.min(AP.Speed, spd + 26 * dt * thr) or math.max(0, spd - 55 * dt * -thr)
                    root.AssemblyLinearVelocity = Vector3.new(fl.X * sp, vel.Y, fl.Z * sp)
                end
            end
        end
    end
    if arrived then
        AP.status = "SAMPAI tujuan" AP.target = nil
        drive(spd > 2 and -1 or 0, 0) X.apReleaseKeys()
        return
    end
    if not best then
        AP.status = "ON - rute tidak ketemu: pasang tujuan di GPS/peta dulu (" .. (AP.src or "-") .. ")" AP.target = nil
        drive(0, 0)
        return
    end
    AP.target = best
    -- sudut ke target (+ = kanan)
    local rel = cf:PointToObjectSpace(best)
    local ang = math.atan2(rel.X, -rel.Z)
    local plan = X.apPlan(seat, cf, fwd0, spd, ang)
    local cD, lD, rD, range = plan.cD, plan.lD, plan.rD, plan.range
    local stopD = AP.Safe + spd * 0.35
    -- PD controller: P = sudut ke rute (makin cepat makin lembut), D = laju putar mobil (redam goyang kanan-kiri)
    local yaw = seat.AssemblyAngularVelocity.Y
    local kp = 1.1 / (0.6 + spd * 0.014)
    local kd = 0.3 / (1 + spd * 0.02)
    local steerRaw = math.clamp(plan.phi * kp + plan.bias + yaw * kd, -1, 1)
    if math.abs(steerRaw) < 0.04 then steerRaw = 0 end
    local roadSlow = 1
    if plan.off > 0 then roadSlow = 0.75 elseif plan.cOff > 0 then roadSlow = 0.85 end
    if math.abs(plan.phi) > 0.35 then roadSlow = roadSlow * 0.8 end
    local cur = AP.steer or 0
    local delta = (steerRaw - cur) * math.clamp(dt * AP.Smooth, 0, 1)
    delta = math.clamp(delta, -5 * dt, 5 * dt)
    AP.steer = cur + delta
    local steer = AP.steer
    local want = AP.Speed * (1 - 0.6 * math.abs(steer)) * (1 - 0.35 * math.clamp(math.abs(ang) / 1.2, 0, 1))
    if AP.cornerAng and AP.cornerDist and AP.cornerDist < 14 + spd * 1.3 then
        want = math.min(want, AP.Speed * math.clamp(1 - AP.cornerAng / 1.5, 0.22, 1)) -- pelankan sebelum belokan
    end
    want = want * roadSlow
    local blocked = false
    if AP.Avoid and cD < range then
        if cD <= stopD then want, blocked = 0, true
        else want = math.min(want, want * (cD - stopD) / math.max(1, range - stopD)) end
    end
    -- anti macet / nabrak: kalau mau jalan tapi tak bergerak -> mundur sebentar sambil belok
    local now = tick()
    if AP.revUntil and now < AP.revUntil then
        drive(-0.8, -(AP.revSteer or 0))
        AP.status = "mundur (lepas dari halangan)"
        return
    end
    if (want > 6 or blocked) and spd < 1.2 then AP.stuckT = AP.stuckT or now else AP.stuckT = nil end
    if AP.stuckT and now - AP.stuckT > (blocked and 4 or 2.5) then
        AP.stuckT = nil AP.revUntil = now + 1.3 AP.revSteer = (lD > rD) and -1 or 1
    end
    local thr = math.clamp((want - spd) / 8, -1, 1)
    if want <= 0.5 and spd < 2 then thr = 0 end
    drive(thr, steer)
    AP.status = string.format("%d km/j (maks %d) | %s%s", math.floor(spd * 0.9), math.floor(AP.Speed * 0.9), AP.src or "-",
        blocked and " | TERHALANG" or (cD < range and " | menghindar" or (roadSlow < 1 and " | kembali ke jalan" or "")))
end
function X.apStop()
    X.apReleaseKeys()
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if seat and seat:IsA("VehicleSeat") then pcall(function() seat.SteerFloat = 0 seat.ThrottleFloat = 0 end) end
    X.AP.steer = 0 X.AP.stuckT = nil X.AP.revUntil = nil
end
function X.apFloat()
    local AP = X.AP
    if X.apFloatUI then return end
    local f = make("Frame", {Name = "APFloat", Size = UDim2.fromOffset(120, 34), Position = UDim2.fromOffset(M.APX or 10, M.APY or 120),
        BackgroundColor3 = Color3.fromRGB(10, 10, 14), BorderSizePixel = 0, ZIndex = 35, Visible = M.APFloat ~= false}, gui)
    local fs = make("UIStroke", {Color = C.Accent, Thickness = 1}, f)
    reg(function(c) fs.Color = c end)
    local main = make("TextButton", {Size = UDim2.fromOffset(70, 34), BackgroundTransparency = 1, Text = "AP OFF", Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = C.Dim, AutoButtonColor = false, ZIndex = 36}, f)
    local function mini(txt, x, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(22, 26), Position = UDim2.fromOffset(x, 4), BackgroundColor3 = Color3.fromRGB(28, 28, 32), Text = txt,
            Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 36}, f)
        b.MouseButton1Click:Connect(cb)
    end
    mini("-", 72, function() AP.Speed = math.max(20, AP.Speed - 5) end)
    mini("+", 96, function() AP.Speed = math.min(140, AP.Speed + 5) end)
    local down, moved, sp0, fp0
    main.InputBegan:Connect(function(i)
        if isPress(i) then down, moved, sp0, fp0 = true, false, i.Position, f.Position end
    end)
    conn(UIS.InputChanged, function(i)
        if down and isMove(i) then
            local d = i.Position - sp0
            if d.Magnitude > 6 then moved = true end
            if moved then
                local vp = Camera.ViewportSize
                f.Position = UDim2.fromOffset(math.clamp(fp0.X.Offset + d.X, 0, vp.X - 120), math.clamp(fp0.Y.Offset + d.Y, 0, vp.Y - 34))
            end
        end
    end)
    conn(UIS.InputEnded, function(i)
        if down and isPress(i) then
            down = false
            if moved then M.APX, M.APY = f.Position.X.Offset, f.Position.Y.Offset
            else
                AP.On = not AP.On AP.idx = nil AP.pathT = nil
                if AP.On then X.apInit() else X.apStop() AP.status = "OFF" end
            end
        end
    end)
    X.apFloatUI = f
    task.spawn(function()
        while running do
            task.wait(0.25)
            pcall(function()
                f.Visible = M.APFloat ~= false
                main.Text = AP.On and ("AP " .. math.floor(AP.Speed * 0.9)) or "AP OFF"
                main.TextColor3 = AP.On and C.Text or C.Dim
            end)
        end
    end)
end
function X.buildAutopilot(T)
    local AP = X.AP
    T:Section("Autopilot Mobil (ikut rute GPS)")
    T:Toggle("Autopilot ON", AP, "On", function(on)
        if on then X.apInit() else X.apStop() AP.status = "OFF" end
        AP.idx = nil AP.pathT = nil
        notify(on and "Autopilot ON - pasang tujuan GPS, duduk di mobil" or "Autopilot OFF")
    end)
    local st = T:Info("Status")
    local stRoute, stCar, stTrip = T:Info("Rute"), T:Info("Kendaraan"), T:Info("Perjalanan")
    T:Toggle("Gas otomatis (auto gas)", AP, "AutoGas")
    T:Toggle("Hindari mobil / bangunan di depan", AP, "Avoid")
    T:Toggle("Anti injak rumput (tetap di aspal)", AP, "StayRoad")
    T:Toggle("Ambil alih kalau gas/setir manual", AP, "Manual")
    T:Toggle("Tombol floating AP di layar", M, "APFloat")
    T:Slider("Kecepatan maksimum", AP, "Speed", 20, 140, 5)
    T:Slider("Jarak aman rem (stud)", AP, "Safe", 4, 30, 1)
    T:Slider("Jarak lihat ke depan", AP, "Look", 8, 50, 1)
    T:Slider("Respons setir (kecil = halus)", AP, "Smooth", 1, 10, 1)
    T:Segment("Mode kendali", AP, "Mode", {"Auto", "Fisika", "Tombol"})
    T:Segment("Sumber jalur", AP, "Source", {"Auto", "Garis 3D", "Peta GPS"})
    T:Toggle("Cadangan: deteksi part hijau", AP, "Color")
    T:Note("Pasang tujuan di peta/GPS game, duduk di mobil, nyalakan. Setir diperhalus dan jarak pandang ikut kecepatan. Sensor depan (5 sinar) bikin mobil melambat, menghindar, atau berhenti kalau ada mobil/bangunan; kalau macet dia mundur sendiri. Mode: Auto = gas+setir kursi; Fisika = dorong mobil langsung; Tombol = menekan W/A/S/D otomatis (buat mobil custom).", 112)
    T:Button("SALIN INFO GARIS (debug, kirim ke developer)", function()
        X.apInit()
        local out, n = {"rib=" .. (function() local c = 0 for _ in pairs(AP.rib) do c = c + 1 end return c end)() .. " beams=" .. (function() local c = 0 for _ in pairs(AP.beams) do c = c + 1 end return c end)()}, 0
        for o in pairs(AP.rib) do
            n = n + 1 if n > 25 then break end
            out[#out + 1] = o.ClassName .. " " .. o:GetFullName() .. " size=" .. tostring(o.Size) .. " col=" .. tostring(o.Color) .. " pos=" .. tostring(o.Position)
        end
        local r = X.myRoot and X.myRoot() or myRoot()
        local m = X.MM or {}
        local pg = LP:FindFirstChild("PlayerGui")
        local mm = pg and pg:FindFirstChild("Minimap")
        local rt = mm and mm:FindFirstChild("Route", true)
        out[#out + 1] = "minimapRoute=" .. tostring(rt and #rt:GetChildren() or "nil") .. " me=" .. tostring(r and r.Position)
        if setclipboard then setclipboard(table.concat(out, "\n")) notify("Info garis disalin") else notify("setclipboard tidak ada") end
    end)
    X.apFloat()
    task.spawn(function()
        while running do
            task.wait(0.4)
            pcall(function()
                st.Text = AP.status
                local n = AP.path and #AP.path or 0
                stRoute.Text = n > 0 and (n .. " titik rute | sumber " .. tostring(AP.src or "-")) or "belum ada rute (pasang tujuan GPS)"
                local ch = LP.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local seat = hum and hum.SeatPart
                local car = seat and seat:FindFirstAncestorOfClass("Model")
                stCar.Text = seat and ((car and car.Name or seat.Name) .. " | " .. math.floor((AP.spdNow or 0) * 0.9) .. " km/j") or "tidak di mobil"
                local mode = not AP.On and "OFF" or (tick() < (AP.manualUntil or 0) and "manual" or "otomatis")
                stTrip.Text = mode .. " | maks " .. math.floor(AP.Speed * 0.9) .. " km/j | " .. (AP.StayRoad and "anti rumput" or "bebas") .. (AP.Avoid and " | hindari halangan" or "")
            end)
            -- notifikasi masalah (sekali per kejadian, jeda 8 dtk)
            local s0 = tostring(AP.status or "")
            local key = s0:find("TERHALANG", 1, true) and "halang" or (s0:find("rute tidak ketemu", 1, true) and "rute" or (s0:find("mundur", 1, true) and "macet" or nil))
            if AP.On and key and key ~= AP.lastIssue and tick() - (AP.issueT or 0) > 8 then
                AP.lastIssue, AP.issueT = key, tick()
                notify(key == "halang" and "Autopilot: jalan terhalang" or (key == "rute" and "Autopilot: rute GPS tidak ketemu" or "Autopilot: tersangkut, mundur"))
            elseif not key then AP.lastIssue = nil end
        end
    end)
end
conn(RunService.Heartbeat, function(dt)
    if X.AP.On then pcall(X.apStep, dt) end
end)

--// ---- deteksi game ----
local function detectProfile(forceAuto)
    if not forceAuto and M.ProfilePick == "Patrol Sim" then return PROFILES.patrol elseif not forceAuto and M.ProfilePick == "Lifeguard" then return PROFILES.lifeguard elseif not forceAuto and M.ProfilePick == "Universal" then return PROFILES.universal end
    local t0 = os.clock()
    while not GI.Ready and os.clock() - t0 < 4 do task.wait(0.1) end
    local name = (GI.Name .. " " .. game.Name):lower()
    for _, key in ipairs({"patrol", "lifeguard"}) do
        local p = PROFILES[key]
        if table.find(p.ids, game.PlaceId) or table.find(p.ids, game.GameId) then return p end
        for _, m in ipairs(p.match) do if name:find(m, 1, true) then return p end end
    end
    return PROFILES.universal
end

loadProfile = function(p)
    for _, c in ipairs(modConns) do pcall(function() c:Disconnect() end) end
    modConns = {}
    modToken = modToken + 1
    Win.RemoveGroup("game")
    currentProfile = p
    X.profileName = p.name
    subLabel.Text = p.name
    p.build()
    for _, n in ipairs({"Hack"}) do
        if Win.tabs[n] then Win.tabs[n].btn.Visible = true end
    end
    for _, o in ipairs({"HOME", "Home"}) do if Win.tabs[o] then Win.Select(o) break end end
    notify("Profil: " .. p.name)
end

--// ===== AVATAR FULL BODY + DAFTAR PLAYER + ISI TAS =====
function X.isShown(o)
    while o and o:IsA("GuiObject") do
        if not o.Visible then return false end
        o = o.Parent
    end
    return o ~= nil
end
function X.gameAvatar(parent, w, h, pos, who)
    who = who or LP
    local base = make("ImageLabel", {Size = UDim2.fromOffset(w, h), Position = pos or UDim2.fromOffset(0, 0), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
        Image = "rbxthumb://type=Avatar&id=" .. who.UserId .. "&w=420&h=420", ScaleType = Enum.ScaleType.Fit, ClipsDescendants = true}, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, base)
    local vf = make("ViewportFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 2,
        Ambient = Color3.fromRGB(200, 200, 205), LightColor = Color3.fromRGB(255, 255, 255), LightDirection = Vector3.new(-0.6, -0.8, -0.6)}, base)
    local cam = Instance.new("Camera")
    cam.FieldOfView = 34
    cam.Parent = vf
    vf.CurrentCamera = cam
    local wm = Instance.new("WorldModel")
    wm.Parent = vf
    local function shown() return X.isShown(base) end
    local function refresh()
        local ch = who.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not (ch and hrp and ch:FindFirstChild("Head")) then return false end
        local n = 0
        for _, d in ipairs(ch:GetChildren()) do if d:IsA("BasePart") then n = n + 1 end end
        if n < 6 then return false end -- karakter belum lengkap / ke-stream out -> pakai foto akun
        local old = ch.Archivable
        ch.Archivable = true
        local okc, cl = pcall(function() return ch:Clone() end)
        ch.Archivable = old
        if not okc or not cl then return false end
        for _, d in ipairs(cl:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Tool") or d:IsA("BillboardGui") or d:IsA("Highlight") or d:IsA("ForceField") then d:Destroy() end
        end
        local hum = cl:FindFirstChildOfClass("Humanoid")
        if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
        cl:PivotTo(CFrame.new(0, 0, 0))
        for _, o in ipairs(wm:GetChildren()) do o:Destroy() end
        cl.Parent = wm
        cam.CFrame = CFrame.lookAt(Vector3.new(0, 0.9, -11), Vector3.new(0, 0.35, 0))
        vf.Visible = true
        base.ImageTransparency = 1 -- pakai SATU avatar saja: foto akun disembunyikan begitu tampilan in-game siap (tidak numpuk)
        return true
    end
    task.spawn(function()
        local ok = false
        while base.Parent and running do
            local wait = 2
            if shown() then
                local okc, r = pcall(refresh)
                ok = okc and r
                if ok then wait = 25 end
            end
            task.wait(wait)
        end
    end)
    return base
end
function X.playerTools(p)
    local held, list, seen = nil, {}, {}
    local function add(n) n = tostring(n) if n ~= "" and not seen[n] then seen[n] = true list[#list + 1] = n end end
    local ch = p.Character
    local tool = ch and ch:FindFirstChildOfClass("Tool")
    if tool then held = tool.Name add(tool.Name) end
    local bp = p:FindFirstChildOfClass("Backpack")
    if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then add(t.Name) end end end
    local raw = p:GetAttribute("ToolLoadout")
    if type(raw) == "string" then
        local ok, dec = pcall(function() return X.HttpService:JSONDecode(raw) end)
        if ok and type(dec) == "table" then
            for cat, v in pairs(dec) do
                if cat ~= "ORDER" and type(v) == "table" then for _, n in ipairs(v) do add(n) end end
            end
        end
    end
    local sd = p:GetAttribute("Sidearm")
    if type(sd) == "string" then add(sd) end
    return held, list
end
function X.toolText(p)
    local held, list = X.playerTools(p)
    if #list == 0 then return "(tas tidak terlihat)" end
    local out = {}
    for _, n in ipairs(list) do out[#out + 1] = (n == held and "> " or "- ") .. n end
    return table.concat(out, "\n")
end
function X.buildPlayerList(T, ingame)
    local list = T:List()
    local lbls = {}
    local sig = ""
    local function rebuild()
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        lbls = {}
        local arr = Players:GetPlayers()
        table.sort(arr, function(a, b) return a.Name:lower() < b.Name:lower() end)
        for idx, p in ipairs(arr) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 92), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = idx}, list)
            local chr = p.Character
            if ingame then
                X.gameAvatar(r, 62, 86, UDim2.fromOffset(4, 3), p)
            else
                make("ImageLabel", {Size = UDim2.fromOffset(62, 86), Position = UDim2.fromOffset(4, 3), BackgroundColor3 = C.Item, BorderSizePixel = 0,
                    Image = "rbxthumb://type=Avatar&id=" .. p.UserId .. "&w=150&h=150", ScaleType = Enum.ScaleType.Fit}, r)
            end
            local okT, tinfo = pcall(X.teamOf, p)
            if okT and tinfo then
                make("TextLabel", {Size = UDim2.new(0.5, -40, 0, 12), Position = UDim2.fromOffset(72, 19), BackgroundTransparency = 1, Text = tostring(tinfo.full or tinfo.label),
                    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = tinfo.col or C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            end
            make("TextLabel", {Size = UDim2.new(0.5, -40, 0, 15), Position = UDim2.fromOffset(72, 4), BackgroundTransparency = 1,
                Text = p.DisplayName .. (p == LP and " (kamu)" or ""), Font = Enum.Font.Gotham, TextSize = 11,
                TextColor3 = p == LP and C.Accent or C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            local sub = "@" .. p.Name .. "\n" .. p.AccountAge .. " hari"
            local ag = p:GetAttribute("Agency")
            if ag then sub = sub .. "\n" .. tostring(ag) .. (p:GetAttribute("Unit") and (" " .. tostring(p:GetAttribute("Unit"))) or "") end
            if p:GetAttribute("DutyStatus") then sub = sub .. "\n" .. tostring(p:GetAttribute("DutyStatus")) end
            if p.Team then sub = sub .. "\n" .. p.Team.Name end
            make("TextLabel", {Size = UDim2.new(0.5, -40, 1, -36), Position = UDim2.fromOffset(72, 33), BackgroundTransparency = 1, Text = sub, TextWrapped = true,
                Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                TextTruncate = Enum.TextTruncate.AtEnd}, r)
            make("Frame", {Size = UDim2.new(0, 1, 1, -12), Position = UDim2.new(0.5, 30, 0, 6), BackgroundColor3 = C.Border, BorderSizePixel = 0}, r)
            make("TextLabel", {Size = UDim2.new(0.5, -40, 0, 13), Position = UDim2.new(0.5, 36, 0, 3), BackgroundTransparency = 1, Text = "Isi tas",
                Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left}, r)
            lbls[p] = make("TextLabel", {Size = UDim2.new(0.5, -40, 1, -20), Position = UDim2.new(0.5, 36, 0, 17), BackgroundTransparency = 1,
                Text = X.toolText(p), TextWrapped = true, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end
    end
    rebuild()
    task.spawn(function()
        local token = modToken
        while list.Parent and running do
            task.wait(3)
            pcall(function()
                local names = {}
                for _, p in ipairs(Players:GetPlayers()) do names[#names + 1] = p.UserId end
                table.sort(names)
                local s = table.concat(names, ",")
                if s ~= sig then sig = s rebuild() end
                for p, l in pairs(lbls) do if p.Parent then l.Text = X.toolText(p) end end
            end)
        end
    end)
    sig = (function() local n = {} for _, p in ipairs(Players:GetPlayers()) do n[#n + 1] = p.UserId end table.sort(n) return table.concat(n, ",") end)()
    return rebuild
end
--// HOME dashboard: latar + thumbnail game, profil pemain, info game & DRAXX (dibuat sekali, teks diperbarui tiap 2 dtk hanya kalau terlihat)
function X.activeCount()
    local n = 0
    for _, k in ipairs({"Speed", "Fly", "Noclip", "InfJump", "Radar", "Fullbright", "NoFog", "TimeOn", "FOV", "ClickTP", "JumpOn", "GravityOn", "Crosshair"}) do if M[k] then n = n + 1 end end
    if G.Enabled then for _, c in ipairs({S.Player, S.NPC, S.Car}) do if c.Enabled then n = n + 1 end end end
    if X.AIM and X.AIM.On then n = n + 1 end
    if X.AP and X.AP.On then n = n + 1 end
    if X.AK then for _, k in ipairs({"God", "Wall", "Taser"}) do if X.AK[k] then n = n + 1 end end end
    return n
end
function X.homeCard(T)
    local r = T:Raw(168)
    r.ClipsDescendants = true
    local gid = game.GameId
    local icon = "rbxthumb://type=GameIcon&id=" .. tostring(gid) .. "&w=256&h=256"
    local bg = make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Panel, BorderSizePixel = 0, Image = icon, ImageTransparency = 0.45, ScaleType = Enum.ScaleType.Crop, ZIndex = 1}, r)
    local ov = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BackgroundTransparency = 0.28, BorderSizePixel = 0, ZIndex = 2}, r)
    task.delay(7, function() if bg.Parent and not bg.IsLoaded then bg.Image = "" ov.BackgroundTransparency = 0 end end) -- gambar gagal dimuat: polos saja
    local ic = make("ImageLabel", {Size = UDim2.fromOffset(78, 78), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = C.Item2, BorderSizePixel = 0, Image = icon, ScaleType = Enum.ScaleType.Crop, ZIndex = 3}, r)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, ic)
    make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 0.4}, ic)
    local function L(txt, y, sz, col, x, w, font)
        return make("TextLabel", {Size = UDim2.new(1, -(x + 10) - (w or 0), 0, sz + 4), Position = UDim2.fromOffset(x, y), BackgroundTransparency = 1, Text = txt, Font = font or Enum.Font.Gotham,
            TextSize = sz, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, r)
    end
    local tName = L(GI.Name, 10, 15, C.Text, 98)
    local tId = L("Place " .. tostring(game.PlaceId), 32, 10, C.Dim, 98)
    local tSrv = L("", 48, 10, C.Accent, 98)
    local tNote = L("", 64, 10, C.Dim, 98)
    -- profil pemain (avatar akun: headshot, bukan full body in-game)
    local hs = make("ImageLabel", {Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(10, 100), BackgroundColor3 = C.Item2, BorderSizePixel = 0, Image = headshot(LP.UserId), ZIndex = 3}, r)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, hs)
    L(LP.DisplayName, 100, 12, C.Text, 58)
    L("@" .. LP.Name, 117, 10, C.Dim, 58)
    local tDx = L("", 134, 10, C.Dim, 10)
    local tAct = L("", 100, 11, C.Accent, 150)
    tAct.TextXAlignment = Enum.TextXAlignment.Right tAct.Position = UDim2.new(0, 150, 0, 100) tAct.Size = UDim2.new(1, -160, 0, 15)
    local function upd()
        tName.Text = GI.Name
        local pl, mx = #Players:GetPlayers(), Players.MaxPlayers
        tSrv.Text = "Server: " .. pl .. "/" .. mx .. " pemain  |  Ping " .. getPing()
        local pn = tonumber((getPing():match("%d+"))) or 0
        tNote.Text = "Koneksi: " .. (pn == 0 and "-" or (pn < 150 and "Stabil" or (pn < 300 and "Sedang" or "Lambat"))) .. "  |  " .. (currentProfile and currentProfile.name or "-")
        tDx.Text = "DRAXX v9.5  |  " .. (X.lastNote and ("Info: " .. X.lastNote:sub(1, 42)) or "Sistem siap")
        tAct.Text = X.activeCount() .. " fitur aktif"
    end
    pcall(upd)
    task.spawn(function()
        while r.Parent and running do
            task.wait(2)
            if X.isShown(r) then pcall(upd) end
        end
    end)
    return r
end
function X.bodyCard(T, mode)
    local r = T:Raw(160)
    local w = 92
    if mode == "game" then X.gameAvatar(r, w, 152, UDim2.fromOffset(0, 4))
    else
        make("ImageLabel", {Size = UDim2.fromOffset(w, 152), Position = UDim2.fromOffset(0, 4), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
            Image = "rbxthumb://type=Avatar&id=" .. LP.UserId .. "&w=420&h=420", ScaleType = Enum.ScaleType.Fit}, r)
    end
    local tl = make("TextLabel", {Size = UDim2.new(1, -(w + 10), 0, 18), Position = UDim2.fromOffset(w + 10, 8), BackgroundTransparency = 1, Text = LP.DisplayName,
        Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
    local lines = {"@" .. LP.Name, "ID " .. LP.UserId, LP.AccountAge .. " hari"}
    if mode == "game" then
        if LP:GetAttribute("Agency") then lines[#lines + 1] = "Agency: " .. tostring(LP:GetAttribute("Agency")) end
        lines[#lines + 1] = "Tampilan = outfit di dalam game"
    else
        lines[#lines + 1] = "Tampilan = avatar akun Roblox"
    end
    make("TextLabel", {Size = UDim2.new(1, -(w + 10), 0, 120), Position = UDim2.fromOffset(w + 10, 28), BackgroundTransparency = 1, Text = table.concat(lines, "\n"),
        Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true}, r)
    return r
end

X.loadUI(0.4, "Membangun tab") task.wait()
--// ================= TAB UMUM =================
do
    local LEFT = Enum.TextXAlignment.Left
    local function userCard(T, size)
        local r = T:Raw(size + 8)
        local av = make("ImageLabel", {Size = UDim2.fromOffset(size, size), Position = UDim2.fromOffset(0, 4), BackgroundColor3 = C.Item2,
            Image = headshot(LP.UserId), BorderSizePixel = 0}, r)
        local avs = make("UIStroke", {Color = C.Accent, Thickness = 1}, av)
        reg(function(c) avs.Color = c end)
        make("TextLabel", {Size = UDim2.new(1, -(size + 10), 0, 18), Position = UDim2.fromOffset(size + 10, 6), BackgroundTransparency = 1, Text = LP.DisplayName,
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, r)
        make("TextLabel", {Size = UDim2.new(1, -(size + 10), 0, 14), Position = UDim2.fromOffset(size + 10, 25), BackgroundTransparency = 1,
            Text = "@" .. LP.Name .. "  |  ID " .. LP.UserId, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = LEFT,
            TextTruncate = Enum.TextTruncate.AtEnd}, r)
        return r
    end

    ---------------------------------------------------------------- HOME
    local pHome = Win.AddTab("HOME", "home", 0)
    pHome:Section("HOME")
    X.homeCard(pHome)
    pHome:Section("Ringkasan")
    local ovAct, ovSys, ovProf = pHome:Info("Fitur aktif"), pHome:Info("Sistem"), pHome:Info("Profil game")
    task.spawn(function()
        while running do
            task.wait(2)
            if X.isShown(ovAct) then pcall(function()
                local names = {}
                if G.Enabled then for k, c in pairs({Player = S.Player, NPC = S.NPC, Car = S.Car}) do if c.Enabled then names[#names + 1] = "ESP " .. k end end end
                for _, k in ipairs({"Speed", "Fly", "Noclip", "Radar", "InfJump"}) do if M[k] then names[#names + 1] = k end end
                if X.AIM.On then names[#names + 1] = "Aim" end
                if X.AP.On then names[#names + 1] = "Autopilot" end
                if X.AK.Taser then names[#names + 1] = "Taser" end
                if X.AK.God then names[#names + 1] = "God" end
                ovAct.Text = #names > 0 and table.concat(names, ", ") or "tidak ada"
                ovSys.Text = math.floor((X.fps or 0) + 0.5) .. " FPS | " .. getPing() .. " | " .. math.floor(collectgarbage("count") / 1024) .. " MB"
                ovProf.Text = currentProfile and currentProfile.name or "-"
            end) end
        end
    end)
    pHome:Section("Karakter (tampilan in-game)")
    X.bodyCard(pHome, "game")
    pHome:Note("Tap Smart Floating (pil kecil, bisa digeser) buat info cepat. Menu kiri: ESP = Player/NPC/Car, Patrol = kejadian + TP + bukti/BOLO/aim, Hack = radar/fly/speed, Akun = server + profil, Setelan = tema + simpan.", 52)
    pHome:Section("Pesan Dev")
    local msgList = pHome:List()
    function X.adminRefresh()
        for _, c in ipairs(msgList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local n = 0
        for i, m in ipairs(X.AdminMsgs or {}) do
            n = n + 1
            local f = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, msgList)
            make("Frame", {Size = UDim2.fromOffset(2, 30), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, f)
            make("TextLabel", {Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, Text = tostring(m), TextWrapped = true,
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Text, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Center}, f)
        end
        if n == 0 then
            local f = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, msgList)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(belum ada pesan dari dev)", Font = Enum.Font.Gotham, TextSize = 10,
                TextColor3 = C.Dim, TextXAlignment = LEFT}, f)
        end
    end
    function X.adminMsg(text)
        X.AdminMsgs = X.AdminMsgs or {}
        table.insert(X.AdminMsgs, 1, os.date("%H:%M") .. "  " .. tostring(text))
        while #X.AdminMsgs > 6 do table.remove(X.AdminMsgs) end
        X.adminRefresh()
    end
    X.adminRefresh()
    pHome:Button("HAPUS PESAN", function() X.AdminMsgs = {} X.adminRefresh() end)
    pHome:Section("Quick Toggle")
    pHome:Toggle("ESP (master)", G, "Enabled")
    pHome:Toggle("Radar", M, "Radar")
    pHome:Toggle("HUD ancaman", G, "ThreatHUD")
    pHome:Toggle("Speed Hack", M, "Speed")
    pHome:Toggle("Fly", M, "Fly", function(on) notify(on and "Fly ON (tombol UP/DN muncul)" or "Fly OFF") end)
    pHome:Toggle("Noclip", M, "Noclip")
    pHome:Toggle("Anti AFK", M, "AntiAFK")
    pHome:Toggle("Smart Floating", M, "Island", function(on) X.islandSet(on) end)
    pHome:Section("Status")
    local iFps, iPing, iPl, iPos = pHome:Info("FPS"), pHome:Info("Ping"), pHome:Info("Players"), pHome:Info("Posisi")
    local iNear, iBk = pHome:Info("Unit polisi terdekat"), pHome:Info("Minta backup")
    local iNpc, iCar, iInc, iThr = pHome:Info("NPC track/tampil"), pHome:Info("Mobil track/tampil"), pHome:Info("Kejadian"), pHome:Info("Ancaman")
    pHome:Section("Unit Online (per team)")
    local tI = {}
    for _, k in ipairs(X.TORDER) do tI[k] = pHome:Info(X.TEAMS[k].label) end
    pHome:Button("COPY POSISI", function()
        local r = myRoot()
        if r then copy(string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z)) end
    end)
    pHome:Section("Game")
    local gTitle, gMap, gPlace, gUp = pHome:Info("Game"), pHome:Info("Map"), pHome:Info("Place ID"), pHome:Info("Server aktif")
    gPlace.Text = tostring(game.PlaceId)
    pHome:Button("COPY JOB ID", function() copy(game.JobId) end)
    pHome:Button("COPY PLACE ID", function() copy(tostring(game.PlaceId)) end)

    ---------------------------------------------------------------- VISUAL / FLY / MISC
    local pVis = Win.AddTab("Hack", "visual", 20)
    pVis:Cat("Aksi")
    X.buildActions(pVis)
    pVis:Cat("Autopilot")
    X.buildAutopilot(pVis)
    pVis:Cat("Radar & HUD")
    pVis:Section("Radar")
    pVis:Toggle("Radar", M, "Radar")
    pVis:Slider("Ukuran radar", M, "RadarSize", 80, 300, 5)
    pVis:Slider("Jangkauan (studs)", M, "RadarRange", 50, 1000, 10)
    pVis:Slider("Posisi X (%)", M, "RadarPosX", 0, 100, 1)
    pVis:Slider("Posisi Y (%)", M, "RadarPosY", 0, 100, 1)
    pVis:Slider("Transparansi latar", M, "RadarAlpha", 0.1, 1, 0.05)
    pVis:Slider("Ukuran titik", M, "RadarDot", 3, 10, 1)
    pVis:Toggle("Putar ikut kamera", M, "RadarRotate")
    pVis:Toggle("Geser radar (drag)", M, "RadarDrag")
    pVis:Button("RESET POSISI RADAR", function() M.RadarPosX, M.RadarPosY, M.RadarSize, M.RadarRange = 9, 26, 130, 250 notify("Radar direset (ganti tab buat refresh slider)") end)
    pVis:Section("HUD")
    pVis:Toggle("Crosshair", M, "Crosshair")
    pVis:Toggle("Watermark + FPS", M, "Watermark")
    pVis:Toggle("HUD ancaman (atas)", G, "ThreatHUD")
    pVis:Slider("Jarak panah ancaman", G, "ArrowRange", 50, 800, 10)
    pVis:Cat("Dunia")
    pVis:Section("World")
    pVis:Toggle("Custom FOV", M, "FOV", function(on) if not on then Camera.FieldOfView = 70 end end)
    pVis:Slider("FOV Value", M, "FOVValue", 40, 120, 1)
    pVis:Toggle("Fullbright", M, "Fullbright", function(on) if not on then X.restoreLighting() end end)
    pVis:Toggle("No Fog", M, "NoFog", function(on) if not on then X.restoreLighting() end end)
    pVis:Toggle("Custom Time", M, "TimeOn", function(on) if not on then X.restoreLighting() end end)
    pVis:Slider("Time of Day", M, "TimeValue", 0, 24, 0.5)
    pVis:Toggle("Unlimited Zoom", M, "UnlimitedZoom", function(on) if not on then LP.CameraMaxZoomDistance = X.origZoom end end)

    local pFly = Win.AddTab("Hack", "visual", 20)
    pFly:Cat("Gerak")
    pFly:Section("Fly Hack")
    pFly:Toggle("Enable Fly", M, "Fly", function(on) notify(on and "Fly ON (tombol UP/DN muncul)" or "Fly OFF") end)
    pFly:Slider("Fly Speed", M, "FlySpeed", 20, 250, 1)
    pFly:Toggle("Noclip", M, "Noclip")
    pFly:Note("Joystick = arah terbang. Tombol UP/DN di kanan layar = naik/turun. PC: E/Space naik, Q/Shift turun.", 44)

    local pMisc = Win.AddTab("Hack", "visual", 20)
    pMisc:Section("Movement")
    pMisc:Toggle("Speed Hack", M, "Speed")
    pMisc:Segment("Metode Speed", M, "SpeedMode", {"CFrame", "Velocity", "WalkSpeed"})
    pMisc:Slider("Kecepatan", M, "SpeedValue", 16, 250, 1)
    pMisc:Note("Kalau speed gak jalan, ganti metode. CFrame paling tahan ditimpa game; WalkSpeed bisa ditimpa script game.", 40)
    pMisc:Toggle("Jump Power", M, "JumpOn", function(on)
        if not on then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.JumpPower = 50 end end
    end)
    pMisc:Slider("Jump Value", M, "JumpValue", 50, 300, 1)
    pMisc:Toggle("Custom Gravity", M, "GravityOn", function(on) if not on then Workspace.Gravity = X.origGravity end end)
    pMisc:Slider("Gravity", M, "GravityValue", 0, 196, 1)
    pMisc:Toggle("Infinite Jump", M, "InfJump")
    pMisc:Toggle("Click TP (Ctrl+Klik)", M, "ClickTP")
    pMisc:Section("Lainnya")
    pMisc:Toggle("Anti AFK", M, "AntiAFK")
    pMisc:Toggle("Notif join / leave", M, "JoinNotify")
    pMisc:Button("SERVER HOP", function() notify("Mencari server...") pcall(function() X.TeleportService:Teleport(game.PlaceId, LP) end) end)

    ---------------------------------------------------------------- SERVER
    local pSrv = Win.AddTab("Akun", "profile", 23)
    pSrv:Cat("Server")
    pSrv:Section("Info Server")
    local card = pSrv:Raw(56)
    local gicon = make("ImageLabel", {Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(0, 4), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
        Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150"}, card)
    local sTitle = make("TextLabel", {Size = UDim2.new(1, -58, 0, 20), Position = UDim2.fromOffset(56, 8), BackgroundTransparency = 1, Text = "...",
        Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local sSub = make("TextLabel", {Size = UDim2.new(1, -58, 0, 14), Position = UDim2.fromOffset(56, 30), BackgroundTransparency = 1, Text = "-",
        Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local sUni, sJob, sPl, sPing = pSrv:Info("Game ID"), pSrv:Info("Job ID"), pSrv:Info("Players"), pSrv:Info("Ping")
    sUni.Text = tostring(game.GameId)
    sJob.Text = game.JobId ~= "" and game.JobId or "Studio"
    pSrv:Button("REJOIN SERVER", function() X.TeleportService:Teleport(game.PlaceId, LP) end)
    pSrv:Section("Users in Server (full body + isi tas)")
    local rebuildUsers = X.buildPlayerList(pSrv)
    pSrv:Button("COPY USER LIST", function()
        local out = {}
        for _, p in ipairs(Players:GetPlayers()) do table.insert(out, p.DisplayName .. " (@" .. p.Name .. ") ID:" .. p.UserId) end
        copy(table.concat(out, "\n"))
    end)
    rebuildUsers()
    conn(Players.PlayerAdded, function(p)
        if M.JoinNotify then notify("+ " .. p.DisplayName .. " join") end
        task.delay(0.5, rebuildUsers)
    end)
    conn(Players.PlayerRemoving, function(p)
        if M.JoinNotify then notify("- " .. p.DisplayName .. " leave") end
        task.delay(0.3, rebuildUsers)
    end)

    ---------------------------------------------------------------- PROFILE
    local pPro = Win.AddTab("Akun", "profile", 23)
    pPro:Cat("Profil")
    pPro:Section("Akun")
    X.bodyCard(pPro, "account")
    local pName, pUser, pId, pAge, pTeam = pPro:Info("Display name"), pPro:Info("Username"), pPro:Info("User ID"), pPro:Info("Umur akun"), pPro:Info("Team")
    pName.Text, pUser.Text, pId.Text, pAge.Text = LP.DisplayName, "@" .. LP.Name, tostring(LP.UserId), LP.AccountAge .. " hari"
    pPro:Button("COPY USERNAME", function() copy(LP.Name) end)
    pPro:Button("COPY USER ID", function() copy(tostring(LP.UserId)) end)
    pPro:Section("Sesi")
    local pSes, pProf, pCfg, pSaved = pPro:Info("Waktu sesi"), pPro:Info("Profil game"), pPro:Info("Config"), pPro:Info("Auto-save")
    pCfg.Text = "DRAXX_config.json"
    pSaved.Text = "tiap 4 detik"
    pPro:Section("Statistik Sesi")
    local pHit = pPro:Info("Ancaman terdeteksi (max)")
    X.maxThreat = 0

    ---------------------------------------------------------------- SETTINGS
    local pSet = Win.AddTab("Setelan", "config", 25)
    pSet:Cat("Antarmuka")
    pSet:Section("Antarmuka")
    pSet:Slider("UI Scale", M, "UIScale", 0.6, 1.5, 0.05, function(v) mscale.Scale = v end)
    function X.reapplyUI()
        pcall(function() mscale.Scale = M.UIScale or mscale.Scale end)
        pcall(function() layout(true) end)
        pcall(function() X.islandSet(M.Island) end)
        pcall(function() if X.floatSet then X.floatSet(M.FloatBtn) end end)
        pcall(function() if X.uiTick then X.uiTick() end end)
    end
    pSet:Toggle("Smart Floating", M, "Island", function(on) X.islandSet(on) if X.bannerPaint then X.bannerPaint() end end)
    pSet:Toggle("Banner game di atas menu", M, "Banner", function() layout(true) end)
    pSet:Toggle("Smart Floating auto-tutup", M, "IslandAuto")
    pSet:Toggle("Smart Floating muncul saat ada call baru", M, "IslandPop")
    pSet:Toggle("Tombol floating (DX)", M, "FloatBtn", function(on) if X.floatSet then X.floatSet(on) end end)
    pSet:Toggle("Notif join / leave", M, "JoinNotify")
    pSet:Toggle("Kirim data ke panel", M, "Telemetry")
    pSet:Button("RESET UKURAN WINDOW", function() userSized = false W, H = calcSize() layout(true) end)
    pSet:Button("RESET POSISI SMART FLOATING", function() X.islandReset() end)
    pSet:Section("Teks ESP")
    pSet:Toggle("Outline teks tebal (gaya lama)", M, "TextOutline", function(on)
        for o in pairs(X.texts or {}) do pcall(function() o.Outline = on end) end
    end)
    pSet:Note("Default MATI: teks ESP tipis dan bersih. Nyalakan kalau teks sulit dibaca di background terang.", 30)
    pSet:Section("Scan Otomatis")
    pSet:Toggle("Auto scan NPC / mobil", M, "AutoScan")
    pSet:Slider("Interval scan (detik)", M, "ScanEvery", 2, 30, 1)
    pSet:Note("Scan jalan sendiri di background dan tiap ada objek baru muncul. Tidak perlu tombol rescan lagi.", 40)
    pSet:Section("Profil Game")
    local pf = M
    pSet:Cycle("Profil", pf, "ProfilePick", {"Auto", "Patrol Sim", "Lifeguard", "Universal"}, function(v)
        if v == "Auto" then task.spawn(function() loadProfile(detectProfile(true)) end)
        elseif v == "Patrol Sim" then loadProfile(PROFILES.patrol)
        elseif v == "Lifeguard" then loadProfile(PROFILES.lifeguard)
        else loadProfile(PROFILES.universal) end
    end)
    pSet:Cat("ESP Global")
    pSet:Section("ESP Global")
    pSet:Toggle("Master Switch", G, "Enabled")
    pSet:Toggle("Team Check (Player)", G, "TeamCheck")
    pSet:Toggle("Team Color", G, "TeamColor")
    pSet:Toggle("Rainbow ESP", G, "Rainbow")
    pSet:Slider("Max Distance", G, "MaxDistance", 100, 5000, 50)
    pSet:Slider("Text Size", G, "TextSize", 10, 24, 1)
    pSet:Slider("Line Thickness", G, "Thickness", 1, 5, 1)
    pSet:Cycle("Tracer Origin", G, "TracerOrigin", {"Bottom", "Center", "Top"})
    pSet:Section("ESP Appearance")
    pSet:Note("Gaya ESP dipilih per tab (Player / NPC / Car): satu pilihan gaya untuk tiap ESP. Tata letak kartu (anti-tumpuk, batas layar, garis penghubung) diatur otomatis oleh Layout Engine global.", 52)
    pSet:Section("ESP Density / Display")
    pSet:Segment("Mode tampilan", M, "EspMode", {"Full", "Balanced", "Minimal"})
    pSet:Toggle("Distance-based detail", M, "EspDetail")
    pSet:Toggle("Smart visibility", M, "EspSmart")
    pSet:Toggle("Compact mode", M, "EspCompact")
    pSet:Toggle("Overlap management", M, "EspOverlap")
    pSet:Slider("Kepadatan informasi", M, "EspDensity", 0, 100, 5)
    pSet:Slider("Batas kartu padat (0 = auto)", M, "EspMaxCards", 0, 80, 5)
    pSet:Toggle("Adaptive performance (anti-freeze)", M, "EspAdaptive")
    pSet:Slider("Batas entity digambar (0 = auto)", M, "EspMaxDraw", 0, 80, 2)
    pSet:Note("Full = semua info | Balanced = info penting | Minimal = nama + indikator. Smart visibility mengurangi info sekunder saat layar ramai; kepadatan tinggi = lebih banyak kartu boleh detail.", 48)
    pSet:Cat("Tema & Config")
    pSet:Section("Tema lengkap (pratinjau)")
    local sel = X.FULL[1]
    for _, v in ipairs(X.FULL) do if v.name == M.Theme then sel = v end end
    local prev = pSet:Raw(86)
    prev:SetAttribute("NoTheme", true)
    local pvN = {}
    local function pvf(par, x, y, w, h)
        local f = make("Frame", {Size = UDim2.new(w, 0, h, 0), Position = UDim2.new(x, 0, y, 0), BorderSizePixel = 0}, par)
        return f
    end
    pvN.bg = make("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0}, prev) corner(pvN.bg, 6)
    pvN.side = pvf(pvN.bg, 0, 0, 0.2, 1) pvN.head = pvf(pvN.bg, 0.2, 0, 0.8, 0.2)
    pvN.act = pvf(pvN.bg, 0.02, 0.28, 0.16, 0.14)
    pvN.c1 = pvf(pvN.bg, 0.24, 0.3, 0.34, 0.6) pvN.c2 = pvf(pvN.bg, 0.62, 0.3, 0.34, 0.6)
    pvN.s1 = make("UIStroke", {Thickness = 1}, pvN.c1) pvN.s2 = make("UIStroke", {Thickness = 1}, pvN.c2)
    pvN.t1 = pvf(pvN.c1, 0.62, 0.12, 0.3, 0.16) pvN.t2 = pvf(pvN.c2, 0.62, 0.12, 0.3, 0.16)
    pvN.l1 = pvf(pvN.c1, 0.08, 0.5, 0.6, 0.08) pvN.l2 = pvf(pvN.c2, 0.08, 0.5, 0.45, 0.08) pvN.l3 = pvf(pvN.c1, 0.08, 0.7, 0.4, 0.08)
    pvN.nm = make("TextLabel", {Size = UDim2.new(0.78, 0, 0.2, 0), Position = UDim2.fromScale(0.22, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left}, pvN.bg)
    for _, k in ipairs({"t1", "t2", "act"}) do corner(pvN[k], 4) end
    local function showPrev(t)
        local p = t.pal
        pvN.bg.BackgroundColor3 = p.BG pvN.side.BackgroundColor3 = p.Panel pvN.head.BackgroundColor3 = p.Panel pvN.act.BackgroundColor3 = p.Accent
        pvN.c1.BackgroundColor3 = p.Item pvN.c2.BackgroundColor3 = p.Item pvN.s1.Color = p.Border pvN.s2.Color = p.Border
        pvN.t1.BackgroundColor3 = p.Accent pvN.t2.BackgroundColor3 = p.Item2
        pvN.l1.BackgroundColor3 = p.Text pvN.l2.BackgroundColor3 = p.Dim pvN.l3.BackgroundColor3 = p.Dim
        pvN.nm.Text = "  " .. t.name .. (t.name == M.Theme and "  (aktif)" or "  (pratinjau)") pvN.nm.TextColor3 = p.Text
    end
    local grid = pSet:Raw(math.ceil(#X.FULL / 3) * 32 + 4)
    grid:SetAttribute("NoTheme", true)
    local gb = {}
    local function markSel()
        for _, g in ipairs(gb) do g.st.Color = (g.t == sel) and g.t.pal.Accent or g.t.pal.Border g.st.Thickness = (g.t == sel) and 2 or 1 end
    end
    for i, t in ipairs(X.FULL) do
        local col, rw = (i - 1) % 3, math.floor((i - 1) / 3)
        local b = make("TextButton", {Size = UDim2.new(1 / 3, -4, 0, 28), Position = UDim2.new(col / 3, 0, 0, 2 + rw * 32), BackgroundColor3 = t.pal.Panel, Text = t.name,
            Font = Enum.Font.GothamMedium, TextSize = 9, TextColor3 = t.pal.Text, AutoButtonColor = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, grid)
        corner(b, 5)
        local st = make("UIStroke", {Color = t.pal.Border, Thickness = 1}, b)
        local dot = make("Frame", {Size = UDim2.fromOffset(5, 14), Position = UDim2.fromOffset(4, 7), BackgroundColor3 = t.pal.Accent, BorderSizePixel = 0}, b)
        corner(dot, 2)
        gb[#gb + 1] = {t = t, st = st}
        b.MouseButton1Click:Connect(function() sel = t showPrev(t) markSel() end)
    end
    showPrev(sel) markSel()
    pSet:Button("TERAPKAN TEMA", function()
        if X.applyTheme(sel.name) then
            notify("Tema: " .. sel.name)
            showPrev(sel)
            if X.saveCfg then X.saveCfg(true) end
        end
    end, "primary")
    pSet:Note("Pilih tema untuk melihat pratinjau, lalu tekan TERAPKAN TEMA. Satu tema mengatur SELURUH warna: background, panel, border, highlight, tombol, indikator, kartu ESP, dan aksen. Tidak ada pengaturan warna aksen terpisah.", 52)
    pSet:Section("Config")
    pSet:Button("SAVE CONFIG", function() saveCfg() end, "primary")
    pSet:Button("LOAD CONFIG", function() loadCfg() end)
    pSet:Note("Auto-save tiap 4 detik kalau ada perubahan, auto-load saat script dijalankan (termasuk posisi window, island, radar).", 44)
    pSet:Section("Lainnya")
    pSet:Button("UNLOAD DRAXX", function() unload() end)

    ---------------------------------------------------------------- loop status (ringan, 2x per detik)
    task.spawn(function()
        while running do
            pcall(function()
                local np, nc, npd, ncd = 0, 0, 0, 0
                for _, e in pairs(Ents) do
                    if e.kind == "NPC" then np = np + 1 if e.shown then npd = npd + 1 end
                    else nc = nc + 1 if e.shown then ncd = ncd + 1 end end
                end
                local r = myRoot()
                local gi = X.GI
                iFps.Text = tostring(math.floor((X.fps or 0) + 0.5)) iPing.Text = X.getPing() iPl.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
                iPos.Text = r and string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z) or "-"
                iNpc.Text = np .. " / " .. npd iCar.Text = nc .. " / " .. ncd
                local tc = {}
                for _, pl in ipairs(Players:GetPlayers()) do local k = X.teamOf(pl).key tc[k] = (tc[k] or 0) + 1 end
                for k, lb in pairs(tI) do lb.Text = tostring(tc[k] or 0) end
                local nu, nud = X.nearUnit()
                iNear.Text = nu and (nu.DisplayName .. " [" .. X.teamOf(nu).full .. "] " .. math.floor(nud) .. "m") or "-"
                local nb = 0
                for _, pl in ipairs(Players:GetPlayers()) do if pl:GetAttribute("NeedBackup") then nb = nb + 1 end end
                iBk.Text = tostring(nb)
                iInc.Text = tostring(#X.Inc.list) iThr.Text = tostring(X.threatN or 0)
                gTitle.Text = gi.Name gMap.Text = detectMap() gUp.Text = fmtTime(Workspace.DistributedGameTime)
                sTitle.Text = gi.Name sSub.Text = "by " .. gi.Creator
                sPl.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers sPing.Text = X.getPing()
                pSes.Text = fmtTime(os.clock() - X.t0) pProf.Text = X.profileName or "-"
                pTeam.Text = LP.Team and LP.Team.Name or "-"
                X.maxThreat = math.max(X.maxThreat, X.threatN or 0)
                pHit.Text = tostring(X.maxThreat)
            end)
            task.wait(0.5)
        end
    end)
    setAccent(C.Accent)
end
unload = function()
    running = false
    if X.actionsOff then pcall(X.actionsOff) end
    if X.teleSend then pcall(X.teleSend, "leave") end
    for _, c in ipairs(Conn) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(modConns) do pcall(function() c:Disconnect() end) end
    modToken = modToken + 1
    X.stopFly()
    for p in pairs(PEnts) do removePlayer(p) end
    for m in pairs(Ents) do removeEnt(m) end
    pcall(X.E.destroyAll) -- lepas SEMUA Drawing / Highlight milik engine ESP
    for _, l in ipairs(cross) do l:Remove() end
    for _, o in ipairs(X.radarDots) do o:Remove() end
    X.radarBG:Remove() X.radarOut:Remove() X.radarH:Remove() X.radarV:Remove() X.radarSelf:Remove() X.radarRing:Remove() X.radarSweep:Remove()
    wm:Remove()
    if X.hud then X.killDraw(X.hud) end
    for _, t in ipairs(evText) do t:Remove() end
    evLine:Remove()
    X.restoreLighting()
    Workspace.Gravity = X.origGravity
    LP.CameraMaxZoomDistance = X.origZoom
    local own = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if own then Camera.CameraSubject = own end
    gui:Destroy()
end
if getgenv then getgenv().DRAXX_UNLOAD = unload end

--// INIT
X.t0 = os.clock()
for _, p in ipairs(Players:GetPlayers()) do addPlayer(p) end
conn(Players.PlayerAdded, addPlayer)
conn(Players.PlayerRemoving, removePlayer)
local warned = false
conn(RunService.RenderStepped, function(dt)
    if M.Speed and M.SpeedMode == "WalkSpeed" then pcall(X.speedTick, dt, false) end
    local ok, err = pcall(frame, dt)
    if not ok and not warned then warned = true warn("[DRAXX] " .. tostring(err)) end
end)
conn(Workspace.DescendantAdded, function(v) pcall(consider, v) end)
--// [v9.5] panel lag kecil (kiri bawah, ketuk = copy). Catat frame >80 ms + waktu yang dipakai penempatan kartu.
pcall(function() -- panel lag dibungkus pcall: kalau ada masalah di sini, script utama tetap jalan
X.spikeLog = {}
X.spikeBtn = make("TextButton", {Size = UDim2.fromOffset(330, 96), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Code, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 60}, gui)
X.spikeBtn.Activated:Connect(function() copy(table.concat(X.spikeLog, "\n")) end)
conn(RunService.Heartbeat, function(dt)
    if dt > 0.3 then -- jaring pengaman: frame sangat lambat -> engine ESP otomatis diringankan sementara (tanpa mematikan fitur permanen)
        X.bigSpike = (X.bigSpike or 0) + 1
        pcall(X.E.panic)
        if X.bigSpike <= 3 then notify("Lag besar: ESP diringankan sementara") end
    end
    if dt < 0.08 then return end
    local t = os.clock()
    if t - (X.spikeT or -99) < 2 then return end
    X.spikeT = t
    X.spikeN = (X.spikeN or 0) + 1
    local ec = 0 for _ in pairs(Ents) do ec = ec + 1 end
    local line = string.format("#%d %dms esp=%.1fms ent=%d drawn=%s q=%d t=%ds", X.spikeN, math.floor(dt * 1000),
        X.E.st.stepMs, ec, tostring(X.E.st.drawn), X.E.quality, math.floor(t))
    local log = X.spikeLog
    log[#log + 1] = line
    if #log > 40 then table.remove(log, 1) end
    X.spikeBtn.Text = "LAG v9.5 B=" .. tostring(X.B.place) .. "/" .. tostring(X.B.scan) .. "/" .. tostring(X.B.cfg) .. " (ketuk=copy)\n" .. table.concat(log, "\n", math.max(1, #log - 5), #log)
    X.spikeBtn.Visible = true
    pcall(function() if appendfile then appendfile("DRAXX_lag.txt", line .. "\n") end end)
end)
end)
--// scan NPC + mobil OTOMATIS (interval di Settings, ringan: lompat kalau ESP-nya mati / auto scan dimatikan)
task.spawn(function()
    while running do
        if M.AutoScan and G.Enabled and (S.NPC.Enabled or S.Car.Enabled) then scan() end
        task.wait(math.max(8, tonumber(M.ScanEvery) or 15)) -- objek baru sudah ditangkap DescendantAdded, scan penuh cuma buat jaga-jaga
    end
end)
--// scan kejadian OTOMATIS (tanpa buka MDT) + dengar event dispatch
task.spawn(function()
    pcall(X.hookDispatch)
    while running do
        if M.AutoScan ~= false then pcall(X.scanIncidents) end
        task.wait(6)
    end
end)
task.spawn(function()
    while running do
        if HLP.Bolo and currentProfile == PROFILES.patrol then pcall(updateBolo) end
        task.wait(4)
    end
end)
task.spawn(function() pcall(X.hookKtp) end)
--// ===== DRAXX TELEMETRY -> PANEL =====
X.TELE = {
    url = "https://bot-gist-manager.amirnendra001.workers.dev", -- alamat Worker (sama dengan yang tampil di tab Roblox panel)
    key = "",                                      -- isi sama persis dengan secret TELE_KEY di Cloudflare (kosongkan kalau tidak dipakai)
    debug = false,                                 -- tampilkan notif hasil kirim (ubah ke false kalau sudah beres)
    every = 20,                                    -- detik antar heartbeat
    session = X.HttpService:GenerateGUID(false),
}
M.Telemetry = true -- harus ada SEBELUM loadCfg supaya pilihan on/off ikut tersimpan

function X.teleSend(event)
    if not M.Telemetry then return end
    local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    if not req then return end

    local ping = tonumber(tostring(X.getPing and X.getPing() or ""):match("%d+")) or 0
    local feats = {}
    for _, k in ipairs({"Fly", "Speed", "Noclip", "InfJump", "ClickTP", "Radar"}) do
        if M[k] then feats[#feats + 1] = k end
    end
    if G.Enabled then feats[#feats + 1] = "ESP" end
    if X.AIM and X.AIM.On then feats[#feats + 1] = "AIM" end

    local c = X.cnt or {}
    local body = {
        event = event or "heartbeat",
        uid = LP.UserId,
        username = LP.Name,
        display = LP.DisplayName,
        game = (X.GI and X.GI.Name) or game.Name,
        place_id = game.PlaceId,
        job_id = game.JobId,
        profile = X.profileName or "-",
        version = "9.5",
        team = LP.Team and LP.Team.Name or "",
        fps = math.floor(X.fps or 0),
        ping = ping,
        players = #Players:GetPlayers(),
        armed = c.armed or 0,
        shooting = c.shooting or 0,
        calls = X.Inc and #X.Inc.list or 0,
        features = table.concat(feats, ","),
        session = X.TELE.session,
    }
    task.spawn(function()
        local ok, res = pcall(req, {
            Url = X.TELE.url .. "/api/roblox-report",
            Method = "POST",
            Headers = {["Content-Type"] = "application/json", ["X-Draxx-Key"] = X.TELE.key},
            Body = X.HttpService:JSONEncode(body),
        })
        if X.TELE.debug and event ~= "heartbeat" then
            if not ok then
                pcall(notify, "Panel: GAGAL kirim (" .. tostring(res):sub(1, 60) .. ")")
            else
                local code = type(res) == "table" and (res.StatusCode or res.Status) or "?"
                pcall(notify, "Panel: HTTP " .. tostring(code))
            end
        end
        -- balasan panel: perintah admin + status blokir
        if ok and type(res) == "table" and res.Body and event ~= "leave" then
            local okj, data = pcall(function() return X.HttpService:JSONDecode(res.Body) end)
            if okj and type(data) == "table" then pcall(X.teleHandle, data) end
        end
    end)
end

-- jalankan perintah dari panel (pesan, matikan fitur, rejoin, unload, blokir)
function X.teleHandle(data)
    if data.blocked then
        pcall(notify, "Akses diblokir oleh admin")
        task.wait(1)
        if unload then unload() end
        return
    end
    for _, c in ipairs(data.cmds or {}) do
        local t, a = c.type, tostring(c.arg or "")
        if t == "notice" then
            pcall(notify, "[Admin] " .. a)
            pcall(X.adminMsg, a)
        elseif t == "feature_off" then
            if a == "ESP" then G.Enabled = false
            elseif a == "AIM" then if X.AIM then X.AIM.On = false end
            elseif M[a] ~= nil then M[a] = false end
            pcall(notify, "Admin mematikan fitur " .. a)
        elseif t == "rejoin" then
            pcall(notify, "Admin meminta rejoin")
            task.wait(1.5)
            pcall(function() X.TeleportService:Teleport(game.PlaceId, LP) end)
        elseif t == "unload" then
            pcall(notify, "Script dihentikan oleh admin")
            task.wait(1)
            if unload then unload() end
            return
        end
    end
end

task.spawn(function()
    task.wait(6) -- tunggu profil + GameInfo selesai dimuat
    X.teleSend("join")
    while running do
        task.wait(math.max(15, X.TELE.every))
        X.teleSend("heartbeat")
    end
end)
task.spawn(function()
    X.loadUI(0.55, "Membaca setelan tersimpan")
    task.wait(0.05)
    local okL, loaded = pcall(loadCfg, true)
    loaded = okL and loaded
    local ok2, e2 = pcall(X.reapplyUI)
    X.loadUI(0.75, "Mendeteksi game")
    task.wait(0.05)
    local p = detectProfile()
    X.loadUI(0.88, "Membangun menu " .. p.name)
    task.wait(0.05)
    local okP, eP = pcall(loadProfile, p)
    if not okP then notify("Profil error: " .. tostring(eP):sub(1, 70)) end
    if M.Theme and M.Theme ~= "DRAXX" then pcall(X.applyTheme, M.Theme) end
    if X.pendingUI and X.setUI then pcall(X.setUI, X.pendingUI) end
    pcall(function() X.perfSet(M.PerfHud) end)
    if loaded then -- pass kedua: profil bisa menimpa nilai default saat dibangun, terapkan lagi setelan tersimpan lalu sinkronkan semua toggle/slider
        pcall(loadCfg, true)
        for _, t in pairs(Win.tabs) do if t.sync then pcall(t.sync) end end
    end
    pcall(X.reapplyUI)
    X.loadedOK = true
    X.loadUI(1, "Siap")
    task.wait(0.25)
    X.loadDone()
    notify("DRAXX v9.5 | " .. p.name .. (loaded and " | setelan dimuat" or (" | " .. tostring(X.cfgStatus or "setelan tidak terbaca"))))
end)
task.spawn(function()
    -- auto-save terpisah dari build profil (error profil tidak mematikan simpan): tiap 4 dtk, hanya nulis kalau ada yang berubah
    while running do
        task.wait(3)
        if X.loadedOK then
            local okD, d = pcall(X.cfgData)
            local okE, json = okD and pcall(function() return X.HttpService:JSONEncode(d) end)
            if okE and json ~= X.lastSaved then pcall(saveCfg, true) end
            if (X.saveFail or 0) == 3 then X.saveFail = 4 notify("Setelan gagal disimpan (writefile bermasalah)") end
        end
    end
end)
