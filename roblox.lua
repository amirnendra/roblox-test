--// ESP Hub - Delta Executor
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

local S = {
    Enabled = true, Box = true, Fill = false, Name = true, Health = true,
    Distance = true, Tracer = true, Skeleton = false, Chams = true,
    TeamCheck = false, TeamColor = false, MaxDistance = 2000,
    TextSize = 13, Thickness = 1, TracerOrigin = "Bottom",
    Color = Color3.fromRGB(255, 70, 70),
}

local Connections, ESP = {}, {}
local Accent = Color3.fromRGB(125, 95, 255)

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
local function isTouchOrMouse(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

--// ESP
local R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local R6 = {
    {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},
    {"Torso","Left Leg"},{"Torso","Right Leg"},
}

local ChamFolder
local function createESP(plr)
    if plr == LP or ESP[plr] then return end
    local d = {
        Box = draw("Square", {Filled = false, Visible = false}),
        Fill = draw("Square", {Filled = true, Transparency = 0.2, Visible = false}),
        Name = draw("Text", {Center = true, Outline = true, Visible = false}),
        Dist = draw("Text", {Center = true, Outline = true, Visible = false}),
        HpBg = draw("Line", {Thickness = 4, Color = Color3.new(0,0,0), Visible = false}),
        Hp = draw("Line", {Thickness = 2, Visible = false}),
        Tracer = draw("Line", {Visible = false}),
        Skel = {},
        Cham = make("Highlight", {FillTransparency = 0.5, OutlineTransparency = 0,
            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false}, ChamFolder),
    }
    for i = 1, 14 do d.Skel[i] = draw("Line", {Visible = false}) end
    ESP[plr] = d
end

local function hideESP(d)
    d.Box.Visible = false d.Fill.Visible = false d.Name.Visible = false
    d.Dist.Visible = false d.HpBg.Visible = false d.Hp.Visible = false
    d.Tracer.Visible = false d.Cham.Enabled = false d.Cham.Adornee = nil
    for _, l in ipairs(d.Skel) do l.Visible = false end
end

local function removeESP(plr)
    local d = ESP[plr]
    if not d then return end
    for k, v in pairs(d) do
        if k == "Skel" then for _, l in ipairs(v) do l:Remove() end
        elseif k == "Cham" then v:Destroy()
        else v:Remove() end
    end
    ESP[plr] = nil
end

local function updateESP()
    local vp = Camera.ViewportSize
    for plr, d in pairs(ESP) do
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (S.Enabled and hrp and hum and hum.Health > 0) then hideESP(d) continue end
        if S.TeamCheck and plr.Team ~= nil and plr.Team == LP.Team then hideESP(d) continue end

        local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
        local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
        if not onScreen or dist > S.MaxDistance then hideESP(d) continue end

        local col = (S.TeamColor and plr.Team) and plr.TeamColor.Color or S.Color
        local top = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.8, 0))
        local bot = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.2, 0))
        local h = math.abs(bot.Y - top.Y)
        local w = h / 1.8
        local x, y = pos.X - w / 2, top.Y

        -- Box
        d.Box.Visible = S.Box
        d.Box.Position = Vector2.new(x, y) d.Box.Size = Vector2.new(w, h)
        d.Box.Color = col d.Box.Thickness = S.Thickness
        d.Fill.Visible = S.Fill
        d.Fill.Position = d.Box.Position d.Fill.Size = d.Box.Size d.Fill.Color = col

        -- Name
        d.Name.Visible = S.Name
        d.Name.Text = plr.DisplayName
        d.Name.Size = S.TextSize d.Name.Color = Color3.new(1,1,1)
        d.Name.Position = Vector2.new(pos.X, y - S.TextSize - 3)

        -- Distance
        d.Dist.Visible = S.Distance
        d.Dist.Text = string.format("[%dm]", dist)
        d.Dist.Size = S.TextSize - 1 d.Dist.Color = Color3.fromRGB(200,200,200)
        d.Dist.Position = Vector2.new(pos.X, y + h + 2)

        -- Health bar
        if S.Health then
            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local bx = x - 5
            d.HpBg.Visible = true d.Hp.Visible = true
            d.HpBg.From = Vector2.new(bx, y + h + 1) d.HpBg.To = Vector2.new(bx, y - 1)
            d.Hp.From = Vector2.new(bx, y + h) d.Hp.To = Vector2.new(bx, y + h - h * pct)
            d.Hp.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 90), pct)
        else
            d.HpBg.Visible = false d.Hp.Visible = false
        end

        -- Tracer
        if S.Tracer then
            local o = S.TracerOrigin == "Top" and Vector2.new(vp.X/2, 0)
                or S.TracerOrigin == "Center" and Vector2.new(vp.X/2, vp.Y/2)
                or Vector2.new(vp.X/2, vp.Y)
            d.Tracer.Visible = true
            d.Tracer.From = o d.Tracer.To = Vector2.new(pos.X, y + h)
            d.Tracer.Color = col d.Tracer.Thickness = S.Thickness
        else d.Tracer.Visible = false end

        -- Skeleton
        local pairsList = char:FindFirstChild("UpperTorso") and R15 or R6
        for i, line in ipairs(d.Skel) do
            local pr = pairsList[i]
            local show = false
            if S.Skeleton and pr then
                local a, b = char:FindFirstChild(pr[1]), char:FindFirstChild(pr[2])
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

        -- Chams
        d.Cham.Enabled = S.Chams
        d.Cham.Adornee = S.Chams and char or nil
        d.Cham.FillColor = col d.Cham.OutlineColor = Color3.new(1,1,1)
    end
