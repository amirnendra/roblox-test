--// DRAXX v5.0 | Multi-Game Hub (Delta)
--// Profil: Patrol Sim, Rhythm System V3, Universal (auto detect)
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
local GuiService = game:GetService("GuiService")
local Stats = game:GetService("Stats")
local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--// THEME
local C = {
    BG = Color3.fromRGB(13, 13, 18), Panel = Color3.fromRGB(19, 19, 26),
    Item = Color3.fromRGB(26, 26, 35), Item2 = Color3.fromRGB(42, 42, 56),
    Border = Color3.fromRGB(46, 46, 62), Accent = Color3.fromRGB(235, 60, 90),
    Text = Color3.fromRGB(230, 230, 240), Dim = Color3.fromRGB(128, 128, 150),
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

--// SETTINGS
local function charCfg(col)
    return {Enabled = true, Box3D = true, Box2D = false, Fill = false, Name = true, Health = true,
        HealthText = false, Distance = true, Tool = false, Tracer = false, Skeleton = false,
        HeadDot = false, Chams = false, HideDead = true, ShowArmed = true, ArmedAlert = true, Color = col,
        ArmedColor = Color3.fromRGB(255, 40, 40)}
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
    TextSize = 13, Thickness = 1, TracerOrigin = "Bottom", NpcKeywords = "npc,civilian,pedestrian,citizen"}
local M = {Crosshair = false, Watermark = true, FOV = false, FOVValue = 90, Fullbright = false, NoFog = false,
    TimeOn = false, TimeValue = 12, Radar = true, RadarSize = 130, RadarRange = 250,
    Speed = false, SpeedValue = 32, Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    JumpOn = false, JumpValue = 80, GravityOn = false, GravityValue = 60, AntiAFK = true,
    UnlimitedZoom = false, JoinNotify = true, ClickTP = false, UIScale = 1}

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
    return o
