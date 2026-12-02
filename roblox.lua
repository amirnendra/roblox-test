
--[[
    DRAXX ESP | TEAM DETECTION
    Roblox Studio - LocalScript
    Dark / Electric Blue UI

    FEATURES:
    - Single ESP ON/OFF
    - Different Team Detection
    - Player Highlight
    - Name ESP
    - Distance ESP
    - Draggable UI
    - Home / Visual / Player / Settings
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")


local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local ESPEnabled = false
local ESPObjects = {}

local BLUE = Color3.fromRGB(40, 145, 255)
local DARK = Color3.fromRGB(19, 20, 25)
local PANEL = Color3.fromRGB(25, 26, 32)

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DRAXX_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(520, 340)
Main.Position = UDim2.new(0.5, -260, 0.5, -170)
Main.BackgroundColor3 = DARK
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(48, 50, 60)
Stroke.Parent = Main

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = PANEL
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 10)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.fromOffset(15, 0)
Title.BackgroundTransparency = 1
Title.Text = "DRAXX"
Title.TextColor3 = Color3.fromRGB(235, 235, 245)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- SIDEBAR
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(0, 45)
Sidebar.Size = UDim2.new(0, 125, 1, -45)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 23, 29)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(140, 60)
Content.Size = UDim2.new(1, -155, 1, -75)
Content.BackgroundTransparency = 1
Content.Parent = Main

local ContentTitle = Instance.new("TextLabel")
ContentTitle.Size = UDim2.new(1, 0, 0, 30)
ContentTitle.BackgroundTransparency = 1
ContentTitle.TextColor3 = Color3.new(1, 1, 1)
ContentTitle.TextSize = 17
ContentTitle.Font = Enum.Font.GothamBold
ContentTitle.TextXAlignment = Enum.TextXAlignment.Left
ContentTitle.Parent = Content

-- UI HELPERS
local function MakeLabel(parent, text, position)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 28)
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(190, 195, 210)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function MakeButton(parent, text, position, size)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(32, 34, 42)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(225, 230, 240)
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.BorderSizePixel = 0
    button.AutoButtonColor = true
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    return button
end

-- ESP SYSTEM
local function RemoveESP(player)
    local data = ESPObjects[player]

    if data then
        if data.Highlight then
            data.Highlight:Destroy()
        end

        if data.Billboard then
            data.Billboard:Destroy()
        end

        ESPObjects[player] = nil
    end
end

local function IsDifferentTeam(player)
    if not player.Team or not LocalPlayer.Team then
        return false
    end

    return player.Team ~= LocalPlayer.Team
end

local function CreateESP(player)
    if player == LocalPlayer then return end
    if not ESPEnabled then return end
    if not IsDifferentTeam(player) then return end

    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local head = character:FindFirstChild("Head")

    if not humanoid or not head then return end

    RemoveESP(player)

    local highlight = Instance.new("Highlight")
    highlight.Name = "DRAXX_Highlight"
    highlight.Adornee = character
    highlight.FillColor = BLUE
    highlight.OutlineColor = Color3.fromRGB(220, 240, 255)
    highlight.FillTransparency = 0.55
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    highlight.Parent = character

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "DRAXX_PlayerInfo"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(160, 40)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = false
    billboard.Parent = character

    local info = Instance.new("TextLabel")
    info.Size = UDim2.fromScale(1, 1)
    info.BackgroundTransparency = 1
    info.TextColor3 = Color3.fromRGB(220, 240, 255)
    info.TextStrokeTransparency = 0.35
    info.TextSize = 12
    info.Font = Enum.Font.GothamBold
    info.Parent = billboard

    ESPObjects[player] = {
        Highlight = highlight,
        Billboard = billboard,
        Label = info
    }
end

local function RefreshESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if ESPEnabled and IsDifferentTeam(player) then
                CreateESP(player)
            else
                RemoveESP(player)
            end
        end
    end
end

local function SetESP(state)
    ESPEnabled = state

    if not ESPEnabled then
        for player in pairs(ESPObjects) do
            RemoveESP(player)
        end
    else
        RefreshESP()
    end
end

