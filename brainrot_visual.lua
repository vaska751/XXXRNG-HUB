-- Brainrot Visual (local decorative demo)
-- Creates 12 placeholder orbs around your own character.
-- These are NOT real Steal a Brainrot characters or hidden game objects.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("BrainrotVisual")
if oldGui then oldGui:Destroy() end

local oldFolder = workspace:FindFirstChild("LocalBrainrotVisuals_" .. player.UserId)
if oldFolder then oldFolder:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BrainrotVisual"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(270, 250)
panel.Position = UDim2.new(0.5, -135, 0.5, -125)
panel.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 48)
title.BackgroundColor3 = Color3.fromRGB(130, 15, 25)
title.Text = "BRAINROT VISUAL"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.Parent = panel
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 12)

local function makeButton(text, y, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.84, 0, 0, 42)
    button.Position = UDim2.new(0.08, 0, 0, y)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 15
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    return button
end

local showButton = makeButton("SHOW ALL", 65, Color3.fromRGB(20, 130, 65))
local hideButton = makeButton("HIDE ALL", 115, Color3.fromRGB(160, 30, 35))

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 35)
status.Position = UDim2.new(0, 0, 0, 175)
status.BackgroundTransparency = 1
status.Text = "STATUS: VISIBLE"
status.TextColor3 = Color3.fromRGB(70, 255, 120)
status.Font = Enum.Font.GothamBold
status.TextSize = 14
status.Parent = panel

local names = {
    "Brainrot 01", "Brainrot 02", "Brainrot 03",
    "Brainrot 04", "Brainrot 05", "Brainrot 06",
    "Brainrot 07", "Brainrot 08", "Brainrot 09",
    "Brainrot 10", "Brainrot 11", "Brainrot 12"
}

local folder = Instance.new("Folder")
folder.Name = "LocalBrainrotVisuals_" .. player.UserId
folder.Parent = workspace

local markers = {}
for i, name in ipairs(names) do
    local orb = Instance.new("Part")
    orb.Name = name
    orb.Shape = Enum.PartType.Ball
    orb.Size = Vector3.new(2, 2, 2)
    orb.Material = Enum.Material.Neon
    orb.Color = Color3.fromHSV(i / #names, 0.8, 1)
    orb.Anchored = true
    orb.CanCollide = false
    orb.Parent = folder

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromOffset(150, 40)
    billboard.AlwaysOnTop = true
    billboard.Adornee = orb
    billboard.Parent = orb

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard

    markers[i] = orb
end

local visible = true
showButton.MouseButton1Click:Connect(function()
    visible = true
    for _, orb in ipairs(markers) do
        orb.Transparency = 0
    end
    status.Text = "STATUS: VISIBLE"
end)

hideButton.MouseButton1Click:Connect(function()
    visible = false
    for _, orb in ipairs(markers) do
        orb.Transparency = 1
    end
    status.Text = "STATUS: HIDDEN"
end)

local connection
connection = RunService.RenderStepped:Connect(function()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    for i, orb in ipairs(markers) do
        local angle = (i / #markers) * math.pi * 2
        local radius = 9
        orb.Position = root.Position + Vector3.new(
            math.cos(angle) * radius,
            2 + math.sin(os.clock() * 2 + i) * 0.5,
            math.sin(angle) * radius
        )
    end
end)

gui.Destroying:Connect(function()
    if connection then connection:Disconnect() end
    if folder then folder:Destroy() end
end)

print("Brainrot Visual loaded. Decorative placeholders only.")