end

--// GUI
local gui = make("ScreenGui", {Name = "ESPHub", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, nil)
pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
ChamFolder = make("Folder", {Name = "Chams"}, gui)

local main = make("Frame", {Size = UDim2.fromOffset(420, 290), Position = UDim2.new(0.5, -210, 0.5, -145),
    BackgroundColor3 = Color3.fromRGB(17, 17, 22), BorderSizePixel = 0}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, main)
make("UIStroke", {Color = Color3.fromRGB(45, 45, 60), Thickness = 1}, main)

local title = make("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0}, main)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, title)
make("Frame", {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = Accent, BorderSizePixel = 0}, title)
make("TextLabel", {Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1,
    Text = "ESP HUB  |  v1.0", Font = Enum.Font.GothamBold, TextSize = 13,
    TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left}, title)

-- drag
do
    local dragging, startPos, startInput
    title.InputBegan:Connect(function(i)
        if isTouchOrMouse(i) then dragging = true startInput = i.Position startPos = main.Position end
    end)
    table.insert(Connections, UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local delta = i.Position - startInput
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    table.insert(Connections, UIS.InputEnded:Connect(function(i) if isTouchOrMouse(i) then dragging = false end end))
end

local sidebar = make("Frame", {Size = UDim2.new(0, 100, 1, -32), Position = UDim2.fromOffset(0, 32),
    BackgroundColor3 = Color3.fromRGB(20, 20, 27), BorderSizePixel = 0}, main)
make("UIListLayout", {Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center}, sidebar)
make("UIPadding", {PaddingTop = UDim.new(0, 8)}, sidebar)

local content = make("Frame", {Size = UDim2.new(1, -100, 1, -32), Position = UDim2.fromOffset(100, 32),
    BackgroundTransparency = 1}, main)

local tabs = {}
local function selectTab(name)
    for n, t in pairs(tabs) do
        t.page.Visible = (n == name)
        t.btn.BackgroundColor3 = (n == name) and Accent or Color3.fromRGB(30, 30, 40)
    end
end
local function addTab(name)
    local btn = make("TextButton", {Size = UDim2.new(1, -14, 0, 28), BackgroundColor3 = Color3.fromRGB(30, 30, 40),
        Text = name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false}, sidebar)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, btn)
    local page = make("ScrollingFrame", {Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Accent,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, content)
    make("UIListLayout", {Padding = UDim.new(0, 5)}, page)
    tabs[name] = {btn = btn, page = page}
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return page
end

local function row(page, h)
    local f = make("Frame", {Size = UDim2.new(1, -6, 0, h or 30), BackgroundColor3 = Color3.fromRGB(26, 26, 35), BorderSizePixel = 0}, page)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, f)
    return f
end
local function label(parent, text, size, pos)
    return make("TextLabel", {Size = size or UDim2.new(1, -60, 1, 0), Position = pos or UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 12,
        TextColor3 = Color3.fromRGB(225, 225, 235), TextXAlignment = Enum.TextXAlignment.Left}, parent)
end

local function addToggle(page, text, key)
    local r = row(page)
    label(r, text)
    local sw = make("TextButton", {Size = UDim2.fromOffset(34, 16), Position = UDim2.new(1, -44, 0.5, -8),
        Text = "", AutoButtonColor = false, BackgroundColor3 = S[key] and Accent or Color3.fromRGB(50, 50, 65)}, r)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, sw)
    local dot = make("Frame", {Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.new(1, 1, 1),
        Position = S[key] and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}, sw)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
    sw.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        sw.BackgroundColor3 = S[key] and Accent or Color3.fromRGB(50, 50, 65)
        dot:TweenPosition(S[key] and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2), "Out", "Quad", 0.12, true)
    end)
end

