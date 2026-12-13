-- XXXXRNG HUB V5 | XENO EDITION
-- Local-only visual demo: does NOT duplicate real items or send trades.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
if not player then return end

local GUI_NAME = "XXXXRNG_HUB_V5"

pcall(function()
    local old = CoreGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

pcall(function()
    local old = player:WaitForChild("PlayerGui"):FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

local BLUE = Color3.fromRGB(0, 175, 255)
local DARK = Color3.fromRGB(5, 13, 28)
local PANEL = Color3.fromRGB(12, 28, 49)
local BUTTON = Color3.fromRGB(15, 55, 88)
local WHITE = Color3.fromRGB(240, 245, 255)
local GREEN = Color3.fromRGB(50, 230, 130)
local RED = Color3.fromRGB(255, 75, 90)

local catalog = {
    {"Noobini Pizzanini", "Common"},
    {"Lirili Larila", "Common"},
    {"Tim Cheese", "Common"},
    {"Fluriflura", "Common"},
    {"Trippi Troppi", "Rare"},
    {"Tung Tung Tung Sahur", "Rare"},
    {"Gangster Footera", "Rare"},
    {"Boneca Ambalabu", "Rare"},
    {"Cappuccino Assassino", "Epic"},
    {"Trulimero Trulicina", "Epic"},
    {"Brr Brr Patapim", "Epic"},
    {"Bambini Crostini", "Epic"},
    {"Bombardiro Crocodilo", "Legendary"},
    {"Ballerina Cappuccina", "Legendary"},
    {"Chimpanzini Bananini", "Mythic"},
    {"Bombombini Gusini", "Mythic"},
    {"Cocofanto Elefanto", "Brainrot God"},
    {"Girafa Celestre", "Brainrot God"},
    {"La Vacca Saturno Saturnita", "Secret"},
    {"Los Tralaleritos", "Secret"},
    {"Strawberry Elephant", "OG"},
    {"Meowl", "OG"},
    {"John Pork", "OG"},
    {"Skibidi Toilet", "OG"}
}

local selected = catalog[1][1]
local rarity = "All"
local visualItems = {}

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = pcall(function()
    gui.Parent = CoreGui
end)

if not parented then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(570, 430)
main.Position = UDim2.new(0.5, -285, 0.5, -215)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke", main)
stroke.Color = BLUE
stroke.Thickness = 2

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 50)
top.BackgroundColor3 = Color3.fromRGB(7, 22, 42)
top.BorderSizePixel = 0
top.Parent = main

Instance.new("UICorner", top).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -65, 1, 0)
title.Position = UDim2.fromOffset(16, 0)
title.BackgroundTransparency = 1
title.Text = "XXXXRNG HUB  |  V5"
title.TextColor3 = BLUE
title.Font = Enum.Font.GothamBlack
title.TextSize = 22
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(36, 32)
close.Position = UDim2.new(1, -44, 0, 9)
close.BackgroundColor3 = Color3.fromRGB(130, 35, 50)
close.Text = "X"
close.TextColor3 = WHITE
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.Parent = top

Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(10, 60)
sidebar.Size = UDim2.fromOffset(135, 360)
sidebar.BackgroundColor3 = PANEL
sidebar.BorderSizePixel = 0
sidebar.Parent = main

Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 10)

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(155, 60)
content.Size = UDim2.fromOffset(405, 360)
content.BackgroundColor3 = PANEL
content.BorderSizePixel = 0
content.Parent = main

Instance.new("UICorner", content).CornerRadius = UDim.new(0, 10)

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        child:Destroy()
    end
end

local function label(text, y, height)
    local obj = Instance.new("TextLabel")
    obj.Position = UDim2.fromOffset(10, y)
    obj.Size = UDim2.new(1, -20, 0, height or 30)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = BLUE
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = 16
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.TextWrapped = true
    obj.Parent = content
    return obj
end

