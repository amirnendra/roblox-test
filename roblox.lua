
-- DRAXX UI | ImGui Inspired
-- Roblox Luau UI Framework
-- LocalScript / Executor-compatible UI prototype

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DRAXX_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(520, 340)
Main.Position = UDim2.new(0.5, -260, 0.5, -170)
Main.BackgroundColor3 = Color3.fromRGB(19, 20, 25)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(48, 50, 60)
Stroke.Thickness = 1
Stroke.Parent = Main

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(25, 26, 32)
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

local Tabs = {"Home", "Visual", "Player", "Settings"}

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(140, 60)
Content.Size = UDim2.new(1, -155, 1, -75)
Content.BackgroundTransparency = 1
Content.Parent = Main

local ContentTitle = Instance.new("TextLabel")
ContentTitle.Size = UDim2.new(1, 0, 0, 30)
ContentTitle.BackgroundTransparency = 1
ContentTitle.Text = "Home"
ContentTitle.TextColor3 = Color3.new(1, 1, 1)
ContentTitle.TextSize = 17
ContentTitle.Font = Enum.Font.GothamBold
ContentTitle.TextXAlignment = Enum.TextXAlignment.Left
ContentTitle.Parent = Content

local function ClearContent()
    for _, v in ipairs(Content:GetChildren()) do
        if v ~= ContentTitle then
            v:Destroy()
        end
    end
end

local function CreateTab(name, index)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -16, 0, 36)
    Button.Position = UDim2.fromOffset(8, 12 + (index - 1) * 43)
    Button.BackgroundColor3 = Color3.fromRGB(32, 34, 42)
    Button.Text = name
    Button.TextColor3 = Color3.fromRGB(210, 210, 220)
    Button.TextSize = 12
    Button.Font = Enum.Font.GothamMedium
    Button.BorderSizePixel = 0
    Button.Parent = Sidebar

    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 6)
    C.Parent = Button

    Button.MouseButton1Click:Connect(function()
        ClearContent()
        ContentTitle.Text = name
    end)
end

for i, name in ipairs(Tabs) do
    CreateTab(name, i)
end

-- DRAG SUPPORT
local dragging = false
local dragStart, startPos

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

ScreenGui.Parent = PlayerGui