local function addSlider(page, text, key, min, max)
    local r = row(page, 42)
    label(r, text, UDim2.new(1, -60, 0, 20), UDim2.fromOffset(10, 2))
    local val = make("TextLabel", {Size = UDim2.fromOffset(50, 20), Position = UDim2.new(1, -58, 0, 2), BackgroundTransparency = 1,
        Text = tostring(S[key]), Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Accent, TextXAlignment = Enum.TextXAlignment.Right}, r)
    local bar = make("Frame", {Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 28), BackgroundColor3 = Color3.fromRGB(45, 45, 60)}, r)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
    local fill = make("Frame", {Size = UDim2.new((S[key] - min) / (max - min), 0, 1, 0), BackgroundColor3 = Accent}, bar)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local dragging = false
    local function set(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * rel + 0.5)
        S[key] = v fill.Size = UDim2.new(rel, 0, 1, 0) val.Text = tostring(v)
    end
    bar.InputBegan:Connect(function(i) if isTouchOrMouse(i) then dragging = true set(i.Position.X) end end)
    table.insert(Connections, UIS.InputChanged:Connect(function(i) if dragging and isMove(i) then set(i.Position.X) end end))
    table.insert(Connections, UIS.InputEnded:Connect(function(i) if isTouchOrMouse(i) then dragging = false end end))
end

local function addCycle(page, text, key, options)
    local r = row(page)
    label(r, text)
    local b = make("TextButton", {Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -70, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(40, 40, 55), Text = S[key], Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false}, r)
    make("UICorner", {CornerRadius = UDim.new(0, 4)}, b)
    b.MouseButton1Click:Connect(function()
        local idx = table.find(options, S[key]) or 1
        S[key] = options[idx % #options + 1] b.Text = S[key]
    end)
end

local function addColors(page, text, key, colors)
    local r = row(page)
    label(r, text, UDim2.new(0, 70, 1, 0))
    for i, c in ipairs(colors) do
        local b = make("TextButton", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 80 + (i - 1) * 24, 0.5, -9),
            BackgroundColor3 = c, Text = "", AutoButtonColor = false}, r)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, b)
        b.MouseButton1Click:Connect(function() S[key] = c end)
    end
end

local function addButton(page, text, cb)
    local b = make("TextButton", {Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = Accent, Text = text,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = true}, page)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, b)
    b.MouseButton1Click:Connect(cb)
end

--// TABS
local pESP = addTab("ESP")
addToggle(pESP, "Enable ESP", "Enabled")
addToggle(pESP, "Box", "Box")
addToggle(pESP, "Box Fill", "Fill")
addToggle(pESP, "Name", "Name")
addToggle(pESP, "Health Bar", "Health")
addToggle(pESP, "Distance", "Distance")
addToggle(pESP, "Tracer", "Tracer")
addToggle(pESP, "Skeleton", "Skeleton")
addToggle(pESP, "Chams (Highlight)", "Chams")

local pSet = addTab("Settings")
addToggle(pSet, "Team Check", "TeamCheck")
addToggle(pSet, "Team Color", "TeamColor")
addSlider(pSet, "Max Distance", "MaxDistance", 100, 5000)
addSlider(pSet, "Text Size", "TextSize", 10, 24)
addSlider(pSet, "Thickness", "Thickness", 1, 5)
addCycle(pSet, "Tracer Origin", "TracerOrigin", {"Bottom", "Center", "Top"})
addColors(pSet, "ESP Color", "Color", {
    Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 255, 120), Color3.fromRGB(80, 160, 255),
    Color3.fromRGB(255, 220, 60), Color3.fromRGB(200, 90, 255), Color3.fromRGB(255, 255, 255),
})

local pMisc = addTab("Misc")
addButton(pMisc, "Unload Script", function()
    for _, c in ipairs(Connections) do c:Disconnect() end
    for plr in pairs(ESP) do removeESP(plr) end
    gui:Destroy()
end)
make("TextLabel", {Size = UDim2.new(1, -6, 0, 40), BackgroundTransparency = 1, TextWrapped = true,
    Text = "Toggle menu: tombol ☰ atau RightShift", Font = Enum.Font.Gotham, TextSize = 11,
    TextColor3 = Color3.fromRGB(150, 150, 170)}, pMisc)

selectTab("ESP")

--// Tombol buka/tutup (buat HP)
local toggleBtn = make("TextButton", {Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(10, 60),
    BackgroundColor3 = Accent, Text = "☰", Font = Enum.Font.GothamBold, TextSize = 18,
    TextColor3 = Color3.new(1, 1, 1)}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, toggleBtn)
toggleBtn.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)
table.insert(Connections, UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then main.Visible = not main.Visible end
end))

--// INIT
for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
table.insert(Connections, Players.PlayerAdded:Connect(createESP))
table.insert(Connections, Players.PlayerRemoving:Connect(removeESP))
table.insert(Connections, RunService.RenderStepped:Connect(function()
    Camera = workspace.CurrentCamera
    updateESP()
end))
