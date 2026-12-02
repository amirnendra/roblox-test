--[[
    DRAXX UI V2
    Theme: Black / Electric Blue
    Framework prototype
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CLEANUP
local old = PlayerGui:FindFirstChild("DRAXX_V2")
if old then old:Destroy() end

local Theme = {
    Background = Color3.fromRGB(12, 15, 22),
    Panel = Color3.fromRGB(18, 23, 34),
    Sidebar = Color3.fromRGB(15, 19, 29),
    Element = Color3.fromRGB(26, 34, 49),
    Blue = Color3.fromRGB(0, 145, 255),
    BlueDark = Color3.fromRGB(0, 85, 170),
    White = Color3.fromRGB(235, 242, 255),
    Muted = Color3.fromRGB(125, 145, 170),
    Red = Color3.fromRGB(235, 65, 75)
}

local Gui = Instance.new("ScreenGui")
Gui.Name = "DRAXX_V2"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- MAIN WINDOW
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(620, 410)
Main.Position = UDim2.new(0.5, -310, 0.5, -205)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.Parent = Gui

local function Corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = object
end

local function Outline(object, color)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = 1
    s.Parent = object
end

Corner(Main, 10)
Outline(Main, Theme.BlueDark)

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Theme.Panel
Header.BorderSizePixel = 0
Header.Parent = Main
Corner(Header, 10)

local Logo = Instance.new("TextLabel")
Logo.Position = UDim2.fromOffset(16, 0)
Logo.Size = UDim2.fromOffset(180, 48)
Logo.BackgroundTransparency = 1
Logo.Text = "DRAXX"
Logo.TextColor3 = Theme.Blue
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 21
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = Header

local Version = Instance.new("TextLabel")
Version.Position = UDim2.fromOffset(102, 2)
Version.Size = UDim2.fromOffset(90, 45)
Version.BackgroundTransparency = 1
Version.Text = "V2.0"
Version.TextColor3 = Theme.Muted
Version.Font = Enum.Font.Gotham
Version.TextSize = 10
Version.Parent = Header

-- WINDOW CONTROLS
local function WindowButton(symbol, position, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(32, 30)
    b.Position = position
    b.BackgroundColor3 = color
    b.Text = symbol
    b.TextColor3 = Theme.White
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.BorderSizePixel = 0
    b.Parent = Header
    Corner(b, 6)
    return b
end

local Close = WindowButton(
    "×", UDim2.new(1, -42, 0, 9), Theme.Red
)

local Minimize = WindowButton(
    "—", UDim2.new(1, -82, 0, 9), Theme.Element
)

-- SIDEBAR
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(0, 48)
Sidebar.Size = UDim2.new(0, 145, 1, -48)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local Content = Instance.new("ScrollingFrame")
Content.Position = UDim2.fromOffset(158, 62)
Content.Size = UDim2.new(1, -172, 1, -76)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Theme.Blue
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 10)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = Content

-- LABEL
local function AddLabel(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -8, 0, 32)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.White
    label.TextSize = 17
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Content
    return label
end

-- SECTION
local function AddSection(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -8, 0, 25)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Blue
    label.TextSize = 12
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Content
end

-- BUTTON
local function AddButton(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 36)
    b.BackgroundColor3 = Theme.Element
    b.Text = text
    b.TextColor3 = Theme.White
    b.TextSize = 12
    b.Font = Enum.Font.GothamMedium
    b.BorderSizePixel = 0
    b.Parent = Content
    Corner(b, 6)

    b.MouseButton1Click:Connect(callback or function() end)
    return b
end

-- TOGGLE
local function AddToggle(text, callback)
    local state = false

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 40)
    b.BackgroundColor3 = Theme.Element
    b.Text = ""
    b.BorderSizePixel = 0
    b.Parent = Content
    Corner(b, 6)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12, 0)
    label.Size = UDim2.new(1, -65, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.White
    label.TextSize = 12
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = b

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.fromOffset(34, 18)
    indicator.Position = UDim2.new(1, -46, 0.5, -9)
    indicator.BackgroundColor3 = Theme.Muted
    indicator.BorderSizePixel = 0
    indicator.Parent = b
    Corner(indicator, 20)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(12, 12)
    knob.Position = UDim2.fromOffset(3, 3)
    knob.BackgroundColor3 = Theme.White
    knob.BorderSizePixel = 0
    knob.Parent = indicator
    Corner(knob, 20)

    b.MouseButton1Click:Connect(function()
        state = not state

        indicator.BackgroundColor3 =
            state and Theme.Blue or Theme.Muted

        knob.Position = state
            and UDim2.new(1, -15, 0, 3)
            or UDim2.fromOffset(3, 3)

        if callback then callback(state) end
    end)

    return b
end

-- PAGE SYSTEM
local Pages = {"Home", "Visual", "NPC ESP", "Player", "Settings"}

local function Clear()
    for _, v in ipairs(Content:GetChildren()) do
        if not v:IsA("UIListLayout") then
            v:Destroy()
        end
    end
end

local function ShowPage(page)
    Clear()

    if page == "Home" then
        AddLabel("Dashboard")
        AddSection("GENERAL INFORMATION")
        AddButton("DRAXX UI V2")
        AddButton("Framework Status: Loaded")

    elseif page == "Visual" then
        AddLabel("Visual Settings")
        AddSection("DISPLAY")
        AddToggle("Enable Visual Effects")
        AddToggle("Blue Accent Theme")

    elseif page == "NPC ESP" then
        AddLabel("NPC ESP")
        AddSection("NPC VISUALIZATION")
        AddToggle("NPC Highlight", function(enabled)
            print("NPC Highlight:", enabled)
        end)
        AddToggle("NPC Name Display", function(enabled)
            print("NPC Name:", enabled)
        end)
        AddToggle("NPC Distance Display", function(enabled)
            print("NPC Distance:", enabled)
        end)

    elseif page == "Player" then
        AddLabel("Player Settings")
        AddSection("CHARACTER")
        AddToggle("Custom UI Effects")

    elseif page == "Settings" then
        AddLabel("Settings")
        AddSection("INTERFACE")
        AddButton("DRAXX V2.0")
        AddButton("Black / Electric Blue")
    end
end

for i, page in ipairs(Pages) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 38)
    b.Position = UDim2.fromOffset(8, 12 + (i - 1) * 45)
    b.BackgroundColor3 = Theme.Element
    b.Text = "   " .. page
    b.TextColor3 = Theme.White
    b.TextSize = 12
    b.Font = Enum.Font.GothamMedium
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.BorderSizePixel = 0
    b.Parent = Sidebar
    Corner(b, 6)

    b.MouseButton1Click:Connect(function()
        ShowPage(page)
    end)