end
local function tw(o, props, t, style, dir)
    local tween = TweenService:Create(o, TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end
local function corner(o, r) return make("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end
local function parseKw(s) local t = {} for w in tostring(s):gmatch("[^,%s]+") do t[#t + 1] = w:lower() end return t end
local function kwMatch(name, list)
    name = name:lower()
    for _, k in ipairs(list) do if name:find(k, 1, true) then return true end end
    return false
end

--// ICONS (gambar PNG di-download sekali, disimpan, dipakai getcustomasset)
--// Kalau executor tidak support / download gagal -> otomatis pakai huruf sebagai cadangan.
local ICON_URL = "https://img.icons8.com/ios-filled/50/FFFFFF/%s.png"
local ICONS = {
    player = "user", npc = "bot", car = "car", visual = "visible", fly = "paper-plane", teleport = "marker",
    game = "controller", config = "settings", misc = "toolbox", theme = "paint-palette", info = "info",
    rhythm = "musical-notes", logo = "lightning-bolt", scan = "search",
}
local iconCache = {}
local function applyIcon(img, fallback, key, color)
    img.ImageColor3 = color or C.Dim
    task.spawn(function()
        local id = iconCache[key]
        if id == nil then
            id = false
            if getcustomasset and writefile and isfile and readfile and ICONS[key] then
                pcall(function()
                    local fn = "DRAXX_ico_" .. key .. ".png"
                    if not isfile(fn) or #readfile(fn) < 200 then
                        local data = game:HttpGet(ICON_URL:format(ICONS[key]))
                        if #data > 200 then writefile(fn, data) end
                    end
                    if isfile(fn) and #readfile(fn) > 200 then id = getcustomasset(fn) end
                end)
            end
            iconCache[key] = id
        end
        if id and img.Parent then img.Image = id img.Visible = true fallback.Visible = false end
    end)
end

--// ROOT GUI
local gui = make("ScreenGui", {Name = "DRAXX", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, nil)
local okp = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okp or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
local ChamFolder = make("Folder", {Name = "Chams"}, gui)

--// NOTIFICATIONS (stack, fade)
local toastHost = make("Frame", {Size = UDim2.fromOffset(250, 300), AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 10), BackgroundTransparency = 1, ZIndex = 50}, gui)
make("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder}, toastHost)
local toastN = 0
local function notify(text)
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

--// ================= WINDOW =================
local Win = {tabs = {}, current = nil}
local main, mscale, body, sidebar, content, tabList, titleBar, subLabel, profCard, profText
local W, H, userSized, compact, minimized = 560, 350, false, false, false
local function calcSize()
    local vp = Camera.ViewportSize
    return math.clamp(vp.X * 0.88, 380, 640), math.clamp(vp.Y * 0.8, 270, 400)
end

local function layout(animate)
    compact = W < 500
    local sw = compact and 48 or 134
    local h = minimized and 34 or H
    if animate then tw(main, {Size = UDim2.fromOffset(W, h)}, 0.18) else main.Size = UDim2.fromOffset(W, h) end
    sidebar.Size = UDim2.new(0, sw, 1, 0)
    content.Size = UDim2.new(1, -sw, 1, 0)
    content.Position = UDim2.fromOffset(sw, 0)
    profText.Visible = not compact
    for _, t in pairs(Win.tabs) do t.label.Visible = not compact end
end

do
    W, H = calcSize()
    main = make("CanvasGroup", {Name = "Main", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.BG, BorderSizePixel = 0, GroupTransparency = 1}, gui)
    corner(main, 11)
    make("UIStroke", {Color = C.Border, Thickness = 1}, main)
    mscale = make("UIScale", {Scale = M.UIScale * 0.92}, main)

    titleBar = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Panel, BorderSizePixel = 0, Active = true}, main)
    local grad = make("UIGradient", {Rotation = 0}, titleBar)
    reg(function(c) grad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.Panel:Lerp(c, 0.3)), ColorSequenceKeypoint.new(1, C.Panel)}) end)
    local tline = make("Frame", {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BorderSizePixel = 0, BackgroundColor3 = C.Accent}, titleBar)
    reg(function(c) tline.BackgroundColor3 = c end)
    local logo = make("ImageLabel", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(10, 8), BackgroundTransparency = 1, Visible = false}, titleBar)
    local logoFb = make("TextLabel", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(10, 8), BackgroundTransparency = 1,
        Text = "D", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = C.Accent}, titleBar)
    reg(function(c) logoFb.TextColor3 = c logo.ImageColor3 = c end)
    applyIcon(logo, logoFb, "logo", C.Accent)
    make("TextLabel", {Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundTransparency = 1, RichText = true,
        Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.Text,
        Text = 'DRAXX  <font size="11" color="rgb(140,140,165)">v5.0</font>'}, titleBar)
    subLabel = make("TextLabel", {Size = UDim2.fromOffset(120, 18), Position = UDim2.new(1, -176, 0, 8), BackgroundColor3 = C.Item,
        Text = "detecting...", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Accent, BorderSizePixel = 0}, titleBar)
    corner(subLabel, 9)
    reg(function(c) subLabel.TextColor3 = c end)

    body = make("Frame", {Size = UDim2.new(1, 0, 1, -34), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, ClipsDescendants = true}, main)

    local function titleBtn(txt, xoff, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, xoff, 0, 4), BackgroundColor3 = C.Accent,
            BackgroundTransparency = 1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Dim, AutoButtonColor = false}, titleBar)
        corner(b, 6)
        b.MouseEnter:Connect(function() b.TextColor3 = C.Text tw(b, {BackgroundTransparency = 0.7}, 0.1) end)
        b.MouseLeave:Connect(function() b.TextColor3 = C.Dim tw(b, {BackgroundTransparency = 1}, 0.1) end)
        b.MouseButton1Click:Connect(cb)
    end
    titleBtn("-", -56, function() minimized = not minimized body.Visible = not minimized layout(true) end)

    -- open/close animasi
    local function setOpen(v)
        if v then
            main.Visible = true
            tw(main, {GroupTransparency = 0}, 0.2)
            tw(mscale, {Scale = M.UIScale}, 0.25, Enum.EasingStyle.Back)
        else
            tw(main, {GroupTransparency = 1}, 0.15)
            tw(mscale, {Scale = M.UIScale * 0.92}, 0.15)
            task.delay(0.16, function() if main.GroupTransparency >= 0.99 then main.Visible = false end end)
        end
    end
    local function isOpen() return main.Visible and main.GroupTransparency < 0.9 end
    local function toggleMenu() setOpen(not isOpen()) end
    titleBtn("x", -28, function() setOpen(false) end)

    -- sidebar
    sidebar = make("Frame", {Size = UDim2.new(0, 134, 1, 0), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, body)
    make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Border, BorderSizePixel = 0}, sidebar)
    profCard = make("Frame", {Size = UDim2.new(1, -12, 0, 44), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Item, BorderSizePixel = 0}, sidebar)
    corner(profCard, 8)
    local av = make("ImageLabel", {Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(5, 6), BackgroundColor3 = C.Item2,
        Image = headshot(LP.UserId), BorderSizePixel = 0}, profCard)
    corner(av, 16)
    local avs = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, av)
    reg(function(c) avs.Color = c end)
    profText = make("Frame", {Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(42, 0), BackgroundTransparency = 1}, profCard)
    make("TextLabel", {Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 6), BackgroundTransparency = 1, Text = LP.DisplayName,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, profText)
    make("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Text = "@" .. LP.Name,
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, profText)

    tabList = make("ScrollingFrame", {Size = UDim2.new(1, -1, 1, -56), Position = UDim2.fromOffset(0, 56), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, sidebar)
    make("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, tabList)
    make("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, tabList)
    content = make("Frame", {Size = UDim2.new(1, -134, 1, 0), Position = UDim2.fromOffset(134, 0), BackgroundTransparency = 1}, body)

    -- resize handle (kanan bawah)
    local grip = make("TextButton", {Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2),
        BackgroundTransparency = 1, Text = "◢", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Dim, ZIndex = 10}, main)
    grip.InputBegan:Connect(function(i)
        if isPress(i) then
            local sx, sy, sw0, sh0 = i.Position.X, i.Position.Y, W, H
            userSized = true
            startDrag(function(p)
                local s = mscale.Scale
                W = math.clamp(sw0 + (p.X - sx) / s, 360, 760)
                H = math.clamp(sh0 + (p.Y - sy) / s, 240, 520)
                layout(false)
            end)
        end
    end)
    grip.MouseEnter:Connect(function() grip.TextColor3 = C.Accent end)
    grip.MouseLeave:Connect(function() grip.TextColor3 = C.Dim end)

    -- drag window
    titleBar.InputBegan:Connect(function(i)
        if isPress(i) then
            local start, sp = i.Position, main.Position
            startDrag(function(p)
                local d = p - start
                main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
            end)
        end
    end)

    -- launcher bulat (draggable, tap = buka/tutup)
    local float = make("TextButton", {Size = UDim2.fromOffset(40, 40), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
        BackgroundColor3 = C.Panel, Text = "", AutoButtonColor = false, ZIndex = 20}, gui)
    corner(float, 20)
    local fst = make("UIStroke", {Color = C.Accent, Thickness = 1.6}, float)
    reg(function(c) fst.Color = c end)
    local fl = make("ImageLabel", {Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Visible = false, ZIndex = 21}, float)
    local ffb = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "D", Font = Enum.Font.GothamBlack,
        TextSize = 18, TextColor3 = C.Accent, ZIndex = 21}, float)
    reg(function(c) ffb.TextColor3 = c fl.ImageColor3 = c end)
    applyIcon(fl, ffb, "logo", C.Accent)
    float.MouseEnter:Connect(function() tw(float, {Size = UDim2.fromOffset(44, 44)}, 0.12, Enum.EasingStyle.Back) end)
    float.MouseLeave:Connect(function() tw(float, {Size = UDim2.fromOffset(40, 40)}, 0.12) end)
    float.InputBegan:Connect(function(i)
        if isPress(i) then
            local start, sp, moved = i.Position, float.Position, false
            startDrag(function(p)
                local d = p - start
                if d.Magnitude > 6 then moved = true end
                if moved then float.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y) end
            end, function() if not moved then toggleMenu() end end)
        end
    end)
    conn(UIS.InputBegan, function(i, gp) if not gp and i.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end end)

    -- responsif: ikut ukuran layar
    local function refit()
        if not userSized then W, H = calcSize() layout(true) end
    end
    local function hookCam()
        Camera = Workspace.CurrentCamera
        if Camera then conn(Camera:GetPropertyChangedSignal("ViewportSize"), refit) end
    end
    hookCam()
    conn(Workspace:GetPropertyChangedSignal("CurrentCamera"), function() hookCam() refit() end)
    layout(false)
    task.defer(function() setOpen(true) end)

    ----------------------------------------------------------------- TABS
    function Win.Select(name)
        local nt = Win.tabs[name]
        if not nt then return end
        for n, t in pairs(Win.tabs) do
            local on = n == name
            t.on = on
            if on then
                t.page.Visible = true
                t.page.Position = UDim2.fromOffset(5, 18)
                tw(t.page, {Position = UDim2.fromOffset(5, 5)}, 0.22, Enum.EasingStyle.Quint)
            else
                t.page.Visible = false
            end
            tw(t.btn, {BackgroundTransparency = on and 0.82 or 1}, 0.15)
            t.label.TextColor3 = on and C.Text or C.Dim
            t.icon.ImageColor3 = on and C.Accent or C.Dim
            t.fb.TextColor3 = on and C.Accent or C.Dim
            t.bar.Visible = on
        end
        Win.current = name
    end

    function Win.RemoveGroup(group)
        for n, t in pairs(Win.tabs) do
            if t.group == group then t.btn:Destroy() t.page:Destroy() Win.tabs[n] = nil end
        end
    end

    function Win.AddTab(name, iconKey, order, group)
        local btn = make("TextButton", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
            Text = "", AutoButtonColor = false, LayoutOrder = order or 50}, tabList)
        corner(btn, 7)
        local icon = make("ImageLabel", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 9, 0.5, -8), BackgroundTransparency = 1, Visible = false}, btn)
        local fb = make("TextLabel", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 9, 0.5, -8), BackgroundTransparency = 1,
            Text = name:sub(1, 1):upper(), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Dim}, btn)
        applyIcon(icon, fb, iconKey)
        local label = make("TextLabel", {Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundTransparency = 1, Text = name,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, Visible = not compact}, btn)
        local bar = make("Frame", {Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, -6, 0.5, -8), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Visible = false}, btn)
        corner(bar, 2)
        reg(function(c) bar.BackgroundColor3 = c btn.BackgroundColor3 = c end)
        local page = make("ScrollingFrame", {Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, content)
        make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        make("UIPadding", {PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 22)}, page)
        local t = {btn = btn, page = page, bar = bar, label = label, icon = icon, fb = fb, on = false, group = group}
        Win.tabs[name] = t
        btn.MouseEnter:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 0.92}, 0.1) end end)
        btn.MouseLeave:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 1}, 0.1) end end)
        btn.MouseButton1Click:Connect(function() Win.Select(name) end)

        ------------------------------------------------------------- components
        local T = {page = page}
        local n = 0
        local function nextOrder() n = n + 1 return n end
        local function row(h)
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, h or 30), BackgroundColor3 = C.Item, BorderSizePixel = 0, LayoutOrder = nextOrder()}, page)
            corner(r, 7)
            return r
        end
        local function lbl(parent, text, size, pos)
            return make("TextLabel", {Size = size or UDim2.new(1, -60, 1, 0), Position = pos or UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
                Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd}, parent)
        end
        local function hover(r, hit)
            hit.MouseEnter:Connect(function() tw(r, {BackgroundColor3 = C.Item2:Lerp(C.Item, 0.45)}, 0.1) end)
            hit.MouseLeave:Connect(function() tw(r, {BackgroundColor3 = C.Item}, 0.12) end)
        end

        function T:Section(text)
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nextOrder()}, page)
            local tl = make("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = string.upper(text), Font = Enum.Font.GothamBold,
                TextSize = 11, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left}, r)
            local ln = make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.7, BorderSizePixel = 0}, r)
            reg(function(c) tl.TextColor3 = c ln.BackgroundColor3 = c end)
        end

        function T:Toggle(text, tbl, key, cb)
            local r = row()
            lbl(r, text)
            local track = make("Frame", {Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -46, 0.5, -9), BorderSizePixel = 0,
                BackgroundColor3 = tbl[key] and C.Accent or C.Item2}, r)
            corner(track, 9)
            local knob = make("Frame", {Size = UDim2.fromOffset(14, 14), Position = tbl[key] and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, track)
            corner(knob, 7)
            reg(function(c) if tbl[key] then track.BackgroundColor3 = c end end)
            local hit = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3}, r)
            hover(r, hit)
            local function visual()
                tw(track, {BackgroundColor3 = tbl[key] and C.Accent or C.Item2}, 0.18)
                tw(knob, {Position = tbl[key] and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}, 0.22, Enum.EasingStyle.Back)
            end
            hit.MouseButton1Down:Connect(function() tw(knob, {Size = UDim2.fromOffset(18, 14)}, 0.08) end)
            hit.MouseButton1Up:Connect(function() tw(knob, {Size = UDim2.fromOffset(14, 14)}, 0.1) end)
            hit.MouseButton1Click:Connect(function()
                tbl[key] = not tbl[key]
                visual()
                if cb then cb(tbl[key]) end
            end)
        end

        function T:Slider(text, tbl, key, min, max, step, cb)
            step = step or 1
            local function fmt(v) return step < 0.1 and string.format("%.2f", v) or (step < 1 and string.format("%.1f", v) or tostring(math.floor(v + 0.5))) end
            local r = row(42)
            lbl(r, text, UDim2.new(1, -74, 0, 18), UDim2.fromOffset(10, 3))
            local val = make("TextLabel", {Size = UDim2.fromOffset(60, 18), Position = UDim2.new(1, -68, 0, 3), BackgroundTransparency = 1,
                Text = fmt(tbl[key]), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right}, r)
            local bar = make("Frame", {Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 29), BackgroundColor3 = C.Item2, BorderSizePixel = 0}, r)
            corner(bar, 3)
            local fill = make("Frame", {Size = UDim2.new((tbl[key] - min) / (max - min), 0, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, bar)
            corner(fill, 3)
            local knob = make("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, fill)
            corner(knob, 6)
            reg(function(c) fill.BackgroundColor3 = c val.TextColor3 = c end)
            local function apply(v, fire)
                v = math.clamp(v, min, max)
                tbl[key] = v
                tw(fill, {Size = UDim2.new((v - min) / (max - min), 0, 1, 0)}, 0.06)
                val.Text = fmt(v)
                if fire and cb then cb(v) end
            end
            local function fromX(x)
                local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                apply(math.floor((min + (max - min) * rel) / step + 0.5) * step, true)
            end
            r.InputBegan:Connect(function(i)
                if isPress(i) then
                    page.ScrollingEnabled = false
                    tw(knob, {Size = UDim2.fromOffset(16, 16)}, 0.1)
                    fromX(i.Position.X)
                    startDrag(function(p) fromX(p.X) end, function()
                        page.ScrollingEnabled = true
                        tw(knob, {Size = UDim2.fromOffset(12, 12)}, 0.1)
                    end)
                end
            end)
            return function(v) apply(v, false) end
        end

        function T:Cycle(text, tbl, key, options, cb)
            local r = row()
            lbl(r, text)
            local b = make("TextButton", {Size = UDim2.fromOffset(86, 21), Position = UDim2.new(1, -94, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = tostring(tbl[key]), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false}, r)
            corner(b, 5)
            b.MouseEnter:Connect(function() tw(b, {BackgroundColor3 = C.Item2:Lerp(C.Accent, 0.3)}, 0.1) end)
            b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = C.Item2}, 0.1) end)
            b.MouseButton1Click:Connect(function()
                local idx = table.find(options, tbl[key]) or 0
                tbl[key] = options[idx % #options + 1]
                b.Text = tostring(tbl[key])
                if cb then cb(tbl[key]) end
            end)
        end

        function T:Input(text, tbl, key, cb)
            local r = row()
            lbl(r, text, UDim2.new(0.4, 0, 1, 0))
            local box = make("TextBox", {Size = UDim2.new(0.6, -16, 0, 21), Position = UDim2.new(0.4, 6, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = tostring(tbl[key]), PlaceholderText = "...", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Text,
                ClearTextOnFocus = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            corner(box, 5)
            local st = make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 1}, box)
            box.Focused:Connect(function() tw(st, {Transparency = 0}, 0.12) end)
            box.FocusLost:Connect(function()
                tw(st, {Transparency = 1}, 0.12)
                tbl[key] = box.Text
                if cb then cb(box.Text) end
            end)
        end

        local PALETTE = {Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 255, 120), Color3.fromRGB(80, 170, 255),
            Color3.fromRGB(255, 220, 60), Color3.fromRGB(200, 90, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 150, 40)}
        function T:Colors(text, tbl, key)
            local r = row()
            lbl(r, text, UDim2.fromOffset(50, 30))
            local sw = {}
            local function refresh() for c, s in pairs(sw) do tw(s, {Thickness = (tbl[key] == c) and 2 or 0}, 0.1) end end
            for i, c in ipairs(PALETTE) do
                local b = make("TextButton", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 62 + (i - 1) * 24, 0.5, -9),
                    BackgroundColor3 = c, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, r)
                corner(b, 9)
                sw[c] = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 0}, b)
                b.MouseEnter:Connect(function() tw(b, {Size = UDim2.fromOffset(21, 21), Position = UDim2.new(0, 60.5 + (i - 1) * 24, 0.5, -10.5)}, 0.08) end)
                b.MouseLeave:Connect(function() tw(b, {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 62 + (i - 1) * 24, 0.5, -9)}, 0.08) end)
                b.MouseButton1Click:Connect(function() tbl[key] = c refresh() end)
            end
            refresh()
        end

        function T:Button(text, cb)
            local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Accent, Text = text, Font = Enum.Font.GothamBold,
                TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = nextOrder(), ClipsDescendants = true}, page)
            corner(b, 7)
            reg(function(c) b.BackgroundColor3 = c end)
            b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0.18}, 0.1) end)
            b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.1) end)
            b.MouseButton1Down:Connect(function() tw(b, {BackgroundTransparency = 0.45}, 0.05) end)
            b.MouseButton1Click:Connect(function()
                tw(b, {BackgroundTransparency = 0}, 0.15)
                cb()
            end)
            return b
        end

        function T:Info(text)
            local r = row()
            lbl(r, text, UDim2.new(0.4, 0, 1, 0))
            return make("TextLabel", {Size = UDim2.new(0.6, -10, 1, 0), Position = UDim2.new(0.4, 0, 0, 0), BackgroundTransparency = 1,
                Text = "-", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end

        function T:Note(text, h)
            local r = row(h or 40)
            make("TextLabel", {Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, TextWrapped = true,
                Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end

        function T:List(h)
            local f = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder()}, page)
            make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, f)
            return f
        end

        function T:Raw(h)
            return row(h)
        end

        function T:Lbl(parent, text, size, pos) return lbl(parent, text, size, pos) end
        function T:Small(parent, text, x, cb)
            local b = make("TextButton", {Size = UDim2.fromOffset(34, 20), Position = UDim2.new(1, x, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = text, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, parent)
            corner(b, 5)
            b.MouseEnter:Connect(function() tw(b, {BackgroundColor3 = C.Accent}, 0.1) end)
            b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = C.Item2}, 0.1) end)
            b.MouseButton1Click:Connect(cb)
        end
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
local CHAR_SIZE = Vector3.new(4, 5.6, 2)
local PEnts, Ents = {}, {}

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
    d.Cham = make("Highlight", {FillTransparency = 0.5, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false}, ChamFolder)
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
    if cfg.Name then d.Name.Text = nameText d.Name.Size = ts d.Name.Color = Color3.new(1, 1, 1) d.Name.Position = Vector2.new(cx, y1 - ts - 3) end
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
        local o = G.TracerOrigin == "Top" and Vector2.new(vp.X / 2, 0) or G.TracerOrigin == "Center" and Vector2.new(vp.X / 2, vp.Y / 2) or Vector2.new(vp.X / 2, vp.Y)
        d.Tracer.From = o d.Tracer.To = Vector2.new(cx, y2) d.Tracer.Color = col d.Tracer.Thickness = th
    end
    local head = isChar and cfg.HeadDot and model:FindFirstChild("Head")
    d.Head.Visible = false
    if head then
        local hp, vis = Camera:WorldToViewportPoint(head.Position)
        if vis then d.Head.Visible = true d.Head.Position = Vector2.new(hp.X, hp.Y) d.Head.Radius = math.max(2, h / 12) d.Head.Color = col d.Head.Thickness = th end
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
                    if va and vb then line.From = Vector2.new(pa.X, pa.Y) line.To = Vector2.new(pb.X, pb.Y) line.Color = col line.Thickness = 1 show = true end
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
local Rejected = setmetatable({}, {__mode = "k"})
local scanning = false
local npcKw = parseKw(G.NpcKeywords)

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
local function trackNPC(m, hum)
    if m and m:IsA("Model") and m ~= Workspace and not Ents[m] and not Players:GetPlayerFromCharacter(m) then
        Ents[m] = {kind = "NPC", hum = hum, d = newObj()}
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
    local tool = m:FindFirstChildOfClass("Tool") or m:FindFirstChild("NpcShot", true)
    local muzzle = m:FindFirstChild("NpcMuzzle", true)
    if tool or muzzle then
        if not e.armed and S.NPC.ArmedAlert and S.NPC.ShowArmed then
            local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
            local dist = root and (Camera.CFrame.Position - root.Position).Magnitude or 0
            if dist < 300 then notify("NPC bersenjata terdeteksi (" .. math.floor(dist) .. "m)") end
        end
        e.armed = true
    end
    if muzzle then
        for _, x in ipairs(muzzle:GetDescendants()) do
            if (x:IsA("PointLight") or x:IsA("ParticleEmitter")) and x.Enabled then e.shootUntil = tick() + 1.5 break end
        end
    end
