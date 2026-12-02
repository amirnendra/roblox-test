--[[
    DRAXX V3.1 | COMPACT IMGUI
    Black / Electric Blue
    Roblox Studio Developer Debug Tool

    FEATURES:
    - Player Debug Highlight
    - NPC Debug Highlight
    - Name Labels
    - Distance (studs)
    - Automatic refresh
    - Minimize / Restore
    - Drag UI
    - Close confirmation

    STUDIO ONLY
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

if not RunService:IsStudio() then
    warn("DRAXX: Studio debug build only.")
    return
end

local old = PG:FindFirstChild("DRAXX_V3")
if old then
    old:Destroy()
end

--==================================================
-- THEME
--==================================================

local T = {
    bg = Color3.fromRGB(12, 15, 22),
    panel = Color3.fromRGB(19, 24, 34),
    item = Color3.fromRGB(27, 34, 47),

    blue = Color3.fromRGB(0, 145, 255),
    npc = Color3.fromRGB(255, 170, 65),

    text = Color3.fromRGB(225, 235, 250),
    muted = Color3.fromRGB(120, 140, 165),
    red = Color3.fromRGB(220, 65, 75),
}

--==================================================
-- GUI ROOT
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "DRAXX_V3"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = PG

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function stroke(obj, color)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = 1
    s.Parent = obj
end

local function label(parent, text, size, color, font)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextSize = size
    l.TextColor3 = color
    l.Font = font or Enum.Font.Gotham
    l.Parent = parent
    return l
end

--==================================================
-- MAIN WINDOW
--==================================================

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(390, 310)
main.Position = UDim2.new(0.5, -195, 0.5, -155)
main.BackgroundColor3 = T.bg
main.BorderSizePixel = 0
main.Parent = gui

corner(main, 7)
stroke(main, T.blue)

-- HEADER

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = T.panel
header.BorderSizePixel = 0
header.Parent = main

corner(header, 7)

local title = label(
    header,
    "DRAXX",
    17,
    T.blue,
    Enum.Font.GothamBlack
)

title.Position = UDim2.fromOffset(12, 0)
title.Size = UDim2.fromOffset(85, 38)
title.TextXAlignment = Enum.TextXAlignment.Left

local version = label(
    header,
    "V3.1",
    9,
    T.muted
)

version.Position = UDim2.fromOffset(85, 0)
version.Size = UDim2.fromOffset(35, 38)

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 26)
minimize.Position = UDim2.new(1, -68, 0, 6)
minimize.Text = "—"
minimize.TextColor3 = T.text
minimize.BackgroundColor3 = T.item
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 15
minimize.BorderSizePixel = 0
minimize.Parent = header

corner(minimize, 4)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 26)
close.Position = UDim2.new(1, -34, 0, 6)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = T.red
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.BorderSizePixel = 0
close.Parent = header

corner(close, 4)

--==================================================
-- SIDEBAR / CONTENT
--==================================================

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(0, 38)
sidebar.Size = UDim2.new(0, 105, 1, -38)
sidebar.BackgroundColor3 = T.panel
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(115, 48)
content.Size = UDim2.new(1, -125, 1, -58)
content.BackgroundTransparency = 1
content.Parent = main

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 7)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = content

local function clear()
    for _, v in ipairs(content:GetChildren()) do
        if not v:IsA("UIListLayout") then
            v:Destroy()
        end
    end
end

local function section(text)
    local l = label(
        content,
        text,
        11,
        T.blue,
        Enum.Font.GothamBold
    )

    l.Size = UDim2.new(1, 0, 0, 23)
    l.TextXAlignment = Enum.TextXAlignment.Left
end

local function info(text)
    local l = label(content, text, 11, T.muted)

    l.Size = UDim2.new(1, 0, 0, 25)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
end

--==================================================
-- DEBUG SETTINGS
--==================================================

local settings = {
    playerESP = false,
    npcESP = false,
    showName = false,
    showDistance = false,
}

local visuals = {}

--==================================================
-- ESP HELPERS
--==================================================

