--// DRAXX RHYTHM v11.0 - Rhythm System (GameId 10583899353) | Autoplay presisi + Hack + Home info server
--// Basis: DRAXX LAPD v10.27. Profil rhythm dibersihkan: hanya HOME, AUTOPLAY, HACK (tanpa ESP/map/radar).
--// Profil lain tetap ada untuk kompatibilitas: Patrol Sim / Miami Beach, Lifeguard, Universal.
if getgenv and getgenv().DRAXX_UNLOAD then pcall(getgenv().DRAXX_UNLOAD) end

local X = {STRICT = false, boloNorm = "", t0 = os.clock()} -- semua helper data-map ditaruh di sini (hemat jatah 200 local top-level)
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
X.loadDone = function() pcall(function() if X.guiRoot then X.guiRoot.Enabled = true end end) end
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
    task.delay(12, function() pcall(function() if X.guiRoot then X.guiRoot.Enabled = true end g:Destroy() end) end) -- jaga-jaga kalau build error, UI tetap muncul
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
        HeadDot = false, Chams = false, HideDead = true, ShowArmed = true, ArmedAlert = true, XhOnly = true, XhR = 140, XhMax = 5, Color = col,
        ArmedColor = Color3.fromRGB(255, 40, 40),
        Corner = true, Card = true, Look = false, Arrow = true, Pulse = true, ArmedChams = true, VisCheck = false,
        Speed = true, Outline = true, Style = "Modern", CardStyle = "Modern"}
end
local S = {
    Player = charCfg(Color3.fromRGB(255, 70, 70)),
    NPC = charCfg(Color3.fromRGB(255, 170, 40)),
    Car = {Enabled = true, Box3D = false, Box2D = false, Fill = false, Name = true, Distance = true,
        Tracer = false, Chams = false, Color = Color3.fromRGB(70, 170, 255),
        ShowPolice = true, PoliceColor = Color3.fromRGB(80, 255, 140),
        FHPOver = true, FHPShowLimit = true, FHPLimit = 35,
        Corner = true, Card = true, Arrow = true, Pulse = true, ThreatChams = true, Speed = true, Flags = true, Grappler = true, Outline = true,
        Style = "Modern", CardStyle = "Modern"},
}
--// SWAT / FHP overlay: semua nilai asli dari game (atribut SpeedLimit, ProximityPrompt PatrolPrompt/OutsideOnly, Unit SWAT).
X.SWAT = {Breach = true, Search = false, SquadHud = true, Range = 120, Max = 8}
X.BreachSet = {}
S.Player.Tool = true
S.Player.Skeleton = true
S.Player.Look = true
S.Player.VisCheck = true
S.NPC.Health = false
S.NPC.Tool = true
S.NPC.Box3D = false
S.NPC.HideCaptured = false
S.NPC.DimCaptured = true
S.Car.HideParked = false
local G = {CardAlpha = 0.92, CardColor = Color3.fromRGB(10, 17, 30), Enabled = true, TeamCheck = false, TeamColor = false, Rainbow = false, MaxDistance = 2000,
    TextSize = 13, Thickness = 1, TracerOrigin = "Bottom", ThreatHUD = true, ArrowRange = 300, Tf_SWAT_POLICE = true, Tf_SWAT_SHERIFF = true, Tf_K9_POLICE = true, Tf_K9_SHERIFF = true, Tf_K9_HWY = true, Tf_HWY = true, Tf_SHERIFF = true, Tf_POLICE = true, Tf_OTHER = true, TeamBadge = true, NpcKeywords = "townsperson,npc,civilian,pedestrian,citizen"}
local M = {Theme = "DRAXX", PerfHud = false, Banner = true, ProfilePick = "Auto", APFloat = true, TextOutline = false, Island = true, IslandAuto = false, IslandPop = true, Telemetry = true, CallAlert = true, HelpAlert = true, FloatBtn = true, AutoScan = true, ScanEvery = 15, Crosshair = false, Watermark = true, FOV = false, FOVValue = 90, Fullbright = false, NoFog = false,
    TimeOn = false, TimeValue = 12, Radar = true, RadarSize = 130, RadarRange = 250,
    RadarPosX = 9, RadarPosY = 26, RadarAlpha = 0.5, RadarDot = 5, RadarRotate = true, RadarDrag = false, RadarBolo = true, RadarK9 = true, RadarPartner = true,
    Speed = false, SpeedValue = 32, SpeedMode = "CFrame", Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    JumpOn = false, JumpValue = 80, GravityOn = false, GravityValue = 60, AntiAFK = true,
    UnlimitedZoom = false, JoinNotify = true, ClickTP = false, UIScale = 1,
    --// ESP Card density / display (dipakai semua jenis ESP)
    EspMode = "Balanced", EspDetail = true, EspSmart = true, EspCompact = false, EspOverlap = true,
    EspDensity = 65, EspMaxCards = 0, GlobalCardStyle = "Modern"}

--// ESP CARD COLLECTION -------------------------------------------------------
--// Desain kartu lama tetap ada (Biasa, Modern, Holo, Neon). Ditambah 10 desain
--// baru. Gaya ESP = preset kotak + desain kartu. Desain kartu juga bisa dipilih
--// sendiri lewat "Desain Kartu" di tab ESP atau Settings > ESP Appearance.
X.CARD_STYLES = {
    "Biasa", "Modern", "Holo", "Neon",
    "Minimal", "Glass", "Tactical", "Cyber", "Compact",
    "Medical", "Nameplate", "Premium", "Corner", "Outline",
    "Command", "Military", "Terminal", "Dashboard", "HUD", "Forensic", "Intelligence",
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
    Command = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Command"},
    Military = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Military"},
    Terminal = {Neon = false, Plain = false, Holo = false, Corner = false, Box2D = true, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Terminal"},
    Dashboard = {Neon = false, Plain = false, Holo = false, Corner = false, Box2D = true, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Dashboard"},
    HUD = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = false, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "HUD"},
    Forensic = {Neon = false, Plain = false, Holo = false, Corner = false, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Forensic"},
    Intelligence = {Neon = false, Plain = false, Holo = false, Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = false, Arrow = true, Look = false, Fill = false, BoxCombo = false, CardStyle = "Intelligence"},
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
--// ANTI-FREEZE: traversal iteratif dengan anggaran waktu per frame (pengganti GetDescendants() utuh
--// yang membuat tabel ratusan ribu objek dalam satu frame). Berhenti sendiri saat DRAXX di-unload.
function X.walk(root, fn, budget)
    budget = budget or 0.0025
    local stack, sp, n, t0 = {root}, 1, 0, os.clock()
    while sp > 0 and running do
        local o = stack[sp] stack[sp] = nil sp = sp - 1
        if o ~= root then pcall(fn, o) end
        local ok, kids = pcall(o.GetChildren, o)
        if ok then for i = #kids, 1, -1 do sp = sp + 1 stack[sp] = kids[i] end end
        n = n + 1
        if n % 24 == 0 and os.clock() - t0 > budget then task.wait() t0 = os.clock() end
    end
end
--// Dynamic Roblox Game Thumbnail System: mengambil semua preview media game + transisi fade + fallback aman
function X.bigThumb(cb)
    if X.bigImgs and #X.bigImgs > 0 then cb(X.bigImg, X.bigImgs) return end
    if X.bigImg ~= nil then cb(X.bigImg, X.bigImgs or {}) return end
    X.bigCbs = X.bigCbs or {}
    X.bigCbs[#X.bigCbs + 1] = cb
    if X.bigBusy then return end
    X.bigBusy = true
    task.spawn(function()
        local imgs = {}
        local seen = {}
        local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
        if req then
            local ok, res = pcall(req, {Url = "https://games.roblox.com/v2/games/" .. tostring(game.GameId) .. "/media?fetchAllExperienceRelatedMedia=false", Method = "GET"})
            local body = ok and res and res.Body
            if type(body) == "string" then
                local ok2, data = pcall(function() return X.HttpService:JSONDecode(body) end)
                if ok2 and type(data) == "table" and type(data.data) == "table" then
                    for _, it in ipairs(data.data) do
                        if (it.assetTypeId == 1 or it.assetType == "Image") and it.imageId then
                            local u = "rbxthumb://type=Asset&id=" .. tostring(it.imageId) .. "&w=768&h=432"
                            if not seen[u] then
                                seen[u] = true
                                imgs[#imgs + 1] = u
                            end
                        end
                    end
                end
            end
        end
        local iconFallback = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=512&h=512"
        if #imgs == 0 then imgs[1] = iconFallback end
        X.bigImgs = imgs
        X.bigImg = imgs[1] or false
        local list = X.bigCbs X.bigCbs = {}
        for _, f in ipairs(list) do pcall(f, X.bigImg, X.bigImgs) end
    end)
end

function X.mountThumbSlideshow(parent, baseTrans, zIdx)
    local gimg = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=512&h=512"
    local bgA = X.make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Panel, BackgroundTransparency = 1, BorderSizePixel = 0, Image = gimg, ImageTransparency = baseTrans, ScaleType = Enum.ScaleType.Crop, ZIndex = zIdx or 1}, parent)
    local bgB = X.make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Panel, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = zIdx or 1}, parent)
    local active = 1
    local list = {gimg}
    local idx = 1
    X.bigThumb(function(u, arr)
        if not parent.Parent then return end
        if type(arr) == "table" and #arr > 0 then
            list = arr
            idx = 1
            bgA.Image = list[1]
            bgA.ImageTransparency = baseTrans
            bgB.ImageTransparency = 1
        elseif u then
            list = {u}
            bgA.Image = u
            bgA.ImageTransparency = baseTrans
        end
    end)
    task.spawn(function()
        local twInfo = TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        while parent.Parent and running do
            task.wait(6)
            if not parent.Parent or not running then break end
            if #list > 1 and X.isShown(parent) then
                idx = (idx % #list) + 1
                local nextUrl = list[idx]
                local showImg = active == 1 and bgB or bgA
                local hideImg = active == 1 and bgA or bgB
                showImg.Image = nextUrl
                showImg.ImageTransparency = 1
                pcall(function()
                    TweenService:Create(showImg, twInfo, {ImageTransparency = baseTrans}):Play()
                    TweenService:Create(hideImg, twInfo, {ImageTransparency = 1}):Play()
                end)
                active = active == 1 and 2 or 1
            end
        end
    end)
    return bgA, bgB
end
--// LOG ERROR INTERNAL: pesan lengkap + traceback disimpan di sini (tidak dipotong), dilihat lewat Setelan > SALIN LOG ERROR.
--// Pesan yang sama digabung (hitungan), jadi tidak membanjiri memori walau error terjadi tiap frame.
X.ErrLog = {}
function X.logErr(tag, err)
    local msg = tostring(err):sub(1, 2500)
    local key = tag .. "|" .. msg:sub(1, 200)
    local e = X.ErrIdx and X.ErrIdx[key]
    if e then e.n = e.n + 1 e.last = os.date("%H:%M:%S") return false end
    X.ErrIdx = X.ErrIdx or {}
    e = {tag = tag, msg = msg, n = 1, first = os.date("%H:%M:%S"), last = os.date("%H:%M:%S"), t = os.clock()}
    X.ErrIdx[key] = e
    X.ErrLog[#X.ErrLog + 1] = e
    if #X.ErrLog > 40 then local old = table.remove(X.ErrLog, 1) X.ErrIdx[old.tag .. "|" .. old.msg:sub(1, 200)] = nil end
    pcall(warn, "[DRAXX:" .. tag .. "] " .. msg)
    X.errDirty = true
    if os.clock() - (X.errFlushT or -99) > 2 then X.flushErr() end -- error baru langsung ke file (game bisa macet kapan saja)
    return true
end
X.ERR_FILE = "DRAXX_errlog.txt"
function X.flushErr()
    X.errFlushT = os.clock() X.errDirty = false
    if writefile then pcall(writefile, X.ERR_FILE, X.errText()) end
end
function X.errText()
    local out = {"== DRAXX log error (" .. #X.ErrLog .. " jenis) =="}
    for i, e in ipairs(X.ErrLog) do
        out[#out + 1] = string.format("#%d [%s] x%d  pertama %s  terakhir %s\n%s", i, e.tag, e.n, e.first, e.last, e.msg)
    end
    if #X.ErrLog == 0 then out[#out + 1] = "(kosong)" end
    return table.concat(out, "\n\n")
end
X.tbSeen = {}
X.tbH = function(e)
    local m = tostring(e)
    local k = m:sub(1, 150)
    if X.tbSeen[k] then return m end -- error yang sama: tanpa traceback lagi (traceback mahal)
    X.tbSeen[k] = true
    return debug.traceback(m, 2):sub(1, 1800)
end
--// pekerja latar belakang menunggu menu selesai dibangun (loadedOK) + jeda bertahap supaya tidak start serentak
function X.waitReady(extra)
    local t = os.clock()
    while running and not X.loadedOK and os.clock() - t < 25 do task.wait(0.25) end
    if running and extra and extra > 0 then task.wait(extra) end
    return running
end
local modConns, modToken = {}, 0
local function mconn(sig, fn) local c = sig:Connect(fn) table.insert(modConns, c) return c end

--// UTIL
local function make(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end
X.make = make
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
local function headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=420&h=420" end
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
--// PENGAMAN: UI utama WAJIB tampil walau loading screen / init gagal; tombol darurat terpisah (PlayerGui) selalu bisa membuka menu
task.delay(8, function() pcall(function() if gui and gui.Parent then gui.Enabled = true end end) end)
task.spawn(function()
    local sg = Instance.new("ScreenGui")
    sg.Name = "DRAXXSafe" sg.ResetOnSpawn = false sg.IgnoreGuiInset = true sg.DisplayOrder = 1001 sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() sg.Parent = LP:WaitForChild("PlayerGui", 5) end)
    if not sg.Parent then pcall(function() sg.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) end
    X.safeGui = sg
    local b = Instance.new("TextButton")
    b.Name = "SafeBtn" b.Size = UDim2.fromOffset(58, 28) b.Position = UDim2.new(0, 6, 0, 52) b.BackgroundColor3 = Color3.fromRGB(8, 10, 14)
    b.BorderSizePixel = 0 b.Text = "DRAXX" b.Font = Enum.Font.GothamBold b.TextSize = 11 b.TextColor3 = Color3.fromRGB(226, 233, 243) b.AutoButtonColor = false b.ZIndex = 5
    b.Parent = sg
    local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(40, 205, 230) st.Thickness = 1.5 st.Parent = b
    local clicks = 0
    b.MouseButton1Click:Connect(function()
        clicks = clicks + 1
        pcall(function() gui.Enabled = true end)
        -- klik ke-2 dst: pindahkan UI utama ke PlayerGui (kalau container executor tidak ter-render di perangkat ini)
        if clicks >= 2 then pcall(function() gui.Parent = LP:WaitForChild("PlayerGui", 3) end) end
        local ld = (gethui and gethui() or game:GetService("CoreGui")):FindFirstChild("DRAXXLoad")
        if ld then pcall(function() ld:Destroy() end) end
        if X.toggleMenu then pcall(X.toggleMenu) end
    end)
    while sg.Parent do
        task.wait(2)
        local fbOn = X.floatShown and X.floatShown()
        local islOn = X.islandShown and X.islandShown()
        local ok = gui.Parent and gui.Enabled and (fbOn or islOn)
        b.Visible = not ok -- sembunyi otomatis kalau floating utama sudah tampil
    end
end)
local ChamFolder = make("Folder", {Name = "Chams"}, gui)

--// NOTIFICATIONS (stack, fade)
local toastHost = make("Frame", {Size = UDim2.fromOffset(250, 300), AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 10), BackgroundTransparency = 1, ZIndex = 50}, gui)
make("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder}, toastHost)
local toastN = 0
X.loadUI(0.22, "Membangun UI utama") task.wait()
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
    if setclipboard then setclipboard(t) notify("Berhasil disalin") else notify("Clipboard tidak didukung") end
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
    elseif name == "AUTOPLAY" then sh(8, 5, 2, 14, 0.3) sh(11, 6, 3, 12, 0.1) sh(14, 8, 3, 8, 0.1) sh(17, 10, 3, 4, 0.1)
    elseif name == "Patrol" then sh(9, 3, 14, 14, 1, 2) sh(14.5, 8.5, 3, 3, 1)
    elseif name == "Lifeguard" then sh(9, 3, 14, 14, 1, 3)
    elseif name == "ESP" then sh(9, 5, 14, 11, 0.3, 2) sh(14.5, 8.5, 3, 4, 1)
    elseif name == "Hack" or name == "HACK" then sh(9, 4, 14, 2, 0.5) sh(9, 9, 9, 2, 0.5) sh(9, 14, 12, 2, 0.5)
    elseif name == "Akun" then sh(12.5, 3, 7, 7, 1) sh(9, 12, 14, 5, 0.5)
    elseif name == "MAP INTELLIGENCE" then sh(9, 4, 14, 13, 0.2, 1.5) sh(14, 7, 4, 4, 1) sh(11, 13, 10, 2, 0.5)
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

local okWin, errWin = xpcall(function()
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
    local sver = make("TextLabel", {Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -26), BackgroundTransparency = 1, Text = "v11.0", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim}, sidebar)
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
    titleBtn("x", -34, function()
        setOpen(false)
        if M.Island == false and M.FloatBtn == false then -- semua floating OFF: kasih jalan buka lagi
            M.FloatBtn = true
            pcall(function() if X.floatSet then X.floatSet(true) end end)
            notify("Menu ditutup. Tombol pintas diaktifkan agar menu dapat dibuka kembali (bisa dimatikan di Setelan)")
        end
    end)
    titleBtn("□", -64, function()
        X.maxed = not X.maxed
        local vp = Camera.ViewportSize
        if X.maxed then W, H = math.clamp(vp.X * 0.97, 420, 900), math.clamp(vp.Y * 0.94, 280, 640) else W, H = calcSize() end
        userSized = true layout(true)
    end)
    titleBtn("?", -94, function() notify("Smart Floating: ketuk untuk membuka panel pintas, seret untuk memindahkan posisi. Dashboard dibuka/ditutup melalui tombol Open Dashboard") end)

    ---------------------------------------------------------------- banner game (persisten di semua tab - LAPD Header)
    do
        local bn = make("Frame", {Size = UDim2.new(1, -SW, 0, 56), Position = UDim2.fromOffset(SW, HH), BackgroundColor3 = C.Panel, BorderSizePixel = 0, ClipsDescendants = true}, main)
        local gimg = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=512&h=512"
        local bbg = X.mountThumbSlideshow(bn, 0.42, 1)
        make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BackgroundTransparency = 0.28, BorderSizePixel = 0, ZIndex = 2}, bn)
        task.delay(12, function() if bbg.Parent and not bbg.IsLoaded then bbg.Image = "" end end)
        make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Border, BorderSizePixel = 0, ZIndex = 3}, bn)
        local bic = make("ImageLabel", {Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(8, 7), BackgroundColor3 = C.Item2, BorderSizePixel = 0, Image = gimg, ScaleType = Enum.ScaleType.Crop, ZIndex = 3}, bn)
        corner(bic, 6)
        local bst = make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 0.4}, bic)
        reg(function(c) bst.Color = c end)
        local bt = make("TextLabel", {Size = UDim2.new(1, -196, 0, 20), Position = UDim2.fromOffset(58, 8), BackgroundTransparency = 1, Text = "LAPD COMMAND // DRAXX", Font = Enum.Font.GothamBold,
            TextSize = 14, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, bn)
        local bs = make("TextLabel", {Size = UDim2.new(1, -196, 0, 14), Position = UDim2.fromOffset(58, 30), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code,
            TextSize = 10, TextColor3 = C.Accent, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, bn)
        reg(function(c) bs.TextColor3 = c end)
        local sb = make("TextButton", {Size = UDim2.fromOffset(118, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = C.Accent,
            Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 4}, bn)
        corner(sb, 6)
        local sbt = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.BG, ZIndex = 5}, sb)
        reg(function(c) sb.BackgroundColor3 = M.Island and c or C.Item2 end)
        local function paintB()
            sb.BackgroundColor3 = M.Island and C.Accent or C.Item2
            sbt.Text = M.Island and "HUD FLOATING: ON" or "HUD FLOATING: OFF"
            sbt.TextColor3 = M.Island and C.BG or C.Dim
        end
        paintB()
        sb.MouseButton1Click:Connect(function() M.Island = not M.Island if X.islandSet then X.islandSet(M.Island) end paintB() end)
        X.banner, X.bannerPaint = bn, paintB
        task.spawn(function()
            while running do
                if bn.Visible and main.Visible then pcall(function()
                    local g = X.GI
                    bt.Text = tostring(g and g.Name or "LAPD PATROL COMMAND")
                    bs.Text = "UNIT " .. tostring(LP:GetAttribute("Callsign") or LP:GetAttribute("Unit") or "MDT") .. "  |  " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. " OFFICERS  |  PING " .. (X.getPing and X.getPing() or "-")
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

    ---------------------------------------------------------------- SMART FLOATING: FUTURISTIC AI ASSISTANT CONTROL CENTER
    local IW, IH, EW, EH = 220, 32, 352, 244
    local CW, CH = 292, 44
    local posC, posE = UDim2.fromOffset(CW / 2 + 12, 150), nil
    local ipage = 1
    local isl = make("Frame", {Name = "Island", Size = UDim2.fromOffset(CW, CH), AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromOffset(CW / 2 + 12, 150), BackgroundColor3 = Color3.fromRGB(10, 14, 24), BackgroundTransparency = 0.08, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 40}, gui)
    table.insert(X.ovl, isl)
    local icorner = make("UICorner", {CornerRadius = UDim.new(0, 14)}, isl)
    local ist = make("UIStroke", {Color = C.Accent, Thickness = 1.2, Transparency = 0.28}, isl)
    reg(function(c) ist.Color = C.Border:Lerp(c, 0.55) end)
    make("UIGradient", {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(18, 25, 42), Color3.fromRGB(8, 11, 18))}, isl)
    local ihit = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 1}, isl)

    -- Header saat expanded
    local cL = make("Frame", {Size = UDim2.new(1, 0, 0, IH), BackgroundTransparency = 1, ZIndex = 2, Visible = false}, isl)
    local hdrLine = make("Frame", {Size = UDim2.new(1, -20, 0, 1), Position = UDim2.fromOffset(10, IH - 1), BackgroundColor3 = C.Border, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 3}, cL)
    local idot = make("Frame", {Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(12, 11), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 3}, cL)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, idot)
    local nameL = make("TextLabel", {Size = UDim2.new(1, -135, 1, 0), Position = UDim2.fromOffset(27, 0), BackgroundTransparency = 1, Text = "DRAXX AI",
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromRGB(238, 244, 255), TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, cL)
    local rightL = make("TextLabel", {Size = UDim2.fromOffset(95, IH), Position = UDim2.new(1, -105, 0, 0), BackgroundTransparency = 1, Text = "",
        Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = RIGHT, ZIndex = 3}, cL)

    -- Pill ringkas saat tertutup (Glassmorphism AI Pill)
    local chipF = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2}, isl)
    local chipBar = make("Frame", {Size = UDim2.new(0, 3, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 3}, chipF)
    make("UICorner", {CornerRadius = UDim.new(0, 2)}, chipBar)
    reg(function(c) chipBar.BackgroundColor3 = c end)
    local chipOrb = make("Frame", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(16, 13), BackgroundColor3 = Color3.fromRGB(18, 28, 46), BorderSizePixel = 0, ZIndex = 3}, chipF)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, chipOrb)
    make("UIStroke", {Color = C.Accent, Thickness = 1.2, Transparency = 0.25}, chipOrb)
    local chipDot = make("Frame", {Size = UDim2.fromOffset(7, 7), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 4}, chipOrb)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, chipDot)
    local chipR1 = make("TextLabel", {Size = UDim2.new(1, -50, 0, 15), Position = UDim2.fromOffset(40, 5), BackgroundTransparency = 1, Text = "DRAXX AI ASSISTANT", Font = Enum.Font.GothamBold,
        TextSize = 10, TextColor3 = Color3.fromRGB(238, 244, 255), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, chipF)
    local chipR2 = make("TextLabel", {Size = UDim2.new(1, -48, 0, 14), Position = UDim2.fromOffset(40, 23), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, RichText = true,
        TextSize = 9, TextColor3 = Color3.fromRGB(156, 170, 194), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, chipF)

    -- Konten Expanded: 4 Kategori Jelas & Rapi (AI HOME | TACTICAL | VISUAL & ESP | CHARACTER)
    local eL = make("Frame", {Size = UDim2.new(1, 0, 1, -IH - 2), Position = UDim2.fromOffset(0, IH + 2), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, isl)
    local expanded, idleAt = false, tick()
    local pg1 = make("Frame", {Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg2 = make("Frame", {Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg3 = make("Frame", {Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pg4 = make("Frame", {Size = UDim2.new(1, 0, 1, -28), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, eL)
    local pgs = {pg1, pg2, pg3, pg4}
    local ptab = {}

    local function smallBtn(parent, text, x, y, w, h, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(w, h or 22), Position = UDim2.fromOffset(x, y), BackgroundColor3 = Color3.fromRGB(20, 27, 42), Text = text,
            Font = Enum.Font.GothamSemibold, TextSize = 9, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5}, parent)
        make("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
        local bs = make("UIStroke", {Color = C.Border, Thickness = 1, Transparency = 0.25}, b)
        b.MouseButton1Click:Connect(function() idleAt = tick() pcall(cb) if X.uiTick then X.uiTick() end end)
        return b, bs
    end
    local function islLbl(parent, x, y, w, size, col)
        return make("TextLabel", {Size = UDim2.fromOffset(w, 15), Position = UDim2.fromOffset(x, y), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.Code,
            TextSize = size or 9, TextColor3 = col or C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, parent)
    end
    local function setPage(n)
        ipage = math.clamp(tonumber(n) or 1, 1, 4)
        for k, pgf in ipairs(pgs) do pgf.Visible = k == ipage end
        for k, t in ipairs(ptab) do
            local on = k == ipage
            t.b.BackgroundColor3 = on and C.Accent or Color3.fromRGB(18, 24, 38)
            t.b.TextColor3 = on and C.BG or C.Dim
            t.st.Color = on and C.Accent or C.Border
        end
        if X.uiTick then X.uiTick() end
    end
    for k, nm in ipairs({"AI HOME", "TACTICAL", "VISUAL & ESP", "CHARACTER"}) do
        local b, bs = smallBtn(eL, nm, 10 + (k - 1) * 84, 2, 80, 21, function() setPage(k) end)
        ptab[k] = {b = b, st = bs}
    end

    -- TAB 1: AI HOME (Ringkasan real-time + 6 tombol pintas utama yang bersih tanpa duplikasi)
    local mapV = make("TextLabel", {Size = UDim2.new(1, -24, 0, 15), Position = UDim2.fromOffset(12, 2), BackgroundTransparency = 1, Text = "-",
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromRGB(240, 246, 255), TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, pg1)
    local cellV = {}
    for i, cap in ipairs({"FPS", "PING", "PLAYER", "SESI"}) do
        local x0 = 12 + (i - 1) * 84
        local card = make("Frame", {Size = UDim2.fromOffset(78, 34), Position = UDim2.fromOffset(x0, 21), BackgroundColor3 = Color3.fromRGB(16, 22, 35), BorderSizePixel = 0, ZIndex = 3}, pg1)
        make("UICorner", {CornerRadius = UDim.new(0, 6)}, card)
        make("UIStroke", {Color = C.Border, Thickness = 1, Transparency = 0.4}, card)
        make("TextLabel", {Size = UDim2.new(1, -8, 0, 10), Position = UDim2.fromOffset(6, 3), BackgroundTransparency = 1, Text = cap, Font = Enum.Font.Code,
            TextSize = 8, TextColor3 = C.Dim, TextXAlignment = LEFT, ZIndex = 4}, card)
        cellV[i] = make("TextLabel", {Size = UDim2.new(1, -8, 0, 16), Position = UDim2.fromOffset(6, 14), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.GothamBold,
            TextSize = 12, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = LEFT, ZIndex = 4}, card)
    end
    local thrL = islLbl(pg1, 12, 60, 328, 9, C.Dim)
    local callL = islLbl(pg1, 12, 76, 328, 10, C.Accent)
    local hbtn = {}
    local function addHomeBtn(text, col, row, getOn, cb)
        local b, bs = smallBtn(pg1, text, 12 + col * 112, 98 + row * 32, 104, 26, cb)
        hbtn[#hbtn + 1] = {b = b, st = bs, get = getOn}
    end
    addHomeBtn("OPEN DASHBOARD", 0, 0, function() return X.isOpen() end, function() X.toggleMenu() end)
    addHomeBtn("TP NEAREST CALL", 1, 0, nil, function() task.spawn(X.tpNearestIncident) end)
    addHomeBtn("PERF MONITOR", 2, 0, function() return M.PerfHud end, function() M.PerfHud = not M.PerfHud X.perfSet(M.PerfHud) end)
    addHomeBtn("AUTO SAVE", 0, 1, function() return (X.saveFail or 0) == 0 and X.lastSaved ~= nil end, function()
        if X.saveCfg then X.saveCfg(true) end
        if (X.saveFail or 0) > 0 then notify("Setelan gagal disimpan") else notify("Setelan disimpan " .. os.date("%H:%M:%S")) end
    end)
    addHomeBtn("SMART RADAR", 1, 1, function() return M.Radar end, function() M.Radar = not M.Radar end)
    addHomeBtn("RESET UI POS", 2, 1, nil, function()
        X.islandReset() userSized = false W, H = calcSize() main.Position = UDim2.fromScale(0.5, 0.5) layout(true) X.perfReset()
        notify("Posisi UI & Smart Floating direset")
    end)

    -- TAB 2: TACTICAL (3 Call terdekat + TP Backup / Unit + Spectate)
    local crow = {}
    for k = 1, 3 do
        local y = (k - 1) * 25
        local lb = islLbl(pg2, 12, y + 4, 266, 9)
        local tb = smallBtn(pg2, "TP", 286, y + 1, 52, 20, function()
            local e = crow[k].e
            if e then task.spawn(function()
                local p, ex = X.incPos(e)
                if p and X.tpTo(p, ex) then notify("TP: " .. X.cut(e.label, 26)) else notify("Posisi belum dimuat") end
            end) end
        end)
        crow[k] = {lb = lb, tb = tb}
    end
    local u4 = islLbl(pg2, 12, 78, 328, 9, C.Dim)
    local bkL = islLbl(pg2, 12, 93, 328, 9, Color3.fromRGB(255, 110, 90))
    local tacBtns = {}
    local function tBtn(text, col, row, getOn, cb)
        local b, bs = smallBtn(pg2, text, 12 + col * 112, 112 + row * 28, 104, 23, cb)
        tacBtns[#tacBtns + 1] = {b = b, st = bs, get = getOn}
    end
    tBtn("TP BACKUP", 0, 0, nil, function()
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
    tBtn("TP UNIT", 1, 0, nil, function()
        local tgt = X.nearUnit and X.nearUnit()
        local h = tgt and tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
        if h then X.tpTo(h.Position, true) notify("TP ke " .. tgt.DisplayName) else notify("Tidak ada unit di sekitar") end
    end)
    tBtn("SPEC CALL", 2, 0, function() return X.SP and X.SP.on and X.SP.label ~= nil end, function()
        if X.SP.on then X.specStop() else X.specNearestInc() end
    end)
    tBtn("SPEC UNIT", 0, 1, nil, function() X.specNearestUnit() end)
    tBtn("STOP SPEC", 1, 1, nil, function() X.specStop() end)
    tBtn("HD MAP TAB", 2, 1, nil, function() if not X.isOpen() then X.toggleMenu() end Win.Select("MAP INTELLIGENCE") end)

    -- TAB 3: VISUAL & ESP (Grid 4x3 rapi semua kontrol visual yang berfungsi penuh)
    local etog = {}
    local function eTog(text, col, row, targets, cb)
        local b, bs = smallBtn(pg3, text, 12 + col * 84, 6 + row * 34, 78, 26, function()
            local on = not targets[1][1][targets[1][2]]
            for _, t in ipairs(targets) do t[1][t[2]] = on end
            if cb then cb(on) end
        end)
        etog[#etog + 1] = {b = b, st = bs, t = targets[1]}
    end
    eTog("MASTER ESP", 0, 0, {{G, "Enabled"}})
    eTog("PLAYER", 1, 0, {{S.Player, "Enabled"}})
    eTog("NPC", 2, 0, {{S.NPC, "Enabled"}})
    eTog("MOBIL", 3, 0, {{S.Car, "Enabled"}})
    eTog("TRACER", 0, 1, {{S.Player, "Tracer"}, {S.NPC, "Tracer"}, {S.Car, "Tracer"}})
    eTog("SKELETON", 1, 1, {{S.Player, "Skeleton"}})
    eTog("HEALTH", 2, 1, {{S.Player, "Health"}, {S.NPC, "Health"}})
    eTog("CHAMS", 3, 1, {{S.Player, "Chams"}, {S.NPC, "Chams"}, {S.Car, "Chams"}})
    eTog("TEAM WARNA", 0, 2, {{G, "TeamColor"}})
    eTog("FULLBRIGHT", 1, 2, {{M, "Fullbright"}}, function(on) if not on then X.restoreLighting() end end)
    eTog("NO FOG", 2, 2, {{M, "NoFog"}}, function(on) if not on then X.restoreLighting() end end)
    local styleBtn = smallBtn(pg3, "STYLE", 12 + 3 * 84, 6 + 2 * 34, 78, 26, function()
        local order = X.CARD_STYLES
        local cur = S.Player.CardStyle or S.Player.Style or "Modern"
        local nxt = order[(table.find(order, cur) or 0) % #order + 1]
        for _, c in ipairs({S.Player, S.NPC, S.Car}) do c.Style = nxt X.applyStyle(c) end
        notify("Desain kartu ESP: " .. nxt)
    end)
    local espInfo = islLbl(pg3, 12, 118, 328, 9, C.Dim)

    -- TAB 4: CHARACTER & TOOLS (Speedometer, Kompas, Movement, Combat/Object, Waypoint)
    local a1, a2 = islLbl(pg4, 12, 2, 150, 12, Color3.new(1, 1, 1)), islLbl(pg4, 174, 2, 160, 12, Color3.new(1, 1, 1))
    local a3 = islLbl(pg4, 12, 18, 328, 9, C.Dim)
    local cbtn = {}
    local function cBtn(text, col, row, getOn, cb)
        local b, bs = smallBtn(pg4, text, 12 + col * 84, 38 + row * 31, 78, 25, cb)
        cbtn[#cbtn + 1] = {b = b, st = bs, get = getOn}
    end
    local AKo = function(k) return function() return X.AK and X.AK[k] end end
    cBtn("FLY", 0, 0, function() return M.Fly end, function() M.Fly = not M.Fly end)
    cBtn("NOCLIP", 1, 0, function() return M.Noclip end, function() M.Noclip = not M.Noclip end)
    cBtn("SPEED", 2, 0, function() return M.Speed end, function() M.Speed = not M.Speed end)
    cBtn("ANTI AFK", 3, 0, function() return M.AntiAFK end, function() M.AntiAFK = not M.AntiAFK end)
    cBtn("GOD MODE", 0, 1, AKo("God"), function() X.AK.God = not X.AK.God notify(X.AK.God and "God Mode ON" or "God Mode OFF") end)
    cBtn("TEMBUS", 1, 1, AKo("Wall"), function() X.AK.Wall = not X.AK.Wall notify(X.AK.Wall and "Tembus dinding ON" or "Tembus dinding OFF") end)
    cBtn("AUTO TASER", 2, 1, AKo("Taser"), function() X.AK.Taser = not X.AK.Taser notify(X.AK.Taser and "Auto taser ON" or "Auto taser OFF") end)
    cBtn("AMBIL OBJ", 3, 1, function() return X.grab ~= nil end, function() X.grabToggle() end)
    cBtn("OBJ BALIK", 0, 2, nil, function() X.grabRestore() end)
    cBtn("COPY POS", 1, 2, nil, function()
        local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if rr and setclipboard then setclipboard(string.format("%d, %d, %d", rr.Position.X, rr.Position.Y, rr.Position.Z)) notify("Posisi disalin") end
    end)
    cBtn("SET WP", 2, 2, nil, function()
        local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if rr and X.waypoints then table.insert(X.waypoints, {name = "WP" .. (#X.waypoints + 1), pos = rr.Position}) notify("Waypoint ditambah") end
    end)
    cBtn("TP WP", 3, 2, nil, function()
        local wp = X.waypoints and X.waypoints[#X.waypoints]
        if wp then X.tpTo(wp.pos, true) notify("TP ke " .. wp.name) else notify("Belum ada waypoint") end
    end)
    local aInfo = islLbl(pg4, 12, 136, 328, 9, C.Dim)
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
        tw(isl, {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(nx, ny)}, 0.30, Enum.EasingStyle.Quint)
        tw(icorner, {CornerRadius = UDim.new(0, v and 12 or 14)}, 0.24)
        if v then
            task.delay(0.08, function() if expanded then eL.Visible = true end end)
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
                chipR1.Text = "DRAXX AI  ·  " .. X.cut(nm, 12) .. "  |  " .. X.cut(gnm, 16)
                local fpsv = math.floor((X.fps or 0) + 0.5)
                local ping = tostring(X.getPing and X.getPing() or "-"):gsub(" ms", "")
                local alert = (X.threatN or 0) > 0
                local status = (X.saveFail or 0) >= 3 and "SAVE!" or (alert and ("ALERT " .. X.threatN) or "AI READY")
                local scol = (alert or (X.saveFail or 0) >= 3) and "#ff6b6b" or "#6bffb0"
                chipR2.Text = seg("FPS", fpsv) .. "  " .. seg("PING", ping) .. "  " .. seg("PL", #Players:GetPlayers()) .. "  " .. seg("ESP", G.Enabled and "ON" or "OFF") ..
                    "  <font color=\"" .. scol .. "\">" .. status .. "</font>"
                chipDot.BackgroundColor3 = (alert or (X.saveFail or 0) >= 3) and Color3.fromRGB(255, 80, 80) or C.Accent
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
    function X.islandShown() return isl.Visible end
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
        footL.Text = "Build: 10.10    Profil: " .. (X.profileName or "-")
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
            nameL.Text = #tg > 0 and ("DRAXX AI · " .. table.concat(tg, " ")) or ("DRAXX AI · " .. X.cut((gi and gi.Name) or "READY", 16))
        end
        do -- island muncul sendiri kalau ada call baru
            local niNow = X.Inc and #X.Inc.list or 0
            local prev = X.islNi
            X.islNi = niNow
            if prev and niNow > prev and M.IslandPop ~= false and M.Island ~= false and os.clock() - (X.t0 or 0) > 20 then
                X.islPop = tick()
                setPage(2) setExpanded(true) idleAt = tick()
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
            mapV.Text = X.cut(((gi and gi.Name) or "-") .. "  |  " .. (X.profileName or "-"), 38)
            cellV[1].Text = tostring(fpsv) cellV[2].Text = ping
            cellV[3].Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers
            local s = math.floor(os.clock() - (X.t0 or os.clock()))
            cellV[4].Text = string.format("%02d:%02d", math.floor(s / 60) % 100, s % 60)
            local c = X.cnt
            thrL.Text = c and string.format("ARMED %d  ·  SHOOT %d  ·  CURIAN %d  ·  BOLO %d", c.armed, c.shooting, c.stolen, c.bolo) or "-"
            thrL.TextColor3 = n > 0 and Color3.fromRGB(255, 110, 90) or C.Dim
            local e, d
            if X.nearestInc then e, d = X.nearestInc() end
            callL.Text = e and ("CALL  " .. X.cut(e.label, 30) .. "  (" .. math.floor(d) .. "m)") or "CALL  belum ada kejadian aktif"
            for _, hb in ipairs(hbtn) do
                local on = hb.get and hb.get()
                hb.b.TextColor3 = on and C.Accent or C.Text
                hb.st.Color = on and C.Accent or C.Border
            end
        elseif page == 2 then
            local rows, nb = {}, 0
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl:GetAttribute("NeedBackup") then nb = nb + 1 end
            end
            for _, e in ipairs(X.Inc.list) do
                local p = X.incPosFast(e)
                if p and rr then rows[#rows + 1] = {e = e, d = (p - rr.Position).Magnitude} end
            end
            table.sort(rows, function(x, y) return x.d < y.d end)
            for k = 1, 3 do
                local rw, cr = rows[k], crow[k]
                cr.e = rw and rw.e or nil
                cr.lb.Text = rw and string.format("%s  %s  %dm", rw.e.tag, X.cut(rw.e.label, 28), math.floor(rw.d)) or (k == 1 and "Belum ada Call aktif" or "")
                cr.tb.Visible = rw ~= nil
            end
            local nu = X.nearUnit and X.nearUnit()
            if nu and rr and nu.Character and nu.Character:FindFirstChild("HumanoidRootPart") then
                local tm = X.teamOf(nu)
                u4.Text = string.format("UNIT TERDEKAT: %s [%s] %dm", X.cut(nu.DisplayName, 14), tm.full, math.floor((nu.Character.HumanoidRootPart.Position - rr.Position).Magnitude))
            else u4.Text = "UNIT TERDEKAT: -" end
            bkL.Text = nb > 0 and (nb .. " UNIT MINTA BACKUP!") or (#X.Inc.list .. " Call aktif terdeteksi")
            bkL.TextColor3 = nb > 0 and Color3.fromRGB(255, 110, 90) or C.Dim
            for _, tb in ipairs(tacBtns) do
                local on = tb.get and tb.get()
                tb.b.TextColor3 = on and C.Accent or C.Text
                tb.st.Color = on and C.Accent or C.Border
            end
        elseif page == 3 then
            for _, t in ipairs(etog) do
                local on = t.t[1][t.t[2]]
                t.b.TextColor3 = on and C.Accent or C.Dim
                t.st.Color = on and C.Accent or C.Border
            end
            styleBtn.Text = "CARD: " .. string.upper(tostring(S.Player.CardStyle or S.Player.Style or "Modern"):sub(1, 6))
            styleBtn.TextColor3 = C.Accent
            espInfo.Text = string.format("Master ESP: %s  |  Tema Kartu: %s", G.Enabled and "AKTIF" or "MATI", tostring(S.Player.CardStyle or S.Player.Style or "Modern"))
        elseif page == 4 then
            if rr then
                local v = rr.AssemblyLinearVelocity
                local sp = Vector3.new(v.X, 0, v.Z).Magnitude
                local mph = math.floor(sp * 0.626)
                a1.Text = string.format("%d MPH", mph) a1.TextColor3 = Color3.new(1, 1, 1)
                local lv = Camera.CFrame.LookVector
                local hd = math.deg(math.atan2(lv.X, -lv.Z)) % 360
                local dirs = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"}
                a2.Text = string.format("%s  %d deg", dirs[math.floor((hd + 22.5) / 45) % 8 + 1], math.floor(hd))
                a3.Text = string.format("POS  %d, %d, %d", rr.Position.X, rr.Position.Y, rr.Position.Z)
            end
            for _, cb in ipairs(cbtn) do
                local on = cb.get and cb.get()
                cb.b.TextColor3 = on and C.Accent or C.Dim
                cb.st.Color = on and C.Accent or C.Border
            end
            aInfo.Text = X.grab and ("OBJEK: " .. X.cut(X.grab.name, 30)) or ((X.SP and X.SP.on) and ("SPEC: " .. X.cut(X.SP.label or "-", 28)) or "Semua kontrol aktif & terhubung langsung")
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
        if tonumber(u.pg) and u.pg >= 1 and u.pg <= 4 then pcall(setPage, math.floor(u.pg)) end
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
        function X.floatShown() return fb.Visible end
        --// pastikan tombol pembuka selalu ada & di dalam layar (posisi tersimpan bisa di luar layar / semua floating mati)
        function X.launcherGuard()
            local vp = Camera.ViewportSize
            local ap = fb.AbsolutePosition
            if ap.X < -2 or ap.Y < -2 or ap.X > vp.X - 10 or ap.Y > vp.Y - 10 then fb.Position = UDim2.new(0, 8, 0.5, -23) end
            local menuOpen = X.isOpen and X.isOpen()
            local islOn = X.islandShown and X.islandShown()
            if not menuOpen and not fb.Visible and not islOn then
                M.FloatBtn = true fb.Visible = true
            end
        end
    end
    X.loadUI(0.24, "Menyiapkan layout & tab") task.wait()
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
        local t = {btn = btn, box = box, page = page, bar = bar, label = label, code = code, on = false, group = group, defCollapsed = defCollapsed, secN = 0, holder = holder}
        Win.tabs[name] = t
        btn.MouseEnter:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 0.94}, 0.1) end end)
        btn.MouseLeave:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 1}, 0.1) end end)
        btn.MouseButton1Click:Connect(function() Win.Select(name) end)

        ------------------------------------------------------------- kartu (Section = kartu baru) + alur 2 kolom
        local cards, cur, nOrd, syncs = {}, nil, 0, {}
        local lastTwo, flowedN, pending = nil, 0, false
        local function flow(force)
            local two = (W - X.SW) >= 440
            for _, c in ipairs(cards) do
                if c.wide and (not t.activeCat or c.cat == t.activeCat) then two = false break end
            end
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
            t.setCat = function(nm)
                t.activeCat = nm paintC() flow(true) page.CanvasPosition = Vector2.zero
                if t.onCat then pcall(t.onCat, nm) end
            end
            b.MouseButton1Click:Connect(function() t.setCat(name) end)
            reg(function() paintC() end)
            paintC()
        end
        function T:Wide() -- kartu ini memakai lebar penuh (halaman jadi 1 kolom)
            if cur then cur.wide = true schedule() end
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
end, function(e) return tostring(e) end)
if not okWin then
    X.loadUI(0.22, "ERR UI: " .. tostring(errWin):sub(1, 80))
    pcall(function() X.logErr("window", errWin) end)
    warn("[DRAXX UI ERR]", errWin)
end

--// ================= ESP CORE =================
X.loadUI(0.25, "Menyiapkan sistem ESP") task.wait()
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

--// ANTI-FREEZE: newObj hanya membuat cangkang kosong. Drawing dibuat bertahap (X.buildObj) saat target
--// pertama kali dirender, maks 1 target per frame; kotak 3D / skeleton / kartu desain baru dibuat HANYA saat dipakai.
local function newObj()
    return {shown = false, skelOn = false, built = false, Edges = {}, Skel = {}}
end
function X.buildObj(d)
    d.built = true
    d.Box = draw("Square", {Filled = false, Visible = false})
    d.Fill = draw("Square", {Filled = true, Transparency = 0.25, Visible = false})
    d.Name = draw("Text", {Center = false, Outline = true, Visible = false})
    d.Info = draw("Text", {Center = false, Outline = true, Visible = false})
    d.Tool = draw("Text", {Center = false, Outline = true, Visible = false})
    d.HpText = draw("Text", {Outline = true, Visible = false})
    d.HpBg = draw("Line", {Thickness = 4, Color = Color3.new(0, 0, 0), Visible = false})
    d.Hp = draw("Line", {Thickness = 2, Visible = false})
    d.Tracer = draw("Line", {Visible = false})
    d.Head = draw("Circle", {NumSides = 20, Filled = false, Visible = false})
    d.Cham = make("Highlight", {FillTransparency = 0.5, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false}, ChamFolder)
end
function X.ensureEdges(d) if #d.Edges == 0 then for i = 1, 12 do d.Edges[i] = draw("Line", {Visible = false}) end end end
function X.ensureSkel(d) if #d.Skel == 0 then for i = 1, 14 do d.Skel[i] = draw("Line", {Visible = false}) end end end
function X.ensureCC(x)
    if x.CCard then return end
    x.CCard = {}
    for i = 1, 8 do x.CCard[i] = draw("Line", {Thickness = 1, Visible = false}) end
    x.CTick = {}
    for i = 1, 4 do x.CTick[i] = draw("Line", {Thickness = 1, Visible = false}) end
    x.CScan = draw("Line", {Thickness = 1, Visible = false})
    x.CDot = draw("Circle", {Filled = true, NumSides = 10, Radius = 2, Visible = false})
end
local function hide(d)
    if not d.shown then return end
    d.shown, d.arrowOnly = false, false
    for _, l in ipairs(d.Edges) do l.Visible = false end
    for _, l in ipairs(d.Skel) do l.Visible = false end
    d.skelOn = false
    d.Box.Visible = false d.Fill.Visible = false d.Name.Visible = false d.Info.Visible = false
    d.Tool.Visible = false d.HpBg.Visible = false d.Hp.Visible = false d.HpText.Visible = false
    d.Tracer.Visible = false d.Head.Visible = false d.Cham.Enabled = false
    local x = d.ext
    if x then
        for _, l in ipairs(x.Corner) do l.Visible = false end
        for _, l in ipairs(x.Lines) do l.Visible = false end
        x.BoxOut.Visible = false x.CardBg.Visible = false x.CardBar.Visible = false
        x.CardBorder.Visible = false x.NameBg.Visible = false x.InfoBg.Visible = false x.ToolBg.Visible = false
        x.Look.Visible = false x.ArrowTxt.Visible = false
        if x.Hdr then x.Hdr.Visible = false x.Dia.Visible = false end if x.Lead2 then x.Lead2.Visible = false end if x.Div then x.Div.Visible = false end
        x.Scan.Visible = false x.Tri.Visible = false x.Dot.Visible = false x.Lead.Visible = false
        for _, l in ipairs(x.Tick) do l.Visible = false end
        if x.CCard then for _, l in ipairs(x.CCard) do l.Visible = false end end
        if x.CTick then for _, l in ipairs(x.CTick) do l.Visible = false end end
        if x.CScan then x.CScan.Visible = false end
        if x.CDot then x.CDot.Visible = false end
        x._placed = false x.cardHasDistance = false
        if x.Arrow then x.Arrow.Visible = false end
    end
    if d.rankUi then d.rankUi.Visible = false end
end
function X.killDraw(o, seen)
    if type(o) == "table" then
        seen = seen or {}
        if seen[o] then return end -- tabel melingkar (mis. d.regRect.d == d) bikin stack overflow tanpa ini
        seen[o] = true
        for k, v in pairs(o) do if k ~= "regRect" then X.killDraw(v, seen) end end
    else pcall(function() o:Remove() end) end
end
local function destroyObj(d)
    d.shown = false d.regRect = nil
    for k, v in pairs(d) do
        if k == "Cham" or k == "rankUi" then pcall(function() v:Destroy() end)
        elseif type(v) == "table" or type(v) == "userdata" then X.killDraw(v) end
    end
end
--// objek tambahan (card, corner box, arrow, dll) dibuat malas: baru dibuat pas entity pertama kali kelihatan
function X.ensureExt(d)
    if d.ext then return d.ext end
    local x = {Corner = {}, Lines = {}}
    for i = 1, 8 do x.Corner[i] = draw("Line", {Visible = false}) end
    x.BoxOut = draw("Square", {Filled = false, Color = Color3.new(0, 0, 0), Visible = false})
    x.CardBg = draw("Square", {Filled = true, Color = Color3.fromRGB(12, 12, 18), Transparency = 0.9, Visible = false})
    x.CardBar = draw("Square", {Filled = true, Visible = false})
    x.CardBorder = draw("Square", {Filled = false, Thickness = 1, Visible = false})
    x.NameBg = draw("Square", {Filled = true, Color = Color3.fromRGB(10, 10, 16), Transparency = 0.8, Visible = false})
    x.InfoBg = draw("Square", {Filled = true, Color = Color3.fromRGB(10, 10, 16), Transparency = 0.8, Visible = false})
    x.ToolBg = draw("Square", {Filled = true, Color = Color3.fromRGB(10, 10, 16), Transparency = 0.8, Visible = false})
    for i = 1, 7 do x.Lines[i] = draw("Text", {Center = false, Outline = true, Visible = false}) end
    x.Look = draw("Line", {Visible = false})
    pcall(function() x.Hdr = draw("Quad", {Filled = true, Visible = false}) x.Dia = draw("Quad", {Filled = true, Visible = false}) x.Lead2 = draw("Line", {Visible = false}) x.Div = draw("Line", {Visible = false, ZIndex = 4}) end)
    pcall(function() x.Arrow = draw("Triangle", {Filled = true, Visible = false}) end)
    x.ArrowTxt = draw("Text", {Center = false, Outline = true, Visible = false})
    x.Scan = draw("Line", {Thickness = 1, Visible = false})
    x.Tri = draw("Triangle", {Filled = true, Visible = false})
    x.Dot = draw("Circle", {Filled = true, NumSides = 12, Radius = 2, Visible = false})
    x.Lead = draw("Line", {Thickness = 1, Visible = false})
    x.Tick = {}
    for i = 1, 8 do x.Tick[i] = draw("Line", {Thickness = 1, Visible = false}) end
    --// objek tambahan untuk 10 desain kartu baru (dipakai ulang / pooling, tidak dibuat per frame)
    pcall(function()
        x.BoxOut.ZIndex = 1 d.Box.ZIndex = 2 x.CardBg.ZIndex = 2 x.CardBar.ZIndex = 3 x.CardBorder.ZIndex = 3
        x.NameBg.ZIndex = 2 x.InfoBg.ZIndex = 2 x.ToolBg.ZIndex = 2
        d.Name.ZIndex = 4 d.Info.ZIndex = 4 d.Tool.ZIndex = 4
        for _, t in ipairs(x.Lines) do t.ZIndex = 4 end
    end)
    d.ext = x
    return x
end
local function project(cf, size)
    local pts = {}
    local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
    local any = false
    for i = 0, 7 do
        local off = Vector3.new(((i % 2 == 0) and -1 or 1) * size.X / 2, ((math.floor(i / 2) % 2 == 0) and -1 or 1) * size.Y / 2, ((i < 4) and -1 or 1) * size.Z / 2)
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

--// panah di tepi layar buat ancaman yang ada di luar layar
function X.drawArrow(d, pos, col, dist, pulse)
    if not d.built then return end
    local x = X.ensureExt(d)
    if not x.Arrow then return end
    local vp = Camera.ViewportSize
    local ctr = vp / 2
    local rel = Camera.CFrame:PointToObjectSpace(pos)
    local dir = Vector2.new(rel.X, rel.Z)
    dir = dir.Magnitude > 1e-3 and dir.Unit or Vector2.new(0, 1)
    local rad = math.min(vp.X, vp.Y) * 0.5 - 85
    local pt = ctr + dir * rad
    local perp = Vector2.new(-dir.Y, dir.X)
    x.Arrow.PointA = pt + dir * 17 x.Arrow.PointB = pt - dir * 8 + perp * 11 x.Arrow.PointC = pt - dir * 8 - perp * 11
    x.Arrow.Color = col:Lerp(Color3.new(1, 1, 1), pulse * 0.5) x.Arrow.Transparency = 0.7 + 0.3 * pulse x.Arrow.Visible = true
    x.ArrowTxt.Text = "[" .. math.floor(dist) .. "m]" x.ArrowTxt.Size = G.TextSize - 2
    x.ArrowTxt.Color = Color3.new(1, 1, 1) x.ArrowTxt.Position = pt - dir * 26 - Vector2.new(0, 6) x.ArrowTxt.Visible = true
end

--// helper teks Drawing: JANGAN bergantung ke Center (beberapa executor mengabaikannya -> teks geser ke kanan keluar kartu).
--// Posisi kiri dihitung manual dari lebar teks. txtW mengembalikan (lebar utk kotak, lebar teks utk posisi).
function X.cut(s, n)
    s = tostring(s)
    if #s > n then return s:sub(1, n - 2) .. ".." end
    return s
end
function X.clean(t)
    t = tostring(t):gsub("\194\183", "|"):gsub("[\128-\255]", "")
    return t
end
function X.txtW(obj, text, size)
    text = X.clean(text)
    obj.Text = text obj.Size = size
    local okb, bw = pcall(function() return obj.TextBounds.X end)
    local est = #text * size * 0.56
    if okb and bw and bw > 0 then return math.max(bw, est * 0.9), bw end
    return est, est
end
function X.putTxt(obj, text, size, col, cx, y)
    local wb, wt = X.txtW(obj, text, size)
    obj.Color = col
    obj.Position = Vector2.new(cx - wt / 2, y)
    return wb
end

--// UPDATE HANYA YANG BERUBAH: ukuran teks di-cache per kartu (text + size).
--// Kalau teks sama, TextBounds tidak dihitung ulang setiap frame (hemat CPU).
function X.measure(d, key, obj, text, size)
    d.wcache = d.wcache or {}
    local c = d.wcache[key]
    if c and c.t == text and c.s == size then return c.wb, c.wt end
    local wb, wt = X.txtW(obj, text, size)
    d.wcache[key] = {t = text, s = size, wb = wb, wt = wt}
    return wb, wt
end

--// CARD OVERLAP MANAGEMENT ------------------------------------------------
--// Kartu yang saling menumpuk digeser vertikal secara proporsional. Posisi
--// sebelumnya dipakai sebagai acuan (bukan hasil frame berjalan) supaya urutan
--// render tidak membuat kartu "berkedip". Offset dihaluskan agar tidak goyang.
function X.placeCard(d, left, top, w, h)
    local vp = Camera.ViewportSize
    if not d.uid then X.uidN = (X.uidN or 0) + 1 d.uid = X.uidN end
    local myDist, fid = d.cardDist or 0, X.frameId or 0
    local maxX, maxY = math.max(2, vp.X - w - 2), math.max(2, vp.Y - h - 2)
    -- prioritas: target lebih dekat menang, yang lebih jauh mengalah (satu arah, tidak saling dorong)
    local function hit(l, t)
        l = math.clamp(l, 2, maxX) t = math.clamp(t, 2, maxY)
        for pass = 1, 2 do
            local list = pass == 1 and X.frameRects or X.prevRects
            if list then
                for i = 1, #list do
                    local r = list[i]
                    local rd = r.d
                    if rd ~= d and (pass == 1 or (rd.placedFrame ~= fid and rd.shown and not rd.arrowOnly))
                        and (r.dist < myDist or (r.dist == myDist and rd.uid < d.uid))
                        and l < r.x + r.w + 2 and l + w + 2 > r.x and t < r.y + r.h + 2 and t + h + 2 > r.y then return true end
                end
            end
        end
        return false
    end
    local offY, offX = d.rectOff or 0, d.rectOffX or 0
    local tx, ty = 0, 0
    if M.EspOverlap ~= false and hit(left, top) then
        if not hit(left + offX, top + offY) and (offX ~= 0 or offY ~= 0) then
            tx, ty = offX, offY -- posisi sebelumnya masih bebas: tetap di situ (anti goyang)
        else
            local step = math.max(7, math.floor(h * 0.62))
            local dir = offY > 0 and 1 or (offY < 0 and -1 or ((top - 2 >= maxY - top) and -1 or 1))
            local found = false
            for i = 1, 4 do
                local a1, a2 = dir * step * i, -dir * step * i
                if not hit(left, top + a1) then ty, found = a1, true break end
                if not hit(left, top + a2) then ty, found = a2, true break end
            end
            if not found then
                for _, k in ipairs({1, -1, 2, -2}) do
                    local dx = k * math.floor(w * 0.6)
                    if not hit(left + dx, top) then tx, found = dx, true break end
                end
            end
            if not found then tx, ty = offX, offY end
        end
    end
    d.rectOff = offY + (ty - offY) * 0.35
    d.rectOffX = offX + (tx - offX) * 0.35
    if math.abs(d.rectOff - ty) < 0.4 then d.rectOff = ty end
    if math.abs(d.rectOffX - tx) < 0.4 then d.rectOffX = tx end
    local lx = math.clamp(left + d.rectOffX, 2, maxX)
    local ly = math.clamp(top + d.rectOff, 2, maxY)
    -- daftar kartu frame ini (objek per target dipakai ulang: tanpa alokasi per frame)
    local r = d.regRect
    if not r then r = {d = d} d.regRect = r end
    r.x, r.y, r.w, r.h, r.dist, r.uid = lx, ly, w, h, myDist, d.uid
    d.placedFrame = fid
    X.frameRects = X.frameRects or {}
    if #X.frameRects < 40 then X.frameRects[#X.frameRects + 1] = r end
    return lx, ly
end

--// CONNECTOR GLOBAL: garis dari kartu ke kotak target (semua desain kartu memakai x.Lead).
--// Gaya yang punya garis sendiri (Holo/Neon) dilewati. Tidak digambar bila kartu menempel.
function X.connect(x, d, x1, y1, x2, y2, col)
    local r = d.regRect
    if not r or d.placedFrame ~= X.frameId then x.Lead.Visible = false return end
    local tcx, tcy = (r.x + r.w / 2), (r.y + r.h / 2)
    local ax, ay = math.clamp(tcx, x1, x2), math.clamp(tcy, y1, y2) -- titik di kotak target
    local bx, by = math.clamp(ax, r.x, r.x + r.w), math.clamp(ay, r.y, r.y + r.h) -- titik di tepi kartu
    local dx, dy = ax - bx, ay - by
    if dx * dx + dy * dy <= 16 then x.Lead.Visible = false return end
    x.Lead.From = Vector2.new(bx, by) x.Lead.To = Vector2.new(ax, ay)
    x.Lead.Color = col x.Lead.Transparency = 0.7 x.Lead.Thickness = 1 x.Lead.Visible = true
end

function X.shiftCardExt(x, dx, dy)
    if dx == 0 and dy == 0 then return end
    local dv = Vector2.new(dx, dy)
    local function pos(o) if o and o.Visible ~= false then o.Position = o.Position + dv end end
    pos(x.CardBg) pos(x.CardBorder) pos(x.CardBar) pos(x.NameBg) pos(x.InfoBg) pos(x.ToolBg)
    for _, t in ipairs(x.Lines or {}) do if t.Visible then t.Position = t.Position + dv end end
    local function seg(o) if o and o.Visible then o.From = o.From + dv o.To = o.To + dv end end
    seg(x.Div) seg(x.Lead2) seg(x.Lead)
    for _, l in ipairs(x.CCard or {}) do seg(l) end
    for _, l in ipairs(x.CTick or {}) do seg(l) end
    seg(x.CScan)
    if x.CDot and x.CDot.Visible then x.CDot.Position = x.CDot.Position + dv end
    if x.Hdr and x.Hdr.Visible then
        x.Hdr.PointA = x.Hdr.PointA + dv x.Hdr.PointB = x.Hdr.PointB + dv
        x.Hdr.PointC = x.Hdr.PointC + dv x.Hdr.PointD = x.Hdr.PointD + dv
    end
    if x.Dia and x.Dia.Visible then
        x.Dia.PointA = x.Dia.PointA + dv x.Dia.PointB = x.Dia.PointB + dv
        x.Dia.PointC = x.Dia.PointC + dv x.Dia.PointD = x.Dia.PointD + dv
    end
    if x.hpUnder then x.hpUnder.x = x.hpUnder.x + dx x.hpUnder.y = x.hpUnder.y + dy end
end

--// tulis baris teks kartu (dipakai semua desain baru; satu implementasi terpusat)
function X.cardRows(x, rows, nrows, left, top, padX, gapAfterFirst)
    local yy = top
    for i = 1, nrows do
        local t = x.Lines[i]
        t.Position = Vector2.new(left + padX, yy)
        t.Visible = true
        yy = yy + rows[i][3] + 1
        if gapAfterFirst and i == 1 and nrows > 1 then yy = yy + 3 end
    end
    return yy
end

--// bingkai sudut untuk kartu (Corner Bracket / Tactical / Premium)
function X.cardBrackets(x, left, top, w, h, len, col, thick, transparency)
    len = math.clamp(len or math.min(w, h) * 0.22, 3, 16)
    local pts = {
        {left, top, left + len, top}, {left, top, left, top + len},
        {left + w, top, left + w - len, top}, {left + w, top, left + w, top + len},
        {left, top + h, left + len, top + h}, {left, top + h, left, top + h - len},
        {left + w, top + h, left + w - len, top + h}, {left + w, top + h, left + w, top + h - len},
    }
    for i, l in ipairs(x.CCard or {}) do
        local p = pts[i]
        if p then
            l.From = Vector2.new(p[1], p[2]) l.To = Vector2.new(p[3], p[4])
            l.Color = col l.Thickness = thick or 1
            l.Transparency = transparency or 0
            l.Visible = true
        else l.Visible = false end
    end
end

--// status Grappler kendaraan: HANYA dari atribut yang benar-benar ada di game
--//  * model kendaraan punya atribut Grappler (terpasang) + GrapplerState ("stowed" = disimpan)  -> kalau state bukan stowed: grappler aktif/dipakai
--//  * atribut bernama Grappled / GrappledBy / IsGrappled (kalau game menyediakannya) -> kendaraan sedang terkena Grappler
--// Tidak ada tebakan: kalau atributnya tidak ada, tidak ada status.
function X.grapplerStatus(m)
    local out
    local state = m:GetAttribute("GrapplerState")
    if m:GetAttribute("Grappler") == true and type(state) == "string" and state ~= "" and state:lower() ~= "stowed" then
        out = {text = "GRAPPLER: " .. state:upper(), kind = "active"}
    end
    for k, v in pairs(m:GetAttributes()) do
        local kl = tostring(k):lower()
        if kl == "grappled" or kl == "grappledby" or kl == "isgrappled" then
            if v == true or (type(v) == "string" and v ~= "") or (type(v) == "number" and v > 0) then
                out = {text = "GRAPPLED", kind = "hit"}
                break
            end
        end
    end
    return out
end

--// render utama. ex (opsional): {name, sub, subCol, lines = {{teks, warna}}, weapon, weaponCol, threat 0-2, arrow, cham, head, look, speedText, vis}
local function render(d, cfg, model, cf, size, hum, col, dist, nameText, isChar, ex)
    if not d.built then
        if (X.buildN or 0) >= 1 then return end -- antre: 1 target baru per frame
        X.buildN = (X.buildN or 0) + 1
        X.buildObj(d)
    end
    ex = ex or {}
    local now = tick()
    local thr = ex.threat or 0
    local pulse = (cfg.Pulse ~= false and thr > 0) and (0.5 + 0.5 * math.sin(now * (thr >= 2 and 14 or 7))) or 0
    local pts, x1, y1, x2, y2 = project(cf, size)
    local vp = Camera.ViewportSize
    if pts then d.bx1, d.by1, d.bx2, d.by2, d.boxFrame = x1, y1, x2, y2, X.frameId end -- kotak ESP terakhir (dipakai auto taser)
    -- kotak 2D asli: tegak, lebar tetap dari tinggi kepala-kaki (bukan bounding 3D yang melebar kalau badan berputar)
    if pts and cfg.Box2D and isChar then
        local hh = size.Y / 2
        local tp = Camera:WorldToViewportPoint(cf.Position + Vector3.new(0, hh, 0))
        local bp = Camera:WorldToViewportPoint(cf.Position - Vector3.new(0, hh, 0))
        if tp.Z > 0 and bp.Z > 0 then
            local hgt = math.abs(bp.Y - tp.Y)
            local mx = (tp.X + bp.X) / 2
            x1, x2, y1, y2 = mx - hgt * 0.26, mx + hgt * 0.26, math.min(tp.Y, bp.Y), math.max(tp.Y, bp.Y)
        end
    end
    local off = (not pts) or x2 < 0 or x1 > vp.X or y2 < 0 or y1 > vp.Y
    if off then
        local wantArrow = cfg.Arrow ~= false and ex.arrow and dist <= G.ArrowRange
        if d.shown and not d.arrowOnly then hide(d) end -- badan disembunyikan; panah ditampilkan terpisah
        if wantArrow then
            X.drawArrow(d, cf.Position, ex.cham or col, dist, pulse)
            d.shown, d.arrowOnly = true, true
        else
            if d.shown then hide(d) end
            d.arrowOnly = false
        end
        return
    end
    d.shown, d.arrowOnly = true, false
    d.cardDist = dist
    local x = X.ensureExt(d)
    x.hpUnder = nil
    if x.Arrow then x.Arrow.Visible = false end
    x.ArrowTxt.Visible = false
    local plain = cfg.Plain and true or false
    local th, ts = G.Thickness + (dist < 45 and 1 or 0), G.TextSize
    local w, h = x2 - x1, y2 - y1
    local cx = (x1 + x2) / 2
    local bcol = col:Lerp(Color3.new(1, 1, 1), pulse * 0.55)

    if cfg.Box3D then X.ensureEdges(d) end
    for i, e in ipairs(EDGES) do
        local l = d.Edges[i]
        if not l then break end
        local a, b = pts[e[1]], pts[e[2]]
        local vis = cfg.Box3D and a ~= nil and b ~= nil
        l.Visible = vis
        if vis then l.From = a l.To = b l.Color = bcol l.Thickness = th l.Transparency = X.EDGE_ALPHA[i] end
    end
    -- kotak 2D klasik: outline hitam di bawah, garis warna di atas (ZIndex diatur di ensureExt)
    d.Box.Visible = cfg.Box2D and true or false
    x.BoxOut.Visible = cfg.Box2D and cfg.Outline ~= false
    if cfg.Box2D then
        d.Box.Position = Vector2.new(x1, y1) d.Box.Size = Vector2.new(w, h) d.Box.Color = bcol d.Box.Thickness = th d.Box.Transparency = 1
        x.BoxOut.Position = Vector2.new(x1, y1) x.BoxOut.Size = Vector2.new(w, h) x.BoxOut.Thickness = th + 2
    end
    local cornerOn = cfg.Corner and not cfg.Box2D
    local cl = (cfg.Holo and math.clamp(math.min(w, h) * 0.2, 4, 22)) or math.clamp(math.min(w, h) * 0.28, 4, 32)
    local cs = {
        {x1, y1, x1 + cl, y1}, {x1, y1, x1, y1 + cl}, {x2, y1, x2 - cl, y1}, {x2, y1, x2, y1 + cl},
        {x1, y2, x1 + cl, y2}, {x1, y2, x1, y2 - cl}, {x2, y2, x2 - cl, y2}, {x2, y2, x2, y2 - cl},
    }
    for i, l in ipairs(x.Corner) do
        l.Visible = cornerOn
        if cornerOn then l.From = Vector2.new(cs[i][1], cs[i][2]) l.To = Vector2.new(cs[i][3], cs[i][4]) l.Color = bcol l.Thickness = th + 0.5 end
    end
    d.Fill.Visible = cfg.Fill or (pulse > 0 and thr >= 2)
    if d.Fill.Visible then d.Fill.Position = Vector2.new(x1, y1) d.Fill.Size = Vector2.new(w, h) d.Fill.Color = col d.Fill.Transparency = cfg.Fill and (cfg.FillAlpha or 0.25) or (0.08 + 0.22 * pulse) end

    local cardStyle = cfg.CardStyle or cfg.Style or "Modern"
    if not X.CARD_STYLE_SET[cardStyle] then cardStyle = "Modern" end
    if plain then cardStyle = "Biasa" end
    for _, t in ipairs(x.Lines) do t.Visible = false end
    x.CardBg.Visible = false x.CardBar.Visible = false x.Lead.Visible = false
    x.CardBorder.Visible = false x.NameBg.Visible = false x.InfoBg.Visible = false x.ToolBg.Visible = false
    if x.Hdr then x.Hdr.Visible = false x.Dia.Visible = false end
    if x.Lead2 then x.Lead2.Visible = false end
    if x.Div then x.Div.Visible = false end
    if cardStyle ~= "Biasa" and cardStyle ~= "Modern" and cardStyle ~= "Holo" and cardStyle ~= "Neon" then X.ensureCC(x) end
    if x.CCard then
        for _, l in ipairs(x.CCard) do l.Visible = false end
        for _, l in ipairs(x.CTick) do l.Visible = false end
        x.CScan.Visible = false x.CDot.Visible = false
    end
    x._placed = false x.cardHasDistance = false

    --// warna kartu SELALU dari tema (tidak ada accent/card color terpisah)
    local cardC = C.Card or G.CardColor or Color3.fromRGB(10, 17, 32)
    local cardA = G.CardAlpha or 0.92
    local cardT = 1 - math.clamp(cardA, 0.05, 1) -- slider Opacity: 1 = pekat
    x.CardBg.Color = cardC x.NameBg.Color = cardC x.InfoBg.Color = cardC x.ToolBg.Color = cardC
    x.CardBorder.Filled = false -- Military memakai bar terisi; reset tiap frame
    x.NameBg.Transparency = math.min(0.95, cardT + 0.06)
    x.InfoBg.Transparency = x.NameBg.Transparency x.ToolBg.Transparency = x.NameBg.Transparency

    local useCard = cfg.Name and ex.name and cfg.Card and not plain and cardStyle ~= "Biasa"
    d.Name.Visible = cfg.Name and not useCard
    if useCard then X.frameDrawn = (X.frameDrawn or 0) + 1 end

    --// DENSITY & INFORMATION PRIORITY
    --// urutan: Player Name > Health > Distance > Status tambahan
    local mode = M.EspMode or "Balanced"
    local densLvl = 3
    if M.EspDetail ~= false then
        if dist > 230 then densLvl = 1 elseif dist > 115 then densLvl = 2 end
    end
    if mode == "Minimal" then densLvl = math.min(densLvl, 1)
    elseif mode == "Balanced" then densLvl = math.min(densLvl, 2) end
    if M.EspCompact then densLvl = math.min(densLvl, 1) end
    if M.EspSmart ~= false then
        local loadNow = X.espLoad or 0
        local cap = math.max(3, math.floor((tonumber(M.EspDensity) or 65) * 0.30))
        if loadNow > cap then densLvl = 1
        elseif loadNow > cap * 0.65 then densLvl = math.min(densLvl, 2) end
        local maxCards = tonumber(M.EspMaxCards) or 0
        if maxCards > 0 and loadNow > maxCards then densLvl = 1 end
    end

    if useCard then
        local newLayout = cardStyle ~= "Holo" and cardStyle ~= "Neon" and cardStyle ~= "Modern"
        local baseTs = ts
        if M.EspCompact or cardStyle == "Compact" then baseTs = math.max(8, ts - 2) end
        local maxRows = densLvl >= 3 and 4 or (densLvl >= 2 and 3 or 1)
        if cardStyle == "Compact" then maxRows = math.min(maxRows, 2)
        elseif cardStyle == "Minimal" then maxRows = math.min(maxRows, 3) end
        local cardDim = Color3.fromRGB(176, 190, 210)
        local rows = {{X.cut(ex.name, densLvl >= 2 and 30 or 18), Color3.new(1, 1, 1), baseTs + (newLayout and 0 or 1)}}
        local seen = {[rows[1][1]] = true}
        if densLvl >= 2 and ex.sub then
            local stxt = X.cut(ex.sub, 38)
            rows[#rows + 1] = {stxt, ex.subCol or cardDim, math.max(8, baseTs - 2)}
            seen[stxt] = true
        end
        if cardStyle == "Medical" and hum and cfg.Health then
            local hp = math.floor(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) * 100)
            rows[#rows + 1] = {string.format("HP %d%%", hp), C.Accent, math.max(8, baseTs - 1)}
        end
        local maxLn = densLvl >= 3 and (dist > 140 and 2 or 4) or (densLvl >= 2 and 1 or 0)
        --// prioritas: Name > Health (bar) > Distance > Status tambahan
        if cfg.Distance and newLayout then
            local dtxt = math.floor(dist) .. "m"
            if cfg.Speed ~= false and densLvl >= 2 and ex.speedText then dtxt = dtxt .. " | " .. ex.speedText end
            rows[#rows + 1] = {dtxt, ex.speedOver and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(170, 185, 205), math.max(8, baseTs - 2)}
            x.cardHasDistance = true
        end
        for li, ln in ipairs(ex.lines or {}) do
            if #rows >= maxRows + 2 or li > maxLn then break end
            local txt = X.cut(ln[1], 38)
            if not seen[txt] then
                seen[txt] = true
                rows[#rows + 1] = {txt, ln[2] or cardDim, math.max(8, baseTs - 1)}
            end
        end
        if x.cardHasDistance then
            local maxTotal = (cardStyle == "Compact" and 3) or (cardStyle == "Minimal" and 4) or #x.Lines
            while #rows > maxTotal do table.remove(rows) end -- buang status sekunder paling akhir, jarak tetap
        end
        while #rows > #x.Lines do table.remove(rows) end
        local nrows = #rows
        local maxW, total = 0, 4
        for i = 1, nrows do
            local r, t = rows[i], x.Lines[i]
            t.Color = r[2]
            local wb, wt = X.measure(d, "card" .. i, t, r[1], r[3])
            r.wt = wt
            if wb > maxW then maxW = wb end
            total = total + r[3] + 1
        end
        local hpOn = (cfg.Health and hum) and true or false
        local hpSpace = hpOn and 5 or 0
        x.Lead.Visible = false

        if cardStyle == "Holo" then
            -- HOLO lama: panel di samping kotak + garis penghubung + strip aksen
            local cw = math.max(maxW + 22, 116)
            local px, side = x2 + 18, 1
            if px + cw > vp.X - 4 then px, side = x1 - 18 - cw, -1 end
            local top = math.clamp(y1, 2, math.max(2, vp.Y - total - 6))
            local nx, ny = X.placeCard(d, px, top, cw, total + 4)
            px, top = nx, ny
            x._placed = true
            x.CardBg.Position = Vector2.new(px, top) x.CardBg.Size = Vector2.new(cw, total + 4) x.CardBg.Transparency = cardT x.CardBg.Visible = true
            x.CardBorder.Position = Vector2.new(px, top) x.CardBorder.Size = Vector2.new(cw, total + 4) x.CardBorder.Color = bcol x.CardBorder.Transparency = 0.85 x.CardBorder.Visible = true
            x.CardBar.Position = Vector2.new(px, top) x.CardBar.Size = Vector2.new(cw, 2) x.CardBar.Color = bcol x.CardBar.Visible = true
            x.Lead.From = Vector2.new(side == 1 and x2 or x1, math.clamp(y1 + 10, top + 2, top + total))
            x.Lead.To = Vector2.new(side == 1 and px or px + cw, math.clamp(y1 + 10, top + 2, top + total))
            x.Lead.Color = bcol x.Lead.Transparency = 0.8 x.Lead.Thickness = 1 x.Lead.Visible = true
            local yy = top + 5
            for i = 1, nrows do
                local t = x.Lines[i]
                t.Position = Vector2.new(px + 9, yy) t.Visible = true
                yy = yy + rows[i][3] + 1
                if i == 1 and nrows > 1 and x.Div then
                    x.Div.From = Vector2.new(px + 8, yy + 1) x.Div.To = Vector2.new(px + cw - 6, yy + 1) x.Div.Color = C.Accent x.Div.Transparency = 0.7 x.Div.Thickness = 1 x.Div.Visible = true
                    yy = yy + 3
                end
            end
            x.CardBg.Size = Vector2.new(cw, yy - top + 2) x.CardBorder.Size = x.CardBg.Size
        elseif cardStyle == "Neon" and x.Hdr and x.Lead2 and nrows >= 1 then
            -- NEON lama: callout diagonal + chip nama miring
            local nameW = rows[1].wt or 40
            local hh = rows[1][3] + 5
            local tagW = math.max(maxW + 16, nameW + 30)
            local dirx, ax = 1, x2
            if x2 + 18 + tagW > vp.X - 4 then dirx, ax = -1, x1 end
            local ly = math.max(hh + 6, y1 - 16)
            local sx = ax + dirx * 18
            local ex2 = sx + dirx * tagW
            local left = math.min(sx, ex2)
            local hpH = hpOn and 9 or 0
            local nl, nly = X.placeCard(d, left, ly, tagW, total + hpH + 4)
            local ox, oy = nl - left, nly - ly
            left, ly = nl, nly
            sx, ex2 = sx + ox, ex2 + ox
            x._placed = true
            x.Lead.From = Vector2.new(ax, y1) x.Lead.To = Vector2.new(sx, ly) x.Lead.Color = bcol x.Lead.Transparency = 0.95 x.Lead.Thickness = 1.5 x.Lead.Visible = true
            x.Lead2.From = Vector2.new(sx, ly) x.Lead2.To = Vector2.new(ex2, ly) x.Lead2.Color = bcol x.Lead2.Transparency = 0.95 x.Lead2.Thickness = 1.5 x.Lead2.Visible = true
            local cwid = nameW + 18
            local chipL = dirx == 1 and sx or (sx - cwid)
            x.Hdr.PointA = Vector2.new(chipL, ly - hh) x.Hdr.PointB = Vector2.new(chipL + cwid, ly - hh)
            x.Hdr.PointC = Vector2.new(chipL + cwid, ly - 1) x.Hdr.PointD = Vector2.new(chipL, ly - 1)
            x.Hdr.Color = bcol x.Hdr.Transparency = 1 x.Hdr.Visible = true
            x.Lines[1].Color = Color3.fromRGB(10, 10, 14)
            x.Lines[1].Position = Vector2.new(chipL + 9, ly - hh + 2) x.Lines[1].Visible = true
            if hpH > 0 then x.hpUnder = {x = left, y = ly + 5, w = tagW} end
            if nrows > 1 then
                local bodyH = total - 4 - rows[1][3] - 1 + 4 + hpH
                x.CardBg.Position = Vector2.new(left, ly + 2) x.CardBg.Size = Vector2.new(tagW, bodyH) x.CardBg.Transparency = cardT x.CardBg.Visible = true
                x.CardBar.Position = Vector2.new(dirx == 1 and left or (left + tagW - 2), ly + 2) x.CardBar.Size = Vector2.new(2, bodyH) x.CardBar.Color = bcol x.CardBar.Visible = true
                local yy = ly + 5 + hpH
                for i = 2, nrows do
                    local t = x.Lines[i]
                    t.Position = Vector2.new(left + 9, yy) t.Visible = true
                    yy = yy + rows[i][3] + 1
                end
            end
            x.Dia.PointA = Vector2.new(ax, y1 - 4) x.Dia.PointB = Vector2.new(ax + 4, y1) x.Dia.PointC = Vector2.new(ax, y1 + 4) x.Dia.PointD = Vector2.new(ax - 4, y1)
            x.Dia.Color = bcol x.Dia.Transparency = 1 x.Dia.Visible = true
        else
            --// ================= 10 DESAIN KARTU BARU + MODERN =================
            if cardStyle == "Modern" then
                local cw = math.max(maxW + 22, 116)
                local left = math.clamp(x1, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 5 - total)
                local cardH = total + hpSpace + 2
                local nx, ny = X.placeCard(d, left, top, cw, cardH)
                left, top = nx, ny
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = cardT x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Accent x.CardBorder.Transparency = 0.55 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(3, cardH) x.CardBar.Color = bcol x.CardBar.Visible = true
                local yy = top + 2
                for i = 1, nrows do
                    local t = x.Lines[i]
                    t.Position = Vector2.new(left + 9, yy) t.Visible = true
                    yy = yy + rows[i][3] + 1
                    if i == 1 and nrows > 1 then
                        if x.Div then
                            x.Div.From = Vector2.new(left + 8, yy + 1) x.Div.To = Vector2.new(left + cw - 6, yy + 1)
                            x.Div.Color = C.Accent x.Div.Transparency = 0.7 x.Div.Thickness = 1 x.Div.Visible = true
                        end
                        yy = yy + 3
                    end
                end
                if hpOn then x.hpUnder = {x = left + 8, y = top + cardH - 4, w = cw - 16} end

            elseif cardStyle == "Minimal" then
                local cw = math.max(maxW + 14, 64)
                local cardH = total + hpSpace + 2
                local left = math.clamp(cx - cw / 2, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 6 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.min(0.94, cardT + 0.10) x.CardBg.Visible = true
                x.CardBar.Position = Vector2.new(left, top + cardH - 1) x.CardBar.Size = Vector2.new(cw, 1) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.5 x.CardBar.Visible = true
                X.cardRows(x, rows, nrows, left, top + 3, 7, true)
                if hpOn then x.hpUnder = {x = left + 5, y = top + cardH - 4, w = cw - 10} end

            elseif cardStyle == "Glass" then
                local cw = math.max(maxW + 28, 108)
                local cardH = total + hpSpace + 6
                local left = math.clamp(x1, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 7 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.max(0.18, cardT - 0.10) x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Accent x.CardBorder.Transparency = 0.45 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left + 1, top) x.CardBar.Size = Vector2.new(cw - 2, 2) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.25 x.CardBar.Visible = true
                for i = 1, 3 do
                    local l = x.CTick[i]
                    l.From = Vector2.new(left + cw - 10 - i * 3, top + 3) l.To = Vector2.new(left + cw - 8 - i * 3, top + 3)
                    l.Color = C.Accent l.Transparency = 0.45 l.Thickness = 1 l.Visible = true
                end
                local yy = X.cardRows(x, rows, nrows, left, top + 4, 10, true)
                if x.Div and nrows > 1 then
                    local dy = top + 4 + rows[1][3] + 2
                    x.Div.From = Vector2.new(left + 9, dy) x.Div.To = Vector2.new(left + cw - 9, dy)
                    x.Div.Color = C.Accent x.Div.Transparency = 0.72 x.Div.Thickness = 1 x.Div.Visible = true
                end
                if hpOn then x.hpUnder = {x = left + 7, y = top + cardH - 4, w = cw - 14} end

            elseif cardStyle == "Tactical" then
                local cw = math.max(maxW + 34, 132)
                local px = x2 + 14
                if px + cw > vp.X - 4 then px = x1 - 14 - cw end
                local left = math.clamp(px, 4, math.max(4, vp.X - cw - 4))
                local cardH = total + hpSpace + 8
                local top = math.clamp(y1, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.max(0.05, cardT - 0.04) x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Border x.CardBorder.Transparency = 0.5 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(3, cardH) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.1 x.CardBar.Visible = true
                X.cardBrackets(x, left, top, cw, cardH, 10, C.Accent, 1.5, 0.15)
                local yy = X.cardRows(x, rows, nrows, left, top + 5, 11, true)
                if x.Div and nrows > 1 then
                    local dy = top + 5 + rows[1][3] + 2
                    x.Div.From = Vector2.new(left + 10, dy) x.Div.To = Vector2.new(left + cw - 10, dy)
                    x.Div.Color = C.Accent x.Div.Transparency = 0.55 x.Div.Thickness = 1 x.Div.Visible = true
                end
                for i = 1, 3 do
                    local l = x.CTick[i]
                    local ty = top + 7 + (cardH - 16) * (i / 4)
                    l.From = Vector2.new(left + cw - 7, ty) l.To = Vector2.new(left + cw - (i % 2 == 0 and 3 or 4), ty)
                    l.Color = C.Accent l.Transparency = 0.55 l.Thickness = 1 l.Visible = true
                end
                if hpOn then x.hpUnder = {x = left + 9, y = top + cardH - 4, w = cw - 18} end

            elseif cardStyle == "Cyber" then
                local cw = math.max(maxW + 30, 126)
                local px = x2 + 16
                if px + cw > vp.X - 4 then px = x1 - 16 - cw end
                local left = math.clamp(px, 4, math.max(4, vp.X - cw - 4))
                local cardH = total + hpSpace + 8
                local top = math.clamp(y1, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.max(0.06, cardT - 0.02) x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Accent x.CardBorder.Transparency = 0.62 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(cw, 2) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.25 x.CardBar.Visible = true
                X.cardBrackets(x, left, top, cw, cardH, 8, C.Accent, 1, 0.1)
                x.CDot.Position = Vector2.new(left + 7, top + 7) x.CDot.Radius = 2 x.CDot.Color = C.Accent x.CDot.Transparency = 0.15 x.CDot.Visible = true
                x.CScan.From = Vector2.new(left + 6, top + cardH * 0.68) x.CScan.To = Vector2.new(left + cw - 6, top + cardH * 0.68)
                x.CScan.Color = C.Accent x.CScan.Transparency = 0.78 x.CScan.Thickness = 1 x.CScan.Visible = true
                for i = 1, 4 do
                    local l = x.CTick[i]
                    local ty = top + 8 + i * 4
                    l.From = Vector2.new(left + cw - 6, ty) l.To = Vector2.new(left + cw - (i % 2 == 0 and 8 or 10), ty)
                    l.Color = C.Accent l.Transparency = 0.35 l.Thickness = 1 l.Visible = true
                end
                X.cardRows(x, rows, nrows, left, top + 6, 13, true)
                if hpOn then x.hpUnder = {x = left + 8, y = top + cardH - 4, w = cw - 16} end

            elseif cardStyle == "Compact" then
                local cw = math.max(maxW + 10, 50)
                local cardH = total + (hpOn and 4 or 1)
                local left = math.clamp(cx - cw / 2, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 4 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.min(0.92, cardT + 0.05) x.CardBg.Visible = true
                x.CardBar.Position = Vector2.new(left, top + cardH - 1) x.CardBar.Size = Vector2.new(cw, 1) x.CardBar.Color = bcol x.CardBar.Transparency = 0.2 x.CardBar.Visible = true
                X.cardRows(x, rows, nrows, left, top + 2, 5, false)
                if hpOn then x.hpUnder = {x = left + 4, y = top + cardH - 3, w = cw - 8} end

            elseif cardStyle == "Medical" then
                local cw = math.max(maxW + 42, 142)
                local px = x2 + 16
                if px + cw > vp.X - 4 then px = x1 - 16 - cw end
                local left = math.clamp(px, 4, math.max(4, vp.X - cw - 4))
                local cardH = total + hpSpace + 10
                local top = math.clamp(y1, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.max(0.05, cardT - 0.06) x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Accent x.CardBorder.Transparency = 0.5 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(3, cardH) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.1 x.CardBar.Visible = true
                local cxm, cym = left + 13, top + 11
                x.CTick[1].From = Vector2.new(cxm, cym - 5) x.CTick[1].To = Vector2.new(cxm, cym + 5)
                x.CTick[2].From = Vector2.new(cxm - 5, cym) x.CTick[2].To = Vector2.new(cxm + 5, cym)
                for i = 1, 2 do
                    x.CTick[i].Color = C.Accent x.CTick[i].Thickness = 1.5 x.CTick[i].Transparency = 0.05 x.CTick[i].Visible = true
                end
                local yy = X.cardRows(x, rows, nrows, left, top + 5, 25, true)
                if x.Div and nrows > 1 then
                    local dy = top + 5 + rows[1][3] + 2
                    x.Div.From = Vector2.new(left + 23, dy) x.Div.To = Vector2.new(left + cw - 10, dy)
                    x.Div.Color = C.Accent x.Div.Transparency = 0.6 x.Div.Thickness = 1 x.Div.Visible = true
                end
                if hpOn then x.hpUnder = {x = left + 9, y = top + cardH - 5, w = cw - 18} end

            elseif cardStyle == "Nameplate" then
                local cw = math.max(maxW + 12, 60)
                local cardH = total + hpSpace + 2
                local left = math.clamp(cx - cw / 2, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 5 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.min(0.92, cardT + 0.16) x.CardBg.Visible = true
                x.CardBar.Position = Vector2.new(left + 4, top + rows[1][3] + 2) x.CardBar.Size = Vector2.new(math.max(8, cw - 8), 1) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.35 x.CardBar.Visible = true
                x.CDot.Position = Vector2.new(left + 4, top + 6) x.CDot.Radius = 1.5 x.CDot.Color = C.Accent x.CDot.Transparency = 0.3 x.CDot.Visible = true
                X.cardRows(x, rows, nrows, left, top + 2, 8, false)
                if hpOn then x.hpUnder = {x = left + 5, y = top + cardH - 3, w = cw - 10} end

            elseif cardStyle == "Premium" then
                local cw = math.max(maxW + 32, 150)
                local left = math.clamp(x1, 4, math.max(4, vp.X - cw - 4))
                local cardH = total + hpSpace + 12
                local top = math.max(2, y1 - 8 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.max(0.04, cardT - 0.05) x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Accent x.CardBorder.Transparency = 0.35 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(cw, 2) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.05 x.CardBar.Visible = true
                X.cardBrackets(x, left, top, cw, cardH, 12, C.Accent, 1.5, 0.25)
                X.cardRows(x, rows, nrows, left, top + 6, 12, true)
                if x.Div and nrows > 1 then
                    local dy = top + 6 + rows[1][3] + 2
                    x.Div.From = Vector2.new(left + 11, dy) x.Div.To = Vector2.new(left + cw - 11, dy)
                    x.Div.Color = C.Accent x.Div.Transparency = 0.5 x.Div.Thickness = 1 x.Div.Visible = true
                end
                if x.Lead2 and nrows > 2 then
                    local dy = top + cardH - hpSpace - 8
                    x.Lead2.From = Vector2.new(left + 11, dy) x.Lead2.To = Vector2.new(left + cw - 11, dy)
                    x.Lead2.Color = C.Border x.Lead2.Transparency = 0.55 x.Lead2.Thickness = 1 x.Lead2.Visible = true
                end
                for i = 1, 2 do
                    local l = x.CTick[i]
                    local ty = top + 8 + i * 5
                    l.From = Vector2.new(left + cw - 9, ty) l.To = Vector2.new(left + cw - 15, ty)
                    l.Color = C.Accent l.Transparency = 0.3 l.Thickness = 1 l.Visible = true
                end
                if hpOn then x.hpUnder = {x = left + 11, y = top + cardH - 4, w = cw - 22} end

            elseif cardStyle == "Command" then
                -- COMMAND: pita header penuh warna kelas + badan gelap di bawahnya (hierarki: nama dominan)
                local cw = math.max(maxW + 26, 140)
                local hh = rows[1][3] + 6
                local cardH = total + hpSpace + 8
                local left = math.clamp(x1, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 6 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = cardT x.CardBg.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(cw, hh) x.CardBar.Color = bcol x.CardBar.Transparency = 0.55 x.CardBar.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = bcol x.CardBorder.Transparency = 0.5 x.CardBorder.Visible = true
                X.cardRows(x, rows, nrows, left, top + 3, 8, true)
                if hpOn then x.hpUnder = {x = left + 8, y = top + cardH - 4, w = cw - 16} end

            elseif cardStyle == "Military" then
                -- MILITARY: dipasang di samping, bar tebal atas-bawah + tab nomor seri
                local cw = math.max(maxW + 30, 130)
                local cardH = total + hpSpace + 10
                local px = x2 + 12
                if px + cw > vp.X - 4 then px = x1 - 12 - cw end
                local left = math.clamp(px, 4, math.max(4, vp.X - cw - 4))
                local top = math.clamp(y1, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.max(0.05, cardT - 0.05) x.CardBg.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(cw, 3) x.CardBar.Color = bcol x.CardBar.Transparency = 0 x.CardBar.Visible = true
                x.CardBorder.Position = Vector2.new(left, top + cardH - 3) x.CardBorder.Size = Vector2.new(cw, 3) x.CardBorder.Color = bcol x.CardBorder.Transparency = 0.3 x.CardBorder.Thickness = 1 x.CardBorder.Filled = true x.CardBorder.Visible = true
                X.cardBrackets(x, left, top, cw, cardH, 6, C.Dim, 1, 0.3)
                X.cardRows(x, rows, nrows, left, top + 6, 10, true)
                if hpOn then x.hpUnder = {x = left + 10, y = top + cardH - 8, w = cw - 20} end

            elseif cardStyle == "Terminal" then
                -- TERMINAL: kotak hitam tipis, garis hijau, baris seperti konsol
                local cw = math.max(maxW + 20, 120)
                local cardH = total + hpSpace + 6
                local left = math.clamp(x2 + 8, 4, math.max(4, vp.X - cw - 4))
                if left + cw > vp.X - 4 then left = math.max(4, x1 - 8 - cw) end
                local top = math.clamp(y1, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = 0.05 x.CardBg.Color = Color3.fromRGB(4, 8, 5) x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = Color3.fromRGB(70, 220, 110) x.CardBorder.Transparency = 0.45 x.CardBorder.Visible = true
                if x.Div then
                    x.Div.From = Vector2.new(left + 4, top + 3 + rows[1][3] + 2) x.Div.To = Vector2.new(left + cw - 4, top + 3 + rows[1][3] + 2)
                    x.Div.Color = Color3.fromRGB(70, 220, 110) x.Div.Transparency = 0.6 x.Div.Thickness = 1 x.Div.Visible = nrows > 1
                end
                X.cardRows(x, rows, nrows, left, top + 3, 8, true)
                if hpOn then x.hpUnder = {x = left + 8, y = top + cardH - 4, w = cw - 16} end

            elseif cardStyle == "Dashboard" then
                -- DASHBOARD: panel lebar dengan tick segmen di sisi kanan, ditaruh di bawah target
                local cw = math.max(maxW + 40, 150)
                local cardH = total + hpSpace + 8
                local left = math.clamp(cx - cw / 2, 4, math.max(4, vp.X - cw - 4))
                local top = math.clamp(y2 + 4, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = cardT x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Border x.CardBorder.Transparency = 0.5 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top + cardH - 2) x.CardBar.Size = Vector2.new(cw, 2) x.CardBar.Color = bcol x.CardBar.Transparency = 0.1 x.CardBar.Visible = true
                for i = 1, 3 do
                    local l = x.CTick[i]
                    local tx = left + cw - 8 - (i - 1) * 5
                    l.From = Vector2.new(tx, top + 6) l.To = Vector2.new(tx, top + 6 + 4 * i)
                    l.Color = bcol l.Transparency = 0.2 l.Thickness = 2 l.Visible = true
                end
                X.cardRows(x, rows, nrows, left, top + 4, 9, true)
                if hpOn then x.hpUnder = {x = left + 9, y = top + cardH - 6, w = cw - 18} end

            elseif cardStyle == "HUD" then
                -- TACTICAL HUD: tanpa isi, hanya bracket di sekeliling target + garis bawah + teks melayang
                local bw, bh = x2 - x1, y2 - y1
                X.cardBrackets(x, x1 - 4, y1 - 4, bw + 8, bh + 8, math.clamp(bw * 0.25, 6, 16), bcol, 2, 0.05)
                local cw = math.max(maxW + 10, 90)
                local left = math.clamp(x2 + 10, 4, math.max(4, vp.X - cw - 4))
                if left + cw > vp.X - 4 then left = math.max(4, x1 - 10 - cw) end
                local cardH = total + hpSpace
                local top = math.clamp(y1, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBar.Position = Vector2.new(left - 4, top) x.CardBar.Size = Vector2.new(1, cardH) x.CardBar.Color = bcol x.CardBar.Transparency = 0.2 x.CardBar.Visible = true
                X.cardRows(x, rows, nrows, left, top, 4, true)
                if hpOn then x.hpUnder = {x = left, y = top + cardH - 4, w = cw - 8} end

            elseif cardStyle == "Forensic" then
                -- FORENSIC: label bukti bernomor di bawah target, pemisah antar baris
                local cw = math.max(maxW + 26, 130)
                local cardH = total + hpSpace + 10 + nrows
                local left = math.clamp(cx - cw / 2, 4, math.max(4, vp.X - cw - 4))
                local top = math.clamp(y2 + 5, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.max(0.05, cardT - 0.02) x.CardBg.Color = Color3.fromRGB(235, 225, 190) x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = Color3.fromRGB(180, 60, 50) x.CardBorder.Transparency = 0.3 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(cw, 3) x.CardBar.Color = Color3.fromRGB(180, 60, 50) x.CardBar.Transparency = 0 x.CardBar.Visible = true
                local yy = top + 6
                for i = 1, nrows do
                    local t = x.Lines[i]
                    t.Position = Vector2.new(left + 10, yy) t.Visible = true
                    t.Color = Color3.fromRGB(30, 28, 24)
                    yy = yy + rows[i][3] + 2
                end
                if hpOn then x.hpUnder = {x = left + 10, y = top + cardH - 4, w = cw - 20} end

            elseif cardStyle == "Intelligence" then
                -- INTELLIGENCE: dosir di sisi kiri target, tab judul + tick dasar
                local cw = math.max(maxW + 28, 136)
                local cardH = total + hpSpace + 12
                local left = x1 - 10 - cw
                if left < 4 then left = x2 + 10 end
                left = math.clamp(left, 4, math.max(4, vp.X - cw - 4))
                local top = math.clamp(y1 - 10, 2, math.max(2, vp.Y - cardH - 2))
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top + 8) x.CardBg.Size = Vector2.new(cw, cardH - 8) x.CardBg.Transparency = cardT x.CardBg.Visible = true
                x.CardBorder.Position = Vector2.new(left, top + 8) x.CardBorder.Size = Vector2.new(cw, cardH - 8) x.CardBorder.Color = C.Accent x.CardBorder.Transparency = 0.5 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(math.min(48, cw * 0.4), 8) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.15 x.CardBar.Visible = true
                for i = 1, 3 do
                    local l = x.CTick[i]
                    local tx = left + 6 + (i - 1) * 8
                    l.From = Vector2.new(tx, top + cardH - 5) l.To = Vector2.new(tx + 5, top + cardH - 5)
                    l.Color = C.Accent l.Transparency = 0.4 l.Thickness = 1 l.Visible = true
                end
                X.cardRows(x, rows, nrows, left, top + 11, 9, true)
                if hpOn then x.hpUnder = {x = left + 9, y = top + cardH - 8, w = cw - 18} end

            elseif cardStyle == "Corner" then
                local cw = math.max(maxW + 22, 96)
                local cardH = total + hpSpace + 8
                local left = math.clamp(x1, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 6 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBg.Position = Vector2.new(left, top) x.CardBg.Size = Vector2.new(cw, cardH) x.CardBg.Transparency = math.min(0.9, cardT + 0.14) x.CardBg.Visible = true
                X.cardBrackets(x, left, top, cw, cardH, 14, C.Accent, 1.5, 0.1)
                x.CardBar.Position = Vector2.new(left + cw / 2 - 8, top + cardH - 1) x.CardBar.Size = Vector2.new(16, 1) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.4 x.CardBar.Visible = true
                X.cardRows(x, rows, nrows, left, top + 5, 10, true)
                if hpOn then x.hpUnder = {x = left + 9, y = top + cardH - 4, w = cw - 18} end

            else -- Outline (juga fallback desain baru)
                local cw = math.max(maxW + 22, 92)
                local cardH = total + hpSpace + 6
                local left = math.clamp(x1, 4, math.max(4, vp.X - cw - 4))
                local top = math.max(2, y1 - 6 - cardH)
                left, top = X.placeCard(d, left, top, cw, cardH)
                x._placed = true
                x.CardBorder.Position = Vector2.new(left, top) x.CardBorder.Size = Vector2.new(cw, cardH) x.CardBorder.Color = C.Accent x.CardBorder.Transparency = 0.35 x.CardBorder.Thickness = 1 x.CardBorder.Visible = true
                x.CardBar.Position = Vector2.new(left, top) x.CardBar.Size = Vector2.new(2, cardH) x.CardBar.Color = C.Accent x.CardBar.Transparency = 0.25 x.CardBar.Visible = true
                X.cardRows(x, rows, nrows, left, top + 4, 10, true)
                if hpOn then x.hpUnder = {x = left + 9, y = top + cardH - 4, w = cw - 18} end
            end
        end
    elseif cfg.Name then
        local nm = X.cut(nameText, 46)
        local nw = X.putTxt(d.Name, nm, ts, Color3.new(1, 1, 1), cx, y1 - ts - 5)
        -- label nama juga lewat Layout Engine global (anti-tumpuk + batas layar)
        local bl, bt, bw, bh = cx - nw / 2 - 4, y1 - ts - 6, nw + 8, ts + 3
        local nl, nt = X.placeCard(d, bl, bt, bw, bh)
        x._placed = true
        local ddx, ddy = nl - bl, nt - bt
        if ddx ~= 0 or ddy ~= 0 then d.Name.Position = d.Name.Position + Vector2.new(ddx, ddy) end
        if plain then
            x.NameBg.Visible = false
        else
            x.NameBg.Position = Vector2.new(nl, nt) x.NameBg.Size = Vector2.new(bw, bh) x.NameBg.Visible = true
        end
    end
    if x._placed and cardStyle ~= "Holo" and cardStyle ~= "Neon" then X.connect(x, d, x1, y1, x2, y2, bcol) end

    -- baris bawah: jarak + kecepatan, lalu senjata
    local below = y2 + 3
    local function pill(bg, obj, text, size, color)
        text = X.cut(text, 46)
        local wb = X.putTxt(obj, text, size, color, cx, below)
        if plain then
            bg.Visible = false
        else
            bg.Position = Vector2.new(cx - wb / 2 - 4, below - 1) bg.Size = Vector2.new(wb + 8, size + 3) bg.Visible = true
        end
        below = below + size + 4
    end
    local showDist = cfg.Distance and not x.cardHasDistance and densLvl >= 1
    d.Info.Visible = showDist
    if showDist then
        local txt = math.floor(dist) .. "m"
        if cfg.Speed ~= false and densLvl >= 2 and ex.speedText then txt = txt .. "  |  " .. ex.speedText end
        pill(x.InfoBg, d.Info, txt, ts - 1, ex.speedOver and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(215, 215, 225))
    end
    local wt = ex.weapon
    if not wt and cfg.Tool and isChar then
        local t = model:FindFirstChildOfClass("Tool")
        wt = t and t.Name
    end
    -- informasi sekunder hanya muncul kalau layar tidak terlalu padat
    local showTool = cfg.Tool and wt and densLvl >= 2 and not M.EspCompact or false
    d.Tool.Visible = showTool
    if showTool then
        pill(x.ToolBg, d.Tool, wt, ts - 1, ex.weaponCol or Color3.fromRGB(255, 220, 120))
    end

    -- HEALTH BAR mengikuti jenis ESP:
    --  Neon        -> horizontal tepat di bawah nama
    --  Box 3D      -> menempel di rusuk tegak paling kiri box 3D (ikut skala & perspektif)
    --  Box 2D / lainnya -> menempel di sisi kiri kotak, tinggi mengikuti kotak
    local showHp = cfg.Health and hum
    d.HpBg.Visible = showHp and true or false
    d.Hp.Visible = showHp and true or false
    d.HpText.Visible = (showHp and cfg.HealthText) and true or false
    if showHp then
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        local hcol = Color3.fromRGB(255, 40, 40):Lerp(Color3.fromRGB(60, 255, 110), pct)
        local tx, tpos
        if x.hpUnder then
            local u = x.hpUnder
            d.HpBg.Thickness = 5 d.Hp.Thickness = 3
            d.HpBg.From = Vector2.new(u.x + 8, u.y) d.HpBg.To = Vector2.new(u.x + u.w - 8, u.y)
            d.Hp.From = Vector2.new(u.x + 9, u.y) d.Hp.To = Vector2.new(u.x + 9 + (u.w - 18) * pct, u.y)
            tx, tpos = tostring(math.floor(hum.Health)), Vector2.new(u.x + u.w - 8, u.y - 5)
        else
            local ea, eb
            if cfg.Box3D and not cfg.Box2D and pts then
                local bestX
                for _, vi in ipairs({1, 2, 5, 6}) do -- 4 rusuk tegak: (bawah,atas) = (i, i+2)
                    local pa, pb = pts[vi], pts[vi + 2]
                    if pa and pb then
                        local mx = (pa.X + pb.X) / 2
                        if not bestX or mx < bestX then bestX, ea, eb = mx, pa, pb end
                    end
                end
            end
            if ea and eb then
                if ea.Y < eb.Y then ea, eb = eb, ea end -- ea = ujung bawah layar, eb = ujung atas
                local o = Vector2.new(-5, 0)
                d.HpBg.Thickness = 5 d.Hp.Thickness = 3
                d.HpBg.From = ea + o d.HpBg.To = eb + o
                d.Hp.From = ea + o d.Hp.To = ea + o + (eb - ea) * pct
                tx, tpos = tostring(math.floor(hum.Health)), eb + o
            else
                local bx = x1 - 4
                d.HpBg.Thickness = 5 d.Hp.Thickness = 3
                d.HpBg.From = Vector2.new(bx, y2 + 1.5) d.HpBg.To = Vector2.new(bx, y1 - 1.5)
                d.Hp.From = Vector2.new(bx, y2) d.Hp.To = Vector2.new(bx, y2 - h * pct)
                tx, tpos = tostring(math.floor(hum.Health)), Vector2.new(bx, y1 + h * (1 - pct))
            end
        end
        d.Hp.Color = hcol
        if cfg.HealthText and tx then
            local _, hw = X.txtW(d.HpText, tx, ts - 3)
            d.HpText.Color = Color3.new(1, 1, 1)
            if x.hpUnder then d.HpText.Position = Vector2.new(tpos.X - hw, tpos.Y - 4) else d.HpText.Position = Vector2.new(tpos.X - 5 - hw, tpos.Y - 4) end
        end
    end
    if d.rankUi then d.rankUi.Visible = false end -- badge/gambar pangkat di ESP Player dihapus (pangkat tetap tampil sebagai teks di kartu)
    d.Tracer.Visible = cfg.Tracer
    if cfg.Tracer then
        local o = G.TracerOrigin == "Top" and Vector2.new(vp.X / 2, 0) or G.TracerOrigin == "Center" and Vector2.new(vp.X / 2, vp.Y / 2) or Vector2.new(vp.X / 2, vp.Y)
        d.Tracer.From = o d.Tracer.To = Vector2.new(cx, y2) d.Tracer.Color = col d.Tracer.Thickness = th
    end
    local head = ex.head or (isChar and model:FindFirstChild("Head"))
    d.Head.Visible = false
    if head and cfg.HeadDot and isChar then
        local hp, vis = Camera:WorldToViewportPoint(head.Position)
        if vis then d.Head.Visible = true d.Head.Position = Vector2.new(hp.X, hp.Y) d.Head.Radius = math.max(2, h / 12) d.Head.Color = col d.Head.Thickness = th end
    end
    -- garis arah pandang
    x.Look.Visible = false
    if head and cfg.Look and ex.look and dist < 220 then
        local a, va = Camera:WorldToViewportPoint(head.Position)
        local b, vb = Camera:WorldToViewportPoint(head.Position + head.CFrame.LookVector * 7)
        if va and vb then x.Look.From = Vector2.new(a.X, a.Y) x.Look.To = Vector2.new(b.X, b.Y) x.Look.Color = bcol x.Look.Thickness = 1.5 x.Look.Visible = true end
    end
    if cfg.Skeleton and isChar then
        X.ensureSkel(d)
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
                    if va and vb then line.From = Vector2.new(pa.X, pa.Y) line.To = Vector2.new(pb.X, pb.Y) line.Color = bcol line.Thickness = 1 show = true end
                end
            end
            line.Visible = show
        end
    elseif d.skelOn then
        for _, l in ipairs(d.Skel) do l.Visible = false end
        d.skelOn = false
    end
    -- gaya HOLO: pemindai bergerak di dalam kotak, penunjuk segitiga ke kartu, titik tengah, dan tanda skala di sisi kanan
    if cfg.Holo then
        x.Scan.Visible = false
        x.Tri.Visible = false
        x.Dot.Position = Vector2.new(cx, (y1 + y2) / 2) x.Dot.Color = bcol x.Dot.Radius = math.clamp(h / 40, 1.5, 3) x.Dot.Visible = true
        for i, l in ipairs(x.Tick) do
            if i <= 4 then
                local ty = y1 + h * (i / 5)
                l.From = Vector2.new(x2 + 1, ty) l.To = Vector2.new(x2 + (i % 2 == 0 and 7 or 4), ty) l.Color = bcol l.Thickness = 1 l.Visible = true
            else l.Visible = false end
        end
    else
        x.Scan.Visible = false x.Tri.Visible = false x.Dot.Visible = false
        for _, l in ipairs(x.Tick) do l.Visible = false end
    end
    local chamCol = ex.cham or (cfg.Chams and col) or nil
    d.Cham.Enabled = chamCol ~= nil
    if chamCol then
        d.Cham.Adornee = model d.Cham.FillColor = chamCol d.Cham.OutlineColor = Color3.new(1, 1, 1)
        d.Cham.FillTransparency = ex.cham and (0.55 - 0.3 * pulse) or 0.5
    end
end

--// ENTITY MANAGEMENT
local function addPlayer(p) if p ~= LP and not PEnts[p] then PEnts[p] = newObj() end end
local function removePlayer(p) if PEnts[p] then destroyObj(PEnts[p]) PEnts[p] = nil end end
local function removeEnt(m) if Ents[m] then destroyObj(Ents[m].d) Ents[m] = nil end end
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
--// Folder NPC game Miami (framework sama): dikelompokkan biar label kartu tidak cuma "NPC".
for k, v in pairs({Civilians = "Civilian", StreetLife = "Street", ParkLife = "Park", HomeLife = "Home",
    RiverLife = "River", BeachRiders = "Beach", Animals = "Animal", Wildlife = "Wildlife", K9Unit = "K9 Unit"}) do
    if X.NPC_GROUP[k] == nil then X.NPC_GROUP[k] = v end
end
X.ANIMAL_AREA = {ParkLife = true, WildlifeGulls = true, RiverLife = true, Wildlife = true, Animals = true}
X.POLICE_CARS = {["Interceptor Sedan"] = true, ["Explorer PIU (2016)"] = true,
    ["Charger PPV"] = true, ["Tahoe PPV (2015)"] = true, ["Caprice PPV"] = true, ["Charger15FHP"] = true}
--// Miami Beach: unit SWAT / khusus yang tetap polisi walau belum ada DashCamUnit-nya.
for _, n in ipairs({"Explorer FPIU", "Tahoe PPV", "Durango Pursuit", "SWAT ESU", "SWAT Tahoe", "SWAT Suburban",
    "SWAT Explorer", "Bomb Squad Truck", "Armored Truck", "Bearcat", "Police Motorcycle", "Police E-Bike"}) do
    X.POLICE_CARS[n] = true
end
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
--// ===== KLASIFIKASI HEWAN (data asli DB: ReplicatedStorage.Animals/Wildlife/RiverLife) =====
--// Penanda yang dipakai (semua ada di dump game):
--//   atribut RigType="Bird" / Category="Birds" (model ReplicatedStorage.Wildlife.Birds.Bird_*)
--//   atribut Species + Variant + BoneCount + MeshAssetId (model Workspace.RiverLife.* : Frog2, Alligator2, Dragonfly2)
--//   folder induk WildlifeGulls / RiverLife / Wildlife / Animals, nama model hewan (Great_Egret, Seagull, Alligator, ...)
--// Tidak pernah memakai nama saja untuk model yang punya rig manusia (Body+Head+Legs).
X.ANIMAL_NAME_PAT = {"^bird_", "seagull", "pelican", "egret", "heron", "alligator", "frog", "toad", "turtle", "cooter",
    "softshell", "slider", "dragonfly", "doberman", "labrador", "rottweiler", "shepherd", "^k9_", "wolf"}
X.ANIMAL_FOLDER = {WildlifeGulls = true, RiverLife = true, Wildlife = true, Animals = true}
X.animalCache = setmetatable({}, {__mode = "k"})
function X.animalInfo(m)
    if m == nil then return nil end
    local c = X.animalCache[m]
    if c ~= nil then return c or nil end
    local info = false
    pcall(function()
        local rig, cat = m:GetAttribute("RigType"), m:GetAttribute("Category")
        local sp, var = m:GetAttribute("Species"), m:GetAttribute("Variant")
        local human = m:FindFirstChild("Legs") ~= nil and m:FindFirstChild("Head") ~= nil -- rig Townsperson
        local kind, src
        if (type(rig) == "string" and rig ~= "" and rig ~= "Humanoid") then kind, src = rig, "RigType"
        elseif cat == "Birds" then kind, src = "Bird", "Category"
        elseif type(sp) == "string" and sp ~= "" and not human and (m:GetAttribute("BoneCount") or m:GetAttribute("MeshAssetId")) then
            kind, src = (sp:gsub("%d+$", "")), "Species"
        end
        local nl = m.Name:lower()
        if not kind and not human then
            for _, pat in ipairs(X.ANIMAL_NAME_PAT) do
                if nl:find(pat) then kind, src = "Animal", "Name" break end
            end
        end
        if not kind and not human then
            local p = m.Parent
            while p and p ~= Workspace do
                if X.ANIMAL_FOLDER[p.Name] then kind, src = "Animal", "Folder:" .. p.Name break end
                p = p.Parent
            end
        end
        if kind then
            local label = (type(var) == "string" and var ~= "" and var) or (type(sp) == "string" and sp ~= "" and sp:gsub("%d+$", "")) or m.Name
            label = tostring(label):gsub("^Bird_", ""):gsub("_", " "):gsub("(%l)(%u)", "%1 %2")
            if X.inK9 and X.inK9(m) then kind = "K9" end
            info = {kind = kind, species = label, src = src}
        end
    end)
    X.animalCache[m] = info
    return info or nil
end
function X.npcGroup(m)
    if X.animalInfo(m) then return "Animal" end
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
--// Aktivitas NPC LAPD MDC (berbasis AnimationController, HumanoidState, SceneAnims, Duty.State, FootChase)
X.ACT = {
    {"^cuff", "CUFFED", "[#]"}, {"^uncuff", "DETAINED", "[!]"},
    {"^handsup", "DETAINED", "[!]"}, {"^kneelhandshead", "DETAINED", "[!]"}, {"^pronesurrender", "DETAINED", "[!]"}, {"^patdown", "DETAINED", "[!]"},
    {"^panicrun", "FLEEING // SUSPECT", "[>>]"}, {"^crouchrun", "FLEEING // SUSPECT", "[>>]"}, {"^cower", "FLEEING // SUSPECT", "[!]"},
    {"^duckcover", "FLEEING // SUSPECT", "[!]"}, {"^diveclear", "FLEEING // SUSPECT", "[>>]"}, {"^vault", "FLEEING // SUSPECT", "[>>]"},
    {"^pryopen", "FLEEING // SUSPECT", "[!]"}, {"^cutlock", "FLEEING // SUSPECT", "[!]"}, {"^tackle", "FLEEING // SUSPECT", "[!]"},
    {"^onehandfire", "FLEEING // SUSPECT", "[*]"}, {"^firepistol", "FLEEING // SUSPECT", "[*]"}, {"^blindfire", "FLEEING // SUSPECT", "[*]"}, {"^coverpeekfire", "FLEEING // SUSPECT", "[*]"},
    {"^stabknife", "FLEEING // SUSPECT", "[*]"},
    {"^shot", "INJURED", "[+]"}, {"^hit", "INJURED", "[+]"}, {"^down", "INJURED", "[+]"}, {"^crawl", "INJURED", "[+]"},
    {"^limp", "INJURED", "[+]"}, {"^injured", "INJURED", "[+]"}, {"^helpkneel", "INJURED", "[+]"}, {"^sithurt", "INJURED", "[+]"}, {"^callafterhit", "INJURED", "[+]"},
    {"^busker", "BUSKING", "[♪]"}, {"^beg", "BEGGING", "[$]"}, {"^sleep", "SLEEPING", "[zZ]"}, {"^sunbathe", "SLEEPING", "[zZ]"},
    {"^sit", "SITTING", "[=]"}, {"^lean", "SITTING", "[=]"}, {"^cafe", "SITTING", "[=]"}, {"^lunch", "SITTING", "[=]"}, {"^eat", "SITTING", "[=]"},
    {"^road", "WORKING", "[W]"}, {"^chalk", "WORKING", "[W]"}, {"^fuel", "WORKING", "[W]"}, {"^carscrub", "WORKING", "[W]"},
    {"^mowpush", "WORKING", "[W]"}, {"^hose", "WORKING", "[W]"}, {"^vend", "WORKING", "[W]"}, {"^watersell", "WORKING", "[W]"},
    {"^bouncer", "WORKING", "[W]"}, {"^valet", "WORKING", "[W]"}, {"^lifeguard", "WORKING", "[W]"}, {"^news", "WORKING", "[W]"},
    {"^pushcart", "WORKING", "[W]"}, {"^carry", "WORKING", "[W]"}, {"^home_", "WORKING", "[W]"}, {"^undercarwork", "WORKING", "[W]"}, {"^truckcook", "WORKING", "[W]"},
    {"^run", "RUNNING", "[>]"}, {"^jog", "RUNNING", "[>]"}, {"^sprint", "RUNNING", "[>]"},
    {"^walk", "WALKING", "[~]"},
}
--// Tambahan dari ReplicatedStorage.Civilians.SceneAnims (169 nama animasi asli). Dicek DULU sebelum pola umum.
do
    local add = {
        {"^dance", "DANCING", "[D]"}, {"^film", "FILMING", "[R]"}, {"^photo", "TAKING PHOTOS", "[R]"}, {"^takephoto", "TAKING PHOTOS", "[R]"},
        {"^newscam", "FILMING", "[R]"}, {"^news", "REPORTING", "[N]"}, {"^domino", "PLAYING DOMINOES", "[G]"}, {"^volley", "PLAYING VOLLEYBALL", "[G]"},
        {"^fish", "FISHING", "[F]"}, {"^yoga", "EXERCISING", "[E]"}, {"^tour", "SIGHTSEEING", "[S]"}, {"^petition", "PETITIONING", "[P]"},
        {"^read", "READING", "[B]"}, {"^scroll", "ON PHONE", "[T]"}, {"^leanphone", "ON PHONE", "[T]"}, {"^walkphone", "ON PHONE", "[T]"},
        {"^walkcall", "ON PHONE", "[T]"}, {"^walktext", "ON PHONE", "[T]"}, {"^cafephone", "ON PHONE", "[T]"}, {"^lunchphone", "ON PHONE", "[T]"},
        {"^canchug", "DRINKING", "[u]"}, {"^cansip", "DRINKING", "[u]"}, {"^walksip", "DRINKING", "[u]"}, {"^cafesip", "DRINKING", "[u]"},
        {"^lunchsip", "DRINKING", "[u]"}, {"^chalksip", "DRINKING", "[u]"}, {"^leancoffee", "DRINKING", "[u]"},
        {"^icecream", "EATING", "[e]"}, {"^cafeeat", "EATING", "[e]"}, {"^lunchfeed", "EATING", "[e]"}, {"^lunch", "EATING", "[e]"}, {"^eat", "EATING", "[e]"},
        {"^cafechat", "CHATTING", "[c]"}, {"^leanin", "CHATTING", "[c]"}, {"^leanshoulder", "CHATTING", "[c]"},
        {"^ridebike", "RIDING", "[r]"}, {"^ridescooter", "RIDING", "[r]"}, {"^skate", "RIDING", "[r]"}, {"^rollerblade", "RIDING", "[r]"},
        {"^clap", "CHEERING", "[!]"}, {"^pose", "POSING", "[p]"}, {"^waterjump", "BEACH ACTIVITY", "[b]"}, {"^surfcarry", "BEACH ACTIVITY", "[b]"},
        {"^mx_", "FIGHTING", "[X]"}, {"^shoo", "ARGUING", "[a]"}, {"^fistshake", "ARGUING", "[a]"}, {"^statue", "STREET PERFORMER", "[♪]"},
        {"^signspin", "WORKING", "[W]"}, {"^ladder", "WORKING", "[W]"}, {"^rake", "WORKING", "[W]"}, {"^throw", "THROWING", "[t]"},
        {"^can", "HANDLING TRASH", "[w]"}, {"^kickbin", "HANDLING TRASH", "[w]"},
    }
    for i, a in ipairs(add) do table.insert(X.ACT, 2 + i, a) end -- setelah ^cuff / ^uncuff
end
X.ACT_ICONS = {
    ["DANCING"] = "[D]", ["FILMING"] = "[R]", ["TAKING PHOTOS"] = "[R]", ["REPORTING"] = "[N]", ["PLAYING DOMINOES"] = "[G]",
    ["PLAYING VOLLEYBALL"] = "[G]", ["FISHING"] = "[F]", ["EXERCISING"] = "[E]", ["SIGHTSEEING"] = "[S]", ["PETITIONING"] = "[P]",
    ["READING"] = "[B]", ["ON PHONE"] = "[T]", ["DRINKING"] = "[u]", ["EATING"] = "[e]", ["CHATTING"] = "[c]", ["RIDING"] = "[r]",
    ["CHEERING"] = "[!]", ["POSING"] = "[p]", ["BEACH ACTIVITY"] = "[b]", ["FIGHTING"] = "[X]", ["ARGUING"] = "[a]",
    ["STREET PERFORMER"] = "[♪]", ["THROWING"] = "[t]", ["HANDLING TRASH"] = "[w]",
    ["BUSKING"] = "[♪]", ["BEGGING"] = "[$]", ["SLEEPING"] = "[zZ]", ["WALKING"] = "[~]",
    ["RUNNING"] = "[>]", ["SITTING"] = "[=]", ["WORKING"] = "[W]", ["INJURED"] = "[+]",
    ["DETAINED"] = "[!]", ["CUFFED"] = "[#]", ["TRANSPORT PENDING"] = "[T]", ["IN CUSTODY"] = "[C]",
    ["FLEEING // SUSPECT"] = "[>>]", ["UNKNOWN ACTIVITY"] = "[?]",
}
X.ACT_SKIP = {turnl90 = true, turnr90 = true, walkstart = true, walkstop = true, idle = true, default = true}
function X.activity(n)
    if not n or n == "" then return nil, nil end
    local l = n:lower()
    for _, a in ipairs(X.ACT) do
        if l:find(a[1]) then return a[2], a[3] end
    end
    return nil, nil
end
--// Pangkat / callsign pemain (dibaca dari atribut, leaderstats, Rank_Sleeve; hasil dicache 2 dtk)
X.rankCache = setmetatable({}, {__mode = "k"})
X.RANK_KEYS = {"rank", "pangkat", "grade", "callsign", "badge", "dept", "department", "division", "unit", "title", "level"}
--// ===== LAPD SMART INTELLIGENCE: RANK, INSIGNIA & PLAYER INTEL =====
X.intelCache = setmetatable({}, {__mode = "k"})
X.careerDB = {init = false, ranks = nil, insignia = nil}

function X.initCareerDB()
    if X.careerDB.init then return end
    X.careerDB.init = true
    pcall(function()
        local cf = X.RS and X.RS:FindFirstChild("Career")
        if not cf then return end
        -- Baca atribut/ValueBase jika ada (aman tanpa require() agar executor Android tidak crash)
        local ranks = {}
        for _, ch in ipairs(cf:GetDescendants()) do
            if ch:IsA("ImageLabel") and ch.Image ~= "" then
                ranks[ch.Name] = ch.Image
            end
        end
        if next(ranks) then X.careerDB.insignia = ranks end
    end)
end

function X.classifyRankTier(rankStr, isPolice)
    if not isPolice then
        return "CIVILIAN", "CIV", Color3.fromRGB(155, 172, 195), 0
    end
    local rl = tostring(rankStr or ""):lower()
    if rl == "" or rl == "unknown" then
        return "OFFICER", "[PD]", Color3.fromRGB(64, 175, 255), 1
    end
    if rl:find("chief") or rl:find("commander") or rl:find("captain") or rl:find("major") or rl:find("colonel") or rl:find("inspector") then
        local sym = (rl:find("chief") or rl:find("commander")) and "★★★" or "★★"
        return "COMMAND", sym, Color3.fromRGB(255, 210, 85), 3
    elseif rl:find("lieutenant") or rl:find("sergeant") or rl:find("sgt") or rl:find("corporal") or rl:find("cpl") or rl:find("supervisor") then
        local sym = rl:find("lieutenant") and "★" or (rl:find("sergeant") and "^^^" or "^^")
        return "SUPERVISOR", sym, Color3.fromRGB(92, 230, 240), 2
    elseif rl:find("senior") or rl:find("detective") or rl:find("trooper") or rl:find("deputy") then
        return "OFFICER", "^", Color3.fromRGB(64, 175, 255), 1
    elseif rl:find("probationary") or rl:find("cadet") or rl:find("recruit") or rl:find("trainee") then
        return "OFFICER", "•", Color3.fromRGB(105, 190, 255), 1
    end
    return "OFFICER", "^", Color3.fromRGB(64, 175, 255), 1
end

function X.lookupCareerRank(numRank, agency)
    X.initCareerDB()
    local db = X.careerDB.ranks
    if type(db) ~= "table" or not numRank then return nil, nil end
    local n = tonumber(numRank)
    if not n then return nil, nil end
    local entry = db[n] or (db.Ranks and db.Ranks[n]) or (db.Police and db.Police[n])
    if type(entry) == "table" then
        local title = entry.Name or entry.Title or entry.Rank
        local icon = entry.Image or entry.Icon or entry.Insignia
        return title, icon
    elseif type(entry) == "string" then
        return entry, nil
    end
    return nil, nil
end

--// Gambar pangkat: hanya dari sumber yang tervalidasi di database.
--//  * Rank_Sleeve di karakter memakai aset yang SAMA (127791734059526) untuk NPC, supir, staff sipil -> itu tekstur lengan generik,
--//    BUKAN pangkat -> dibuang.
--//  * Pangkat asli pemain lokal = PlayerGui.Minimap.Holder.CareerBadge.Insignia (ikon yang dipakai game sendiri).
--//  * Selain itu: tidak ada gambar (hanya teks pangkat).
X.GENERIC_SLEEVE = {["127791734059526"] = true, ["0"] = true}
function X.validRankImg(img)
    if type(img) ~= "string" or img == "" then return false end
    local id = img:match("(%d+)")
    if not id or X.GENERIC_SLEEVE[id] then return false end
    return true
end
function X.localInsignia()
    local ok, img = pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        local mm = pg and pg:FindFirstChild("Minimap")
        local lbl = mm and mm:FindFirstChild("Insignia", true)
        return lbl and lbl:IsA("ImageLabel") and lbl.Image or nil
    end)
    if ok and X.validRankImg(img) then return img end
    return nil
end
function X.resolvePlayerIntel(plr)
    local now = tick()
    local c = X.intelCache[plr]
    if c and now - c.t < 1.0 then return c.v end
    X.initCareerDB()

    local tm = X.teamOf(plr)
    local ag = plr:GetAttribute("Agency")
    local unit = plr:GetAttribute("Unit")
    local unitNo = plr:GetAttribute("UnitNo")
    local callTag = plr:GetAttribute("CallTag") or plr:GetAttribute("Callsign")
    local duty = plr:GetAttribute("DutyStatus")
    local street = plr:GetAttribute("MapStreet")
    local needHelp = plr:GetAttribute("NeedHelp") == true or plr:GetAttribute("NeedBackup") == true or duty == "NEEDS HELP"
    local motorCar = plr:GetAttribute("MotorPoolCar")
    local k9Name = plr:GetAttribute("K9Name")
    local rankAttr = plr:GetAttribute("Rank")
    local careerRankNum = plr:GetAttribute("CareerRank")
    local fhpRankNum = plr:GetAttribute("CareerFhpRank")
    local swatRankNum = plr:GetAttribute("CareerSwatRank")
    local careerTrack = plr:GetAttribute("CareerTrack")

    local ch = plr.Character
    local sleeveImg = nil
    local patchImg = nil
    local bodyCamRec = false
    if ch then
        local sl = ch:FindFirstChild("Rank_Sleeve", true)
        if sl then
            local imgLbl = sl:FindFirstChildWhichIsA("ImageLabel", true)
            if imgLbl and type(imgLbl.Image) == "string" and imgLbl.Image ~= "" and imgLbl.Image ~= "rbxassetid://0" then
                sleeveImg = imgLbl.Image
            end
        end
        local sp = ch:FindFirstChild("Swat_PatchL", true) or ch:FindFirstChild("Swat_PatchR", true)
        if sp then
            local imgLbl = sp:FindFirstChildWhichIsA("ImageLabel", true)
            if imgLbl and type(imgLbl.Image) == "string" and imgLbl.Image ~= "" and imgLbl.Image ~= "rbxassetid://0" then
                patchImg = imgLbl.Image
            end
        end
        local bc = ch:FindFirstChild("BodyCamGear")
        if bc and bc:GetAttribute("Recording") == true then bodyCamRec = true end
    end

    local isPolice = (tm.key ~= "OTHER") or (type(ag) == "string" and ag ~= "" and not ag:lower():find("fire") and not ag:lower():find("medical") and not ag:lower():find("first aid"))
        or (type(duty) == "string" and duty ~= "" and duty ~= "OFF DUTY")
        or (type(rankAttr) == "string" and rankAttr ~= "")

    local rankTitle = type(rankAttr) == "string" and rankAttr ~= "" and rankAttr or nil
    local rankImg = sleeveImg
    if not rankTitle then
        local dbTitle, dbIcon = X.lookupCareerRank(
            (tm.key == "SWAT" and swatRankNum) or (tm.key == "HWY" and fhpRankNum) or careerRankNum,
            ag
        )
        if dbTitle then rankTitle = dbTitle end
        if not rankImg and dbIcon then rankImg = dbIcon end
    end
    if not rankTitle and type(X.careerDB.insignia) == "table" and rankAttr then
        local ins = X.careerDB.insignia[rankAttr]
        if type(ins) == "string" then rankImg = rankImg or ins
        elseif type(ins) == "table" then rankImg = rankImg or ins.Image or ins.Icon end
    end
    if not rankTitle and game.CreatorType == Enum.CreatorType.Group and isPolice then
        local okR, role = pcall(plr.GetRoleInGroup, plr, game.CreatorId)
        if okR and type(role) == "string" and role ~= "" and role ~= "Guest" then
            rankTitle = role
        end
    end

    -- Format clean rank title (e.g. SeniorOfficer -> Senior Officer)
    if rankTitle then
        rankTitle = rankTitle:gsub("(%l)(%u)", "%1 %2")
    else
        rankTitle = isPolice and (careerRankNum and ("Rank #" .. tostring(careerRankNum)) or "UNKNOWN") or "CIVILIAN"
    end

    local tier, sym, tierCol, tierLvl = X.classifyRankTier(rankTitle, isPolice)
    local dept = (type(ag) == "string" and ag ~= "" and ag) or (tm.key ~= "OTHER" and tm.baseLabel) or (plr.Team and plr.Team.Name) or "CIVILIAN"
    local division = (type(unit) == "string" and unit ~= "" and unit) or (tm.key == "SWAT" and "SWAT") or (tm.key == "K9" and "K9") or (type(careerTrack) == "string" and careerTrack ~= "" and careerTrack) or (isPolice and "PATROL" or "PUBLIC")
    local unitId = nil
    if type(callTag) == "string" and callTag ~= "" then
        unitId = "#" .. callTag
    elseif unitNo and tostring(unitNo) ~= "" and tostring(unitNo) ~= "0" then
        unitId = "#" .. tostring(unitNo)
    end

    local v = {
        isPolice = isPolice,
        tier = tier,
        tierLvl = tierLvl,
        sym = sym,
        tierCol = tierCol,
        rankTitle = rankTitle,
        rankImage = (isPolice and ((plr == LP and X.localInsignia()) or (X.validRankImg(rankImg) and rankImg or nil))) or nil,
        patchImage = patchImg,
        dept = dept,
        division = division,
        unitId = unitId,
        duty = (type(duty) == "string" and duty ~= "") and duty or (isPolice and "ON DUTY" or "CIVILIAN"),
        needHelp = needHelp,
        street = (type(street) == "string" and street ~= "") and street or nil,
        motorCar = (type(motorCar) == "string" and motorCar ~= "") and motorCar or nil,
        k9Name = (type(k9Name) == "string" and k9Name ~= "") and k9Name or nil,
        bodyCamRec = bodyCamRec,
        tm = tm,
        careerRankNum = careerRankNum,
    }
    X.intelCache[plr] = {t = now, v = v}
    return v
end

function X.makeRankBadgeUI(parent, sz, intel)
    local f = make("Frame", {
        Size = UDim2.fromOffset(sz, sz),
        BackgroundColor3 = Color3.fromRGB(10, 16, 28),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, parent)
    corner(f, 5)
    local st = make("UIStroke", {Color = intel and intel.tierCol or C.Accent, Thickness = 1.3, Transparency = 0.15}, f)
    local img = make("ImageLabel", {
        Name = "Img",
        Size = UDim2.new(1, -4, 1, -4),
        Position = UDim2.fromOffset(2, 2),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Image = (intel and intel.rankImage) or "",
        Visible = (intel and intel.rankImage ~= nil) and true or false,
    }, f)
    local lbl = make("TextLabel", {
        Name = "Sym",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = (intel and intel.sym) or "?",
        Font = Enum.Font.GothamBold,
        TextSize = math.max(8, math.floor(sz * 0.42)),
        TextColor3 = (intel and intel.tierCol) or C.Accent,
        Visible = not (intel and intel.rankImage ~= nil),
    }, f)
    return f, st, img, lbl
end

function X.updateRankBadgeUI(d, cardPos, cardSize, intel, vp)
    if not gui or not gui.Parent then return end
    local sz = 20
    local ui = d.rankUi
    if not ui or not ui.Parent then
        local f, st, img, lbl = X.makeRankBadgeUI(gui, sz, intel)
        f.ZIndex = 32
        img.ZIndex = 33
        lbl.ZIndex = 33
        d.rankUi = f
        d.rankSt = st
        d.rankImg = img
        d.rankLbl = lbl
        ui = f
    end
    local px = cardPos.X - sz - 4
    if px < 4 then px = cardPos.X + cardSize.X + 4 end
    local py = math.clamp(cardPos.Y, 2, math.max(2, vp.Y - sz - 2))
    ui.Position = UDim2.fromOffset(px, py)
    d.rankSt.Color = intel.tierCol
    if intel.rankImage then
        d.rankImg.Image = intel.rankImage
        d.rankImg.Visible = true
        d.rankLbl.Visible = false
    else
        d.rankImg.Visible = false
        d.rankLbl.Text = intel.sym
        d.rankLbl.TextColor3 = intel.tierCol
        d.rankLbl.Visible = true
    end
    ui.Visible = true
end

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
    local bw, bn = 0.15, nil
    if an then
        local ok, tracks = pcall(an.GetPlayingAnimationTracks, an)
        if ok then
            for _, tr in ipairs(tracks) do
                local t = X.animTag(tr.Name) or (tr.Animation and X.animTag(tr.Animation.Name))
                if t then out = out or {} out[t] = tr.Animation and tr.Animation.Name ~= "" and tr.Animation.Name or tr.Name end
                local nm = (tr.Animation and tr.Animation.Name ~= "" and tr.Animation.Name) or tr.Name
                if nm and not X.ACT_SKIP[nm:lower()] and tr.IsPlaying and tr.WeightCurrent > bw then bw, bn = tr.WeightCurrent, nm end
            end
        end
    end
    local sceneAttr = m:GetAttribute("SceneAnim") or m:GetAttribute("Pose")
    if not bn and type(sceneAttr) == "string" and sceneAttr ~= "" and not X.ACT_SKIP[sceneAttr:lower()] then
        bn = sceneAttr
    end
    local act, icon = X.activity(bn)
    e.actRaw = bn
    e.act = act
    e.actIcon = icon
    e.anim = out or {}
end

function X.npcDutyInfo(m)
    local seed = X.seedOf and X.seedOf(m)
    if not seed then return nil end
    local d = X.miamiRS and X.miamiRS("Duty")
    local stFolder = d and d:FindFirstChild("State")
    local cfg = stFolder and stFolder:FindFirstChild(seed)
    local fc = X.miamiRS and X.miamiRS("FootChase")
    local fcLive = fc and fc:FindFirstChild("Live")
    local chaseCfg = fcLive and fcLive:FindFirstChild(seed)
    if not cfg and not chaseCfg then return nil end
    return {
        state = cfg and cfg:GetAttribute("State") or nil,
        role = cfg and cfg:GetAttribute("Role") or nil,
        pose = cfg and cfg:GetAttribute("Pose") or nil,
        by = cfg and cfg:GetAttribute("By") or nil,
        escort = cfg and cfg:GetAttribute("Escort") or nil,
        car = cfg and cfg:GetAttribute("Car") or nil,
        at = cfg and cfg:GetAttribute("At") or nil,
        kind = cfg and cfg:GetAttribute("Kind") or nil,
        say = cfg and cfg:GetAttribute("Say") or nil,
        footChase = chaseCfg ~= nil,
    }
end

function X.fmtAgo(sec)
    sec = math.max(0, math.floor(sec or 0))
    if sec < 60 then return sec .. "s ago" end
    return string.format("%dm %ds ago", math.floor(sec / 60), sec % 60)
end

--// aktivitas hewan: dari animasi yang sedang diputar (nama track) lalu kecepatan nyata
X.ANIMAL_ACT = {
    {"sleep", "SLEEPING"}, {"liedown", "LYING DOWN"}, {"liebelly", "LYING DOWN"}, {"sit", "SITTING"}, {"sniff", "SNIFFING"},
    {"bark", "BARKING"}, {"bite", "ATTACKING"}, {"attack", "ATTACKING"}, {"dig", "DIGGING"}, {"swim", "SWIMMING"},
    {"sprint", "RUNNING"}, {"run", "RUNNING"}, {"trot", "WALKING"}, {"walk", "WALKING"}, {"fly", "FLYING"},
    {"glide", "FLYING"}, {"hop", "HOPPING"}, {"jump", "HOPPING"}, {"eat", "EATING"}, {"scratch", "GROOMING"},
}
function X.classifyAnimal(m, e, hum, pos, now, ai)
    local act
    local raw = tostring(e.actRaw or "")
    local rl = raw:lower()
    if rl ~= "" then
        for _, a in ipairs(X.ANIMAL_ACT) do
            if rl:find(a[1], 1, true) then act = a[2] break end
        end
    end
    local spd = e.spd or 0
    if not act then
        if spd > 7 then act = (ai.kind == "Bird") and "FLYING" or "RUNNING"
        elseif spd > 1.2 then act = (ai.kind == "Bird") and "WALKING / HOPPING" or "WALKING"
        else act = "STANDING / IDLE" end
    end
    if e.lastAct ~= act then e.lastAct = act e.actUpdatedAt = now end
    e.actUpdatedAt = e.actUpdatedAt or now
    local street = e.street
    if not street or (now - (e.streetT or 0)) > 1.5 then
        e.streetT = now
        street = (X.nearLandmark and X.nearLandmark(pos, 260)) or "CITY STREET"
        e.street = street
    end
    return {
        entClass = ai.kind == "K9" and "ANIMAL // K9 UNIT" or "ANIMAL // " .. string.upper(ai.kind),
        badge = "[ANI]", act = act, icon = "[a]", status = string.upper(ai.species) .. " // " .. act,
        unit = nil, detention = nil, street = street,
        behavior = raw ~= "" and raw or "NONE", updated = X.fmtAgo(now - e.actUpdatedAt),
        isOfficer = false, isSuspect = false, isCuffed = false, isDetained = false, isFleeing = false,
        isInjured = false, isTransportPending = false, isInCustody = false,
        isAnimal = true, species = ai.species, animalKind = ai.kind, source = ai.src,
    }
end

--// ada van transport (Service=transport / Prisoner Transport) dalam 120 stud? cache 2 dtk
function X.transportNear(pos, rad)
    local now = tick()
    if now - (X.tvT or 0) > 2 then
        X.tvT = now
        local list = {}
        for cm, ce in pairs(Ents) do
            if ce.kind == "Car" and cm.Parent then
                local nl = cm.Name:lower()
                local dn = tostring(cm:GetAttribute("DisplayName") or cm:GetAttribute("CivModel") or ""):lower()
                if cm:GetAttribute("Service") == "transport" or nl:find("transport van", 1, true) or dn:find("prisoner transport", 1, true) then
                    local rr = ce.ref or cm.PrimaryPart
                    if rr then list[#list + 1] = {p = rr.Position, u = tostring(cm:GetAttribute("Unit") or cm.Name) .. (cm:GetAttribute("Agency") and (" (" .. tostring(cm:GetAttribute("Agency")) .. ")") or "")} end
                end
            end
        end
        X.tvList = list
    end
    for _, t in ipairs(X.tvList or {}) do
        local dd = (t.p - pos).Magnitude
        if dd < (rad or 25) then return true, dd, t.u end
    end
    return false
end
function X.transportNearest(pos)
    X.transportNear(pos, 0)
    local bd, bu
    for _, t in ipairs(X.tvList or {}) do
        local dd = (t.p - pos).Magnitude
        if not bd or dd < bd then bd, bu = dd, t.u end
    end
    return bd, bu
end
function X.classifyNPC(m, e, hum, pos, now)
    local aiInfo = X.animalInfo(m)
    if aiInfo then return X.classifyAnimal(m, e, hum, pos, now, aiInfo) end
    local duty = X.npcDutyInfo(m)
    e.dutyInfo = duty
    local tags = e.tags or {}
    local anim = e.anim or {}
    local spd = e.spd or 0
    local hState = hum and (pcall(function() return hum:GetState() end) and hum:GetState() or nil) or nil

    -- 1. Police NPC Identification (real attributes / BodyCamGear / Duty Role)
    local isOfficer = m:GetAttribute("Officer") == true
    local rank = m:GetAttribute("Rank")
    local kitRole = m:GetAttribute("KitRole")
    local agency = m:GetAttribute("Agency") or m:GetAttribute("Unit") or m:GetAttribute("Division")
    if not isOfficer then
        local bc = m:FindFirstChild("BodyCamGear")
        if bc and bc:GetAttribute("OfficerKit") == true then isOfficer = true end
    end
    local roleStr = duty and type(duty.role) == "string" and duty.role or (type(kitRole) == "string" and kitRole or nil)
    if not isOfficer and roleStr then
        local rl = roleStr:lower()
        if rl:find("jailer", 1, true) or rl:find("officer", 1, true) or rl:find("police", 1, true) or rl:find("swat", 1, true) then
            isOfficer = true
        end
    end

    -- 2. Actual State & Activity Detection (no fake position guesses)
    local dState = duty and type(duty.state) == "string" and duty.state:lower() or ""
    local dPose = duty and type(duty.pose) == "string" and duty.pose or ""
    local isCuffed = (dState == "cuffed") or m:GetAttribute("Handcuffed") == true or m:GetAttribute("Arrested") == true or anim.Cuffed ~= nil or tags.Arrest == true
    local isDetained = (dState == "handsup") or m:GetAttribute("Surrendered") == true or anim.Surrender ~= nil or tags.Surrender == true or tags.Detain == true or dPose == "KneelHandsHead" or dPose == "ProneSurrender" or dPose == "surrender"
    local isInCustody = (duty and tonumber(duty.escort) and tonumber(duty.escort) > 0) or (dState == "booked") or ((isCuffed or isDetained) and duty and duty.by ~= nil and tostring(duty.by) ~= "" and tostring(duty.by) ~= "0")
    -- STATE MACHINE: CUFFED (diborgol saja) dipisah dari TRANSPORT PENDING (menunggu angkut = ada sinyal transport: atribut/state "transport"/"booked" atau van transport di dekatnya)
    local tAttr = false
    for ak, av in pairs(m:GetAttributes()) do
        if type(ak) == "string" and av and ak:lower():find("transport", 1, true) then tAttr = true break end
    end
    local tState = dState == "booked" or dState:find("transport", 1, true) ~= nil
    local tSrc = (tAttr or tState) and "state/atribut game" or nil
    local vanNear = false
    if not tSrc and (not e.inCar) and (isCuffed or isInCustody) then
        vanNear = X.transportNear(pos, 25)
        if vanNear then tSrc = "inferensi: van transport <25 stud" end
    end
    local isTransportPending = (not e.inCar) and (isCuffed or isInCustody or tState) and tSrc ~= nil
    local isFleeing = (dState == "fleeing" or dState == "flee" or dState == "resisting")
        or (m:GetAttribute("FootChase") == true)
        or (duty and duty.footChase == true)
        or anim.Panic ~= nil or tags.Panic == true
    local isInjured = (dState == "dead" or dState == "tased" or dState == "dazzled")
        or m:GetAttribute("Downed") == true
        or anim.Shot ~= nil or anim.Hit ~= nil or anim.Down ~= nil or anim.Injured ~= nil
        or tags.Shot == true or tags.Hit == true or tags.Down == true or tags.Injured == true
        or dPose == "CallAfterHit" or dPose == "sitHurt" or dPose == "HelpKneel"
        or (hState == Enum.HumanoidStateType.Dead or hState == Enum.HumanoidStateType.FallingDown or hState == Enum.HumanoidStateType.Ragdoll)
        or (hum and hum.MaxHealth > 0 and hum.Health > 0 and hum.Health < hum.MaxHealth * 0.65)

    local act = nil
    if isTransportPending then
        act = "AWAITING TRANSPORT"
    elseif isCuffed then
        act = "CUFFED"
    elseif isInCustody then
        act = "IN CUSTODY"
    elseif isDetained then
        act = "DETAINED"
    elseif isFleeing then
        act = "FLEEING // SUSPECT"
    elseif isInjured then
        act = "INJURED"
    elseif e.act then
        act = e.act
    elseif dPose ~= "" then
        local pa = X.activity(dPose)
        act = pa or (dPose == "Sit" and "SITTING") or (dPose == "underCarWork" or dPose == "TruckCook" or dPose == "Fish") and "WORKING" or nil
    end

    if not act then
        if dState == "seated" or (hState == Enum.HumanoidStateType.Seated) or e.inCar then
            act = "SITTING"
        elseif roleStr then
            local rl = roleStr:lower()
            if rl == "crew" or rl == "dozerdriver" or rl == "roadcrew" or rl == "office" or rl:find("emt", 1, true) or rl:find("van", 1, true) then
                act = "WORKING"
            end
        end
    end

    if not act then
        if spd > 11 or (hState == Enum.HumanoidStateType.Running and spd > 11) then
            act = isFleeing and "FLEEING // SUSPECT" or "RUNNING"
        elseif spd > 2.5 or (hState == Enum.HumanoidStateType.Running and spd > 2.5) then
            act = "WALKING"
        else
            act = "UNKNOWN ACTIVITY"
        end
    end

    if e.lastAct ~= act then
        e.lastAct = act
        e.actUpdatedAt = now
    end
    e.actUpdatedAt = e.actUpdatedAt or now

    -- 3. Entity Classification & Status
    local entClass, badge, statusTxt, unitTxt, detentionTxt
    local isSuspect = isCuffed or isDetained or isInCustody or isFleeing or e.armed or (e.shootUntil and now < e.shootUntil) or tags.Attack or tags.Fight or tags.Bolo
    if isOfficer then
        entClass = "POLICE / OFFICER"
        local uParts = {}
        if type(agency) == "string" and agency ~= "" then uParts[#uParts + 1] = agency end
        if type(rank) == "string" and rank ~= "" then uParts[#uParts + 1] = rank end
        if type(kitRole) == "string" and kitRole ~= "" and kitRole ~= rank then uParts[#uParts + 1] = kitRole end
        if #uParts == 0 and roleStr then uParts[#uParts + 1] = roleStr end
        unitTxt = #uParts > 0 and table.concat(uParts, " · ") or "PATROL UNIT"
        badge = "[PD]"
        if act == "RUNNING" or act == "FLEEING // SUSPECT" then
            statusTxt = "FOOT PURSUIT / ACTIVE"
        elseif act == "WORKING" then
            statusTxt = "TRAFFIC / DUTY OPS"
        elseif act == "WALKING" then
            statusTxt = "ON FOOT PATROL"
        else
            statusTxt = "ON DUTY // STANDBY"
        end
    elseif isSuspect then
        if isInCustody then
            entClass = "SUSPECT // IN CUSTODY"
            badge = "[CUSTODY]"
            statusTxt = isTransportPending and "TRANSPORT PENDING" or "IN CUSTODY"
            detentionTxt = "ESCORT / HANDLED" .. (duty and duty.car and (" (" .. tostring(duty.car) .. ")") or "")
        elseif isCuffed then
            entClass = isTransportPending and "SUSPECT // TRANSPORT PENDING" or "SUSPECT // CUFFED"
            badge = isTransportPending and "[TRANSPORT]" or "[CUFFED]"
            statusTxt = isTransportPending and "TRANSPORT PENDING" or "CUFFED"
            detentionTxt = isTransportPending and "AWAITING TRANSPORT" or "RESTRAINED"
        elseif isDetained then
            entClass = "SUSPECT // DETAINED"
            badge = "[DETAINED]"
            statusTxt = "DETAINED // HANDS UP"
            detentionTxt = "DETAINED AT SCENE"
        elseif isFleeing then
            entClass = "SUSPECT // FLEEING"
            badge = "[SUSPECT]"
            statusTxt = (duty and duty.footChase) and "ACTIVE FOOT CHASE" or "FLEEING / EVADING"
        else
            entClass = "SUSPECT // THREAT"
            badge = "[SUSPECT]"
            statusTxt = (e.shootUntil and now < e.shootUntil) and "CODE 3 // SHOTS FIRED" or (e.armed and "ARMED THREAT" or "HOSTILE")
        end
    elseif not hum and not X.isTownsperson(m) then
        -- bukan rig orang dan bukan hewan yang dikenal: jangan dipaksa jadi CIVILIAN
        entClass = "UNKNOWN"
        badge = "[?]"
        statusTxt = "UNCLASSIFIED OBJECT"
    else
        entClass = "CIVILIAN"
        badge = "[CIV]"
        statusTxt = isInjured and "NEEDS MEDICAL AID" or "NORMAL"
    end

    local street = e.street
    if not street or (now - (e.streetT or 0)) > 1.5 then
        e.streetT = now
        street = (X.nearLandmark and X.nearLandmark(pos, 260)) or "CITY STREET"
        e.street = street
    end

    return {
        entClass = entClass,
        badge = badge,
        act = act,
        icon = X.ACT_ICONS[act] or "[?]",
        status = statusTxt,
        unit = unitTxt,
        detention = detentionTxt,
        street = street,
        behavior = e.actRaw or (dPose ~= "" and dPose) or (hState and tostring(hState.Name)) or "NONE",
        updated = X.fmtAgo(now - e.actUpdatedAt),
        isOfficer = isOfficer,
        isSuspect = isSuspect,
        isCuffed = isCuffed, transportSrc = tSrc,
        isDetained = isDetained,
        isFleeing = isFleeing,
        isInjured = isInjured,
        isTransportPending = isTransportPending,
        isInCustody = isInCustody,
    }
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
    local nl0 = m.Name:lower()
    if nl0:find("heli", 1, true) or nl0:find("air unit", 1, true) then return "Helicopter" end
    local sv = m:GetAttribute("Service")
    if type(sv) == "string" and sv ~= "" then
        local map = {ems = "EMS", fire = "Fire Rescue", tow = "Tow", tow_old = "Tow", transport = "Transport Van", call = "Service"}
        return map[sv:lower()] or (sv:sub(1, 1):upper() .. sv:sub(2))
    end
    if m.Name:find("FHP", 1, true) then return "Highway Patrol" end
    if X.POLICE_CARS[m.Name] or m:FindFirstChild("DashCamUnit") then return "Police" end
    local p = m.Parent
    if p and p.Name == "CivilianCars" then return "Civilian" end
    return "Car"
end
--// kendaraan baru/non-roda (heli, perahu, servis) tanpa daftar nama: Model dengan kursi + bukti kendaraan (VehicleSeat, atribut kendaraan, atau nama aircraft), bukan karakter
X.VEH_ATTRS = {"VehicleId", "DriverId", "Owner", "OwnerId", "Livery", "VC_Livery", "CivModel", "VehicleType", "VehicleClass", "Service"}
X.VEH_NAME = {"heli", "helicopter", "air unit", "aircraft", "boat", "jetski", "jet ski", "plane"}
function X.flexVehicle(v)
    local m = v.Parent
    for _ = 1, 4 do
        if not m or m == Workspace then return nil end
        if m:IsA("Model") then
            if m:FindFirstChildOfClass("Humanoid") or Players:GetPlayerFromCharacter(m) then return nil end
            local ok = v:IsA("VehicleSeat")
            if not ok then
                for _, a in ipairs(X.VEH_ATTRS) do if m:GetAttribute(a) ~= nil then ok = true break end end
            end
            if not ok then
                local nl = m.Name:lower()
                for _, w in ipairs(X.VEH_NAME) do if nl:find(w, 1, true) then ok = true break end end
            end
            if ok then
                local good, sz = pcall(m.GetExtentsSize, m)
                if good and sz.Magnitude > 4 and sz.Magnitude < 160 then return m end
            end
        end
        m = m.Parent
    end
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
    if not m then notify("Tidak ada kendaraan yang terdeteksi") return end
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
        Ents[m] = {kind = "NPC", hum = hum, d = newObj(), group = X.npcGroup(m)}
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
    if not e.wpnT or now - e.wpnT > 1 then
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
X.loadUI(0.30, "Menyiapkan radar & deteksi") task.wait()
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

--// ===== SWAT BREACH: baca ProximityPrompt asli game (Kick door / Break window / search spot) =====
--// Tidak mengirim remote apa pun. Cuma menandai pintu/titik yang memang punya prompt interaksi.
X.BREACH_WORDS = {"kick", "breach", "break window", "force entry", "pry", "ram"}
X.SEARCH_WORDS = {"look under", "search", "open vent", "lift rug", "check on top", "open box", "lift lid", "open closet", "open drawer", "look inside"}
function X.trackBreach(pp)
    if not (X.SWAT and (X.SWAT.Breach or X.SWAT.Search)) then return end
    local act = tostring(pp.ActionText or "")
    local al = act:lower()
    local attr = pp:GetAttributes()
    if attr.RowHidden then X.BreachSet[pp] = nil return end -- prompt baris tersembunyi (water row mobil) bukan titik breach SWAT
    local kind
    for _, w in ipairs(X.BREACH_WORDS) do if al:find(w, 1, true) then kind = "breach" break end end
    if not kind then for _, w in ipairs(X.SEARCH_WORDS) do if al:find(w, 1, true) then kind = "search" break end end end
    if not kind then X.BreachSet[pp] = nil return end
    local part = pp.Parent
    if not (part and part:IsA("BasePart")) then part = pp:FindFirstAncestorWhichIsA("BasePart") end
    if not part then X.BreachSet[pp] = nil return end
    local b = X.BreachSet[pp]
    if not b then b = {} X.BreachSet[pp] = b end
    b.kind, b.label, b.part, b.t = kind, act, part, tick()
end
local brText, brLine = {}, draw("Line", {Thickness = 1, Color = Color3.fromRGB(255, 95, 95), Transparency = 0.55, Visible = false})
for i = 1, 16 do brText[i] = draw("Text", {Center = true, Outline = true, Size = 12, Color = Color3.fromRGB(255, 95, 95), Visible = false}) end
local function drawBreach(camPos)
    local used, best, bd = 0, nil, nil
    local sw = X.SWAT
    if sw and (sw.Breach or sw.Search) then
        local arr = {}
        for pp, b in pairs(X.BreachSet) do
            if not pp:IsDescendantOf(Workspace) or not b.part or not b.part.Parent then X.BreachSet[pp] = nil
            elseif (b.kind == "breach" and sw.Breach) or (b.kind == "search" and sw.Search) then
                local d = (camPos - b.part.Position).Magnitude
                if d <= (sw.Range or 120) then arr[#arr + 1] = {b = b, d = d, pos = b.part.Position} end
            end
        end
        table.sort(arr, function(a, b) return a.d < b.d end)
        local maxn = math.min(#brText, math.floor(sw.Max or 8))
        local vp = Camera.ViewportSize
        for i = 1, math.min(#arr, maxn) do
            local it = arr[i]
            local p, on = Camera:WorldToViewportPoint(it.pos)
            if on then
                used = used + 1
                local t = brText[used]
                local tag = it.b.kind == "breach" and "[BREACH]" or "[SEARCH]"
                t.Text = tag .. " " .. X.cut(it.b.label, 18) .. "  [" .. math.floor(it.d) .. "m]"
                t.Color = it.b.kind == "breach" and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(255, 220, 90)
                t.Position = Vector2.new(math.clamp(p.X, 64, vp.X - 64), math.clamp(p.Y, 24, vp.Y - 20))
                t.Visible = true
                if not bd or it.d < bd then bd, best = it.d, t.Position end
            end
        end
    end
    for i = used + 1, #brText do brText[i].Visible = false end
    brLine.Visible = best ~= nil
    if best then
        local vp = Camera.ViewportSize
        brLine.From = Vector2.new(vp.X / 2, vp.Y - 40)
        brLine.To = best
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
        e.driver, e.driverPl = nil, nil
        if seat then
            local occ = seat.Occupant
            if occ then
                local pl = Players:GetPlayerFromCharacter(occ.Parent)
                if pl then e.driver, e.driverPl = pl.DisplayName, pl else tags.NpcDriver = true end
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
    -- Miami: BOLO disimpan di ReplicatedStorage.Bolo (atribut List), selalu bisa dibaca tanpa buka MDT
    if X.miamiBolo then
        local ok, arr = pcall(X.miamiBolo)
        if ok and arr then
            for _, e in ipairs(arr) do out[#out + 1] = (tostring(e.name) .. " " .. tostring(e.plate) .. " " .. tostring(e.reason)):lower() end
        end
    end
    boloBlob = table.concat(out, "\n")
    X.boloNorm = X.normStr(boloBlob)
    boloCount = #out
end

local function consider(v)
    if HLP.Evidence then pcall(trackEvidence, v) end
    if v:IsA("ProximityPrompt") then pcall(X.trackBreach, v) end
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
                Ents[m] = {kind = "Car", ref = seat, sub = X.carSub(m), d = newObj()}
                return
            end
        end
        if S.Car.Enabled and (v:IsA("VehicleSeat") or v:IsA("Seat")) then
            local m2 = X.flexVehicle(v)
            if m2 and not Ents[m2] then
                Ents[m2] = {kind = "Car", ref = v, sub = X.carSub(m2), d = newObj()}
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
                            if ok and okS and sz.Magnitude < 150 then Ents[m] = {kind = "Car", ref = ref, d = newObj()} else Rejected[m] = tick() end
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
        X.walk(Workspace, consider)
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
        local function add(pos, col, radScale)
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
            dd.Radius = (ds / 2) * (radScale or 1) dd.Position = c + v dd.Color = col dd.Visible = true
        end
        local myAg = tostring(LP:GetAttribute("Agency") or ""):upper()
        if S.Player.Enabled then
            for plr in pairs(PEnts) do
                local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if h then
                    local tmr = X.teamOf(plr)
                    local pAg = tostring(plr:GetAttribute("Agency") or ""):upper()
                    local isPartner = M.RadarPartner ~= false and myAg ~= "" and pAg == myAg
                    local col = isPartner and Color3.fromRGB(60, 245, 190) or (tmr.key ~= "OTHER" and tmr.col or S.Player.Color)
                    add(h.Position, col, isPartner and 1.3 or 1)
                end
            end
        end
        if M.RadarK9 ~= false then
            local k9f = Workspace:FindFirstChild("K9Units")
            if k9f then
                for _, dog in ipairs(k9f:GetChildren()) do
                    if dog:IsA("Model") and dog.Name ~= "K9_" .. LP.Name then
                        local dp = dog.PrimaryPart or dog:FindFirstChild("Body") or dog:FindFirstChildWhichIsA("BasePart")
                        if dp then
                            local kAg = tostring(dog:GetAttribute("K9Agency") or ""):upper()
                            local kCol = (myAg ~= "" and kAg == myAg) and Color3.fromRGB(255, 215, 70) or Color3.fromRGB(190, 120, 255)
                            add(dp.Position, kCol, 1.25)
                        end
                    end
                end
            end
        end
        for m, e in pairs(Ents) do
            if S[e.kind].Enabled and m.Parent then
                if e.kind == "NPC" then
                    local isCap = (e.anim and (e.anim.Cuffed or e.anim.Surrender or e.anim.Down))
                        or (e.tags and (e.tags.Arrest or e.tags.Surrender or e.tags.Down))
                        or (m:GetAttribute("Arrested") == true or m:GetAttribute("Handcuffed") == true or m:GetAttribute("Downed") == true)
                    if not (S.NPC.HideCaptured and isCap) then
                        local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Body") or m:FindFirstChildWhichIsA("BasePart")
                        if h then
                            local nc = (e.armed and S.NPC.ShowArmed) and S.NPC.ArmedColor or S.NPC.Color
                            if S.NPC.DimCaptured and isCap then nc = nc:Lerp(Color3.fromRGB(70, 78, 92), 0.7) end
                            add(h.Position, nc, 1)
                        end
                    end
                elseif e.ref and e.ref.Parent then
                    local isBolo = e.tags and (e.tags.Bolo or e.tags.Pursuit or e.tags.Stolen)
                    local isParked = m:GetAttribute("CivParked") == true
                    if not (S.Car.HideParked and isParked and e.sub ~= "Police" and not isBolo) then
                        local sp = e.ref.AssemblyLinearVelocity.Magnitude * 0.626
                        local lim = X.carLimit and X.carLimit(e)
                        local isSpeeding = M.RadarBolo ~= false and lim and sp > (lim + 2) and e.sub ~= "Police"
                        if M.RadarBolo ~= false and isBolo then
                            add(e.ref.Position, Color3.fromRGB(210, 90, 255), 1.6)
                        elseif isSpeeding then
                            add(e.ref.Position, Color3.fromRGB(255, 75, 75), 1.35)
                        elseif m:GetAttribute("VC_ELS") == true then
                            add(e.ref.Position, Color3.fromRGB(70, 210, 255), 1.3)
                        else
                            add(e.ref.Position, e.sub == "Police" and S.Car.PoliceColor or S.Car.Color, 1)
                        end
                    end
                end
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
--// HUD ringkas SWAT (squad + pintu breach terdekat), di bawah watermark, hanya saat dinas SWAT.
local swatHud = {}
for i = 1, 5 do swatHud[i] = draw("Text", {Center = true, Outline = true, Size = 12, Visible = false}) end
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

local function frame(dt)
    Camera = Workspace.CurrentCamera
    fps = fps + ((1 / math.max(dt, 0.001)) - fps) * 0.1
    X.fps = fps
    local camPos = Camera.CFrame.Position
    local rainbow = G.Rainbow and Color3.fromHSV(tick() % 5 / 5, 1, 1) or nil
    local now = tick()
    --// density / overlap: reset tiap frame, hasil frame lalu dipakai sebagai acuan
    X.frameDrawn = 0
    X.frameId = (X.frameId or 0) + 1
    X.buildN = 0
    X.refN = 0
    X.prevRects, X.frameRects = X.frameRects, {}

    local cnt = {armed = 0, shooting = 0, stolen = 0, bolo = 0, near = nil}
    local tcnt = {SWAT = 0, K9 = 0, HWY = 0, SHERIFF = 0, POLICE = 0, OTHER = 0}
    local CL = X.COL
    X.occ, X.occNew = X.occNew or {}, {}
    X.refreshCarCache(now)
    local function noteThreat(dist) if not cnt.near or dist < cnt.near then cnt.near = dist end end

    for plr, d in pairs(PEnts) do
        local okE, errE = xpcall(function()
        local ch = plr.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local cfg = S.Player
        if not (G.Enabled and cfg.Enabled and hrp and hum and hum.Health > 0) then hide(d) return end
        if G.TeamCheck and plr.Team and plr.Team == LP.Team then hide(d) return end
        local tm = X.teamOf(plr)
        tcnt[tm.key] = tcnt[tm.key] + 1
        if not X.teamShown(tm) then hide(d) return end
        local dist = (camPos - hrp.Position).Magnitude
        if dist > G.MaxDistance then hide(d) return end
        local intel = X.resolvePlayerIntel(plr)
        local col = rainbow or (intel.isPolice and (intel.tierLvl >= 2 and intel.tierCol or (G.TeamColor and tm.col or cfg.Color)) or Color3.fromRGB(165, 180, 205))
        if intel.needHelp and not rainbow then col = CL.red end
        local seatPart = hum.SeatPart
        if seatPart then
            local cm = X.entCarOf(seatPart)
            if cm and X.carMergeOk(cm) then
                local rtag = intel.isPolice and (intel.sym .. " " .. intel.rankTitle) or "CIV"
                X.occAdd(cm, (seatPart.Name == "DriveSeat" and "Driver: " or "Pass: ") .. plr.DisplayName .. " [" .. rtag .. "]", col, seatPart.Name == "DriveSeat")
                hide(d) return
            end
        end
        local clsTag = intel.isPolice and ("[" .. (intel.tierLvl >= 3 and "CMD" or (intel.tierLvl == 2 and "SUPV" or "PD")) .. "] ") or "[CIV] "
        local ex = {
            head = ch:FindFirstChild("Head"),
            look = true,
            name = clsTag .. plr.DisplayName,
            rankInfo = intel,
            threat = intel.needHelp and 2 or 0,
            arrow = intel.needHelp,
        }
        local lines = {}
        local myAg = tostring(LP:GetAttribute("Agency") or ""):upper()
        local pAg = tostring(plr:GetAttribute("Agency") or ""):upper()
        local isPartner = myAg ~= "" and pAg == myAg
        if intel.isPolice then
            local subParts = {intel.rankTitle, intel.dept}
            if intel.division and intel.division ~= intel.dept then subParts[#subParts + 1] = intel.division end
            if intel.unitId then subParts[#subParts + 1] = intel.unitId end
            if isPartner then subParts[#subParts + 1] = "PARTNER" end
            ex.sub = table.concat(subParts, " · ")
            ex.subCol = intel.tierCol
            lines[#lines + 1] = {"STATUS: " .. (intel.needHelp and "BACKUP REQUESTED!" or intel.duty), intel.needHelp and CL.red or CL.green}
        else
            ex.sub = "CIVILIAN" .. (plr.Team and (" · " .. plr.Team.Name) or "")
            ex.subCol = Color3.fromRGB(165, 180, 205)
            if plr.Name ~= plr.DisplayName then lines[#lines + 1] = {"ID: @" .. plr.Name, CL.grey} end
        end
        if seatPart then
            local cm = seatPart:FindFirstAncestorOfClass("Model")
            local cp = cm and X.plateOf(cm)
            lines[#lines + 1] = {"VEH: " .. (cm and cm.Name or "UNKNOWN") .. (cp and (" · " .. cp) or ""), CL.blue}
        elseif intel.motorCar then
            lines[#lines + 1] = {"UNIT VEH: " .. intel.motorCar, CL.grey}
        end
        local locTxt = intel.street or (X.nearLandmark and X.nearLandmark(hrp.Position, 260)) or "UNKNOWN"
        lines[#lines + 1] = {"LOC: " .. locTxt, Color3.fromRGB(155, 175, 205)}
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then
            local am, rs = tool:GetAttribute("Ammo"), tool:GetAttribute("Reserve")
            local info = am and (rs and (tostring(am) .. "/" .. tostring(rs)) or tostring(am)) or nil
            if not info then
                local ld, chg = tool:GetAttribute("Loaded"), tool:GetAttribute("Charge")
                if ld then info = "x" .. tostring(ld)
                elseif type(chg) == "number" then info = math.floor(chg * 100 + 0.5) .. "%" end
            end
            ex.weapon = tool.Name .. (info and (" " .. info) or "") .. (tool:GetAttribute("WeaponLight") == true and " [LIGHT]" or "")
        end
        local bcam = ch:FindFirstChild("BodyCamGear")
        if bcam and bcam:GetAttribute("Recording") == true then lines[#lines + 1] = {"BODYCAM REC", CL.red} end
        local v = hrp.AssemblyLinearVelocity
        local spd = Vector3.new(v.X, 0, v.Z).Magnitude
        if spd > 2 then ex.speedText = math.floor(spd * 0.626) .. "mph" end
        if cfg.VisCheck then
            if not d.visT or now - d.visT > 0.2 then d.visT = now d.vis = X.visible(camPos, hrp.Position, ch) end
            if d.vis and not rainbow then col = CL.vis end
        end
        ex.lines = lines
        render(d, cfg, ch, hrp.CFrame * CFrame.new(0, -0.2, 0), CHAR_SIZE, hum, col, dist, plr.DisplayName, true, ex)
        end, X.tbH)
        if not okE and X.logErr("ESP", errE) and (os.clock() - (X.errToastT or -99)) > 20 then
            X.errToastT = os.clock() notify("ESP error dicatat (Setelan > SALIN LOG ERROR)")
        end
    end

    local myCh, myCarM = LP.Character, X.myCar()
    if S.NPC.XhOnly ~= false then pcall(X.xhUpdate, now) end
    for m, e in pairs(Ents) do
        local okE, errE = xpcall(function()
        if not m:IsDescendantOf(Workspace) then removeEnt(m) return end
        if Camera and m:IsDescendantOf(Camera) then removeEnt(m) return end -- viewmodel / FPArm (muncul pas pegang senjata)
        if m == myCh or m == myCarM or (myCh and m:IsDescendantOf(myCh)) then hide(e.d) return end -- jangan ESP diri sendiri / mobil sendiri
        local cfg = S[e.kind]
        local d = e.d
        if not (G.Enabled and cfg.Enabled) then hide(d) return end
        if e.kind == "NPC" then
            local hum = e.hum
            if hum and not hum:IsDescendantOf(m) then hum = m:FindFirstChildOfClass("Humanoid") e.hum = hum end
            local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Torso")
                or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Body") or m:FindFirstChild("Head") or m:FindFirstChildWhichIsA("BasePart")
            if not root then hide(d) return end
            if cfg.HideDead and isDead(hum) then hide(d) return end
            local isCap = (e.anim and (e.anim.Cuffed or e.anim.Surrender or e.anim.Down))
                or (e.tags and (e.tags.Arrest or e.tags.Surrender or e.tags.Down))
                or (m:GetAttribute("Arrested") == true or m:GetAttribute("Handcuffed") == true or m:GetAttribute("Downed") == true or m:GetAttribute("Surrendered") == true)
            if cfg.HideCaptured and isCap then hide(d) return end
            local dist = (camPos - root.Position).Magnitude
            if dist > G.MaxDistance then hide(d) return end
            do -- kecepatan NPC (halus) utk status Diam/Jalan/Lari & auto aim
                local pr = e.lp
                if pr and now > pr.t then e.spd = (e.spd or 0) * 0.8 + ((root.Position - pr.p).Magnitude / (now - pr.t)) * 0.2 end
                e.lp = {p = root.Position, t = now}
            end
            if (not e.nextArm or now > e.nextArm) and X.refN < 6 then -- maks 6 NPC di-refresh per frame + waktu acak: tidak serentak lagi
                X.refN = X.refN + 1
                e.nextArm = now + 0.4 + math.random() * 0.2
                e.inCar = X.carAtPos(root.Position)
                pcall(X.readAnim, e, m)
                pcall(refreshArmed, m, e)
                pcall(refreshTags, m, e, hum)
            end
            local pname = (hum and hum.DisplayName ~= "" and hum.DisplayName) or e.pname
            if e.pname == nil then
                e.pname = false
                for k, v in pairs(m:GetAttributes()) do
                    local kl = tostring(k):lower()
                    if type(v) == "string" and v ~= "" and (kl == "displayname" or kl == "fullname" or kl == "name" or kl == "npcname") then e.pname = v break end
                end
                pname = pname or (e.pname or nil)
            end
            local mdc = X.classifyNPC(m, e, hum, root.Position, now)
            do -- ESP NPC biasa hanya muncul kalau diarahkan crosshair; armed / menembak / transporter / petugas selalu tampil
                -- NPC yang sudah diamankan (CUFFED / PENDING / custody) TIDAK ikut ESP crosshair (tetap ada di Map); status live dari klasifikasi terbaru
                local secured = (mdc.isCuffed or mdc.isInCustody or mdc.isTransportPending) and not mdc.isOfficer
                if secured then hide(d) return end
                local always = e.armed or (e.shootUntil and now < e.shootUntil) or mdc.isOfficer
                if cfg.XhOnly ~= false and not always and not (X.xhSet and X.xhSet[m]) then hide(d) return end
            end
            local nm = X.npcId(m, e, pname)
            if mdc.isAnimal then nm = mdc.species end
            local col = rainbow or cfg.Color
            local t = e.tags or {}
            local parts, lines = {}, {}
            local function B(text, c) parts[#parts + 1] = text lines[#lines + 1] = {text, c} end
            local shooting = e.shootUntil and now < e.shootUntil
            local threat = 0
            if mdc.isOfficer then
                col = rainbow or Color3.fromRGB(64, 175, 255)
            elseif cfg.ShowArmed and shooting then
                B("STATUS: CODE 3 // SHOTS FIRED", CL.red) threat = 2 col = CL.red
            elseif cfg.ShowArmed and (t.Attack or e.armed) then
                B("STATUS: " .. (e.armed and "ARMED THREAT" or "HOSTILE"), CL.orange) threat = math.max(threat, 1) col = cfg.ArmedColor
            elseif mdc.isFleeing then
                B("STATUS: " .. mdc.status, CL.red) threat = math.max(threat, 1) col = CL.red
            elseif mdc.isInCustody or mdc.isCuffed then
                B("STATUS: " .. mdc.status, CL.blue) col = CL.blue
            elseif mdc.isDetained then
                B("STATUS: " .. mdc.status, CL.yellow) col = CL.yellow
            elseif mdc.isInjured then
                B("STATUS: " .. mdc.status, CL.pink) col = Color3.fromRGB(255, 120, 120)
            elseif HLP.Tags and t.Bolo then
                B("STATUS: FELONY BOLO", CL.purple) threat = math.max(threat, 2) col = CL.purple
            else
                B("STATUS: " .. mdc.status, mdc.isOfficer and Color3.fromRGB(95, 200, 255) or CL.green)
            end
            if mdc.isOfficer and mdc.unit then
                lines[#lines + 1] = {"UNIT: " .. mdc.unit, Color3.fromRGB(115, 215, 255)}
            elseif mdc.detention then
                lines[#lines + 1] = {"DETENTION: " .. mdc.detention, CL.yellow}
            elseif mdc.behavior ~= "NONE" then
                lines[#lines + 1] = {"BEHAVIOR: " .. mdc.behavior, CL.grey}
            end
            if mdc.isTransportPending and not mdc.isInCustody then
                lines[#lines + 1] = {"TRANSPORT PENDING", CL.yellow}
            end
            lines[#lines + 1] = {"UPD: " .. mdc.updated .. " | " .. mdc.street, Color3.fromRGB(145, 165, 195)}

            if e.inCar and X.carMergeOk(e.inCar) then
                local cs = e.inCar:FindFirstChild("DriveSeat")
                local drv = cs and (root.Position - cs.Position).Magnitude < 3.5
                X.occAdd(e.inCar, mdc.badge .. " " .. (drv and "Driver" or "Passenger") .. " (" .. mdc.act .. ")", col, drv)
                hide(d) return
            end
            local flat = mdc.badge .. " " .. nm .. " · " .. mdc.icon .. " " .. mdc.act .. " | " .. mdc.street
            if HLP.ShowRaw and e.raw and e.raw[1] then flat = flat .. " {" .. e.raw[1] .. "}" end
            while #lines > 4 do table.remove(lines) end
            if cfg.DimCaptured and isCap and not rainbow then col = col:Lerp(Color3.fromRGB(70, 78, 92), 0.68) end
            if rainbow then col = rainbow end
            local ex = {
                name = mdc.badge .. " " .. nm,
                lines = lines,
                threat = threat,
                arrow = threat >= 1 and cfg.ShowArmed,
                sub = mdc.entClass .. " · " .. mdc.icon .. " " .. mdc.act,
                subCol = mdc.isOfficer and Color3.fromRGB(100, 205, 255) or (mdc.isFleeing and CL.red or (threat >= 1 and col or Color3.fromRGB(205, 220, 240))),
                speedText = mdc.street .. (hum and (" · HP " .. math.floor(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) * 100) .. "%") or ""),
                head = m:FindFirstChild("Head"),
            }
            if cfg.ShowArmed and e.armed then
                ex.weapon = e.weaponName or "Armed"
                ex.weaponCol = shooting and CL.red or CL.orange
                if cfg.ArmedChams then ex.cham = (shooting or t.Attack) and CL.red or cfg.ArmedColor end
                cnt.armed = cnt.armed + 1 noteThreat(dist)
            end
            if shooting then cnt.shooting = cnt.shooting + 1 end
            if t.Bolo then cnt.bolo = cnt.bolo + 1 end
            local cf, sz = npcBox(m, root)
            render(d, cfg, m, cf, sz, hum, col, dist, flat, true, ex)
        else
            local ok, cf, size = pcall(m.GetBoundingBox, m)
            if not ok then hide(d) return end
            local dist = (camPos - cf.Position).Magnitude
            if dist > G.MaxDistance then hide(d) return end
            if e.sub == "Police" and not cfg.ShowPolice then hide(d) return end
            local isParked = m:GetAttribute("CivParked") == true
            if cfg.HideParked and isParked and e.sub ~= "Police" and not (e.tags and (e.tags.Bolo or e.tags.Pursuit or e.tags.Stolen)) then hide(d) return end
            if (not e.nextArm or now > e.nextArm) and X.refN < 6 then X.refN = X.refN + 1 e.nextArm = now + 0.8 + math.random() * 0.3 pcall(refreshTags, m, e, nil) end
            local police = e.sub == "Police"
            local title = (m.Name == "CivCar" and "Mobil sipil") or m.Name
            for k, v in pairs(m:GetAttributes()) do
                local kl = tostring(k):lower()
                if type(v) == "string" and v ~= "" and (kl == "displayname" or kl == "carname" or kl == "vehiclename" or kl == "model" or kl == "make" or kl == "civmodel" or kl == "carmodel") then title = v break end
            end
            local nm, col = title, rainbow or cfg.Color
            if police then col = rainbow or cfg.PoliceColor nm = title .. (e.subName and (" [" .. e.subName .. "]") or " [POLISI]") end
            if e.plate then nm = nm .. " · " .. e.plate .. (e.plateState and (" " .. e.plateState) or "") end
            local occL = X.occ[m]
            local t = e.tags or {}
            local parts, lines = {}, {}
            local function B(text, c) parts[#parts + 1] = text lines[#lines + 1] = {text, c} end
            local threat, tcol = 0, nil
            if HLP.Tags and cfg.Flags ~= false then
                local function T(level, c) if level > threat then threat, tcol = level, c end end
                if t.Stolen then B("CODE 3 // STOLEN VEH", CL.red) T(2, CL.red) cnt.stolen = cnt.stolen + 1 end
                if t.Warrant then B("WARRANT", CL.red) T(2, CL.red) end
                if t.Pursuit then B("ACTIVE PURSUIT", CL.red) T(2, CL.red) end
                if t.Search then B("DICARI", CL.orange) T(1.5, CL.orange) end
                if t.Bolo then B("FELONY BOLO", CL.purple) T(2, CL.purple) cnt.bolo = cnt.bolo + 1 end
                if t.FakePlate then B("PLAT PALSU", CL.orange) T(1, CL.orange) end
                if t.Suspended then B("SUSPEND", CL.orange) T(1, CL.orange) end
                if t.Expired then B("LISENSI/REG EXPIRED", CL.yellow) T(1, CL.yellow) end
                if t.NoIns then B("TANPA ASURANSI", CL.yellow) T(1, CL.yellow) end
                if t.Impaired then B("SOPIR MABUK", CL.orange) T(1, CL.orange) end
                if t.Contraband then B("BARANG ILEGAL", CL.orange) T(1, CL.orange) end
                if t.NpcDriver then B("SOPIR NPC", CL.grey) end
            end
            if cfg.Grappler ~= false then
                if not e.nextGr or now > e.nextGr then e.nextGr = now + 0.4 e.gr = X.grapplerStatus(m) end
                local gr = e.gr
                if gr then
                    local gc = gr.kind == "hit" and CL.red or CL.orange
                    B(gr.text, gc)
                    if not rainbow then col = gc end
                    if gr.kind == "hit" and 2 > threat then threat, tcol = 2, gc end
                end
            end
            if isParked then parts[#parts + 1] = "PARKIR" lines[#lines + 1] = {"PARKIR", CL.grey} end
            if cfg.Flags ~= false then -- atribut mesin/klakson/ELS/Agency dari DB
                local elsV = m:GetAttribute("VC_ELS") if elsV == true or (type(elsV) == "number" and elsV > 0) then parts[#parts + 1] = "CODE-3" lines[#lines + 1] = {"ELS CODE " .. tostring(elsV == true and 3 or elsV), CL.blue} end
                local vag = m:GetAttribute("Agency") or m:GetAttribute("VC_Agency")
                if type(vag) == "string" and vag ~= "" then lines[#lines + 1] = {"AGENSI: " .. string.upper(vag), CL.green} end
                local vs = m:GetAttribute("VC_Started")
                if vs == true then lines[#lines + 1] = {"MESIN HIDUP", CL.green} elseif vs == false then lines[#lines + 1] = {"MESIN MATI", CL.grey} end
                if m:GetAttribute("VC_Horn") == true then lines[#lines + 1] = {"KLAKSON", CL.orange} end
                local vcc = m:GetAttribute("CivColor")
                if type(vcc) == "string" and vcc ~= "" then lines[#lines + 1] = {"WARNA " .. string.upper(vcc), CL.grey} end
            end
            local flat = nm
            if #parts > 0 then flat = nm .. " [" .. table.concat(parts, "|") .. "]" end
            if tcol and not rainbow then col = tcol end
            if HLP.ShowRaw and e.raw and e.raw[1] then flat = flat .. " {" .. e.raw[1] .. "}" lines[#lines + 1] = {"{" .. e.raw[1] .. "}", CL.grey} end
            local ex = {name = title, lines = lines, threat = threat, arrow = threat >= 2}
            local pstr = e.plate and ("PLATE: " .. e.plate .. (e.plateState and (" [" .. e.plateState .. "]") or "")) or "NO PLATE"
            local ucs = m:GetAttribute("Callsign") local ustr = (ucs and tostring(ucs) ~= "") and ("UNIT " .. tostring(ucs)) or (e.subName or "LAPD UNIT") if police then ex.sub = ustr .. " · " .. pstr ex.subCol = CL.green
            else ex.sub = pstr ex.subCol = e.plate and Color3.fromRGB(235, 235, 245) or CL.grey end
            if occL then
                for i = #occL, 1, -1 do table.insert(lines, 1, {occL[i][1], occL[i][2]}) end
            elseif e.driver then table.insert(lines, 1, {"Sopir: " .. e.driver, CL.grey}) end
            while #lines > 4 do table.remove(lines) end
            local ref = e.ref
            local sp = 0
            if ref and ref.Parent then
                sp = ref.AssemblyLinearVelocity.Magnitude * 0.626
                if sp > 1 then ex.speedText = math.floor(sp) .. "mph" end
            end
            --// FHP: display kecepatan mobil + tandai kalau melewati SpeedLimit asli jalan
            local lim = X.carLimit(e)
            if lim then
                local fhp = X.fhpDuty()
                if fhp and S.Car.FHPShowLimit and sp > 1 then ex.speedText = string.format("%d/%d MPH", math.floor(sp), lim) end
                if fhp and S.Car.FHPOver ~= false and sp > lim + 1 then
                    ex.speedOver, ex.limit = true, lim
                    ex.speedText = string.format("> %d/%d MPH", math.floor(sp), lim)
                    table.insert(lines, 1, {string.format("NGEBUT +%d MPH (batas %d)", math.max(1, math.ceil(sp - lim)), lim), CL.red})
                end
            end
            if cfg.ThreatChams ~= false and threat >= 2 then ex.cham = tcol end
            if threat >= 2 then noteThreat(dist) end
            render(d, cfg, m, cf, size, nil, col, dist, flat, false, ex)
        end
        end, X.tbH)
        if not okE and X.logErr("ESP", errE) and (os.clock() - (X.errToastT or -99)) > 20 then
            X.errToastT = os.clock() notify("ESP error dicatat (Setelan > SALIN LOG ERROR)")
        end
    end
    X.threatN = cnt.armed + cnt.shooting + cnt.stolen + cnt.bolo
    X.cnt, X.tcnt = cnt, tcnt
    X.espLoad = X.frameDrawn or 0
    X.frameDrawn = 0
    X.drawHud(cnt)
    updateRadar()
    drawEvidence(camPos)
    drawBreach(camPos)

    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local segs = {{cx - 12, cy, cx - 4, cy}, {cx + 4, cy, cx + 12, cy}, {cx, cy - 12, cx, cy - 4}, {cx, cy + 4, cx, cy + 12}}
    for i, l in ipairs(cross) do
        l.Visible = M.Crosshair
        if M.Crosshair then l.From = Vector2.new(segs[i][1], segs[i][2]) l.To = Vector2.new(segs[i][3], segs[i][4]) end
    end
    wm.Visible = M.Watermark
    if M.Watermark then
        local wtxt = "DRAXX | " .. math.floor(fps) .. " FPS | " .. #Players:GetPlayers() .. " players"
        if X.fhpDuty() then local lim = X.speedLimitNow() if lim then wtxt = wtxt .. " | LIMIT " .. lim end end
        wm.Text = wtxt
        wm.Position = Vector2.new(vp.X - 240, 40)
    end
    --// HUD SWAT: squad + status, hanya muncul saat Unit SWAT
    local swatOn = X.SWAT.SquadHud and X.swatDuty()
    for i = 1, #swatHud do swatHud[i].Visible = false end
    if swatOn then
        local sq = X.swatSquad()
        local rows = {{"SWAT SQUAD " .. (#sq + 1), Color3.fromRGB(255, 170, 60)}}
        for i = 1, math.min(#sq, 3) do
            local m = sq[i]
            local hp = m.hp >= 0 and (m.hp .. "%") or "--"
            local mcol = m.unknown and Color3.fromRGB(185, 185, 200) or (m.alive and Color3.fromRGB(120, 255, 150) or Color3.fromRGB(255, 90, 90))
            rows[#rows + 1] = {string.format("%s  %dm  %s", X.cut(m.pl.DisplayName, 13), math.floor(m.d), hp), mcol}
        end
        if #sq == 0 then rows[#rows + 1] = {"(sendiri)", Color3.fromRGB(190, 190, 190)} end
        if X.SWAT.Breach or X.SWAT.Search then
            local bb, bd = X.nearestBreach()
            if bb and bd and bd <= (X.SWAT.Range or 120) then
                local tag = bb.kind == "breach" and "BREACH" or "SEARCH"
                rows[#rows + 1] = {string.format("%s %dm  %s", tag, math.floor(bd), X.cut(bb.label, 12)), bb.kind == "breach" and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(255, 225, 120)}
            end
        end
        local bx, by = vp.X - 128, 58
        for i, l in ipairs(rows) do
            local t = swatHud[i]
            if t then
                t.Text = l[1] t.Color = l[2]
                t.Position = Vector2.new(bx, by + (i - 1) * 14)
                t.Visible = true
            end
        end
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
--// Posisi player: LIVE dari karakter (HRP > PrimaryPart > Head > bagian apa pun), cache "LAST KNOWN" tiap 0.75 dtk.
--// Tidak pernah memakai koordinat lama sebagai posisi live: sumber ditandai LIVE / LAST KNOWN POSITION + umur data.
X.PosCache = setmetatable({}, {__mode = "k"})
function X.playerPos(p)
    local ch = p.Character
    if ch then
        local part = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart or ch:FindFirstChild("Head")
            or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChildWhichIsA("BasePart")
        if part then
            X.PosCache[p] = {pos = part.Position, t = tick()}
            return part.Position, "LIVE", 0, nil, part
        end
    end
    local c = X.PosCache[p]
    local why = (ch == nil) and "karakter belum spawn / sedang respawn" or "karakter belum ter-stream (di luar jangkauan streaming)"
    if c then return c.pos, "LAST KNOWN POSITION", tick() - c.t, why end
    return nil, nil, nil, why
end
task.spawn(function()
    while running do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then pcall(X.playerPos, p) end
        end
        task.wait(0.75)
    end
end)
local function tpPlayer(p)
    local pos, src, age, why, part = X.playerPos(p)
    if not pos then notify("TP gagal ke " .. p.DisplayName .. ": " .. tostring(why)) return end
    if src == "LIVE" then
        local back = Vector3.zero
        pcall(function() back = part.CFrame.LookVector * 3 end)
        if tpPos(pos - back) then notify("TP ke " .. p.DisplayName) else notify("TP gagal: karakter kamu belum siap") end
        return
    end
    -- posisi terakhir: minta streaming dulu, lalu perbarui ke posisi live begitu karakter target muncul
    notify("Posisi LAST KNOWN (" .. math.floor(age) .. " dtk lalu) - memuat area " .. p.DisplayName .. "...")
    X.tpTo(pos, false)
    task.spawn(function()
        for _ = 1, 25 do
            task.wait(0.4)
            local p2, s2 = X.playerPos(p)
            if s2 == "LIVE" then X.tpTo(p2, false) notify("Posisi live " .. p.DisplayName .. " ditemukan, TP diperbarui") return end
        end
    end)
end
X.tpPlayerFn = tpPlayer
local function tpPlayerOld(p)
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
        local ch, now = LP.Character, os.clock()
        if X.ncChar ~= ch or now - (X.ncT or 0) > 1.5 then -- daftar part di-cache (GetDescendants tiap frame itu boros)
            X.ncChar, X.ncT, X.ncParts = ch, now, {}
            for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then X.ncParts[#X.ncParts + 1] = p end end
        end
        for _, p in ipairs(X.ncParts) do if p.CanCollide then p.CanCollide = false end end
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
        AIM = flat(X.AIM or {}), AK = flat(X.AK or {}), U = X.getUI and X.getUI() or nil, Ver = "11.0", Msgs = X.AdminMsgs, LG = flat(X.LGS or {}), AP = flat(X.AP or {}), SWAT = flat(X.SWAT or {}), RHS = flat(X.RHS or {}), OBJ = {pick = X.OBJ and X.OBJ.pick or false}}
    return U
end
local function saveCfg(silent)
    if not writefile then if silent ~= true then notify("Penyimpanan file tidak didukung") end return end
    local okD, d = pcall(X.cfgData)
    if not okD then if silent ~= true then notify("Gagal susun config: " .. tostring(d):sub(1, 60)) end return end
    local okE, json = pcall(function() return X.HttpService:JSONEncode(d) end)
    if not okE then -- buang bagian yang bermasalah satu-satu, simpan sisanya
        local keep = {}
        for k, v in pairs(d) do if pcall(function() X.HttpService:JSONEncode(v) end) then keep[k] = v end end
        okE, json = pcall(function() return X.HttpService:JSONEncode(keep) end)
    end
    local okW, errW = false, "JSON gagal"
    if okE then okW, errW = pcall(function() writefile(CFG_FILE .. ".bak", json) writefile(CFG_FILE, json) end) end
    local ok = okE and okW
    X.saveErr = (not ok) and tostring(errW) or nil
    if ok then X.lastSaved = json X.saveFail = 0 X.lastSaveAt = os.date("%H:%M:%S") X.lastSaveBytes = #json else X.saveFail = (X.saveFail or 0) + 1 end
    if silent ~= true then notify(ok and ("Config disimpan (" .. #json .. " byte)") or "Gagal simpan (writefile/JSON)") end
end
local function loadCfg(silent)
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
    if M.ProfilePick == "Miami Beach" then M.ProfilePick = "Patrol Sim" end -- Miami Beach = Patrol Sim (game sama)
    part(X.AIM, data.AIM)
    part(X.AK, data.AK)
    part(X.LGS, data.LG) part(X.AP, data.AP)
    part(X.SWAT, data.SWAT)
    part(X.RHS, data.RHS)
    if X.RHS and type(data.RHS) == "table" and data.RHS.V ~= 2 then --// config rhythm lama (v10.27): MIX + Miss 3% + jitter bukan default baru
        X.RHS.Acc, X.RHS.Miss, X.RHS.Jit = "FULL PERFECT", 0, 0
        X.RHS.Lead, X.RHS.MaxLate, X.RHS.V = 2, 96, 2
    end
    if X.RHYTHM_LOCK then --// profil Rhythm: setelan lama ESP/map tidak boleh menyalakan lagi
        G.Enabled = false S.Player.Enabled = false S.NPC.Enabled = false S.Car.Enabled = false
        M.Radar = false M.ThreatHUD = false M.AutoScan = false
    end
    if X.AIM then X.AIM.On = false end -- auto aim jangan nyala sendiri
    if X.AP then X.AP.On = false end
    if X.RHS then X.RHS.On = false end -- autoplay jangan nyala sendiri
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
    X.cfgLoaded = true
    do -- config dari versi sebelum 9.7: floating (Smart / tombol / AP) dikembalikan OFF sekali; setelah itu pilihan user tersimpan normal
        local sv = tonumber(tostring(data.Ver or "0"):match("^%d+%.%d+")) or 0
        if sv < 10.17 then M.Island, M.FloatBtn = true, true end -- floating dipulihkan ON sekali; setelah itu pilihan user tersimpan
        if sv < 10.4 and X.AK then X.AK.TaserClick = false end
    end
    X.cfgStatus = "dimuat dari " .. tostring(X.cfgFrom)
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
    T:Segment("Gaya ESP", cfg, "Style", {"Biasa", "Modern", "Holo", "Neon", "Minimal", "Glass", "Tactical", "Cyber", "Compact", "Medical", "Nameplate", "Premium", "Corner", "Outline", "Command", "Military", "Terminal", "Dashboard", "HUD", "Forensic", "Intelligence"}, function() X.applyStyle(cfg) end)
    T:Note("Satu pilihan gaya per ESP (kotak + kartu). Posisi kartu diatur Layout Engine global: anti-tumpuk, dalam layar, ada garis penghubung ke target.", 40)
    X.cardUI(T, cfg)
    T:Section("Kotak ESP (kustom, bebas kombinasi)")
    T:Toggle("Box 2D (kotak penuh)", cfg, "Box2D") T:Toggle("Box 3D", cfg, "Box3D") T:Toggle("Corner box", cfg, "Corner")
    T:Toggle("Isi kotak (fill)", cfg, "Fill") T:Toggle("Outline hitam", cfg, "Outline")
    T:Note("Memilih gaya ESP akan mereset pilihan kotak ke bawaan gaya itu; atur lagi setelahnya.", 30)
    if npc then
        T:Toggle("Hide Dead NPC", cfg, "HideDead")
        T:Toggle("Sembunyikan NPC diborgol/lumpuh", cfg, "HideCaptured")
        T:Toggle("Redupkan ESP NPC diborgol/lumpuh", cfg, "DimCaptured")
        T:Toggle("ESP NPC hanya saat di crosshair (armed & transporter tetap tampil)", cfg, "XhOnly")
        T:Slider("Radius crosshair NPC (px)", cfg, "XhR", 40, 400, 10)
        T:Slider("Maks NPC terdeteksi bersamaan", cfg, "XhMax", 1, 10, 1)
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
            if e.d.shown then drawn = drawn + 1 end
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
--// filter tampil per team (G.Tf_&lt;KEY&gt;): SWAT_POLICE, SWAT_SHERIFF, K9_POLICE, K9_SHERIFF, K9_HWY, HWY, SHERIFF, POLICE, OTHER
function X.teamShown(tm)
    return G["Tf_" .. tm.fk] ~= false
end
--// ===== FHP SPEED RADAR (atribut asli Player.SpeedLimit + MapStreet) =====
--// Game menaruh batas kecepatan jalan saat ini di atribut Player "SpeedLimit" (angka MPH).
--// Mobil target dicocokkan ke pengemudinya; kalau pengemudi tidak terbaca, pakai batas kita / batas cadangan.
function X.fhpDuty()
    local tm = X.teamOf(LP)
    if tm.key == "HWY" or tm.base == "HWY" then return true end
    return tostring(LP:GetAttribute("Agency") or ""):upper() == "FHP"
end
function X.swatDuty()
    if X.teamOf(LP).key == "SWAT" then return true end
    return tostring(LP:GetAttribute("Unit") or ""):upper():find("SWAT", 1, true) ~= nil
end
function X.limitOfPlayer(pl)
    if not pl then return nil end
    local v = pl:GetAttribute("SpeedLimit")
    local n = tonumber(v)
    if not n and type(v) == "string" then n = tonumber(v:match("%d+")) end
    if n and n >= 5 and n <= 120 then return math.floor(n + 0.5) end
    return nil
end
function X.speedLimitNow()
    local n = X.limitOfPlayer(LP)
    if n then return n, "SpeedLimit" end
    n = math.floor(tonumber(S.Car.FHPLimit) or 35)
    return n, "cadangan"
end
function X.carLimit(e)
    local n = X.limitOfPlayer(e and e.driverPl)
    if n then return n, "pengemudi" end
    n = X.limitOfPlayer(LP)
    if n then return n, "kita" end
    return math.floor(tonumber(S.Car.FHPLimit) or 35), "cadangan"
end
--// squad SWAT: pemain lain yang Unit-nya SWAT, urut jarak
function X.swatSquad()
    local me = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local out = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and X.teamOf(pl).key == "SWAT" then
            local ch = pl.Character
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local d = (hrp and me) and (hrp.Position - me.Position).Magnitude or 1e9
            local hp = hum and math.floor(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) * 100) or -1
            out[#out + 1] = {pl = pl, d = d, hp = hp, alive = hum ~= nil and hum.Health > 0, unknown = hum == nil}
        end
    end
    table.sort(out, function(a, b) return a.d < b.d end)
    return out
end
--// pintu/titik breach terdekat dari set yang sudah discan (ProximityPrompt asli game)
function X.nearestBreach()
    local me = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not me then return nil end
    local best, bd
    for pp, b in pairs(X.BreachSet) do
        local shown = (b.kind == "breach" and X.SWAT.Breach) or (b.kind == "search" and X.SWAT.Search)
        if shown and pp:IsDescendantOf(Workspace) and b.part and b.part.Parent then
            local d = (b.part.Position - me.Position).Magnitude
            if not bd or d < bd then best, bd = b, d end
        end
    end
    return best, bd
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
--// posisi mendarat AMAN di sekitar target: cincin 9-32 stud, sisi arah datang dulu; tanah rata, bukan air / atap / mobil / orang, kepala lega, tidak di dalam objek, utamakan garis pandang ke target
function X.safeLanding(target, fromPos, big)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character, Workspace.CurrentCamera}
    local op = OverlapParams.new()
    op.FilterType = Enum.RaycastFilterType.Exclude
    op.FilterDescendantsInstances = {LP.Character, Workspace.CurrentCamera}
    local others = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then
            local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
            if h then others[#others + 1] = {h.Position, 4.5} end
        end
    end
    for m, e in pairs(Ents) do
        if m.Parent then
            if e.kind == "NPC" then
                local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                if h then others[#others + 1] = {h.Position, 4.5} end
            elseif e.ref and e.ref.Parent then
                others[#others + 1] = {e.ref.Position, 8}
            end
        end
    end
    local tg = X.rayGround(target.X, target.Z)
    local refY = tg and tg.Y or target.Y
    local base = fromPos and math.atan2(fromPos.Z - target.Z, fromPos.X - target.X) or 0
    local radii = big and {15, 20, 26, 32} or {9, 12, 16, 21, 27}
    local fallback
    for _, rad in ipairs(radii) do
        for i = 0, 11 do
            local off = ((i % 2 == 0) and 1 or -1) * math.ceil(i / 2) * (math.pi / 6)
            local a = base + off
            local x, z = target.X + math.cos(a) * rad, target.Z + math.sin(a) * rad
            local res = Workspace:Raycast(Vector3.new(x, refY + 14, z), Vector3.new(0, -60, 0), params)
            if res and res.Instance and res.Material ~= Enum.Material.Water and res.Normal.Y > 0.72 and math.abs(res.Position.Y - refY) <= 6 then
                local g = res.Position
                local okc = true
                local mdl = res.Instance:FindFirstAncestorOfClass("Model")
                if mdl and (Ents[mdl] or mdl:FindFirstChildOfClass("Humanoid")) then okc = false end
                if okc then
                    for _, o in ipairs(others) do
                        if (Vector3.new(o[1].X, g.Y, o[1].Z) - g).Magnitude < o[2] then okc = false break end
                    end
                end
                if okc and Workspace:Raycast(g + Vector3.new(0, 1.5, 0), Vector3.new(0, 7, 0), params) then okc = false end
                if okc then
                    local parts = Workspace:GetPartBoundsInRadius(g + Vector3.new(0, 3.2, 0), big and 3.5 or 1.8, op)
                    for _, p in ipairs(parts) do
                        if p.CanCollide and p.Transparency < 1 then okc = false break end
                    end
                end
                if okc then
                    local c0 = g + Vector3.new(0, 3, 0)
                    local blk = Workspace:Raycast(c0, (target + Vector3.new(0, 3, 0)) - c0, params)
                    if not blk or (blk.Position - target).Magnitude < 4 then return g end
                    fallback = fallback or g
                end
            end
        end
    end
    return fallback
end
function X.tpTo(pos, exact, safe)
    local r = myRoot()
    if not r then notify("Karakter belum siap") return false end
    if typeof(pos) ~= "Vector3" then notify("Posisi tidak valid") return false end
    if Workspace.StreamingEnabled then task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(pos, 3) end) end) end
    local look
    if safe and M.TpSafe ~= false then
        if Workspace.StreamingEnabled then pcall(function() LP:RequestStreamAroundAsync(pos, 2.5) end) end
        local lp
        local okS = pcall(function() lp = X.safeLanding(pos, r.Position, X.myCar() ~= nil) end)
        if okS and lp then
            look, pos, exact = pos, lp, true
        else
            local flat = Vector3.new(r.Position.X - pos.X, 0, r.Position.Z - pos.Z)
            if flat.Magnitude > 1 then pos = pos + flat.Unit * 9 end
            notify("Posisi aman tidak ditemukan, mendarat di dekat target")
        end
    end
    local function cfAt(p)
        if look then
            local tgt = Vector3.new(look.X, p.Y, look.Z)
            if (tgt - p).Magnitude > 0.5 then return CFrame.lookAt(p, tgt) end
        end
        return CFrame.new(p)
    end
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
        if seated then tpPos(t0) else r.AssemblyLinearVelocity = Vector3.zero r.CFrame = cfAt(up) end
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
                pcall(function() hrp.CFrame = cfAt(up) end)
                task.wait(0.1)
            end
            hrp = myRoot()
            if not hrp then return end
            pcall(function()
                hrp.CFrame = cfAt((gt or pos) + Vector3.new(0, 3, 0))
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
    if I.idxBusy then return I.idx or {} end
    I.idxBusy = true
    local idx = {}
    X.walk(Workspace, function(o)
        if o:IsA("Model") or o:IsA("Folder") then
            local k = o.Name:lower()
            if #k >= 4 and not idx[k] then idx[k] = o end
        end
    end)
    I.idxBusy = false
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
    if not e then notify("Belum ada insiden terdeteksi (otomatis, menunggu panggilan masuk)") return end
    local p, ex = X.incPos(e)
    if p and X.tpTo(p, ex, true) then notify("TP kejadian: " .. X.cut(e.label, 28)) else notify("Posisi insiden belum dimuat") end
end

--// kumpulkan semua sumber -> X.Inc.list
function X.scanIncidents()
    local I = X.Inc
    if I.busy then return end
    I.busy = true
    pcall(function()
        local out, keys = {}, {}
        local function add(label, tag, pos, inst, place, exact, meta)
            if not (pos or inst or place) then return end
            local key = tag .. ":" .. label
            if keys[key] then return end
            keys[key] = true
            meta = meta or {}
            out[#out + 1] = {
                label = label, tag = tag, pos = pos, inst = inst, place = place, exact = exact,
                uid = meta.uid or key,
                callId = meta.callId,
                title = meta.title,
                location = meta.location,
                status = meta.status,
                unitCount = meta.unitCount,
                category = meta.category or tag,
            }
        end
        local now = tick()
        -- unit yang lagi di call (atribut CallId milik pemain) -> jumlah unit per call
        local units = {}
        for _, pl in ipairs(Players:GetPlayers()) do
            local cid = pl:GetAttribute("CallId")
            if type(cid) == "number" and cid > 0 then units[cid] = (units[cid] or 0) + 1 end
        end
        -- SCENE: posisi PASTI dari ReplicatedStorage.Calls (atribut Scene_&lt;id&gt; = "x, y, z") -> sumber utama
        local scenePos, sceneEntries = {}, {}
        local cf = X.RS:FindFirstChild("Calls")
        if cf then
            for k, v in pairs(cf:GetAttributes()) do
                if tostring(k):sub(1, 6) == "Scene_" then
                    local p = X.posFrom(v)
                    if p then
                        local sid = tostring(k):sub(7)
                        local id = tonumber(sid)
                        local lm = X.nearLandmark(p)
                        local u = id and units[id]
                        local rawTitle = cf:GetAttribute("Title_" .. sid) or cf:GetAttribute("Type_" .. sid) or cf:GetAttribute("Name_" .. sid)
                        local rawLoc = cf:GetAttribute("Location_" .. sid) or cf:GetAttribute("Place_" .. sid)
                        local rawStat = cf:GetAttribute("Status_" .. sid) or cf:GetAttribute("State_" .. sid)
                        local chNode = cf:FindFirstChild(sid)
                        if chNode then
                            rawTitle = rawTitle or chNode:GetAttribute("Title") or chNode:GetAttribute("Type") or chNode:GetAttribute("Call")
                            rawLoc = rawLoc or chNode:GetAttribute("Location") or chNode:GetAttribute("Place") or chNode:GetAttribute("Where")
                            rawStat = rawStat or chNode:GetAttribute("Status") or chNode:GetAttribute("State")
                        end
                        scenePos[#scenePos + 1] = p
                        add("Call #" .. sid .. (lm and (" - " .. lm) or "") .. (u and (" [" .. u .. " unit]") or ""), "SCENE", p, nil, rawLoc, true, {
                            uid = "SCENE:" .. sid,
                            callId = sid,
                            title = rawTitle and tostring(rawTitle) or nil,
                            location = (rawLoc and tostring(rawLoc) ~= "" and X.cleanPlace(tostring(rawLoc))) or lm or nil,
                            status = rawStat and tostring(rawStat) or "Active",
                            unitCount = u,
                            category = "SCENE",
                        })
                        sceneEntries[#sceneEntries + 1] = out[#out]
                    end
                end
            end
        end
        local function nearScene(p, r)
            for i, sp in ipairs(scenePos) do if (sp - p).Magnitude < r then return sceneEntries[i] end end
            return nil
        end
        -- CALL (MDT) + cache; kalau sudah ada scene di dekat tempat itu -> gabungkan info MDT ke SCENE (scene koordinat lebih akurat)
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
                local matchedScene = pos and nearScene(pos, 200)
                if matchedScene then
                    if c.title ~= "" and not matchedScene.title then matchedScene.title = c.title end
                    if c.place ~= "" and (not matchedScene.location or matchedScene.location == "DATA NOT AVAILABLE") then matchedScene.location = X.cleanPlace(c.place) end
                    if c.state ~= "" then matchedScene.status = c.state end
                else
                    local cid = c.title:match("#(%d+)")
                    add((c.title ~= "" and c.title or "Call") .. " - " .. X.cleanPlace(c.place) .. (c.state ~= "" and (" [" .. c.state .. "]") or ""), "CALL", pos, nil, c.place, false, {
                        uid = "CALL:" .. key,
                        callId = cid or "DATA NOT AVAILABLE",
                        title = c.title ~= "" and c.title or "Call",
                        location = c.place ~= "" and X.cleanPlace(c.place) or "DATA NOT AVAILABLE",
                        status = c.state ~= "" and c.state or "Active",
                        category = "CALL",
                    })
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
            if X.mapOnIncidentsChanged then pcall(X.mapOnIncidentsChanged) end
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
    conn(X.RS.DescendantAdded, hook)
    task.spawn(function() X.walk(X.RS, hook) end)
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
    T:Button("TP KE OFFICER YANG MINTA BANTUAN", function()
        task.spawn(function()
            local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local best, bd
            for _, pl in ipairs(Players:GetPlayers()) do
                local pr = pl ~= LP and pl:GetAttribute("DutyStatus") == "NEEDS HELP" and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
                if pr then
                    local dd = rr and (pr.Position - rr.Position).Magnitude or 0
                    if not bd or dd < bd then best, bd = pl, dd end
                end
            end
            if best and X.tpTo(best.Character.HumanoidRootPart.Position) then notify("TP: " .. best.DisplayName .. " (butuh bantuan)")
            else notify("Tidak ada officer yang minta bantuan") end
        end)
    end)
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
    T:Toggle("Notif officer minta bantuan (NEEDS HELP)", M, "HelpAlert")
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
                if pos and X.tpTo(pos, ex, true) then notify("TP: " .. X.cut(label, 28)) else notify("Lokasi belum ditemukan atau belum dimuat") end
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
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(belum ada insiden - menunggu panggilan masuk)", Font = Enum.Font.Gotham,
                TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end
        local order = 0
        local have = {}
        for _, l in ipairs(X.landmarks()) do
            have[l.n:lower()] = true
            if q == "" or l.n:lower():find(q, 1, true) then
                order = order + 1
                mkRow(lmList, order, l.n, nil, function() return X.groundAt(l.x, l.z) end)
            end
        end
        --// X.PLACES = nama Workspace khusus map Patrol Sim/Miami. Tetap dipakai sebagai
        --// cadangan kalau landmark live tidak menyebut tempat yang sama (Streaming / beda versi map).
        for _, pl in ipairs(X.PLACES) do
            if not have[pl[1]:lower()] and (q == "" or pl[1]:lower():find(q, 1, true)) then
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
    conn(pg.DescendantAdded, function(o) task.defer(function() pcall(watch, o) end) end)
    task.spawn(function() X.walk(pg, watch) end)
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
    conn(X.RS.DescendantAdded, function(o) pcall(hookR, o) end)
    task.spawn(function() X.walk(X.RS, hookR) end)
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
--// target crosshair NPC (stabil): ray tepat di crosshair -> kalau kena NPC dipakai; kalau tidak, NPC terdekat ke tengah layar dalam radius (histeresis + jeda 0.3 dtk anti kedip)
function X.xhUpdate(now)
    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local R = S.NPC.XhR or 140
    local maxN = S.NPC.XhMax or 5
    local seen = X.xhSeen or {}
    X.xhSeen = seen
    local cand = {}
    -- 1) ray tepat di crosshair
    local res = X.crossHit(math.min(G.MaxDistance or 300, 400))
    if res and res.Instance then
        local mdl = res.Instance:FindFirstAncestorOfClass("Model")
        local guard = 0
        while mdl and guard < 6 and not (Ents[mdl] and Ents[mdl].kind == "NPC") do
            mdl = mdl.Parent and mdl.Parent:FindFirstAncestorOfClass("Model") or nil
            guard = guard + 1
        end
        if mdl and Ents[mdl] and Ents[mdl].kind == "NPC" and X.npcAllowXh(mdl) then cand[#cand + 1] = {mdl, -1} end
    end
    -- 2) AREA: semua NPC dalam radius piksel dari crosshair (anggota lama punya toleransi lebih besar = anti kedip / anti tertukar)
    for m, e in pairs(Ents) do
        if e.kind == "NPC" and m.Parent and X.npcAllowXh(m) then
            local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
            if r then
                local p, on = Camera:WorldToViewportPoint(r.Position)
                if on and p.Z > 0 then
                    local px = math.sqrt((p.X - cx) ^ 2 + (p.Y - cy) ^ 2)
                    if px <= (seen[m] and R * 1.35 or R) then cand[#cand + 1] = {m, px + p.Z * 0.1} end
                end
            end
        end
    end
    table.sort(cand, function(a, b) return a[2] < b[2] end)
    local set, n = {}, 0
    for _, c in ipairs(cand) do
        if not set[c[1]] then
            set[c[1]] = true
            n = n + 1
            seen[c[1]] = now
            if n >= maxN then break end
        end
    end
    for m, t in pairs(seen) do -- jeda 0.3 dtk sebelum target dilepas; bersihkan model yang sudah hilang
        if not set[m] then
            if (not m.Parent) or now - t > 0.3 then seen[m] = nil else set[m] = true end
        end
    end
    X.xhSet = set
    X.xhT = cand[1] and cand[1][1] or nil
end
--// Tembak (tool:Activate) otomatis begitu crosshair tepat di NPC. Cuma kalau pegang taser (bisa dimatikan), NPC yang belum diborgol.
function X.crossHit(range)
    local vp = Camera.ViewportSize
    local ray = Camera:ViewportPointToRay(vp.X / 2, vp.Y / 2)
    local rp = X.crossRP
    if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude X.crossRP = rp end
    rp.FilterDescendantsInstances = {LP.Character, Camera}
    return Workspace:Raycast(ray.Origin, ray.Direction * range, rp)
end
local function isNpcSafe(e, m)
    if e and e.tags then
        local t = e.tags
        if t.Arrest or t.Down or t.Surrender then return true end
    end
    if m and m.GetAttribute then
        if m:GetAttribute("Arrested") or m:GetAttribute("Handcuffed") or m:GetAttribute("Downed") or m:GetAttribute("Surrendered") or m:GetAttribute("OfficerKit") == true then
            return true
        end
    end
    return false
end
function X.taserFind(range)
    -- 0) crosshair berada DI DALAM kotak ESP NPC (lewati NPC yang sudah aman)
    do
        local vp = Camera.ViewportSize
        local cx, cy = vp.X / 2, vp.Y / 2
        local cp = Camera.CFrame.Position
        local bm, be, bd
        for m, e in pairs(Ents) do
            local d = e.d
            if e.kind == "NPC" and d and d.shown and d.boxFrame and (X.frameId or 0) - d.boxFrame <= 2 and m.Parent and not isNpcSafe(e, m) then
                local pad = 4
                if cx >= d.bx1 - pad and cx <= d.bx2 + pad and cy >= d.by1 - pad and cy <= d.by2 + pad then
                    local pos = X.aimPoint(m, e)
                    local dist = pos and (pos - cp).Magnitude
                    if dist and dist <= range and (not bd or dist < bd) then bm, be, bd = m, e, dist end
                end
            end
        end
        if bm then return bm, be end
    end
    -- 1) ray tepat di crosshair; 2) cadangan: NPC terdekat dari crosshair (<= 48 px) dengan garis pandang bersih
    local res = X.crossHit(range)
    if res then
        local p = res.Instance
        while p and p ~= Workspace do
            local e = Ents[p]
            if e and e.kind == "NPC" and not isNpcSafe(e, p) then return p, e end
            -- model NPC yg hilang dari daftar ESP saat crosshair kena (petunjuk dari game): tetap dianggap target
            if not e and p:IsA("Model") and not Players:GetPlayerFromCharacter(p)
                and (p:FindFirstChildOfClass("Humanoid") or p:FindFirstChildOfClass("AnimationController")) and not isNpcSafe(nil, p) then
                X.taserRaw = X.taserRaw or {kind = "NPC", tags = {}}
                X.taserRawName = p.Name
                return p, X.taserRaw
            end
            p = p.Parent
        end
    end
    local vp = Camera.ViewportSize
    local cp = Camera.CFrame.Position
    local bm, be, bd
    local hasNpc = false
    for m, e in pairs(Ents) do
        if e.kind == "NPC" and m.Parent then
            hasNpc = true
            if not isNpcSafe(e, m) then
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
    end
    -- Fallback jika ESP NPC dimatikan: cek folder Scenes / CivilianCrowd
    if not hasNpc then
        for _, fn in ipairs({"Scenes", "CivilianCrowd"}) do
            local fld = Workspace:FindFirstChild(fn)
            if fld then
                for _, m in ipairs(fld:GetDescendants()) do
                    if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) and (m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("AnimationController")) and not isNpcSafe(nil, m) then
                        local pos = X.aimPoint(m, {kind = "NPC"})
                        if pos and (pos - cp).Magnitude <= range then
                            local sp, on = Camera:WorldToViewportPoint(pos)
                            if on and sp.Z > 0 then
                                local d = (Vector2.new(sp.X, sp.Y) - vp / 2).Magnitude
                                if d <= 48 and (not bd or d < bd) then
                                    X.taserRaw = X.taserRaw or {kind = "NPC", tags = {}}
                                    bm, be, bd = m, X.taserRaw, d
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if bm then
        local pos = X.aimPoint(bm, be)
        if pos then
            local rp = X.crossRP
            if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude X.crossRP = rp end
            rp.FilterDescendantsInstances = {LP.Character, Camera}
            local los = Workspace:Raycast(cp, pos - cp, rp)
            if not los or los.Instance:IsDescendantOf(bm) then return bm, be end
        end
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
        local grp = tostring(tool:GetAttribute("ToolGroup") or ""):upper() -- game: ToolGroup="TASER", ToolId="CEW26" (tool bernama BPD-CEW26)
        local tid = tostring(tool:GetAttribute("ToolId") or ""):lower()
        if not (grp == "TASER" or tid:find("cew", 1, true) or n:find("taser", 1, true) or n:find("cew", 1, true) or n:find("stun", 1, true) or n:find("x26", 1, true) or n:find("x2 ", 1, true)) then
            X.taserStatus = "menunggu: bukan taser" return
        end
    end
    local ld = tool:GetAttribute("Loaded")
    if type(ld) == "number" and ld <= 0 then X.taserStatus = "taser kosong (Loaded 0): reload dulu" return end
    local m, hit = X.taserFind(A.TaserRange)
    if not hit then X.taserStatus = "siaga" return end
    local t = hit.tags or {}
    if t.Arrest or t.Down or t.Surrender then X.taserStatus = "target sudah aman" return end
    X.taserLast = X.taserLast or setmetatable({}, {__mode = "k"})
    if (X.taserLast[m] or 0) > now - 2.5 then return end -- jangan tembak target yang sama berulang sebelum statusnya sempat berubah
    X.taserLast[m] = now
    X.taserT = now
    X.taserStatus = "tembak"
    pcall(function() tool:Activate() end)
    task.delay(0.12, function() pcall(function() tool:Deactivate() end) end)
    if A.TaserClick and X.VIM then
        local vp = Camera.ViewportSize
        local px, py = vp.X / 2, vp.Y / 2
        pcall(function() X.VIM:SendMouseButtonEvent(px, py, 0, true, game, 0) end)
        task.delay(0.12, function()
            pcall(function() X.VIM:SendMouseButtonEvent(px, py, 0, false, game, 0) end)
        end)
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
    if not obj then notify("Tidak dapat mengambil pemain") return end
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
    if not obj then notify("Tidak dapat memilih pemain") return end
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
pcall(RunService.UnbindFromRenderStep, RunService, "DRAXXAction")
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
    T:Note("God Mode hanya efektif jika damage dihitung di sisi client; jika dihitung server, HP tetap dapat berkurang. Tembus Dinding mencegah karakter jatuh menembus lantai.", 64)
    T:Section("Auto Taser")
    T:Toggle("Auto tembak saat crosshair di NPC", A, "Taser", function(on) notify(on and "Auto taser ON" or "Auto taser OFF") end)
    T:Toggle("Hanya kalau pegang taser", A, "TaserOnly")
    T:Toggle("Klik mouse virtual (cadangan, bisa kunci analog HP)", A, "TaserClick")
    T:Slider("Jarak maksimal", A, "TaserRange", 20, 300, 5)
    T:Slider("Jeda antar tembakan (dtk)", A, "TaserDelay", 0.2, 2, 0.1)
    T:Note("Pegang taser, arahkan crosshair ke NPC (toleransi 48 px): otomatis menembak. NPC yang sudah diborgol / menyerah / roboh dilewati, dan target yang sama tidak ditembak berulang dalam 2,5 dtk.", 56)
    T:Button("SALIN DEBUG CROSSHAIR / TASER", function()
        local out = {"== DEBUG crosshair & taser =="}
        local ch = LP.Character
        local tool = ch and ch:FindFirstChildOfClass("Tool")
        out[#out + 1] = "Tool: " .. (tool and tool.Name or "-") .. " | status taser: " .. tostring(X.taserStatus)
        if tool then for k, v in pairs(tool:GetAttributes()) do out[#out + 1] = "  tool." .. k .. " = " .. tostring(v) end end
        local res = X.crossHit(X.AK.TaserRange)
        if not res then out[#out + 1] = "Crosshair: tidak kena apa-apa"
        else
            out[#out + 1] = "Kena: " .. res.Instance:GetFullName() .. " (" .. res.Instance.ClassName .. ")"
            local p = res.Instance
            while p and p ~= Workspace do
                if p:IsA("Model") then
                    out[#out + 1] = "Model: " .. p:GetFullName() .. " | di Ents: " .. tostring(Ents[p] ~= nil) .. (Ents[p] and (" kind=" .. tostring(Ents[p].kind)) or "")
                    for k, v in pairs(p:GetAttributes()) do out[#out + 1] = "    attr " .. k .. " = " .. tostring(v) end
                    local hl = {}
                    for _, c in ipairs(p:GetChildren()) do if c:IsA("Highlight") or c:IsA("BillboardGui") then hl[#hl + 1] = c.ClassName .. ":" .. c.Name end end
                    out[#out + 1] = "    efek anak: " .. (#hl > 0 and table.concat(hl, ", ") or "-")
                end
                p = p.Parent
            end
        end
        if setclipboard then setclipboard(table.concat(out, "\n")) notify("Debug disalin (kirim ke aku)") else notify("setclipboard tidak ada") end
    end)
    T:Section("Pindahkan Objek")
    T:Toggle("Mode pilih objek (tap / sentuh)", X.OBJ, "pick", function(on) notify(on and "Tap atau sentuh objek untuk memilih" or "Mode pilih OFF") end)
    T:Button("PILIH OBJEK DI CROSSHAIR / TUTUP", X.grabToggle, "primary")
    T:Slider("Jarak objek dari kamera", A, "GrabDist", 5, 100, 1)
    T:Button("KEMBALIKAN KE TEMPAT ASAL", X.grabRestore)
    T:Note("Aktifkan Mode Pilih, lalu ketuk objek. Popup PINDAH / SALIN / PUTAR / BALIK akan muncul. Hanya objek unanchored yang perubahannya terlihat pemain lain; objek anchored dan salinan hanya terlihat di layar Anda.", 70)
    T:Section("Spectator (karakter tetap)")
    T:Button("SPEC KEJADIAN TERDEKAT", X.specNearestInc, "primary")
    T:Button("SPEC UNIT POLISI TERDEKAT", X.specNearestUnit)
    T:Button("SPEC NPC TERDEKAT", function() X.specNearestEnt("NPC") end)
    T:Button("SPEC MOBIL TERDEKAT", function() X.specNearestEnt("Car") end)
    T:Button("STOP SPECTATE", X.specStop)
    T:Slider("Jarak kamera", A, "SpecDist", 4, 80, 1)
    T:Note("Kamera berpindah ke target tanpa memindahkan karakter Anda. Geser layar (HP) atau tahan klik kanan + geser (PC) untuk memutar kamera. Area target dimuat otomatis.", 56)
end
--// Auto Aim ke target yg lagi dikejar: mobil dgn pursuit aktif, NPC yg lari (kabur) / panik / lawan
X.AIM = {On = false, Range = 250, Smooth = 0.4, Part = "Head", Hold = false, Mode = "Pursuit/BOLO", FOV = 180, ShowFOV = true}
function X.aimPoint(m, e)
    if e and e.kind == "Car" then
        local r = carRoot(m)
        return r and r.Position
    end
    local part
    if X.AIM.Part == "Kaki" then
        part = m:FindFirstChild("Legs") or m:FindFirstChild("LeftLowerLeg") or m:FindFirstChild("RightLowerLeg") or m:FindFirstChild("Left Leg") or m:FindFirstChild("Right Leg")
        if part and part:IsA("BasePart") then return part.Position - Vector3.new(0, part.Size.Y * 0.2, 0) end
        part = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Body") or m:FindFirstChildWhichIsA("BasePart")
        return part and (part.Position - Vector3.new(0, 1.5, 0))
    elseif X.AIM.Part == "Body" then
        part = m:FindFirstChild("Body") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
    else
        part = m:FindFirstChild("Head") or m:FindFirstChild("Body") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
    end
    return part and part.Position
end
--// target valid: suspek pursuit (Adornee PursuitSuspect) / mobil pursuit / tag BOLO; mode "Semua" juga NPC yg lari kabur
function X.isChased(m, e, now, psus)
    if e.kind == "Car" and e.sub == "Police" then return false end
    if m == psus then return true end
    if e.kind == "NPC" and m:GetAttribute("FootChase") == true then return true end -- atribut asli NPC yang sedang dikejar jalan kaki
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
            -- Fallback jika psus belum masuk Ents (misal ESP NPC dimatikan)
            if not best and psus and psus.Parent and psus ~= mine then
                local fe = Ents[psus] or {kind = psus:FindFirstChildOfClass("Humanoid") and "NPC" or "Car", tags = {Pursuit = true}}
                local okv = inView(psus, fe)
                if okv then best = psus end
            end
            if best ~= X.aimTarget then X.aimLock = best and {m = best, t = now} or nil end
            X.aimTarget = best
        end
    end
    local tm = X.aimTarget
    if tm and (not tm.Parent or (not Ents[tm] and tm ~= psus)) then X.aimTarget = nil tm = nil end
    if tm then
        local te = Ents[tm] or {kind = tm:FindFirstChildOfClass("Humanoid") and "NPC" or "Car", tags = {Pursuit = true}}
        local bpos = X.aimPoint(tm, te)
        if bpos and (bpos - cp).Magnitude > 0.05 then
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
    pcall(RunService.UnbindFromRenderStep, RunService, "DRAXXAim")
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
    T:Toggle("Auto Aim ke NPC/kendaraan target", X.AIM, "On", function(on) if on then X.aimStart() end end)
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
    local T = Win.AddTab("LAPD DISPATCH", "loc", 2, "game", true)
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
    T:Section("LAPD Personnel Management System (Server Roster)")
    T:Note("Daftar personel kepolisian & sipil real-time: emblem pangkat asli (Rank_Sleeve / Career DB), pangkat lengkap, departemen, divisi, callsign, status dinas, dan lokasi jalan.", 52)
    local list = T:List()
    local function rebuild()
        if token ~= modToken then return end
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local arr, me = {}, myRoot()
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP then
                local intel = X.resolvePlayerIntel(pl)
                local p, near = X.psPos(pl)
                arr[#arr + 1] = {
                    pl = pl,
                    intel = intel,
                    p = p,
                    near = near,
                    d = (p and me) and (p - me.Position).Magnitude or 1e9,
                    bk = intel.needHelp,
                }
            end
        end
        table.sort(arr, function(a, b)
            if (a.bk and true or false) ~= (b.bk and true or false) then return a.bk and true or false end
            if a.intel.isPolice ~= b.intel.isPolice then return a.intel.isPolice end
            if a.intel.tierLvl ~= b.intel.tierLvl then return a.intel.tierLvl > b.intel.tierLvl end
            return a.d < b.d
        end)
        for i, e in ipairs(arr) do
            local pl, intel = e.pl, e.intel
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, list)
            corner(r, 6)
            make("Frame", {Size = UDim2.fromOffset(3, 40), BackgroundColor3 = e.bk and Color3.fromRGB(255, 85, 85) or intel.tierCol, BorderSizePixel = 0}, r)
            local badge = X.makeRankBadgeUI(r, 28, intel)
            badge.Position = UDim2.fromOffset(7, 6)
            local deptLine = intel.isPolice and (intel.rankTitle .. " · " .. intel.dept .. " / " .. intel.division .. (intel.unitId and (" " .. intel.unitId) or "")) or "CIVILIAN"
            local l1 = pl.DisplayName .. "  [" .. deptLine .. "]"
            local l2 = intel.duty .. "  |  " .. (intel.street or "UNKNOWN") .. (e.p and ("  |  " .. math.floor(e.d) .. "m") or "") .. (e.bk and "  | BACKUP!" or "")
            local lb = T:Lbl(r, l1 .. "\n" .. l2, UDim2.new(1, -118, 1, 0), UDim2.fromOffset(40, 0))
            lb.TextSize = 9
            T:Small(r, "SPEC", -76, function() X.specPlayer(pl) end)
            T:Small(r, "TP", -38, function()
                task.spawn(function()
                    local p = X.psPos(pl)
                    if p and X.tpTo(p) then notify("TP ke " .. pl.DisplayName) else notify("Posisi belum diketahui") end
                end)
            end)
        end
        if #arr == 0 then
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, list)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(tidak ada player lain di server)", Font = Enum.Font.Gotham, TextSize = 10,
                TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end
    end
    rebuild()
    T:Section("Statistik Dinas Kamu (live)")
    local rowsInfo = {}
    for _, d in ipairs({{"Status", "DutyStatus"}, {"Jalan", "MapStreet"}, {"Uang", "CareerCash"}, {"XP", "CareerXP"}, {"SWAT XP", "CareerSwatXP"},
        {"Karma", "Karma"}, {"Rank karir", "CareerRank"}, {"Rank SWAT", "CareerSwatRank"}, {"Rank FHP", "CareerFhpRank"}, {"XP Boost", "XPBoost"},
        {"K9", "K9Name"}, {"Call aktif", "CallId"}, {"Poin call", "CallPoints"}, {"Call selesai", "CallsDone"}, {"Penangkapan", "Arrests"}, {"Tilang", "Citations"}}) do
        rowsInfo[#rowsInfo + 1] = {d[2], T:Info(d[1])}
    end
    T:Section("Tempat Penting (dari peta)")
    local pois = X.poiList()
    for _, s in ipairs(pois) do
        local r = T:Raw(26)
        local lb = T:Lbl(r, s[1], UDim2.new(1, -44, 1, 0), UDim2.fromOffset(6, 0))
        lb.TextSize = 10
        local pnm, ppos = s[1], Vector3.new(s[2], s[3], s[4])
        T:Small(r, "TP", -36, function() task.spawn(function() if X.tpTo(ppos) then notify("TP: " .. pnm) end end) end)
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

--// ===== FHP SPEED RADAR + SWAT BREACH/SQUAD (panel Patrol) =====
function X.buildFhpSwat(T)
    local token = modToken
    T:Section("FHP • Speed Radar (ESP mobil)")
    local iLim, iStreet, iMode = T:Info("Batas sekarang"), T:Info("Jalan"), T:Info("Status dinas")
    T:Toggle("Tandai kendaraan ngebut", S.Car, "FHPOver")
    T:Toggle("Tampilkan batas kecepatan di kartu", S.Car, "FHPShowLimit")
    T:Slider("Batas cadangan (MPH)", S.Car, "FHPLimit", 15, 85, 5)
    T:Note("Batas kecepatan dibaca dari atribut asli game Player.SpeedLimit (milik Anda atau pengemudi). Jika tidak tersedia, batas cadangan digunakan. Penanda NGEBUT muncul saat kecepatan melebihi batas (hanya aktif saat bertugas di FHP / Highway).", 64)
    T:Button("SALIN DATA RADAR", function()
        local out = {"== FHP RADAR ==", "Duty FHP: " .. tostring(X.fhpDuty()),
            "SpeedLimit kita: " .. tostring(LP:GetAttribute("SpeedLimit")),
            "MapStreet: " .. tostring(LP:GetAttribute("MapStreet")),
            "Batas sekarang: " .. tostring((X.speedLimitNow())),
            "Batas cadangan: " .. tostring(S.Car.FHPLimit)}
        local me = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if me then
            local n = 0
            for m, e in pairs(Ents) do
                if e.kind == "Car" and m.Parent and n < 8 then
                    local ref = e.ref
                    if ref and ref.Parent then
                        local sp = ref.AssemblyLinearVelocity.Magnitude * 0.626
                        local lim = X.carLimit(e)
                        out[#out + 1] = string.format("%s | %d MPH | limit %s | driver %s", m.Name, math.floor(sp), tostring(lim), tostring(e.driver or "-"))
                        n = n + 1
                    end
                end
            end
        end
        if setclipboard then setclipboard(table.concat(out, "\n")) notify("Data radar disalin") else notify("setclipboard tidak ada") end
    end)

    T:Section("SWAT • Breach & Squad")
    T:Toggle("Marker pintu breach", X.SWAT, "Breach")
    T:Toggle("Marker titik search", X.SWAT, "Search")
    T:Toggle("HUD squad SWAT", X.SWAT, "SquadHud")
    T:Slider("Jarak marker (stud)", X.SWAT, "Range", 30, 320, 10)
    T:Slider("Maksimal marker", X.SWAT, "Max", 2, 16, 1)
    local iSq, iNear, iBr = T:Info("Rekan SWAT"), T:Info("Terdekat"), T:Info("Breach terdekat")
    local list = T:List()
    local function rebuild()
        if token ~= modToken then return end
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local arr = X.swatSquad()
        local carMap = X.unitMap()
        for i, e in ipairs(arr) do
            local pl = e.pl
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, list)
            local ui = X.unitInfoOf(pl, carMap, nil)
            local tag = ui.callsign ~= "" and ("Unit " .. ui.callsign) or tostring(pl:GetAttribute("Unit") or "SWAT")
            local l1 = pl.DisplayName .. "  [" .. tag .. "]"
            local stat = e.hp < 0 and "?" or (e.alive and "siap" or "DOWN")
            local l2 = string.format("%s  |  %s  |  %s", e.hp >= 0 and (e.hp .. "% HP") or "HP ?", math.floor(e.d) .. " m", stat)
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
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(tidak ada rekan SWAT lain yang dinas)", Font = Enum.Font.Gotham, TextSize = 10,
                TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end
    end
    rebuild()
    T:Button("SALIN DATA SWAT", function()
        local out = {"== SWAT ==", "Duty SWAT: " .. tostring(X.swatDuty())}
        local nb = 0
        for pp, b in pairs(X.BreachSet) do
            if b.part and b.part.Parent then
                nb = nb + 1
                out[#out + 1] = b.kind .. " | " .. tostring(b.label) .. " | " .. b.part:GetFullName()
            end
        end
        out[#out + 1] = "Breach terdeteksi: " .. nb
        local arr = X.swatSquad()
        out[#out + 1] = "Squad: " .. (#arr + 1)
        for _, e in ipairs(arr) do out[#out + 1] = string.format("  %s | %dm | %s HP", e.pl.DisplayName, math.floor(e.d), tostring(e.hp)) end
        if setclipboard then setclipboard(table.concat(out, "\n")) notify("Data SWAT disalin") else notify("setclipboard tidak ada") end
    end)
    T:Button("TP KE TITIK TERDEKAT", function()
        local b, d = X.nearestBreach()
        if not b then notify("Belum ada pintu/titik breach terdeteksi (dekati pintu terlebih dahulu)") return end
        task.spawn(function()
            if X.tpTo(b.part.Position + Vector3.new(0, 3, 0)) then
                notify("TP ke " .. tostring(b.kind) .. ": " .. tostring(b.label) .. " (" .. math.floor(d or 0) .. "m)")
            end
        end)
    end)
    T:Note("Marker breach hanya memakai ProximityPrompt asli game (Kick door / Breach / Break window / search spot). Tidak ada remote yang dikirim. HUD squad muncul saat Unit kamu SWAT.", 56)
    task.spawn(function()
        local n = 0
        while token == modToken and running do
            task.wait(1)
            n = n + 1
            pcall(function()
                local lim = X.speedLimitNow()
                iLim.Text = tostring(lim) .. " MPH"
                iStreet.Text = tostring(LP:GetAttribute("MapStreet") or "-")
                iMode.Text = (X.fhpDuty() and "FHP" or "-") .. " / " .. (X.swatDuty() and "SWAT" or "-")
                local arr = X.swatSquad()
                iSq.Text = tostring(#arr) .. " rekan"
                iNear.Text = arr[1] and (arr[1].pl.DisplayName .. " " .. math.floor(arr[1].d) .. "m") or "-"
                local bb, bd = X.nearestBreach()
                iBr.Text = bb and (tostring(bb.label) .. " " .. math.floor(bd) .. "m") or "-"
                if n % 2 == 0 then rebuild() end
            end)
        end
    end)
end

--// ================= MIAMI BEACH (PlaceId 10768372261) =================
--// Data dari scan database map 2026-12-10 (1,6 juta instance). Framework sama dengan Patrol Sim:
--// NPC "Townsperson" (AnimationController + Body/Head, tanpa Humanoid), mobil VC_*, BOLO,
--// Calls, Duty, K9, MapPlusLive.Landmarks. Semua di bawah READ-ONLY: tidak ada remote yang dikirim.
X.MIAMI_ID = 10768372261
X.MIAMI_TEAMS = {"Highway Patrol", "Miami Beach Police", "Miami-Dade Sheriff"}
X.MIAMI_TOOLS = {"BPD022", "BPD045", "BX110", "BX16Mod", "BX9SD", "Baton", "CEW10", "CEW26", "Flare", "Flashlight",
    "GPSDart", "Glock17", "IDCard", "LE6920", "LL12", "LL40", "MDT", "OCSpray", "ProLaser3", "Radio", "STCTO0211",
    "SpikeStrip", "Taser", "TrafficKit"}
X.MIAMI_VEHICLES = {
    {"Explorer FPIU", 4}, {"Tahoe PPV", 4}, {"Charger PPV", 4}, {"Super Duty", 4}, {"Charger 2018", 4},
    {"Crown Victoria", 4}, {"Durango Pursuit", 4}, {"Transit Van", 6}, {"Interceptor Sedan", 4},
    {"Expedition", 4}, {"F-150", 4}, {"Silverado", 4}, {"Tahoe PPV (2015)", 4}, {"Explorer PIU (2016)", 4},
    {"Caprice PPV", 4}, {"Caprice (1989)", 4}, {"Camaro", 2}, {"SWAT ESU", 4}, {"SWAT Tahoe", 4},
    {"SWAT Suburban", 4}, {"SWAT BearCat", 8}, {"Bomb Squad Truck", 4}, {"SWAT Explorer", 4},
    {"Explorer FHP", 4}, {"Charger FHP", 4}, {"Police Motorcycle", 1}, {"Challenger", 2},
    {"Police E-Bike", 1}, {"Mustang", 2}, {"Corvette", 2}, {"Armored Truck", 8},
}
--// Koordinat landmark nyata (x, y, z) dari scan map. Nama sengaja pendek biar muat di kartu.
X.MIAMI_POIS = {
    {"Miami Beach PD HQ", 1300, 8, 200}, {"PD Garage / Motor Pool", 1259, 9, 201},
    {"PD Armory + Lockers", 1299, 6, 158}, {"PD Jail / Booking", 1344, 9, 136},
    {"PD Mugshot / Fingerprint", 1290, 3, 135}, {"PD Patrol / Roll Call", 1322, 6, 169},
    {"PD HQ Monument", 1455, 2, 554}, {"Miami-Dade Sheriff HQ", -2117, 6, 3078},
    {"Sheriff Motor Pool", -1782, 4, 3105}, {"Sheriff Garage / Car Lift", -1830, 3, 3174},
    {"Sheriff Booking + Jail", -1884, 10, 3200}, {"Sheriff Armory / Lockers", -1828, 6, 3267},
    {"Sheriff Patrol / Roll Call", -1902, 8, 3296}, {"FHP HQ", -1734, 20, -1791},
    {"FHP Highway", 2741, 2, -1598}, {"Airport Terminal", -881, 31, 109},
    {"Airport Control Tower", -541, 108, 215}, {"Airport Police Substation", -240, 36, 256},
    {"Airport Police Lot", -323, 26, 362}, {"Airport Parking Garage East", -818, 48, 650},
    {"Airport Parking Garage West", -1128, 48, 650}, {"SkyPalm Airways HQ", -1358, 2, 1205},
    {"County Line Terminal", -1608, 1, 1662}, {"Hospital", 1536, 69, 3336},
    {"Fire Station 7", 1105, 1, 3188}, {"ARFF Station", -1700, 32, 97},
    {"R Fire Station", -2360, 2, 2080}, {"Court", 1682, 1, -224},
    {"City Hall", 2181, 4, 826}, {"Bank", 951, 15, 3050},
    {"Biscayne Mall", 1288, 29, 2462}, {"Hotel Marisol", 1833, 115, -225},
    {"Pier", 779, 7, 2087}, {"Fishing Pier", 2517, 2, -939},
    {"Marina", 2306, 3, 1830}, {"Police Marine Unit", 2180, 2, 240},
    {"Police Air Unit", -55, 1, -61}, {"Gas Station", 1003, 11, 1845},
    {"Mangrove Gas", -1930, 27, 2627}, {"Church", 893, 43, 805},
    {"Storefronts", 1139, 6, -1405}, {"Dealership Showroom", 1845, 22, -1335},
    {"Service Shop", 1736, 13, -1335}, {"Restaurant Lot", 2168, 20, -1498},
    {"Club Pier", 2434, 0, -345}, {"Overlook Plaza", 2381, 1, -1928},
    {"Magic City Tow", -2776, 2, 3470}, {"Pond Bank", -1600, -1, 3135},
    {"Flag Plaza", -2040, 3, 3234}, {"Animal Hospital", -2330, 2, 2480},
}
--// POI profil Patrol Sim/Miami: pakai katalog Miami terbaru; POI lama yang lokasinya
--// tidak terwakili (radius 120 stud) tetap ditambahkan supaya tidak ada tempat yang hilang.
function X.poiList()
    if currentProfile ~= PROFILES.patrol then return X.PSPOIS end
    local out = {}
    for _, p in ipairs(X.MIAMI_POIS) do out[#out + 1] = p end
    for _, p in ipairs(X.PSPOIS) do
        local near = false
        for _, q in ipairs(out) do
            if math.abs(q[2] - p[2]) < 120 and math.abs(q[4] - p[4]) < 120 then near = true break end
        end
        if not near then out[#out + 1] = p end
    end
    return out
end
X.MIAMI_Q = X.MIAMI_Q or {q = ""}

function X.miamiVec(s)
    if typeof(s) == "Vector3" then return s end
    if type(s) ~= "string" then return nil end
    local a, b, c = s:match("([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)")
    if a then return Vector3.new(tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0) end
end

function X.miamiRS(name)
    local ok, v = pcall(function() return X.RS and X.RS:FindFirstChild(name) end)
    return (ok and v) or nil
end

--// BOLO: ModuleScript "Bolo" punya atribut List = kind|id|nama|plat|alasan|ts;...
function X.miamiBolo()
    local out = {}
    local m = X.miamiRS("Bolo")
    local s = m and m:GetAttribute("List")
    if type(s) ~= "string" or s == "" then return out end
    for part in s:gmatch("[^;]+") do
        local f = {}
        for v in (part .. "|"):gmatch("([^|]*)|") do f[#f + 1] = v end
        if #f >= 5 then
            out[#out + 1] = {kind = f[1], id = f[2], name = f[3], plate = f[4], reason = f[5], ts = tonumber(f[6]) or 0}
        end
    end
    return out
end

--// Call aktif: folder "Calls" punya atribut Scene_&lt;id&gt; = "x,y,z" (posisi scene).
function X.miamiCalls()
    local out = {}
    local f = X.miamiRS("Calls")
    if not f then return out end
    for k, v in pairs(f:GetAttributes()) do
        local id = tostring(k):match("^Scene_(.+)$")
        local p = id and X.miamiVec(v)
        if p then out[#out + 1] = {id = id, pos = p} end
    end
    table.sort(out, function(a, b) return tostring(a.id) < tostring(b.id) end)
    return out
end

function X.miamiTeams()
    local out = {}
    local ok, ts = pcall(function() return game:GetService("Teams") end)
    if not ok or not ts then return out end
    for _, t in ipairs(ts:GetTeams()) do out[#out + 1] = {name = t.Name, players = #t:GetPlayers()} end
    table.sort(out, function(a, b) return a.players > b.players or (a.players == b.players and a.name < b.name) end)
    return out
end

--// Katalog mobil: VehicleSpawner.Previews (atribut DisplayName/Seats/Order dari game).
function X.miamiCars()
    local out = {}
    local s = X.miamiRS("VehicleSpawner")
    local f = s and s:FindFirstChild("Previews")
    if not f then return out end
    for _, m in ipairs(f:GetChildren()) do
        local dn = m:GetAttribute("DisplayName")
        if dn then
            out[#out + 1] = {name = tostring(dn), model = m.Name, seats = tonumber(m:GetAttribute("Seats")) or 0,
                order = tonumber(m:GetAttribute("Order")) or 999}
        end
    end
    table.sort(out, function(a, b) return a.order < b.order or (a.order == b.order and a.name < b.name) end)
    return out
end

--// FootChase: tiap Configuration di FootChase.Live punya Route (JSON) berisi titik awal lari.
--// Nama pursuit dicek murah tiap 2 dtk; Route (JSON gede) baru di-parse kalau daftar pursuit berubah.
function X.miamiPursuitNames()
    local out = {}
    local f = X.miamiRS("FootChase")
    f = f and f:FindFirstChild("Live")
    if f then for _, c in ipairs(f:GetChildren()) do out[#out + 1] = c.Name end end
    table.sort(out)
    return table.concat(out, ",")
end
function X.miamiPursuitPos(c, first)
    if not c or not c.Parent then return nil end
    local raw = c:GetAttribute("Route")
    if type(raw) ~= "string" or raw == "" then return nil end
    local ok, d = pcall(function() return X.HttpService:JSONDecode(raw) end)
    if not ok or type(d) ~= "table" or type(d.s) ~= "table" then return nil end
    local seg = first and d.s[1] or d.s[#d.s]
    local p = type(seg) == "table" and seg.p
    if type(p) ~= "table" or #p < 3 then return nil end
    --// p = deret x,y,z. Titik pertama = awal lari, titik terakhir = posisi terbaru.
    local i = first and 1 or (#p - 2)
    return Vector3.new(tonumber(p[i]) or 0, tonumber(p[i + 1]) or 0, tonumber(p[i + 2]) or 0)
end
function X.miamiPursuitBoth(c)
    local raw = c and c.Parent and c:GetAttribute("Route")
    if type(raw) ~= "string" or raw == "" then return nil, nil end
    local ok, d = pcall(function() return X.HttpService:JSONDecode(raw) end)
    if not ok or type(d) ~= "table" or type(d.s) ~= "table" then return nil, nil end
    local function at(seg, takeFirst)
        local p = type(seg) == "table" and seg.p
        if type(p) ~= "table" or #p < 3 then return nil end
        local i = takeFirst and 1 or (#p - 2)
        return Vector3.new(tonumber(p[i]) or 0, tonumber(p[i + 1]) or 0, tonumber(p[i + 2]) or 0)
    end
    return at(d.s[1], true), at(d.s[#d.s], false)
end
function X.miamiPursuits()
    local out = {}
    local f = X.miamiRS("FootChase")
    f = f and f:FindFirstChild("Live")
    if not f then return out end
    for _, c in ipairs(f:GetChildren()) do
        local pos, last = X.miamiPursuitBoth(c)
        out[#out + 1] = {id = c.Name, pos = pos, last = last, ref = c,
            armed = c:GetAttribute("Armed"), knife = c:GetAttribute("Knife"),
            shoot = c:GetAttribute("Shoot"), ditch = c:GetAttribute("Ditch")}
    end
    return out
end

--// Booking / warrant: tiap Configuration di folder "Bookings" punya atribut Entries (JSON).
--// Berat (ratusan entri), jadi hanya dipanggil lewat tombol, bukan tiap frame.
function X.miamiBookings()
    local out = {}
    local f = X.miamiRS("Bookings")
    if not f then return out end
    local n = 0
    for _, c in ipairs(f:GetChildren()) do
        n = n + 1
        if n % 50 == 0 then task.wait() end -- ratusan config: kasih napas biar tidak freeze
        local raw = c:GetAttribute("Entries")
        if type(raw) == "string" and raw ~= "" then
            local ok, arr = pcall(function() return X.HttpService:JSONDecode(raw) end)
            if ok and type(arr) == "table" then
                for _, e in ipairs(arr) do
                    if type(e) == "table" and type(e.charges) == "table" and #e.charges > 0 then
                        out[#out + 1] = {id = c.Name, station = tostring(e.station or "-"), by = tostring(e.by or "-"),
                            charges = e.charges, at = tonumber(e.at) or 0}
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.at > b.at end)
    return out
end

--// Scene hidup: ReplicatedStorage.Duty.State.&lt;id&gt; = Configuration dengan atribut
--// Kind / State / PX / PY / PZ. Ambil cuma state yang "lagi kejadian", bukan parked/booked.
--// Posisi dibaca ulang saat tombol TP diklik (bukan disimpan), jadi tetap akurat walau NPC jalan.
X.MIAMI_SCENE_STATE = {fleeing = true, flee = true, cuffed = true, dead = true, tased = true,
    dazzled = true, handsUp = true, resisting = true, tackled = true}
function X.miamiScenePos(c)
    if not c or not c.Parent then return nil end
    local x, y, z = tonumber(c:GetAttribute("PX")), tonumber(c:GetAttribute("PY")), tonumber(c:GetAttribute("PZ"))
    if x and z then return Vector3.new(x, y or 3, z) end
end
function X.miamiScenes()
    local out = {}
    local d = X.miamiRS("Duty")
    local f = d and d:FindFirstChild("State")
    if not f then return out end
    local me = myRoot()
    for _, c in ipairs(f:GetChildren()) do
        local st = c:GetAttribute("State")
        if type(st) == "string" and X.MIAMI_SCENE_STATE[st] then
            local pos = X.miamiScenePos(c)
            out[#out + 1] = {id = c.Name, state = st, kind = tostring(c:GetAttribute("Kind") or "ped"),
                role = c:GetAttribute("Role"), pos = pos, ref = c,
                d = (pos and me) and (pos - me.Position).Magnitude or 1e9}
        end
    end
    table.sort(out, function(a, b) return a.d < b.d end)
    return out
end

--// Panel Teleport Miami: daftar landmark nyata + pencarian + TP terdekat.
function X.buildMiamiPlaces(T)
    local token = modToken
    T:Section("Tempat Penting Kota (Miami Beach / Patrol Sim)")
    T:Note("Koordinat dari scan map Patrol Sim / Miami Beach (PlaceId 10768372261 & 99890824883215). TP memakai raycast tanah + streaming, jadi aman walau map besar.", 44)
    local list
    local shown = 0
    local rebuild
    T:Input("Cari tempat", X.MIAMI_Q, "q", function() if rebuild then rebuild() end end)
    list = T:List()
    rebuild = function()
        if token ~= modToken then return end
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        shown = 0
        local q = tostring(X.MIAMI_Q.q or ""):lower()
        for _, p in ipairs(X.poiList()) do
            if q == "" or p[1]:lower():find(q, 1, true) then
                shown = shown + 1
                local r = make("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = shown}, list)
                local lb = T:Lbl(r, p[1], UDim2.new(1, -46, 1, 0), UDim2.fromOffset(6, 0))
                lb.TextSize = 10
                local pname, ppos = p[1], Vector3.new(p[2], p[3], p[4])
                T:Small(r, "TP", -38, function()
                    task.spawn(function()
                        if X.tpTo(ppos) then notify("TP: " .. pname) end
                    end)
                end)
            end
        end
        if shown == 0 then
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, list)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "(tidak ada tempat cocok)",
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end
    end
    rebuild()
    T:Button("TP KE TEMPAT TERDEKAT", function()
        task.spawn(function()
            local r0 = myRoot()
            if not r0 then return end
            local best, bd
            for _, p in ipairs(X.poiList()) do
                local d = (Vector3.new(p[2], p[3], p[4]) - r0.Position).Magnitude
                if not bd or d < bd then best, bd = p, d end
            end
            if best and X.tpTo(Vector3.new(best[2], best[3], best[4])) then notify("TP: " .. best[1]) end
        end)
    end)
end

--// Panel Intel Miami: BOLO, call aktif, team online, katalog mobil, tool, booking.
function X.buildMiamiIntel(T)
    local token = modToken
    T:Section("Intel Kota (live, read-only)")
    T:Note("Dibaca langsung dari ReplicatedStorage: Bolo, Calls.Scene_*, Teams, VehicleSpawner, Tools, Bookings. Tidak ada remote yang dikirim.", 46)
    T:Section("BOLO")
    local boloInfo = T:Info("BOLO")
    local boloList = T:List()
    local boloSig = ""
    local function rebuildBolo()
        if token ~= modToken then return end
        local arr = X.miamiBolo()
        local sig = {}
        for _, e in ipairs(arr) do sig[#sig + 1] = e.kind .. "|" .. e.id .. "|" .. e.plate end
        local s = table.concat(sig, ";")
        boloInfo.Text = (#arr == 0) and "Tidak ada BOLO aktif" or (#arr .. " entri BOLO aktif")
        if s == boloSig then return end
        boloSig = s
        for _, c in ipairs(boloList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for i, e in ipairs(arr) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, boloList)
            local kind = (e.kind == "vehicle") and "MOBIL" or "ORANG"
            local lb = T:Lbl(r, kind .. "  " .. e.name .. "\n" .. e.plate .. "  |  " .. e.reason, UDim2.new(1, -6, 1, 0), UDim2.fromOffset(6, 0))
            lb.TextSize = 9
        end
    end
    T:Section("Call Aktif")
    local callInfo = T:Info("Call")
    local callList = T:List()
    local callSig = ""
    local function rebuildCalls()
        if token ~= modToken then return end
        local arr = X.miamiCalls()
        callInfo.Text = (#arr == 0) and "Tidak ada call aktif" or (#arr .. " call aktif")
        local sig = {}
        for _, e in ipairs(arr) do sig[#sig + 1] = tostring(e.id) end
        local s = table.concat(sig, ",")
        if s == callSig then return end
        callSig = s
        for _, c in ipairs(callList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for i, e in ipairs(arr) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, callList)
            local eid, epos = tostring(e.id), e.pos
            local lb = T:Lbl(r, "Call #" .. eid .. "   (" .. math.floor(epos.X) .. ", " .. math.floor(epos.Z) .. ")",
                UDim2.new(1, -44, 1, 0), UDim2.fromOffset(6, 0))
            lb.TextSize = 10
            T:Small(r, "TP", -36, function() task.spawn(function() if X.tpTo(epos, nil, true) then notify("TP: Call #" .. eid) end end) end)
        end
    end
    T:Section("Scene Hidup (Duty.State)")
    local sceneInfo = T:Info("Scene")
    T:Button("TP KE SCENE TERDEKAT", function()
        task.spawn(function()
            local arr = X.miamiScenes()
            local e = arr[1]
            local p = e and X.miamiScenePos(e.ref)
            if p and X.tpTo(p, nil, true) then notify("TP: scene " .. tostring(e.state)) else notify("Tidak ada scene aktif") end
        end)
    end)
    local sceneList = T:List()
    local sceneSig = ""
    local function rebuildScenes()
        if token ~= modToken then return end
        local arr = X.miamiScenes()
        sceneInfo.Text = (#arr == 0) and "Tidak ada scene aktif (semua parked)" or (#arr .. " scene aktif, terdekat " .. math.floor(arr[1].d) .. " m")
        local sig = {}
        for _, e in ipairs(arr) do sig[#sig + 1] = e.id .. ":" .. e.state end
        local s = table.concat(sig, ";")
        if s == sceneSig then return end
        sceneSig = s
        for _, c in ipairs(sceneList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for i, e in ipairs(arr) do
            if i > 20 then break end
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, sceneList)
            local col = C.Accent
            if e.state == "dead" then col = Color3.fromRGB(255, 80, 80)
            elseif e.state == "cuffed" or e.state == "booked" then col = Color3.fromRGB(80, 210, 130)
            elseif e.state == "fleeing" or e.state == "flee" then col = Color3.fromRGB(255, 190, 60) end
            make("Frame", {Size = UDim2.fromOffset(2, 28), BackgroundColor3 = col, BorderSizePixel = 0}, r)
            local tag = e.role and (" " .. tostring(e.role)) or ""
            local lb = T:Lbl(r, string.upper(e.state) .. "  ·  " .. e.kind .. tag .. "  ·  " .. math.floor(e.d) .. " m",
                UDim2.new(1, -44, 1, 0), UDim2.fromOffset(8, 0))
            lb.TextSize = 10
            local ref = e.ref
            T:Small(r, "TP", -36, function()
                task.spawn(function()
                    local p = X.miamiScenePos(ref)
                    if p and X.tpTo(p, nil, true) then notify("TP: scene " .. tostring(ref.Name)) else notify("Scene sudah selesai") end
                end)
            end)
        end
    end
    T:Section("Unit Online per Team")
    T:Note("Team game: " .. table.concat(X.MIAMI_TEAMS, ", "), 24)
    local teamInfo = T:Info("Team")
    T:Section("Katalog Kendaraan")
    local carInfo = T:Info("Kendaraan")
    local carList = T:List()
    local carsBuilt = false
    T:Section("Tool / Senjata")
    T:Note(table.concat(X.MIAMI_TOOLS, ", "), 64)
    T:Section("Pursuit Kaki (FootChase)")
    local pursInfo = T:Info("Pursuit")
    local pursList = T:List()
    local pursSig = ""
    local lastPursNames = nil
    local function rebuildPursuits()
        if token ~= modToken then return end
        local arr = X.miamiPursuits()
        local sig = {}
        for _, e in ipairs(arr) do sig[#sig + 1] = tostring(e.id) end
        local s = table.concat(sig, ";")
        pursInfo.Text = (#arr == 0) and "Tidak ada pursuit kaki aktif" or (#arr .. " pursuit kaki aktif (titik awal lari)")
        if s == pursSig then return end
        pursSig = s
        for _, c in ipairs(pursList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for i, e in ipairs(arr) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, pursList)
            local tags = {}
            if e.armed then tags[#tags + 1] = "ARMED" end
            if e.knife then tags[#tags + 1] = "KNIFE" end
            if e.shoot then tags[#tags + 1] = "SHOOT" end
            if e.ditch then tags[#tags + 1] = "DITCH" end
            local eid, ref = tostring(e.id), e.ref
            local lb = T:Lbl(r, "#" .. eid .. (#tags > 0 and ("  " .. table.concat(tags, " ")) or ""), UDim2.new(1, -104, 1, 0), UDim2.fromOffset(6, 0))
            lb.TextSize = 10
            T:Small(r, "TP", -36, function()
                task.spawn(function()
                    local p = X.miamiPursuitPos(ref, false) or e.pos
                    if p and X.tpTo(p, nil, true) then notify("TP: Pursuit #" .. eid .. " (posisi terbaru)") end
                end)
            end)
            T:Small(r, "AWAL", -70, function()
                task.spawn(function()
                    local p = X.miamiPursuitPos(ref, true) or e.pos
                    if p and X.tpTo(p, nil, true) then notify("TP: Pursuit #" .. eid .. " (awal lari)") end
                end)
            end)
        end
    end
    T:Button("SCAN ULANG PURSUIT", function() task.spawn(rebuildPursuits) end)
    T:Section("Booking / Warrant")
    local bookInfo = T:Info("Booking")
    local bookList = T:List()
    T:Button("PINDAI BOOKING (berat)", function()
        task.spawn(function()
            local arr = X.miamiBookings()
            bookInfo.Text = #arr .. " entri dengan tuduhan"
            for _, c in ipairs(bookList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
            for i, e in ipairs(arr) do
                if i > 12 then break end
                local r = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, bookList)
                local ch = {}
                for _, x in ipairs(e.charges) do ch[#ch + 1] = tostring(x) end
                local lb = T:Lbl(r, e.station .. "  |  " .. e.by .. "\n" .. table.concat(ch, ", "), UDim2.new(1, -6, 1, 0), UDim2.fromOffset(6, 0))
                lb.TextSize = 9
            end
        end)
    end)
    local function refreshInfo()
        local tm = X.miamiTeams()
        local parts = {}
        for _, t in ipairs(tm) do parts[#parts + 1] = t.name .. ": " .. t.players end
        teamInfo.Text = (#tm == 0) and "Teams tidak terbaca" or table.concat(parts, "   |   ")
        local cars = X.miamiCars()
        if #cars == 0 then
            --// fallback kalau Previews belum ke-stream: pakai katalog hasil scan map
            for i, v in ipairs(X.MIAMI_VEHICLES) do cars[#cars + 1] = {name = v[1], seats = v[2], order = i} end
        end
        carInfo.Text = #cars .. " kendaraan terdaftar"
        if not carsBuilt and #cars > 0 then
            carsBuilt = true
            local names = {}
            for i, c in ipairs(cars) do
                if i > 8 then break end
                names[#names + 1] = c.name .. (c.seats and c.seats > 0 and (" (" .. c.seats .. " kursi)") or "")
            end
            if #names > 0 then
                local r = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 1}, carList)
                make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                    Text = table.concat(names, "  |  ") .. " ...", Font = Enum.Font.Gotham, TextSize = 9,
                    TextColor3 = C.Dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left}, r)
            end
        end
    end
    refreshInfo()
    rebuildBolo()
    rebuildCalls()
    rebuildScenes()
    lastPursNames = X.miamiPursuitNames()
    rebuildPursuits()
    task.spawn(function()
        local n = 0
        while token == modToken and running do
            task.wait(2)
            n = n + 1
            pcall(rebuildBolo)
            pcall(rebuildCalls)
            pcall(rebuildScenes)
            --// parse Route cuma kalau daftar pursuit berubah (JSON-nya gede)
            local pn = X.miamiPursuitNames()
            if pn ~= lastPursNames then lastPursNames = pn pcall(rebuildPursuits) end
            if n % 3 == 0 then pcall(refreshInfo) end
        end
    end)
end

--// ---- PROFIL: Patrol Sim / Miami Beach ----
--// Miami Beach = game yang sama dengan Patrol Sim (universe 10768372261 / place 99890824883215),
--// jadi cukup SATU profil. Semua panel Miami (BOLO, Call, Duty.State, FootChase, Booking,
--// landmark kota, POI) dipakai di Patrol Sim; fitur v10.4 tidak ada yang dibuang.
PROFILES.patrol = {name = "Patrol Sim", match = {"patrol", "miami"}, ids = {99890824883215, 10768372261}, build = function()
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
    tc:Segment("Gaya ESP", S.Car, "Style", {"Biasa", "Modern", "Holo", "Neon", "Minimal", "Glass", "Tactical", "Cyber", "Compact", "Medical", "Nameplate", "Premium", "Corner", "Outline", "Command", "Military", "Terminal", "Dashboard", "HUD", "Forensic", "Intelligence"}, function() X.applyStyle(S.Car) end)
    X.cardUI(tc, S.Car)
    tc:Section("Kotak ESP (kustom)")
    tc:Toggle("Box 2D (kotak penuh)", S.Car, "Box2D") tc:Toggle("Box 3D", S.Car, "Box3D") tc:Toggle("Corner box", S.Car, "Corner")
    tc:Toggle("Isi kotak (fill)", S.Car, "Fill")
    tc:Section("Info")
    for _, k in ipairs({"Name", "Distance", "Speed", "Flags", "ShowPolice", "Grappler"}) do tc:Toggle(k, S.Car, k) end
    tc:Toggle("Sembunyikan mobil sipil parkir (CivParked)", S.Car, "HideParked")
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
    tc:Note("Status mobil (CURIAN / EXPIRED / SUSPEND / WARRANT / TANPA ASURANSI) dibaca dari atribut mobil + event Traffic.StopLive/StopEvent/Pursuit. Plat ada di atribut 'Plate', nama model di 'CivModel', warna di 'CivColor'. BOLO dibaca langsung dari ReplicatedStorage.Bolo.", 72)
    X.hookRemotes()
    local tp = Win.AddTab("LAPD DISPATCH", "loc", 2, "game")
    tp:Cat("Kejadian")
    X.buildIncidents(tp)
    tp:Cat("Teleport")
    buildTeleport(tp)
    tp:Cat("Tempat Penting")
    X.buildMiamiPlaces(tp)
    tp:Cat("Intel")
    X.buildMiamiIntel(tp)
    tp:Cat("Helper")
    buildHelper()
    tp:Cat("Unit & Info")
    X.buildUnits(tp)
    tp:Cat("FHP / SWAT")
    X.buildFhpSwat(tp)
    tp:Cat("Info Server")
    tp:Section("Player di Server (full body + isi tas)")
    X.buildPlayerList(tp, true)
    task.spawn(function() if X.waitReady(1) then scan() end end)
end}

--// Alias: config lama yang masih menyimpan pilihan "Miami Beach" tetap masuk ke profil yang sama.
PROFILES.miami = PROFILES.patrol

--// ---- PROFIL: Universal ----
--// ================= RHYTHM SYSTEM v11 (GameId 10583899353) =================
--// Nama node di bawah ini diambil langsung dari dump database game:
--//   PlayerGui.NoteLaneUI.Track.Lane1Rail..Lane5Rail -> note jatuh (Frame "Gem" 39x39 + "HoldBar")
--//   PlayerGui.NoteLaneUI.Track.ReceptorFade1..5.HitContainer.Gem (89x89) -> receptor 5 lane
--//   PlayerGui.NoteLaneUI.Track.HitContainer (LaneNameLabel LEFT/MID/RIGHT/1) -> receptor 2/3/4 lane
--//   InstrumentNameLabel, BreakCountdownLabel, BigJudgmentLabel
--//   ReplicatedStorage.Modules.ChartData (81 modul lagu), ChartLoader, ChartNoteCleaner, NoteLaneUI,
--//   RhythmEngineConfig, InstrumentConfig, ChartAvailability, ChartWeights
--//   RemoteEvent NoteJudgment / ReportRhythmJudgment (TIDAK dipakai; autoplay hanya mengirim input)
--// Keybind nyata: atribut Player "RhythmKeybinds" = {"Five":["X","C","V","B","N"],"Two":["X","C"],...}
--// Catatan: dump adalah snapshot bertemporal; posisi receptor bisa 0 saat di luar lagu. Karena itu
--// garis judge diambil dari Lane<N>Rail (Position + Size Y) dan baru dipakai dari receptor kalau valid.
X.RHS = {V = 2, On = false, Acc = "FULL PERFECT", Miss = 0, WP = 80, WG = 12, WD = 5, Bias = 0, Jit = 0,
    Lead = 2, MaxLate = 96, Input = "AUTO", OnlyPlaying = true, Hold = true}
X.RH = {track = nil, gui = nil, lanes = {}, rec = {}, cands = setmetatable({}, {__mode = "k"}),
    st = setmetatable({}, {__mode = "k"}), holds = {}, held = {}, target = {}, keyNames = {}, keyCodes = {},
    press = 0, miss = 0, fired = 0, info = "idle", tracked = 0, laneCount = 0, speed = 0, modeName = "-"}
do
    local R = X.RH
    R.DEF5 = {"X", "C", "V", "B", "N"}
    R.DEF2 = {"X", "C"}

    --// note asli = Frame "Gem" yang parent-nya Lane<N>Rail. Gem di dalam HitContainer/Receptor = target, bukan note.
    function R.laneOf(d)
        local p = d and d.Parent
        local n = p and p.Name and p.Name:match("^Lane(%d+)Rail$")
        return n and tonumber(n) or nil
    end
    function R.consider(d)
        if not d:IsA("GuiObject") or d.Name ~= "Gem" then return end
        local lane = R.laneOf(d)
        if lane then R.cands[d] = lane end
    end

    function R.keyCode(s)
        if type(s) ~= "string" or s == "" then return nil end
        local ok, kc = pcall(function() return Enum.KeyCode[s] end)
        if ok and kc then return kc end
        ok, kc = pcall(function() return Enum.KeyCode[s:upper()] end)
        if ok and kc then return kc end
        local map = {["leftcontrol"] = "LeftControl", ["leftctrl"] = "LeftControl", ["rightcontrol"] = "RightControl",
            ["space"] = "Space", ["leftshift"] = "LeftShift", ["rightshift"] = "RightShift", ["leftalt"] = "LeftAlt",
            ["up"] = "Up", ["down"] = "Down", ["left"] = "Left", ["right"] = "Right", ["arrowup"] = "Up",
            ["arrowdown"] = "Down", ["arrowleft"] = "Left", ["arrowright"] = "Right", [";"] = "Semicolon", [","] = "Comma",
            ["."] = "Period", ["/"] = "Slash", ["["] = "LeftBracket", ["]"] = "RightBracket", ["'"] = "Quote", ["-"] = "Minus"}
        local nm = map[s:lower()]
        if not nm and #s == 1 then
            local digits = {["1"] = "One", ["2"] = "Two", ["3"] = "Three", ["4"] = "Four", ["5"] = "Five",
                ["6"] = "Six", ["7"] = "Seven", ["8"] = "Eight", ["9"] = "Nine", ["0"] = "Zero",
                ["="] = "Equals", ["`"] = "Backquote", ["\\"] = "BackSlash", [" "] = "Space"}
            nm = digits[s]
        end
        if nm then
            ok, kc = pcall(function() return Enum.KeyCode[nm] end)
            if ok then return kc end
        end
        return nil
    end

    function R.loadKeys()
        local t
        local raw = LP:GetAttribute("RhythmKeybinds")
        if type(raw) == "string" then
            local ok, dec = pcall(function() return X.HttpService:JSONDecode(raw) end)
            if ok and type(dec) == "table" then t = dec end
        end
        local five = (t and type(t.Five) == "table") and t.Five or R.DEF5
        local two = (t and type(t.Two) == "table") and t.Two or R.DEF2
        local n = math.clamp(R.laneCount or 5, 1, 5)
        local names, codes = {}, {}
        for i = 1, n do
            --// sumber utama: teks tombol yang dipasang game di receptor (KeyLabel), sudah ikut bind drum/pad
            local hc = R.rec[i]
            local kl = hc and hc:FindFirstChild("KeyLabel")
            local shown
            if kl and kl:IsA("TextLabel") then
                local txt = kl.Text
                if type(txt) == "string" and #txt >= 1 and #txt <= 12 and txt:find("%S") then shown = txt end
            end
            local s = shown or (n == 2 and two[i]) or five[i] or two[i] or R.DEF5[i]
            names[i] = tostring(s or "?")
            codes[i] = R.keyCode(names[i])
        end
        R.keyNames, R.keyCodes = names, codes
    end

    function R.inputMode()
        local m = X.RHS.Input
        if m == "KEY" or m == "BUTTON" then return m end
        local sim = LP:GetAttribute("SharedInputMode")
        if sim == "Keyboard" then return "KEY" end
        if sim == "Controller" then return "BUTTON" end
        if UIS.TouchEnabled and not UIS.KeyboardEnabled then return "BUTTON" end
        if X.VIM then return "KEY" end
        return "BUTTON"
    end

    --// tembak signal GUI: firesignal dulu (semua koneksi), kalau tidak ada pakai getconnections
    function R.fire(sig, ...)
        local args, n = {...}, select("#", ...)
        if firesignal and pcall(firesignal, sig, table.unpack(args, 1, n)) then return true end
        if getconnections then
            local ok, conns = pcall(getconnections, sig)
            if ok and conns then
                local any = false
                for _, c in ipairs(conns) do
                    if pcall(function() c:Fire(table.unpack(args, 1, n)) end) then any = true end
                end
                if any then return true end
            end
        end
        return false
    end
    function R.fake(hc, state)
        local p = hc.AbsolutePosition + hc.AbsoluteSize / 2
        return {UserInputType = Enum.UserInputType.Touch, UserInputState = state, KeyCode = Enum.KeyCode.Unknown,
            Position = Vector3.new(p.X, p.Y, 0), Delta = Vector3.new(0, 0, 0)}
    end
    function R.keyEvent(i, down)
        local kc, nm = R.keyCodes[i], R.keyNames[i]
        if kc and X.VIM then
            if pcall(function() X.VIM:SendKeyEvent(down, kc, false, game) end) then R.fired = R.fired + 1 return true end
        end
        --// cadangan: fungsi keyboard bawaan executor (getgenv/_G)
        local g = _G
        if getgenv then
            local oke, e = pcall(getgenv)
            if oke and type(e) == "table" then g = e end
        end
        local fn
        if down then fn = g.keypress else fn = g.keyrelease end
        if type(fn) == "function" and nm then
            if pcall(fn, string.lower(nm)) then R.fired = R.fired + 1 return true end
        end
        return false
    end
    --// mode sentuh/controller: pakai signal HitContainer (MouseButton1Down/Up, fallback InputBegan/Ended)
    function R.buttonEvent(i, down)
        local hc = R.rec[i]
        if not hc or not hc.Parent then return false end
        local p = hc.AbsolutePosition + hc.AbsoluteSize / 2
        local ok
        if down then
            ok = R.fire(hc.MouseButton1Down, p.X, p.Y)
            if not ok then ok = R.fire(hc.InputBegan, R.fake(hc, Enum.UserInputState.Begin), false) end
        else
            ok = R.fire(hc.MouseButton1Up, p.X, p.Y)
            if not ok then ok = R.fire(hc.InputEnded, R.fake(hc, Enum.UserInputState.End), false) end
        end
        if ok then R.fired = R.fired + 1 end
        return ok
    end
    function R.down(i)
        if R.held[i] then return false end
        R.held[i] = true
        local ok
        if R.inputMode() == "KEY" then
            ok = R.keyEvent(i, true)
            if not ok then ok = R.buttonEvent(i, true) end
        else
            ok = R.buttonEvent(i, true)
        end
        if not ok then R.held[i] = nil end --// input gagal terkirim: jangan dianggap masih ditahan
        return ok
    end
    function R.up(i)
        if not R.held[i] then return end
        R.held[i] = nil
        if R.inputMode() == "KEY" then
            if not R.keyEvent(i, false) then R.buttonEvent(i, false) end
        else
            R.buttonEvent(i, false)
        end
    end

    --// FULL * = semua note ke grade itu tanpa miss. MIX = pakai slider persen + Miss.
    function R.pick()
        local S = X.RHS
        local a = S.Acc
        local grade
        if a == "FULL PERFECT" then return (math.random() + math.random() - 1) * (S.Jit or 0), false, "P" end
        if a == "FULL GREAT" then grade = "G"
        elseif a == "FULL GOOD" then grade = "D"
        elseif a == "FULL OK" then grade = "O"
        else
            local r = math.random() * 100
            if r < (S.WP or 0) then grade = "P"
            elseif r < (S.WP or 0) + (S.WG or 0) then grade = "G"
            elseif r < (S.WP or 0) + (S.WG or 0) + (S.WD or 0) then grade = "D"
            else grade = "O" end
            if math.random() * 100 < (S.Miss or 0) then return 0, true, "M" end
        end
        local ms = grade == "G" and 34 or (grade == "D" and 76 or 112)
        if math.random() < 0.5 then ms = -ms end
        return ms + (math.random() + math.random() - 1) * (S.Jit or 0), false, grade
    end

    function R.resolve()
        local pg = LP:FindFirstChild("PlayerGui")
        local gui = pg and pg:FindFirstChild("NoteLaneUI")
        R.gui = gui
        local tr = gui and gui:FindFirstChild("Track")
        if tr ~= R.track then
            for i = 1, 8 do if R.held[i] then R.up(i) end end
            R.track = tr
            R.cands, R.st, R.held, R.holds = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"}), {}, {}
            if R.dconn then pcall(function() R.dconn:Disconnect() end) R.dconn = nil end
        end
        --// sambung ulang kalau koneksi lama sudah diputus (ganti profil / muat ulang menu)
        if tr and (not R.dconn or not R.dconn.Connected) then
            for _, d in ipairs(tr:GetDescendants()) do R.consider(d) end
            R.dconn = tr.DescendantAdded:Connect(R.consider)
            table.insert(modConns, R.dconn)
        end
        local list = {}
        if tr then
            for _, c in ipairs(tr:GetChildren()) do
                local n = c.Name:match("^Lane(%d+)Rail$")
                if n and c:IsA("GuiObject") then list[#list + 1] = {idx = tonumber(n), rail = c} end
            end
        end
        table.sort(list, function(a, b) return a.idx < b.idx end)
        R.lanes = list
        R.laneCount = #list
        R.rec = {}
        if tr then
            local direct = {}
            for _, c in ipairs(tr:GetChildren()) do
                if c.Name == "HitContainer" and c:IsA("GuiObject") then direct[#direct + 1] = c end
            end
            for i, l in ipairs(list) do
                local hc, bestArea = nil, 100 --// area < 100 px^2 = receptor belum terpasang / tidak dipakai
                for _, c in ipairs(tr:GetChildren()) do
                    if c.Name == "ReceptorFade" .. i then
                        local h = c:FindFirstChild("HitContainer")
                        if h then
                            local area = h.AbsoluteSize.X * h.AbsoluteSize.Y
                            if area > bestArea then bestArea, hc = area, h end
                        end
                    end
                end
                if not hc then
                    local lx = l.rail.AbsolutePosition.X + l.rail.AbsoluteSize.X / 2
                    local bd = 1e9
                    for _, c in ipairs(direct) do
                        local cx = c.AbsolutePosition.X + c.AbsoluteSize.X / 2
                        local dd = math.abs(cx - lx)
                        if dd < bd then bd, hc = dd, c end
                    end
                end
                R.rec[i] = hc
            end
        end
        R.loadKeys()
    end

    function R.playing()
        local gui, tr = R.gui, R.track
        if not (gui and tr) then return false end
        if gui:IsA("ScreenGui") and not gui.Enabled then return false end
        return tr.Visible and #R.lanes > 0
    end

    --// HoldBar dari dump: bar ada di atas Gem (ekor hold), jadi lepas saat ATAS bar melewati garis.
    function R.holdBar(d, gy)
        local par = d.Parent
        if not par then return nil end
        for _, hb in ipairs(par:GetChildren()) do
            local isBar = hb.Name == "HoldBar" and hb:IsA("GuiObject")
            if isBar and hb.Visible then
                local hp, hs = hb.AbsolutePosition, hb.AbsoluteSize
                local gp, gs = d.AbsolutePosition, d.AbsoluteSize
                local hx = hp.X + hs.X / 2
                local dx = math.abs(hx - (gp.X + gs.X / 2))
                --// jarak vertikal antara kotak bar dan kotak Gem (0 = bersentuhan/tumpang tindih)
                local gap = math.max(0, hp.Y - (gp.Y + gs.Y), gp.Y - (hp.Y + hs.Y))
                if dx < 14 and hs.Y > 4 and gap < 12 then
                    return hb
                end
            end
        end
        return nil
    end

    function R.isHolding(lane)
        local now = os.clock()
        for i = 1, #R.holds do
            local h = R.holds[i]
            if h.lane == lane and h.bar and h.t > now then return true end
        end
        return false
    end

    function R.step(dt)
        local S = X.RHS
        local now = os.clock()
        if now - (R.lastScan or 0) > 0.15 then R.lastScan = now pcall(R.resolve) end
        for k = #R.holds, 1, -1 do
            local h = R.holds[k]
            local done = now >= h.t
            if not done and h.bar then
                if not h.bar.Parent or not h.bar.Visible then done = true
                elseif h.bar.AbsolutePosition.Y >= (h.target or R.target[h.lane] or 0) - 4 then done = true end
            end
            if done then R.up(h.lane) table.remove(R.holds, k) end
        end
        if not S.On then R.info = "OFF" return end
        if S.OnlyPlaying and not R.playing() then R.info = "menunggu lagu" return end
        local tr = R.track
        if not tr or #R.lanes == 0 then R.info = "lane tidak ditemukan" return end

        local targets = {}
        for i, l in ipairs(R.lanes) do
            local rp, rs = l.rail.AbsolutePosition, l.rail.AbsoluteSize
            local base = rp.Y + rs.Y
            local hc = R.rec[i]
            if hc and hc.Parent then
                local cy
                local ring = hc:FindFirstChild("Gem")
                if ring and ring:IsA("GuiObject") then
                    local rg = ring.AbsoluteSize
                    if rg.Y >= 20 and rg.Y <= 220 then cy = ring.AbsolutePosition.Y + rg.Y / 2 end
                end
                if not cy then
                    local hz = hc.AbsoluteSize
                    if hz.Y >= 20 and hz.Y <= 220 then cy = hc.AbsolutePosition.Y + hz.Y / 2 end
                end
                if cy and cy >= rp.Y + rs.Y * 0.5 and cy <= rp.Y + rs.Y * 2.2 then base = cy end
            end
            targets[i] = base
        end
        R.target = targets
        local bias = S.Bias or 0
        local lead = math.max(0, S.Lead or 0)
        local maxLate = math.max(30, S.MaxLate or 96)
        local n, samples, sumv = 0, 0, 0
        for d, lane in pairs(R.cands) do
            if not d.Parent or not d:IsDescendantOf(tr) then
                R.cands[d] = nil
                R.st[d] = nil
            elseif lane and targets[lane] then
                local ps, sz = d.AbsolutePosition, d.AbsoluteSize
                if d.Visible and sz.X >= 6 and sz.Y >= 6 and sz.X < 140 then
                    n = n + 1
                    local gy = ps.Y + sz.Y / 2
                    local st = R.st[d]
                    if not st then
                        local off, miss, grade = R.pick()
                        --// armed=true sejak pertama terlihat: note yang muncul sudah dekat/melewati garis tetap dipencet
                        st = {firstY = gy, lastY = gy, t = now, armed = true, done = false, offMs = off, miss = miss, grade = grade}
                        R.st[d] = st
                    else
                        local el = now - (st.t or now)
                        if el > 0.0004 and el < 0.25 then
                            local v = (gy - st.lastY) / el
                            --// abaikan lompatan posisi (note di-recycle / UI geser) supaya kecepatan tidak meledak
                            if math.abs(v) > 40 and math.abs(v) < 4000 then
                                st.vy = st.vy and (st.vy * 0.7 + v * 0.3) or v
                                sumv = sumv + math.abs(st.vy) samples = samples + 1
                            end
                        end
                        if st.done and gy < st.lastY - 30 then
                            local off, miss, grade = R.pick()
                            st.done, st.armed, st.firstY = false, true, gy
                            st.offMs, st.miss, st.grade = off, miss, grade
                            st.vy = nil
                        end
                        st.lastY, st.t = gy, now
                    end
                    local v = math.abs(st.vy or 0)
                    if v > 40 then R.speed = R.speed > 0 and (R.speed * 0.92 + v * 0.08) or v end
                    local px = (st.offMs or 0) * (v > 40 and v or 650) / 1000
                    local line = targets[lane] + bias + px
                    --// lookahead 12ms: biar tekanan jatuh sedekat mungkin ke garis, bukan setelah lewat 1 frame
                    local look = math.max(4, v * 0.012)
                    if not st.done then
                        if st.firstY and st.firstY > line + maxLate then
                            st.done = true --// note yang sudah jauh lewat garis dianggap selesai (jangan spam)
                        elseif gy >= line - lead - look then
                            st.done = true
                            if st.miss then
                                R.miss = R.miss + 1
                            else
                                --// note beruntun di lane sama: kalau yang ditahan cuma tap, lepas dulu biar bisa dipencet lagi
                                if R.held[lane] and not R.isHolding(lane) then R.up(lane) end
                                if R.down(lane) then
                                    R.press = R.press + 1
                                    local bar = S.Hold and R.holdBar(d, gy) or nil
                                    R.holds[#R.holds + 1] = {lane = lane, bar = bar, t = now + (bar and 6 or 0.035), target = line}
                                end
                            end
                        end
                    end
                end
            end
        end
        if samples > 0 then
            local avg = sumv / samples
            if avg > 40 then R.speed = R.speed > 0 and (R.speed * 0.85 + avg * 0.15) or avg end
        end
        R.tracked = n
        R.modeName = R.inputMode()
        R.info = string.format("%d lane | %d note | %s | %s | %.0fpx/s", #R.lanes, n, R.modeName,
            table.concat(R.keyNames or {}, " "), R.speed or 0)
    end

    function R.dump()
        local L = {"DRAXX rhythm dump " .. os.date("%c"), "PlaceId=" .. tostring(game.PlaceId)
            .. " Touch=" .. tostring(UIS.TouchEnabled) .. " Keyboard=" .. tostring(UIS.KeyboardEnabled)
            .. " Input=" .. tostring(LP:GetAttribute("SharedInputMode"))}
        L[#L + 1] = "RhythmKeybinds=" .. tostring(LP:GetAttribute("RhythmKeybinds"))
        L[#L + 1] = "laneCount=" .. tostring(R.laneCount) .. " keys=" .. table.concat(R.keyNames or {}, ",")
        for i, l in ipairs(R.lanes) do
            L[#L + 1] = string.format("lane %d railY=%.1f railH=%.1f target=%.1f recY=%s", i, l.rail.AbsolutePosition.Y,
                l.rail.AbsoluteSize.Y, R.target[i] or -1, R.rec[i] and tostring(R.rec[i].AbsolutePosition.Y) or "-")
        end
        local m = 0
        for d, lane in pairs(R.cands) do
            if d.Parent then
                m = m + 1
                if m <= 180 then
                    local st = R.st[d]
                    L[#L + 1] = string.format("Gem lane=%s y=%.1f x=%.1f spd=%.0f done=%s", tostring(lane),
                        d.AbsolutePosition.Y + d.AbsoluteSize.Y / 2, d.AbsolutePosition.X,
                        (st and st.vy) or 0, tostring(st and st.done))
                end
            end
        end
        L[#L + 1] = "notes=" .. m .. " press=" .. R.press .. " miss=" .. R.miss .. " event=" .. R.fired
        local ok = pcall(function() writefile("DRAXX_rhythm_dump.txt", table.concat(L, "\n")) end)
        return ok, m
    end
end

PROFILES.rhythm = {name = "Rhythm System", match = {"rhythm system"}, ids = {10583899353}, build = function()
    X.STRICT = false
    --// mode rhythm: ESP / radar / map / aim / autopilot tidak dipakai sama sekali
    G.Enabled = false S.Player.Enabled = false S.NPC.Enabled = false S.Car.Enabled = false
    M.Radar = false M.ThreatHUD = false M.AutoScan = false
    if X.AIM then X.AIM.On = false end
    if X.AP then X.AP.On = false end
    local token = modToken
    local R, RS = X.RH, X.RHS

    --// buang semua tab bawaan LAPD/ESP/map. Yang tersisa hanya HOME, AUTOPLAY, HACK.
    for n, t in pairs(Win.tabs) do
        pcall(function() if t.btn then t.btn:Destroy() end if t.page then t.page:Destroy() end end)
        Win.tabs[n] = nil
    end
    Win.current = nil

    ---------------------------------------------------------------- HOME
    local h = Win.AddTab("HOME", "home", 0, "game")
    h:Cat("Rhythm")
    h:Section("Server Rhythm System")
    local hName, hId = h:Info("Game"), h:Info("Place ID")
    local hInstr, hLane = h:Info("Instrumen"), h:Info("Lane")
    local hKeys, hRec = h:Info("Keybind"), h:Info("Receptor")
    local hState, hFp = h:Info("Autoplay"), h:Info("FULL PERFECT")
    h:Note("Info dibaca dari database game: PlayerGui.NoteLaneUI, ReplicatedStorage.Modules.ChartData, atribut Player.RhythmKeybinds.", 30)
    h:Section("Fitur game (dari dump)")
    h:Note("6 instrumen: Guitar Rhythm, Guitar Lead, Bass, Drum, Keyboard, Piano.\n"
        .. "Mode lane: 2 / 3 / 4 / 5. Lane 5 hanya untuk instrumen 5-lane; Bass & 4-key memakai Lane 1-4.\n"
        .. "Receptor 5-lane: GREEN, RED, YELLOW, BLUE, ORANGE. Mode 3-key: LEFT, MID, RIGHT.\n"
        .. "Chart type: Natural & Spread. Tier: EASY, MEDIUM, HARD, INSANE.\n"
        .. "Note: tap + hold (HoldBar). Ada Star Power, Vibrato, break section, Rock Meter, Streak, Score, Results.", 168)
    h:Section("Database lagu")
    local hSongs, hTier = h:Info("ChartData"), h:Info("Tier")
    hTier.Text = "EASY/MEDIUM/HARD/INSANE"
    h:Note("ReplicatedStorage.Modules.ChartData berisi modul chart per lagu. ChartAvailability dan ChartWeights juga tersedia di ReplicatedStorage.", 34)
    h:Cat("Live")
    h:Section("Status langsung")
    local hPress, hNote, hSpeed = h:Info("Hit / Miss"), h:Info("Note terbaca"), h:Info("Kecepatan note")
    h:Button("COPY INFO SERVER", function()
        copy(table.concat({"DRAXX Rhythm System", "Game: " .. tostring(X.GI and X.GI.Name or game.Name),
            "PlaceId: " .. tostring(game.PlaceId), "Instrumen: " .. tostring(hInstr.Text), "Lane: " .. tostring(hLane.Text),
            "Keybind: " .. tostring(hKeys.Text), "Receptor: " .. tostring(hRec.Text), "ChartData: " .. tostring(hSongs.Text),
            "Autoplay: " .. tostring(hState.Text), "Hit/Miss: " .. tostring(hPress.Text)}, "\n"))
    end)
    h:Section("Aksi")
    h:Button("UNLOAD DRAXX", function() if unload then unload() end end, "primary")
    h:Note("Autoplay hanya mengirim input tombol (keyboard/touch). Tidak memalsukan remote NoteJudgment / ReportRhythmJudgment.", 34)
    task.spawn(function()
        while token == modToken do
            pcall(function()
                hName.Text = tostring(X.GI and X.GI.Name or game.Name)
                hId.Text = tostring(game.PlaceId)
                local tr = R.track
                local il = tr and tr:FindFirstChild("InstrumentNameLabel")
                local attrInstr = LP:GetAttribute("MostlyInstrument")
                local instr = (il and il.Text ~= "" and il.Text) or attrInstr or "-"
                hInstr.Text = tostring(instr)
                hLane.Text = tostring(R.laneCount) .. " lane"
                hKeys.Text = table.concat(R.keyNames or {}, " ")
                local recs = {}
                for i = 1, math.min(R.laneCount, 5) do
                    local hc = R.rec[i]
                    local nl = hc and hc:FindFirstChild("LaneNameLabel")
                    if nl and nl.Text ~= "" then recs[#recs + 1] = nl.Text end
                end
                hRec.Text = #recs > 0 and table.concat(recs, " ") or "-"
                local mods = X.RS:FindFirstChild("Modules")
                local cd = mods and mods:FindFirstChild("ChartData")
                hSongs.Text = cd and (#cd:GetChildren() .. " lagu") or "-"
                hState.Text = RS.On and (R.info or "ON") or "OFF"
                hPress.Text = tostring(R.press) .. " / " .. tostring(R.miss)
                hNote.Text = tostring(R.tracked)
                hSpeed.Text = string.format("%.0f px/s", R.speed or 0)
                local fpv = LP:GetAttribute("FPHits_" .. tostring(attrInstr or instr))
                if fpv == nil then
                    local parts, total = {}, 0
                    for an, av in pairs(LP:GetAttributes()) do
                        if an:find("^FPHits_") and type(av) == "number" then
                            total = total + av
                            parts[#parts + 1] = an:gsub("^FPHits_", "") .. " " .. av
                        end
                    end
                    fpv = #parts > 0 and table.concat(parts, ", ") or total
                end
                hFp.Text = tostring(fpv or 0)
            end)
            task.wait(0.5)
        end
    end)

    ---------------------------------------------------------------- AUTOPLAY
    local tp = Win.AddTab("AUTOPLAY", "loc", 1, "game")
    tp:Cat("Kontrol")
    tp:Section("Kontrol")
    tp:Toggle("AUTOPLAY", RS, "On", function(on) notify(on and "Autoplay ON" or "Autoplay OFF") end)
    tp:Segment("Akurasi", RS, "Acc", {"FULL PERFECT", "FULL GREAT", "FULL GOOD", "FULL OK", "MIX"},
        function(v) notify("Akurasi: " .. v) end)
    tp:Section("Mode MIX (campuran)")
    tp:Slider("Perfect %", RS, "WP", 0, 100, 1)
    tp:Slider("Great %", RS, "WG", 0, 100, 1)
    tp:Slider("Good %", RS, "WD", 0, 100, 1)
    tp:Slider("Miss % (sengaja luput)", RS, "Miss", 0, 20, 1)
    tp:Note("Sisa persen setelah Perfect+Great+Good = OK. Miss hanya aktif di mode MIX. FULL * = semua note ke grade itu, tanpa miss.", 44)
    tp:Section("Timing & input")
    tp:Slider("Geser garis (px, + = telat)", RS, "Bias", -60, 60, 1)
    tp:Slider("Lead (px, tekan sedikit awal)", RS, "Lead", 0, 20, 1)
    tp:Slider("Toleransi telat (px)", RS, "MaxLate", 40, 200, 5)
    tp:Toggle("Hold note", RS, "Hold")
    tp:Segment("Cara input", RS, "Input", {"AUTO", "KEY", "BUTTON"}, function(v) notify("Input: " .. v) end)
    tp:Toggle("Hanya saat lagu berjalan", RS, "OnlyPlaying")
    local stLbl = tp:Info("Status")
    local prLbl = tp:Info("Hit / Miss / Event")
    tp:Section("Diagnostik")
    tp:Button("DUMP STRUKTUR NOTE (saat lagu jalan)", function()
        task.spawn(function()
            local ok, n = R.dump()
            notify(ok and ("Dump: DRAXX_rhythm_dump.txt (" .. tostring(n) .. " note)") or "Gagal menulis dump")
        end)
    end)
    tp:Button("RESET HIT / MISS", function() R.press, R.miss, R.fired = 0, 0, 0 notify("Hitungan direset") end)
    tp:Note("Note dibaca dari Frame Gem di Lane<N>Rail (bukan Gem receptor). Garis judge = cincin receptor (Gem 89x89) kalau terpasang, kalau belum = bawah rail. Hold dihitung dari HoldBar. Kalau terasa terlalu awal/telat, geser 'Geser garis'.\n"
        .. "Input KEY butuh VirtualInputManager (SendKeyEvent) atau keypress/keyrelease dari executor; kalau tidak ada, otomatis coba tombol receptor (BUTTON).", 92)
    table.insert(modConns, RunService.Heartbeat:Connect(function(dt) pcall(R.step, dt) end))
    task.spawn(function()
        while token == modToken do
            pcall(R.resolve)
            if X.RHYTHM_LOCK then
                if G.Enabled then G.Enabled = false end
                if S.Player.Enabled then S.Player.Enabled = false end
                if S.NPC.Enabled then S.NPC.Enabled = false end
                if S.Car.Enabled then S.Car.Enabled = false end
                if M.Radar then M.Radar = false end
                if M.ThreatHUD then M.ThreatHUD = false end
            end
            stLbl.Text = RS.On and R.info or "OFF"
            prLbl.Text = R.press .. " / " .. R.miss .. " / " .. R.fired
            task.wait(0.35)
        end
    end)

    ---------------------------------------------------------------- HACK
    local tk = Win.AddTab("HACK", "visual", 2, "game")
    tk:Cat("Gerak")
    tk:Section("Kecepatan")
    tk:Toggle("Speed Hack", M, "Speed")
    tk:Segment("Metode", M, "SpeedMode", {"CFrame", "Velocity", "WalkSpeed"})
    tk:Slider("Kecepatan", M, "SpeedValue", 16, 250, 1)
    tk:Toggle("Jump Power", M, "JumpOn", function(on)
        if not on then
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.JumpPower = 50 end
        end
    end)
    tk:Slider("Jump Value", M, "JumpValue", 50, 300, 1)
    tk:Toggle("Gravitasi kustom", M, "GravityOn", function(on) if not on then Workspace.Gravity = X.origGravity end end)
    tk:Slider("Gravitasi", M, "GravityValue", 0, 196, 1)
    tk:Toggle("Infinite Jump", M, "InfJump")
    tk:Toggle("Noclip", M, "Noclip")
    tk:Toggle("Click TP (Ctrl + klik)", M, "ClickTP")
    tk:Cat("Terbang")
    tk:Section("Fly")
    tk:Toggle("Enable Fly", M, "Fly", function(on) notify(on and "Fly ON (tombol UP/DN muncul)" or "Fly OFF") end)
    tk:Slider("Fly Speed", M, "FlySpeed", 20, 250, 1)
    tk:Note("Joystick = arah terbang. Tombol UP/DN di kanan layar = naik/turun. PC: E/Space naik, Q/Shift turun.", 40)
    tk:Cat("Tampilan")
    tk:Section("Tampilan")
    tk:Toggle("Watermark + FPS", M, "Watermark")
    tk:Toggle("Crosshair", M, "Crosshair")
    tk:Toggle("FOV kustom", M, "FOV", function(on) if not on then Camera.FieldOfView = 70 end end)
    tk:Slider("FOV Value", M, "FOVValue", 40, 120, 1)
    tk:Toggle("Fullbright", M, "Fullbright", function(on) if not on then X.restoreLighting() end end)
    tk:Toggle("No Fog", M, "NoFog", function(on) if not on then X.restoreLighting() end end)
    tk:Toggle("Anti AFK", M, "AntiAFK")
end}
PROFILES.universal = {name = "Universal", match = {}, ids = {}, build = function()
    X.STRICT = false
    if not X.cfgLoaded then G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = false S.Car.Enabled = false end
    local te = Win.AddTab("ESP", "player", 1, "game")
    te:Cat("Player")
    buildCharTab(te, S.Player, "Player ESP")
    te:Cat("NPC")
    local tn = te
    buildCharTab(tn, S.NPC, "NPC ESP", true)
    local tp = Win.AddTab("LAPD DISPATCH", "loc", 2, "game")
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
        if not b then notify("Buka menu Locker sekali terlebih dahulu (tombol spin belum tersedia)") return end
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

--// ================= SMART AI AUTOPILOT SYSTEM v3 (SELF-DRIVING + TESLA HUD) =================
--// ================= LAPD UNIFIED AUTOPILOT SYSTEM v4 (6 MODULES) =================
--// Arsitektur Terpadu:
--//   1. Navigation Controller (X.AP.Nav)    : Rute GPS / Garis 3D / Titik / Road Cruise + Lookahead
--//   2. Road Detection        (X.AP.Road)   : Klasifikasi Asphalt vs Sidewalk/Kerb/Parking Bay + Lane Center
--//   3. Steering Controller   (X.AP.Steer)  : Pure Pursuit + Cross-Track + Yaw Damping (Zero Zig-Zag)
--//   4. Speed Controller      (X.AP.SpeedCtrl): Kecepatan adaptif tikungan, kelas jalan & lampu lalu lintas
--//   5. Obstacle Detection    (X.AP.Obstacle): Multi-corridor raycast + tracker kendaraan depan (CivCar/Traffic)
--//   6. Recovery System       (X.AP.Recovery): Pemulihan aman jika keluar jalur / tersangkut
X.loadUI(0.35, "Menyiapkan kontrol patroli") task.wait()
X.AP = {
    On = false, Speed = 68, Safe = 14, Smooth = 5, Look = 24,
    Avoid = true, StayRoad = true, FollowRoad = true, Manual = true, Color = false,
    Mode = "Auto", Source = "Auto",
    status = "STANDBY", hudState = "AI STANDBY", gpsStatus = "STANDBY",
    routeStatus = "SIAP PATROLI", obstacleStatus = "CLEAR",
    state = "STANDBY", spdNow = 0, steer = 0, target = nil, distM = nil, turnDir = nil,
    roadClass = "STREET", laneOffset = 0, signalState = "CLEAR",
    manualUntil = 0, rp = nil, rpEx = nil,
    Nav = {}, Road = {}, Steer = {}, SpeedCtrl = {}, Obstacle = {}, Recovery = {},
}

function X.apSet(on)
    local AP = X.AP
    AP.On = on and true or false
    AP.manualUntil = 0
    if AP.On then
        AP.state = "ANALYZING"
        AP.hudState = "INITIALIZING"
        AP.status = "MEMINDAI JALUR..."
        X.apInit()
    else
        X.apStop()
        AP.state = "STANDBY"
        AP.hudState = "AI STANDBY"
        AP.gpsStatus = "STANDBY"
        AP.routeStatus = "SIAP PATROLI"
        AP.obstacleStatus = "CLEAR"
        AP.status = "STANDBY"
        AP.distM = nil
        AP.turnDir = nil
    end
end

function X.apGreenish(c)
    return c.G > 0.45 and c.G > c.R * 1.35 and c.G > c.B * 1.35
end

function X.apGrassy(c)
    return c.G > 0.32 and c.G > c.R * 1.15 and c.G > c.B * 1.25
end

function X.apIsGreen(p)
    if p:IsA("BasePart") and X.apGreenish(p.Color) then return true end
    for _, k in ipairs({"Color", "BorderColor3", "Color3"}) do
        local ok, v = pcall(function() return p[k] end)
        if ok and typeof(v) == "Color3" and X.apGreenish(v) then return true end
    end
    return false
end

function X.apRibbonAdd(o)
    local AP = X.AP
    if not AP.Color then return end
    if o:IsDescendantOf(Players) or (LP.Character and o:IsDescendantOf(LP.Character)) then return end
    local ok = o:IsA("Beam") or o:IsA("Trail") or o:IsA("Path2D")
    if not ok and o:IsA("BasePart") and o.Size.Magnitude < 26 and not o.CanCollide then
        ok = X.apIsGreen(o)
    elseif ok then
        ok = X.apIsGreen(o)
    end
    if not ok then return end
    for _, v in ipairs(AP.ribbons) do if v == o then return end end
    table.insert(AP.ribbons, o)
end

function X.apAdd(o)
    local AP = X.AP
    local nm = o.Name:lower()
    if (o:IsA("BasePart") or o:IsA("Attachment")) and (nm:find("waypoint") or nm:find("navnode") or nm:find("gpspoint") or nm:find("gpsdot") or nm:find("route") or nm:find("path")) then
        for _, v in ipairs(AP.nodes) do if v == o then return end end
        table.insert(AP.nodes, o)
    elseif (o:IsA("BillboardGui") or o:IsA("Beam") or o:IsA("Highlight")) and (nm:find("gps") or nm:find("waypoint") or nm:find("route") or nm:find("nav")) then
        for _, v in ipairs(AP.nodes) do if v == o then return end end
        table.insert(AP.nodes, o)
    end
    X.apRibbonAdd(o)
end

function X.apInit()
    local AP = X.AP
    if AP.init then return end
    AP.init = true
    AP.nodes, AP.ribbons = {}, {}
    X.walk(Workspace, X.apAdd)
    if AP.Color then
        for _, f in ipairs({Workspace.CurrentCamera, LP:FindFirstChild("PlayerGui")}) do
            if f then X.walk(f, X.apRibbonAdd) end
        end
    end
    conn(Workspace.DescendantAdded, X.apAdd)
end

function X.apPoints(origin)
    local AP = X.AP
    local pts, seen = {}, {}
    local function push(v)
        if not v then return end
        local k = math.floor(v.X / 4) .. "," .. math.floor(v.Z / 4)
        if not seen[k] then seen[k] = true pts[#pts + 1] = v end
    end
    if AP.nodes then
        for i = #AP.nodes, 1, -1 do
            local o = AP.nodes[i]
            if not o.Parent then table.remove(AP.nodes, i)
            elseif o:IsA("BasePart") or o:IsA("Attachment") then push(o.WorldPosition or o.Position)
            elseif o:IsA("BillboardGui") and o.Adornee and o.Adornee:IsA("BasePart") then push(o.Adornee.Position)
            elseif o:IsA("Beam") and o.Attachment1 then push(o.Attachment1.WorldPosition) end
        end
    end
    if X.MAP and X.MAP.waypoint and X.MAP.waypoint.pos then push(X.MAP.waypoint.pos) end
    if X.Inc and X.Inc.list then
        for _, e in ipairs(X.Inc.list) do
            if e.sel and e.pos then push(e.pos) end
        end
    end
    if origin then
        table.sort(pts, function(a, b) return (a - origin).Magnitude < (b - origin).Magnitude end)
    end
    return pts
end

function X.apRoutePath()
    local AP = X.AP
    local now = tick()
    if AP.rPath and now - (AP.rPathT or 0) < 0.25 then return AP.rPath end
    AP.rPathT = now
    local wp = X.MAP and X.MAP.waypoint
    if wp and wp.pos then
        if X.MAP.route and #X.MAP.route >= 2 then
            AP.rPath = X.MAP.route
            return AP.rPath
        end
        AP.rPath = {wp.pos}
        return AP.rPath
    end
    if X.MAP and X.MAP.route and #X.MAP.route >= 2 then
        AP.rPath = X.MAP.route
        return AP.rPath
    end
    local r = X.RS:FindFirstChild("Minimap")
    local rf = r and (r:FindFirstChild("Route") or r:FindFirstChild("Path"))
    if rf then
        local out = {}
        for _, c in ipairs(rf:GetChildren()) do
            if c:IsA("BasePart") then out[#out + 1] = c.Position
            elseif c:IsA("Vector3Value") then out[#out + 1] = c.Value end
        end
        if #out >= 2 then AP.rPath = out return out end
    end
    AP.rPath = nil
    return nil
end

function X.apRibbonPath(pos, fwd)
    local AP = X.AP
    if not AP.Color or not AP.ribbons then return nil end
    local pts = {}
    for i = #AP.ribbons, 1, -1 do
        local o = AP.ribbons[i]
        if not o.Parent then table.remove(AP.ribbons, i)
        elseif o:IsA("BasePart") then pts[#pts + 1] = o.Position
        elseif o:IsA("Beam") and o.Attachment0 and o.Attachment1 then
            pts[#pts + 1] = o.Attachment0.WorldPosition
            pts[#pts + 1] = o.Attachment1.WorldPosition
        end
    end
    if #pts < 2 then return nil end
    table.sort(pts, function(a, b) return (a - pos).Magnitude < (b - pos).Magnitude end)
    return pts
end

local function apSamplePath(path, bi, curPt, posY, dist)
    local rem = dist
    local prev = curPt
    for i = bi + 1, #path do
        local nxt = Vector3.new(path[i].X, posY, path[i].Z)
        local sl = (nxt - prev).Magnitude
        if sl >= rem and sl > 0.01 then
            return prev + (nxt - prev) * (rem / sl), i
        end
        rem = rem - sl
        prev = nxt
    end
    local last = path[#path]
    return Vector3.new(last.X, posY, last.Z), #path
end

function X.apWalk(path, pos, look, ribbon)
    local AP = X.AP
    if not path or #path == 0 then return nil end
    if #path == 1 then
        local pt = path[1]
        local d = Vector3.new(pt.X - pos.X, 0, pt.Z - pos.Z).Magnitude
        AP.distM = d
        AP.turnDir = nil
        AP.cornerAng, AP.cornerDist = 0, 999
        return Vector3.new(pt.X, pos.Y, pt.Z), d, d < 16
    end
    local pos2 = Vector3.new(pos.X, pos.Y, pos.Z)
    local bi, bd, bPt, bT = 1, math.huge, nil, 0
    for i = 1, #path - 1 do
        local a = Vector3.new(path[i].X, pos.Y, path[i].Z)
        local b = Vector3.new(path[i + 1].X, pos.Y, path[i + 1].Z)
        local ab = b - a
        local l2 = ab.X * ab.X + ab.Z * ab.Z
        local t = l2 > 0.01 and math.clamp(((pos2.X - a.X) * ab.X + (pos2.Z - a.Z) * ab.Z) / l2, 0, 1) or 0
        local proj = a + ab * t
        local d = (pos2 - proj).Magnitude
        if d < bd then bd, bi, bPt, bT = d, i, proj, t end
    end
    local tgt = apSamplePath(path, bi, bPt, pos.Y, look)
    local remD = (bPt - Vector3.new(path[bi + 1].X, pos.Y, path[bi + 1].Z)).Magnitude
    for i = bi + 1, #path - 1 do
        local a = Vector3.new(path[i].X, pos.Y, path[i].Z)
        local b = Vector3.new(path[i + 1].X, pos.Y, path[i + 1].Z)
        remD = remD + (b - a).Magnitude
    end
    AP.distM = remD

    local maxAng, minCD, turnDir = 0, 999, nil
    local cumD = (bPt - Vector3.new(path[bi + 1].X, pos.Y, path[bi + 1].Z)).Magnitude
    for i = bi + 1, math.min(#path - 1, bi + 6) do
        local p0 = Vector3.new(path[i - 1].X, 0, path[i - 1].Z)
        local p1 = Vector3.new(path[i].X, 0, path[i].Z)
        local p2 = Vector3.new(path[i + 1].X, 0, path[i + 1].Z)
        local v1, v2 = p1 - p0, p2 - p1
        if v1.Magnitude > 1 and v2.Magnitude > 1 then
            local u1, u2 = v1.Unit, v2.Unit
            local dot = math.clamp(u1:Dot(u2), -1, 1)
            local ang = math.acos(dot)
            if ang > maxAng then
                maxAng, minCD = ang, cumD
                local crs = u1.X * u2.Z - u1.Z * u2.X
                if ang > 0.25 then turnDir = crs > 0 and "RIGHT" or "LEFT" end
            end
        end
        cumD = cumD + v2.Magnitude
    end
    AP.cornerAng, AP.cornerDist, AP.turnDir = maxAng, minCD, turnDir
    local endPt = path[#path]
    local endD = Vector3.new(endPt.X - pos.X, 0, endPt.Z - pos.Z).Magnitude
    local done = (bi >= #path - 1 and bT > 0.85) or endD < 15
    return tgt, bd, done
end

function X.apKeys(thr, steer, steerOnly)
    local AP = X.AP
    local vim = X.VIM
    if not vim then return end
    if steerOnly then
        if AP.kW then AP.kW = false pcall(vim.SendKeyEvent, vim, false, Enum.KeyCode.W, false, game) end
        if AP.kS then AP.kS = false pcall(vim.SendKeyEvent, vim, false, Enum.KeyCode.S, false, game) end
    else
        local w = thr > 0.12
        local s = thr < -0.18
        if AP.kW ~= w then AP.kW = w pcall(vim.SendKeyEvent, vim, w, Enum.KeyCode.W, false, game) end
        if AP.kS ~= s then AP.kS = s pcall(vim.SendKeyEvent, vim, s, Enum.KeyCode.S, false, game) end
    end
    local a = steer < -0.15
    local d = steer > 0.15
    if AP.kA ~= a then AP.kA = a pcall(vim.SendKeyEvent, vim, a, Enum.KeyCode.A, false, game) end
    if AP.kD ~= d then AP.kD = d pcall(vim.SendKeyEvent, vim, d, Enum.KeyCode.D, false, game) end
end

function X.apReleaseKeys()
    local AP = X.AP
    local vim = X.VIM
    if not vim then return end
    for _, pair in ipairs({{"kW", Enum.KeyCode.W}, {"kS", Enum.KeyCode.S}, {"kA", Enum.KeyCode.A}, {"kD", Enum.KeyCode.D}}) do
        if AP[pair[1]] then
            AP[pair[1]] = false
            pcall(vim.SendKeyEvent, vim, false, pair[2], false, game)
        end
    end
end

--// ===== MODULE 2: ROAD DETECTION (Patrol Sim Asphalt vs Sidewalk/Kerb/Parking Bay) =====
function X.AP.Road.rayParams()
    local AP = X.AP
    local now = tick()
    if not AP.roadsFolder or now - (AP.worldRefT or 0) > 4 then
        AP.worldRefT = now
        AP.roadsFolder = Workspace:FindFirstChild("City Roads")
        AP.sigFolder = Workspace:FindFirstChild("Traffic Signals")
    end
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
    return AP.rpg
end

function X.AP.Road.classify(p, refY)
    local rp = X.AP.Road.rayParams()
    local hit = Workspace:Raycast(Vector3.new(p.X, p.Y + 8, p.Z), Vector3.new(0, -45, 0), rp)
    if not hit then return "OFF", nil, nil end
    local ins = hit.Instance
    local nm = ins.Name:lower()
    -- Non-drivable City Roads subparts: Sidewalk, Kerb, Bay Kerb, Parking Bay, Bay Stalls, Median, Crosswalk
    if nm:find("sidewalk", 1, true) or nm:find("kerb", 1, true) or nm:find("curb", 1, true)
        or nm:find("parking", 1, true) or nm:find("bay", 1, true) or nm:find("stall", 1, true)
        or nm:find("median", 1, true) or nm:find("trotoar", 1, true) or nm:find("walkway", 1, true)
        or ins:GetAttribute("BayPiece") or ins:GetAttribute("KerbFixTrim") then
        return "SIDEWALK", hit.Position.Y, ins
    end
    if hit.Material == Enum.Material.Concrete or hit.Material == Enum.Material.Pavement or hit.Material == Enum.Material.Cobblestone or hit.Material == Enum.Material.Brick then
        return "SIDEWALK", hit.Position.Y, ins
    end
    if refY and (hit.Position.Y - refY) > 0.45 and hit.Material ~= Enum.Material.Asphalt and nm ~= "asphalt" then
        return "SIDEWALK", hit.Position.Y, ins
    end
    if nm == "asphalt" or nm:find("road", 1, true) or nm:find("street", 1, true) or ins:GetAttribute("FLRoadOrigColor") then
        return "ROAD", hit.Position.Y, ins
    end
    if hit.Material == Enum.Material.Asphalt then
        return "ROAD", hit.Position.Y, ins
    end
    if APOFF[hit.Material] then return "OFF", hit.Position.Y, ins end
    if not ins:IsA("Terrain") and X.apGrassy(ins.Color) then return "OFF", hit.Position.Y, ins end
    return "ROAD", hit.Position.Y, ins
end

function X.apSurface(p, refY)
    local surf, y = X.AP.Road.classify(p, refY)
    return surf, y
end

function X.apOff(p, refY)
    return X.AP.Road.classify(p, refY) ~= "ROAD"
end

-- Compute exact road axis, width, road class & right-hand lane centerline from Asphalt BasePart
function X.AP.Road.laneInfo(pos, fwd)
    local surf, _, ins = X.AP.Road.classify(pos, pos.Y)
    if surf ~= "ROAD" or not ins or not ins:IsA("BasePart") then
        return {onRoad = surf == "ROAD", surface = surf, class = "UNKNOWN", cte = 0}
    end
    local rClass = "STREET"
    local mdl = ins.Parent
    if mdl and mdl.GetAttribute then
        local c = mdl:GetAttribute("Class")
        if type(c) == "string" and c ~= "" then rClass = string.upper(c) end
    end
    -- Junctions are multi-directional; no single lane axis
    if mdl and mdl.Parent and mdl.Parent.Name == "Junctions" then
        return {onRoad = true, surface = "ROAD", class = "JUNCTION", cte = 0, part = ins}
    end
    local sz = ins.Size
    local rcf = ins.CFrame
    local along, cross, width
    if sz.X >= sz.Z then
        along = Vector3.new(rcf.RightVector.X, 0, rcf.RightVector.Z)
        cross = Vector3.new(rcf.LookVector.X, 0, rcf.LookVector.Z)
        width = sz.Z
    else
        along = Vector3.new(rcf.LookVector.X, 0, rcf.LookVector.Z)
        cross = Vector3.new(rcf.RightVector.X, 0, rcf.RightVector.Z)
        width = sz.X
    end
    if along.Magnitude < 0.01 or cross.Magnitude < 0.01 or width < 10 or width > 140 then
        return {onRoad = true, surface = "ROAD", class = rClass, cte = 0, part = ins}
    end
    along = along.Unit
    if along:Dot(fwd) < 0 then along = -along end
    local rightLaneAxis = along:Cross(Vector3.yAxis).Unit
    -- Right-hand lane center (US/LAPD right-side driving: ~24% of asphalt width from center)
    local laneOffset = math.clamp(width * 0.24, 4.5, 16)
    local laneCenter = ins.Position + rightLaneAxis * laneOffset
    local relVec = Vector3.new(pos.X - laneCenter.X, 0, pos.Z - laneCenter.Z)
    local cte = relVec:Dot(rightLaneAxis) -- positive = too far right (near sidewalk), negative = too far left
    return {
        onRoad = true,
        surface = "ROAD",
        class = rClass,
        part = ins,
        along = along,
        rightAxis = rightLaneAxis,
        width = width,
        laneCenter = Vector3.new(laneCenter.X, pos.Y, laneCenter.Z),
        cte = cte,
    }
end

-- Nearest Asphalt road point for Recovery or Road-Cruise
function X.AP.Road.findNearestAsphalt(pos, fwd, maxDist)
    local bestPos, bestScore = nil, -1e9
    local roadsFolder = X.AP.roadsFolder or Workspace:FindFirstChild("City Roads")
    if roadsFolder then
        for _, grp in ipairs({roadsFolder:FindFirstChild("Streets"), roadsFolder:FindFirstChild("Junctions")}) do
            if grp then
                for _, seg in ipairs(grp:GetChildren()) do
                    local asp = seg:FindFirstChild("Asphalt")
                    if asp and asp:IsA("BasePart") then
                        local d = Vector3.new(asp.Position.X - pos.X, 0, asp.Position.Z - pos.Z).Magnitude
                        if d < (maxDist or 180) then
                            local dir = Vector3.new(asp.Position.X - pos.X, 0, asp.Position.Z - pos.Z)
                            local align = dir.Magnitude > 1 and dir.Unit:Dot(fwd) or 1
                            local sc = align * 20 - d * 0.25
                            if sc > bestScore then bestScore, bestPos = sc, asp.Position end
                        end
                    end
                end
            end
        end
    end
    return bestPos
end

--// ===== MODULE 1: NAVIGATION CONTROLLER =====
function X.AP.Nav.resolve(cf, fwd, spd)
    local AP = X.AP
    local look = math.clamp(AP.Look + spd * 0.34, 12, 56)
    local pos = cf.Position

    -- 1. 3D Ribbon
    if AP.Source ~= "Peta GPS" then
        local rb = X.apRibbonPath(pos, fwd)
        if rb then
            local tgt, off, done = X.apWalk(rb, pos, look, true)
            if tgt then
                return {target = tgt, offDist = off, arrived = done and (pos - tgt).Magnitude < 14, gps = "3D ROUTE LOCKED", route = "GARIS 3D (" .. #rb .. ")", mode = "RIBBON"}
            end
        end
    end

    -- 2. GPS Route Path
    local path = X.apRoutePath()
    if path and AP.Source ~= "Garis 3D" then
        local tgt, off, done = X.apWalk(path, pos, look, false)
        if tgt then
            return {target = tgt, offDist = off, arrived = done and (pos - tgt).Magnitude < 14, gps = "GPS LOCKED", route = "ROUTE TRACKING", mode = "GPS"}
        end
    end

    -- 3. Single Waypoint / Incident Pin
    local pts = X.apPoints(pos)
    if #pts > 0 then
        local best, bd
        for _, p in ipairs(pts) do
            local d = Vector3.new(p.X - pos.X, 0, p.Z - pos.Z).Magnitude
            if d < 16 then
                return {target = p, offDist = 0, arrived = true, gps = "ARRIVED", route = "DESTINATION", mode = "POINT"}
            end
            local rel = cf:PointToObjectSpace(p)
            if rel.Z < -2 and d < 240 then
                local sc = math.abs(d - look)
                if not bd or sc < bd then best, bd = p, sc end
            end
        end
        if best then
            return {target = best, offDist = 0, arrived = false, gps = "WAYPOINT LOCKED", route = "TITIK GPS", mode = "POINT"}
        end
        return {target = pts[1], offDist = 0, arrived = false, gps = "WAYPOINT LOCKED", route = "ARAHKAN KE PIN", mode = "POINT"}
    end

    -- 4. Autonomous Road Cruise (Follow Asphalt centerline without GPS)
    if AP.FollowRoad ~= false then
        local lane = X.AP.Road.laneInfo(pos, fwd)
        if lane.onRoad and lane.along then
            local ahead = pos + lane.along * look
            if lane.laneCenter then
                local proj = lane.laneCenter + lane.along * ((pos - lane.laneCenter):Dot(lane.along) + look)
                ahead = Vector3.new(proj.X, pos.Y, proj.Z)
            end
            AP.cornerAng, AP.cornerDist, AP.turnDir = 0, 999, nil
            return {target = ahead, offDist = math.abs(lane.cte or 0), arrived = false, gps = "ROAD CRUISE", route = "PATROLI JALAN (" .. lane.class .. ")", mode = "CRUISE"}
        end
        -- Fallback fan scan only when at junction or unmarked asphalt
        local right = fwd:Cross(Vector3.yAxis)
        local bestAng, bestScore = 0, -1e9
        for k = -4, 4 do
            local rad = math.rad(k * 10)
            local dir = fwd * math.cos(rad) + right * math.sin(rad)
            local s1 = X.AP.Road.classify(pos + dir * (look * 0.5), pos.Y)
            local s2 = X.AP.Road.classify(pos + dir * look, pos.Y)
            local sc = (s1 == "ROAD" and 2.5 or -4) + (s2 == "ROAD" and 3.0 or -4) - math.abs(rad) * 1.6
            if sc > bestScore then bestScore, bestAng = sc, rad end
        end
        if bestScore > 0 then
            local dir = fwd * math.cos(bestAng) + right * math.sin(bestAng)
            return {target = pos + dir * look, offDist = 0, arrived = false, gps = "ROAD CRUISE", route = "PATROLI ASPAL", mode = "CRUISE"}
        end
    end

    return {target = nil, offDist = nil, arrived = false, gps = "NO GPS", route = "PASANG TUJUAN GPS", mode = "IDLE"}
end

--// ===== MODULE 5: OBSTACLE & TRAFFIC SIGNAL DETECTION =====
function X.apPrep(seat)
    local AP = X.AP
    local ex = {}
    if LP.Character then ex[#ex + 1] = LP.Character end
    local car = X.myCar()
    if car then ex[#ex + 1] = car end
    local m = seat:FindFirstAncestorOfClass("Model")
    if m and m ~= car then ex[#ex + 1] = m end
    local rp = AP.rp
    if not rp then
        rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        AP.rp = rp
    end
    AP.rpEx = ex
    rp.FilterDescendantsInstances = ex
end

function X.apCast(origin, dir, range)
    local AP = X.AP
    local rp, ex = AP.rp, AP.rpEx
    local n0 = #ex
    local d = dir * range
    local hit = Workspace:Raycast(origin, d, rp)
    local guard, res, hitCar = 0, range, false
    while hit and guard < 3 do
        local ins = hit.Instance
        local isTerrain = ins:IsA("Terrain")
        if ins.CanCollide and ins.Transparency < 0.95 and math.abs(hit.Normal.Y) < 0.65 and not isTerrain then
            res = hit.Distance
            local mdl = ins:FindFirstAncestorOfClass("Model")
            if mdl and (Ents[mdl] or mdl:FindFirstChildOfClass("VehicleSeat") or mdl:FindFirstChild("DriveSeat")) then
                hitCar = true
            end
            break
        end
        if isTerrain and math.abs(hit.Normal.Y) < 0.5 and hit.Material ~= Enum.Material.Water then
            res = hit.Distance
            break
        end
        guard = guard + 1
        ex[#ex + 1] = ins
        rp.FilterDescendantsInstances = ex
        hit = Workspace:Raycast(origin, d, rp)
    end
    if #ex > n0 then
        for i = #ex, n0 + 1, -1 do ex[i] = nil end
        rp.FilterDescendantsInstances = ex
    end
    return res, hitCar
end

function X.AP.Obstacle.scan(seat, cf, fwd, spd)
    local AP = X.AP
    X.apPrep(seat)
    local right = fwd:Cross(Vector3.yAxis)
    local range = math.clamp(18 + spd * 1.05, 22, 95)
    local origin = cf.Position + Vector3.new(0, 1.5, 0) + fwd * 3.4
    local dC, cCar = X.apCast(origin, fwd, range)
    local dL, lCar = X.apCast(origin - right * 2.3, fwd, range * 0.85)
    local dR, rCar = X.apCast(origin + right * 2.3, fwd, range * 0.85)
    local minD = math.min(dC, dL, dR)
    local hitCar = cCar or lCar or rCar
    local state, tgtSpd, isCar = "CLEAR", nil, hitCar
    local safeGap = AP.Safe + spd * 0.42

    -- Also check tracked Ents vehicles ahead in same lane
    for m, e in pairs(Ents) do
        if e.kind == "Car" and e.ref and e.ref.Parent and m ~= X.myCar() then
            local p = e.ref.Position
            local rel = p - cf.Position
            local fDist = rel:Dot(fwd)
            local lat = math.abs(rel:Dot(right))
            if fDist > 2 and fDist < range and lat < 5.5 then
                isCar = true
                if fDist < minD then
                    minD = fDist
                    local v = e.ref.AssemblyLinearVelocity
                    tgtSpd = math.max(0, Vector3.new(v.X, 0, v.Z).Magnitude)
                end
            end
        end
    end

    if minD < range then
        if minD <= safeGap then
            state = (tgtSpd and tgtSpd < 2) and "STOPPED" or "BLOCKED"
        elseif tgtSpd then
            state = tgtSpd < spd * 0.75 and "SLOW" or "MOVING"
        else
            state = "SLOW"
        end
    end

    -- Check nearby Patrol Sim Traffic Signals ahead
    local sigState = "CLEAR"
    local sigFolder = AP.sigFolder or Workspace:FindFirstChild("Traffic Signals")
    if sigFolder and spd > 4 then
        local now = tick()
        if not AP.sigT or now - AP.sigT > 0.35 then
            AP.sigT = now
            AP.cachedSig = "CLEAR"
            for _, sig in ipairs(sigFolder:GetChildren()) do
                local okp, sp = pcall(sig.GetPivot, sig)
                if okp then
                    local rel = sp.Position - cf.Position
                    local fd = rel:Dot(fwd)
                    local lt = math.abs(rel:Dot(right))
                    if fd > 8 and fd < 48 and lt < 24 then
                        for _, head in ipairs(sig:GetChildren()) do
                            local red = head:FindFirstChild("RED")
                            if red and red:IsA("BasePart") and (red.Material == Enum.Material.Neon or red.Transparency < 0.35) then
                                local hFwd = Vector3.new(head:GetPivot().LookVector.X, 0, head:GetPivot().LookVector.Z)
                                if hFwd.Magnitude > 0.1 and hFwd.Unit:Dot(fwd) < -0.55 then
                                    AP.cachedSig = "RED"
                                    break
                                end
                            end
                        end
                    end
                end
                if AP.cachedSig == "RED" then break end
            end
        end
        sigState = AP.cachedSig or "CLEAR"
    end
    AP.signalState = sigState

    return {
        state = state,
        dist = minD,
        dLeft = dL,
        dRight = dR,
        range = range,
        safeGap = safeGap,
        tgtSpd = tgtSpd,
        isCar = isCar,
        redLight = (sigState == "RED"),
    }
end

--// ===== MODULE 3: STEERING CONTROLLER (Unified Pure Pursuit + Cross-Track + Yaw Damping) =====
function X.AP.Steer.compute(seat, cf, fwd, spd, targetPos, lane, obs, dt)
    local AP = X.AP
    local rel = cf:PointToObjectSpace(targetPos)
    local headingErr = math.atan2(rel.X, -rel.Z)

    -- Gentle lane-centering correction ONLY when on a valid street segment & not sharp cornering
    local cteTerm = 0
    if AP.StayRoad and lane.onRoad and lane.class ~= "JUNCTION" and math.abs(headingErr) < 0.35 then
        cteTerm = math.clamp(-lane.cte * 0.045, -0.22, 0.22)
    end

    -- Soft obstacle nudge only if one side is clearly blocked & other is open
    local obsTerm = 0
    if AP.Avoid and obs.state ~= "CLEAR" and obs.dist < obs.range * 0.65 then
        local diff = (obs.dRight - obs.dLeft)
        if math.abs(diff) > 6 then
            obsTerm = math.clamp((obs.dLeft > obs.dRight and -0.18 or 0.18), -0.2, 0.2)
        end
    end

    local yaw = seat.AssemblyAngularVelocity.Y
    local kp = 1.05 / (0.68 + spd * 0.015)
    local kd = 0.36 / (1 + spd * 0.025)
    local steerRaw = math.clamp(headingErr * kp + cteTerm + obsTerm + yaw * kd, -1, 1)
    if math.abs(steerRaw) < 0.025 then steerRaw = 0 end

    local cur = AP.steer or 0
    local alpha = math.clamp(dt * AP.Smooth * 1.25, 0, 1)
    if steerRaw * cur < -0.02 then alpha = alpha * 0.65 end
    local maxRate = math.clamp(3.8 - spd * 0.018, 1.8, 3.8) * dt
    local nextSteer = cur + math.clamp((steerRaw - cur) * alpha, -maxRate, maxRate)
    AP.steer = nextSteer
    return nextSteer, headingErr
end

--// ===== MODULE 4: SPEED CONTROLLER =====
function X.AP.SpeedCtrl.compute(AP, spd, steer, headingErr, lane, obs)
    local baseMax = AP.Speed
    if lane.class == "LOCAL" then baseMax = math.min(baseMax, baseMax * 0.72)
    elseif lane.class == "BIG" then baseMax = math.min(baseMax, baseMax * 0.88)
    elseif not lane.onRoad then baseMax = math.min(baseMax, baseMax * 0.55) end

    local want = baseMax * (1 - 0.55 * math.abs(steer)) * (1 - 0.32 * math.clamp(math.abs(headingErr) / 1.2, 0, 1))
    local cornerSlowing = false
    if AP.cornerAng and AP.cornerDist and AP.cornerDist < (16 + spd * 1.35) then
        local cFactor = math.clamp(1 - AP.cornerAng / 1.45, 0.26, 1)
        if baseMax * cFactor < want then
            want = baseMax * cFactor
            cornerSlowing = true
        end
    end

    local blocked, obsNear = false, false
    if AP.Avoid and obs.state ~= "CLEAR" then
        obsNear = true
        if obs.dist <= obs.safeGap then
            want, blocked = 0, true
        elseif obs.tgtSpd then
            local matchSpd = math.max(0, obs.tgtSpd - 1.5)
            local ratio = (obs.dist - obs.safeGap) / math.max(2, obs.range - obs.safeGap)
            want = math.min(want, math.max(matchSpd, want * ratio))
        else
            want = math.min(want, want * (obs.dist - obs.safeGap) / math.max(2, obs.range - obs.safeGap))
        end
    end
    if obs.redLight and not obsNear then
        want = math.min(want, 14)
    end
    return want, blocked, obsNear, cornerSlowing
end

--// ===== MODULE 6: RECOVERY SYSTEM & SMART MANUAL THROTTLE HANDOVER =====
X.apTouch = {}
X.apTouchZone = {}
conn(UIS.InputBegan, function(i, gpe)
    if gpe then return end
    if i.UserInputType == Enum.UserInputType.Touch then
        local vp, p = Camera.ViewportSize, i.Position
        if p.Y > vp.Y * 0.45 then
            if p.X < vp.X * 0.42 then
                X.apTouch[i] = tick()
                X.apTouchZone[i] = "steer"
            elseif p.X > vp.X * 0.58 then
                X.apTouch[i] = tick()
                X.apTouchZone[i] = "gas"
            end
        end
    end
end)
conn(UIS.InputEnded, function(i) X.apTouch[i] = nil X.apTouchZone[i] = nil end)

X.AP.Input = {}
function X.AP.Input.read()
    local AP = X.AP
    local now = tick()
    local res = {gas = false, brake = false, steer = false}
    for k, t0 in pairs(X.apTouch) do
        if type(t0) ~= "number" or now - t0 > 5 then
            X.apTouch[k] = nil X.apTouchZone[k] = nil
        else
            local z = X.apTouchZone[k]
            if z == "steer" then res.steer = true
            elseif z == "gas" then res.gas = true end
        end
    end
    if AP.Manual then
        local upDown = UIS:IsKeyDown(Enum.KeyCode.Up)
        local downDown = UIS:IsKeyDown(Enum.KeyCode.Down)
        local leftDown = UIS:IsKeyDown(Enum.KeyCode.Left)
        local rightDown = UIS:IsKeyDown(Enum.KeyCode.Right)
        local wDown = (not AP.kW) and UIS:IsKeyDown(Enum.KeyCode.W)
        local sDown = (not AP.kS) and UIS:IsKeyDown(Enum.KeyCode.S)
        local aDown = (not AP.kA) and UIS:IsKeyDown(Enum.KeyCode.A)
        local dDown = (not AP.kD) and UIS:IsKeyDown(Enum.KeyCode.D)
        if wDown or upDown then res.gas = true end
        if sDown or downDown then res.brake = true end
        if aDown or dDown or leftDown or rightDown then res.steer = true end
    end
    return res
end

function X.apManual()
    local inp = X.AP.Input.read()
    return inp.steer or inp.brake
end

function X.AP.Recovery.step(AP, cf, fwd, spd, want, blocked, obs)
    local now = tick()
    if AP.revUntil and now < AP.revUntil then
        AP.state = "RECOVERING"
        AP.hudState = "RECOVERING ROUTE"
        AP.obstacleStatus = "MUNDUR AMAN"
        AP.status = "RECOVERY: mundur menyelaraskan jalur"
        return true, -0.7, -(AP.revSteer or 0)
    end
    if (want > 6 or blocked) and spd < 1.2 then
        AP.stuckT = AP.stuckT or now
    else
        AP.stuckT = nil
    end
    if AP.stuckT and now - AP.stuckT > (blocked and 4.2 or 2.8) then
        AP.stuckT = nil
        AP.revUntil = now + 1.2
        AP.revSteer = (obs.dLeft > obs.dRight) and -1 or 1
        return true, -0.7, -(AP.revSteer or 0)
    end
    return false, 0, 0
end

--// ===== MASTER VEHICLE CONTROLLER LOOP =====
function X.apStep(dt)
    dt = dt or 0.016
    local AP = X.AP
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then
        AP.state = "ANALYZING"
        AP.hudState = "MASUK KENDARAAN"
        AP.gpsStatus = "STANDBY"
        AP.status = "STANDBY - masuk ke unit patroli"
        AP.spdNow = 0
        X.apReleaseKeys()
        return
    end

    local cf = seat.CFrame
    local vel = seat.AssemblyLinearVelocity
    local spd = Vector3.new(vel.X, 0, vel.Z).Magnitude
    AP.spdNow = spd

    local inp = X.AP.Input.read()
    if inp.steer or inp.brake then
        AP.manualUntil = tick() + 0.45
        AP.steer = 0
    end
    if tick() < (AP.manualUntil or 0) then
        AP.handover = "MANUAL_FULL"
        AP.state = "ANALYZING"
        AP.hudState = "KENDALI MANUAL"
        AP.status = "MANUAL OVERRIDE"
        X.apReleaseKeys()
        return
    end

    local manualGas = AP.Manual and inp.gas
    AP.handover = manualGas and "MANUAL_GAS" or "AUTO"

    local isVS = seat:IsA("VehicleSeat")
    local seatDrive = isVS and AP.Mode ~= "Fisika" and AP.Mode ~= "Tombol"
    local keyDrive = (AP.Mode == "Tombol") or (AP.Mode == "Auto" and not isVS and X.VIM ~= nil)
    local function drive(thr, steer)
        local yieldGas = manualGas or (AP.AutoGas == false)
        if seatDrive then
            pcall(function()
                seat.SteerFloat = steer
                if not yieldGas then seat.ThrottleFloat = thr end
            end)
        elseif keyDrive then
            X.apKeys(thr, steer, yieldGas)
        else
            local root = seat.AssemblyRootPart or seat
            local fl = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
            if fl.Magnitude > 0.01 then
                fl = fl.Unit
                local av = root.AssemblyAngularVelocity
                local rate = steer * 1.65 * math.clamp(spd / 16, 0.30, 1)
                root.AssemblyAngularVelocity = Vector3.new(av.X, -rate, av.Z)
                if not yieldGas then
                    local curV = seat.AssemblyLinearVelocity
                    local sp = thr >= 0 and math.min(AP.Speed, spd + 28 * dt * thr) or math.max(0, spd - 58 * dt * -thr)
                    if thr <= 0 and sp < 1.2 then sp = 0 end
                    root.AssemblyLinearVelocity = Vector3.new(fl.X * sp, curV.Y, fl.Z * sp)
                end
            end
        end
    end

    local fwd0 = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    fwd0 = fwd0.Magnitude > 0.01 and fwd0.Unit or Vector3.zAxis

    -- 1. Navigation + 2. Road Detection
    local nav = X.AP.Nav.resolve(cf, fwd0, spd)
    local lane = X.AP.Road.laneInfo(cf.Position, fwd0)
    AP.gpsStatus = nav.gps
    AP.routeStatus = nav.route
    AP.roadClass = lane.class
    AP.laneOffset = lane.cte or 0

    if nav.arrived then
        AP.state = "ARRIVED"
        AP.hudState = "DESTINATION REACHED"
        AP.obstacleStatus = "CLEAR"
        AP.turnDir = nil
        AP.distM = 0
        AP.status = "ARRIVED AT LOCATION"
        drive(spd > 2 and -1 or 0, 0)
        X.apReleaseKeys()
        return
    end

    -- Recovery target if off-road or no route
    local tgt = nav.target
    local recoveringRoad = false
    if (not tgt or not lane.onRoad) and AP.StayRoad then
        local nearestAsp = X.AP.Road.findNearestAsphalt(cf.Position, fwd0, 160)
        if not lane.onRoad and nearestAsp then
            tgt = Vector3.new(nearestAsp.X, cf.Position.Y, nearestAsp.Z)
            recoveringRoad = true
            AP.routeStatus = "KEMBALI KE ASPAL"
        elseif not tgt and nearestAsp then
            tgt = Vector3.new(nearestAsp.X, cf.Position.Y, nearestAsp.Z)
            AP.gpsStatus = "ROAD RECOVERY"
        end
    end

    if not tgt then
        AP.state = "ANALYZING"
        AP.hudState = "MENUNGGU GPS"
        AP.gpsStatus = "NO GPS"
        AP.routeStatus = "PASANG TUJUAN GPS"
        AP.obstacleStatus = "CLEAR"
        AP.turnDir = nil
        AP.distM = nil
        AP.status = "NO GPS - tentukan tujuan di peta"
        AP.steer = 0
        drive(spd > 2 and -0.45 or 0, 0)
        return
    end

    AP.target = tgt
    -- 5. Obstacle Detection
    local obs = X.AP.Obstacle.scan(seat, cf, fwd0, spd)
    -- 3. Steering Controller
    local steer, headingErr = X.AP.Steer.compute(seat, cf, fwd0, spd, tgt, lane, obs, dt)
    -- 4. Speed Controller
    local want, blocked, obsNear, cornerSlowing = X.AP.SpeedCtrl.compute(AP, spd, steer, headingErr, lane, obs)
    -- 6. Recovery System
    local recActive, recThr, recSteer = X.AP.Recovery.step(AP, cf, fwd0, spd, want, blocked, obs)
    if recActive then
        drive(recThr, recSteer)
        return
    end

    local thr = math.clamp((want - spd) / 8, -1, 1)
    if want <= 0.5 and spd < 2 then thr = 0 end
    drive(thr, steer)

    -- Telemetry & State Mapping
    if blocked then
        AP.state = spd > 2 and "BRAKING" or "OBSTACLE_WAIT"
        AP.hudState = spd > 2 and "BRAKING" or "OBSTACLE DETECTED"
        AP.obstacleStatus = obs.state == "STOPPED" and "KENDARAAN BERHENTI" or (obs.isCar and "KENDARAAN DI DEPAN" or "JALAN TERHALANG")
    elseif obs.redLight then
        AP.state = "SLOWING"
        AP.hudState = "TRAFFIC SIGNAL RED"
        AP.obstacleStatus = "LAMPU MERAH"
    elseif obsNear then
        AP.state = "SLOWING"
        AP.hudState = "IKUTI ARUS LALU LINTAS"
        AP.obstacleStatus = obs.tgtSpd and ("TRAFFIC " .. math.floor(obs.tgtSpd * 0.9) .. " km/j") or "HALANGAN DEPAN"
    elseif recoveringRoad or (nav.offDist and nav.offDist > 16) then
        AP.state = "RECOVERING"
        AP.hudState = "RECOVERING LANE"
        AP.obstacleStatus = lane.surface
    elseif math.abs(steer) > 0.22 or (cornerSlowing and AP.cornerDist and AP.cornerDist < 24) then
        AP.state = "TURNING"
        local dir = AP.turnDir or (steer > 0 and "RIGHT" or "LEFT")
        AP.hudState = dir == "LEFT" and "TURNING LEFT" or "TURNING RIGHT"
        AP.obstacleStatus = "CLEAR"
    elseif cornerSlowing then
        AP.state = "SLOWING"
        AP.hudState = "APPROACHING TURN"
        AP.obstacleStatus = "CLEAR"
    else
        AP.state = "DRIVING"
        AP.hudState = AP.handover == "MANUAL_GAS" and "MANUAL GAS // AUTO STEER" or "AUTONOMOUS PATROL"
        AP.obstacleStatus = "CLEAR"
    end
    if AP.handover == "MANUAL_GAS" and AP.state ~= "DRIVING" then
        AP.hudState = "MANUAL GAS // " .. AP.hudState
    end
    AP.status = string.format("%s | %d km/j | %s", AP.hudState, math.floor(spd * 0.9), lane.class)
end

function X.apStop()
    X.apReleaseKeys()
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if seat and seat:IsA("VehicleSeat") then
        pcall(function() seat.SteerFloat = 0 seat.ThrottleFloat = 0 end)
    end
    X.AP.steer = 0
    X.AP.stuckT = nil
    X.AP.revUntil = nil
end

--// ===== LAPD FLOATING AI CONTROL CENTER =====
function X.apFloat()
    if X.apFloatUI then pcall(function() X.apFloatUI:Destroy() end) end
    local AP = X.AP
    local vp = Camera.ViewportSize
    local W, H = 264, 152
    local x0 = math.clamp(tonumber(M.APX) or (vp.X - W - 16), 8, math.max(8, vp.X - W - 8))
    local y0 = math.clamp(tonumber(M.APY) or math.max(12, vp.Y * 0.5 - H * 0.5), 8, math.max(8, vp.Y - H - 8))

    local f = make("Frame", {
        Name = "DRAXX_APFloat",
        Size = UDim2.fromOffset(W, H),
        Position = UDim2.fromOffset(x0, y0),
        BackgroundColor3 = Color3.fromRGB(10, 14, 22),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Visible = M.APFloat ~= false,
        ZIndex = 40
    }, gui)
    make("UICorner", {CornerRadius = UDim.new(0, 12)}, f)
    local st = make("UIStroke", {Color = C.Accent, Thickness = 1.4, Transparency = 0.25}, f)
    reg(function(c) st.Color = c end)

    local hdr = make("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Color3.fromRGB(14, 20, 32), BorderSizePixel = 0, ZIndex = 41}, f)
    make("UICorner", {CornerRadius = UDim.new(0, 12)}, hdr)
    make("Frame", {Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 14), BackgroundColor3 = Color3.fromRGB(14, 20, 32), BorderSizePixel = 0, ZIndex = 41}, hdr)

    local dot = make("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(10, 9), BackgroundColor3 = C.Dim, BorderSizePixel = 0, ZIndex = 42}, hdr)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)

    make("TextLabel", {Size = UDim2.new(1, -104, 1, 0), Position = UDim2.fromOffset(24, 0), BackgroundTransparency = 1, Text = "LAPD AI AUTOPILOT",
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42}, hdr)

    local gpsLbl = make("TextLabel", {Size = UDim2.fromOffset(92, 26), Position = UDim2.new(1, -98, 0, 0), BackgroundTransparency = 1, Text = "STANDBY",
        Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 42}, hdr)

    local spdLbl = make("TextLabel", {Size = UDim2.fromOffset(74, 42), Position = UDim2.fromOffset(10, 34), BackgroundTransparency = 1, Text = "0",
        Font = Enum.Font.GothamBold, TextSize = 32, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 42}, f)
    make("TextLabel", {Size = UDim2.fromOffset(74, 14), Position = UDim2.fromOffset(10, 74), BackgroundTransparency = 1, Text = "km/jam",
        Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 42}, f)

    local sep = make("Frame", {Size = UDim2.fromOffset(1, 56), Position = UDim2.fromOffset(90, 36), BackgroundColor3 = C.Border, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 42}, f)

    local stateLbl = make("TextLabel", {Size = UDim2.new(1, -106, 0, 18), Position = UDim2.fromOffset(100, 34), BackgroundTransparency = 1, Text = "AI STANDBY",
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42}, f)
    local infoLbl = make("TextLabel", {Size = UDim2.new(1, -106, 0, 16), Position = UDim2.fromOffset(100, 54), BackgroundTransparency = 1, Text = "--  |  LURUS",
        Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42}, f)
    local obsLbl = make("TextLabel", {Size = UDim2.new(1, -106, 0, 16), Position = UDim2.fromOffset(100, 72), BackgroundTransparency = 1, Text = "SENSOR: CLEAR",
        Font = Enum.Font.Code, TextSize = 9, TextColor3 = Color3.fromRGB(95, 225, 165), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42}, f)

    local btn = make("TextButton", {Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, H - 44), BackgroundColor3 = Color3.fromRGB(24, 34, 52),
        Text = "AKTIFKAN LAPD AUTOPILOT", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, f)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    local btnStroke = make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 0.45}, btn)
    reg(function(c) btnStroke.Color = c end)

    btn.MouseButton1Click:Connect(function()
        X.apSet(not AP.On)
        notify(AP.On and "LAPD Autopilot ON" or "LAPD Autopilot OFF")
    end)

    local down, sp0, fp0
    hdr.InputBegan:Connect(function(i)
        if isPress(i) then down, sp0, fp0 = true, i.Position, f.Position end
    end)
    conn(UIS.InputChanged, function(i)
        if down and isMove(i) then
            local d = i.Position - sp0
            local vp2 = Camera.ViewportSize
            f.Position = UDim2.fromOffset(math.clamp(fp0.X.Offset + d.X, 0, vp2.X - W), math.clamp(fp0.Y.Offset + d.Y, 0, vp2.Y - H))
        end
    end)
    conn(UIS.InputEnded, function(i)
        if down and isPress(i) then
            down = false
            M.APX, M.APY = f.Position.X.Offset, f.Position.Y.Offset
        end
    end)

    X.apFloatUI = f
    local lastOn = nil
    task.spawn(function()
        local twInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        while running do
            task.wait(0.18)
            pcall(function()
                f.Visible = M.APFloat ~= false
                if not f.Visible then return end
                local kmh = math.floor((AP.spdNow or 0) * 0.9)
                spdLbl.Text = tostring(kmh)
                stateLbl.Text = AP.hudState or "AI STANDBY"
                gpsLbl.Text = AP.On and (AP.gpsStatus or "NO GPS") or "STANDBY"
                local distTxt = AP.distM and (math.floor(AP.distM) .. "m") or "--"
                local turnTxt = AP.turnDir == "LEFT" and "KIRI" or (AP.turnDir == "RIGHT" and "KANAN" or "LURUS")
                infoLbl.Text = AP.On and (distTxt .. " | " .. turnTxt .. " | " .. (AP.roadClass or "ROAD")) or ("MAKS " .. math.floor(AP.Speed * 0.9) .. " km/j")
                obsLbl.Text = "SENSOR: " .. (AP.obstacleStatus or "CLEAR")
                if AP.state == "OBSTACLE_WAIT" or AP.state == "BRAKING" then
                    obsLbl.TextColor3 = Color3.fromRGB(255, 95, 95)
                    stateLbl.TextColor3 = Color3.fromRGB(255, 110, 110)
                    dot.BackgroundColor3 = Color3.fromRGB(255, 95, 95)
                elseif AP.state == "SLOWING" or AP.state == "RECOVERING" then
                    obsLbl.TextColor3 = Color3.fromRGB(255, 195, 75)
                    stateLbl.TextColor3 = Color3.fromRGB(255, 205, 90)
                    dot.BackgroundColor3 = Color3.fromRGB(255, 195, 75)
                elseif AP.On then
                    obsLbl.TextColor3 = Color3.fromRGB(95, 225, 165)
                    stateLbl.TextColor3 = C.Accent
                    dot.BackgroundColor3 = C.Accent
                else
                    obsLbl.TextColor3 = C.Dim
                    stateLbl.TextColor3 = C.Dim
                    dot.BackgroundColor3 = C.Dim
                end
                gpsLbl.TextColor3 = (AP.On and AP.gpsStatus ~= "NO GPS") and Color3.fromRGB(115, 225, 255) or C.Dim
                if lastOn ~= AP.On then
                    lastOn = AP.On
                    local targetCol = AP.On and C.Accent or Color3.fromRGB(24, 34, 52)
                    local targetTxtCol = AP.On and Color3.fromRGB(8, 12, 18) or C.Text
                    btn.Text = AP.On and "LAPD AUTOPILOT AKTIF (TAP OFF)" or "AKTIFKAN LAPD AUTOPILOT"
                    btn.TextColor3 = targetTxtCol
                    pcall(function() TweenService:Create(btn, twInfo, {BackgroundColor3 = targetCol}):Play() end)
                end
            end)
        end
    end)
end

function X.buildAutopilot(T)
    local AP = X.AP
    T:Section("LAPD Tactical Autopilot (6-Module Controller)")
    T:Toggle("Aktifkan LAPD Autopilot", AP, "On", function(on)
        X.apSet(on)
        notify(on and "LAPD Autopilot ON - Navigation & Road Controller aktif" or "LAPD Autopilot OFF")
    end)
    local stState = T:Info("Status AI")
    local stGps = T:Info("Navigasi & Jalan")
    local stSensor = T:Info("Sensor & Kendaraan")
    local stVeh = T:Info("Info Unit Patroli")
    T:Toggle("Floating AI Control Center", M, "APFloat")
    T:Slider("Kecepatan Maksimum", AP, "Speed", 20, 140, 5)
    T:Slider("Jarak Aman Rem (stud)", AP, "Safe", 6, 30, 1)
    T:Slider("Kehalusan Setir", AP, "Smooth", 1, 10, 1)
    T:Toggle("Obstacle & Traffic Detection", AP, "Avoid")
    T:Toggle("Lane Centering & Anti-Trotoar", AP, "StayRoad")
    T:Toggle("Autonomous Road Cruise (tanpa GPS)", AP, "FollowRoad")
    T:Toggle("Ambil Alih Otomatis (Manual Override)", AP, "Manual")
    T:Segment("Mode Kendali", AP, "Mode", {"Auto", "Fisika", "Tombol"})
    T:Segment("Sumber Navigasi", AP, "Source", {"Auto", "Garis 3D", "Peta GPS"})
    T:Toggle("Deteksi Part Hijau Cadangan", AP, "Color")
    X.apFloat()
    task.spawn(function()
        while running do
            task.wait(0.35)
            pcall(function()
                stState.Text = (AP.hudState or "AI STANDBY") .. " (" .. (AP.state or "IDLE") .. ")"
                local distTxt = AP.distM and (math.floor(AP.distM) .. " m") or "-"
                stGps.Text = (AP.gpsStatus or "NO GPS") .. " | " .. (AP.routeStatus or "-") .. " | Sisa: " .. distTxt
                local ch = LP.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local seat = hum and hum.SeatPart
                local car = seat and seat:FindFirstAncestorOfClass("Model")
                stSensor.Text = (seat and (car and car.Name or seat.Name) or "Di luar unit") .. " | " .. math.floor((AP.spdNow or 0) * 0.9) .. " km/j | " .. (AP.obstacleStatus or "CLEAR")
                if car then
                    local pl = tostring(car:GetAttribute("Plate") or "-")
                    local ag = tostring(car:GetAttribute("Agency") or car:GetAttribute("VC_Agency") or "CIV")
                    local cs = tostring(car:GetAttribute("Callsign") or "-")
                    local els = car:GetAttribute("VC_ELS")
                    local elsTxt = (els == true or (type(els) == "number" and els > 0)) and ("ELS-" .. tostring(els)) or "ELS OFF"
                    local grp = tostring(car:GetAttribute("GrapplerState") or "-")
                    stVeh.Text = string.format("%s | PLAT %s | %s #%s | %s | GRAPPLER: %s", tostring(car:GetAttribute("DisplayName") or car.Name), pl, ag, cs, elsTxt, grp)
                else
                    stVeh.Text = "Masuk ke kendaraan untuk telemetri unit"
                end
            end)
        end
    end)
end

conn(RunService.Heartbeat, function(dt)
    if X.AP.On then pcall(X.apStep, dt) end
    local r = myRoot() if r then pcall(X.mapRecordExplore, r.Position) end
end)

--// ---- deteksi game ----
local function detectProfile(forceAuto)
    --// PlaceId Rhythm System selalu pakai profil rhythm, walau setelan lama menyimpan profil lain
    if game.PlaceId == 10583899353 or game.GameId == 10583899353 then return PROFILES.rhythm end
    if not forceAuto and M.ProfilePick == "Patrol Sim" then return PROFILES.patrol elseif not forceAuto and M.ProfilePick == "Miami Beach" then return PROFILES.miami elseif not forceAuto and M.ProfilePick == "Lifeguard" then return PROFILES.lifeguard elseif not forceAuto and M.ProfilePick == "Rhythm" then return PROFILES.rhythm elseif not forceAuto and M.ProfilePick == "Universal" then return PROFILES.universal end
    local t0 = os.clock()
    while not GI.Ready and os.clock() - t0 < 4 do task.wait(0.1) end
    local name = (GI.Name .. " " .. game.Name):lower()
    for _, key in ipairs({"patrol", "lifeguard", "rhythm"}) do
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
    X.RHYTHM_LOCK = (p == PROFILES.rhythm)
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
            local wait = 2 + math.random()
            if shown() then
                -- clone karakter itu berat: satu clone per 0.5 dtk untuk SELURUH daftar (dulu semua baris clone serentak -> macet di server ramai)
                if os.clock() - (X.avaT or -9) > 0.5 then
                    X.avaT = os.clock()
                    local okc, r = pcall(refresh)
                    ok = okc and r
                    if ok then wait = 25 + math.random() * 15 end
                else
                    wait = 0.3 + math.random() * 0.4
                end
            end
            task.wait(wait)
        end
    end)
    return base
end
--// ---- GEAR / UNIT / PET (Info Server) ----
--// Semua gambar dari aset 3D asli game (bukan gambar karangan):
--//   mobil -> ReplicatedStorage.VehicleSpawner.Previews[CarId]
--//   pet   -> ReplicatedStorage.Animals.Models.K9R / K9 [Variant]
--//   item  -> ReplicatedStorage.ToolPicker.Previews[ToolId]
X.GEAR_LABEL = {
    CEW26 = "Taser", CEW10 = "Taser X2", Baton = "Baton", OCSpray = "OC Spray", Flashlight = "Senter",
    Radio = "Radio", MDT = "MDT", TrafficKit = "Traffic Kit", SpikeStrip = "Spike Strip", ProLaser3 = "ProLaser",
    GPSDart = "GPS Dart", Flare = "Flare", IDCard = "ID Card", Glock17 = "Glock 17", BPD022 = "BPD-022",
    BPD045 = "BPD-045", LE6920 = "BX-16", BX16Mod = "BX-16 Mod", BX110 = "BX-110", BX9SD = "BX-9SD",
    LL12 = "LL-12", LL40 = "LL-40", STCTO0211 = "STCTO-0211"}
X.GEAR_COLOR = {
    SIDEARM = Color3.fromRGB(255, 160, 60), RIFLE = Color3.fromRGB(255, 95, 70), TASER = Color3.fromRGB(255, 220, 70),
    BELT = Color3.fromRGB(120, 200, 255), RADIO = Color3.fromRGB(80, 230, 140), MDT = Color3.fromRGB(90, 170, 255),
    TRAFFIC = Color3.fromRGB(255, 190, 80), ROADSIDE = Color3.fromRGB(255, 150, 80), DUTY = Color3.fromRGB(170, 180, 200),
    SWAT = Color3.fromRGB(200, 150, 255)}
X.PET_VARIANT = {GERMAN_SHEPHERD = "Shepherd", SHEPHERD = "Shepherd", DOBERMAN = "Doberman",
    LABRADOR = "Labrador", ROTTWEILER = "Rottweiler"}
--// nama mobil (atribut DisplayName / MotorPoolCar) -> nama model di VehicleSpawner.Previews (data asli dump)
X.CAR_NAME_ID = {
    ["Explorer PIU (2016)"] = "Explorer16", ["Interceptor Sedan"] = "FPIS", ["Caprice PPV"] = "Caprice",
    ["Tahoe PPV (2015)"] = "Tahoe15", ["Charger PPV"] = "Charger_PPV", ["Transit Van"] = "Transit",
    ["SWAT Explorer"] = "ExplorerSWAT"}

function X.gearInfo(p)
    local ch = p.Character
    local held = ch and ch:FindFirstChildOfClass("Tool")
    local out, seen = {}, {}
    local function add(t, isHeld)
        if not t then return end
        local nm = t.Name
        local id = t:GetAttribute("ToolId") or nm
        local grp = t:GetAttribute("ToolGroup") or ""
        local key = tostring(id) .. "|" .. tostring(nm)
        if seen[key] then return end
        seen[key] = true
        out[#out + 1] = {name = nm, id = tostring(id), group = tostring(grp), held = isHeld and true or false}
    end
    if held then add(held, true) end
    local bp = p:FindFirstChildOfClass("Backpack")
    if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then add(t, false) end end end
    if #out == 0 then
        local raw = p:GetAttribute("ToolLoadout")
        if type(raw) == "string" and raw ~= "" then
            local ok, dec = pcall(function() return X.HttpService:JSONDecode(raw) end)
            if ok and type(dec) == "table" then
                for cat, v in pairs(dec) do
                    if cat ~= "ORDER" and type(v) == "table" then
                        for _, n in ipairs(v) do
                            if type(n) == "string" and n ~= "" then
                                local key = n .. "|" .. n
                                if not seen[key] then
                                    seen[key] = true
                                    out[#out + 1] = {name = n, id = n, group = tostring(cat), held = false}
                                end
                            end
                        end
                    end
                end
            end
        end
        local sd = p:GetAttribute("Sidearm")
        if type(sd) == "string" and sd ~= "" then
            local key = sd .. "|" .. sd
            if not seen[key] then seen[key] = true out[#out + 1] = {name = sd, id = sd, group = "SIDEARM", held = false} end
        end
    end
    table.sort(out, function(a, b)
        if a.held ~= b.held then return a.held end
        return tostring(a.id):lower() < tostring(b.id):lower()
    end)
    return held, out
end
function X.playerTools(p)
    local _, gear = X.gearInfo(p)
    local names = {}
    for _, g in ipairs(gear) do names[#names + 1] = g.name end
    return gear[1] and gear[1].name or nil, names
end
function X.toolText(p)
    local _, gear = X.gearInfo(p)
    if #gear == 0 then return "(tas tidak terlihat)" end
    local out = {}
    for _, g in ipairs(gear) do out[#out + 1] = (g.held and "> " or "- ") .. g.name end
    return table.concat(out, "\n")
end

--// Mobil dinas pemain: model di Workspace root yang punya atribut DutyUnit / OwnerId / DriverId = UserId.
function X.unitMap()
    local map = {}
    local function put(uid, m) uid = tonumber(uid) if uid and map[tostring(uid)] == nil then map[tostring(uid)] = m end end
    --// Prioritas: mobil dinas (DutyUnit) dulu, baru OwnerId/DriverId (hanya kalau memang model kendaraan).
    for _, m in ipairs(Workspace:GetChildren()) do
        if m:IsA("Model") then put(m:GetAttribute("DutyUnit"), m) end
    end
    for _, m in ipairs(Workspace:GetChildren()) do
        if m:IsA("Model") and (m:GetAttribute("CarId") ~= nil or m:GetAttribute("Callsign") ~= nil) then
            put(m:GetAttribute("DriverId"), m)
        end
    end
    return map
end
--// Pet K9: World.K9Units, atribut K9Owner = UserId (fallback nama K9_&lt;player&gt;).
function X.petMap()
    local map = {}
    local f = Workspace:FindFirstChild("K9Units")
    if f then
        for _, m in ipairs(f:GetChildren()) do
            if m:IsA("Model") then
                local uid = tonumber(m:GetAttribute("K9Owner"))
                if uid then map[tostring(uid)] = m end
                local nm = m.Name:match("^K9_(.+)$")
                if nm and not map["name:" .. nm:lower()] then map["name:" .. nm:lower()] = m end
            end
        end
    end
    return map
end
function X.unitInfoOf(p, carMap, petMap)
    local u = {carId = "", callsign = "", plate = "", agency = "", role = "", carName = ""}
    local m = carMap and carMap[tostring(p.UserId)]
    if m then
        u.car = m
        u.carId = tostring(m:GetAttribute("CarId") or "")
        u.carName = tostring(m:GetAttribute("DisplayName") or m.Name)
        u.callsign = tostring(m:GetAttribute("Callsign") or "")
        u.plate = tostring(m:GetAttribute("Plate") or "")
        u.agency = tostring(m:GetAttribute("Agency") or p:GetAttribute("Agency") or "")
    end
    if u.callsign == "" then
        local un = p:GetAttribute("UnitNo")
        if un ~= nil then u.callsign = tostring(un) end
    end
    if u.callsign == "" then
        local cs = p:GetAttribute("Callsign")
        if cs ~= nil then u.callsign = tostring(cs) end
    end
    local ch = p.Character
    u.role = tostring((ch and ch:GetAttribute("Unit")) or p:GetAttribute("Unit") or "")
    local pm = petMap and (petMap[tostring(p.UserId)] or petMap["name:" .. p.Name:lower()])
    if pm then
        u.pet = pm
        u.petName = tostring(pm:GetAttribute("K9Name") or p:GetAttribute("K9Name") or "")
        u.petBreed = tostring(pm:GetAttribute("K9Breed") or "")
        u.petVariant = tostring(pm:GetAttribute("Variant") or "")
        u.petSpecies = tostring(pm:GetAttribute("Species") or "K9")
        if u.petName == "" then u.petName = (pm.Name:match("^K9_(.+)$") or pm.Name) end
        local lk = p:GetAttribute("K9Look")
        if type(lk) == "string" and lk ~= "" then
            local ok, d = pcall(function() return X.HttpService:JSONDecode(lk) end)
            if ok and type(d) == "table" then
                if u.petName == "" and d.name then u.petName = tostring(d.name) end
                if u.petBreed == "" and d.breed then u.petBreed = tostring(d.breed) end
            end
        end
        if u.petBreed == "" then u.petBreed = u.petVariant end
        if u.petVariant == "" then u.petVariant = X.PET_VARIANT[u.petBreed] or "" end
    end
    return u
end

--// Preview 3D: clone model asli game, taruh di ViewportFrame. Antrean global biar tidak freeze.
X.previewCache = X.previewCache or {}
X.shotQ = X.shotQ or {}
function X.previewModel(kind, key)
    if type(key) ~= "string" or key == "" then return nil end
    local ck = kind .. "|" .. key
    local found = X.previewCache[ck]
    if found ~= nil then return (found ~= false) and found or nil end
    pcall(function()
        if kind == "car" then
            local pv = X.RS:FindFirstChild("VehicleSpawner")
            pv = pv and pv:FindFirstChild("Previews")
            found = pv and pv:FindFirstChild(key)
        elseif kind == "tool" then
            local pv = X.RS:FindFirstChild("ToolPicker")
            pv = pv and pv:FindFirstChild("Previews")
            found = pv and pv:FindFirstChild(key)
        elseif kind == "pet" then
            local ms = X.RS:FindFirstChild("Animals")
            ms = ms and ms:FindFirstChild("Models")
            for _, f in ipairs({"K9R", "K9"}) do
                local fd = ms and ms:FindFirstChild(f)
                local m = fd and fd:FindFirstChild(key)
                if m then found = m break end
            end
            if not found and ms then
                for _, sp in ipairs(ms:GetChildren()) do
                    local m = sp:FindFirstChild(key)
                    if m then found = m break end
                end
            end
        end
    end)
    if found then X.previewCache[ck] = found end
    return found
end
X.ASSET = {cache = {}}

function X.ASSET.resolveIcon(obj)
    if not obj then return nil end
    local ck = obj:GetFullName()
    if X.ASSET.cache[ck] ~= nil then return X.ASSET.cache[ck] or nil end
    local found = nil
    pcall(function()
        for _, attr in ipairs({"Image", "Icon", "Thumbnail", "AssetId", "TextureId", "ImageId"}) do
            local v = obj:GetAttribute(attr)
            if v ~= nil and tostring(v) ~= "" and tostring(v) ~= "0" then
                local s = tostring(v)
                local num = s:match("^(%d+)$") or s:match("rbxassetid://(%d+)")
                found = num and ("rbxthumb://type=Asset&id=" .. num .. "&w=420&h=420") or s
                break
            end
        end
        if not found then
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                    if type(d.Image) == "string" and d.Image ~= "" then
                        local num = d.Image:match("rbxassetid://(%d+)")
                        found = num and ("rbxthumb://type=Asset&id=" .. num .. "&w=420&h=420") or d.Image
                        break
                    end
                end
            end
        end
    end)
    X.ASSET.cache[ck] = found or false
    return found
end

--// Foto katalog mobil asli game: PlayerGui.MotorPool.Panel.Grid.<Mobil>.Shot.Box.Photo (dump DB, 15 kendaraan).
X.MPHOTO = {
    Bearcat2 = "rbxassetid://114947022480576", BombSquad = "rbxassetid://121418257341170", Caprice = "rbxassetid://77131747313168",
    Charger_PPV = "rbxassetid://136267773653574", Expedition = "rbxassetid://101307016731939", Explorer16 = "rbxassetid://126446186442679",
    ExplorerSWAT = "rbxassetid://99161870102725", FPIS = "rbxassetid://118937943738347", PoliceEbike = "rbxassetid://116209142405191",
    PoliceHarley = "rbxassetid://77322227304302", SuperDuty = "rbxassetid://97229697422704", Tahoe15 = "rbxassetid://136155245988168",
    TahoeSWAT = "rbxassetid://84839572370622", Tahoe_PPV = "rbxassetid://87473100985203", Transit = "rbxassetid://93691366737980",
}
X.MPHOTO_ALIAS = {
    explorerpiu2016 = "Explorer16", interceptorsedan = "FPIS", caprice = "Caprice", capriceppv = "Caprice", tahoeppv2015 = "Tahoe15",
    chargerppv = "Charger_PPV", transitvan = "Transit", swatexplorer = "ExplorerSWAT", swattahoe = "TahoeSWAT", tahoeppv = "Tahoe_PPV",
    bombsquadtruck = "BombSquad", bomb = "BombSquad", bearcat = "Bearcat2", policemotorcycle = "PoliceHarley", policeebike = "PoliceEbike",
}
function X.carCatalogPhoto(name)
    if type(name) ~= "string" or name == "" then return nil end
    local key = X.MPHOTO[name] and name
    if not key then
        local n = name:lower():gsub("[^%w]", "")
        key = X.MPHOTO_ALIAS[n]
        if not key then
            for k in pairs(X.MPHOTO) do if k:lower():gsub("[^%w]", "") == n then key = k break end end
        end
    end
    if not key then return nil end
    -- baca langsung dari katalog yang sedang dimuat game kalau ada (selalu cocok dengan versi game terbaru)
    local live
    pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        local g = pg and pg:FindFirstChild("MotorPool")
        g = g and g:FindFirstChild("Panel")
        g = g and g:FindFirstChild("Grid")
        local it = g and g:FindFirstChild(key)
        local ph = it and it:FindFirstChild("Photo", true)
        if ph and ph:IsA("ImageLabel") and ph.Image ~= "" then live = ph.Image end
    end)
    return live or X.MPHOTO[key]
end
function X.previewBox(parent, kind, key, w, h, x, y, fallback)
    local holder = make("Frame", {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x or 0, y or 0),
        BackgroundColor3 = C.Item, BorderSizePixel = 0, ClipsDescendants = true}, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, holder)
    make("UIAspectRatioConstraint", {AspectRatio = (h > 0) and (w / h) or 1}, holder)
    if kind == "car" then
        local pid = X.carCatalogPhoto(tostring(key or "")) or X.carCatalogPhoto(tostring(fallback or ""))
        if pid then
            holder.BackgroundColor3 = Color3.fromRGB(13, 16, 21)
            make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = pid, ScaleType = Enum.ScaleType.Fit,
                ResampleMode = Enum.ResamplerMode.Default}, holder)
            return holder
        end
    end
    local mdl = X.previewModel(kind, tostring(key or ""))
    local ph = make("TextLabel", {Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundTransparency = 1,
        Text = "...", Font = Enum.Font.GothamBold, TextSize = math.clamp(math.floor(h * 0.35), 7, 12),
        TextColor3 = C.Dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 1}, holder)
    if not mdl then
        ph.Text = tostring(fallback or "?"):sub(1, 12)
        return holder
    end
    local iconUrl = X.ASSET.resolveIcon(mdl)
    if iconUrl then
        local img = make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = iconUrl,
            ScaleType = Enum.ScaleType.Fit, ResampleMode = Enum.ResamplerMode.Default, ZIndex = 2}, holder)
        task.delay(6, function()
            if img.Parent and not img.IsLoaded then img.Visible = false ph.Text = tostring(fallback or "?"):sub(1, 10) end
        end)
        return holder
    end
    local vf = make("ViewportFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        Ambient = Color3.fromRGB(235, 235, 240), LightColor = Color3.fromRGB(255, 255, 255),
        LightDirection = Vector3.new(-0.4, -0.9, -0.5), ZIndex = 2}, holder)
    local wm = Instance.new("WorldModel") wm.Parent = vf
    local cam = Instance.new("Camera") cam.FieldOfView = 26 cam.Parent = vf vf.CurrentCamera = cam
    table.insert(X.shotQ, function()
        if not holder.Parent then return end
        local ok, cl = pcall(function() return mdl:Clone() end)
        if not ok or not cl then ph.Text = tostring(fallback or "?"):sub(1, 10) return end
        for _, d in ipairs(cl:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight")
                or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("BillboardGui") or d:IsA("SurfaceGui")
                or d:IsA("Highlight") or d:IsA("ForceField") or d:IsA("Constraint") then
                pcall(function() d:Destroy() end)
            elseif d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
            end
        end
        if cl:IsA("Model") then pcall(function() cl:PivotTo(CFrame.new()) end) end
        local okb, cf, sz = pcall(function() return cl:GetBoundingBox() end)
        if not okb or not cf then pcall(function() cl:Destroy() end) ph.Text = tostring(fallback or "?"):sub(1, 10) return end
        cl.Parent = wm
        ph.Visible = false
        local rr = math.max(sz.Magnitude * 1.25, 0.5)
        cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(rr * 0.78, rr * 0.42, rr * 0.82), cf.Position)
    end)
    if not X.shotRun then
        X.shotRun = true
        task.spawn(function()
            while running do
                local f = table.remove(X.shotQ, 1)
                if f then pcall(f) task.wait(0.025) else task.wait(0.25) end
            end
        end)
    end
    return holder
end

--// Daftar pemain: avatar in-game, unit + nomor unit + gambar mobil, pet + gambar, inventory + ikon.
function X.posInfo(p)
    local ch = p.Character
    local ps, src, age, why = X.playerPos(p)
    if not ps then return "POSISI TIDAK TERSEDIA: " .. tostring(why), nil end
    local me = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local d = me and math.floor((me.Position - ps).Magnitude) or nil
    local st = p:GetAttribute("MapStreet")
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local hp = hum and (math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth) .. " HP") or nil
    return (src == "LIVE" and "POS " or ("LAST KNOWN (" .. math.floor(age) .. "s) ")) .. math.floor(ps.X) .. ", " .. math.floor(ps.Y) .. ", " .. math.floor(ps.Z)
        .. (st and ("  |  " .. tostring(st)) or "") .. (d and ("  |  " .. d .. " m") or "") .. (hp and ("  |  " .. hp) or ""), ps
end
function X.buildPlayerList(T, ingame)
    if ingame and T.Wide then T:Wide() end
    local mon = ingame and T:Raw(1) or nil
    local list = T:List()
    --// ===== POV MONITOR: layar kecil di UI DRAXX, kamera dari kepala player target (tidak mengubah kamera asli kamu) =====
    local povT, povGen, povConn = nil, 0, nil
    local MH = 200
    local vf, vcam, world, monTitle
    local dyn = {}
    local function povStop()
        povT = nil povGen = povGen + 1
        if povConn then povConn:Disconnect() povConn = nil end
        dyn = {}
        if mon then mon.Visible = false end
        if world then pcall(function() world:ClearAllChildren() end) end
    end
    local function povSnapshot(gen)
        local p = povT
        local ch = p and p.Character
        local head = ch and ch:FindFirstChild("Head")
        if not head then return end
        local center = head.Position
        local parts = Workspace:GetPartBoundsInRadius(center, 150, OverlapParams.new())
        local arr = {}
        for _, pt in ipairs(parts) do
            if pt.Transparency < 0.95 and not pt:IsA("Terrain") then arr[#arr + 1] = {p = pt, d = (pt.Position - center).Magnitude} end
        end
        table.sort(arr, function(a, b) return a.d < b.d end)
        local nf = Instance.new("Folder")
        local ndyn, n = {}, 0
        for i = 1, math.min(#arr, 320) do
            if gen ~= povGen then nf:Destroy() return end
            local pt = arr[i].p
            if pt.Parent and not pt:IsDescendantOf(ch) then
                local ok, c = pcall(function() return pt:Clone() end)
                if ok and c then
                    for _, d in ipairs(c:GetChildren()) do
                        if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ParticleEmitter") then d:Destroy() end
                    end
                    c.Anchored = true
                    c.Parent = nf
                    n = n + 1
                    if not pt.Anchored and #ndyn < 160 then ndyn[#ndyn + 1] = {c = c, o = pt} end
                    if n % 25 == 0 then task.wait() end
                end
            end
        end
        if gen ~= povGen then nf:Destroy() return end
        local old = world
        world = nf nf.Parent = vf
        dyn = ndyn
        if old then old:Destroy() end
        X.povParts = n
    end
    local function povStart(p)
        povT = p povGen = povGen + 1
        local gen = povGen
        mon.Visible = true
        mon.Size = UDim2.new(1, 0, 0, MH + 26)
        monTitle.Text = "POV MONITOR  |  " .. p.DisplayName
        if povConn then povConn:Disconnect() end
        povConn = RunService.RenderStepped:Connect(function()
            if not running then return end
            local pl = povT
            local ch = pl and pl.Character
            local head = ch and ch:FindFirstChild("Head")
            if head then vcam.CFrame = head.CFrame * CFrame.new(0, 0, -0.7) end
            for _, e in ipairs(dyn) do
                if e.o.Parent and e.c.Parent then e.c.CFrame = e.o.CFrame end
            end
        end)
        task.spawn(function()
            while gen == povGen and running and list.Parent do
                pcall(povSnapshot, gen)
                task.wait(1.2)
            end
        end)
    end
    local function setPov(p)
        if povT == p then povStop() notify("POV ditutup") return end
        if not (p.Character and p.Character:FindFirstChild("Head")) then notify("Karakter " .. p.DisplayName .. " belum terlihat (terlalu jauh / belum spawn)") return end
        povStart(p)
    end
    if mon then
        mon.Visible = false
        mon.ClipsDescendants = true
        monTitle = make("TextLabel", {Size = UDim2.new(1, -64, 0, 20), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, mon)
        local xb = make("TextButton", {Size = UDim2.fromOffset(58, 20), Position = UDim2.new(1, -58, 0, 0), BackgroundColor3 = C.Item, Text = "TUTUP",
            Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, mon)
        corner(xb, 3)
        xb.MouseButton1Click:Connect(function() povStop() end)
        vf = make("ViewportFrame", {Size = UDim2.new(1, 0, 0, MH), Position = UDim2.fromOffset(0, 24), BackgroundColor3 = Color3.fromRGB(125, 175, 225),
            BorderSizePixel = 0, Ambient = Color3.fromRGB(190, 190, 190), LightColor = Color3.fromRGB(255, 250, 240), LightDirection = Vector3.new(-1, -2, -1)}, mon)
        corner(vf, 5)
        vcam = Instance.new("Camera") vcam.FieldOfView = 80 vcam.Parent = vf vf.CurrentCamera = vcam
        world = Instance.new("Folder") world.Parent = vf
    end
    --// satu loop refresh per list; rebuild eksternal (join/leave) mematikan loop lama biar tidak dobel
    X.plState = X.plState or setmetatable({}, {__mode = "k"})
    local prev = X.plState[list]
    if prev then prev.dead = true end
    local st = {dead = false}
    X.plState[list] = st
    local rows = {}
    local sigAll = ""
    local function width()
        local w = list.AbsoluteSize.X
        if not w or w < 200 then w = 430 end
        return w
    end
    local function unitSig(p, u, gear)
        local g = {}
        for _, x in ipairs(gear) do g[#g + 1] = x.id end
        return table.concat({tostring(u.carId or ""), u.callsign or "", u.plate or "", u.agency or "", u.role or "",
            tostring(u.petVariant or ""), u.petName or "", table.concat(g, ","), tostring(#gear),
            tostring(p:GetAttribute("DutyStatus") or ""), p.Team and p.Team.Name or "", p.DisplayName,
            tostring(p:GetAttribute("MotorPoolCar") or "")}, "|")
    end
    local function makeSimple(p, idx)
        local r = make("Frame", {Size = UDim2.new(1, 0, 0, 92), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = idx}, list)
        make("ImageLabel", {Size = UDim2.fromOffset(62, 86), Position = UDim2.fromOffset(4, 3), BackgroundColor3 = C.Item, BorderSizePixel = 0,
            Image = "rbxthumb://type=Avatar&id=" .. p.UserId .. "&w=420&h=420", ScaleType = Enum.ScaleType.Fit}, r)
        local okT, tinfo = pcall(X.teamOf, p)
        if okT and tinfo then
            make("TextLabel", {Size = UDim2.new(0.5, -40, 0, 12), Position = UDim2.fromOffset(72, 19), BackgroundTransparency = 1,
                Text = tostring(tinfo.full or tinfo.label), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = tinfo.col or C.Dim,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end
        make("TextLabel", {Size = UDim2.new(0.5, -40, 0, 15), Position = UDim2.fromOffset(72, 4), BackgroundTransparency = 1,
            Text = p.DisplayName .. (p == LP and " (kamu)" or ""), Font = Enum.Font.Gotham, TextSize = 11,
            TextColor3 = p == LP and C.Accent or C.Text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, r)
        local sub = "@" .. p.Name .. "\n" .. p.AccountAge .. " hari"
        local ag = p:GetAttribute("Agency")
        if ag then sub = sub .. "\n" .. tostring(ag) .. (p:GetAttribute("Unit") and (" " .. tostring(p:GetAttribute("Unit"))) or "") end
        if p:GetAttribute("DutyStatus") then sub = sub .. "\n" .. tostring(p:GetAttribute("DutyStatus")) end
        if p.Team then sub = sub .. "\n" .. p.Team.Name end
        make("TextLabel", {Size = UDim2.new(0.5, -40, 1, -36), Position = UDim2.fromOffset(72, 33), BackgroundTransparency = 1,
            Text = sub, TextWrapped = true, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            TextTruncate = Enum.TextTruncate.AtEnd}, r)
        make("Frame", {Size = UDim2.new(0, 1, 1, -12), Position = UDim2.new(0.5, 30, 0, 6), BackgroundColor3 = C.Border, BorderSizePixel = 0}, r)
        make("TextLabel", {Size = UDim2.new(0.5, -40, 0, 13), Position = UDim2.new(0.5, 36, 0, 3), BackgroundTransparency = 1, Text = "Isi tas",
            Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left}, r)
        make("TextLabel", {Name = "invLbl", Size = UDim2.new(0.5, -40, 1, -20), Position = UDim2.new(0.5, 36, 0, 17), BackgroundTransparency = 1,
            Text = X.toolText(p), TextWrapped = true, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Text,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            TextTruncate = Enum.TextTruncate.AtEnd}, r)
        return r
    end
    local function makeFull(p, idx, rw, u, gear)
        local per = math.max(3, math.floor((rw - 12) / 88))
        local invRows = math.max(1, math.ceil(#gear / per))
        local H = 118 + invRows * 25 + 40
        local r = make("Frame", {Size = UDim2.new(1, 0, 0, H), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
            LayoutOrder = idx, ClipsDescendants = true}, list)
        make("Frame", {Size = UDim2.new(0, 2, 1, -8), Position = UDim2.fromOffset(0, 4), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, r)
        X.gameAvatar(r, 62, 86, UDim2.fromOffset(6, 3), p)
        local okT, tinfo = pcall(X.teamOf, p)
        if okT and tinfo then
            make("TextLabel", {Size = UDim2.new(0.5, -46, 0, 12), Position = UDim2.fromOffset(74, 20), BackgroundTransparency = 1,
                Text = tostring(tinfo.full or tinfo.label), Font = Enum.Font.Gotham, TextSize = 10,
                TextColor3 = tinfo.col or C.Dim, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end
        make("TextLabel", {Size = UDim2.new(0.5, -46, 0, 15), Position = UDim2.fromOffset(74, 4), BackgroundTransparency = 1,
            Text = p.DisplayName .. (p == LP and " (kamu)" or ""), Font = Enum.Font.GothamBold, TextSize = 11,
            TextColor3 = p == LP and C.Accent or C.Text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, r)
        local sub = {"@" .. p.Name, p.AccountAge .. " hari"}
        if p:GetAttribute("Agency") then
            sub[#sub + 1] = tostring(p:GetAttribute("Agency")) .. (p:GetAttribute("Unit") and (" " .. tostring(p:GetAttribute("Unit"))) or "")
        end
        if p:GetAttribute("DutyStatus") then sub[#sub + 1] = tostring(p:GetAttribute("DutyStatus")) end
        if p.Team then sub[#sub + 1] = p.Team.Name end
        make("TextLabel", {Size = UDim2.new(0.5, -46, 0, 46), Position = UDim2.fromOffset(74, 34), BackgroundTransparency = 1,
            Text = table.concat(sub, "\n"), TextWrapped = true, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top}, r)
        local px = math.floor(rw * 0.5 + 8)
        local pw = math.max(140, rw - px - 8)
        make("TextLabel", {Size = UDim2.fromOffset(pw, 10), Position = UDim2.fromOffset(px, 3), BackgroundTransparency = 1,
            Text = "UNIT / KENDARAAN", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.Accent,
            TextXAlignment = Enum.TextXAlignment.Left}, r)
        local vw = math.clamp(math.floor(pw * 0.42), 54, 88)
        if u.car then
            X.previewBox(r, "car", u.carId, vw, 54, px, 16, u.carName)
            local tx = px + vw + 6
            local tw = math.max(60, pw - vw - 6)
            make("TextLabel", {Size = UDim2.fromOffset(tw, 16), Position = UDim2.fromOffset(tx, 16), BackgroundTransparency = 1,
                Text = (u.callsign ~= "" and ("Unit " .. u.callsign) or "Unit -"), Font = Enum.Font.GothamBold, TextSize = 12,
                TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            make("TextLabel", {Size = UDim2.fromOffset(tw, 12), Position = UDim2.fromOffset(tx, 32), BackgroundTransparency = 1,
                Text = u.carName, Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            local meta = {}
            if u.agency ~= "" then meta[#meta + 1] = u.agency end
            if u.plate ~= "" then meta[#meta + 1] = "plat " .. u.plate end
            if u.role ~= "" then meta[#meta + 1] = u.role end
            make("TextLabel", {Size = UDim2.fromOffset(tw, 12), Position = UDim2.fromOffset(tx, 44), BackgroundTransparency = 1,
                Text = #meta > 0 and table.concat(meta, " · ") or "-", Font = Enum.Font.Code, TextSize = 8,
                TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
        else
            --// tidak sedang pakai unit: tampilkan gambar motor pool (nama mobil -> CarId asli game)
            local mc = p:GetAttribute("MotorPoolCar")
            local mcid = type(mc) == "string" and (X.CAR_NAME_ID[mc] or "") or ""
            if mcid ~= "" then
                X.previewBox(r, "car", mcid, vw, 54, px, 16, mc)
                local tx = px + vw + 6
                local tw = math.max(60, pw - vw - 6)
                make("TextLabel", {Size = UDim2.fromOffset(tw, 16), Position = UDim2.fromOffset(tx, 16), BackgroundTransparency = 1,
                    Text = (u.callsign ~= "" and ("Unit " .. u.callsign) or "Unit -"), Font = Enum.Font.GothamBold, TextSize = 12,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
                make("TextLabel", {Size = UDim2.fromOffset(tw, 12), Position = UDim2.fromOffset(tx, 32), BackgroundTransparency = 1,
                    Text = tostring(mc), Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
                make("TextLabel", {Size = UDim2.fromOffset(tw, 12), Position = UDim2.fromOffset(tx, 44), BackgroundTransparency = 1,
                    Text = "tidak di unit · motor pool", Font = Enum.Font.Code, TextSize = 8,
                    TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            else
                make("TextLabel", {Size = UDim2.fromOffset(pw, 20), Position = UDim2.fromOffset(px, 18), BackgroundTransparency = 1,
                    Text = "Tidak sedang pakai unit", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Dim,
                    TextXAlignment = Enum.TextXAlignment.Left}, r)
                if type(mc) == "string" and mc ~= "" then
                    make("TextLabel", {Size = UDim2.fromOffset(pw, 12), Position = UDim2.fromOffset(px, 36), BackgroundTransparency = 1,
                        Text = "Motor pool: " .. mc, Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Dim,
                        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
                end
            end
        end
        if u.pet then
            local pv = u.petVariant ~= "" and u.petVariant or (X.PET_VARIANT[u.petBreed] or "Shepherd")
            local pn = u.petName ~= "" and u.petName or "Pet"
            X.previewBox(r, "pet", pv, 32, 32, px, 76, pn)
            make("TextLabel", {Size = UDim2.fromOffset(math.max(50, pw - 38), 12), Position = UDim2.fromOffset(px + 38, 78),
                BackgroundTransparency = 1, Text = "PET · " .. pn, Font = Enum.Font.GothamBold, TextSize = 9,
                TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            make("TextLabel", {Size = UDim2.fromOffset(math.max(50, pw - 38), 12), Position = UDim2.fromOffset(px + 38, 90),
                BackgroundTransparency = 1, Text = tostring(u.petBreed ~= "" and u.petBreed or pv):gsub("_", " "),
                Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end
        make("TextLabel", {Size = UDim2.fromOffset(140, 10), Position = UDim2.fromOffset(6, 102), BackgroundTransparency = 1,
            Text = "INVENTORY (" .. #gear .. ")", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.Accent,
            TextXAlignment = Enum.TextXAlignment.Left}, r)
        if #gear == 0 then
            make("TextLabel", {Size = UDim2.fromOffset(280, 14), Position = UDim2.fromOffset(6, 116), BackgroundTransparency = 1,
                Text = "(tas tidak terlihat)", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim,
                TextXAlignment = Enum.TextXAlignment.Left}, r)
        else
            for i, g in ipairs(gear) do
                local col, cx, cy = i - 1, 0, 0
                cx = 6 + (col % per) * 88
                cy = 116 + math.floor(col / per) * 25
                local chip = make("Frame", {Size = UDim2.fromOffset(84, 22), Position = UDim2.fromOffset(cx, cy),
                    BackgroundColor3 = C.Item, BorderSizePixel = 0}, r)
                make("UICorner", {CornerRadius = UDim.new(0, 4)}, chip)
                make("UIStroke", {Color = g.held and C.Accent or C.Border, Thickness = 1, Transparency = g.held and 0 or 0.4}, chip)
                make("Frame", {Size = UDim2.fromOffset(2, 14), Position = UDim2.fromOffset(2, 4),
                    BackgroundColor3 = X.GEAR_COLOR[g.group] or C.Dim, BorderSizePixel = 0}, chip)
                local lbl = X.GEAR_LABEL[g.id] or g.name
                X.previewBox(chip, "tool", g.id, 16, 16, 6, 3, string.upper(lbl:sub(1, 3)))
                make("TextLabel", {Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(25, 0), BackgroundTransparency = 1,
                    Text = lbl, Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = g.held and C.Text or C.Dim,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, chip)
            end
        end
        --// posisi + aksi (TP / POV / ikuti)
        local sy = 118 + invRows * 25 + 2
        make("Frame", {Size = UDim2.new(1, -12, 0, 1), Position = UDim2.fromOffset(6, sy - 3), BackgroundColor3 = C.Border, BorderSizePixel = 0}, r)
        local bw = 54
        local txt0 = X.posInfo(p)
        make("TextLabel", {Name = "posLbl", Size = UDim2.fromOffset(math.max(100, rw - 12 - bw * 3 - 12), 32), Position = UDim2.fromOffset(6, sy), BackgroundTransparency = 1,
            Text = txt0, TextWrapped = true, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Text,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center}, r)
        if p ~= LP then
            local function btn(txt, i, cb)
                local b = make("TextButton", {Size = UDim2.fromOffset(bw, 24), Position = UDim2.new(1, -(bw + 4) * (4 - i) - 2, 0, sy + 4), BackgroundColor3 = C.Item,
                    Text = txt, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, r)
                corner(b, 3)
                local bs = make("UIStroke", {Color = C.Border, Thickness = 1}, b)
                b.MouseEnter:Connect(function() bs.Color = C.Accent end)
                b.MouseLeave:Connect(function() bs.Color = C.Border end)
                b.MouseButton1Click:Connect(function() pcall(cb) end)
                return b
            end
            btn("TP", 1, function()
                local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and tpPos(hrp.Position + Vector3.new(0, 3, 0)) then notify("TP ke " .. p.DisplayName) else notify("Posisi " .. p.DisplayName .. " tidak terlihat") end
            end)
            local pov = btn(povT == p and "STOP POV" or "POV", 2, function() setPov(p) end)
            pov.Name = "povBtn"
            btn(X.followTarget == p and "STOP" or "IKUTI", 3, function() follow(p) end).Name = "folBtn"
        end
        return r
    end
    local function rebuild()
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        rows = {}
        local arr = Players:GetPlayers()
        table.sort(arr, function(a, b) return a.Name:lower() < b.Name:lower() end)
        local rw = width()
        local carMap, petMap = X.unitMap(), X.petMap()
        for idx, p in ipairs(arr) do
            if ingame then
                local u = X.unitInfoOf(p, carMap, petMap)
                local _, gear = X.gearInfo(p)
                rows[p] = {frame = makeFull(p, idx, rw, u, gear), sig = unitSig(p, u, gear)}
            else
                rows[p] = {frame = makeSimple(p, idx), sig = ""}
            end
        end
        local ids = {}
        for _, p in ipairs(arr) do ids[#ids + 1] = p.UserId end
        table.sort(ids)
        sigAll = table.concat(ids, ",") .. "|" .. math.floor(rw / 8)
    end
    rebuild()
    --// lebar list berubah (tab baru dibuka / layar diputar): susun ulang biar isi memenuhi lebar penuh
    if ingame then
        local pend = false
        list:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if pend or st.dead then return end
            pend = true
            task.delay(0.35, function()
                pend = false
                if st.dead or not list.Parent then return end
                local ok = pcall(function()
                    local ids = {}
                    for _, p in ipairs(Players:GetPlayers()) do ids[#ids + 1] = p.UserId end
                    table.sort(ids)
                    if table.concat(ids, ",") .. "|" .. math.floor(width() / 8) ~= sigAll then rebuild() end
                end)
            end)
        end)
        task.spawn(function() -- posisi, jarak, status POV tiap 1 dtk (ringan: hanya ubah teks)
            while not st.dead and list.Parent and running do
                task.wait(1)
                if list.AbsoluteSize.X > 0 then
                    pcall(function()
                        for p, d in pairs(rows) do
                            local f = d.frame
                            if p.Parent and f and f.Parent then
                                local pl = f:FindFirstChild("posLbl")
                                if pl then pl.Text = X.posInfo(p) end
                                local pb = f:FindFirstChild("povBtn")
                                if pb then pb.Text = povT == p and "STOP POV" or "POV" end
                                local fb = f:FindFirstChild("folBtn")
                                if fb then fb.Text = X.followTarget == p and "STOP" or "IKUTI" end
                            end
                        end
                        if povT then
                            if not povT.Parent then povStop() else
                                monTitle.Text = "POV MONITOR  |  " .. povT.DisplayName .. "  |  " .. tostring(X.povParts or 0) .. " objek (radius 150, terrain tidak tampil)"
                            end
                        end
                    end)
                end
            end
            povStop()
        end)
    end
    task.spawn(function()
        while not st.dead and list.Parent and running do
            task.wait(3)
            pcall(function()
                if not ingame then
                    for p, d in pairs(rows) do
                        if p.Parent and d.frame and d.frame.Parent then
                            local l = d.frame:FindFirstChild("invLbl")
                            if l and l:IsA("TextLabel") then l.Text = X.toolText(p) end
                        end
                    end
                    return
                end
                local arr = Players:GetPlayers()
                table.sort(arr, function(a, b) return a.Name:lower() < b.Name:lower() end)
                local ids = {}
                for _, p in ipairs(arr) do ids[#ids + 1] = p.UserId end
                table.sort(ids)
                local rw = width()
                local s = table.concat(ids, ",") .. "|" .. math.floor(rw / 8)
                if s ~= sigAll then rebuild() return end
                local carMap, petMap = X.unitMap(), X.petMap()
                for _, p in ipairs(arr) do
                    local u = X.unitInfoOf(p, carMap, petMap)
                    local _, gear = X.gearInfo(p)
                    local sg = unitSig(p, u, gear)
                    local d = rows[p]
                    if d and d.frame and d.frame.Parent and d.sig ~= sg then
                        local ord = d.frame.LayoutOrder
                        d.frame:Destroy()
                        rows[p] = {frame = makeFull(p, ord, rw, u, gear), sig = sg}
                    end
                end
            end)
        end
    end)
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
    local r = T:Raw(228)
    r.ClipsDescendants = true
    local gid = game.GameId
    local icon = "rbxthumb://type=GameIcon&id=" .. tostring(gid) .. "&w=512&h=512"
    local bg = X.mountThumbSlideshow(r, 0.24, 1)
    local ov = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BackgroundTransparency = 0.34, BorderSizePixel = 0, ZIndex = 2}, r)
    task.delay(12, function() if bg.Parent and not bg.IsLoaded then bg.Image = "" ov.BackgroundTransparency = 0 end end)
    -- LAPD MDT Top Tactical Strip
    local topStrip = make("Frame", {Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 0), BackgroundColor3 = Color3.fromRGB(8, 12, 20), BackgroundTransparency = 0.22, BorderSizePixel = 0, ZIndex = 3}, r)
    make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 4}, topStrip)
    make("TextLabel", {Size = UDim2.new(0.65, 0, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = "LAPD // MOBILE DATA TERMINAL (MDT)", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4}, topStrip)
    local tSlides = make("TextLabel", {Size = UDim2.new(0.35, -10, 1, 0), Position = UDim2.new(0.65, 0, 0, 0), BackgroundTransparency = 1, Text = "LIVE FEED", Font = Enum.Font.Code, TextSize = 9, TextColor3 = Color3.fromRGB(115, 235, 175), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4}, topStrip)

    local ic = make("ImageLabel", {Size = UDim2.fromOffset(88, 88), Position = UDim2.fromOffset(12, 36), BackgroundColor3 = C.Item2, BorderSizePixel = 0, Image = icon, ScaleType = Enum.ScaleType.Crop, ZIndex = 3}, r)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, ic)
    make("UIStroke", {Color = C.Accent, Thickness = 1.2, Transparency = 0.35}, ic)
    local function L(txt, y, sz, col, x, w, font)
        return make("TextLabel", {Size = UDim2.new(1, -(x + 12) - (w or 0), 0, sz + 4), Position = UDim2.fromOffset(x, y), BackgroundTransparency = 1, Text = txt, Font = font or Enum.Font.Gotham,
            TextSize = sz, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, r)
    end
    local tName = L(GI.Name, 36, 16, C.Text, 112, 0, Enum.Font.GothamBold)
    local tId = L("SECTOR PLACE ID: " .. tostring(game.PlaceId), 58, 10, C.Dim, 112, 0, Enum.Font.Code)
    local tSrv = L("", 76, 11, C.Accent, 112, 0, Enum.Font.GothamSemibold)
    local tNote = L("", 96, 10, C.Text, 112, 0, Enum.Font.Code)

    -- Bottom Officer Identification Bar
    local botBar = make("Frame", {Size = UDim2.new(1, -24, 0, 74), Position = UDim2.fromOffset(12, 140), BackgroundColor3 = Color3.fromRGB(10, 15, 24), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 3}, r)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, botBar)
    make("UIStroke", {Color = C.Border, Thickness = 1, Transparency = 0.4}, botBar)
    local hs = make("ImageLabel", {Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(10, 13), BackgroundColor3 = C.Item2, BorderSizePixel = 0, Image = headshot(LP.UserId), ZIndex = 4}, botBar)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, hs)
    make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 0.45}, hs)
    make("TextLabel", {Size = UDim2.new(1, -180, 0, 18), Position = UDim2.fromOffset(68, 12), BackgroundTransparency = 1, Text = LP.DisplayName, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, botBar)
    local tOfficer = make("TextLabel", {Size = UDim2.new(1, -180, 0, 14), Position = UDim2.fromOffset(68, 31), BackgroundTransparency = 1, Text = "@" .. LP.Name, Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, botBar)
    local tDx = make("TextLabel", {Size = UDim2.new(1, -80, 0, 14), Position = UDim2.fromOffset(68, 48), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, botBar)
    local tAct = make("TextLabel", {Size = UDim2.fromOffset(104, 22), Position = UDim2.new(1, -114, 0, 12), BackgroundColor3 = C.Item2, Text = "", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Accent, ZIndex = 4}, botBar)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, tAct)

    local function upd()
        tName.Text = GI.Name
        local pl, mx = #Players:GetPlayers(), Players.MaxPlayers
        tSrv.Text = "UNIT AKTIF: " .. pl .. "/" .. mx .. "  |  PING " .. getPing()
        local pn = tonumber((getPing():match("%d+"))) or 0
        tNote.Text = "LINK: " .. (pn == 0 and "-" or (pn < 150 and "OPTIMAL" or (pn < 300 and "SEDANG" or "LAMBAT"))) .. "  |  MODUL: " .. (currentProfile and currentProfile.name or "-")
        local ag = tostring(LP:GetAttribute("Agency") or "LAPD")
        local cs = tostring(LP:GetAttribute("Callsign") or LP:GetAttribute("Unit") or "PATROL")
        tOfficer.Text = "@" .. LP.Name .. "  |  " .. ag .. " // " .. cs
        tDx.Text = "DRAXX LAPD v10.10  |  " .. (X.lastNote and ("DISPATCH: " .. X.lastNote:sub(1, 36)) or "SISTEM TAKTIS SIAP")
        tAct.Text = X.activeCount() .. " AKTIF"
        if X.bigImgs and #X.bigImgs > 1 then
            tSlides.Text = "CAM " .. tostring(#X.bigImgs) .. " THUMBS"
        end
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

--// ================= DRAXX LAPD v10.12: HD MAP INTELLIGENCE & ASSET GALLERY =================
X.MAP = {
    zoom = 0.18,
    minZoom = 0.04,
    maxZoom = 1.8,
    camX = 0,
    camZ = 0,
    followMe = true,
    showNativeImg = true,
    showRoads = true,
    showBuildings = true,
    showWater = true,
    showLandmarks = true,
    filter = "ALL", -- ALL | PLAYERS | POLICE | CIVIL | ACTIVE | RESOLVED | ME | BACKUP | PURS | EVENT | LANDMARK
    selectedUid = nil,
    selectedCall = nil,
    waypoint = nil, -- {pos = Vector3, label = string, uid = string}
    inspectPos = nil,
    geo = nil, -- cached world geometry: {roads = {}, buildings = {}, water = {}, bounds = {minX, maxX, minZ, maxZ}}
    geoScanning = false,
    geoTime = 0,
    db = nil, -- permanent map database {placeId, updatedAt, locations = {}, geo = nil}
    dbLoaded = false,
    dbStatus = "BELUM DIMUAT",
    dbLoadStatus = "MENUNGGU",
    dbTotal = 0,
    dbNew = 0,
    dbQuery = "",
    exploredCells = {}, -- spatial grid hash "gx,gz" -> {x, z, t, street}
    exploredRoads = {}, -- deduplicated discovered Asphalt segments
    routeHistory = {}, -- recent patrol breadcrumbs (capped at 120)
    lastExploreT = 0,
    lastDbAutoSaveT = 0,
    exploreDirty = false,

    nativeMap = nil, -- {image = string, minX, maxX, minZ, maxZ} if calibrated from game Minimap
    tiles = nil, -- HD ImageMap tiles from PlayerGui.Minimap.Holder.View.ImageMap
    conns = {},
    tilePool = {},
    markerPool = {},
    roadPool = {},
    bldgPool = {},
    waterPool = {},
    lmPool = {},
    ui = nil,
}

X.GAL = {
    cat = "Avatar Roblox",
    query = "",
    cache = {},
    cards = {},
}

function X.mapAddConn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(X.MAP.conns, c)
    return c
end

function X.mapCleanup()
    for _, c in ipairs(X.MAP.conns) do pcall(function() c:Disconnect() end) end
    X.MAP.conns = {}
    X.MAP.imapConn = nil
    X.MAP.ui = nil
end

--// Read native Roblox Minimap image + calibrated bounds if available in PlayerGui.Minimap / MapPlusLive
function X.isParolGame()
    return game.GameId == 10768372261 or game.PlaceId == 99890824883215 or game.PlaceId == 10768372261
end
function X.mapDetectNative()
    local res = nil
    pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        local mm = pg and pg:FindFirstChild("Minimap")
        local mpl = X.RS:FindFirstChild("MapPlusLive")
        local imgId, minX, maxX, minZ, maxZ

        if mpl then
            minX = tonumber(mpl:GetAttribute("MinX")) or tonumber(mpl:GetAttribute("WorldMinX"))
            maxX = tonumber(mpl:GetAttribute("MaxX")) or tonumber(mpl:GetAttribute("WorldMaxX"))
            minZ = tonumber(mpl:GetAttribute("MinZ")) or tonumber(mpl:GetAttribute("WorldMinZ"))
            maxZ = tonumber(mpl:GetAttribute("MaxZ")) or tonumber(mpl:GetAttribute("WorldMaxZ"))
            local imgAttr = mpl:GetAttribute("Image") or mpl:GetAttribute("MapImage") or mpl:GetAttribute("Texture")
            if type(imgAttr) == "string" and imgAttr ~= "" then imgId = imgAttr end
        end

        if mm then
            minX = minX or tonumber(mm:GetAttribute("MinX"))
            maxX = maxX or tonumber(mm:GetAttribute("MaxX"))
            minZ = minZ or tonumber(mm:GetAttribute("MinZ"))
            maxZ = maxZ or tonumber(mm:GetAttribute("MaxZ"))
            local bestArea = 0
            for _, o in ipairs(mm:GetDescendants()) do
                if o:IsA("ImageLabel") and type(o.Image) == "string" and o.Image ~= "" then
                    local sz = o.AbsoluteSize
                    local area = sz.X * sz.Y
                    local nl = o.Name:lower()
                    if (nl:find("map", 1, true) or area > bestArea) and not nl:find("arrow", 1, true) and not nl:find("player", 1, true) and not nl:find("icon", 1, true) then
                        if area >= bestArea then
                            bestArea = area
                            imgId = o.Image
                            minX = minX or tonumber(o:GetAttribute("MinX"))
                            maxX = maxX or tonumber(o:GetAttribute("MaxX"))
                            minZ = minZ or tonumber(o:GetAttribute("MinZ"))
                            maxZ = maxZ or tonumber(o:GetAttribute("MaxZ"))
                        end
                    end
                end
            end
        end

        if imgId and minX and maxX and minZ and maxZ and maxX > minX and maxZ > minZ then
            res = {image = imgId, minX = minX, maxX = maxX, minZ = minZ, maxZ = maxZ}
        end

        -- Read real HD tiled map from PlayerGui.Minimap.Holder.View.ImageMap
        local tilesMap = {}
        local foundLive = false
        local view = mm and mm:FindFirstChild("Holder") and mm.Holder:FindFirstChild("View")
        local imap = view and view:FindFirstChild("ImageMap")
        if imap then
            for _, part in ipairs(imap:GetChildren()) do
                if part:IsA("BasePart") then
                    local day = part:FindFirstChild("Day") or part:FindFirstChildOfClass("Decal")
                    local tex = day and day.Texture
                    if type(tex) == "string" and tex ~= "" then
                        local k = tostring(part:GetAttribute("Key") or part.Name)
                        tilesMap[k] = {x = part.Position.X, z = part.Position.Z, s = math.max(part.Size.X, part.Size.Z, 1024), img = tex}
                        foundLive = true
                    end
                end
            end
        end
        if foundLive or mpl or X.isParolGame() then
            for k, t in pairs(X.MAP.PAROL_TILES) do
                if not tilesMap[k] then tilesMap[k] = t end
            end
        end
        if imap and not X.MAP.imapConn then
            X.MAP.imapConn = X.mapAddConn(imap.ChildAdded, function(part)
                if not part:IsA("BasePart") then return end
                task.delay(0.15, function()
                    if not part.Parent then return end
                    local day = part:FindFirstChild("Day") or part:FindFirstChildOfClass("Decal")
                    local tex = day and day.Texture
                    if type(tex) == "string" and tex ~= "" then
                        X.MAP.tiles = X.MAP.tiles or {}
                        local k = tostring(part:GetAttribute("Key") or part.Name)
                        local entry = {key = k, x = part.Position.X, z = part.Position.Z, s = math.max(part.Size.X, part.Size.Z, 1024), img = tex}
                        local replaced = false
                        for idx, old in ipairs(X.MAP.tiles) do
                            if old.key == k or (math.abs(old.x - entry.x) < 10 and math.abs(old.z - entry.z) < 10) then
                                X.MAP.tiles[idx] = entry
                                replaced = true
                                break
                            end
                        end
                        if not replaced then X.MAP.tiles[#X.MAP.tiles + 1] = entry end
                        if X.MAP.ui and X.MAP.ui.redrawGeo then pcall(X.MAP.ui.redrawGeo) end
                    end
                end)
            end)
        end
        local tileArr = {}
        for k, t in pairs(tilesMap) do
            t.key = t.key or k
            tileArr[#tileArr + 1] = t
        end
        if #tileArr > 0 then X.MAP.tiles = tileArr end
    end)
    X.MAP.nativeMap = res
    return res
end

X.MAP.PAROL_TILES = {
    ["3_6"] = {x = -3072, z = 0, s = 1024, img = "rbxassetid://86490018713453"},
    ["3_7"] = {x = -3072, z = 1024, s = 1024, img = "rbxassetid://124946902937177"},
    ["4_4"] = {x = -2048, z = -2048, s = 1024, img = "rbxassetid://82775559109534"},
    ["4_5"] = {x = -2048, z = -1024, s = 1024, img = "rbxassetid://103473097653436"},
    ["4_6"] = {x = -2048, z = 0, s = 1024, img = "rbxassetid://94800454104250"},
    ["4_7"] = {x = -2048, z = 1024, s = 1024, img = "rbxassetid://131794125600627"},
    ["4_8"] = {x = -2048, z = 2048, s = 1024, img = "rbxassetid://98541772425861"},
    ["5_4"] = {x = -1024, z = -2048, s = 1024, img = "rbxassetid://75126643788149"},
    ["5_5"] = {x = -1024, z = -1024, s = 1024, img = "rbxassetid://110436842298063"},
    ["5_6"] = {x = -1024, z = 0, s = 1024, img = "rbxassetid://82907000535747"},
    ["5_7"] = {x = -1024, z = 1024, s = 1024, img = "rbxassetid://111930812482194"},
    ["5_8"] = {x = -1024, z = 2048, s = 1024, img = "rbxassetid://137983021008176"},
    ["5_9"] = {x = -1024, z = 3072, s = 1024, img = "rbxassetid://77998876759999"},
    ["6_4"] = {x = 0, z = -2048, s = 1024, img = "rbxassetid://132686596183998"},
    ["6_5"] = {x = 0, z = -1024, s = 1024, img = "rbxassetid://96167699950073"},
    ["6_6"] = {x = 0, z = 0, s = 1024, img = "rbxassetid://83627657970300"},
    ["6_7"] = {x = 0, z = 1024, s = 1024, img = "rbxassetid://130394314254799"},
    ["6_8"] = {x = 0, z = 2048, s = 1024, img = "rbxassetid://93915605835771"},
    ["6_9"] = {x = 0, z = 3072, s = 1024, img = "rbxassetid://112278572811994"},
    ["7_4"] = {x = 1024, z = -2048, s = 1024, img = "rbxassetid://114285536999866"},
    ["7_5"] = {x = 1024, z = -1024, s = 1024, img = "rbxassetid://103426455718117"},
    ["7_6"] = {x = 1024, z = 0, s = 1024, img = "rbxassetid://111575699099713"},
    ["7_7"] = {x = 1024, z = 1024, s = 1024, img = "rbxassetid://115968112604953"},
    ["7_8"] = {x = 1024, z = 2048, s = 1024, img = "rbxassetid://77963762894822"},
    ["7_9"] = {x = 1024, z = 3072, s = 1024, img = "rbxassetid://75376058532645"},
    ["8_4"] = {x = 2048, z = -2048, s = 1024, img = "rbxassetid://103133007885612"},
    ["8_5"] = {x = 2048, z = -1024, s = 1024, img = "rbxassetid://130519542793430"},
    ["8_6"] = {x = 2048, z = 0, s = 1024, img = "rbxassetid://132582636310443"},
    ["8_7"] = {x = 2048, z = 1024, s = 1024, img = "rbxassetid://72191140329049"},
    ["8_8"] = {x = 2048, z = 2048, s = 1024, img = "rbxassetid://132822769047518"},
    ["9_7"] = {x = 3072, z = 1024, s = 1024, img = "rbxassetid://129483003048543"},
}

--// ===== MAP BOOT: tile siap sebelum tab dibuka + preload gambar + retry otomatis (tidak bergantung GUI Minimap yang belum ada saat login) =====
X.MAP.tileLoad = X.MAP.tileLoad or {done = 0, total = 0, fin = false, tried = 0}
function X.mapPreloadTiles()
    local MP = X.MAP
    local tl = MP.tileLoad
    if tl.busy or not MP.tiles or #MP.tiles == 0 then return end
    local sig = #MP.tiles
    if tl.sig == sig and tl.fin then return end
    tl.busy, tl.sig, tl.done, tl.total, tl.fin = true, sig, 0, sig, false
    task.spawn(function()
        local CP = game:GetService("ContentProvider")
        for _, t in ipairs(MP.tiles) do
            if not running then break end
            local okp = pcall(function() CP:PreloadAsync({t.img}) end) -- satu per satu: satu tile gagal tidak menahan yang lain
            tl.done = tl.done + 1
            if MP.ui and MP.ui.redrawGeo and tl.done % 6 == 0 then pcall(MP.ui.redrawGeo) end
        end
        tl.busy, tl.fin = nil, true
        if MP.ui and MP.ui.redrawGeo then pcall(MP.ui.redrawGeo) end
    end)
end
function X.mapBoot()
    local MP = X.MAP
    task.spawn(function()
        for i = 1, 40 do -- sampai ~80 dtk: tunggu Minimap/PlayerGui siap, tile statis langsung dipakai
            if not running then return end
            MP.tileLoad.tried = i
            pcall(X.mapDetectNative)
            if MP.tiles and #MP.tiles > 0 then
                pcall(X.mapPreloadTiles)
                if i >= 3 then break end -- beri kesempatan tile live menggantikan yang statis
            end
            task.wait(2)
        end
        if MP.ui and MP.ui.redrawGeo then pcall(MP.ui.redrawGeo) end
    end)
end
task.defer(function() task.wait(1.5) X.mapBoot() end)

--// Permanent Map Database (Scan Once -> Save Permanently -> Auto-Load)
function X.mapDbFile()
    return "DRAXX_map_db_" .. tostring(game.PlaceId) .. ".json"
end

function X.mapDbSave()
    local MP = X.MAP
    if not (MP.db and writefile) then return false end
    MP.db.updatedAt = os.time()
    local ok, raw = pcall(function() return HttpService:JSONEncode(MP.db) end)
    if not ok or type(raw) ~= "string" then return false end
    local fn = X.mapDbFile()
    local wOk = pcall(writefile, fn, raw)
    pcall(writefile, fn .. ".bak", raw)
    if wOk then
        MP.dbStatus = "TERSIMPAN (" .. os.date("%H:%M:%S") .. ")"
    else
        MP.dbStatus = "MEMORI SAJA (NO WRITE)"
    end
    return wOk
end

function X.mapDbMerge(items, defaultSource)
    local MP = X.MAP
    MP.db = MP.db or {placeId = game.PlaceId, version = 1, updatedAt = 0, locations = {}, geo = nil}
    MP.db.locations = MP.db.locations or {}
    local idxMap = {}
    for idx, loc in ipairs(MP.db.locations) do
        local k = tostring(loc.category or "LOC") .. ":" .. tostring(loc.name or ""):lower()
        idxMap[k] = idx
    end
    local added, updated = 0, 0
    for _, it in ipairs(items or {}) do
        if it.name and it.x and it.z then
            local cat = tostring(it.category or "LANDMARK")
            local k = cat .. ":" .. tostring(it.name):lower()
            local existingIdx = idxMap[k]
            if not existingIdx then
                table.insert(MP.db.locations, {
                    name = tostring(it.name),
                    category = cat,
                    x = math.floor(it.x * 10 + 0.5) / 10,
                    y = math.floor((it.y or 3) * 10 + 0.5) / 10,
                    z = math.floor(it.z * 10 + 0.5) / 10,
                    source = tostring(it.source or defaultSource or "Scan"),
                    waypoints = it.waypoints
                })
                idxMap[k] = #MP.db.locations
                added = added + 1
            else
                local old = MP.db.locations[existingIdx]
                local dx = math.abs((old.x or 0) - it.x)
                local dz = math.abs((old.z or 0) - it.z)
                if dx >= 8 or dz >= 8 or (it.waypoints and not old.waypoints) then
                    old.x = math.floor(it.x * 10 + 0.5) / 10
                    old.y = math.floor((it.y or old.y or 3) * 10 + 0.5) / 10
                    old.z = math.floor(it.z * 10 + 0.5) / 10
                    if it.waypoints then old.waypoints = it.waypoints end
                    if it.source then old.source = tostring(it.source) end
                    updated = updated + 1
                end
            end
        end
    end
    MP.dbTotal = #MP.db.locations
    MP.dbNew = (MP.dbNew or 0) + added
    return added, updated
end

function X.mapDbLoad()
    local MP = X.MAP
    if MP.dbLoaded and MP.db then return true end
    MP.dbLoaded = true
    local fn = X.mapDbFile()
    local loaded = nil
    for _, path in ipairs({fn, fn .. ".bak"}) do
        if isfile and readfile then
            local okEx, ex = pcall(isfile, path)
            if okEx and ex then
                local okR, raw = pcall(readfile, path)
                if okR and type(raw) == "string" and #raw > 2 then
                    local okJ, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                    if okJ and type(dec) == "table" and type(dec.locations) == "table" then
                        loaded = dec
                        break
                    end
                end
            end
        end
    end
    if loaded then
        MP.db = loaded
        MP.dbTotal = #loaded.locations
        MP.dbNew = 0
        MP.dbStatus = "DIMUAT DARI FILE"
        MP.dbLoadStatus = "AUTO-LOAD BERHASIL (" .. MP.dbTotal .. " lokasi)"
        if type(loaded.geo) == "table" and type(loaded.geo.roads) == "table" then
            MP.geo = loaded.geo
            MP.geoTime = tick()
        end
    else
        MP.db = {placeId = game.PlaceId, version = 1, updatedAt = 0, locations = {}, geo = nil}
        MP.dbStatus = "DATABASE BARU"
        MP.dbLoadStatus = "MEMINDAI AWAL..."
    end
    local seed = {}
    for _, l in ipairs(X.landmarks()) do
        seed[#seed + 1] = {name = l.n, category = "LANDMARK", x = l.x, y = l.y or 3, z = l.z, source = "Game Landmark"}
    end
    for _, p in ipairs(X.poiList()) do
        seed[#seed + 1] = {name = p[1], category = "POI", x = p[2], y = p[3] or 3, z = p[4], source = "POI Registry"}
    end
    if loaded then
        MP.exploredCells = type(loaded.exploredCells) == "table" and loaded.exploredCells or {}
        MP.exploredRoads = type(loaded.exploredRoads) == "table" and loaded.exploredRoads or {}
        MP.routeHistory = type(loaded.routeHistory) == "table" and loaded.routeHistory or {}
    end
    local addN = X.mapDbMerge(seed, "Registry")
    if addN > 0 or not loaded then X.mapDbSave() end
    return loaded ~= nil
end

function X.mapRecordExplore(pos)
    local MP = X.MAP
    if not pos then return end
    local now = tick()
    if now - (MP.lastExploreT or 0) < 1.2 then return end
    MP.lastExploreT = now
    MP.exploredCells = MP.exploredCells or {}
    MP.exploredRoads = MP.exploredRoads or {}
    MP.routeHistory = MP.routeHistory or {}

    local gx = math.floor(pos.X / 60)
    local gz = math.floor(pos.Z / 60)
    local cellKey = gx .. "," .. gz
    local street = tostring(LP:GetAttribute("MapStreet") or "")
    if not MP.exploredCells[cellKey] then
        MP.exploredCells[cellKey] = {x = math.floor(pos.X), z = math.floor(pos.Z), t = os.time(), street = street}
        MP.exploreDirty = true
    end

    -- Record patrol route breadcrumb if moved >= 24 studs
    local lastPt = MP.routeHistory[#MP.routeHistory]
    if not lastPt or math.abs(lastPt.x - pos.X) + math.abs(lastPt.z - pos.Z) >= 24 then
        MP.routeHistory[#MP.routeHistory + 1] = {x = math.floor(pos.X), z = math.floor(pos.Z)}
        if #MP.routeHistory > 120 then table.remove(MP.routeHistory, 1) end
        MP.exploreDirty = true
    end

    -- Discover Asphalt road part under player & persist permanently
    if X.AP and X.AP.Road and X.AP.Road.classify then
        local surf, _, ins = X.AP.Road.classify(pos, pos.Y)
        if surf == "ROAD" and ins and ins:IsA("BasePart") then
            local rk = math.floor(ins.Position.X / 12) .. "," .. math.floor(ins.Position.Z / 12)
            if not MP.exploredRoads[rk] then
                local _, ry, _ = ins.CFrame:ToEulerAnglesYXZ()
                MP.exploredRoads[rk] = {
                    x = math.floor(ins.Position.X),
                    z = math.floor(ins.Position.Z),
                    w = math.floor(ins.Size.X),
                    h = math.floor(ins.Size.Z),
                    rot = -math.deg(ry),
                }
                MP.exploreDirty = true
            end
        end
    end

    if MP.exploreDirty and (now - (MP.lastDbAutoSaveT or 0) > 15) then
        MP.lastDbAutoSaveT = now
        MP.exploreDirty = false
        if MP.db then
            MP.db.exploredCells = MP.exploredCells
            MP.db.exploredRoads = MP.exploredRoads
            MP.db.routeHistory = MP.routeHistory
        end
        pcall(X.mapDbSave)
    end
end

--// Async one-time world geometry scan (roads, buildings, water/beach) using X.walk time-budgeting -> 0 FPS drop
function X.mapScanWorld(force)
    local MP = X.MAP
    if MP.geoScanning then return end
    X.mapDbLoad()
    if not force and MP.geo and #MP.geo.roads > 0 then
        X.mapDetectNative()
        MP.dbLoadStatus = "SIAP (AUTO-LOAD, SKIP SCAN)"
        if MP.ui and MP.ui.redrawGeo then pcall(MP.ui.redrawGeo) end
        if MP.ui and MP.ui.refreshDb then pcall(MP.ui.refreshDb) end
        return
    end
    if MP.geo and not force and (tick() - MP.geoTime) < 90 then return end
    MP.geoScanning = true
    MP.dbLoadStatus = force and "MEMINDAI ULANG..." or "MEMINDAI MAP..."
    if MP.ui and MP.ui.refreshDb then pcall(MP.ui.refreshDb) end
    task.spawn(function()
        X.mapDetectNative()
        local discLocs = {}
        local roads, bldgs, waters = {}, {}, {}
        local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
        local function expand(x, z)
            if x < minX then minX = x end
            if x > maxX then maxX = x end
            if z < minZ then minZ = z end
            if z > maxZ then maxZ = z end
        end

        for _, l in ipairs(X.landmarks()) do expand(l.x, l.z) end
        for _, p in ipairs(X.poiList()) do expand(p[2], p[4]) end

        pcall(X.walk, Workspace, function(o)
            if not o:IsA("BasePart") then return end
            if o.Transparency >= 0.98 then return end
            local sz = o.Size
            if sz.X < 4 and sz.Z < 4 then return end
            if o:IsDescendantOf(Players) or (LP.Character and o:IsDescendantOf(LP.Character)) then return end
            if Ents[o] or (o.Parent and Ents[o.Parent]) then return end

            local pos = o.Position
            local nl = o.Name:lower()
            local mat = o.Material

            -- Water / Beach / Coastline
            if mat == Enum.Material.Water or mat == Enum.Material.Sand
                or nl:find("ocean", 1, true) or nl:find("water", 1, true) or nl:find("beach", 1, true)
                or nl:find("coast", 1, true) or nl:find("bay", 1, true) or nl:find("sand", 1, true) then
                if sz.X >= 12 or sz.Z >= 12 then
                    if #waters < 220 then
                        local isSand = (mat == Enum.Material.Sand or nl:find("beach", 1, true) or nl:find("sand", 1, true))
                        waters[#waters + 1] = {
                            x = pos.X, z = pos.Z, w = math.max(sz.X, 4), h = math.max(sz.Z, 4),
                            rot = select(2, o.CFrame:ToEulerAnglesYXZ()),
                            sand = isSand,
                        }
                        expand(pos.X, pos.Z)
                    end
                end
                return
            end

            -- Roads / Streets / Highways / Parking
            if o.Anchored and sz.Y <= 4 and (sz.X >= 12 or sz.Z >= 12) then
                if mat == Enum.Material.Asphalt or nl:find("road", 1, true) or nl:find("street", 1, true)
                    or nl:find("highway", 1, true) or nl:find("avenue", 1, true) or nl:find("blvd", 1, true)
                    or nl:find("asphalt", 1, true) or nl:find("bridge", 1, true) or nl:find("runway", 1, true) then
                    if #roads < 320 then
                        local _, ry, _ = o.CFrame:ToEulerAnglesYXZ()
                        roads[#roads + 1] = {x = pos.X, z = pos.Z, w = sz.X, h = sz.Z, rot = -math.deg(ry)}
                        expand(pos.X, pos.Z)
                    end
                    return
                end
            end

            -- Buildings / Structures (+ Named Map Locations for Permanent DB)
            if o.Anchored and (sz.Y >= 8 or (sz.X >= 18 and sz.Z >= 18)) and sz.X < 600 and sz.Z < 600 then
                if mat ~= Enum.Material.Grass and mat ~= Enum.Material.LeafyGrass and mat ~= Enum.Material.Ground then
                    if #bldgs < 260 then
                        local _, ry, _ = o.CFrame:ToEulerAnglesYXZ()
                        bldgs[#bldgs + 1] = {x = pos.X, z = pos.Z, w = sz.X, h = sz.Z, rot = -math.deg(ry)}
                        expand(pos.X, pos.Z)
                    end
                    if #discLocs < 160 and #o.Name >= 4 and not nl:find("part", 1, true) and not nl:find("wall", 1, true) and not nl:find("floor", 1, true) and not nl:find("roof", 1, true) then
                        local pName = o.Parent and o.Parent ~= Workspace and o.Parent.Name or o.Name
                        if #pName >= 4 and not pName:lower():find("model", 1, true) then
                            discLocs[#discLocs + 1] = {name = pName, category = "BUILDING", x = pos.X, y = pos.Y, z = pos.Z, source = "Workspace Scan"}
                        end
                    end
                end
            end
        end, 0.002)

        -- Sample Roblox Terrain coastline/water/sand on coarse grid if Terrain exists and bounds are valid
        if minX < maxX and minZ < maxZ and Workspace:FindFirstChildOfClass("Terrain") then
            pcall(function()
                local tr = Workspace.Terrain
                local pad = 300
                local x0, x1 = minX - pad, maxX + pad
                local z0, z1 = minZ - pad, maxZ + pad
                local step = math.max(120, math.floor(math.max(x1 - x0, z1 - z0) / 28))
                for gx = x0, x1, step do
                    for gz = z0, z1, step do
                        if #waters >= 380 then break end
                        local reg3 = Region3.new(Vector3.new(gx - 8, -16, gz - 8), Vector3.new(gx + 8, 24, gz + 8)):ExpandToGrid(4)
                        local okm, mats = pcall(tr.ReadVoxels, tr, reg3, 4)
                        if okm and mats and mats.Size then
                            local foundW, foundS = false, false
                            for ix = 1, mats.Size.X do
                                for iy = 1, mats.Size.Y do
                                    for iz = 1, mats.Size.Z do
                                        local m = mats[ix][iy][iz]
                                        if m == Enum.Material.Water then foundW = true break
                                        elseif m == Enum.Material.Sand then foundS = true end
                                    end
                                    if foundW then break end
                                end
                                if foundW then break end
                            end
                            if foundW or foundS then
                                waters[#waters + 1] = {x = gx, z = gz, w = step * 1.05, h = step * 1.05, rot = 0, sand = not foundW}
                            end
                        end
                    end
                    task.wait()
                end
            end)
        end

        if minX == math.huge then minX, maxX, minZ, maxZ = -2500, 2500, -2500, 2500 end
        MP.geo = {
            roads = roads,
            buildings = bldgs,
            waters = waters,
            bounds = {minX = minX - 250, maxX = maxX + 250, minZ = minZ - 250, maxZ = maxZ + 250},
        }
        local addedN = X.mapDbMerge(discLocs, "Workspace Scan")
        MP.db.geo = MP.geo
        X.mapDbSave()
        MP.dbLoadStatus = "SCAN SELESAI (+" .. tostring(addedN) .. " baru)"
        MP.geoTime = tick()
        MP.geoScanning = false
        if MP.ui and MP.ui.redrawGeo then pcall(MP.ui.redrawGeo) end
        if MP.ui and MP.ui.refreshDb then pcall(MP.ui.refreshDb) end
    end)
end

--// Collect all active Calls from DRAXX systems (ReplicatedStorage.Calls Scene_, MDT, Backup, Pursuit, IncidentState, Lifeguard)
function X.mapCollectCallsRaw()
    local list = {}
    local seen = {}
    local function push(item)
        if not item or not item.pos then return end
        local uid = item.uid or (tostring(item.tag) .. ":" .. tostring(item.label))
        if seen[uid] then return end
        seen[uid] = true
        list[#list + 1] = item
    end

    for _, e in ipairs(X.Inc.list or {}) do
        local pos = X.incPosFast(e)
        if pos then
            local cid = e.callId
            if not cid then
                cid = tostring(e.label or ""):match("#(%w+)")
            end
            local title = e.title
            if not title or title == "" then
                if e.tag == "SCENE" then title = "Active Scene Call"
                elseif e.tag == "BACKUP" then title = e.label
                elseif e.tag == "PURS" then title = "Pursuit Suspect"
                elseif e.tag == "EVENT" then
                    local kind = e.obj and e.obj.GetAttribute and e.obj:GetAttribute("Kind")
                    local sev = e.obj and e.obj.GetAttribute and e.obj:GetAttribute("Severity")
                    if kind and tostring(kind) ~= "" then
                        title = string.upper(tostring(kind)) .. (sev and (" (Sev " .. tostring(sev) .. ")") or "")
                    else
                        title = e.label
                    end
                else title = e.label or "DATA NOT AVAILABLE" end
            end
            local loc = e.location
            if not loc or loc == "" then
                loc = (e.place and X.cleanPlace(e.place)) or X.nearLandmark(pos) or "DATA NOT AVAILABLE"
            end
            push({
                uid = e.uid or (e.tag .. ":" .. tostring(e.label)),
                tag = e.tag or "CALL",
                category = e.category or e.tag or "CALL",
                callId = cid or "DATA NOT AVAILABLE",
                title = title,
                location = loc,
                status = e.status or "Active",
                pos = pos,
                exact = e.exact,
                raw = e,
            })
        end
    end

    -- Lifeguard profile calls if active
    if currentProfile == PROFILES.lifeguard and X.LG and X.LG.calls then
        for _, c in ipairs(X.LG.calls()) do
            push({
                uid = "LG:" .. tostring(c.id),
                tag = "SCENE",
                category = "SCENE",
                callId = tostring(c.id),
                title = c.title or "Lifeguard Call",
                location = (c.where ~= "" and c.where) or "DATA NOT AVAILABLE",
                status = (c.id == LP:GetAttribute("OnCall")) and "MY ACTIVE CALL" or "Active",
                pos = c.pos,
                exact = c.sea,
                raw = c,
            })
        end
    end

    return list
end

--// ===== SMART INCIDENT ENGINE =====
--// Satu kejadian = satu marker. Hubungan data yang dipakai untuk menggabung (bukan sekadar berdekatan):
--//   1) ID call yang sama (SCENE Scene_<id> + MDT "#id")  -> satu incident
--//   2) pemain dengan atribut CallId == id incident        -> unit yang menangani (EN ROUTE / ON SCENE)
--//   3) BACKUP: pemain NeedBackup yang CallId-nya == id incident
--//   4) PURSUIT / EVENT: hanya digabung bila ada unit penangani incident itu di dekatnya (<=150 / <=100 stud)
--//   5) ACTOR: NPC yang berstatus suspect/borgol/ditahan/kabur dalam radius 70 stud dari TKP (status dari data Duty game)
--// Status RESOLVED/CANCELLED = call hilang dari game; RESOLVED bila pernah ada unit/penangkapan (turunan heuristik).
X.IncHist = X.IncHist or {}
X.IncClosed = X.IncClosed or {}
X.DcCache = X.DcCache or {}
X.IncActorCache = X.IncActorCache or {}
X.INC_COL = {
    ["ACTIVE"] = Color3.fromRGB(255, 70, 70), ["UNIT EN ROUTE"] = Color3.fromRGB(255, 160, 50),
    ["UNITS ON SCENE"] = Color3.fromRGB(70, 140, 255), ["SUSPECT APPREHENDED"] = Color3.fromRGB(70, 220, 120),
    ["AWAITING TRANSPORT"] = Color3.fromRGB(60, 210, 200), ["RESOLVED"] = Color3.fromRGB(130, 140, 150),
    ["CANCELLED"] = Color3.fromRGB(110, 115, 125),
}
function X.mapIncColor(st) return X.INC_COL[st] or Color3.fromRGB(255, 70, 70) end
function X.mapHex(c) return string.format("#%02x%02x%02x", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255)) end

if not X._dcHooked then
    X._dcHooked = true
    conn(Players.PlayerRemoving, function(p)
        local pos, src = X.playerPos(p)
        if pos then
            local police = false
            pcall(function() police = X.resolvePlayerIntel(p).isPolice end)
            X.DcCache[p.UserId] = {name = p.Name, display = p.DisplayName, pos = pos, t = tick(), police = police}
        end
    end)
end

function X.mapPlayerVehicle(p)
    local v
    pcall(function()
        local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        if seat then
            local m = seat:FindFirstAncestorOfClass("Model")
            v = (m and m.Name) or seat.Name
        end
    end)
    return v
end

--// pemain untuk peta: LIVE / LAST KNOWN POSITION / DISCONNECTED, tanpa mengarang koordinat
function X.mapCollectPlayers()
    local out, now = {}, tick()
    local present = {}
    for _, p in ipairs(Players:GetPlayers()) do
        present[p.UserId] = true
        if p ~= LP then
            local pos, src, age = X.playerPos(p)
            if pos then
                local okI, intel = pcall(X.resolvePlayerIntel, p)
                if not okI then intel = nil end
                local isUnit = intel and intel.isPolice or false
                local last = src ~= "LIVE"
                local veh = X.mapPlayerVehicle(p) or (intel and intel.motorCar) or nil
                local hp, act
                pcall(function()
                    local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        hp = math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)
                        if hum.Health <= 0 then act = "DOWN / DEAD"
                        elseif hum.SeatPart then act = "IN VEHICLE"
                        elseif hum.MoveDirection.Magnitude > 0.1 then act = "MOVING"
                        else act = "STANDING" end
                    end
                end)
                out[#out + 1] = {
                    uid = "PLR:" .. tostring(p.UserId), tag = "PLAYER", isPlayer = true, plr = p, userId = p.UserId,
                    name = p.Name, display = p.DisplayName,
                    category = last and "LAST" or (isUnit and "UNIT" or "PLAYER"),
                    title = p.DisplayName .. " (@" .. p.Name .. ")",
                    location = (intel and intel.street) or X.nearLandmark(pos) or "DATA NOT AVAILABLE",
                    status = last and "LAST KNOWN POSITION" or "LIVE", pos = pos, exact = false,
                    srcLive = not last, age = age or 0, intel = intel, isUnit = isUnit, vehicle = veh, hp = hp, act = act,
                    cid = p:GetAttribute("CallId"),
                }
            end
        end
    end
    for uid, d in pairs(X.DcCache) do
        if present[uid] or now - d.t > 90 then
            X.DcCache[uid] = nil
        else
            out[#out + 1] = {
                uid = "PLR:" .. tostring(uid), tag = "PLAYER", isPlayer = true, dc = true, userId = uid, name = d.name, display = d.display,
                category = "DC", title = d.display .. " (@" .. d.name .. ")", location = X.nearLandmark(d.pos) or "DATA NOT AVAILABLE",
                status = "DISCONNECTED", pos = d.pos, exact = false, srcLive = false, age = now - d.t, isUnit = d.police,
            }
        end
    end
    return out
end

--// ===== NPC STATUS MANAGER: state machine + tracking persisten (sumber: Duty.State game, atribut NPC, Ents; tanpa remote/API karangan) =====
X.NPCS = X.NPCS or {rec = {}, byUid = {}, lost = {}, fin = {}, counts = {}, seq = 0, cur = 0}
X.NPC_KEYS = {"ACTIVE", "CUFFED", "PENDING", "TRANSPORTING", "TRANSPORTED", "UNKNOWN"}
X.NPC_LBL = {ACTIVE = "ACTIVE", CUFFED = "CUFFED", PENDING = "TRANSPORT PENDING", TRANSPORTING = "TRANSPORTING", TRANSPORTED = "TRANSPORTED", UNKNOWN = "UNKNOWN"}
X.NPC_COL = {ACTIVE = Color3.fromRGB(150, 170, 205), CUFFED = Color3.fromRGB(255, 140, 40), PENDING = Color3.fromRGB(255, 215, 60),
    TRANSPORTING = Color3.fromRGB(60, 200, 255), TRANSPORTED = Color3.fromRGB(80, 210, 120), UNKNOWN = Color3.fromRGB(120, 125, 135)}
X.NPC_ICON = {ACTIVE = "N", CUFFED = "C", PENDING = "P", TRANSPORTING = ">", TRANSPORTED = "OK", UNKNOWN = "?"}

function X.npcSet(rec, st, src, now)
    if rec.status ~= st then
        rec.prev = rec.status
        rec.status = st
        rec.since = now
        rec.hist = rec.hist or {}
        rec.hist[#rec.hist + 1] = {st, now}
        if rec.byMe and X.npcNotify ~= false and (st == "PENDING" or st == "TRANSPORTING" or st == "TRANSPORTED") then
            pcall(notify, "NPC " .. tostring(rec.name) .. ": " .. X.NPC_LBL[st])
        end
        if #rec.hist > 8 then table.remove(rec.hist, 1) end
    end
    rec.src = src
end

function X.isTransportVan(cm)
    if not cm then return false end
    if cm:GetAttribute("Service") == "transport" then return true end
    local nl = cm.Name:lower()
    local dn = tostring(cm:GetAttribute("DisplayName") or cm:GetAttribute("CivModel") or ""):lower()
    return nl:find("transport van", 1, true) ~= nil or dn:find("prisoner transport", 1, true) ~= nil
end
function X.npcUpdateOne(m, e, now)
    local N = X.NPCS
    local ok0, pv = pcall(function() return m:GetPivot().Position end)
    if not ok0 or not pv then return end
    local rec = N.rec[m]
    if not rec then
        -- reconnect: rekaman yang baru hilang (<8 dtk) dengan nama sama & posisi dekat = NPC yang sama (referensi berganti)
        for i, l in ipairs(N.lost) do
            if l.rec.nm == m.Name and l.rec.pos and (l.rec.pos - pv).Magnitude < 25 and now - l.t < 8 then
                rec = l.rec
                table.remove(N.lost, i)
                rec.m = m
                break
            end
        end
        if not rec then
            N.seq = N.seq + 1
            rec = {m = m, nm = m.Name, uid = "NPC:" .. N.seq, status = "ACTIVE", since = now, first = now, src = "default"}
            local okn, nm = pcall(X.npcId, m, e, nil)
            rec.name = (okn and nm) or m.Name
            rec.item = {uid = rec.uid, isNpc = true, tag = "NPC", rec = rec}
        end
        rec.m = m
        N.rec[m] = rec
        N.byUid[rec.uid] = rec
    end
    local okc, mdc = pcall(X.classifyNPC, m, e, e.hum, pv, now)
    if not okc or type(mdc) ~= "table" then
        X.npcSet(rec, "UNKNOWN", "klasifikasi gagal", now)
        rec.pos = pv
        return
    end
    if mdc.isOfficer or mdc.isAnimal then -- bukan target NPC sipil
        N.rec[m] = nil N.byUid[rec.uid] = nil
        return
    end
    rec.pos = pv
    rec.act, rec.street, rec.suspect = mdc.act, mdc.street, (mdc.isSuspect or mdc.isFleeing or e.armed) and true or false
    rec.armed, rec.fleeing = e.armed and true or false, mdc.isFleeing
    local duty = e.dutyInfo
    rec.seed = X.seedOf and X.seedOf(m) or nil
    rec.by = duty and duty.by or nil
    rec.escort = duty and tonumber(duty.escort) or 0
    local held = mdc.isCuffed or mdc.isInCustody
    local was = rec.status
    local wasHeld = (was == "CUFFED" or was == "PENDING" or was == "TRANSPORTING")
    -- mobil tempat NPC duduk (SeatPart nyata, cadangan: posisi di dalam mobil)
    local carM
    if held or wasHeld then
        pcall(function()
            local sp = e.hum and e.hum.SeatPart
            carM = sp and sp:FindFirstAncestorOfClass("Model")
        end)
        if not carM then local okc2, cm = pcall(X.carAtPos, pv) carM = okc2 and cm or nil end
    end
    rec.carName = carM and carM.Name or nil
    local inVan = carM and X.isTransportVan(carM) or false
    -- petugas yang memborgol (By = UserId), jam borgol nyata (At = jam server), jenis (ped/driver), ucapan terakhir
    if duty then
        if duty.by ~= rec.byId then
            rec.byId = duty.by
            local uidn = tonumber(duty.by)
            local pl = (uidn and uidn > 0) and Players:GetPlayerByUserId(uidn) or nil
            rec.byName = pl and (pl.DisplayName ~= "" and pl.DisplayName or pl.Name) or nil
            rec.byMe = pl == LP
        end
        if tostring(duty.state or ""):lower() == "cuffed" and tonumber(duty.at) then rec.cuffAt = tonumber(duty.at) end
        rec.kind, rec.say = duty.kind, duty.say
    end
    local st, src
    if inVan and (held or wasHeld) then
        st, src = "TRANSPORTING", "duduk di " .. tostring(carM.Name)
    elseif mdc.isTransportPending then
        st, src = "PENDING", mdc.transportSrc or "state game"
        if mdc.transportSrc == "state/atribut game" then rec.pendGame = true end
    elseif was == "PENDING" and held and rec.pendGame then
        st, src = "PENDING", "state/atribut game (dipertahankan)"
    elseif held then
        st, src = "CUFFED", mdc.isCuffed and "Duty.State/atribut borgol" or "Duty.Escort/By (ditahan)"
        rec.pendGame = nil
    else
        st, src = "ACTIVE", mdc.isDetained and "menyerah (belum diborgol)" or "tidak ada tanda borgol/transport"
        rec.pendGame = nil
    end
    X.npcSet(rec, st, src, now)
    -- item Map (tabel dipakai ulang agar pilihan/marker tidak berganti identitas)
    local it = rec.item
    it.name, it.title, it.pos, it.npcStatus, it.status = rec.name, rec.name, pv, rec.status, X.NPC_LBL[rec.status]
    it.since, it.src, it.suspect, it.act, it.street, it.prev = rec.since, rec.src, rec.suspect, rec.act, rec.street, rec.prev
    it.npcSeed = rec.seed
    it.byName, it.byMe, it.cuffAt, it.kind, it.say, it.carName = rec.byName, rec.byMe, rec.cuffAt, rec.kind, rec.say, rec.carName
    if now - (rec.locT or 0) > 3 then
        rec.locT = now
        local okl, lm = pcall(X.nearLandmark, pv, 300)
        rec.loc = okl and lm or nil
    end
    it.location = rec.loc or "Area terbuka"
end

function X.npcTick(now)
    local N = X.NPCS
    -- 1) prioritas: yang sudah bukan ACTIVE (perubahan status cepat terlihat)
    local pri = 0
    for m, rec in pairs(N.rec) do
        if rec.status ~= "ACTIVE" and m.Parent and Ents[m] and pri < 25 then
            pri = pri + 1
            X.npcUpdateOne(m, Ents[m], now)
        end
    end
    -- 2) round robin semua NPC (budget 30 per tick, anti FPS drop)
    if not N.list or N.cur >= #N.list then
        N.list = {}
        for m, e in pairs(Ents) do if e.kind == "NPC" then N.list[#N.list + 1] = m end end
        N.cur = 0
    end
    local budget = 30
    while budget > 0 and N.cur < #N.list do
        N.cur = N.cur + 1
        budget = budget - 1
        local m = N.list[N.cur]
        local e = Ents[m]
        if e and e.kind == "NPC" and m.Parent then X.npcUpdateOne(m, e, now) end
    end
    -- 3) cleanup: model hilang -> reconnect window 8 dtk; PENDING/TRANSPORTING yang hilang = TRANSPORTED (inferensi), lainnya dibuang
    for m, rec in pairs(N.rec) do
        if not m.Parent then
            N.rec[m] = nil
            if rec.status == "PENDING" or rec.status == "TRANSPORTING" then
                N.lost[#N.lost + 1] = {rec = rec, t = now}
            else
                N.byUid[rec.uid] = nil
            end
        end
    end
    for i = #N.lost, 1, -1 do
        local l = N.lost[i]
        if now - l.t >= 8 then
            table.remove(N.lost, i)
            local rec = l.rec
            if N.rec[rec.m] == rec then -- sudah di-reconnect
            else
                X.npcSet(rec, "TRANSPORTED", "inferensi: NPC hilang saat " .. X.NPC_LBL[rec.status] .. " (game tidak menyediakan status selesai)", now)
                rec.gone = now
                rec.item.npcStatus, rec.item.status, rec.item.since, rec.item.src = rec.status, X.NPC_LBL.TRANSPORTED, now, rec.src
                N.fin[rec.uid] = rec
            end
        end
    end
    local nf = 0
    for uid, rec in pairs(N.fin) do
        nf = nf + 1
        if now - (rec.gone or now) > 600 then N.fin[uid] = nil N.byUid[uid] = nil end
    end
    if nf > 40 then -- batasi riwayat TRANSPORTED
        local oldest, ou
        for uid, rec in pairs(N.fin) do if not oldest or rec.gone < oldest then oldest, ou = rec.gone, uid end end
        if ou then N.byUid[ou] = nil N.fin[ou] = nil end
    end
end

--// daftar item Map (terurut jarak, maks 150) + hitungan dashboard
function X.mapCollectNpcs()
    local N = X.NPCS
    local r = myRoot()
    local mp = r and r.Position
    local out, counts = {}, {TOTAL = 0}
    for _, k in ipairs(X.NPC_KEYS) do counts[k] = 0 end
    local function add(rec)
        local it = rec.item
        if not it.pos then return end
        counts.TOTAL = counts.TOTAL + 1
        counts[rec.status] = (counts[rec.status] or 0) + 1
        it.dist = mp and (it.pos - mp).Magnitude or math.huge
        out[#out + 1] = it
    end
    for _, rec in pairs(N.rec) do add(rec) end
    for _, rec in pairs(N.fin) do add(rec) end
    N.counts = counts
    table.sort(out, function(a, b) return a.dist < b.dist end)
    for i = #out, 151, -1 do out[i] = nil end
    return out
end
function X.npcAllowXh(m)
    local rec = X.NPCS.rec[m]
    return (not rec) or rec.status == "ACTIVE" or rec.status == "UNKNOWN"
end
task.spawn(function()
    while running do
        local ok, err = pcall(X.npcTick, tick())
        if not ok then
            X.npcErr = (X.npcErr or 0) + 1
            X.npcLastErr = tostring(err)
            task.wait(math.min(5, 0.5 * X.npcErr)) -- backoff, tidak crash loop
        else
            X.npcErr = 0
        end
        task.wait(0.35)
    end
end)

--// actor/suspect dari NPC dekat TKP (hanya yang statusnya memang ditandai game: suspect/borgol/ditahan/kabur)
function X.mapIncActors(inc, now)
    local cch = X.IncActorCache[inc.uid]
    if cch and now - cch.t < 1.5 then return cch.list end
    local list, n = {}, 0
    if inc.pos then
        for m, e in pairs(Ents) do
            if e.kind == "NPC" and m.Parent then
                local ok, pv = pcall(function() return m:GetPivot().Position end)
                if ok and pv and (pv - inc.pos).Magnitude <= 70 and not X.animalInfo(m) then
                    n = n + 1
                    if n > 80 then break end
                    local okc, mdc = pcall(X.classifyNPC, m, e, e.hum, pv, now)
                    if okc and mdc and not mdc.isOfficer and (mdc.isSuspect or mdc.isCuffed or mdc.isDetained or mdc.isFleeing or mdc.isInCustody or mdc.isTransportPending) then
                        local nm = m.Name
                        pcall(function() nm = X.npcId(m, e, nil) or nm end)
                        local st = mdc.isTransportPending and "TRANSPORT PENDING" or (mdc.isCuffed and "CUFFED")
                            or ((mdc.isInCustody or mdc.isDetained) and "IN CUSTODY") or (mdc.isFleeing and "FLEEING") or "SUSPECT"
                        list[#list + 1] = {name = nm, pos = pv, state = st, cuffed = mdc.isCuffed, detained = mdc.isDetained or mdc.isInCustody,
                            fleeing = mdc.isFleeing, transport = mdc.isTransportPending, act = mdc.act, street = mdc.street, dist = (pv - inc.pos).Magnitude}
                    end
                end
            end
        end
    end
    X.IncActorCache[inc.uid] = {t = now, list = list}
    return list
end

function X.mapIncPersist(rec)
    local MP = X.MAP
    if not MP.db then return end
    MP.db.incHist = MP.db.incHist or {}
    table.insert(MP.db.incHist, rec)
    while #MP.db.incHist > 30 do table.remove(MP.db.incHist, 1) end
    if tick() - (X._incSaveT or 0) > 10 then
        X._incSaveT = tick()
        task.spawn(function() pcall(X.mapDbSave) end)
    end
end

function X.mapLoadIncHist()
    local MP = X.MAP
    if X._incHistLoaded or not (MP.db and MP.dbLoaded) then return end
    X._incHistLoaded = true
    local keep = {}
    for _, r in ipairs(MP.db.incHist or {}) do
        if type(r) == "table" and type(r.closedAt) == "number" and os.time() - r.closedAt < 1800 and type(r.x) == "number" and type(r.z) == "number" then
            keep[#keep + 1] = r
            X.IncClosed[#X.IncClosed + 1] = {uid = "INC:" .. tostring(r.id) .. "#h", lifecycle = r.lifecycle or "RESOLVED", unix = r.closedAt, persisted = true,
                snap = {title = r.title, callId = r.id, location = r.location, pos = Vector3.new(r.x, r.y or 3, r.z), units = r.units or 0, apprehended = r.apprehended}}
        end
    end
    MP.db.incHist = keep -- data lama (>30 menit) dibuang, status real-time tidak disimpan sebagai fakta permanen
end

function X.mapResolvedItems()
    pcall(X.mapLoadIncHist)
    local out, nowU = {}, os.time()
    for _, r in ipairs(X.IncClosed) do
        local age = r.unix and (nowU - r.unix) or (tick() - (r.closedAt or tick()))
        if age < 1800 and r.snap and r.snap.pos then
            out[#out + 1] = {
                uid = r.uid, tag = "INCIDENT", category = "INCIDENT", isIncident = true, resolved = true, callId = r.snap.callId,
                title = r.snap.title or "DATA NOT AVAILABLE", location = r.snap.location or "DATA NOT AVAILABLE", pos = r.snap.pos, exact = true,
                status = r.lifecycle, lifecycle = r.lifecycle, units = {}, actors = {}, closedAge = age, nUnits = r.snap.units or 0,
                apprehended = r.snap.apprehended, firstSeen = tick(), log = {},
            }
        end
    end
    return out
end

function X.mapCollectCalls()
    local raw = X.mapCollectCallsRaw()
    local now = tick()
    -- pemain (posisi + atribut call) dikumpulkan sekali
    local pinfo, byDisplay = {}, {}
    for _, p in ipairs(Players:GetPlayers()) do
        local pos, src, age = X.playerPos(p)
        local intel
        pcall(function() intel = X.resolvePlayerIntel(p) end)
        local cid = p:GetAttribute("CallId")
        cid = (cid ~= nil and tostring(cid) ~= "" and tostring(cid) ~= "0") and tostring(cid) or nil
        local pi = {p = p, pos = pos, src = src, age = age or 0, intel = intel, police = intel and intel.isPolice or false, cid = cid,
            need = p:GetAttribute("NeedBackup") == true, me = (p == LP)}
        pinfo[#pinfo + 1] = pi
        byDisplay[p.DisplayName] = pi
    end
    -- 1) kelompokkan berdasarkan ID call
    local groups, order, left = {}, {}, {}
    for _, c in ipairs(raw) do
        local id = tostring(c.callId or ""):match("^(%d+)$")
        if id and (c.tag == "SCENE" or c.tag == "CALL") then
            local g = groups[id]
            if not g then g = {id = id, items = {}} groups[id] = g order[#order + 1] = g end
            g.items[#g.items + 1] = c
        else
            left[#left + 1] = c
        end
    end
    local incs = {}
    local function generic(t) return t == nil or t == "" or t == "DATA NOT AVAILABLE" or t == "Active Scene Call" or t == "Call" end
    for _, g in ipairs(order) do
        local prim = g.items[1]
        local title, loc, rawSt, linked, seenTag = nil, nil, nil, {}, {}
        for _, it in ipairs(g.items) do
            if it.tag == "SCENE" and it.pos and (it.exact or not prim.exact) then prim = it end
            if not generic(it.title) and not title then title = it.title end
            if (not loc or loc == "DATA NOT AVAILABLE") and it.location and it.location ~= "" then loc = it.location end
            if it.status and tostring(it.status) ~= "Active" and tostring(it.status) ~= "" then rawSt = tostring(it.status) end
            if not seenTag[it.tag] then seenTag[it.tag] = true linked[#linked + 1] = it.tag end
        end
        incs[#incs + 1] = {
            uid = "INC:" .. g.id, tag = "INCIDENT", category = "INCIDENT", isIncident = true, callId = g.id,
            title = title or ("Incident #" .. g.id), location = loc or "DATA NOT AVAILABLE", pos = prim.pos, exact = prim.exact,
            raw = prim.raw, rawStatus = rawSt, linked = linked, backup = {}, events = {}, units = {}, actors = {},
        }
    end
    -- 2) kejadian lain: digabung hanya bila ada bukti hubungan data
    local standalone = {}
    local function incWithHandlerNear(pos, rad)
        for _, inc in ipairs(incs) do
            for _, pi in ipairs(pinfo) do
                if pi.cid == inc.callId and pi.pos and pos and (pi.pos - pos).Magnitude <= rad then return inc end
            end
        end
    end
    for _, c in ipairs(left) do
        local merged = false
        if c.tag == "BACKUP" then
            local dn = tostring(c.label or ""):gsub("^BACKUP ", "")
            local pi = byDisplay[dn]
            local inc = pi and pi.cid and (function() for _, i in ipairs(incs) do if i.callId == pi.cid then return i end end end)()
            if inc then inc.backup[#inc.backup + 1] = dn inc.linked[#inc.linked + 1] = "BACKUP" merged = true end
        elseif c.tag == "PURS" then
            local inc = incWithHandlerNear(c.pos, 150)
            if inc then inc.pursuitPos = c.pos inc.linked[#inc.linked + 1] = "PURS" merged = true end
        elseif c.tag == "EVENT" then
            local inc = incWithHandlerNear(c.pos, 100)
            if inc and inc.pos and c.pos and (inc.pos - c.pos).Magnitude <= 60 then
                inc.events[#inc.events + 1] = tostring(c.label) inc.linked[#inc.linked + 1] = "EVENT" merged = true
            end
        elseif c.tag == "MARK" then
            for _, inc in ipairs(incs) do
                if inc.pos and c.pos and (inc.pos - c.pos).Magnitude <= 40 then merged = true break end
            end
        end
        if not merged then standalone[#standalone + 1] = c end
    end
    -- 3) unit, actor, status per incident
    local alive = {}
    for _, inc in ipairs(incs) do
        alive[inc.uid] = true
        local onScene, enRoute = 0, 0
        for _, pi in ipairs(pinfo) do
            local handler = (pi.cid ~= nil and pi.cid == inc.callId)
            local d = (pi.pos and inc.pos) and (pi.pos - inc.pos).Magnitude or nil
            local near = d and d <= 45 and pi.police
            if handler or near then
                local st
                if d and d <= 45 then st = "ON SCENE" onScene = onScene + 1
                elseif handler then st = d and "EN ROUTE" or "ASSIGNED (posisi tidak tersedia)" enRoute = enRoute + 1
                end
                inc.units[#inc.units + 1] = {
                    plr = pi.p, name = pi.p.Name, display = pi.p.DisplayName, userId = pi.p.UserId, me = pi.me, dist = d, state = st, pos = pi.pos,
                    live = pi.src == "LIVE", age = pi.age, rank = pi.intel and pi.intel.rankTitle, dept = pi.intel and pi.intel.dept,
                    vehicle = X.mapPlayerVehicle(pi.p) or (pi.intel and pi.intel.motorCar), handler = handler,
                }
            end
        end
        table.sort(inc.units, function(a, b) return (a.dist or 1e9) < (b.dist or 1e9) end)
        inc.nOnScene, inc.nEnRoute = onScene, enRoute
        inc.actors = X.mapIncActors(inc, now)
        local appre, trans = false, false
        for _, a in ipairs(inc.actors) do
            if a.cuffed or a.detained then appre = true end
            if a.transport then trans = true end
        end
        local st = "ACTIVE"
        if trans then st = "AWAITING TRANSPORT"
        elseif appre then st = "SUSPECT APPREHENDED"
        elseif onScene > 0 then st = "UNITS ON SCENE"
        elseif enRoute > 0 then st = "UNIT EN ROUTE" end
        inc.status, inc.lifecycle, inc.apprehended = st, st, appre
        local h = X.IncHist[inc.uid]
        if not h then h = {first = now, firstUnix = os.time(), log = {}, maxUnits = 0} X.IncHist[inc.uid] = h end
        if #inc.units > h.maxUnits then h.maxUnits = #inc.units end
        if appre then h.appre = true end
        if h.last ~= st then h.last = st h.log[#h.log + 1] = {st, now} if #h.log > 12 then table.remove(h.log, 1) end end
        inc.firstSeen, inc.log = h.first, h.log
        h.snap = {title = inc.title, callId = inc.callId, location = inc.location, pos = inc.pos}
    end
    -- 4) incident yang hilang dari game -> riwayat (RESOLVED bila pernah ada unit/penangkapan, selain itu CANCELLED)
    for uid, h in pairs(X.IncHist) do
        if not alive[uid] and not h.closed then
            h.closed = true
            if h.snap and h.snap.pos then
                local lc = (h.maxUnits > 0 or h.appre) and "RESOLVED" or "CANCELLED"
                X.IncClosed[#X.IncClosed + 1] = {uid = uid .. "#c", lifecycle = lc, closedAt = now, unix = os.time(),
                    snap = {title = h.snap.title, callId = h.snap.callId, location = h.snap.location, pos = h.snap.pos, units = h.maxUnits, apprehended = h.appre}}
                if #X.IncClosed > 30 then table.remove(X.IncClosed, 1) end
                X.mapIncPersist({id = h.snap.callId, title = h.snap.title, location = h.snap.location, x = h.snap.pos.X, y = h.snap.pos.Y, z = h.snap.pos.Z,
                    closedAt = os.time(), lifecycle = lc, units = h.maxUnits, apprehended = h.appre})
            end
            X.IncHist[uid] = nil
            X.IncActorCache[uid] = nil
        end
    end
    for _, c in ipairs(standalone) do incs[#incs + 1] = c end
    return incs
end

--// Find player's own active call from CallId / OnCall / CallDoorPulse
function X.mapMyActiveCall(calls)
    local cid = LP:GetAttribute("CallId") or LP:GetAttribute("OnCall")
    if cid ~= nil and tostring(cid) ~= "" and tostring(cid) ~= "0" then
        local sid = tostring(cid)
        for _, c in ipairs(calls) do
            if tostring(c.callId) == sid or c.uid == ("SCENE:" .. sid) or c.uid == ("LG:" .. sid) or c.uid == ("INC:" .. sid) then
                return c
            end
        end
        -- Direct fallback to ReplicatedStorage.Calls Scene_&lt;CallId&gt;
        local cf = X.RS:FindFirstChild("Calls")
        local sv = cf and cf:GetAttribute("Scene_" .. sid)
        local p = sv and X.posFrom(sv)
        if p then
            return {
                uid = "SCENE:" .. sid,
                tag = "SCENE",
                category = "SCENE",
                callId = sid,
                title = "My Active Call #" .. sid,
                location = X.nearLandmark(p) or "DATA NOT AVAILABLE",
                status = "MY ACTIVE CALL",
                pos = p,
                exact = true,
            }
        end
    end
    -- Fallback to CallDoorPulse (active call marker in Camera)
    for _, c in ipairs(calls) do
        if c.tag == "MARK" and tostring(c.title):lower():find("call aktif", 1, true) then
            return c
        end
    end
    return nil
end

function X.mapCallStyle(cat)
    if cat == "UNIT" then return "U", Color3.fromRGB(70, 140, 255)
    elseif cat == "PLAYER" then return "p", Color3.fromRGB(150, 160, 175)
    elseif cat == "LAST" then return "?", Color3.fromRGB(240, 170, 50)
    elseif cat == "BACKUP" then return "!", Color3.fromRGB(255, 65, 65)
    elseif cat == "SCENE" then return "C", Color3.fromRGB(255, 130, 50)
    elseif cat == "CALL" then return "D", Color3.fromRGB(40, 205, 230)
    elseif cat == "PURS" then return "P", Color3.fromRGB(190, 95, 255)
    elseif cat == "EVENT" then return "E", Color3.fromRGB(255, 210, 60)
    else return "M", Color3.fromRGB(80, 225, 150) end
end

function X.mapTeleport(pos, exact, label, statusLabel)
    if typeof(pos) ~= "Vector3" then
        local msg = "Gagal TP: koordinat tidak tersedia (DATA NOT AVAILABLE)"
        if statusLabel then statusLabel.Text = msg statusLabel.TextColor3 = Color3.fromRGB(255, 95, 95) end
        notify(msg)
        return false
    end
    if X.tpBusyT and os.clock() - X.tpBusyT < 3 then
        local msg = "TP sedang diproses, tunggu sebentar"
        if statusLabel then statusLabel.Text = msg statusLabel.TextColor3 = Color3.fromRGB(255, 180, 70) end
        notify(msg)
        return false
    end
    do -- tunggu karakter (respawn / loading) sampai 5 dtk
        local t0 = os.clock()
        while not myRoot() and os.clock() - t0 < 5 do task.wait(0.2) end
    end
    X.tpBusyT = os.clock()
    if not myRoot() then
        X.tpBusyT = nil
        local msg = "Gagal TP: karakter belum siap. Waypoint tetap tersedia."
        if statusLabel then statusLabel.Text = msg statusLabel.TextColor3 = Color3.fromRGB(255, 180, 70) end
        notify(msg)
        return false
    end
    local before = myRoot().Position
    local okp, ok = pcall(X.tpTo, pos, exact, true)
    ok = okp and ok
    if ok then
        local msg = "TP berhasil ke " .. X.cut(label or "lokasi", 28)
        if statusLabel then statusLabel.Text = msg statusLabel.TextColor3 = Color3.fromRGB(80, 240, 140) end
        notify(msg)
        -- Verify after short delay in case server rubber-bands player back
        task.delay(0.8, function()
            local r = myRoot()
            X.tpBusyT = nil
            if r and (r.Position - before).Magnitude < 3 and (before - pos).Magnitude > 25 then
                if not X.tpRetried then -- coba sekali lagi lewat API yang sama (bukan bypass)
                    X.tpRetried = true
                    task.delay(2, function() X.tpRetried = nil end)
                    pcall(X.tpTo, pos, exact, true)
                end
                local warnMsg = "Server menahan teleport. Gunakan Set Waypoint untuk navigasi manual."
                if statusLabel and statusLabel.Parent then
                    statusLabel.Text = warnMsg
                    statusLabel.TextColor3 = Color3.fromRGB(255, 185, 70)
                end
                notify(warnMsg)
            end
        end)
        return true
    else
        X.tpBusyT = nil
        local msg = "TP gagal / ditolak. Gunakan Waypoint untuk navigasi."
        if statusLabel then statusLabel.Text = msg statusLabel.TextColor3 = Color3.fromRGB(255, 95, 95) end
        notify(msg)
        return false
    end
end

--// ================= KENDARAAN TEAM: data & gambar =================
X.teamVeh = X.teamVeh or {}
do
    local ok, raw = pcall(function() return isfile and isfile("DRAXX_teamveh.json") and readfile("DRAXX_teamveh.json") end)
    if ok and raw then
        local ok2, t = pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end)
        if ok2 and type(t) == "table" then
            for tab, arr in pairs(t) do
                local set = {}
                for _, k in ipairs(arr) do set[k] = true end
                X.teamVeh[tab] = set
            end
        end
    end
end
function X.saveTeamVeh()
    if not writefile then return end
    local out = {}
    for tab, set in pairs(X.teamVeh) do
        local arr = {}
        for k in pairs(set) do arr[#arr + 1] = k end
        table.sort(arr)
        out[tab] = arr
    end
    writefile("DRAXX_teamveh.json", game:GetService("HttpService"):JSONEncode(out))
end
--// ================= AVATAR: cache + request async dengan timeout/retry + placeholder konsisten =================
X.AV_PH = "rbxasset://textures/ui/GuiImagePlaceholder.png"
X.avCache = X.avCache or {}
function X.avImage(uid)
    uid = tonumber(uid)
    local c = uid and X.avCache[uid]
    return (c and c.img) or (uid and ("rbxthumb://type=AvatarHeadShot&id=" .. uid .. "&w=100&h=100")) or X.AV_PH
end
function X.setAvatar(img, uid)
    if not img then return end
    uid = tonumber(uid)
    if not uid or uid <= 0 then img.Image = X.AV_PH return end
    img:SetAttribute("avUid", uid)
    local c = X.avCache[uid]
    if c and c.img then img.Image = c.img return end
    img.Image = (c and c.fail) and X.AV_PH or X.avImage(uid)
    if c and c.fail and os.clock() - c.fail < 20 then return end -- baru gagal: jangan spam request
    c = c or {}
    X.avCache[uid] = c
    c.waiters = c.waiters or {}
    c.waiters[#c.waiters + 1] = img
    if c.busy then return end
    c.busy = true
    task.spawn(function()
        local done, ok, content, ready = false, false, nil, false
        task.spawn(function()
            ok, content, ready = pcall(function() return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
            if ok then content, ready = content, ready end
            done = true
        end)
        local t0 = os.clock()
        while not done and os.clock() - t0 < 8 do task.wait(0.1) end -- timeout 8 dtk
        c.busy = nil
        local waiters = c.waiters
        c.waiters = nil
        local okc = done and ok and type(content) == "string" and content ~= ""
        if okc then
            if ready ~= false then c.img = content else c.tmp = content end
        else
            c.fail = os.clock()
        end
        for _, im in ipairs(waiters or {}) do
            if im and im.Parent and im:GetAttribute("avUid") == uid then
                im.Image = okc and content or X.AV_PH
            end
        end
    end)
end
function X.vehPreviews()
    local vs = game:GetService("ReplicatedStorage"):FindFirstChild("VehicleSpawner")
    return vs and vs:FindFirstChild("Previews")
end
function X.vehList()
    local out, pv = {}, X.vehPreviews()
    if not pv then return out end
    for _, m in ipairs(pv:GetChildren()) do
        if m:IsA("Model") then
            out[#out + 1] = {key = m.Name, name = tostring(m:GetAttribute("DisplayName") or m.Name), seats = m:GetAttribute("Seats"), order = m:GetAttribute("Order") or 99, model = m}
        end
    end
    table.sort(out, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.name < b.name end)
    return out
end
function X.vehTeamByName(v)
    local n = (v.key .. " " .. v.name):lower()
    if n:find("swat") or n:find("esu") or n:find("bear") or n:find("bomb") then return "SWAT" end
    if n:find("fhp") then return "FHP" end
    if n:find("harley") or n:find("bike") or n:find("quad") or n:find("motorcycle") then return "MOTOR" end
    return "PATROLI"
end
function X.vehMatch(name, model)
    local cands = {}
    if type(name) == "string" and name ~= "" then cands[#cands + 1] = name:lower() end
    if model then
        for _, a in ipairs({"VehicleKey", "VehicleModel", "Model", "CivModel", "DisplayName", "VC_Key"}) do
            local v = model:GetAttribute(a)
            if type(v) == "string" and v ~= "" then cands[#cands + 1] = v:lower() end
        end
    end
    if #cands == 0 then return nil end
    for _, v in ipairs(X.vehList()) do
        local k, n = v.key:lower(), v.name:lower()
        for _, c in ipairs(cands) do if c == k or c == n then return v end end -- identitas persis, tidak pakai nama mirip
    end
    return nil
end
function X.playerVehModel(p)
    local m
    pcall(function()
        local hum = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        m = seat and seat:FindFirstAncestorOfClass("Model")
    end)
    return m
end
--// baca Motor Pool yang sedang terbuka: kartu di tab team yang aktif = kendaraan team itu (hanya dicatat kalau nama kartu cocok dengan model Previews)
function X.captureMotorPool()
    local pg = LP:FindFirstChild("PlayerGui")
    local mp = pg and pg:FindFirstChild("MotorPool")
    if not (mp and mp.Enabled) then return end
    local panel = mp:FindFirstChild("Panel")
    local right = panel and panel:FindFirstChild("Header") and panel.Header:FindFirstChild("Right")
    local grid = panel and panel:FindFirstChild("Grid")
    if not (right and grid) then return end
    local tab
    for _, b in ipairs(right:GetChildren()) do
        if b:IsA("TextButton") and b:GetAttribute("Picked") == true then tab = b.Name end
    end
    local pv = X.vehPreviews()
    if not (tab and pv) then return end
    local known = {}
    for _, m in ipairs(pv:GetChildren()) do known[m.Name:lower()] = m.Name end
    local set = X.teamVeh[tab] or {}
    local cards, matched = 0, 0
    for _, ch in ipairs(grid:GetChildren()) do
        if ch:IsA("GuiObject") then
            cards = cards + 1
            for _, cnd in ipairs({ch.Name, ch:GetAttribute("Model"), ch:GetAttribute("Key"), ch:GetAttribute("Vehicle"), ch:GetAttribute("Id"), ch:GetAttribute("Car")}) do
                local k = type(cnd) == "string" and known[cnd:lower()]
                if k then
                    matched = matched + 1
                    if not set[k] then set[k] = true X.teamVehDirty = true end
                    break
                end
            end
        end
    end
    if matched > 0 then X.teamVeh[tab] = set end
    X.mpStatus = string.format("Motor Pool terbaca: tab %s | kartu %d | cocok dengan model %d%s", tab, cards, matched, matched == 0 and " (nama kartu tidak cocok: DATA NOT AVAILABLE)" or "")
end
--// gambar kendaraan (ViewportFrame dari model Previews asli) ke host; placeholder bila model tidak ada
function X.vehViewport(parent, v, size, pos)
    local vf = make("ViewportFrame", {Size = size, Position = pos, BackgroundColor3 = C.BG, BorderSizePixel = 0, Ambient = Color3.fromRGB(200, 200, 210),
        LightColor = Color3.fromRGB(255, 255, 255), LightDirection = Vector3.new(-1, -1, -0.6), ZIndex = (parent.ZIndex or 1) + 1}, parent)
    local ok = v and v.model and pcall(function()
        local mc = v.model:Clone()
        mc.Parent = vf
        local cf, sz = mc:GetBoundingBox()
        local cam = Instance.new("Camera")
        cam.FieldOfView = 38
        cam.Parent = vf
        vf.CurrentCamera = cam
        local dist = math.max(sz.X, sz.Y, sz.Z) * 1.7
        cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.9, 0.45, 1.1).Unit * dist, cf.Position)
    end)
    if not ok then
        make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "GAMBAR BELUM TERSEDIA", Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Dim,
            TextWrapped = true, ZIndex = (parent.ZIndex or 1) + 2}, vf)
    end
    return vf
end
function X.vehBuildGrid(host, list, note)
    for _, c in ipairs(host:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    if #list == 0 then
        local f = make("Frame", {BackgroundTransparency = 1, BorderSizePixel = 0}, host)
        make("TextLabel", {Size = UDim2.fromOffset(300, 40), BackgroundTransparency = 1, Text = note or "DATA NOT AVAILABLE", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim,
            TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left}, f)
        return
    end
    for i, v in ipairs(list) do
        local f = make("Frame", {BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, host)
        corner(f, 5)
        X.vehViewport(f, v, UDim2.new(1, -8, 1, -40), UDim2.fromOffset(4, 4))
        make("TextLabel", {Size = UDim2.new(1, -8, 0, 14), Position = UDim2.new(0, 4, 1, -34), BackgroundTransparency = 1, Text = v.name, Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5}, f)
        local tag = v.src and (" | " .. v.src) or ""
        make("TextLabel", {Size = UDim2.new(1, -8, 0, 12), Position = UDim2.new(0, 4, 1, -18), BackgroundTransparency = 1,
            Text = string.format("%s | kursi %s%s", v.key, tostring(v.seats or "?"), tag), Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Dim,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5}, f)
    end
end
--// thumbnail kendaraan di kartu Map (cache per kendaraan)
function X.vehThumb(host, name, model)
    local v = (name or model) and X.vehMatch(name, model) or nil
    local key = v and v.key or (name and ("?" .. tostring(name)) or false)
    if host._vk == key and (host._vf or key == false) then return end
    if host._vf then host._vf:Destroy() host._vf = nil end
    host._vk = key
    if v then
        host._vf = X.vehViewport(host, v, UDim2.fromOffset(54, 34), UDim2.new(1, -60, 1, -38))
        host._vf.ZIndex = 30
    elseif name then -- ada kendaraan tapi tidak ada model persis di database: placeholder (tidak menebak gambar)
        host._vf = make("TextLabel", {Size = UDim2.fromOffset(54, 34), Position = UDim2.new(1, -60, 1, -38), BackgroundColor3 = C.BG, Text = "TANPA\nGAMBAR",
            Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Dim, BorderSizePixel = 0, ZIndex = 30}, host)
    end
end

--// ================= BUILD TAB: MAP INTELLIGENCE =================
function X.buildMapTab()
    local MP = X.MAP
    X.mapCleanup()
    local T = Win.AddTab("TACTICAL MAP", "map", 3)

    ---------------------------------------------------------------- CATEGORY 1: HD MAP
    ---------------------------------------------------------------- COMMAND MAP: pane peta memenuhi halaman tab (tanpa scroll), semua kontrol mengambang di atas peta
    T:Cat("HD Map")
    local tabT = Win.tabs["TACTICAL MAP"]
    local PAGE = T.page
    MP.layers = MP.layers or {POLISI = true, WARGA = true, CALL = true, SELESAI = true, ACTOR = true, KENDARAAN = true}
    if MP.layers.NPC == nil then MP.layers.NPC = true end
    MP.npcFilter = MP.npcFilter or "ALL"
    local DOCK = 52
    local U = {full = false, pops = {}}

    local root = make("Frame", {Name = "MapPane", Position = UDim2.fromOffset(-4, -4), Size = UDim2.new(1, 10, 1, 18), BackgroundColor3 = C.BG,
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2}, PAGE)
    local mapFrame = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BorderSizePixel = 0, ClipsDescendants = true, Active = true, ZIndex = 2}, root)
    local mapStroke = make("UIStroke", {Color = C.Border, Thickness = 1}, mapFrame)
    reg(function(c) mapStroke.Color = C.Border:Lerp(c, 0.3) end)

    -- Map Layers
    local geoLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2}, mapFrame)
    local tileLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2}, geoLayer)
    local nativeImg = make("ImageLabel", {Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1, Image = "",
        ResampleMode = Enum.ResamplerMode.Default, ScaleType = Enum.ScaleType.Stretch, Visible = false, ZIndex = 3}, geoLayer)
    local waterLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3}, geoLayer)
    local roadLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4}, geoLayer)
    local bldgLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5}, geoLayer)
    local lmLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 6}, geoLayer)
    local lineLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 7}, mapFrame)
    local markerLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 8}, mapFrame)

    -- Direction Line (Player -> Selected Call / Waypoint)
    local dirLine = make("Frame", {Size = UDim2.fromOffset(0, 2), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.Accent,
        BorderSizePixel = 0, Visible = false, ZIndex = 7}, lineLayer)
    reg(function(c) dirLine.BackgroundColor3 = c end)
    local wpLine = make("Frame", {Size = UDim2.fromOffset(0, 2), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 220, 60),
        BorderSizePixel = 0, Visible = false, ZIndex = 7}, lineLayer)

    -- Waypoint Pin
    local wpPin = make("Frame", {Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 215, 50),
        BorderSizePixel = 0, Visible = false, ZIndex = 9}, markerLayer)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, wpPin)
    make("UIStroke", {Color = Color3.new(0, 0, 0), Thickness = 1.5}, wpPin)
    local wpLbl = make("TextLabel", {Size = UDim2.fromOffset(110, 14), Position = UDim2.fromOffset(-46, -16), BackgroundColor3 = C.BG,
        BackgroundTransparency = 0.2, Text = "WP", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = Color3.fromRGB(255, 225, 80),
        BorderSizePixel = 0, ZIndex = 9}, wpPin)
    corner(wpLbl, 3)

    -- Player Real-Time Marker + Heading Arrow
    local meDot = make("Frame", {Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.Accent,
        BorderSizePixel = 0, ZIndex = 12}, markerLayer)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, meDot)
    make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 2}, meDot)
    reg(function(c) meDot.BackgroundColor3 = c end)
    local meArrow = make("Frame", {Size = UDim2.fromOffset(4, 14), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 13}, meDot)
    corner(meArrow, 2)

    ---------------------------------------------------------------- OVERLAY: top bar, filter, layer, menu, rail, dock, inspect
    local function ovBtn(parent, txt, size, pos, anchor, z, primary)
        local b = make("TextButton", {Size = size, Position = pos, AnchorPoint = anchor or Vector2.new(0, 0), BackgroundColor3 = primary and C.Accent or C.Item2,
            Text = txt, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = primary and C.BG or C.Text, AutoButtonColor = false, BorderSizePixel = 0,
            TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z or 16}, parent)
        corner(b, 4)
        if primary then reg(function(c) b.BackgroundColor3 = c end) end
        return b
    end
    local function rootH() local h = root.AbsoluteSize.Y return h > 60 and h or 304 end
    local function closePops(except) for _, p in ipairs(U.pops) do if p ~= except then p.Visible = false end end end
    local function newPop(w, contentH, anchorRight, yOff)
        local p = make("ScrollingFrame", {Size = UDim2.fromOffset(w, contentH), Position = anchorRight and UDim2.new(1, -6, 0, yOff) or UDim2.fromOffset(6, yOff),
            AnchorPoint = anchorRight and Vector2.new(1, 0) or Vector2.new(0, 0), BackgroundColor3 = C.Panel, BackgroundTransparency = 0.04, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.fromOffset(0, contentH), Visible = false, Active = true, ZIndex = 30}, mapFrame)
        corner(p, 5)
        make("UIStroke", {Color = C.Accent, Thickness = 1}, p)
        p:SetAttribute("ch", contentH)
        table.insert(U.pops, p)
        return p
    end
    local function togglePop(p)
        local on = not p.Visible
        closePops()
        if on then
            local avail = p.AnchorPoint.Y == 0 and math.max(80, rootH() - (p.Position.Y.Offset) - DOCK - 14) or 10000
            p.Size = UDim2.fromOffset(p.Size.X.Offset, math.min(p:GetAttribute("ch"), avail))
        end
        p.Visible = on
    end
    local function popRow(p, i, txt, cb)
        local b = make("TextButton", {Size = UDim2.new(1, -8, 0, 28), Position = UDim2.fromOffset(4, 4 + (i - 1) * 30), BackgroundColor3 = C.Item2, Text = "  " .. txt,
            Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 31}, p)
        corner(b, 4)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    -- TOP BAR
    local topBar0 = make("Frame", {Size = UDim2.new(1, -12, 0, 30), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Panel, BackgroundTransparency = 0.1,
        BorderSizePixel = 0, Active = true, ZIndex = 15}, mapFrame)
    corner(topBar0, 5)
    make("UIStroke", {Color = C.Border, Thickness = 1}, topBar0)
    local topLine = make("Frame", {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 16}, topBar0)
    reg(function(c) topLine.BackgroundColor3 = c end)
    local bMenu = ovBtn(topBar0, "MENU", UDim2.fromOffset(48, 22), UDim2.fromOffset(4, 3), nil, 16, true)
    local bFull = ovBtn(topBar0, "FULL", UDim2.fromOffset(46, 22), UDim2.new(1, -4, 0, 3), Vector2.new(1, 0), 16, false)
    local bFilter = ovBtn(topBar0, "FILTER", UDim2.fromOffset(52, 22), UDim2.new(1, -54, 0, 3), Vector2.new(1, 0), 16, false)
    local bLayer = ovBtn(topBar0, "LAYER", UDim2.fromOffset(50, 22), UDim2.new(1, -110, 0, 3), Vector2.new(1, 0), 16, false)
    bFilter.Visible = false bLayer.Visible = false -- fungsi dipindah ke MENU (satu pintu)
    local searchBox = make("TextBox", {Size = UDim2.new(1, -(56 + 58), 0, 22), Position = UDim2.fromOffset(56, 3), BackgroundColor3 = C.Item2,
        PlaceholderText = "cari player / call / NPC / status", Text = "", ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text,
        PlaceholderColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, ZIndex = 16}, topBar0)
    corner(searchBox, 4)
    make("UIPadding", {PaddingLeft = UDim.new(0, 6)}, searchBox)
    MP.query = ""
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        MP.query = string.lower(searchBox.Text or "")
        if MP.ui and MP.ui.refreshMarkers then MP.ui.refreshMarkers() end
    end)

    -- HUD ringkas
    do
        local shade = make("Frame", {Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 8, Active = false}, mapFrame)
        make("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1)}), Rotation = 90}, shade)
    end
    local mapHud = make("TextLabel", {Size = UDim2.new(1, -74, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(6, 104), Visible = false, BackgroundColor3 = C.Panel,
        BackgroundTransparency = 0.25, Text = "Memuat peta...", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, ZIndex = 15}, mapFrame)
    corner(mapHud, 3)
    make("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, mapHud)

    -- FILTER (baris chip, geser kiri/kanan) - tampil hanya saat tombol FILTER ditekan
    local topBar = make("ScrollingFrame", {Size = UDim2.new(1, -62, 0, 26), Position = UDim2.fromOffset(6, 72), BackgroundColor3 = C.Panel, BackgroundTransparency = 0.08,
        BorderSizePixel = 0, ZIndex = 20, ScrollBarThickness = 0, CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.X,
        ClipsDescendants = true, Visible = false, Active = true}, mapFrame)
    corner(topBar, 5)
    make("UIStroke", {Color = C.Border, Thickness = 1}, topBar)
    local filterCats = {"ALL", "PLAYERS", "POLICE", "CIVIL", "NPC", "ACTIVE", "RESOLVED", "ME", "BACKUP", "PURS", "EVENT", "LANDMARK"}
    local filterBtns = {}
    local function paintFilters()
        for cat, info in pairs(filterBtns) do
            local on = MP.filter == cat
            info.b.BackgroundColor3 = on and C.Accent or C.Item2
            info.b.TextColor3 = on and C.BG or C.Dim
        end
        bFilter.TextColor3 = (MP.filter ~= "ALL") and C.Accent or C.Text
    end
    do
        local fx = 4
        for _, cat in ipairs(filterCats) do
            local bw = math.max(40, #cat * 7 + 14)
            local b = make("TextButton", {Size = UDim2.fromOffset(bw, 20), Position = UDim2.fromOffset(fx, 3), BackgroundColor3 = C.Item2,
                Text = cat, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Dim, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 21}, topBar)
            corner(b, 4)
            filterBtns[cat] = {b = b}
            b.MouseButton1Click:Connect(function()
                MP.filter = cat
                paintFilters()
                if MP.ui and MP.ui.refreshMarkers then MP.ui.refreshMarkers() end
            end)
            fx = fx + bw + 3
        end
        topBar.CanvasSize = UDim2.fromOffset(fx + 4, 0)
    end
    paintFilters()
    U.toggleFilter = function() closePops() topBar.Visible = not topBar.Visible end
    bFilter.MouseButton1Click:Connect(U.toggleFilter)

    -- DASHBOARD NPC (6 kartu kecil = juga filter real-time; tekan lagi = kembali ALL)
    local statBar = make("Frame", {Size = UDim2.new(1, -62, 0, 28), Position = UDim2.fromOffset(6, 40), BackgroundTransparency = 1, ZIndex = 17}, mapFrame)
    local statKeys = {"ALL", "ACTIVE", "CUFFED", "PENDING", "TRANSPORTING", "TRANSPORTED"}
    local statLbl = {ALL = "TOTAL", ACTIVE = "ACTIVE", CUFFED = "CUFFED", PENDING = "PENDING", TRANSPORTING = "TRANSPORTING", TRANSPORTED = "TRANSPORTED"}
    local statBtns = {}
    for i, k in ipairs(statKeys) do
        local b = make("TextButton", {Size = UDim2.new(1 / 6, -3, 1, 0), Position = UDim2.new((i - 1) / 6, 0, 0, 0), BackgroundColor3 = C.Panel, BackgroundTransparency = 0.1,
            Text = statLbl[k] .. "\n0", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 18, TextScaled = true}, statBar)
        corner(b, 4)
        make("UITextSizeConstraint", {MaxTextSize = 10, MinTextSize = 5}, b)
        statBtns[k] = b
        b.MouseButton1Click:Connect(function()
            MP.npcFilter = (MP.npcFilter == k) and "ALL" or k
            if MP.ui and MP.ui.paintStats then MP.ui.paintStats() end
            if MP.ui and MP.ui.refreshMarkers then MP.ui.refreshMarkers() end
        end)
    end
    MP.ui = MP.ui or {}
    MP.ui.paintStats = function()
        local cn = (X.NPCS and X.NPCS.counts) or {}
        for _, k in ipairs(statKeys) do
            local b = statBtns[k]
            local n = (k == "ALL") and (cn.TOTAL or 0) or (cn[k] or 0)
            b.Text = statLbl[k] .. "\n" .. n
            local on = (MP.npcFilter or "ALL") == k and k ~= "ALL"
            local col = X.NPC_COL[k] or C.Accent
            b.BackgroundColor3 = on and col or C.Panel
            b.TextColor3 = on and C.BG or (k == "ALL" and C.Text or col)
        end
    end

    -- LAYER (toggle player / call / NPC pelaku / kendaraan / landmark)
    local layerPop = newPop(190, 8 * 30 + 40, true, 40)
    do
        local defs = {
            {"POLISI", "Player polisi", Color3.fromRGB(70, 140, 255)}, {"WARGA", "Player warga", Color3.fromRGB(215, 220, 230)},
            {"CALL", "Call / incident aktif", Color3.fromRGB(255, 70, 70)}, {"SELESAI", "Riwayat selesai", Color3.fromRGB(90, 95, 105)},
            {"NPC", "NPC tracker (status)", Color3.fromRGB(255, 140, 40)}, {"ACTOR", "NPC pelaku (incident dipilih)", Color3.fromRGB(255, 120, 40)}, {"KENDARAAN", "Nama kendaraan player", Color3.fromRGB(240, 170, 50)},
            {"LANDMARK", "Label landmark / jalan", Color3.fromRGB(150, 160, 180)},
        }
        local rows = {}
        local function isOn(k) if k == "LANDMARK" then return MP.showLandmarks end return MP.layers[k] end
        local function paintL()
            for k, r in pairs(rows) do
                local on = isOn(k) and true or false
                r.b.BackgroundColor3 = on and C.Item or C.Item2
                r.sw.BackgroundTransparency = on and 0 or 0.7
                r.st.Text = on and "ON" or "OFF"
                r.st.TextColor3 = on and C.Accent or C.Dim
            end
        end
        for i, d in ipairs(defs) do
            local b = popRow(layerPop, i, d[2], function()
                if d[1] == "LANDMARK" then MP.showLandmarks = not MP.showLandmarks else MP.layers[d[1]] = not MP.layers[d[1]] end
                paintL()
                if MP.ui and MP.ui.redrawAll then MP.ui.redrawAll() end
            end)
            b.TextSize = 9
            local sw = make("Frame", {Size = UDim2.fromOffset(6, 18), Position = UDim2.fromOffset(0, 5), BackgroundColor3 = d[3], BorderSizePixel = 0, ZIndex = 32}, b)
            local st = make("TextLabel", {Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -34, 0, 0), BackgroundTransparency = 1, Text = "ON", Font = Enum.Font.GothamBold,
                TextSize = 9, TextColor3 = C.Accent, ZIndex = 32}, b)
            rows[d[1]] = {b = b, sw = sw, st = st}
        end
        make("TextLabel", {Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 4 + #defs * 30), BackgroundTransparency = 1, TextWrapped = true,
            Text = "NPC & mobil umum non-player: DATA NOT AVAILABLE (tidak dipetakan game)", Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Dim,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 31}, layerPop)
        U.openLayer = function() paintL() togglePop(layerPop) end
        bLayer.MouseButton1Click:Connect(U.openLayer)
    end

    -- LEGENDA
    local legend = make("Frame", {Size = UDim2.fromOffset(190, 12 + 14 * 11), Position = UDim2.fromOffset(6, 62),
        BackgroundColor3 = C.Panel, BackgroundTransparency = 0.06, BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 22}, mapFrame)
    corner(legend, 6)
    make("UIStroke", {Color = C.Border, Thickness = 1}, legend)
    do
        local rows = {
            {"INC ACTIVE (belum ada unit)", X.mapIncColor("ACTIVE")}, {"INC UNIT EN ROUTE", X.mapIncColor("UNIT EN ROUTE")},
            {"INC UNITS ON SCENE", X.mapIncColor("UNITS ON SCENE")}, {"INC SUSPECT APPREHENDED", X.mapIncColor("SUSPECT APPREHENDED")},
            {"INC AWAITING TRANSPORT", X.mapIncColor("AWAITING TRANSPORT")}, {"INC RESOLVED / CANCELLED", X.mapIncColor("RESOLVED")},
            {"PLAYER POLISI (cincin biru)", Color3.fromRGB(70, 140, 255)}, {"PLAYER CIVILIAN (cincin putih)", Color3.fromRGB(215, 220, 230)},
            {"LAST KNOWN POSITION (LK)", Color3.fromRGB(240, 170, 50)}, {"DISCONNECTED (DC)", Color3.fromRGB(90, 95, 105)},
            {"BACKUP / lainnya (tidak tergabung)", Color3.fromRGB(255, 65, 65)},
        }
        for i, r in ipairs(rows) do
            local y = 6 + (i - 1) * 14
            local sw = make("Frame", {Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(8, y + 1), BackgroundColor3 = r[2], BorderSizePixel = 0, ZIndex = 23}, legend)
            make("UICorner", {CornerRadius = UDim.new(1, 0)}, sw)
            make("TextLabel", {Size = UDim2.new(1, -26, 0, 12), Position = UDim2.fromOffset(24, y), BackgroundTransparency = 1, Text = r[1],
                Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 23}, legend)
        end
    end

    -- RAIL kanan (jangkauan jempol): zoom, ME, scan, quick nav
    local btnMe
    local function updateMeBtn()
        if btnMe then
            btnMe.BackgroundColor3 = MP.followMe and C.Accent or C.Item2
            btnMe.TextColor3 = MP.followMe and C.BG or C.Text
        end
    end
    U.rail = {}
    local function railBtn(txt, idx, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(42, 34), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 62 + (idx - 1) * 37),
            BackgroundColor3 = C.Panel, BackgroundTransparency = 0.08, Text = txt, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Text,
            AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 17}, mapFrame)
        corner(b, 5)
        make("UIStroke", {Color = C.Border, Thickness = 1}, b)
        b.MouseButton1Click:Connect(cb)
        table.insert(U.rail, b)
        return b
    end
    local function zoomBy(f)
        MP.zoom = math.clamp(MP.zoom * f, MP.minZoom, MP.maxZoom)
        if MP.ui and MP.ui.redrawAll then MP.ui.redrawAll() end
    end
    railBtn("+", 1, function() zoomBy(1.32) end)
    railBtn("-", 2, function() zoomBy(1 / 1.32) end)
    btnMe = railBtn("ME", 3, function()
        MP.followMe = true
        local r = myRoot()
        if r then MP.camX, MP.camZ = r.Position.X, r.Position.Z end
        updateMeBtn()
        if MP.ui and MP.ui.redrawAll then MP.ui.redrawAll() end
    end)
    U.doScan = function()
        X.mapScanWorld(true)
        notify("Memindai ulang geometri peta...")
        task.spawn(X.scanIncidents)
    end
    updateMeBtn()

    -- QUICK NAV popover (TP terdekat / call saya / clear WP)
    U.quickPop = newPop(196, 3 * 30 + 8, true, 62 + 4 * 37)
    U.quickPop.Position = UDim2.new(1, -54, 0, 62 + 4 * 37)
    U.quickPop.AnchorPoint = Vector2.new(1, 1)
    U.quickPop.Position = UDim2.new(1, -54, 0, 62 + 5 * 37 - 2)
    local function qBtn(txt, colIdx, totalCols, primary, cb)
        local b = popRow(U.quickPop, colIdx, txt, function() closePops() cb() end)
        if primary then b.BackgroundColor3 = C.Accent b.TextColor3 = C.BG reg(function(c) b.BackgroundColor3 = c end) end
        return b
    end

    -- MENU popover (database, galeri, legenda, reset, label)
    local menuPop = newPop(214, 10 * 30 + 8, false, 40)
    popRow(menuPop, 1, "NAVIGASI CEPAT (TP / CALL SAYA)", function() togglePop(U.quickPop) end)
    popRow(menuPop, 2, "FILTER KATEGORI", function() U.toggleFilter() end)
    popRow(menuPop, 3, "LAYER MARKER (ON/OFF)", function() U.openLayer() end)
    popRow(menuPop, 4, "PINDAI ULANG PETA", function() closePops() U.doScan() end)
    popRow(menuPop, 5, "DATABASE & SCAN PETA", function() closePops() if U.setFull then U.setFull(false) end if not X.isOpen() then X.toggleMenu() end Win.Select("TACTICAL MAP") tabT.setCat("Database") end)
    popRow(menuPop, 6, "GALERI ASET HD", function() closePops() if U.setFull then U.setFull(false) end if not X.isOpen() then X.toggleMenu() end Win.Select("TACTICAL MAP") tabT.setCat("Asset Gallery") end)
    popRow(menuPop, 7, "LEGENDA MARKER", function() closePops() legend.Visible = not legend.Visible end)
    popRow(menuPop, 8, "RESET TAMPILAN (ikuti saya)", function()
        closePops()
        MP.zoom = 0.18 MP.followMe = true
        local r = myRoot()
        if r then MP.camX, MP.camZ = r.Position.X, r.Position.Z end
        updateMeBtn()
        if MP.ui and MP.ui.redrawAll then MP.ui.redrawAll() end
    end)
    popRow(menuPop, 10, "TAMPILKAN SEMUA MARKER", function() closePops() MP.hidden = {} if MP.ui and MP.ui.refreshMarkers then MP.ui.refreshMarkers() end notify("Semua marker ditampilkan") end)
    popRow(menuPop, 9, "SEMBUNYIKAN SEMUA PANEL", function() closePops() legend.Visible = false topBar.Visible = false U.setDetailOpen(false) end)
    bMenu.MouseButton1Click:Connect(function() togglePop(menuPop) end)

    -- FULL SCREEN: pane dipindah ke frame penuh layar (tidak terjepit jendela menu)
    function U.setFull(on)
        on = on and true or false
        if U.full == on then return end
        U.full = on
        closePops()
        if on then
            if not U.fullFrame then
                U.fullFrame = make("Frame", {Name = "DRAXXMapFull", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BorderSizePixel = 0, ZIndex = 200, Active = true}, gui)
            end
            local inset = 0
            pcall(function() inset = X.GuiService:GetGuiInset().Y end)
            U.fullFrame.Position = UDim2.fromOffset(0, inset)
            U.fullFrame.Size = UDim2.new(1, 0, 1, -inset)
            U.fullFrame.Visible = true
            root.Parent = U.fullFrame
            root.Position = UDim2.fromOffset(0, 0)
            root.Size = UDim2.fromScale(1, 1)
            root.Visible = true
            bFull.Text = "EXIT"
        else
            root.Parent = PAGE
            root.Position = UDim2.fromOffset(-4, -4)
            root.Size = UDim2.new(1, 10, 1, 18)
            if U.fullFrame then U.fullFrame.Visible = false end
            root.Visible = (tabT.activeCat == "HD Map")
            bFull.Text = "FULL"
        end
        if MP.ui and MP.ui.redrawAll then task.defer(MP.ui.redrawAll) end
    end
    bFull.MouseButton1Click:Connect(function() U.setFull(not U.full) end)

    -- INSPECT pill (ketuk area kosong peta)
    local inspBar = make("Frame", {Size = UDim2.new(1, -12, 0, 28), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -(DOCK + 12)), BackgroundColor3 = C.Panel,
        BackgroundTransparency = 0.06, BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 18}, mapFrame)
    corner(inspBar, 5)
    make("UIStroke", {Color = C.Accent, Thickness = 1}, inspBar)
    local inspTxt = make("TextLabel", {Size = UDim2.new(1, -150, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
        Text = "", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 19}, inspBar)
    local inspWpBtn = ovBtn(inspBar, "WAYPOINT", UDim2.fromOffset(66, 22), UDim2.new(1, -138, 0, 3), nil, 19, false)
    local inspTpBtn = ovBtn(inspBar, "TP", UDim2.fromOffset(44, 22), UDim2.new(1, -68, 0, 3), nil, 19, true)
    local inspClose = make("TextButton", {Size = UDim2.fromOffset(20, 22), Position = UDim2.new(1, -22, 0, 3), BackgroundTransparency = 1,
        Text = "x", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Dim, AutoButtonColor = false, ZIndex = 19}, inspBar)

    -- DOCK bawah: kartu info pintar (collapsed 1 baris, expand untuk detail lengkap)
    local detail = make("Frame", {Size = UDim2.new(1, -12, 0, DOCK), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6), BackgroundColor3 = C.Panel,
        BackgroundTransparency = 0.04, BorderSizePixel = 0, Active = true, ClipsDescendants = true, ZIndex = 25}, mapFrame)
    corner(detail, 6)
    local dStroke = make("UIStroke", {Color = C.Border, Thickness = 1}, detail)
    reg(function(c) if MP.selectedCall then dStroke.Color = c end end)
    local dAccent = make("Frame", {Size = UDim2.new(0, 3, 0, DOCK - 14), Position = UDim2.fromOffset(5, 7), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 26}, detail)
    corner(dAccent, 2)
    reg(function(c) dAccent.BackgroundColor3 = c end)
    local dTitle = make("TextLabel", {Size = UDim2.new(1, -204, 0, 20), Position = UDim2.fromOffset(14, 5), BackgroundTransparency = 1,
        Text = "Pilih incident / player di peta", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 26}, detail)
    local dStatus = make("TextLabel", {Size = UDim2.new(1, -204, 0, 16), Position = UDim2.fromOffset(14, 28), BackgroundTransparency = 1,
        Text = "Siap", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Accent,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 26}, detail)
    local dMeta = make("TextLabel", {Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, Visible = false, Text = "", ZIndex = 26}, detail) -- dipertahankan (kompatibilitas)

    local EXTRA = 134
    local detailOpen = false
    local detailsMode = false
    -- KARTU DASHBOARD (geser kiri/kanan): PLAYER (biru) / INCIDENT (merah) / UNIT (hijau)
    local cardRow = make("ScrollingFrame", {Size = UDim2.new(1, -16, 0, 92), Position = UDim2.fromOffset(8, 54), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, CanvasSize = UDim2.fromOffset(3 * 214 + 4, 0), ScrollingDirection = Enum.ScrollingDirection.X, Visible = false, ZIndex = 26}, detail)
    local CARD = {}
    local function mkCard(i, ic, title, col)
        local f = make("Frame", {Size = UDim2.fromOffset(208, 90), Position = UDim2.fromOffset((i - 1) * 214, 0), BackgroundColor3 = C.Item2, BorderSizePixel = 0, ZIndex = 27}, cardRow)
        corner(f, 5)
        make("Frame", {Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 28}, f)
        local badge = make("TextLabel", {Size = UDim2.fromOffset(16, 14), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = col, Text = ic, Font = Enum.Font.GothamBold,
            TextSize = 9, TextColor3 = C.BG, BorderSizePixel = 0, ZIndex = 29}, f)
        corner(badge, 3)
        make("TextLabel", {Size = UDim2.new(1, -30, 0, 14), Position = UDim2.fromOffset(25, 5), BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold,
            TextSize = 9, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 29}, f)
        local body = make("TextLabel", {Size = UDim2.new(1, -12, 1, -24), Position = UDim2.fromOffset(6, 22), BackgroundTransparency = 1, RichText = true, TextWrapped = true,
            Text = "", Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 29}, f)
        CARD[i] = {f = f, body = body}
        return f
    end
    mkCard(1, "P", "PLAYER / LOKASI", Color3.fromRGB(70, 140, 255))
    mkCard(2, "C", "CALL / INCIDENT", Color3.fromRGB(255, 70, 70))
    mkCard(3, "U", "UNIT DI LOKASI", Color3.fromRGB(60, 230, 150))
    local plAv = make("ImageLabel", {Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -36, 0, 22), BackgroundColor3 = C.Item, Image = "", BorderSizePixel = 0,
        Visible = false, ZIndex = 29}, CARD[1].f)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, plAv)
    CARD[1].body.Size = UDim2.new(1, -46, 1, -24)
    local dAv = {}
    for i = 1, 8 do
        local a = make("ImageLabel", {Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(6 + (i - 1) * 24, 66), BackgroundColor3 = C.Item, Image = "", BorderSizePixel = 0,
            Visible = false, ZIndex = 29}, CARD[3].f)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, a)
        dAv[i] = a
    end
    CARD[3].body.Size = UDim2.new(1, -12, 1, -48)
    -- baris aksi cepat per incident/player terpilih
    local actRow = make("Frame", {Size = UDim2.new(1, -16, 0, 28), Position = UDim2.fromOffset(8, 150), BackgroundTransparency = 1, Visible = false, ZIndex = 26}, detail)
    local function actBtn(i, txt, primary)
        local b = ovBtn(actRow, txt, UDim2.new(0.25, -4, 1, 0), UDim2.new((i - 1) * 0.25, (i - 1) * 1, 0, 0), nil, 27, primary)
        b.TextSize = 9
        return b
    end
    local bTP2 = actBtn(1, "TP TO CALL", true)
    local bFocus = actBtn(2, "FOCUS MAP", false)
    local bDet = actBtn(3, "DETAIL", false)
    local bHide = actBtn(4, "HIDE MARKER", false)
    local dScroll = make("ScrollingFrame", {Size = UDim2.new(1, -20, 1, -(186 + 6)), Position = UDim2.fromOffset(10, 184), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 27}, detail)
    local dBody = make("TextLabel", {Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true,
        TextWrapped = true, Text = "", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 28}, dScroll)

    local dToggle = ovBtn(detail, "UP", UDim2.fromOffset(32, 38), UDim2.new(1, -6, 0, 7), Vector2.new(1, 0), 27, false)
    local setWpBtn = ovBtn(detail, "WP", UDim2.fromOffset(40, 38), UDim2.new(1, -42, 0, 7), Vector2.new(1, 0), 27, false)
    local tpCallBtn = ovBtn(detail, "TP TO THIS CALL", UDim2.fromOffset(104, 38), UDim2.new(1, -86, 0, 7), Vector2.new(1, 0), 27, true)
    tpCallBtn.TextSize = 10
    tpCallBtn.TextWrapped = true
    local clrWpBtn = ovBtn(actRow, "CLEAR WP", UDim2.fromOffset(1, 1), UDim2.fromOffset(0, 0), nil, 27, false)
    do
        bTP2.Visible = false bFocus.Visible = false -- tombol ganda: TP sudah di header, fokus peta otomatis saat marker diketuk
        setWpBtn.Parent = actRow
        setWpBtn.Text = "WAYPOINT"
        setWpBtn.TextSize = 9
        for i, b in ipairs({setWpBtn, bDet, bHide}) do
            b.Size = UDim2.new(1 / 3, -4, 1, 0)
            b.Position = UDim2.new((i - 1) / 3, (i - 1) * 2, 0, 0)
            b.Visible = true
        end
        tpCallBtn.Size = UDim2.fromOffset(132, 38)
        tpCallBtn.Position = UDim2.new(1, -44, 0, 7)
    end
    clrWpBtn.Visible = false -- tombol lama dipertahankan (kompatibilitas); CLEAR WAYPOINT ada di GO

    local function layoutOverlays()
        local h = detailOpen and (DOCK + EXTRA + (detailsMode and math.floor(rootH() * 0.3) or 0)) or DOCK
        inspBar.Position = UDim2.new(0, 6, 1, -(h + 12))
        for _, b in ipairs(U.rail) do b.Visible = not detailOpen end
        if detailOpen then closePops() end
    end
    local function setDetailOpen(on)
        detailOpen = on and true or false
        if not detailOpen then detailsMode = false end
        local extraD = detailsMode and math.floor(rootH() * 0.3) or 0
        local h = detailOpen and (DOCK + EXTRA + extraD) or DOCK
        cardRow.Visible = detailOpen
        actRow.Visible = detailOpen
        dScroll.Visible = detailOpen and detailsMode
        dToggle.Text = detailOpen and "DN" or "UP"
        bDet.Text = detailsMode and "RINGKAS" or "DETAIL"
        tw(detail, {Size = UDim2.new(1, -12, 0, h)}, 0.16, Enum.EasingStyle.Quad)
        layoutOverlays()
        if MP.ui and MP.ui.updateDetail then MP.ui.updateDetail() end
    end
    U.setDetailOpen = setDetailOpen
    dToggle.MouseButton1Click:Connect(function() setDetailOpen(not detailOpen) end)
    bDet.MouseButton1Click:Connect(function() detailsMode = not detailsMode setDetailOpen(true) end)
    bTP2.MouseButton1Click:Connect(function() if MP.ui and MP.ui.doTP then MP.ui.doTP() end end)
    bFocus.MouseButton1Click:Connect(function()
        local c = MP.selectedCall
        if c and c.pos then
            MP.followMe = false
            MP.camX, MP.camZ = c.pos.X, c.pos.Z
            MP.zoom = math.clamp(math.max(MP.zoom, 0.4), MP.minZoom, MP.maxZoom)
            updateMeBtn()
            if MP.ui and MP.ui.redrawAll then MP.ui.redrawAll() end
        else
            dStatus.Text = "Pilih marker dengan posisi valid dulu"
        end
    end)
    MP.hidden = MP.hidden or {}
    bHide.MouseButton1Click:Connect(function()
        local c = MP.selectedCall
        if not c then dStatus.Text = "Pilih marker dulu" return end
        MP.hidden[c.uid] = not MP.hidden[c.uid] or nil
        bHide.Text = MP.hidden[c.uid] and "SHOW MARKER" or "HIDE MARKER"
        if MP.ui and MP.ui.refreshMarkers then MP.ui.refreshMarkers() end
    end)
    dTitle.Parent = detail
    tabT.holder.Visible = false

    -- kategori: HD Map = mode peta penuh (tanpa scroll); kategori lain = halaman kartu biasa
    tabT.onCat = function(nm)
        local isMap = (nm == "HD Map")
        if not U.full then root.Visible = isMap end
        if tabT.catBar then tabT.catBar.Visible = not isMap end
        tabT.holder.Visible = not isMap
        PAGE.ScrollingEnabled = not isMap
        PAGE.ScrollBarThickness = isMap and 0 or 3
        PAGE.AutomaticCanvasSize = isMap and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
        if isMap then PAGE.CanvasSize = UDim2.new() end
        PAGE.CanvasPosition = Vector2.zero
        closePops()
    end

    -- cubit 2 jari (HP): zoom peta
    do
        local base, lastT = nil, 0
        X.mapAddConn(UIS.TouchPinch, function(_, scale, _, state)
            if not X.isShown(mapFrame) then return end
            if state == Enum.UserInputState.Begin then
                base = MP.zoom
            elseif state == Enum.UserInputState.Change and base then
                if tick() - lastT < 0.04 then return end
                lastT = tick()
                MP.zoom = math.clamp(base * scale, MP.minZoom, MP.maxZoom)
                if MP.ui and MP.ui.redrawAll then MP.ui.redrawAll() end
            end
        end)
    end

    -- World <-> Screen Coordinate Projection
    local function w2s(wx, wz)
        local sz = mapFrame.AbsoluteSize
        local mw = sz.X > 10 and sz.X or 480
        local mh = sz.Y > 10 and sz.Y or 286
        return mw * 0.5 + (wx - MP.camX) * MP.zoom, mh * 0.5 + (wz - MP.camZ) * MP.zoom, mw, mh
    end
    local function s2w(sx, sy)
        local sz = mapFrame.AbsoluteSize
        local mw = sz.X > 10 and sz.X or 480
        local mh = sz.Y > 10 and sz.Y or 286
        return MP.camX + (sx - mw * 0.5) / MP.zoom, MP.camZ + (sy - mh * 0.5) / MP.zoom
    end

    local function esc(v) return (tostring(v == nil and "-" or v):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
    local function fmtAge(sec)
        sec = math.max(0, math.floor(sec or 0))
        if sec < 60 then return sec .. " dtk" end
        return math.floor(sec / 60) .. " mnt " .. (sec % 60) .. " dtk"
    end
    local function avHead(uid) return X.avImage(uid) end
    --// isi kartu dashboard dari data nyata (tanpa data dummy; yang tidak ada ditulis DATA NOT AVAILABLE)
    local function fillCards(c)
        local r = myRoot()
        local function nearestCall()
            local best, bd
            if r then
                for _, k in ipairs(X.mapCollectCalls() or {}) do
                    if k.pos then
                        local d = (k.pos - r.Position).Magnitude
                        if not bd or d < bd then best, bd = k, d end
                    end
                end
            end
            return best, bd
        end
        -- KARTU 1: PLAYER (yang dipilih, atau kamu sendiri)
        local pl, pPos, who, teamTxt, stTxt
        if c and c.isPlayer then
            pl, pPos = c.plr, c.pos
            who = tostring(c.display) .. " (@" .. tostring(c.name) .. ")"
            local it = c.intel
            teamTxt = it and (tostring(it.dept) .. " / " .. tostring(it.rankTitle or it.division)) or (c.isUnit and "POLICE" or "CIVILIAN")
            stTxt = tostring(c.act or c.status or "DATA NOT AVAILABLE")
        else
            pl, pPos = LP, r and r.Position or nil
            who = tostring(LP.DisplayName) .. " (kamu)"
            local okT, tm = pcall(X.teamOf, LP)
            teamTxt = okT and tm and tostring(tm.name or tm.key) or "DATA NOT AVAILABLE"
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            stTxt = (hum and hum.SeatPart) and "DI KENDARAAN" or (hum and "DI LUAR KENDARAAN" or "DATA NOT AVAILABLE")
        end
        local nc, nd = nil, nil
        if pPos then
            for _, k in ipairs(X.mapCollectCalls() or {}) do
                if k.pos then
                    local d = (k.pos - pPos).Magnitude
                    if not nd or d < nd then nc, nd = k, d end
                end
            end
        end
        local loc = pPos and (X.nearLandmark(pPos, 400) or "Area terbuka") or "DATA NOT AVAILABLE"
        local vehTxt = (c and c.isPlayer) and c.vehicle or X.mapPlayerVehicle(LP)
        local jarak = (c and c.isPlayer and pPos and r) and (math.floor((pPos - r.Position).Magnitude) .. " m") or "-"
        CARD[1].body.Text = string.format("<b>%s</b>\nTeam : %s | Jarak: %s\nXYZ  : %s\nArea : %s\nStatus: %s\nMobil: %s\nCall terdekat: %s",
            esc(who), esc(teamTxt), jarak, pPos and string.format("%.0f, %.0f, %.0f", pPos.X, pPos.Y, pPos.Z) or "DATA NOT AVAILABLE", esc(X.cut(loc, 26)), esc(stTxt),
            esc(vehTxt or "tidak di kendaraan"), nc and (esc(X.cut(tostring(nc.title), 14)) .. " " .. math.floor(nd) .. " m") or "tidak ada")
        local uidShow = (c and c.isPlayer and c.userId) or LP.UserId
        X.setAvatar(plAv, uidShow)
        plAv.Visible = true
        do
            local vp = (c and c.isPlayer) and c.plr or LP
            pcall(X.vehThumb, CARD[1].f, (c and c.isPlayer) and c.vehicle or X.mapPlayerVehicle(LP), X.playerVehModel(vp))
        end
        -- KARTU 2: CALL / INCIDENT
        local dist = (c and c.pos and r) and (math.floor((c.pos - r.Position).Magnitude) .. " m") or "DATA NOT AVAILABLE"
        if c and c.isIncident then
            local acts = {}
            for i, a in ipairs(c.actors or {}) do if i <= 2 then acts[#acts + 1] = tostring(a.name) .. " (" .. tostring(a.state) .. ")" end end
            local ringkas = string.format("%s di %s, status %s, %d unit terlihat", tostring(c.title or "-"), tostring(c.location or "lokasi tidak diketahui"), tostring(c.status), #(c.units or {}))
            CARD[2].body.Text = string.format("<b>#%s %s</b>\nLokasi: %s\nXYZ  : %s\nStatus: %s | Jarak %s\nAktor: %s\n%s",
                esc(c.callId), esc(X.cut(tostring(c.title), 22)), esc(X.cut(tostring(c.location), 24)),
                c.pos and string.format("%.0f, %.0f, %.0f", c.pos.X, c.pos.Y, c.pos.Z) or "DATA NOT AVAILABLE", esc(c.status), dist,
                #acts > 0 and esc(X.cut(table.concat(acts, "; "), 30)) or "tidak ada (DATA NOT AVAILABLE)", esc(X.cut(ringkas, 60)))
        elseif c and c.isPlayer then
            local cid = c.cid
            CARD[2].body.Text = (cid ~= nil and tostring(cid) ~= "" and tostring(cid) ~= "0") and ("Player ini terhubung ke call <b>#" .. esc(cid) .. "</b>") or "Player tidak sedang di call (DATA NOT AVAILABLE)"
        elseif c and c.isNpc then
            local rc, rd
            for _, k in ipairs(X.mapCollectCalls() or {}) do
                if k.pos and c.pos then
                    local d = (k.pos - c.pos).Magnitude
                    if d < 90 and (not rd or d < rd) then rc, rd = k, d end
                end
            end
            CARD[2].body.Text = string.format("<b>%s</b>\nStatus: <b>%s</b> | %s\nJarak: %s | sejak %s\nCall terkait: %s\nOleh: %s | %s",
                esc(X.cut(tostring(c.name), 24)), esc(c.status), esc(X.cut(tostring(c.location), 14)), dist, fmtAge(tick() - (c.since or tick())),
                rc and ("#" .. esc(rc.callId) .. " " .. math.floor(rd) .. "m") or "tidak ada dalam 90 m", esc(X.cut(tostring(c.byName or "-"), 12)), esc(X.cut(tostring(c.src), 26)))
        elseif c then
            CARD[2].body.Text = string.format("<b>%s</b>\nLokasi: %s\nJarak: %s\nStatus: %s", esc(X.cut(tostring(c.title or "-"), 26)), esc(X.cut(tostring(c.location or "-"), 26)), dist, esc(c.status or "Active"))
        else
            CARD[2].body.Text = "Ketuk marker incident di peta untuk melihat nama call, jenis, lokasi, koordinat, aktor, unit, status, dan jarak."
        end
        -- KARTU 3: UNIT
        for i = 1, #dAv do dAv[i].Visible = false end
        if c and c.isIncident then
            local lines = {string.format("<b>%d unit</b> (lokasi %d / menuju %d)", #(c.units or {}), c.nOnScene or 0, c.nEnRoute or 0)}
            for i, u in ipairs(c.units or {}) do
                if i <= 3 then
                    local tn = ""
                    pcall(function() local p = Players:GetPlayerByUserId(u.userId) if p then local t = X.teamOf(p) tn = tostring(t.name or t.key) end end)
                    lines[#lines + 1] = esc(X.cut(tostring(u.display), 10)) .. (tn ~= "" and (" [" .. esc(X.cut(tn, 8)) .. "]") or "") .. " " .. esc(u.state or "NEARBY") .. (u.dist and (" " .. math.floor(u.dist) .. "m") or "")
                end
                if i <= #dAv and u.userId then X.setAvatar(dAv[i], u.userId) dAv[i].Visible = true end
            end
            CARD[3].body.Text = table.concat(lines, "\n")
        elseif c and c.isNpc then
            local bd, bu
            if c.pos then bd, bu = X.transportNearest(c.pos) end
            CARD[3].body.Text = "<b>TRANSPORT</b>\n" .. (bd and (esc(bu) .. "\n" .. math.floor(bd) .. " m dari NPC") or "Tidak ada van transport terlihat (DATA NOT AVAILABLE)")
        else
            local n = 0
            for _, p in ipairs(X.mapCollectPlayers() or {}) do if p.isUnit and not p.dc then n = n + 1 end end
            CARD[3].body.Text = "Unit polisi online di peta: <b>" .. n .. "</b>\nPilih incident untuk melihat unit di lokasi, team, status, dan hubungannya dengan kejadian."
        end
        bHide.Text = (c and MP.hidden[c.uid]) and "SHOW MARKER" or "HIDE MARKER"
        bTP2.Text = (c and c.isPlayer) and "TP TO PLAYER" or ((c and c.isNpc) and "TP TO NPC" or "TP TO CALL")
    end
    local function updateDetailPanel()
        local c = MP.selectedCall
        for i = 1, #dAv do dAv[i].Visible = false end
        if not c then
            dStroke.Color = C.Border
            dTitle.Text = "Pilih incident / player di peta untuk detail & teleport"
            dMeta.Text = "Satu kejadian = satu marker. Ketuk marker untuk melihat actor, unit, status, dan tombol TP."
            dBody.Text = ""
            tpCallBtn.Text = "TP TO THIS CALL"
            fillCards(nil)
            return
        end
        dStroke.Color = C.Accent
        local r = myRoot()
        local distTxt = (r and c.pos) and (math.floor((c.pos - r.Position).Magnitude) .. " m") or "DATA NOT AVAILABLE"
        local coordTxt = c.pos and string.format("%.1f, %.1f, %.1f", c.pos.X, c.pos.Y, c.pos.Z) or "DATA NOT AVAILABLE"
        local now = tick()
        local L = {}
        if c.isPlayer then
            tpCallBtn.Text = "TP TO PLAYER"
            local it = c.intel
            dTitle.Text = tostring(c.title)
            local posSrc = c.dc and ("DISCONNECTED (" .. fmtAge(c.age) .. " lalu, posisi terakhir)")
                or (c.srcLive and "POSISI LIVE" or ("LAST KNOWN POSITION (" .. fmtAge(c.age) .. " lalu, bukan posisi sekarang)"))
            dMeta.Text = string.format("ID %s | %s | %s\nXYZ %s | Jarak %s\n%s\nLokasi %s | Kendaraan %s",
                tostring(c.userId), it and (it.dept or "-") or "DATA NOT AVAILABLE", it and tostring(it.duty or "-") or "-",
                coordTxt, distTxt, posSrc, tostring(c.location or "DATA NOT AVAILABLE"), tostring(c.vehicle or "-"))
            L[#L + 1] = "<b>PLAYER</b>"
            L[#L + 1] = "Display/User : " .. esc(c.display) .. " (@" .. esc(c.name) .. ")  ID " .. esc(c.userId)
            L[#L + 1] = "Tipe         : " .. (c.isUnit and "POLICE UNIT" or "CIVILIAN")
            if it then
                L[#L + 1] = "Dept/Divisi  : " .. esc(it.dept) .. " / " .. esc(it.division)
                L[#L + 1] = "Pangkat/Unit : " .. esc(it.rankTitle) .. " / " .. esc(it.unitId or "-")
                L[#L + 1] = "Duty status  : " .. esc(it.duty) .. (it.needHelp and "  <b>MINTA BANTUAN</b>" or "")
            else
                L[#L + 1] = "Dept/Pangkat : DATA NOT AVAILABLE"
            end
            L[#L + 1] = "Aktivitas    : " .. esc(c.act or "DATA NOT AVAILABLE") .. "  | HP " .. esc(c.hp or "-")
            L[#L + 1] = "Kendaraan    : " .. esc(c.vehicle or "tidak sedang di kendaraan / DATA NOT AVAILABLE")
            L[#L + 1] = "Lokasi       : " .. esc(c.location)
            L[#L + 1] = "Koordinat    : " .. coordTxt
            L[#L + 1] = "Jarak        : " .. distTxt
            L[#L + 1] = "Posisi       : " .. posSrc
            L[#L + 1] = "Call aktif   : " .. (c.cid ~= nil and tostring(c.cid) ~= "" and tostring(c.cid) ~= "0" and ("#" .. tostring(c.cid)) or "-")
            if c.userId then X.setAvatar(dAv[1], c.userId) dAv[1].Visible = detailOpen end
        elseif c.isNpc then
            tpCallBtn.Text = (c.npcStatus == "TRANSPORTED") and "TP KE POS TERAKHIR" or "TP TO NPC"
            local col = X.mapHex(X.NPC_COL[c.npcStatus] or X.NPC_COL.UNKNOWN)
            dTitle.Text = tostring(c.name) .. "  [" .. tostring(c.status) .. "]"
            dMeta.Text = string.format("Status: %s | Jarak %s\nXYZ %s\nSejak %s lalu | sumber: %s\nLokasi %s", tostring(c.status), distTxt, coordTxt, fmtAge(now - (c.since or now)), tostring(c.src), tostring(c.location))
            L[#L + 1] = "<b>NPC DETAIL</b>"
            L[#L + 1] = "Nama/ID      : " .. esc(c.name) .. (c.npcSeed and (" (seed " .. esc(c.npcSeed) .. ")") or "")
            L[#L + 1] = "Status       : <font color=\"" .. col .. "\"><b>" .. esc(c.status) .. "</b></font>"
            L[#L + 1] = "Sumber status: " .. esc(c.src)
            L[#L + 1] = "Berubah      : " .. fmtAge(now - (c.since or now)) .. " lalu" .. (c.prev and (" (sebelumnya " .. esc(X.NPC_LBL[c.prev] or c.prev) .. ")") or "")
            L[#L + 1] = "Diborgol oleh: " .. (c.byName and (esc(c.byName) .. (c.byMe and " (KAMU)" or "")) or "DATA NOT AVAILABLE")
            if c.cuffAt then
                local okT, srv = pcall(function() return workspace:GetServerTimeNow() end)
                if okT and srv - c.cuffAt >= 0 and srv - c.cuffAt < 86400 then L[#L + 1] = "Borgol sejak : " .. fmtAge(srv - c.cuffAt) .. " lalu (jam server game)" end
            end
            L[#L + 1] = "Jenis        : " .. esc(c.kind or "DATA NOT AVAILABLE") .. (c.kind == "driver" and " (pengemudi / traffic stop)" or "")
            if c.carName then L[#L + 1] = "Berada di    : " .. esc(c.carName) end
            if c.say and c.say ~= "" then L[#L + 1] = "Ucapan akhir : \"" .. esc(X.cut(tostring(c.say), 60)) .. "\"" end
            L[#L + 1] = "Aktivitas    : " .. esc(c.act or "DATA NOT AVAILABLE") .. (c.armed and "  | BERSENJATA" or "")
            L[#L + 1] = "Jalan/Lokasi : " .. esc(c.street or c.location)
            L[#L + 1] = "Koordinat    : " .. coordTxt
            L[#L + 1] = "Jarak        : " .. distTxt
            local bd, bu = nil, nil
            if c.pos then bd, bu = X.transportNearest(c.pos) end
            L[#L + 1] = "Van transport: " .. (bd and (esc(bu) .. " " .. math.floor(bd) .. " m") or "tidak ada yang terlihat (DATA NOT AVAILABLE)")
            if c.npcStatus == "TRANSPORTED" then L[#L + 1] = "Catatan      : TRANSPORTED = inferensi (NPC hilang saat proses angkut); game tidak membuka status selesai." end
            if c.npcStatus == "PENDING" and tostring(c.src):find("inferensi", 1, true) then L[#L + 1] = "Catatan      : PENDING dari kedekatan van (<25 stud), bukan flag game." end
        elseif c.isIncident and c.resolved then
            tpCallBtn.Text = "TP TO LOKASI"
            dTitle.Text = string.format("#%s  %s  [%s]", tostring(c.callId or "-"), tostring(c.title), tostring(c.status))
            dMeta.Text = string.format("Lokasi: %s  |  Jarak: %s\nKoordinat: %s\nStatus: %s  |  ditutup %s lalu\nUnit maks terlihat: %s  |  penangkapan terlihat: %s",
                tostring(c.location), distTxt, coordTxt, tostring(c.status), fmtAge(c.closedAge), tostring(c.nUnits or 0), c.apprehended and "ya" or "tidak")
            L[#L + 1] = "<b>RIWAYAT INCIDENT</b>"
            L[#L + 1] = "Jenis    : " .. esc(c.title)
            L[#L + 1] = "ID       : #" .. esc(c.callId)
            L[#L + 1] = "Lokasi   : " .. esc(c.location)
            L[#L + 1] = "Koordinat: " .. coordTxt
            L[#L + 1] = "Status   : " .. esc(c.status) .. " (ditutup " .. fmtAge(c.closedAge) .. " lalu)"
            L[#L + 1] = "Catatan  : status akhir diturunkan dari perilaku (call hilang; ada unit/penangkapan = RESOLVED, tidak ada = CANCELLED). Game tidak membuka alasan penutupan."
        elseif c.isIncident then
            tpCallBtn.Text = "TP TO INCIDENT"
            dTitle.Text = string.format("#%s  %s", tostring(c.callId or "-"), tostring(c.title or "DATA NOT AVAILABLE"))
            local hist = ""
            for i = math.max(1, #(c.log or {}) - 2), #(c.log or {}) do hist = hist .. (hist ~= "" and " > " or "") .. c.log[i][1] end
            dMeta.Text = string.format("Lokasi: %s  |  Jarak: %s\nKoordinat: %s\nStatus: %s  |  actor %d  |  unit %d (lokasi %d / menuju %d)\nRiwayat: %s",
                tostring(c.location or "DATA NOT AVAILABLE"), distTxt, coordTxt, tostring(c.status), #(c.actors or {}), #(c.units or {}),
                c.nOnScene or 0, c.nEnRoute or 0, hist ~= "" and hist or "-")
            local col = X.mapHex(X.mapIncColor(c.status))
            L[#L + 1] = "<b>INCIDENT OVERVIEW</b>"
            L[#L + 1] = "Jenis       : " .. esc(c.title)
            L[#L + 1] = "Incident ID : #" .. esc(c.callId)
            L[#L + 1] = "Lokasi      : " .. esc(c.location)
            L[#L + 1] = "Koordinat   : " .. coordTxt .. (c.exact and " (pasti)" or " (perkiraan dari nama tempat)")
            L[#L + 1] = "Jarak       : " .. distTxt
            L[#L + 1] = "Terlihat    : " .. fmtAge(now - (c.firstSeen or now)) .. " lalu (sejak script melihat; jam kejadian asli tidak dibuka game)"
            L[#L + 1] = "Status      : <font color=\"" .. col .. "\"><b>" .. esc(c.status) .. "</b></font>" .. (c.rawStatus and (" | status game: " .. esc(c.rawStatus)) or "")
            L[#L + 1] = "Sumber data : " .. esc(table.concat(c.linked or {}, " + "))
            L[#L + 1] = ""
            L[#L + 1] = "<b>ACTOR / SUSPECT (" .. #(c.actors or {}) .. ")</b>"
            if #(c.actors or {}) == 0 then
                L[#L + 1] = "Tidak ada NPC bertanda suspect/borgol/ditahan dalam 70 stud dari TKP (nama actor & pelapor tidak dibuka game)."
            else
                for i, a in ipairs(c.actors) do
                    if i > 6 then break end
                    L[#L + 1] = "- " .. esc(a.name) .. " | <b>" .. esc(a.state) .. "</b> | " .. esc(a.act or "-") .. " | " .. math.floor(a.dist or 0) .. " m dari TKP"
                end
            end
            local vs, seen = {}, {}
            for _, u in ipairs(c.units or {}) do if u.vehicle and not seen[u.vehicle] then seen[u.vehicle] = true vs[#vs + 1] = u.vehicle end end
            L[#L + 1] = "Kendaraan unit: " .. (#vs > 0 and esc(table.concat(vs, ", ")) or "DATA NOT AVAILABLE")
            L[#L + 1] = ""
            L[#L + 1] = "<b>POLICE RESPONSE</b>"
            L[#L + 1] = "Total " .. #(c.units or {}) .. " unit | di lokasi " .. (c.nOnScene or 0) .. " | menuju " .. (c.nEnRoute or 0)
            for i, u in ipairs(c.units or {}) do
                if i > 8 then break end
                L[#L + 1] = "- " .. esc(u.display) .. " (@" .. esc(u.name) .. ")" .. (u.me and " [KAMU]" or "") .. (u.rank and (" [" .. esc(u.rank) .. "]") or "")
                    .. " " .. esc(u.state or "NEARBY") .. (u.dist and (" " .. math.floor(u.dist) .. " m") or "") .. (u.live and "" or (" | LAST KNOWN " .. fmtAge(u.age)))
                if i <= 8 then X.setAvatar(dAv[i], u.userId) dAv[i].Visible = detailOpen end
            end
            if #(c.backup or {}) > 0 then L[#L + 1] = "Minta backup : " .. esc(table.concat(c.backup, ", ")) end
            if #(c.events or {}) > 0 then L[#L + 1] = "Event terkait: " .. esc(table.concat(c.events, ", ")) end
            if c.pursuitPos then L[#L + 1] = "Pursuit aktif di dekat TKP" end
            L[#L + 1] = ""
            L[#L + 1] = "<b>RIWAYAT STATUS</b>"
            for i, h in ipairs(c.log or {}) do L[#L + 1] = "- " .. esc(h[1]) .. " (" .. fmtAge(now - h[2]) .. " lalu)" end
        else
            tpCallBtn.Text = "TP TO THIS CALL"
            dTitle.Text = string.format("#%s  %s", tostring(c.callId or "DATA NOT AVAILABLE"), tostring(c.title or "DATA NOT AVAILABLE"))
            dMeta.Text = string.format("Lokasi: %s  |  Jarak: %s\nKoordinat: %s\nStatus: %s", tostring(c.location or "DATA NOT AVAILABLE"), distTxt, coordTxt, tostring(c.status or "Active"))
            L[#L + 1] = "<b>" .. esc(c.tag) .. "</b> (tidak tergabung ke incident: tidak ada bukti hubungan data)"
            L[#L + 1] = "Judul: " .. esc(c.title) .. " | Lokasi: " .. esc(c.location)
        end
        dBody.Text = table.concat(L, "\n")
        fillCards(c)
    end
    MP.ui = MP.ui or {}
    MP.ui.updateDetail = updateDetailPanel

    -- Draw vector geometry (roads, buildings, water, landmarks) using pooled frames
    local function ensurePool(pool, parent, z, isLbl)
        local idx = #pool + 1
        local o
        if isLbl then
            o = make("TextLabel", {BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.Dim,
                TextStrokeTransparency = 0.4, BorderSizePixel = 0, Visible = false, ZIndex = z}, parent)
        else
            o = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false, ZIndex = z}, parent)
        end
        pool[idx] = o
        return o
    end

    local function redrawGeo()
        local mw = mapFrame.AbsoluteSize.X
        local mh = mapFrame.AbsoluteSize.Y
        if mw < 10 or mh < 10 then return end
        local geo = MP.geo

        -- Render HD ImageMap tiles (PlayerGui.Minimap.Holder.View.ImageMap)
        local ti = 0
        if MP.showNativeImg and MP.tiles then
            for _, t in ipairs(MP.tiles) do
                local hs = t.s * 0.5
                local x1, y1 = w2s(t.x - hs, t.z - hs)
                local x2, y2 = w2s(t.x + hs, t.z + hs)
                if x2 >= -10 and x1 <= mw + 10 and y2 >= -10 and y1 <= mh + 10 then
                    ti = ti + 1
                    local img = MP.tilePool[ti]
                    if not img then
                        img = make("ImageLabel", {BackgroundTransparency = 1, BorderSizePixel = 0,
                            ScaleType = Enum.ScaleType.Stretch, ResampleMode = Enum.ResamplerMode.Default, ZIndex = 2}, tileLayer)
                        MP.tilePool[ti] = img
                    end
                    img.Image = t.img
                    img.Position = UDim2.fromOffset(math.floor(x1), math.floor(y1))
                    img.Size = UDim2.fromOffset(math.ceil(x2 - x1) + 1, math.ceil(y2 - y1) + 1)
                    img.Visible = true
                end
            end
        end
        for i = ti + 1, #MP.tilePool do MP.tilePool[i].Visible = false end

        -- Native Roblox Minimap texture if calibrated bounds exist
        local nm = MP.nativeMap
        if MP.showNativeImg and nm and nm.image then
            local x1, y1 = w2s(nm.minX, nm.minZ)
            local x2, y2 = w2s(nm.maxX, nm.maxZ)
            nativeImg.Image = nm.image
            nativeImg.Position = UDim2.fromOffset(x1, y1)
            nativeImg.Size = UDim2.fromOffset(math.max(1, x2 - x1), math.max(1, y2 - y1))
            nativeImg.Visible = true
        else
            nativeImg.Visible = false
        end

        local wi, ri, bi, li = 0, 0, 0, 0
        if geo then
            if MP.showWater then
                for _, w in ipairs(geo.waters) do
                    local sx, sy = w2s(w.x, w.z)
                    local pw, ph = math.max(2, w.w * MP.zoom), math.max(2, w.h * MP.zoom)
                    if sx + pw >= -20 and sx - pw <= mw + 20 and sy + ph >= -20 and sy - ph <= mh + 20 then
                        wi = wi + 1
                        local f = MP.waterPool[wi] or ensurePool(MP.waterPool, waterLayer, 3, false)
                        f.Position = UDim2.fromOffset(sx, sy)
                        f.Size = UDim2.fromOffset(pw, ph)
                        f.Rotation = w.rot or 0
                        f.BackgroundColor3 = w.sand and Color3.fromRGB(58, 52, 38) or Color3.fromRGB(16, 44, 72)
                        f.BackgroundTransparency = w.sand and 0.45 or 0.35
                        f.Visible = true
                    end
                end
            end
            if MP.showRoads then
                for _, r in ipairs(geo.roads) do
                    local sx, sy = w2s(r.x, r.z)
                    local pw, ph = math.max(2, r.w * MP.zoom), math.max(2, r.h * MP.zoom)
                    if sx + pw >= -20 and sx - pw <= mw + 20 and sy + ph >= -20 and sy - ph <= mh + 20 then
                        ri = ri + 1
                        local f = MP.roadPool[ri] or ensurePool(MP.roadPool, roadLayer, 4, false)
                        f.Position = UDim2.fromOffset(sx, sy)
                        f.Size = UDim2.fromOffset(pw, ph)
                        f.Rotation = r.rot or 0
                        f.BackgroundColor3 = Color3.fromRGB(48, 58, 76)
                        f.BackgroundTransparency = 0.15
                        f.Visible = true
                    end
                end
            end
            if MP.showBuildings then
                for _, b in ipairs(geo.buildings) do
                    local sx, sy = w2s(b.x, b.z)
                    local pw, ph = math.max(2, b.w * MP.zoom), math.max(2, b.h * MP.zoom)
                    if sx + pw >= -20 and sx - pw <= mw + 20 and sy + ph >= -20 and sy - ph <= mh + 20 then
                        bi = bi + 1
                        local f = MP.bldgPool[bi] or ensurePool(MP.bldgPool, bldgLayer, 5, false)
                        f.Position = UDim2.fromOffset(sx, sy)
                        f.Size = UDim2.fromOffset(pw, ph)
                        f.Rotation = b.rot or 0
                        f.BackgroundColor3 = Color3.fromRGB(28, 38, 56)
                        f.BackgroundTransparency = 0.2
                        f.Visible = true
                    end
                end
            end
        end

        if MP.showLandmarks and (MP.filter == "ALL" or MP.filter == "LANDMARK") then
            local detailLm = MP.zoom >= 0.08 or MP.filter == "LANDMARK"
            for idx, l in ipairs(X.landmarks()) do
                if detailLm or (idx % 2 == 1) then
                    local sx, sy = w2s(l.x, l.z)
                    if sx >= 0 and sx <= mw and sy >= 0 and sy <= mh then
                        li = li + 1
                        local lb = MP.lmPool[li] or ensurePool(MP.lmPool, lmLayer, 6, true)
                        lb.Position = UDim2.fromOffset(sx - 45, sy - 7)
                        lb.Size = UDim2.fromOffset(90, 14)
                        lb.Text = detailLm and ("• " .. X.cut(l.n, 16)) or "•"
                        lb.TextColor3 = MP.filter == "LANDMARK" and C.Accent or C.Dim
                        lb.Visible = true
                    end
                end
            end
        end

        for i = wi + 1, #MP.waterPool do MP.waterPool[i].Visible = false end
        for i = ri + 1, #MP.roadPool do MP.roadPool[i].Visible = false end
        for i = bi + 1, #MP.bldgPool do MP.bldgPool[i].Visible = false end
        for i = li + 1, #MP.lmPool do MP.lmPool[i].Visible = false end
    end

    local currentCalls = {}
    local function getMarkerBtn(idx)
        if MP.markerPool[idx] then return MP.markerPool[idx] end
        local btn = make("TextButton", {Size = UDim2.fromOffset(32, 32), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = C.Panel, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 10}, markerLayer)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, btn)
        local st = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1.5}, btn)
        local ic = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "C",
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), ZIndex = 11}, btn)
        local av = make("ImageLabel", {Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundTransparency = 1, Image = "",
            Visible = false, ZIndex = 12}, btn)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, av)
        local badge = make("TextLabel", {Size = UDim2.fromOffset(34, 12), Position = UDim2.new(1, -8, 0, -10), BackgroundColor3 = C.BG, BackgroundTransparency = 0.1,
            Text = "", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.Text, BorderSizePixel = 0, Visible = false, ZIndex = 13}, btn)
        corner(badge, 3)
        local tag = make("TextLabel", {Size = UDim2.fromOffset(132, 14), Position = UDim2.new(0.5, -66, 1, 2),
            BackgroundColor3 = C.BG, BackgroundTransparency = 0.2, Text = "", Font = Enum.Font.Code, TextSize = 8,
            TextColor3 = C.Text, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 13}, btn)
        corner(tag, 3)
        local slot = {btn = btn, st = st, ic = ic, av = av, badge = badge, tag = tag, call = nil}
        btn.MouseButton1Click:Connect(function()
            local c = slot.call
            if not c then return end
            MP.selectedUid = c.uid
            MP.selectedCall = c
            if c.pos then
                MP.followMe = false
                MP.camX, MP.camZ = c.pos.X, c.pos.Z -- fokus ke lokasi yang dipilih
                updateMeBtn()
                if MP.ui and MP.ui.redrawGeo then MP.ui.redrawGeo() end
            end
            setDetailOpen(detailOpen or rootH() >= 420)
            updateDetailPanel()
            if MP.ui and MP.ui.refreshMarkers then MP.ui.refreshMarkers() end
        end)
        MP.markerPool[idx] = slot
        return slot
    end

    local function drawLine(lineFrame, x1, y1, x2, y2)
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy)
        if len < 4 then lineFrame.Visible = false return end
        lineFrame.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
        lineFrame.Size = UDim2.fromOffset(len, 2)
        lineFrame.Rotation = math.deg(math.atan2(dy, dx))
        lineFrame.Visible = true
    end

    local subPool = {}
    local function getSub(i)
        if subPool[i] then return subPool[i] end
        local f = make("Frame", {Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.Panel, BorderSizePixel = 0,
            Visible = false, ZIndex = 9}, markerLayer)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, f)
        local st = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1.5}, f)
        local lbl = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "A", Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = Color3.new(1, 1, 1), ZIndex = 10}, f)
        local av = make("ImageLabel", {Size = UDim2.new(1, -3, 1, -3), Position = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, Image = "", Visible = false, ZIndex = 11}, f)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, av)
        local ln = make("Frame", {Size = UDim2.fromOffset(0, 1), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.5, BorderSizePixel = 0, Visible = false, ZIndex = 6}, lineLayer)
        subPool[i] = {f = f, st = st, lbl = lbl, av = av, ln = ln}
        return subPool[i]
    end

    local spreadDirs = {{16, 0}, {0, 16}, {-16, 0}, {0, -16}, {16, 16}, {-16, 16}}
    local function refreshMarkers()
        local now = tick()
        local calls = X.mapCollectCalls()
        local resolved = X.mapResolvedItems()
        local okP, plist = pcall(X.mapCollectPlayers)
        if not okP or type(plist) ~= "table" then plist = {} end
        local items = {}
        for _, c in ipairs(calls) do items[#items + 1] = c end
        for _, c in ipairs(resolved) do items[#items + 1] = c end
        for _, c in ipairs(plist) do items[#items + 1] = c end
        do
            local okN, nlist = pcall(X.mapCollectNpcs)
            if okN and type(nlist) == "table" then for _, c in ipairs(nlist) do items[#items + 1] = c end end
        end
        currentCalls = items
        local nInc, nPol, nPlr = 0, 0, 0
        for _, c in ipairs(calls) do if c.isIncident then nInc = nInc + 1 end end
        for _, c in ipairs(plist) do
            if not c.dc then nPlr = nPlr + 1 if c.isUnit then nPol = nPol + 1 end end
        end
        local mw = mapFrame.AbsoluteSize.X
        local mh = mapFrame.AbsoluteSize.Y
        if mw < 10 or mh < 10 then return end

        local r = myRoot()
        local myPos = r and r.Position
        if MP.followMe and myPos then
            MP.camX, MP.camZ = myPos.X, myPos.Z
            redrawGeo()
        end
        if myPos then
            local px, py = w2s(myPos.X, myPos.Z)
            meDot.Position = UDim2.fromOffset(px, py)
            meDot.Visible = (px >= -20 and px <= mw + 20 and py >= -20 and py <= mh + 20)
            local lv = r.CFrame.LookVector
            meDot.Rotation = math.deg(math.atan2(lv.X, -lv.Z))
        else
            meDot.Visible = false
        end

        -- validasi ulang incident/player terpilih (hilang dari data -> pilihan dibersihkan)
        if MP.selectedUid then
            local found
            for _, c in ipairs(items) do if c.uid == MP.selectedUid then found = c break end end
            MP.selectedCall = found
            if not found then
                MP.selectedUid = nil
                MP.selSig = nil
                dStatus.Text = "Pilihan sudah tidak aktif (call selesai/dibatalkan atau player keluar)"
                dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
                pcall(updateDetailPanel)
            else
                local sig = table.concat({tostring(found.status), tostring(#(found.units or {})), tostring(#(found.actors or {})), tostring(found.state), tostring(found.vehicle),
                    found.pos and (math.floor(found.pos.X / 4) .. "," .. math.floor(found.pos.Z / 4)) or "-"}, "|")
                local tn = tick()
                if sig ~= MP.selSig or tn - (MP.selSigT or 0) > 2.5 then
                    MP.selSig, MP.selSigT = sig, tn
                    pcall(updateDetailPanel)
                end
            end
        end

        local f, q = MP.filter or "ALL", MP.query or ""
        local function matchQuery(c)
            if q == "" then return true end
            local hay = string.lower(tostring(c.title or "") .. " " .. tostring(c.callId or "") .. " " .. tostring(c.location or "") .. " " .. tostring(c.name or "") .. " " .. tostring(c.userId or "")
                .. " " .. tostring(c.npcStatus or "") .. " " .. tostring(c.isNpc and c.status or "") .. " " .. tostring(c.npcSeed or "") .. " " .. tostring(c.byName or "") .. " " .. tostring(c.kind or ""))
            for _, u in ipairs(c.units or {}) do hay = hay .. " " .. string.lower(u.name .. " " .. u.display) end
            return hay:find(q, 1, true) ~= nil
        end
        local LY = MP.layers or {}
        local HID = MP.hidden or {}
        local function passes(c)
            if HID[c.uid] then return false end
            if c.isNpc then
                if LY.NPC == false then return false end
                local nf = MP.npcFilter or "ALL"
                if nf ~= "ALL" and c.npcStatus ~= nf then return false end
                if q ~= "" then return matchQuery(c) and (f ~= "ME") end
                if f ~= "ALL" and f ~= "NPC" then return false end
                if nf == "ALL" and c.npcStatus == "ACTIVE" and not c.suspect and f ~= "NPC" then return false end -- NPC aktif biasa hanya lewat filter ACTIVE / NPC / cari
                return true
            end
            if c.isPlayer then
                if c.isUnit then if LY.POLISI == false then return false end elseif LY.WARGA == false then return false end
            elseif c.isIncident and c.resolved then
                if LY.SELESAI == false then return false end
            elseif LY.CALL == false then
                return false
            end
            if q ~= "" then return matchQuery(c) and (f ~= "ME") end
            if f == "ME" then return false end
            if c.isPlayer then
                if f == "ALL" or f == "PLAYERS" then return true end
                if f == "POLICE" then return c.isUnit and true or false end
                if f == "CIVIL" then return not c.isUnit end
                return false
            elseif c.isIncident then
                if c.resolved then return f == "RESOLVED" end
                return f == "ALL" or f == "ACTIVE"
            end
            return f == "ALL" or c.category == f or c.tag == f
        end

        local placed = {}
        local function spread(sx, sy)
            for t = 0, 6 do
                local px, py = sx, sy
                if t > 0 then px, py = sx + spreadDirs[t][1], sy + spreadDirs[t][2] end
                local clash = false
                for _, p2 in ipairs(placed) do
                    if math.abs(p2[1] - px) < 15 and math.abs(p2[2] - py) < 15 then clash = true break end
                end
                if not clash then placed[#placed + 1] = {px, py} return px, py end
            end
            placed[#placed + 1] = {sx, sy}
            return sx, sy
        end

        local used = 0
        for _, c in ipairs(items) do
            if c.pos and passes(c) then
                local sx, sy = w2s(c.pos.X, c.pos.Z)
                if sx >= -30 and sx <= mw + 30 and sy >= -30 and sy <= mh + 30 then
                    sx, sy = spread(sx, sy)
                    used = used + 1
                    local slot = getMarkerBtn(used)
                    slot.call = c
                    local isSel = (MP.selectedUid == c.uid)
                    local btn, st, ic, av, badge, tag = slot.btn, slot.st, slot.ic, slot.av, slot.badge, slot.tag
                    av.Visible = false badge.Visible = false st.Transparency = 0
                    ic.TextColor3 = Color3.new(1, 1, 1)
                    btn.Position = UDim2.fromOffset(sx, sy)
                    local sz = isSel and 38 or 32
                    local distStr = myPos and (math.floor((c.pos - myPos).Magnitude) .. "m") or "?"
                    if c.isPlayer then
                        local ring = c.dc and Color3.fromRGB(90, 95, 105)
                            or (c.srcLive and (c.isUnit and Color3.fromRGB(70, 140, 255) or Color3.fromRGB(215, 220, 230)) or Color3.fromRGB(240, 170, 50))
                        btn.BackgroundColor3 = ring
                        st.Color = isSel and Color3.new(1, 1, 1) or C.BG
                        st.Thickness = isSel and 2.5 or 1.5
                        btn.Size = UDim2.fromOffset(sz, sz)
                        ic.Text = string.upper(string.sub(tostring(c.display or c.name or "?"), 1, 1))
                        ic.TextColor3 = C.BG
                        if c.userId then
                            X.setAvatar(av, c.userId)
                            av.ImageTransparency = (c.dc or not c.srcLive) and 0.5 or 0
                            av.Visible = true
                        end
                        local mark = c.dc and "DC" or (c.srcLive and "" or "LK")
                        if mark ~= "" then badge.Text = mark badge.Visible = true end
                        tag.Text = X.cut(tostring(c.display or c.name), 11) .. " " .. distStr
                        if LY.KENDARAAN ~= false and c.vehicle then
                            tag.Text = tag.Text .. " " .. X.cut(tostring(c.vehicle), 12)
                            if not badge.Visible then badge.Text = "CAR" badge.Visible = true end
                        end
                    elseif c.isNpc then
                        local col = X.NPC_COL[c.npcStatus] or X.NPC_COL.UNKNOWN
                        btn.BackgroundColor3 = col
                        st.Color = isSel and Color3.new(1, 1, 1) or C.BG
                        st.Thickness = isSel and 2.5 or 1.5
                        btn.Size = UDim2.fromOffset(isSel and 28 or 22, isSel and 28 or 22)
                        ic.Text = X.NPC_ICON[c.npcStatus] or "?"
                        ic.TextColor3 = C.BG
                        if c.npcStatus == "PENDING" and math.floor(now * 2) % 2 == 0 then st.Transparency = 0.5 end
                        if c.byMe then badge.Text = "ME" badge.Visible = true end
                        tag.Text = X.cut(tostring(c.name), 10) .. " " .. X.cut(tostring(c.npcStatus), 5) .. " " .. distStr
                    elseif c.isIncident then
                        local col = X.mapIncColor(c.status)
                        btn.BackgroundColor3 = isSel and C.Accent or col
                        st.Color = isSel and Color3.new(1, 1, 1) or C.BG
                        st.Thickness = isSel and 2.5 or 1.5
                        btn.Size = UDim2.fromOffset(sz, sz)
                        if c.resolved then
                            ic.Text = (c.status == "RESOLVED") and "OK" or "X"
                            tag.Text = "#" .. tostring(c.callId or "?") .. " " .. tostring(c.status)
                        else
                            ic.Text = "!"
                            badge.Text = string.format("%dA %dU", #(c.actors or {}), #(c.units or {}))
                            badge.Visible = true
                            if (c.status == "ACTIVE" or c.status == "UNIT EN ROUTE") and math.floor(now * 2.5) % 2 == 0 then st.Transparency = 0.6 end
                            tag.Text = "#" .. tostring(c.callId or "?") .. " " .. distStr
                        end
                    else
                        local iconTxt, iconCol = X.mapCallStyle(c.category)
                        btn.BackgroundColor3 = isSel and C.Accent or iconCol
                        st.Color = isSel and Color3.new(1, 1, 1) or C.BG
                        st.Thickness = isSel and 2.5 or 1.5
                        btn.Size = UDim2.fromOffset(isSel and 34 or 28, isSel and 34 or 28)
                        ic.Text = iconTxt
                        local idShort = (c.callId and c.callId ~= "DATA NOT AVAILABLE") and ("#" .. tostring(c.callId)) or c.tag
                        tag.Text = idShort .. " " .. distStr
                    end
                    tag.TextColor3 = isSel and C.Accent or C.Text
                    btn.Visible = true
                end
            end
        end
        for i = used + 1, #MP.markerPool do
            MP.markerPool[i].call = nil
            MP.markerPool[i].btn.Visible = false
        end

        -- posisi actor & unit untuk incident terpilih (garis ke TKP)
        local si = 0
        local sel = MP.selectedCall
        if sel and sel.isIncident and not sel.resolved and sel.pos then
            local ix, iy = w2s(sel.pos.X, sel.pos.Z)
            local function sub(pos, kind, obj)
                if not pos or si >= 14 then return end
                si = si + 1
                local sp = getSub(si)
                local ux, uy = w2s(pos.X, pos.Z)
                sp.f.Position = UDim2.fromOffset(ux, uy)
                if kind == "unit" then
                    sp.f.BackgroundColor3 = obj.live and Color3.fromRGB(70, 140, 255) or Color3.fromRGB(240, 170, 50)
                    sp.lbl.Text = string.upper(string.sub(obj.display or "U", 1, 1))
                    X.setAvatar(sp.av, obj.userId)
                    sp.av.Visible = true
                else
                    sp.f.BackgroundColor3 = Color3.fromRGB(255, 120, 40)
                    sp.lbl.Text = "A"
                    sp.av.Visible = false
                end
                sp.f.Visible = true
                drawLine(sp.ln, ix, iy, ux, uy)
            end
            for _, u in ipairs(sel.units or {}) do sub(u.pos, "unit", u) end
            if LY.ACTOR ~= false then for _, a in ipairs(sel.actors or {}) do sub(a.pos, "actor", a) end end
        end
        for i = si + 1, #subPool do subPool[i].f.Visible = false subPool[i].ln.Visible = false end

        -- garis arah ke item terpilih
        if myPos and MP.selectedCall and MP.selectedCall.pos then
            local x1, y1 = w2s(myPos.X, myPos.Z)
            local x2, y2 = w2s(MP.selectedCall.pos.X, MP.selectedCall.pos.Z)
            drawLine(dirLine, x1, y1, x2, y2)
        else
            dirLine.Visible = false
        end

        if MP.waypoint and MP.waypoint.pos then
            local wx, wy = w2s(MP.waypoint.pos.X, MP.waypoint.pos.Z)
            wpPin.Position = UDim2.fromOffset(wx, wy)
            local dWp = myPos and (math.floor((MP.waypoint.pos - myPos).Magnitude) .. "m") or ""
            wpLbl.Text = X.cut(MP.waypoint.label or "WP", 12) .. (dWp ~= "" and (" " .. dWp) or "")
            wpPin.Visible = (wx >= -20 and wx <= mw + 20 and wy >= -20 and wy <= mh + 20)
            if myPos then
                local x1, y1 = w2s(myPos.X, myPos.Z)
                drawLine(wpLine, x1, y1, wx, wy)
            else
                wpLine.Visible = false
            end
        else
            wpPin.Visible = false
            wpLine.Visible = false
        end

        local live = (math.floor(now * 1.5) % 2 == 0) and "(*)" or "( )"
        do -- banner status peta: hanya tampil saat memuat / tile tidak ada
            local tl = MP.tileLoad
            if (not MP.tiles) or #MP.tiles == 0 then
                mapHud.Text = "PETA BELUM TERSEDIA (mencoba otomatis " .. tostring(tl and tl.tried or 0) .. "x) - tekan SCAN bila lama"
                mapHud.Visible = true
            elseif tl and not tl.fin then
                mapHud.Text = string.format("MEMUAT PETA %d/%d ...", tl.done or 0, tl.total or 0)
                mapHud.Visible = true
            else
                mapHud.Visible = false
            end
        end
        if MP.ui and MP.ui.paintStats then pcall(MP.ui.paintStats) end
        updateDetailPanel()
    end

    local function redrawAll()
        redrawGeo()
        refreshMarkers()
    end
    MP.ui = MP.ui or {}
    MP.ui.redrawGeo, MP.ui.refreshMarkers, MP.ui.redrawAll = redrawGeo, refreshMarkers, redrawAll

    -- Wire quick bar buttons
    qBtn("TP TO NEAREST CALL", 1, 3, true, function()
        task.spawn(function()
            local r = myRoot()
            if not r then X.mapTeleport(nil, false, "", dStatus) return end
            local calls = X.mapCollectCalls()
            local best, bd
            for _, c in ipairs(calls) do
                if c.pos then
                    local d = (c.pos - r.Position).Magnitude
                    if not bd or d < bd then best, bd = c, d end
                end
            end
            if not best then
                dStatus.Text = "Tidak ada Call aktif (DATA NOT AVAILABLE)"
                dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
                notify("Belum ada Call aktif")
                return
            end
            MP.selectedUid, MP.selectedCall = best.uid, best
            updateDetailPanel()
            X.mapTeleport(best.pos, best.exact, best.title, dStatus)
            refreshMarkers()
        end)
    end)
    qBtn("TP TO MY ACTIVE CALL", 2, 3, false, function()
        task.spawn(function()
            local calls = X.mapCollectCalls()
            local mine = X.mapMyActiveCall(calls)
            if not mine then
                dStatus.Text = "Kamu belum memiliki Call aktif (DATA NOT AVAILABLE)"
                dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
                notify("Tidak ada Call aktif milik kamu")
                return
            end
            MP.selectedUid, MP.selectedCall = mine.uid, mine
            updateDetailPanel()
            X.mapTeleport(mine.pos, mine.exact, mine.title, dStatus)
            refreshMarkers()
        end)
    end)
    qBtn("CLEAR WAYPOINT", 3, 3, false, function()
        MP.waypoint = nil
        dStatus.Text = "Waypoint dihapus"
        dStatus.TextColor3 = C.Dim
        refreshMarkers()
        notify("Waypoint dibersihkan")
    end)

    -- Wire Detail Panel buttons
    MP.ui = MP.ui or {}
    MP.ui.doTP = function()
        local sel = MP.selectedCall
        if not sel then
            dStatus.Text = "Pilih marker Call terlebih dahulu"
            dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
            notify("Pilih marker Call di peta")
            return
        end
        if sel.isPlayer then
            if sel.dc then
                dStatus.Text = "Player sudah disconnect, TP dibatalkan"
                dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
            elseif sel.plr and X.tpPlayerFn then
                dStatus.Text = "TP ke " .. tostring(sel.display) .. (sel.srcLive and "" or " (LAST KNOWN, diperbarui bila muncul)")
                dStatus.TextColor3 = C.Accent
                X.tpPlayerFn(sel.plr)
            end
            return
        end
        if sel.isNpc then
            task.spawn(function()
                local rec = X.NPCS.byUid[sel.uid]
                local pos
                if rec and rec.m and rec.m.Parent then
                    local okp, pv = pcall(function() return rec.m:GetPivot().Position end)
                    if okp then pos = pv end
                end
                pos = pos or (rec and rec.pos) or sel.pos
                if not pos then
                    dStatus.Text = "Posisi NPC tidak tersedia (DATA NOT AVAILABLE)"
                    dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
                    return
                end
                X.mapTeleport(pos, false, tostring(sel.name) .. " [" .. tostring(sel.status) .. "]", dStatus)
            end)
            return
        end
        task.spawn(function()
            -- selalu ambil data call TERBARU (bukan cache pilihan lama): id/uid harus masih ada, koordinat segar
            local fresh
            if sel.resolved then fresh = sel end -- riwayat selesai tidak ada di daftar call aktif: pakai data tersimpan
            for _, k in ipairs((not fresh) and X.mapCollectCalls() or {}) do
                if k.uid == sel.uid or (sel.callId ~= nil and k.callId == sel.callId) then fresh = k break end
            end
            if not fresh then
                dStatus.Text = "Call sudah selesai / dibatalkan / berpindah: TP dibatalkan"
                dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
                notify("Call sudah tidak aktif")
                MP.selectedUid, MP.selectedCall = nil, nil
                pcall(updateDetailPanel)
                return
            end
            sel = fresh
            MP.selectedUid, MP.selectedCall = fresh.uid, fresh
            local pos = fresh.pos
            if not pos and fresh.raw then pos = X.incPos(fresh.raw) end
            X.mapTeleport(pos, fresh.exact, "#" .. tostring(fresh.callId or "?") .. " " .. tostring(fresh.title or ""), dStatus)
        end)
    end
    tpCallBtn.MouseButton1Click:Connect(MP.ui.doTP)
    setWpBtn.MouseButton1Click:Connect(function()
        local sel = MP.selectedCall
        if not sel or not sel.pos then
            dStatus.Text = "Pilih Call dengan koordinat valid untuk Waypoint"
            dStatus.TextColor3 = Color3.fromRGB(255, 180, 70)
            return
        end
        MP.waypoint = {pos = sel.pos, label = "#" .. tostring(sel.callId or sel.tag), uid = sel.uid}
        table.insert(X.waypoints, {name = "Call #" .. tostring(sel.callId or sel.tag), pos = sel.pos})
        dStatus.Text = "Waypoint diset ke Call #" .. tostring(sel.callId or "?")
        dStatus.TextColor3 = Color3.fromRGB(255, 220, 60)
        refreshMarkers()
        notify("Waypoint diset")
    end)
    clrWpBtn.MouseButton1Click:Connect(function()
        MP.waypoint = nil
        dStatus.Text = "Waypoint dihapus"
        dStatus.TextColor3 = C.Dim
        refreshMarkers()
    end)

    -- Map Pan, Wheel Zoom, & Tap-to-Inspect Empty Map Area
    local dragStart, dragCamX, dragCamZ, dragging, moved
    mapFrame.InputBegan:Connect(function(i)
        if isPress(i) then
            dragging, moved = true, false
            dragStart = i.Position
            dragCamX, dragCamZ = MP.camX, MP.camZ
            startDrag(function(p)
                if not dragging then return end
                local d = p - dragStart
                if d.Magnitude > 6 then
                    moved = true
                    MP.followMe = false
                    updateMeBtn()
                    MP.camX = dragCamX - d.X / MP.zoom
                    MP.camZ = dragCamZ - d.Y / MP.zoom
                    redrawAll()
                end
            end, function()
                if dragging and not moved then
                    -- Tap on empty map area -> inspect location
                    local relX = dragStart.X - mapFrame.AbsolutePosition.X
                    local relY = dragStart.Y - mapFrame.AbsolutePosition.Y
                    local wx, wz = s2w(relX, relY)
                    local gy = X.rayGround(wx, wz)
                    local pos = gy or Vector3.new(wx, 3, wz)
                    local lm = X.nearLandmark(pos, 400) or "Area terbuka"
                    MP.inspectPos = pos
                    inspTxt.Text = string.format("%s  |  %.0f, %.0f, %.0f", lm, pos.X, pos.Y, pos.Z)
                    inspBar.Visible = true
                end
                dragging = false
            end)
        end
    end)
    mapFrame.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseWheel then
            local factor = i.Position.Z > 0 and 1.2 or (1 / 1.2)
            MP.zoom = math.clamp(MP.zoom * factor, MP.minZoom, MP.maxZoom)
            redrawAll()
        end
    end)
    inspWpBtn.MouseButton1Click:Connect(function()
        if MP.inspectPos then
            MP.waypoint = {pos = MP.inspectPos, label = "PIN"}
            table.insert(X.waypoints, {name = "Map Pin", pos = MP.inspectPos})
            refreshMarkers()
            notify("Waypoint dipasang di pin peta")
        end
    end)
    inspTpBtn.MouseButton1Click:Connect(function()
        if MP.inspectPos then
            task.spawn(function() X.mapTeleport(MP.inspectPos, false, "Lokasi Peta", dStatus) end)
        end
    end)
    inspClose.MouseButton1Click:Connect(function() inspBar.Visible = false end)

    -- Initial scan & efficient update loop (only runs when tab is visible)
    X.mapScanWorld(false)
    pcall(refreshMarkers) -- scan awal langsung (player + call), tanpa menunggu deteksi
    task.spawn(function()
        local wasShown, lastScan = false, 0
        while running and root.Parent do
            local shown = X.isShown(mapFrame)
            if shown then
                if not wasShown or tick() - lastScan > 3 then
                    lastScan = tick()
                    task.spawn(X.scanIncidents) -- scan call langsung saat peta dibuka, lalu berkala (ada guard busy)
                end
                if (not MP.tiles or #MP.tiles == 0) and tick() - (MP.tileRetryT or 0) > 3 then
                    MP.tileRetryT = tick()
                    pcall(X.mapDetectNative)
                    pcall(X.mapPreloadTiles)
                    pcall(redrawGeo)
                end
                pcall(refreshMarkers)
            end
            wasShown = shown
            task.wait(0.4)
        end
    end)

    ---------------------------------------------------------------- CATEGORY 1B: PERMANENT MAP DATABASE
    T:Cat("Database")
    T:Section("PERMANENT MAP DATABASE — SCAN ONCE & AUTO-LOAD")
    T:Wide()
    local dbStatusBox = T:Raw(62)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, dbStatusBox)
    dbStatusBox.BackgroundColor3 = C.Panel
    dbStatusBox.BackgroundTransparency = 0
    make("UIStroke", {Color = C.Border, Thickness = 1}, dbStatusBox)

    local dbStat1 = make("TextLabel", {Size = UDim2.new(1, -210, 0, 18), Position = UDim2.fromOffset(10, 6), BackgroundTransparency = 1,
        Text = "Total Tersimpan: 0  |  Lokasi Baru: 0", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, dbStatusBox)
    local dbStat2 = make("TextLabel", {Size = UDim2.new(1, -210, 0, 16), Position = UDim2.fromOffset(10, 26), BackgroundTransparency = 1,
        Text = "Status DB: -  |  Loading: -", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, dbStatusBox)
    local dbStat3 = make("TextLabel", {Size = UDim2.new(1, -210, 0, 14), Position = UDim2.fromOffset(10, 42), BackgroundTransparency = 1,
        Text = "File: " .. X.mapDbFile(), Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Accent,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, dbStatusBox)

    local dbRescanBtn = make("TextButton", {Size = UDim2.fromOffset(122, 26), Position = UDim2.new(1, -196, 0, 18), BackgroundColor3 = C.Accent,
        Text = "REFRESH / RESCAN DB", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.BG, AutoButtonColor = false, BorderSizePixel = 0}, dbStatusBox)
    corner(dbRescanBtn, 5)
    reg(function(c) dbRescanBtn.BackgroundColor3 = c end)

    local dbSaveBtn = make("TextButton", {Size = UDim2.fromOffset(62, 26), Position = UDim2.new(1, -70, 0, 18), BackgroundColor3 = C.Item2,
        Text = "SIMPAN", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, dbStatusBox)
    corner(dbSaveBtn, 5)
    make("UIStroke", {Color = C.Border, Thickness = 1}, dbSaveBtn)

    local refreshDbUI
    T:Input("Cari lokasi database", MP, "dbQuery", function() if refreshDbUI then refreshDbUI() end end)
    local dbList = T:List()

    refreshDbUI = function()
        X.mapDbLoad()
        dbStat1.Text = string.format("Total Tersimpan: %d  |  Lokasi Baru: %d", MP.dbTotal or 0, MP.dbNew or 0)
        dbStat2.Text = string.format("Status DB: %s  |  Loading: %s", tostring(MP.dbStatus or "-"), tostring(MP.dbLoadStatus or "-"))
        for _, c in ipairs(dbList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local q = tostring(MP.dbQuery or ""):lower()
        local shown = 0
        for i, loc in ipairs((MP.db and MP.db.locations) or {}) do
            local nm = tostring(loc.name or "-")
            local cat = tostring(loc.category or "LOC")
            if q == "" or nm:lower():find(q, 1, true) or cat:lower():find(q, 1, true) then
                shown = shown + 1
                if shown > 80 then break end
                local row = make("Frame", {Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = i}, dbList)
                corner(row, 5)
                make("UIStroke", {Color = C.Border, Thickness = 1}, row)
                make("TextLabel", {Size = UDim2.new(1, -118, 0, 18), Position = UDim2.fromOffset(8, 4), BackgroundTransparency = 1,
                    Text = string.format("[%s] %s", cat, nm), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, row)
                make("TextLabel", {Size = UDim2.new(1, -118, 0, 14), Position = UDim2.fromOffset(8, 24), BackgroundTransparency = 1,
                    Text = string.format("X:%.0f Y:%.0f Z:%.0f  |  %s", loc.x or 0, loc.y or 3, loc.z or 0, tostring(loc.source or "-")),
                    Font = Enum.Font.Code, TextSize = 8, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, row)
                local bTp = make("TextButton", {Size = UDim2.fromOffset(48, 24), Position = UDim2.new(1, -106, 0, 10), BackgroundColor3 = C.Accent,
                    Text = "TP", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.BG, AutoButtonColor = false, BorderSizePixel = 0}, row)
                corner(bTp, 4)
                bTp.MouseButton1Click:Connect(function()
                    task.spawn(function() X.mapTeleport(Vector3.new(loc.x, loc.y or 3, loc.z), false, nm, dStatus) end)
                end)
                local bWp = make("TextButton", {Size = UDim2.fromOffset(48, 24), Position = UDim2.new(1, -54, 0, 10), BackgroundColor3 = C.Panel,
                    Text = "WP", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, row)
                corner(bWp, 4)
                make("UIStroke", {Color = C.Border, Thickness = 1}, bWp)
                bWp.MouseButton1Click:Connect(function()
                    local p = Vector3.new(loc.x, loc.y or 3, loc.z)
                    MP.waypoint = {pos = p, label = nm}
                    table.insert(X.waypoints, {name = nm, pos = p})
                    refreshMarkers()
                    notify("Waypoint diset ke " .. nm)
                end)
            end
        end
    end
    MP.ui.refreshDb = refreshDbUI

    dbRescanBtn.MouseButton1Click:Connect(function()
        X.mapScanWorld(true)
        notify("Memindai ulang & memperbarui database peta...")
    end)
    dbSaveBtn.MouseButton1Click:Connect(function()
        if X.mapDbSave() then notify("Database peta disimpan permanen") else notify("Gagal menulis file DB (tersimpan di memori)") end
        refreshDbUI()
    end)
    refreshDbUI()

    ---------------------------------------------------------------- CATEGORY 2: HD ROBLOX ASSET GALLERY
    ---------------------------------------------------------------- KENDARAAN TEAM (DB: ReplicatedStorage.VehicleSpawner.Previews + baca langsung dari Motor Pool)
    T:Cat("Kendaraan Team")
    T:Section("KENDARAAN PER TEAM")
    T:Wide()
    T:Note("Gambar = model asli game (ReplicatedStorage.VehicleSpawner.Previews, 3D). Daftar kendaraan per team dibaca LANGSUNG dari Motor Pool saat kamu membukanya (tiap tab team tersimpan otomatis); sebelum itu hanya pengelompokan dari nama (FHP/SWAT/Motor). Team yang belum pernah dibuka di Motor Pool = belum tersedia (tidak ditebak).", 62)
    local vStatus = T:Info("Status Motor Pool")
    local vBar = T:Raw(30)
    local vGridRow = T:Raw(340)
    X.vehUI = X.vehUI or {team = "SEMUA"}
    local vHost = make("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, vGridRow)
    make("UIGridLayout", {CellSize = UDim2.fromOffset(158, 128), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder}, vHost)
    local vTeams = {
        {"SEMUA", nil, nil}, {"FHP", "HIGHWAY PATROL", "FHP"}, {"BEACH POLICE", "BEACH POLICE", nil}, {"SHERIFF", "SHERIFF'S OFFICE", nil},
        {"SWAT", nil, "SWAT"}, {"MOTOR", nil, "MOTOR"},
    }
    local vBtns = {}
    local function vehFilter()
        local sel = X.vehUI.team
        local out, note = {}, nil
        for _, v in ipairs(X.vehList()) do
            local keep
            if sel == "SEMUA" then keep = true
            else
                for _, t in ipairs(vTeams) do
                    if t[1] == sel then
                        local live = t[2] and X.teamVeh[t[2]]
                        if live then keep = live[v.key] == true v.src = "LIVE"
                        elseif t[3] then keep = X.vehTeamByName(v) == t[3] v.src = "NAMA"
                        else note = "Belum tersedia: buka Motor Pool dan pilih tab " .. tostring(t[2]) .. " sekali." end
                    end
                end
            end
            if keep then out[#out + 1] = v end
        end
        return out, note
    end
    local function vehRebuild()
        for k, b in pairs(vBtns) do
            local on = X.vehUI.team == k
            b.BackgroundColor3 = on and C.Accent or C.Item2
            b.TextColor3 = on and C.BG or C.Dim
        end
        local list, note = vehFilter()
        X.vehBuildGrid(vHost, list, note)
        vStatus.Text = X.mpStatus or "Motor Pool belum dibuka (tidak ada data live)"
    end
    do
        local bx = 0
        for _, t in ipairs(vTeams) do
            local w = math.max(54, #t[1] * 8 + 16)
            local b = make("TextButton", {Size = UDim2.fromOffset(w, 24), Position = UDim2.fromOffset(bx, 3), BackgroundColor3 = C.Item2, Text = t[1], Font = Enum.Font.GothamBold,
                TextSize = 10, TextColor3 = C.Dim, AutoButtonColor = false, BorderSizePixel = 0}, vBar)
            corner(b, 4)
            vBtns[t[1]] = b
            b.MouseButton1Click:Connect(function() X.vehUI.team = t[1] vehRebuild() end)
            bx = bx + w + 4
        end
    end
    X.vehRefresh = vehRebuild
    task.spawn(function()
        local lastN = -1
        while running and root.Parent do
            pcall(X.captureMotorPool)
            local n = 0
            for _, set in pairs(X.teamVeh) do for _ in pairs(set) do n = n + 1 end end
            if n ~= lastN then lastN = n if X.isShown(vGridRow) then pcall(vehRebuild) end end
            if X.teamVehDirty then X.teamVehDirty = nil pcall(X.saveTeamVeh) end
            task.wait(1.5)
        end
    end)
    task.spawn(function()
        local wasShown = false
        while running and root.Parent do
            local sh = X.isShown(vGridRow)
            if sh and not wasShown then pcall(vehRebuild) end
            if not sh and wasShown then for _, c in ipairs(vHost:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end end -- bebaskan viewport saat kategori ditutup
            wasShown = sh
            task.wait(0.5)
        end
    end)

    T:Cat("Asset Gallery")
    T:Section("HD ROBLOX ASSET GALLERY")
    T:Wide()
    T:Note("Katalog aset HD: Avatar Roblox, Mobil, Senjata, Tools, dan Perlengkapan. Menggunakan resolusi terbaik yang tersedia dengan cache & placeholder otomatis.", 34)

    local galCats = {"Avatar Roblox", "Mobil", "Senjata", "Tools", "Perlengkapan"}
    local galBar = T:Raw(28)
    local galBtns = {}
    local rebuildGallery
    local function paintGal()
        for k, b in pairs(galBtns) do
            local on = X.GAL.cat == k
            b.BackgroundColor3 = on and C.Accent or C.Item2
            b.TextColor3 = on and C.BG or C.Dim
        end
    end
    for i, cat in ipairs(galCats) do
        local b = make("TextButton", {Size = UDim2.new(1 / #galCats, -4, 1, -2), Position = UDim2.new((i - 1) / #galCats, 2, 0, 1),
            BackgroundColor3 = C.Item2, Text = cat, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Dim,
            AutoButtonColor = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, galBar)
        corner(b, 5)
        galBtns[cat] = b
        b.MouseButton1Click:Connect(function()
            X.GAL.cat = cat
            paintGal()
            if rebuildGallery then rebuildGallery() end
        end)
    end
    paintGal()

    T:Input("Cari aset", X.GAL, "query", function() if rebuildGallery then rebuildGallery() end end)
    local galList = T:List()

    local WEAPON_IDS = {
        Glock17 = true, BPD022 = true, BPD045 = true, BX110 = true, BX16Mod = true, BX9SD = true,
        LE6920 = true, LL12 = true, LL40 = true, CEW26 = true, CEW10 = true, Taser = true,
        STCTO0211 = true, Baton = true, OCSpray = true,
    }

    local function makeGalleryCard(parent, order, title, sub, kind, keyOrId, thumbUrl)
        local card = make("Frame", {Size = UDim2.new(1, 0, 0, 82), BackgroundColor3 = C.Item2, BorderSizePixel = 0, LayoutOrder = order}, parent)
        corner(card, 6)
        make("UIStroke", {Color = C.Border, Thickness = 1}, card)

        if thumbUrl then
            local box = make("Frame", {Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Item, BorderSizePixel = 0, ClipsDescendants = true}, card)
            corner(box, 5)
            make("UIAspectRatioConstraint", {AspectRatio = 1}, box)
            local ph = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "...",
                Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, ZIndex = 1}, box)
            local img = make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = thumbUrl,
                ScaleType = Enum.ScaleType.Fit, ResampleMode = Enum.ResamplerMode.Default, ZIndex = 2}, box)
            task.delay(6, function()
                if img.Parent and not img.IsLoaded then img.Visible = false ph.Text = "NO IMG" end
            end)
        else
            X.previewBox(card, kind, keyOrId, 72, 72, 5, 5, title)
        end

        make("TextLabel", {Size = UDim2.new(1, -90, 0, 18), Position = UDim2.fromOffset(84, 10), BackgroundTransparency = 1,
            Text = title, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, card)
        make("TextLabel", {Size = UDim2.new(1, -90, 0, 40), Position = UDim2.fromOffset(84, 32), BackgroundTransparency = 1,
            Text = sub, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true}, card)
    end

    rebuildGallery = function()
        for _, c in ipairs(galList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local q = tostring(X.GAL.query or ""):lower()
        local cat = X.GAL.cat
        local n = 0

        if cat == "Avatar Roblox" then
            for _, pl in ipairs(Players:GetPlayers()) do
                local nm = pl.DisplayName .. " (@" .. pl.Name .. ")"
                if q == "" or nm:lower():find(q, 1, true) then
                    n = n + 1
                    local url = X.GAL.cache["av:" .. pl.UserId]
                    if not url then
                        url = "rbxthumb://type=Avatar&id=" .. tostring(pl.UserId) .. "&w=420&h=420"
                        X.GAL.cache["av:" .. pl.UserId] = url
                    end
                    local ag = pl:GetAttribute("Agency") or "-"
                    makeGalleryCard(galList, n, nm, "UserId: " .. pl.UserId .. "  |  Agency: " .. tostring(ag) .. "\nHD Avatar 420x420", nil, nil, url)
                end
            end
        elseif cat == "Mobil" then
            local cars = X.miamiCars()
            if #cars == 0 then
                for i, v in ipairs(X.MIAMI_VEHICLES) do
                    cars[#cars + 1] = {name = v[1], model = X.CAR_NAME_ID[v[1]] or v[1], seats = v[2], order = i}
                end
            end
            for _, c in ipairs(cars) do
                if q == "" or c.name:lower():find(q, 1, true) then
                    n = n + 1
                    makeGalleryCard(galList, n, c.name, "Model: " .. tostring(c.model or c.name) .. "  |  Kursi: " .. tostring(c.seats or "-"), "car", c.model or c.name, nil)
                end
            end
        elseif cat == "Senjata" or cat == "Tools" then
            local pv = X.RS:FindFirstChild("ToolPicker")
            pv = pv and pv:FindFirstChild("Previews")
            local items = {}
            if pv then
                for _, m in ipairs(pv:GetChildren()) do
                    local isWpn = WEAPON_IDS[m.Name] == true
                    if (cat == "Senjata" and isWpn) or (cat == "Tools" and not isWpn) then
                        items[#items + 1] = {id = m.Name, label = X.GEAR_LABEL[m.Name] or m.Name}
                    end
                end
            end
            if #items == 0 then
                for _, name in ipairs(X.MIAMI_TOOLS) do
                    local isWpn = WEAPON_IDS[name] == true
                    if (cat == "Senjata" and isWpn) or (cat == "Tools" and not isWpn) then
                        items[#items + 1] = {id = name, label = X.GEAR_LABEL[name] or name}
                    end
                end
            end
            table.sort(items, function(a, b) return a.label < b.label end)
            for _, it in ipairs(items) do
                if q == "" or it.label:lower():find(q, 1, true) or it.id:lower():find(q, 1, true) then
                    n = n + 1
                    makeGalleryCard(galList, n, it.label, "ID: " .. it.id .. "  |  Kategori: " .. cat, "tool", it.id, nil)
                end
            end
        elseif cat == "Perlengkapan" then
            local pets = {"Shepherd", "Doberman", "Labrador", "Rottweiler"}
            for _, pv in ipairs(pets) do
                if q == "" or pv:lower():find(q, 1, true) or ("k9"):find(q, 1, true) then
                    n = n + 1
                    makeGalleryCard(galList, n, "K9 " .. pv, "Unit K9  |  Animals.Models", "pet", pv, nil)
                end
            end
            local _, myGear = X.gearInfo(LP)
            for _, g in ipairs(myGear) do
                local lbl = X.GEAR_LABEL[g.id] or g.name
                if q == "" or lbl:lower():find(q, 1, true) then
                    n = n + 1
                    makeGalleryCard(galList, n, lbl .. (g.held and " [DIPAKAI]" or ""), "Grup: " .. (g.group ~= "" and g.group or "GEAR") .. "  |  ID: " .. g.id, "tool", g.id, nil)
                end
            end
        end

        if n == 0 then
            local empty = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1}, galList)
            make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "DATA NOT AVAILABLE",
                Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, empty)
        end
    end
    rebuildGallery()
    if tabT and tabT.onCat then tabT.onCat("HD Map") end
end

function X.mapOnIncidentsChanged()
    if X.MAP and X.MAP.ui and X.MAP.ui.refreshMarkers then
        task.defer(function()
            if X.MAP.ui and X.MAP.ui.refreshMarkers then pcall(X.MAP.ui.refreshMarkers) end
        end)
    end
end

X.loadUI(0.45, "Membangun menu utama") task.wait()
do local function drxMain()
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
    local pHome = Win.AddTab("MDT HOME", "home", 0)
    if X.buildMapTab then pcall(X.buildMapTab) end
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
    pVis:Toggle("Sorot BOLO & Pelanggar SpeedLimit di radar", M, "RadarBolo")
    pVis:Toggle("Tampilkan K9 Unit di radar", M, "RadarK9")
    pVis:Toggle("Sorot Partner satu agensi di radar", M, "RadarPartner")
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
        Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=512&h=512"}, card)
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
    pSet:Button("CEK STATUS SIMPAN / MUAT (salin)", function()
        local ok1, ex1 = pcall(function() return isfile and isfile(CFG_FILE) end)
        local sz = 0
        if ok1 and ex1 and readfile then local okr, raw = pcall(readfile, CFG_FILE) if okr and type(raw) == "string" then sz = #raw end end
        local out = {"== DRAXX status config ==",
            "writefile: " .. tostring(writefile ~= nil) .. " | readfile: " .. tostring(readfile ~= nil) .. " | isfile: " .. tostring(isfile ~= nil),
            "file: " .. tostring(CFG_FILE) .. " | ada: " .. tostring(ok1 and ex1) .. " | ukuran: " .. sz,
            "status muat: " .. tostring(X.cfgStatus) .. " | dari: " .. tostring(X.cfgFrom),
            "terakhir simpan: " .. tostring(X.lastSaveAt) .. " (" .. tostring(X.lastSaveBytes) .. " byte) | gagal beruntun: " .. tostring(X.saveFail or 0),
            "error simpan: " .. tostring(X.saveErr), "sebagian rusak: " .. tostring(X.cfgPartial)}
        local txt = table.concat(out, "\n")
        if setclipboard then setclipboard(txt) end
        notify("Simpan: " .. tostring(X.lastSaveAt or "belum") .. " | muat: " .. tostring(X.cfgStatus):sub(1, 40) .. " (detail disalin)")
    end)
    pSet:Button("SALIN LOG SESI SEBELUMNYA", function()
        local raw = X.prevErr
        if not raw and isfile and readfile and isfile("DRAXX_errlog_prev.txt") then local ok, r = pcall(readfile, "DRAXX_errlog_prev.txt") if ok then raw = r end end
        if raw and setclipboard then setclipboard(raw) notify("Log sesi sebelumnya disalin") else notify("Tidak ada log sesi sebelumnya") end
    end)
    pSet:Button("SALIN LOG ERROR (lengkap)", function()
        local txt = X.errText()
        if setclipboard then setclipboard(txt) notify("Log error disalin (" .. #X.ErrLog .. " jenis)") else notify("setclipboard tidak ada") end
    end)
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
    pSet:Cycle("Profil", pf, "ProfilePick", {"Auto", "Patrol Sim", "Lifeguard", "Rhythm", "Universal"}, function(v)
        if v == "Auto" then task.spawn(function() loadProfile(detectProfile(true)) end)
        elseif v == "Patrol Sim" then loadProfile(PROFILES.patrol)
        elseif v == "Lifeguard" then loadProfile(PROFILES.lifeguard)
        elseif v == "Rhythm" then loadProfile(PROFILES.rhythm)
        else loadProfile(PROFILES.universal) end
    end)
    pSet:Note("Miami Beach = Patrol Sim (game yang sama), jadi tidak ada profil terpisah. Semua panel Miami ada di profil Patrol Sim.", 30)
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
            X.maxThreat = math.max(X.maxThreat or 0, X.threatN or 0)
            if X.isOpen and X.isOpen() then pcall(function()
                local np, nc, npd, ncd = 0, 0, 0, 0
                for _, e in pairs(Ents) do
                    if e.kind == "NPC" then np = np + 1 if e.d.shown then npd = npd + 1 end
                    else nc = nc + 1 if e.d.shown then ncd = ncd + 1 end end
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
            end) end
            task.wait(0.5)
        end
    end)
    setAccent(C.Accent)
end
local okDrx, errDrx = xpcall(drxMain, function(e) return tostring(e) end)
if not okDrx then
    X.loadUI(0.48, "ERR TAB: " .. tostring(errDrx):sub(1, 80))
    warn("[DRAXX TAB ERR]", errDrx)
end
end
X.loadUI(0.50, "Menyiapkan modul aktif") task.wait()
unload = function()
    if X.loadedOK then pcall(saveCfg, true) end -- simpan terakhir sebelum semua dibersihkan
    running = false
    if X.actionsOff then pcall(X.actionsOff) end
    if X.apStop then pcall(X.apStop) end
    if X.apFloatUI then pcall(function() X.apFloatUI:Destroy() end) X.apFloatUI = nil end
    if X.safeGui then pcall(function() X.safeGui:Destroy() end) X.safeGui = nil end
    if X.mapCleanup then pcall(X.mapCleanup) end
    if X.aimCircle then pcall(function() X.aimCircle:Remove() end) X.aimCircle = nil end
    X.aimBound = false X.aimTarget = nil X.aimLock = nil
    if X.teleSend then pcall(X.teleSend, "leave") end
    for _, c in ipairs(Conn) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(modConns) do pcall(function() c:Disconnect() end) end
    modToken = modToken + 1
    pcall(RunService.UnbindFromRenderStep, RunService, "DRAXXAction")
    pcall(RunService.UnbindFromRenderStep, RunService, "DRAXXAim")
    X.stopFly()
    for p in pairs(PEnts) do removePlayer(p) end
    for m in pairs(Ents) do removeEnt(m) end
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
if X.AIM and X.AIM.On then pcall(X.aimStart) end
if X.AP and X.AP.On then pcall(X.apInit) end
for _, p in ipairs(Players:GetPlayers()) do addPlayer(p) end
conn(Players.PlayerAdded, addPlayer)
conn(Players.PlayerRemoving, removePlayer)
local warned = false
conn(RunService.RenderStepped, function(dt)
    if M.Speed and M.SpeedMode == "WalkSpeed" then pcall(X.speedTick, dt, false) end
    local t0 = os.clock()
    local ok, err = xpcall(frame, X.tbH, dt)
    if not ok then X.logErr("frame", err) end
    local took = os.clock() - t0
    if took > 0.12 then -- frame lambat: catat (bertahan di file walau game sempat macet) + rem darurat kalau parah
        local np, nn, nc = 0, 0, 0
        for _ in pairs(PEnts) do np = np + 1 end
        for _, e in pairs(Ents) do if e.kind == "Car" then nc = nc + 1 else nn = nn + 1 end end
        X.logErr("lambat", string.format("frame %d ms | pemain %d npc %d mobil %d | built/frame %d | consider %d ms", math.floor(took * 1000), np, nn, nc, X.buildN or 0, math.floor((X.considerT or 0) * 1000)))
        X.considerT = 0
        if took > 1.5 and G.Enabled then
            G.Enabled = false X.espSafe = true
            notify("ESP dimatikan otomatis: frame " .. math.floor(took * 1000) .. " ms (nyalakan lagi di tab ESP)")
        end
    end
end)
conn(Workspace.DescendantAdded, function(v)
    local c0 = os.clock()
    pcall(consider, v)
    X.considerT = (X.considerT or 0) + (os.clock() - c0)
end)
--// scan NPC + mobil OTOMATIS (interval di Settings, ringan: lompat kalau ESP-nya mati / auto scan dimatikan)
task.spawn(function()
    if not X.waitReady(2) then return end
    while running do
        if M.AutoScan and (S.NPC.Enabled or S.Car.Enabled) then scan() end
        task.wait(math.max(30, tonumber(M.ScanEvery) or 15)) -- objek baru sudah ditangkap DescendantAdded, scan penuh cuma buat jaga-jaga
    end
end)
--// scan kejadian OTOMATIS (tanpa buka MDT) + dengar event dispatch
task.spawn(function()
    if not X.waitReady(4) then return end
    pcall(X.hookDispatch)
    while running do
        if M.AutoScan ~= false then pcall(X.scanIncidents) end
        task.wait(8)
    end
end)
task.spawn(function()
    if not X.waitReady(6) then return end
    while running do
        if HLP.Bolo and (currentProfile == PROFILES.patrol or currentProfile == PROFILES.miami) then pcall(updateBolo) end
        task.wait(4)
    end
end)
task.spawn(function() if X.waitReady(8) then pcall(X.hookKtp) end end)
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
        version = "10.10",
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

--// Alert officer minta bantuan: DutyStatus "NEEDS HELP" (nilai nyata dari DB) -> notif nama, jalan (MapStreet), jarak
task.spawn(function()
    if not X.waitReady(5) then return end
    local last = setmetatable({}, {__mode = "k"})
    while running do
        if M.HelpAlert ~= false then
            pcall(function()
                local rr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                for _, pl in ipairs(Players:GetPlayers()) do
                    if pl ~= LP then
                        local help = pl:GetAttribute("DutyStatus") == "NEEDS HELP"
                        if help and not last[pl] then
                            local street = pl:GetAttribute("MapStreet")
                            local pr = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
                            local dt = (pr and rr) and (" · " .. math.floor((pr.Position - rr.Position).Magnitude) .. "m") or ""
                            notify("BUTUH BANTUAN: " .. pl.DisplayName .. ((street and street ~= "") and (" · " .. tostring(street)) or "") .. dt)
                        end
                        last[pl] = help or nil
                    end
                end
            end)
        end
        task.wait(1.5)
    end
end)
task.spawn(function()
    task.wait(6) -- tunggu profil + GameInfo selesai dimuat
    X.teleSend("join")
    while running do
        task.wait(math.max(15, X.TELE.every))
        X.teleSend("heartbeat")
    end
end)
task.spawn(function()
  X.stage = "mulai"
  local okI, eI = xpcall(function()
    X.loadUI(0.55, "Membaca setelan tersimpan")
    task.wait(0.05)
    pcall(function() -- log error sesi sebelumnya (kalau game macet, log tetap ada di file)
        if isfile and readfile and isfile(X.ERR_FILE) then
            local raw = readfile(X.ERR_FILE)
            if type(raw) == "string" and #raw > 40 and not raw:find("(kosong)", 1, true) then
                X.prevErr = raw
                if writefile then writefile("DRAXX_errlog_prev.txt", raw) end
            end
        end
    end)
    X.stage = "loadCfg"
    local okL, loaded = pcall(loadCfg, true)
    loaded = okL and loaded
    X.stage = "reapplyUI"
    local ok2, e2 = pcall(X.reapplyUI)
    X.stage = "loadUI"
    X.loadUI(0.75, "Mendeteksi game")
    task.wait(0.05)
    X.stage = "detectProfile"
    local okD, p = pcall(detectProfile)
    if not okD or type(p) ~= "table" then X.logErr("detect", p) p = PROFILES.universal end
    X.loadUI(0.88, "Membangun menu " .. p.name)
    task.wait(0.05)
    X.stage = "loadProfile"
    local okP, eP = pcall(loadProfile, p)
    if not okP then X.initErr = "profil: " .. tostring(eP) end
    if not okP then X.logErr("profil", eP) notify("Profil error dicatat (Setelan > SALIN LOG ERROR)") end
    if M.Theme and M.Theme ~= "DRAXX" then pcall(X.applyTheme, M.Theme) end
    if X.pendingUI and X.setUI then pcall(X.setUI, X.pendingUI) end
    pcall(function() X.perfSet(M.PerfHud) end)
    if loaded then -- pass kedua: profil bisa menimpa nilai default saat dibangun, terapkan lagi setelan tersimpan lalu sinkronkan semua toggle/slider
        pcall(loadCfg, true)
        for _, t in pairs(Win.tabs) do if t.sync then pcall(t.sync) end end
    end
    pcall(X.reapplyUI)
    pcall(function() if X.launcherGuard then X.launcherGuard() end end)
    X.loadedOK = true
    X.loadUI(1, "Siap")
    task.wait(0.25)
    X.loadDone()
    if X.prevErr then notify("Ada log error sesi sebelumnya: Setelan > SALIN LOG SESI SEBELUMNYA") end
    X.stage = "selesai"
    notify("DRAXX RHYTHM v11.0 | " .. p.name .. (loaded and " | setelan dimuat" or (" | " .. tostring(X.cfgStatus or "setelan tidak terbaca"))))
  end, debug.traceback)
  if not okI then X.initErr = tostring(eI) X.logErr("init@" .. tostring(X.stage), eI) end
end)
--// WATCHDOG: kalau init macet / error, tampilkan tahap + pesan di layar dan paksa bangun menu universal
task.spawn(function()
    task.wait(10)
    if X.loadedOK then return end
    local msg = "INIT MACET di tahap: " .. tostring(X.stage) .. (X.initErr and ("\n" .. X.initErr:sub(1, 400)) or "")
    pcall(function() subLabel.Text = "STUCK@" .. tostring(X.stage) end)
    pcall(function() if writefile then writefile("DRAXX_init_error.txt", msg .. "\n\nVer 11.0 | " .. tostring(game.PlaceId) .. " | " .. os.date("%c")) end end)
    pcall(function() if X.notify then X.notify("Log init disimpan: workspace/DRAXX_init_error.txt") end end)
    pcall(function() if setclipboard then setclipboard(msg) end end)
    if not X.profileName then
        local ok, e = pcall(loadProfile, PROFILES.universal)
        if not ok then pcall(function() subLabel.Text = "PROFIL GAGAL: " .. tostring(e):sub(1, 60) end) end
    end
    pcall(function() X.logErr("watchdog", msg) end)
end)
task.spawn(function()
    -- auto-save terpisah dari build profil (error profil tidak mematikan simpan): tiap 4 dtk, hanya nulis kalau ada yang berubah
    while running do
        task.wait(2)
        if X.loadedOK then
            pcall(function() if X.launcherGuard then X.launcherGuard() end end)
            local okD, d = pcall(X.cfgData)
            local okE, json = okD and pcall(function() return X.HttpService:JSONEncode(d) end)
            if okE and json ~= X.lastSaved then pcall(saveCfg, true) end
            if X.errDirty then X.flushErr() end
            if (X.saveFail or 0) == 3 then X.saveFail = 4 notify("Setelan gagal disimpan (writefile bermasalah)") end
        end
    end
end)