end

local function consider(v)
    if v.Name == "NpcMuzzle" then markShoot(v) end
    if v:IsA("Humanoid") then
        if S.NPC.Enabled then trackNPC(v.Parent, v) end
    elseif v:IsA("Animator") then
        if S.NPC.Enabled then
            local m = v:FindFirstAncestorOfClass("Model")
            if m then trackNPC(m, m:FindFirstChildOfClass("Humanoid")) end
        end
    elseif v:IsA("Model") then
        if S.NPC.Enabled and not Ents[v] and kwMatch(v.Name, npcKw) and v:FindFirstChildWhichIsA("BasePart") then
            local ok, sz = pcall(v.GetExtentsSize, v)
            if ok and sz.Magnitude < 14 and not Players:GetPlayerFromCharacter(v) then trackNPC(v, v:FindFirstChildOfClass("Humanoid")) end
        end
    elseif v:IsA("BasePart") then
        local nm = v.Name
        if S.NPC.Enabled and (nm == "HumanoidRootPart" or nm == "Head" or nm == "Torso" or nm == "UpperTorso") then
            local m = v.Parent
            if m and m:IsA("Model") and not Ents[m] then
                local hum = m:FindFirstChildOfClass("Humanoid")
                if hum then trackNPC(m, hum)
                elseif m:FindFirstChild("Head") and (m:FindFirstChild("Torso") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart")) then trackNPC(m, nil) end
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
local function isDead(hum) return hum and hum.Health <= 0 and hum:GetState() == Enum.HumanoidStateType.Dead end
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
    local on = M.Radar and G.Enabled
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
                    local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
                    if h then add(h.Position, (e.armed and S.NPC.ShowArmed) and S.NPC.ArmedColor or S.NPC.Color) end
                elseif e.ref and e.ref.Parent then add(e.ref.Position, S.Car.Color) end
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
    local now = tick()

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
                or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Head") or m:FindFirstChildWhichIsA("BasePart")
            if not root then hide(d) continue end
            if cfg.HideDead and isDead(hum) then hide(d) continue end
            local dist = (camPos - root.Position).Magnitude
            if dist > G.MaxDistance then hide(d) continue end
            if not e.nextArm or now > e.nextArm then e.nextArm = now + 0.4 pcall(refreshArmed, m, e) end
            local nm = (hum and hum.DisplayName ~= "" and hum.DisplayName) or m.Name
            local col = rainbow or cfg.Color
            if cfg.ShowArmed then
                if e.shootUntil and now < e.shootUntil then col = Color3.fromRGB(255, 0, 0) nm = nm .. " [SHOOTING]"
                elseif e.armed then col = cfg.ArmedColor nm = nm .. " [ARMED]" end
            end
            local cf, sz = npcBox(m, root)
            render(d, cfg, m, cf, sz, hum, col, dist, nm, true)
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
local specTarget, followTarget
local waypoints = {}
local flyBV
local flyUp, flyDown = false, false
local function myRoot() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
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
    local b = make("TextButton", {Size = UDim2.fromOffset(48, 48), Position = UDim2.new(1, -66, 0.5, y), BackgroundColor3 = C.Panel,
        BackgroundTransparency = 0.1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Accent, Visible = false, AutoButtonColor = false}, gui)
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
    elseif flyBV then stopFly() end
end)
conn(RunService.Stepped, function()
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
conn(LP.Idled, function() if M.AntiAFK then VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end end)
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
    local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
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
    for k, v in pairs(t) do local ty = type(v) if ty == "boolean" or ty == "number" or ty == "string" then o[k] = v end end
    return o
end
local R -- state rhythm (di-define di bawah)
local function saveCfg()
    if not writefile then notify("writefile tidak support") return end
    local data = {G = flat(G), M = flat(M), Player = flat(S.Player), NPC = flat(S.NPC), Car = flat(S.Car), R = R and flat(R) or nil}
    local ok = pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(data)) end)
    notify(ok and "Config disimpan" or "Gagal simpan")