local function getRoot(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Head")
        or model.PrimaryPart
end

local function getLocalRoot()
    local character = LP.Character

    if not character then
        return nil
    end

    return character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Head")
end

local function getPlayer(model)
    return Players:GetPlayerFromCharacter(model)
end

local function isValidModel(model)
    return model
        and model:IsA("Model")
        and model:IsDescendantOf(Workspace)
        and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function removeVisual(model)
    local data = visuals[model]

    if not data then
        return
    end

    if data.highlight then
        data.highlight:Destroy()
    end

    if data.billboard then
        data.billboard:Destroy()
    end

    visuals[model] = nil
end

local function createBillboard(model, data)
    local root = getRoot(model)

    if not root then
        return
    end

    if data.billboard then
        data.billboard:Destroy()
    end

    local bb = Instance.new("BillboardGui")
    bb.Name = "DRAXX_DebugInfo"
    bb.Adornee = root
    bb.Size = UDim2.fromOffset(180, 28)
    bb.StudsOffset = Vector3.new(0, 2.8, 0)
    bb.AlwaysOnTop = true
    bb.Parent = PG

    local txt = Instance.new("TextLabel")
    txt.Name = "Info"
    txt.Size = UDim2.fromScale(1, 1)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = T.text
    txt.TextStrokeTransparency = 0
    txt.TextSize = 11
    txt.Font = Enum.Font.GothamBold
    txt.Parent = bb

    data.billboard = bb
    data.textLabel = txt
end

local function updateBillboard(model, data)
    if not data.billboard or not data.textLabel then
        return
    end

    local root = getRoot(model)

    if not root then
        return
    end

    if data.billboard.Adornee ~= root then
        data.billboard.Adornee = root
    end

    local parts = {}

    if settings.showName then
        table.insert(parts, data.displayName)
    end

    if settings.showDistance then
        local localRoot = getLocalRoot()

        if localRoot then
            local distance = math.floor(
                (root.Position - localRoot.Position).Magnitude
            )

            table.insert(parts, "[" .. distance .. " studs]")
        end
    end

    data.textLabel.Text = table.concat(parts, " ")
end

--==================================================
-- APPLY DEBUG VISUALS
--==================================================

local function applyVisual(model, kind, player)
    if not isValidModel(model) then
        return
    end

    local enabled =
        (kind == "Player" and settings.playerESP)
        or (kind == "NPC" and settings.npcESP)

    if not enabled then
        removeVisual(model)
        return
    end

    local data = visuals[model]

    if not data then
        data = {}
        visuals[model] = data
    end

    if kind == "Player" and player then
        data.displayName =
            player.DisplayName .. " (@" .. player.Name .. ")"
    else
        data.displayName = model.Name
    end

    data.kind = kind

    if not data.highlight then
        local h = Instance.new("Highlight")

        h.Name = "DRAXX_DebugHighlight"
        h.Adornee = model
        h.FillTransparency = 0.78
        h.OutlineTransparency = 0

        h.Parent = Workspace

        data.highlight = h
    end

    data.highlight.FillColor =
        kind == "Player" and T.blue or T.npc

    data.highlight.OutlineColor =
        kind == "Player" and Color3.new(1, 1, 1) or T.npc

    if settings.showName or settings.showDistance then
        if not data.billboard then
            createBillboard(model, data)
        end

        updateBillboard(model, data)
    elseif data.billboard then
        data.billboard:Destroy()
        data.billboard = nil
        data.textLabel = nil
    end
end

--==================================================
-- REFRESH DETECTION
--==================================================

local function refreshAll()
    local seen = {}

    -- PLAYER DETECTION
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character

        if character then
            seen[character] = true

            if player ~= LP then
                applyVisual(character, "Player", player)
            else
                removeVisual(character)
            end
        end
    end

    -- NPC DETECTION
    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("Model")
            and object:FindFirstChildOfClass("Humanoid")
        then
            local player = getPlayer(object)

            if not player and object ~= LP.Character then
                seen[object] = true
                applyVisual(object, "NPC")
            end
        end
    end

    -- REMOVE MODELS THAT NO LONGER EXIST
    for model in pairs(visuals) do
        if not seen[model] then
            removeVisual(model)
        end
    end
end

--==================================================
-- AUTO REFRESH
--==================================================

local refreshQueued = false

local function scheduleRefresh()
    if refreshQueued then
        return
    end

    refreshQueued = true

    task.delay(0.25, function()
        refreshQueued = false

        if gui.Parent then
            refreshAll()
        end
    end)
end

Workspace.DescendantAdded:Connect(function()
    scheduleRefresh()
end)

Workspace.DescendantRemoving:Connect(function()
    scheduleRefresh()
end)

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(scheduleRefresh)
    scheduleRefresh()
end)

