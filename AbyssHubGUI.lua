--[[
    Abyss Hub GUI - Reconstructed from Event Logs
    Decompiled & Reconstructed by Claude
    Target Game: Roblox (likely "Balloon" game based on feature context)
    
    Features:
      - Draggable main frame
      - "INSTA RESET" button (advanced reset logic)
      - Minimize ("-") button
      - Discord watermark on top of head
--]]

-- ─────────────────────────────────────────────
--  SERVICES
-- ─────────────────────────────────────────────
local Players         = game:GetService("Players")
local TweenService    = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService      = game:GetService("RunService")
local CoreGui         = game:GetService("CoreGui")
local Workspace       = game:GetService("Workspace")

local LocalPlayer  = Players.LocalPlayer

-- ─────────────────────────────────────────────
--  CONSTANTS / THEME (ORANGE + BLACK)
-- ─────────────────────────────────────────────
local ACCENT      = Color3.fromRGB(255, 140, 0)              -- Vibrant Orange
local ACCENT_SOFT = Color3.fromRGB(255, 180, 60)             -- Soft Orange
local BG_DARK     = Color3.new(0, 0, 0)                      -- Pure Black
local BG_PANEL    = Color3.fromRGB(20, 20, 20)               -- Dark Gray-Black
local BG_ITEM     = Color3.fromRGB(30, 30, 30)               -- Slightly Lighter Black
local TOGGLE_OFF  = Color3.fromRGB(50, 50, 50)               -- Dark Gray
local TEXT_DIM    = Color3.fromRGB(220, 220, 220)            -- Light Gray
local TEXT_OFF    = Color3.fromRGB(180, 180, 180)            -- Dim Gray

local TWEEN_INFO_FAST   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_INFO_PANEL  = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- ─────────────────────────────────────────────
--  DESTROY OLD GUI (prevent duplicates)
-- ─────────────────────────────────────────────
local existingGui = CoreGui:FindFirstChild("AbyssHubGui")
if existingGui then existingGui:Destroy() end

-- ─────────────────────────────────────────────
--  ROOT SCREENGUI
-- ─────────────────────────────────────────────
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name             = "AbyssHubGui"
ScreenGui.ResetOnSpawn     = false
ScreenGui.IgnoreGuiInset   = true
ScreenGui.DisplayOrder     = 999
ScreenGui.Parent           = CoreGui

-- ─────────────────────────────────────────────
--  HELPER FUNCTIONS FOR INSTA RESET
-- ─────────────────────────────────────────────
local function getCharacter()
    return LocalPlayer.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChild("Humanoid")
end

local function getRootPart()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function instantReset()
    local char = getCharacter()
    local humanoid = getHumanoid()
    local rootPart = getRootPart()

    if humanoid then
        humanoid.WalkSpeed = 16
    end
    if rootPart then
        rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    end

    local carpet = char and char:FindFirstChild("Flying Carpet")
    if carpet then
        carpet:Destroy()
    end

    local camera = Workspace.CurrentCamera
    camera.CameraType = Enum.CameraType.Scriptable
    camera.CFrame = camera.CFrame

    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if humanoid then
        humanoid.Health = 0
    end
    if rootPart then
        rootPart.Velocity = Vector3.new(0, 0, 0)
        rootPart.CFrame = CFrame.new(0, 999999, 0)
    end
    if char then
        char:BreakJoints()
    end

    LocalPlayer.CharacterAdded:Connect(function(newChar)
        task.wait(0.1)
        local newHumanoid = newChar:WaitForChild("Humanoid")
        local currentCamera = Workspace.CurrentCamera
        currentCamera.CameraSubject = newHumanoid
        currentCamera.CameraType = Enum.CameraType.Custom
    end)
end