end
local function loadCfg()
    if not (readfile and isfile and isfile(CFG_FILE)) then notify("Config belum ada") return end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CFG_FILE)) end)
    if not ok then notify("Config rusak") return end
    local function apply(dst, src) if src and dst then for k, v in pairs(src) do if dst[k] ~= nil then dst[k] = v end end end end
    apply(G, data.G) apply(M, data.M) apply(S.Player, data.Player) apply(S.NPC, data.NPC) apply(S.Car, data.Car) apply(R, data.R)
    npcKw = parseKw(G.NpcKeywords)
    notify("Config dimuat (ganti tab buat refresh tampilan)")
end

--// ================= PROFIL GAME =================
local PROFILES = {}
local currentProfile
local unload
local loadProfile

--// ---- shared builders ----
local function buildCharTab(T, cfg, title, npc)
    T:Section(title)
    T:Toggle("Enable", cfg, "Enabled")
    if npc then
        T:Toggle("Hide Dead NPC", cfg, "HideDead")
        T:Toggle("Tandai NPC bersenjata", cfg, "ShowArmed")
        T:Toggle("Notif NPC bersenjata", cfg, "ArmedAlert")
        T:Input("Keyword NPC", G, "NpcKeywords", function(v) npcKw = parseKw(v) task.spawn(scan) end)
    end
    T:Section("Box")
    T:Toggle("3D Box", cfg, "Box3D") T:Toggle("2D Box", cfg, "Box2D") T:Toggle("Box Fill", cfg, "Fill")
    T:Section("Info")
    T:Toggle("Name", cfg, "Name") T:Toggle("Health Bar", cfg, "Health") T:Toggle("Health Text", cfg, "HealthText")
    T:Toggle("Distance", cfg, "Distance") T:Toggle("Held Tool", cfg, "Tool")
    T:Section("Extras")
    T:Toggle("Tracer", cfg, "Tracer") T:Toggle("Skeleton", cfg, "Skeleton") T:Toggle("Head Dot", cfg, "HeadDot") T:Toggle("Chams", cfg, "Chams")
    T:Colors("Color", cfg, "Color")
    if npc then T:Colors("Armed", cfg, "ArmedColor") end