Players.PlayerRemoving:Connect(scheduleRefresh)

for _, player in ipairs(Players:GetPlayers()) do
    player.CharacterAdded:Connect(scheduleRefresh)
end

LP.CharacterAdded:Connect(scheduleRefresh)

-- Periodic fallback refresh
task.spawn(function()
    while gui.Parent do
        task.wait(2)
        refreshAll()
    end
end)

-- Update distance labels
local updateAccumulator = 0

local updateConnection

updateConnection = RunService.Heartbeat:Connect(function(dt)
    updateAccumulator += dt

    if updateAccumulator < 0.2 then
        return
    end

    updateAccumulator = 0

    for model, data in pairs(visuals) do
        if model.Parent then
            updateBillboard(model, data)
        else
            removeVisual(model)
        end
    end
end)

--==================================================
-- TOGGLE UI
--==================================================

local function toggle(text, initialState, callback)
    local state = initialState or false

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 32)
    b.BackgroundColor3 = T.item
    b.BorderSizePixel = 0
    b.Text = ""
    b.Parent = content

    corner(b, 4)

    local l = label(b, text, 11, T.text)
    l.Position = UDim2.fromOffset(9, 0)
    l.Size = UDim2.new(1, -60, 1, 0)
    l.TextXAlignment = Enum.TextXAlignment.Left

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.fromOffset(27, 14)
    indicator.Position = UDim2.new(1, -37, 0.5, -7)
    indicator.BackgroundColor3 = state and T.blue or T.muted
    indicator.BorderSizePixel = 0
    indicator.Parent = b

    corner(indicator, 20)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(10, 10)
    dot.Position = state
        and UDim2.new(1, -12, 0, 2)
        or UDim2.fromOffset(2, 2)

    dot.BackgroundColor3 = T.text
    dot.BorderSizePixel = 0
    dot.Parent = indicator

    corner(dot, 20)

    b.MouseButton1Click:Connect(function()
        state = not state

        indicator.BackgroundColor3 =
            state and T.blue or T.muted

        dot.Position = state
            and UDim2.new(1, -12, 0, 2)
            or UDim2.fromOffset(2, 2)

        callback(state)
    end)
end

--==================================================
-- PAGES
--==================================================

local currentPage = "Home"

local function showPage(page)
    currentPage = page
    clear()

    if page == "Home" then
        section("GAME INFORMATION")

        info("Experience: " .. game.Name)
        info("Place ID: " .. tostring(game.PlaceId))
        info("Job ID: " .. tostring(game.JobId))

        section("DRAXX STATUS")

        info("Version: 3.1")
        info("Environment: Roblox Studio")
        info("Interface: Active")

    elseif page == "Visual" then
        section("PLAYER DEBUG")

        toggle(
            "Player Highlight",
            settings.playerESP,
            function(v)
                settings.playerESP = v
                refreshAll()
            end
        )

        section("NPC DEBUG")

        toggle(
            "NPC Highlight",
            settings.npcESP,
            function(v)
                settings.npcESP = v
                refreshAll()
            end
        )

        section("LABEL SETTINGS")

        toggle(
            "Show Name",
            settings.showName,
            function(v)
                settings.showName = v
                refreshAll()
            end
        )

        toggle(
            "Show Distance",
            settings.showDistance,
            function(v)
                settings.showDistance = v
                refreshAll()
            end
        )

        info("Distance unit: studs")

    elseif page == "Player" then
        section("LOCAL PLAYER")

        info("Name: " .. LP.Name)
        info("Display Name: " .. LP.DisplayName)
        info("User ID: " .. tostring(LP.UserId))

        local count = #Players:GetPlayers()

        section("SERVER INFORMATION")

        info("Players in server: " .. tostring(count))
        info("Character loaded: " .. tostring(LP.Character ~= nil))

    elseif page == "Settings" then
        section("INTERFACE SETTINGS")

        info("DRAXX V3.1")
        info("Theme: Black / Electric Blue")
        info("Build: Developer Edition")
        info("Environment: Studio only")
    end