local function button(text, y, callback, height)
    local obj = Instance.new("TextButton")
    obj.Position = UDim2.fromOffset(10, y)
    obj.Size = UDim2.new(1, -20, 0, height or 34)
    obj.BackgroundColor3 = BUTTON
    obj.TextColor3 = WHITE
    obj.Text = text
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = 13
    obj.Parent = content

    Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 7)

    obj.MouseButton1Click:Connect(callback)
    return obj
end

local function textbox(placeholder, y, default)
    local obj = Instance.new("TextBox")
    obj.Position = UDim2.fromOffset(10, y)
    obj.Size = UDim2.new(1, -20, 0, 32)
    obj.BackgroundColor3 = Color3.fromRGB(20, 40, 65)
    obj.TextColor3 = WHITE
    obj.PlaceholderColor3 = BLUE
    obj.PlaceholderText = placeholder
    obj.Text = default or ""
    obj.ClearTextOnFocus = false
    obj.Font = Enum.Font.Gotham
    obj.TextSize = 13
    obj.Parent = content

    Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 7)
    return obj
end

local function makeList(y, height)
    local list = Instance.new("ScrollingFrame")
    list.Position = UDim2.fromOffset(10, y)
    list.Size = UDim2.new(1, -20, 0, height)
    list.BackgroundColor3 = DARK
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 5
    list.CanvasSize = UDim2.new()
    list.Parent = content

    Instance.new("UICorner", list).CornerRadius = UDim.new(0, 7)

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 3)
    layout.Parent = list

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        list.CanvasSize = UDim2.fromOffset(
            0,
            layout.AbsoluteContentSize.Y + 5
        )
    end)

    return list
end

local function addListButton(list, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 28)
    b.BackgroundColor3 = BUTTON
    b.TextColor3 = WHITE
    b.Text = text
    b.Font = Enum.Font.Gotham
    b.TextSize = 12
    b.Parent = list

    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)

    b.MouseButton1Click:Connect(callback)
end

-- HOME

local function home()
    clearContent()

    label("WELCOME TO XXXXRNG HUB", 18, 32)
    label("V5  |  XENO CLIENT UI", 65)
    label("LOCAL VISUAL DEMO", 105)
    label("Choose a tab on the left to open a feature.", 150, 45)
    label("Visual copies and fake trades are only shown on your screen.", 205, 65)
    label("They do not change your real inventory.", 280, 35)
end

-- DUPE VISUAL

local function dupeVisual()
    clearContent()

    label("DUPE VISUAL  |  LOCAL ONLY", 8)

    local search = textbox("Search Brainrot...", 43)
    local custom = textbox("Selected Brainrot name", 82, selected)
    local amount = textbox("Number of visual copies (1-100)", 121, "1")

    local status = label("Selected: " .. selected, 159, 28)
    local list = makeList(190, 105)

    local function refresh()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end

        local query = string.lower(search.Text)

        for _, item in ipairs(catalog) do
            if query == "" or string.find(
                string.lower(item[1]),
                query,
                1,
                true
            ) then
                addListButton(
                    list,
                    item[1] .. "  [" .. item[2] .. "]",
                    function()
                        selected = item[1]
                        custom.Text = selected
                        status.Text = "Selected: " .. selected
                    end
                )
            end
        end
    end

    search:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()

    button("ADD VISUAL COPIES", 305, function()
        selected = custom.Text ~= "" and custom.Text or selected

        local count = math.clamp(
            math.floor(tonumber(amount.Text) or 1),
            1,
            100
        )

        for i = 1, count do
            table.insert(visualItems, selected)
        end

        status.Text = "Added " .. count ..
            " local visual copies. Total: " .. #visualItems
    end)

    button("CLEAR VISUAL LIST", 344, function()
        table.clear(visualItems)
        status.Text = "Local visual list cleared."
    end)
end

-- CATALOG