-- PLAYER EVENTS
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(1)
        if ESPEnabled then
            CreateESP(player)
        end
    end)

    player:GetPropertyChangedSignal("Team"):Connect(function()
        if ESPEnabled then
            RefreshESP()
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)
end)

LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
    if ESPEnabled then
        RefreshESP()
    end
end)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            task.wait(1)
            if ESPEnabled then
                CreateESP(player)
            end
        end)
    end
end

-- DISTANCE UPDATE
RunService.Heartbeat:Connect(function()
    if not ESPEnabled then return end

    local myCharacter = LocalPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")

    if not myRoot then return end

    for player, data in pairs(ESPObjects) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root and data.Label then
            local distance = (myRoot.Position - root.Position).Magnitude
            data.Label.Text = player.DisplayName ..
                "  [" .. math.floor(distance) .. " studs]"
        end
    end
end)

-- CONTENT
local function ClearContent()
    for _, v in ipairs(Content:GetChildren()) do
        if v ~= ContentTitle then
            v:Destroy()
        end
    end
end

local function ShowPage(name)
    ClearContent()
    ContentTitle.Text = name

    if name == "Home" then
        MakeLabel(Content,
            "Welcome to DRAXX.",
            UDim2.fromOffset(0, 45))

        MakeLabel(Content,
            "Team-based player visualization.",
            UDim2.fromOffset(0, 75))

        MakeLabel(Content,
            "Designed for Roblox Studio debugging.",
            UDim2.fromOffset(0, 105))

    elseif name == "Visual" then
        MakeLabel(Content,
            "PLAYER ESP",
            UDim2.fromOffset(0, 42))

        local toggle = MakeButton(
            Content,
            ESPEnabled and "ESP : ON" or "ESP : OFF",
            UDim2.fromOffset(0, 80),
            UDim2.fromOffset(150, 38)
        )

        toggle.TextColor3 = ESPEnabled
            and Color3.fromRGB(100, 220, 150)
            or Color3.fromRGB(230, 120, 120)

        toggle.MouseButton1Click:Connect(function()
            SetESP(not ESPEnabled)

            toggle.Text = ESPEnabled and "ESP : ON" or "ESP : OFF"
            toggle.TextColor3 = ESPEnabled
                and Color3.fromRGB(100, 220, 150)
                or Color3.fromRGB(230, 120, 120)
        end)

        MakeLabel(Content,
            "Automatically detects different teams.",
            UDim2.fromOffset(0, 130))

        MakeLabel(Content,
            "Highlight + Name + Distance",
            UDim2.fromOffset(0, 160))

        MakeLabel(Content,
            "One button controls all ESP features.",
            UDim2.fromOffset(0, 190))

    elseif name == "Player" then
        MakeLabel(Content,
            "LOCAL PLAYER",
            UDim2.fromOffset(0, 45))

        MakeLabel(Content,
            "Name: " .. LocalPlayer.DisplayName,
            UDim2.fromOffset(0, 80))

        MakeLabel(Content,
            "Team: " .. (LocalPlayer.Team and LocalPlayer.Team.Name or "No Team"),
            UDim2.fromOffset(0, 110))

    elseif name == "Settings" then
        MakeLabel(Content,
            "DRAXX SETTINGS",
            UDim2.fromOffset(0, 45))

        MakeLabel(Content,
            "UI: Dark / Electric Blue",
            UDim2.fromOffset(0, 80))

        MakeLabel(Content,
            "Environment: Roblox Studio",
            UDim2.fromOffset(0, 110))
    end
end

-- TABS
local Tabs = {"Home", "Visual", "Player", "Settings"}

for i, name in ipairs(Tabs) do
    local button = MakeButton(
        Sidebar,
        name,
        UDim2.fromOffset(8, 12 + (i - 1) * 43),
        UDim2.new(1, -16, 0, 36)
    )

    button.MouseButton1Click:Connect(function()
        ShowPage(name)
    end)
end

-- DRAG SUPPORT
local dragging = false
local dragStart
local startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- START
ShowPage("Home")
ScreenGui.Parent = PlayerGui

print("DRAXX ESP loaded successfully.")