-- ─────────────────────────────────────────────
--  MAIN FRAME
-- ─────────────────────────────────────────────
local MainFrame = Instance.new("Frame")
MainFrame.Name                = "Frame"
MainFrame.Size                = UDim2.new(0, 230, 0, 110)
MainFrame.Position            = UDim2.new(0.5, -115, 0.75, -75)
MainFrame.BackgroundColor3    = BG_DARK
MainFrame.BorderSizePixel     = 0
MainFrame.ClipsDescendants    = true
MainFrame.Parent              = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color        = ACCENT
MainStroke.Transparency = 0.65
MainStroke.Thickness    = 1
MainStroke.Parent       = MainFrame

-- ─────────────────────────────────────────────
--  TITLE LABEL  "ABYSS HUB"
-- ─────────────────────────────────────────────
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name                = "TitleLabel"
TitleLabel.Size                = UDim2.new(0, 110, 0, 26)
TitleLabel.Position            = UDim2.new(0, 16, 0, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text                = "ABYSS HUB"
TitleLabel.Font                = Enum.Font.Gotham
TitleLabel.TextSize            = 20
TitleLabel.TextColor3          = ACCENT
TitleLabel.TextXAlignment      = Enum.TextXAlignment.Left
TitleLabel.Parent              = MainFrame

-- ─────────────────────────────────────────────
--  MINIMIZE BUTTON  "-"
-- ─────────────────────────────────────────────
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name                 = "MinimizeButton"
MinimizeButton.Size                 = UDim2.new(0, 26, 0, 26)
MinimizeButton.Position             = UDim2.new(1, -34, 0, 8)
MinimizeButton.BackgroundTransparency = 1
MinimizeButton.Text                 = "-"
MinimizeButton.Font                 = Enum.Font.GothamMedium
MinimizeButton.TextSize             = 24
MinimizeButton.TextColor3           = ACCENT
MinimizeButton.Parent               = MainFrame

-- ─────────────────────────────────────────────
--  SLIDE PANEL (for animation, child of MainFrame)
-- ─────────────────────────────────────────────
local SlidePanel = Instance.new("Frame")
SlidePanel.Name              = "SlidePanel"
SlidePanel.Size              = UDim2.new(0.4, 0, 1, 0)
SlidePanel.Position          = UDim2.new(-0.4, 0, 0, 0)
SlidePanel.BackgroundColor3  = ACCENT_SOFT
SlidePanel.BorderSizePixel   = 0
SlidePanel.ZIndex            = 0
SlidePanel.Parent            = MainFrame

-- ─────────────────────────────────────────────
--  INSTA RESET  SECTION
-- ─────────────────────────────────────────────
local ResetFrame = Instance.new("Frame")
ResetFrame.Name                   = "ResetFrame"
ResetFrame.Size                   = UDim2.new(0, 198, 0, 52)
ResetFrame.Position               = UDim2.new(0.5, -99, 0, 48)
ResetFrame.BackgroundColor3       = BG_DARK
ResetFrame.BackgroundTransparency = 0.8
ResetFrame.BorderSizePixel        = 0
ResetFrame.Parent                 = MainFrame

local ResetFrameCorner = Instance.new("UICorner")
ResetFrameCorner.CornerRadius = UDim.new(0, 10)
ResetFrameCorner.Parent = ResetFrame

local InstaResetButton = Instance.new("TextButton")
InstaResetButton.Name               = "InstaResetButton"
InstaResetButton.Size               = UDim2.new(0, 190, 0, 46)
InstaResetButton.Position           = UDim2.new(0.5, -95, 0, 51)
InstaResetButton.BackgroundColor3   = BG_DARK
InstaResetButton.BorderSizePixel    = 0
InstaResetButton.Text               = "INSTA RESET"
InstaResetButton.Font               = Enum.Font.GothamMedium
InstaResetButton.TextSize           = 15
InstaResetButton.TextColor3         = ACCENT
InstaResetButton.AutoButtonColor    = false
InstaResetButton.Parent             = MainFrame

local InstaResetCorner = Instance.new("UICorner")
InstaResetCorner.CornerRadius = UDim.new(0, 8)
InstaResetCorner.Parent = InstaResetButton

-- ─────────────────────────────────────────────
--  DISCORD WATERMARK (on top of head)
-- ─────────────────────────────────────────────
local DiscordBillboard = Instance.new("BillboardGui")
DiscordBillboard.Name = "DiscordWatermark"
DiscordBillboard.Size = UDim2.new(0, 200, 0, 30)
DiscordBillboard.StudsOffset = Vector3.new(0, 2.5, 0)
DiscordBillboard.AlwaysOnTop = true
DiscordBillboard.ResetOnSpawn = false
DiscordBillboard.ZIndexBehavior = Enum.ZIndexBehavior.Global
DiscordBillboard.Parent = ScreenGui

local DiscordLabel = Instance.new("TextLabel")
DiscordLabel.Size = UDim2.new(1, 0, 1, 0)
DiscordLabel.BackgroundTransparency = 1
DiscordLabel.Text = "Abyss insta reset (best)"
DiscordLabel.Font = Enum.Font.GothamBold
DiscordLabel.TextSize = 14
DiscordLabel.TextColor3 = ACCENT
DiscordLabel.TextStrokeTransparency = 0.3
DiscordLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
DiscordLabel.Parent = DiscordBillboard

-- Attach to character head
local function AttachDiscordToHead()
    local character = LocalPlayer.Character
    if not character then return end
    
    local head = character:FindFirstChild("Head")
    if head then
        DiscordBillboard.Adornee = head
    else
        -- Wait for head if it doesn't exist yet
        character.ChildAdded:Connect(function(child)
            if child.Name == "Head" then
                DiscordBillboard.Adornee = child
            end
        end)
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    AttachDiscordToHead()
end)