local function catalogTab()
    clearContent()

    label("BRAINROT CATALOG  |  SAMPLE LIST", 8)

    local search = textbox("Search names...", 43)

    local filterButton = button(
        "RARITY: ALL  |  CHANGE FILTER",
        82,
        function() end
    )

    local list = makeList(122, 225)

    local rarities = {
        "All",
        "Common",
        "Rare",
        "Epic",
        "Legendary",
        "Mythic",
        "Brainrot God",
        "Secret",
        "OG"
    }

    local function refresh()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end

        local query = string.lower(search.Text)

        for _, item in ipairs(catalog) do
            local nameMatch =
                query == "" or string.find(
                    string.lower(item[1]),
                    query,
                    1,
                    true
                )

            local rarityMatch =
                rarity == "All" or item[2] == rarity

            if nameMatch and rarityMatch then
                addListButton(
                    list,
                    item[1] .. "  |  " .. item[2],
                    function()
                        selected = item[1]
                        filterButton.Text = "SELECTED: " .. selected
                    end
                )
            end
        end
    end

    filterButton.MouseButton1Click:Connect(function()
        local index = table.find(rarities, rarity) or 1
        rarity = rarities[index % #rarities + 1]

        filterButton.Text =
            "RARITY: " .. string.upper(rarity) ..
            "  |  CHANGE FILTER"

        refresh()
    end)

    search:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()

    label("Tap an entry to select it for the visual demo.", 350, 24)
end

-- FAKE TRADE

local function fakeTrade()
    clearContent()

    label("FAKE TRADE  |  SIMULATION", 8)
    label("YOU: " .. player.Name, 43)

    local yours = textbox("Your demo Brainrot...", 76, selected)

    label("PLAYER 2: DEMO PLAYER", 115)

    local theirs = textbox(
        "Other demo Brainrot...",
        148,
        "Strawberry Elephant"
    )

    local status = label("STATUS: WAITING", 190, 30)

    button("ACCEPT (LOCAL DEMO)", 230, function()
        status.Text = "STATUS: ACCEPTED (SIMULATION ONLY)"
        status.TextColor3 = GREEN

        TweenService:Create(
            stroke,
            TweenInfo.new(0.25),
            {Color = GREEN}
        ):Play()
    end)

    button("DECLINE", 270, function()
        status.Text = "STATUS: DECLINED (SIMULATION)"
        status.TextColor3 = RED

        TweenService:Create(
            stroke,
            TweenInfo.new(0.25),
            {Color = RED}
        ):Play()
    end)

    button("PLAY TRADE ANIMATION", 310, function()
        status.Text = "SIMULATING: " ..
            yours.Text .. "  <->  " .. theirs.Text

        local original = main.Size

        local grow = TweenService:Create(
            main,
            TweenInfo.new(0.18),
            {Size = UDim2.fromOffset(590, 445)}
        )

        grow:Play()
        grow.Completed:Wait()

        local shrink = TweenService:Create(
            main,
            TweenInfo.new(0.18),
            {Size = original}
        )

        shrink:Play()
        shrink.Completed:Wait()

        status.Text = "DEMO COMPLETE - NO REAL TRADE SENT"
    end)
end

-- TABS

local function addTab(text, y, callback)
    local b = Instance.new("TextButton")
    b.Position = UDim2.fromOffset(6, y)
    b.Size = UDim2.new(1, -12, 0, 42)
    b.BackgroundColor3 = BUTTON
    b.TextColor3 = WHITE
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = sidebar

    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

    b.MouseButton1Click:Connect(callback)
end

addTab("HOME", 10, home)
addTab("DUPE VISUAL", 60, dupeVisual)
addTab("CATALOG", 110, catalogTab)
addTab("FAKE TRADE", 160, fakeTrade)

-- DRAG WINDOW

local dragging = false
local dragInput
local dragStart
local startPos

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPos = main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

home()

print("XXXXRNG HUB V5 loaded - local visual demo only")