end

local function debugNPC()
    local lines = {}
    local tracked, drawn = 0, 0
    for _, e in pairs(Ents) do if e.kind == "NPC" then tracked = tracked + 1 if e.d.shown then drawn = drawn + 1 end end end
    table.insert(lines, "NPC tracked: " .. tracked .. " | drawn: " .. drawn .. " | StreamingEnabled: " .. tostring(Workspace.StreamingEnabled))
    local n = 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        if (v:IsA("Humanoid") or v:IsA("Animator") or v.Name:lower():find("npc") or v.Name:lower():find("civilian")) and n < 40 then
            n = n + 1
            local m = v:IsA("Model") and v or v:FindFirstAncestorOfClass("Model") or v.Parent
            table.insert(lines, v:GetFullName() .. " [" .. v.ClassName .. "] tracked=" .. tostring(m and Ents[m] ~= nil))
        end
    end
    local out = table.concat(lines, "\n")
    copy(out)
    print(out)
end

local function buildTeleport(T)
    T:Section("Quick Teleport")
    T:Button("TP NEAREST PLAYER", function() tpNearest("Player") end)
    if S.NPC.Enabled then T:Button("TP NEAREST NPC", function() tpNearest("NPC") end) end
    if S.Car.Enabled then T:Button("TP NEAREST CAR", function() tpNearest("Car") end) end
    T:Button("TP TO CROSSHAIR", function()
        local vp = Camera.ViewportSize
        local res = rayFrom(vp.X / 2, vp.Y / 2)
        if res then tpPos(res.Position) notify("TP ke crosshair") else notify("Tidak ada target") end
    end)
    T:Toggle("Ctrl + Click TP (PC)", M, "ClickTP")
    T:Button("STOP SPECTATE / FOLLOW", function() followTarget = nil if specTarget then spectate(nil) else notify("Stopped") end end)
    T:Section("Waypoints")
    local wlist = T:List()
    local function rebuildWP()
        for _, c in ipairs(wlist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for idx, wp in ipairs(waypoints) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item, BorderSizePixel = 0, LayoutOrder = idx}, wlist)
            corner(r, 6)
            T:Lbl(r, wp.name .. string.format("  (%d, %d, %d)", wp.pos.X, wp.pos.Y, wp.pos.Z), UDim2.new(1, -90, 1, 0), UDim2.fromOffset(8, 0))
            T:Small(r, "TP", -78, function() tpPos(wp.pos) notify("TP " .. wp.name) end)
            T:Small(r, "DEL", -40, function() table.remove(waypoints, idx) rebuildWP() end)
        end
    end
    T:Button("ADD WAYPOINT (posisi sekarang)", function()
        local r = myRoot()
        if r then table.insert(waypoints, {name = "WP" .. (#waypoints + 1), pos = r.Position}) rebuildWP() notify("Waypoint ditambah") end
    end)
    rebuildWP()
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
                T:Lbl(r, p.DisplayName, UDim2.new(1, -170, 1, 0), UDim2.fromOffset(36, 0))
                T:Small(r, "TP", -118, function() tpPlayer(p) end)
                T:Small(r, "SPEC", -80, function() spectate(p) end)
                T:Small(r, "FLW", -42, function() follow(p) end)
            end
        end
    end
    T:Button("REFRESH PLAYER LIST", function() rebuild() notify("List diperbarui") end)
    rebuild()
    mconn(Players.PlayerAdded, function() task.delay(0.5, rebuild) end)
    mconn(Players.PlayerRemoving, function(p)
        if specTarget == p then spectate(nil) end
        if followTarget == p then followTarget = nil end
        task.delay(0.3, rebuild)
    end)
end

--// ---- PROFIL: Patrol Sim ----
PROFILES.patrol = {name = "Patrol Sim", match = {"patrol"}, ids = {}, build = function()
    G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = true S.Car.Enabled = true
    buildCharTab(Win.AddTab("Player", "player", 1, "game"), S.Player, "Player ESP")
    local tn = Win.AddTab("NPC", "npc", 2, "game")
    buildCharTab(tn, S.NPC, "NPC ESP", true)
    tn:Button("RESCAN NPC + CAR", function() task.spawn(scan) notify("Scanning...") end)
    tn:Button("DEBUG NPC (copy hasil)", debugNPC)
    tn:Note("NPC jalan masih gak kedetek? Tekan DEBUG, tempel hasilnya ke chat. Kalau StreamingEnabled=true, NPC yang jauh memang belum ada di client.", 54)
    local tc = Win.AddTab("Car", "car", 3, "game")
    tc:Section("Car ESP")
    for _, k in ipairs({"Enabled", "Box3D", "Box2D", "Fill", "Name", "Distance", "Tracer", "Chams"}) do tc:Toggle(k, S.Car, k) end
    tc:Colors("Color", S.Car, "Color")
    tc:Button("RESCAN NPC + CAR", function() task.spawn(scan) notify("Scanning...") end)
    buildTeleport(Win.AddTab("Teleport", "teleport", 4, "game"))
    task.spawn(scan)
end}

--// ---- PROFIL: Universal ----
PROFILES.universal = {name = "Universal", match = {}, ids = {}, build = function()
    G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = false S.Car.Enabled = false
    buildCharTab(Win.AddTab("Player", "player", 1, "game"), S.Player, "Player ESP")
    local tn = Win.AddTab("NPC", "npc", 2, "game")
    buildCharTab(tn, S.NPC, "NPC ESP", true)
    tn:Button("RESCAN NPC", function() task.spawn(scan) notify("Scanning...") end)
    buildTeleport(Win.AddTab("Teleport", "teleport", 4, "game"))
end}

--// ---- PROFIL: Rhythm System V3 ----
R = {Enabled = false, Input = "Tap", Lanes = 4, Keys = "D,F,J,K", Preset = "Perfect", PerfectPct = 100, GreatPct = 0, GoodPct = 0,
    Offset = 0, HoldNotes = true, HitLine = 0.85, NoteKw = "note,arrow,tile,beat", HitKw = "receptor,strum,hitbox,judg,target,hitline,hitzone",
    MinSpeed = 30}
local RS = {notes = 0, recs = 0, hits = 0, missed = 0, lanes = 0}

PROFILES.rhythm = {name = "Rhythm System V3", match = {"rhythm system", "rhythm"}, ids = {}, build = function()
    G.Enabled = false
    local T = Win.AddTab("Autoplay", "rhythm", 1, "game")
    local token = modToken
    local noteKw, hitKw = parseKw(R.NoteKw), parseKw(R.HitKw)
    local notes, recs = {}, {}
    local keys = {}
    local function parseKeys()
        keys = {}
        for k in tostring(R.Keys):gmatch("[^,%s]+") do
            local ok, kc = pcall(function() return Enum.KeyCode[k:upper()] end)
            keys[#keys + 1] = ok and kc or nil
        end
    end
    parseKeys()

    local function alive(o)
        if not o.Parent then return false end
        if o:IsA("GuiObject") then return o:IsDescendantOf(LP.PlayerGui) end
        return o:IsDescendantOf(Workspace)
    end
    local function consider2(o)
        local isG = o:IsA("GuiObject") and not o:IsA("ScrollingFrame")
        local isP = o:IsA("BasePart")
        if not (isG or isP) then return end
        if o:IsDescendantOf(gui) then return end
        local nm = o.Name
        if kwMatch(nm, hitKw) then recs[o] = true
        elseif kwMatch(nm, noteKw) then notes[o] = notes[o] or {} end
    end
    local function rescan()
        notes, recs = {}, {}
        local n = 0
        for _, o in ipairs(LP.PlayerGui:GetDescendants()) do
            n = n + 1 if n % 2000 == 0 then task.wait() end
            pcall(consider2, o)
        end
        notify("Scan UI selesai")
    end
    mconn(LP.PlayerGui.DescendantAdded, function(o) pcall(consider2, o) end)
    mconn(Workspace.DescendantAdded, function(o) if o:IsA("BasePart") then pcall(consider2, o) end end)
    task.spawn(rescan)

    local function screenPos(o)
        if o:IsA("GuiObject") then
            local p = o.AbsolutePosition + o.AbsoluteSize / 2
            local sg = o:FindFirstAncestorOfClass("ScreenGui")
            if sg and not sg.IgnoreGuiInset then p = p + GuiService:GetGuiInset() end
            return p, o.AbsoluteSize
        end
        local v, on = Camera:WorldToViewportPoint(o.Position)
        if not on then return nil end
        return Vector2.new(v.X, v.Y), Vector2.new(30, 30)
    end
    local function visible(o)
        if o:IsA("GuiObject") then
            if not o.Visible or o.AbsoluteSize.X < 2 or o.AbsoluteSize.Y < 2 then return false end
            local sg = o:FindFirstAncestorOfClass("ScreenGui")
            return sg == nil or sg.Enabled
        end
        return true
    end

    local function roll()
        local r = math.random() * 100
        local p, g, o = R.PerfectPct, R.GreatPct, R.GoodPct
        if r < p then return {off = (math.random() * 2 - 1) * 12}
        elseif r < p + g then return {off = (math.random() * 2 - 1) * 45}
        elseif r < p + g + o then return {off = (math.random() * 2 - 1) * 90} end
        return {miss = true}
    end

    local touchId = 0
    local function pressAt(lane, x, y, hold)
        if not VIM then return end
        hold = math.max(hold, 0.035)
        if R.Input == "Key" then
            local key = keys[lane]
            if not key then return end
            VIM:SendKeyEvent(true, key, false, game)
            task.delay(hold, function() VIM:SendKeyEvent(false, key, false, game) end)
        elseif UIS.TouchEnabled and not UIS.MouseEnabled then
            touchId = touchId % 5 + 1
            local id = touchId
            VIM:SendTouchEvent(id, 0, x, y)
            task.delay(hold, function() VIM:SendTouchEvent(id, 2, x, y) end)
        else
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            task.delay(hold, function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
        end
    end

    local laneC = {}
    local function laneIndex(c)
        local best, bd
        for i, x in ipairs(laneC) do local dd = math.abs(x - c) if not bd or dd < bd then bd, best = dd, i end end
        if (not bd or bd > 14) and #laneC < R.Lanes then
            table.insert(laneC, c) table.sort(laneC)
            return laneIndex(c)
        end
        return best or 1
    end

    mconn(RunService.Heartbeat, function()
        if token ~= modToken or not R.Enabled then return end
        local now = os.clock()
        local vp = Camera.ViewportSize
        local recPts, rc = {}, 0
        for o in pairs(recs) do
            if alive(o) and visible(o) then
                local p, sz = screenPos(o)
                if p then recPts[#recPts + 1] = {p = p, sz = sz} rc = rc + 1 end
            elseif not alive(o) then recs[o] = nil end
        end
        RS.recs = rc
        local nc = 0
        for o, st in pairs(notes) do
            if not alive(o) then notes[o] = nil continue end
            if not visible(o) then st.prev = nil continue end
            local p, sz = screenPos(o)
            if not p then st.prev = nil continue end
            nc = nc + 1
            if st.prev then
                local dt = now - st.t
                if dt > 0.001 then
                    local raw = (p - st.prev) / dt
                    st.v = st.v and st.v:Lerp(raw, 0.5) or raw
                end
            end
            st.prev, st.t = p, now
            if st.done or not st.v or st.v.Magnitude < R.MinSpeed then continue end
            if not st.plan then st.plan = roll() end
            local v = st.v
            local dir = v.Unit
            local vertical = math.abs(dir.Y) >= math.abs(dir.X)
            local speed = v.Magnitude
            local along = math.abs(dir.X) * sz.X + math.abs(dir.Y) * sz.Y
            local isHold = R.HoldNotes and along > 80
            local lead = isHold and (p + dir * along / 2) or p
            -- target (receptor terdekat searah gerak, kalau tidak ada pakai hit line)
            local target
            local bestPerp
            for _, rp in ipairs(recPts) do
                local perp = vertical and math.abs(rp.p.X - p.X) or math.abs(rp.p.Y - p.Y)
                local ahead = (rp.p - lead):Dot(dir)
                if perp < 40 and ahead > -150 and (not bestPerp or perp < bestPerp) then bestPerp, target = perp, rp.p end
            end
            if not target then
                if vertical then target = Vector2.new(p.X, dir.Y > 0 and vp.Y * R.HitLine or vp.Y * (1 - R.HitLine))
                else target = Vector2.new(dir.X > 0 and vp.X * R.HitLine or vp.X * (1 - R.HitLine), p.Y) end
            end
            local tth = (target - lead):Dot(dir) / speed
            if tth < -0.3 then st.done = true RS.missed = RS.missed + 1 continue end
            local late = (R.Offset + (st.plan.off or 0)) / 1000
            if tth <= -late then
                st.done = true
                if st.plan.miss then RS.missed = RS.missed + 1 continue end
                local lane = laneIndex(vertical and p.X or p.Y)
                local hold = isHold and (along / speed) or 0.04
                pressAt(lane, target.X, target.Y, hold)
                RS.hits = RS.hits + 1
            end
        end
        RS.notes = nc
        RS.lanes = #laneC
    end)
    -- reset status note yang sudah hilang & lane learning tiap lagu
    mconn(RunService.Heartbeat, function() end)

    T:Section("Autoplay")
    T:Toggle("Enable Autoplay", R, "Enabled", function(on)
        notify(on and "Autoplay ON" or "Autoplay OFF")
        if on then laneC = {} RS.hits, RS.missed = 0, 0 parseKeys() end
    end)
    T:Cycle("Input", R, "Input", {"Tap", "Key"})
    T:Input("Keys (urut lane)", R, "Keys", parseKeys)
    T:Slider("Jumlah Lane", R, "Lanes", 1, 9, 1, function() laneC = {} end)
    T:Toggle("Hold Notes", R, "HoldNotes")
    T:Section("Akurasi")
    local setP, setG, setO
    T:Cycle("Preset", R, "Preset", {"Perfect", "Legit", "Custom"}, function(v)
        if v == "Perfect" then setP(100) setG(0) setO(0) R.PerfectPct, R.GreatPct, R.GoodPct = 100, 0, 0
        elseif v == "Legit" then setP(72) setG(20) setO(6) R.PerfectPct, R.GreatPct, R.GoodPct = 72, 20, 6 end
    end)
    setP = T:Slider("Perfect %", R, "PerfectPct", 0, 100, 1, function() R.Preset = "Custom" end)
    setG = T:Slider("Great %", R, "GreatPct", 0, 100, 1, function() R.Preset = "Custom" end)
    setO = T:Slider("Good %", R, "GoodPct", 0, 100, 1, function() R.Preset = "Custom" end)
    T:Note("Sisa persen (100 - total) = miss sengaja biar kelihatan natural.", 30)
    T:Slider("Offset / Latency (ms)", R, "Offset", -250, 250, 1)
    T:Slider("Hit Line (kalau gak ada receptor)", R, "HitLine", 0.05, 0.98, 0.01)
    T:Section("Deteksi Note")
    T:Input("Keyword note", R, "NoteKw", function(v) noteKw = parseKw(v) rescan() end)
    T:Input("Keyword hit line", R, "HitKw", function(v) hitKw = parseKw(v) rescan() end)
    local iN, iR, iH, iM, iL = T:Info("Note terlihat"), T:Info("Receptor"), T:Info("Hit"), T:Info("Miss"), T:Info("Lane terdeteksi")
    T:Button("RESCAN UI", function() task.spawn(rescan) end)
    T:Button("DUMP UI NOTE (copy)", function()
        local out = {"PlaceId " .. game.PlaceId .. " | " .. GI.Name}
        local n = 0
        for _, o in ipairs(LP.PlayerGui:GetDescendants()) do
            if o:IsA("GuiObject") and not o:IsDescendantOf(gui) and n < 160 then
                local nm = o.Name:lower()
                if kwMatch(nm, noteKw) or kwMatch(nm, hitKw) or nm:find("lane") or nm:find("track") or nm:find("combo") or nm:find("score") then
                    n = n + 1
                    out[#out + 1] = o:GetFullName() .. " [" .. o.ClassName .. "] size=" .. math.floor(o.AbsoluteSize.X) .. "x" .. math.floor(o.AbsoluteSize.Y) .. " vis=" .. tostring(o.Visible)
                end
            end
        end
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") and n < 200 and (kwMatch(o.Name, noteKw) or kwMatch(o.Name, hitKw)) then
                n = n + 1
                out[#out + 1] = o:GetFullName() .. " [" .. o.ClassName .. "] (3D)"
            end
        end
        copy(table.concat(out, "\n"))
    end)
    T:Note("Script nebak note dari nama objek UI/part. Kalau 'Note terlihat' = 0 pas lagu main, tekan DUMP lalu kirim hasilnya biar keyword & logikanya saya sesuaikan.", 58)
    task.spawn(function()
        while running and token == modToken do
            iN.Text = tostring(RS.notes) iR.Text = tostring(RS.recs) iH.Text = tostring(RS.hits)
            iM.Text = tostring(RS.missed) iL.Text = tostring(RS.lanes)
            task.wait(0.4)
        end
    end)
end}

--// ---- deteksi game ----
local function detectProfile()
    local t0 = os.clock()
    while not GI.Ready and os.clock() - t0 < 4 do task.wait(0.1) end
    local name = (GI.Name .. " " .. game.Name):lower()
    for _, key in ipairs({"patrol", "rhythm"}) do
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
    R.Enabled = false
    Win.RemoveGroup("game")
    currentProfile = p
    subLabel.Text = p.name
    p.build()
    for _, o in ipairs({"Player", "Autoplay"}) do if Win.tabs[o] then Win.Select(o) break end end
    notify("Profil: " .. p.name)
end

--// ================= TAB UMUM =================
do
    local pVis = Win.AddTab("Visual", "visual", 20)
    pVis:Section("Radar")
    pVis:Toggle("Radar", M, "Radar")
    pVis:Slider("Radar Size", M, "RadarSize", 80, 200, 5)
    pVis:Slider("Radar Range", M, "RadarRange", 50, 1000, 10)
    pVis:Section("HUD")
    pVis:Toggle("Crosshair", M, "Crosshair")
    pVis:Toggle("Watermark + FPS", M, "Watermark")
    pVis:Section("World")
    pVis:Toggle("Custom FOV", M, "FOV", function(on) if not on then Camera.FieldOfView = 70 end end)
    pVis:Slider("FOV Value", M, "FOVValue", 40, 120, 1)
    pVis:Toggle("Fullbright", M, "Fullbright", function(on) if not on then restoreLighting() end end)
    pVis:Toggle("No Fog", M, "NoFog", function(on) if not on then restoreLighting() end end)
    pVis:Toggle("Custom Time", M, "TimeOn", function(on) if not on then restoreLighting() end end)
    pVis:Slider("Time of Day", M, "TimeValue", 0, 24, 0.5)
    pVis:Toggle("Unlimited Zoom", M, "UnlimitedZoom", function(on) if not on then LP.CameraMaxZoomDistance = origZoom end end)

    local pFly = Win.AddTab("Fly", "fly", 21)
    pFly:Section("Fly Hack")
    pFly:Toggle("Enable Fly", M, "Fly", function(on) notify(on and "Fly ON (tombol UP/DN muncul)" or "Fly OFF") end)
    pFly:Slider("Fly Speed", M, "FlySpeed", 20, 250, 1)
    pFly:Toggle("Noclip", M, "Noclip")
    pFly:Note("Joystick = arah terbang. Tombol UP/DN di kanan layar = naik/turun. PC: E/Space naik, Q/Shift turun.", 44)

    local pGame = Win.AddTab("Game", "game", 22)
    pGame:Section("Game Info")
    local card = pGame:Raw(64)
    local gicon = make("ImageLabel", {Size = UDim2.fromOffset(52, 52), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
        Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150"}, card)
    corner(gicon, 8)
    local gTitle = make("TextLabel", {Size = UDim2.new(1, -72, 0, 22), Position = UDim2.fromOffset(66, 8), BackgroundTransparency = 1, Text = "...",
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local gSub = make("TextLabel", {Size = UDim2.new(1, -72, 0, 16), Position = UDim2.fromOffset(66, 32), BackgroundTransparency = 1, Text = "-",
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local gMap, gPlace, gUni, gJob = pGame:Info("Map"), pGame:Info("Place ID"), pGame:Info("Game ID"), pGame:Info("Job ID")
    local gPl, gPing, gUp = pGame:Info("Players"), pGame:Info("Ping"), pGame:Info("Server Uptime")
    gPlace.Text = tostring(game.PlaceId) gUni.Text = tostring(game.GameId)
    gJob.Text = game.JobId ~= "" and game.JobId or "Studio"
    pGame:Button("COPY JOB ID", function() copy(game.JobId) end)
    pGame:Button("COPY PLACE ID", function() copy(tostring(game.PlaceId)) end)
    pGame:Section("Users in Server")
    local ulist = pGame:List()
    local function rebuildUsers()
        for _, c in ipairs(ulist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local list = Players:GetPlayers()
        table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
        for _, p in ipairs(list) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.Item, BorderSizePixel = 0}, ulist)
            corner(r, 6)
            local img = make("ImageLabel", {Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Item2, Image = headshot(p.UserId), BorderSizePixel = 0}, r)
            corner(img, 16)
            make("TextLabel", {Size = UDim2.new(1, -56, 0, 18), Position = UDim2.fromOffset(44, 4), BackgroundTransparency = 1,
                Text = p.DisplayName .. "  (@" .. p.Name .. ")" .. (p == LP and "  [YOU]" or ""), Font = Enum.Font.GothamMedium, TextSize = 12,
                TextColor3 = p == LP and C.Accent or C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            make("TextLabel", {Size = UDim2.new(1, -56, 0, 14), Position = UDim2.fromOffset(44, 23), BackgroundTransparency = 1,
                Text = "ID: " .. p.UserId .. "  |  Akun: " .. p.AccountAge .. " hari" .. (p.Team and ("  |  " .. p.Team.Name) or ""),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end
    end
    pGame:Button("COPY USER LIST", function()
        local out = {}
        for _, p in ipairs(Players:GetPlayers()) do table.insert(out, p.DisplayName .. " (@" .. p.Name .. ") ID:" .. p.UserId) end
        copy(table.concat(out, "\n"))
    end)
    pGame:Button("REFRESH USERS", function() rebuildUsers() notify("User list diperbarui") end)
    rebuildUsers()
    conn(Players.PlayerAdded, function(p)
        if M.JoinNotify then notify("+ " .. p.DisplayName .. " join") end
        task.delay(0.5, rebuildUsers)
    end)
    conn(Players.PlayerRemoving, function(p)
        if M.JoinNotify then notify("- " .. p.DisplayName .. " leave") end
        task.delay(0.3, rebuildUsers)
    end)

    local pCfg = Win.AddTab("Config", "config", 23)
    pCfg:Section("Profil Game")
    local pf = {Profile = "Auto"}
    pCfg:Cycle("Profil", pf, "Profile", {"Auto", "Patrol Sim", "Rhythm System V3", "Universal"}, function(v)
        if v == "Auto" then task.spawn(function() loadProfile(detectProfile()) end)
        elseif v == "Patrol Sim" then loadProfile(PROFILES.patrol)
        elseif v == "Rhythm System V3" then loadProfile(PROFILES.rhythm)
        else loadProfile(PROFILES.universal) end
    end)
    pCfg:Section("ESP Global")
    pCfg:Toggle("Master Switch", G, "Enabled")
    pCfg:Toggle("Team Check (Player)", G, "TeamCheck")
    pCfg:Toggle("Team Color", G, "TeamColor")
    pCfg:Toggle("Rainbow ESP", G, "Rainbow")
    pCfg:Slider("Max Distance", G, "MaxDistance", 100, 5000, 50)
    pCfg:Slider("Text Size", G, "TextSize", 10, 24, 1)
    pCfg:Slider("Line Thickness", G, "Thickness", 1, 5, 1)
    pCfg:Cycle("Tracer Origin", G, "TracerOrigin", {"Bottom", "Center", "Top"})
    pCfg:Section("Config File")
    pCfg:Button("SAVE CONFIG", saveCfg)
    pCfg:Button("LOAD CONFIG", loadCfg)

    local pMisc = Win.AddTab("Misc", "misc", 24)
    pMisc:Section("Movement")
    pMisc:Toggle("Speed Hack", M, "Speed", function(on)
        if not on then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed = 16 end end
    end)
    pMisc:Slider("Walk Speed", M, "SpeedValue", 16, 200, 1)
    pMisc:Toggle("Jump Power", M, "JumpOn", function(on)
        if not on then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.JumpPower = 50 end end
    end)
    pMisc:Slider("Jump Value", M, "JumpValue", 50, 300, 1)
    pMisc:Toggle("Custom Gravity", M, "GravityOn", function(on) if not on then Workspace.Gravity = origGravity end end)
    pMisc:Slider("Gravity", M, "GravityValue", 0, 196, 1)
    pMisc:Toggle("Infinite Jump", M, "InfJump")
    pMisc:Section("Other")
    pMisc:Toggle("Anti AFK", M, "AntiAFK")
    pMisc:Toggle("Join / Leave Notif", M, "JoinNotify")
    pMisc:Button("SERVER HOP", function() notify("Mencari server...") pcall(function() TeleportService:Teleport(game.PlaceId, LP) end) end)

    local pTheme = Win.AddTab("Theme", "theme", 25)
    pTheme:Section("Accent Color")
    local tr = pTheme:Raw(74)
    for i, t in ipairs(THEMES) do
        local col, rw = (i - 1) % 4, math.floor((i - 1) / 4)
        local b = make("TextButton", {Size = UDim2.new(0.25, -8, 0, 26), Position = UDim2.new(col * 0.25, 5, 0, 6 + rw * 32), BackgroundColor3 = t[2],
            Text = t[1], Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0}, tr)
        corner(b, 6)
        b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0.25}, 0.1) end)
        b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.1) end)
        b.MouseButton1Click:Connect(function() setAccent(t[2]) notify("Tema: " .. t[1]) if Win.current then Win.Select(Win.current) end end)
    end
    pTheme:Section("Interface")
    pTheme:Slider("UI Scale", M, "UIScale", 0.6, 1.5, 0.05, function(v) mscale.Scale = v end)
    pTheme:Button("RESET UKURAN WINDOW", function() userSized = false W, H = calcSize() layout(true) end)

    local pInfo = Win.AddTab("Info", "info", 26)
    pInfo:Section("Status")
    local iFps, iPl, iNpc, iNpcD, iCar, iCarD, iPos = pInfo:Info("FPS"), pInfo:Info("Players"), pInfo:Info("NPC tracked"), pInfo:Info("NPC drawn"),
        pInfo:Info("Car tracked"), pInfo:Info("Car drawn"), pInfo:Info("Position")
    pInfo:Section("Actions")
    pInfo:Button("COPY POSITION", function()
        local r = myRoot()
        if r then copy(string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z)) end
    end)
    pInfo:Button("REJOIN SERVER", function() TeleportService:Teleport(game.PlaceId, LP) end)
    pInfo:Button("UNLOAD DRAXX", function() unload() end)

    task.spawn(function()
        while running do
            local np, nc, npd, ncd = 0, 0, 0, 0
            for _, e in pairs(Ents) do
                if e.kind == "NPC" then np = np + 1 if e.d.shown then npd = npd + 1 end
                else nc = nc + 1 if e.d.shown then ncd = ncd + 1 end end
            end
            local r = myRoot()
            iFps.Text = tostring(math.floor(fps)) iPl.Text = tostring(#Players:GetPlayers())
            iNpc.Text = tostring(np) iNpcD.Text = tostring(npd) iCar.Text = tostring(nc) iCarD.Text = tostring(ncd)
            iPos.Text = r and string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z) or "-"
            gTitle.Text = GI.Name gSub.Text = "by " .. GI.Creator gMap.Text = detectMap()
            gPl.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
            gPing.Text = getPing() gUp.Text = fmtTime(Workspace.DistributedGameTime)
            task.wait(0.5)
        end
    end)
    setAccent(C.Accent)
end

unload = function()
    running = false
    for _, c in ipairs(Conn) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(modConns) do pcall(function() c:Disconnect() end) end
    modToken = modToken + 1
    R.Enabled = false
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
conn(RunService.RenderStepped, frame)
conn(Workspace.DescendantAdded, function(v) pcall(consider, v) end)
task.spawn(function()
    while running do
        if S.NPC.Enabled or S.Car.Enabled then scan() end
        task.wait(1.5)
    end
end)
task.spawn(function()
    local p = detectProfile()
    loadProfile(p)
    notify("DRAXX v5.0 | " .. p.name)
end)
