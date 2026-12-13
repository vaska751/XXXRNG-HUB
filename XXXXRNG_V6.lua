-- XXXXRNG HUB V6 | XENO EDITION
-- Local visual demo for Roblox
-- No real duplication or forced trading.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("XXXXRNG_V6")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "XXXXRNG_V6"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(520, 360)
main.Position = UDim2.new(0.5, -260, 0.5, -180)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 42)
title.BackgroundColor3 = Color3.fromRGB(100, 55, 190)
title.Text = "XXXXRNG HUB V6 | XENO EDITION"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = main

-- Draggable window
local dragging, dragStart, startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local tabs = Instance.new("Frame")
tabs.Position = UDim2.fromOffset(10, 52)
tabs.Size = UDim2.new(0, 135, 1, -62)
tabs.BackgroundColor3 = Color3.fromRGB(27, 27, 38)
tabs.Parent = main
Instance.new("UICorner", tabs).CornerRadius = UDim.new(0, 8)

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(155, 52)
content.Size = UDim2.new(1, -165, 1, -62)
content.BackgroundColor3 = Color3.fromRGB(27, 27, 38)
content.Parent = main
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 8)

local function clearContent()
    for _, v in ipairs(content:GetChildren()) do
        v:Destroy()
    end
end

local function label(text, y, height)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.fromOffset(12, y)
    l.Size = UDim2.new(1, -24, 0, height or 30)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.new(1,1,1)
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = content
    return l
end

local function button(text, y, callback)
    local b = Instance.new("TextButton")
    b.Position = UDim2.fromOffset(12, y)
    b.Size = UDim2.new(1, -24, 0, 34)
    b.BackgroundColor3 = Color3.fromRGB(100, 55, 190)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = content
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(callback)
    return b
end

local visualItems = {}

local function showHome()
    clearContent()
    label("WELCOME TO XXXXRNG HUB V6", 15, 30)
    label("XENO EDITION • LOCAL VISUAL DEMO", 48, 25)
    label("This interface does not change server inventory.", 85, 45)
    button("OPEN DUPE VISUAL", 145, function()
        -- Open the visual demo tab
        clearContent()
        label("DUPE VISUAL", 12)
        label("Use the CATALOG tab to add demo entries.", 48, 40)
    end)
end

local function showDupe()
    clearContent()
    label("DUPE VISUAL — DEMO ITEMS", 10)
    local count = label("Visual items: " .. #visualItems, 42)

    local list = Instance.new("ScrollingFrame")
    list.Position = UDim2.fromOffset(12, 78)
    list.Size = UDim2.new(1, -24, 1, -135)
    list.BackgroundColor3 = Color3.fromRGB(17,17,24)
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 5
    list.CanvasSize = UDim2.fromOffset(0, #visualItems * 30)
    list.Parent = content

    for i, name in ipairs(visualItems) do
        local item = Instance.new("TextLabel")
        item.Size = UDim2.new(1, -8, 0, 28)
        item.Position = UDim2.fromOffset(4, (i-1)*30)
        item.BackgroundTransparency = 1
        item.Text = i .. ". " .. name
        item.TextColor3 = Color3.new(1,1,1)
        item.Font = Enum.Font.Gotham
        item.TextSize = 13
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.Parent = list
    end

    button("CLEAR VISUAL ITEMS", content.AbsoluteSize.Y - 48, function()
        table.clear(visualItems)
        showDupe()
    end)
end

local function showCatalog()
    clearContent()
    label("BRAINROT CATALOG — VISUAL ONLY", 10)
    local items = {"Common Brainrot", "Rare Brainrot",
        "Epic Brainrot", "Legendary Brainrot", "Secret Brainrot"}

    for i, name in ipairs(items) do
        button("+ " .. name, 48 + (i-1)*43, function()
            table.insert(visualItems, name)
            label("Added: " .. name, 275, 24)
        end)
    end
end

local function showTrade()
    clearContent()
    label("PLAYER TRADE", 10)

    local input = Instance.new("TextBox")
    input.Position = UDim2.fromOffset(12, 50)
    input.Size = UDim2.new(1, -24, 0, 36)
    input.BackgroundColor3 = Color3.fromRGB(17,17,24)
    input.PlaceholderText = "Enter player username..."
    input.Text = ""
    input.TextColor3 = Color3.new(1,1,1)
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    input.Parent = content
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 7)

    local status = label("Status: waiting for username", 95, 40)

    button("SEARCH PLAYER", 145, function()
        local query = string.lower(input.Text)
        if query == "" then
            status.Text = "Enter a username first."
            return
        end

        local found
        for _, player in ipairs(Players:GetPlayers()) do
            if string.lower(player.Name) == query
            or string.lower(player.DisplayName) == query then
                found = player
                break
            end
        end

        if found then
            status.Text = "Found: " .. found.Name ..
                "\nOfficial trade must be opened in the game."
        else
            status.Text = "Player not found in this server."
        end
    end)

    label("This tab only searches players in your current server.", 205, 45)
    label("It cannot force another player to trade.", 250, 35)
end

local function addTab(text, y, callback)
    local b = Instance.new("TextButton")
    b.Position = UDim2.fromOffset(7, y)
    b.Size = UDim2.new(1, -14, 0, 38)
    b.BackgroundColor3 = Color3.fromRGB(65, 45, 100)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = tabs
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(callback)
end

addTab("HOME", 8, showHome)
addTab("DUPE VISUAL", 53, showDupe)
addTab("CATALOG", 98, showCatalog)
addTab("PLAYER TRADE", 143, showTrade)

showHome()