end

--==================================================
-- SIDEBAR BUTTONS
--==================================================

local pages = {
    "Home",
    "Visual",
    "Player",
    "Settings",
}

for i, page in ipairs(pages) do
    local b = Instance.new("TextButton")

    b.Size = UDim2.new(1, -12, 0, 32)
    b.Position = UDim2.fromOffset(6, 10 + (i - 1) * 38)
    b.BackgroundColor3 = T.item
    b.Text = page
    b.TextColor3 = T.text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.BorderSizePixel = 0
    b.Parent = sidebar

    corner(b, 4)

    b.MouseButton1Click:Connect(function()
        showPage(page)
    end)
end

--==================================================
-- MINIMIZE / RESTORE
--==================================================

local mini = Instance.new("TextButton")

mini.Size = UDim2.fromOffset(72, 32)
mini.Position = UDim2.new(0, 15, 0.5, -16)
mini.BackgroundColor3 = T.bg
mini.Text = "DRAXX"
mini.TextColor3 = T.blue
mini.Font = Enum.Font.GothamBlack
mini.TextSize = 13
mini.Visible = false
mini.Parent = gui

corner(mini, 6)
stroke(mini, T.blue)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    mini.Visible = true
end)

mini.MouseButton1Click:Connect(function()
    mini.Visible = false
    main.Visible = true
end)

--==================================================
-- CLOSE CONFIRMATION
--==================================================

local confirm = Instance.new("Frame")

confirm.Size = UDim2.fromOffset(235, 110)
confirm.Position = UDim2.new(0.5, -117, 0.5, -55)
confirm.BackgroundColor3 = T.panel
confirm.BorderSizePixel = 0
confirm.Visible = false
confirm.ZIndex = 10
confirm.Parent = main

corner(confirm, 7)
stroke(confirm, T.blue)

local msg = label(
    confirm,
    "Close DRAXX?",
    13,
    T.text,
    Enum.Font.GothamBold
)

msg.Position = UDim2.fromOffset(10, 10)
msg.Size = UDim2.new(1, -20, 0, 35)
msg.ZIndex = 11

local function confirmButton(text, x, color)
    local b = Instance.new("TextButton")

    b.Size = UDim2.fromOffset(95, 28)
    b.Position = UDim2.fromOffset(x, 65)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = T.text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.BorderSizePixel = 0
    b.ZIndex = 11
    b.Parent = confirm

    corner(b, 4)

    return b
end

local yes = confirmButton("CONFIRM", 15, T.red)
local no = confirmButton("CANCEL", 125, T.item)

close.MouseButton1Click:Connect(function()
    confirm.Visible = true
end)

no.MouseButton1Click:Connect(function()
    confirm.Visible = false
end)

yes.MouseButton1Click:Connect(function()
    if updateConnection then
        updateConnection:Disconnect()
    end

    for model in pairs(visuals) do
        removeVisual(model)
    end

    gui:Destroy()
end)

--==================================================
-- DRAG SUPPORT
--==================================================

local dragging = false
local dragStart
local startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
    then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
    then
        dragging = false
    end
end)

--==================================================
-- INITIALIZE
--==================================================

showPage("Home")
refreshAll()

print("DRAXX V3.1 Developer Edition loaded")