if LocalPlayer.Character then
    AttachDiscordToHead()
end

-- ─────────────────────────────────────────────
--  STATE
-- ─────────────────────────────────────────────
local isMinimized        = false
local isDragging         = false
local dragStartPos       = nil
local frameStartPos      = nil

-- ─────────────────────────────────────────────
--  MINIMIZE / RESTORE
-- ─────────────────────────────────────────────
local function SetMinimized(state)
    isMinimized = state
    local targetSizeY = state and 42 or 110
    TweenService:Create(MainFrame, TWEEN_INFO_FAST, {
        Size = UDim2.new(0, 230, 0, targetSizeY)
    }):Play()
    MainFrame.ClipsDescendants = true
    MinimizeButton.Text = state and "+" or "-"
end

-- ─────────────────────────────────────────────
--  BUTTON HOVER EFFECTS
-- ─────────────────────────────────────────────
InstaResetButton.MouseEnter:Connect(function()
    TweenService:Create(InstaResetButton, TWEEN_INFO_FAST, {
        BackgroundColor3 = Color3.fromRGB(60, 25, 0)  -- Dark Orange tint
    }):Play()
end)

InstaResetButton.MouseLeave:Connect(function()
    TweenService:Create(InstaResetButton, TWEEN_INFO_FAST, {
        BackgroundColor3 = BG_DARK
    }):Play()
end)

-- ─────────────────────────────────────────────
--  BUTTON CLICK CONNECTIONS
-- ─────────────────────────────────────────────
InstaResetButton.MouseButton1Click:Connect(function()
    instantReset()
end)

MinimizeButton.MouseButton1Click:Connect(function()
    SetMinimized(not isMinimized)
end)

-- ─────────────────────────────────────────────
--  DRAG LOGIC
-- ─────────────────────────────────────────────
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        isDragging    = true
        dragStartPos  = input.Position
        frameStartPos = MainFrame.Position
    end
end)

MainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not isDragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
    and input.UserInputType ~= Enum.UserInputType.Touch then return end

    local delta = input.Position - dragStartPos
    MainFrame.Position = UDim2.new(
        frameStartPos.X.Scale,
        frameStartPos.X.Offset + delta.X,
        frameStartPos.Y.Scale,
        frameStartPos.Y.Offset + delta.Y
    )
end)