end

-- MINIMIZE / RESTORE
local minimized = false

Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    Sidebar.Visible = not minimized
    Content.Visible = not minimized

    Main.Size = minimized
        and UDim2.fromOffset(620, 48)
        or UDim2.fromOffset(620, 410)
end)

-- CLOSE CONFIRMATION
local Confirm = Instance.new("Frame")
Confirm.Size = UDim2.fromOffset(280, 135)
Confirm.Position = UDim2.new(0.5, -140, 0.5, -67)
Confirm.BackgroundColor3 = Theme.Panel
Confirm.BorderSizePixel = 0
Confirm.Visible = false
Confirm.ZIndex = 10
Confirm.Parent = Main
Corner(Confirm, 9)
Outline(Confirm, Theme.Blue)

local Message = Instance.new("TextLabel")
Message.Size = UDim2.new(1, -20, 0, 55)
Message.Position = UDim2.fromOffset(10, 8)
Message.BackgroundTransparency = 1
Message.Text = "Close DRAXX UI?\nAre you sure you want to exit?"
Message.TextColor3 = Theme.White
Message.TextSize = 13
Message.Font = Enum.Font.GothamMedium
Message.Parent = Confirm
Message.ZIndex = 11

local function ConfirmButton(text, x, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(115, 32)
    b.Position = UDim2.fromOffset(x, 85)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Theme.White
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.BorderSizePixel = 0
    b.Parent = Confirm
    b.ZIndex = 11
    Corner(b, 6)
    return b
end

local Yes = ConfirmButton("CONFIRM", 15, Theme.Red)
local No = ConfirmButton("CANCEL", 150, Theme.Element)

Close.MouseButton1Click:Connect(function()
    Confirm.Visible = true
end)

No.MouseButton1Click:Connect(function()
    Confirm.Visible = false
end)

Yes.MouseButton1Click:Connect(function()
    Gui:Destroy()
end)

-- DRAG SUPPORT (MOUSE + TOUCH)
local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

ShowPage("Home")
Gui.Parent = PlayerGui

print("DRAXX V2 Loaded")
