-- XXXRNG HUB V7
-- Local-only demonstration UI for a Roblox Studio project you own.
-- This script creates a catalog, category filters, search, local base slots,
-- and a local Trade Preview. It does NOT modify another game's inventory,
-- replicate items, or affect real trades.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("XXXRNG_HUB_V7")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "XXXRNG_HUB_V7"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local root = Instance.new("Frame")
root.Name = "Main"
root.Size = UDim2.fromOffset(600, 440)
root.Position = UDim2.new(0.5, -300, 0.5, -220)
root.BackgroundColor3 = Color3.fromRGB(23, 18, 35)
root.BorderSizePixel = 0
root.Parent = gui
Instance.new("UICorner", root).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(145, 75, 220)
stroke.Thickness = 1.5
stroke.Parent = root

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 42), Position = UDim2.fromOffset(12, 8),
    BackgroundTransparency = 1, Text = "XXXRNG HUB  |  V7",
    TextColor3 = Color3.fromRGB(207, 157, 255), TextSize = 24,
    Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
}, root)

local categories = {"All", "Common", "Rare", "Epic", "Legendary", "Mythic", "Brainrot God", "Secret", "OG"}
local catalog = {
    {name="Noobini Pizzanini", rarity="Common"},
    {name="Lirilì Larilà", rarity="Common"},
    {name="Tim Cheese", rarity="Common"},
    {name="Fluriflura", rarity="Common"},
    {name="Trippi Troppi", rarity="Rare"},
    {name="Tung Tung Tung Sahur", rarity="Rare"},
    {name="Gangster Footera", rarity="Epic"},
    {name="Boneca Ambalabu", rarity="Epic"},
    {name="Brr Brr Patapim", rarity="Legendary"},
    {name="Cappuccino Assassino", rarity="Legendary"},
    {name="Tralalero Tralala", rarity="Mythic"},
    {name="Bombardiro Crocodilo", rarity="Mythic"},
    {name="Odin Din Din Dun", rarity="Brainrot God"},
    {name="Girafa Celestre", rarity="Brainrot God"},
    {name="La Vacca Saturno Saturnita", rarity="Secret"},
    {name="Nuclearo Dinossauro", rarity="Secret"},
    {name="Strawberry Elephant", rarity="OG"},
}

local selected = {}
local activeCategory = "All"
local query = ""

local categoryBar = make("Frame", {
    Position=UDim2.fromOffset(12, 58), Size=UDim2.new(1, -24, 0, 34),
    BackgroundTransparency=1
}, root)
local catLayout = Instance.new("UIListLayout")
catLayout.FillDirection = Enum.FillDirection.Horizontal
catLayout.Padding = UDim.new(0, 5)
catLayout.Parent = categoryBar

local search = make("TextBox", {
    Position=UDim2.fromOffset(12, 100), Size=UDim2.new(1, -24, 0, 32),
    BackgroundColor3=Color3.fromRGB(39, 31, 55), TextColor3=Color3.new(1,1,1),
    PlaceholderText="Search Brainrot...", PlaceholderColor3=Color3.fromRGB(170,160,185),
    Text="", ClearTextOnFocus=false, Font=Enum.Font.Gotham, TextSize=14
}, root)
Instance.new("UICorner", search).CornerRadius = UDim.new(0, 7)

local list = make("ScrollingFrame", {
    Position=UDim2.fromOffset(12, 142), Size=UDim2.new(0.49, -14, 1, -194),
    BackgroundColor3=Color3.fromRGB(31, 25, 44), BorderSizePixel=0,
    ScrollBarThickness=5, CanvasSize=UDim2.new()
}, root)
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 8)
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.Parent = list
make("UIPadding", {PaddingTop=UDim.new(0,7), PaddingLeft=UDim.new(0,7),
    PaddingRight=UDim.new(0,7), PaddingBottom=UDim.new(0,7)}, list)

local preview = make("Frame", {
    Position=UDim2.new(0.51, 2, 0, 142), Size=UDim2.new(0.49, -14, 1, -194),
    BackgroundColor3=Color3.fromRGB(31, 25, 44), BorderSizePixel=0
}, root)
Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 8)

make("TextLabel", {
    Size=UDim2.new(1, -16, 0, 28), Position=UDim2.fromOffset(8, 6),
    BackgroundTransparency=1, Text="LOCAL BASE / TRADE PREVIEW",
    TextColor3=Color3.fromRGB(207,157,255), Font=Enum.Font.GothamBold,
    TextSize=13
}, preview)

local previewList = make("ScrollingFrame", {
    Position=UDim2.fromOffset(8, 38), Size=UDim2.new(1, -16, 1, -46),
    BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=4,
    CanvasSize=UDim2.new()
}, preview)
local previewLayout = Instance.new("UIListLayout")
previewLayout.Padding = UDim.new(0, 5)
previewLayout.Parent = previewList

local function clearGuiRows(frame, layout)
    for _, child in ipairs(frame:GetChildren()) do
        if child ~= layout and not child:IsA("UIPadding") then child:Destroy() end
    end
end

local function refreshPreview()
    clearGuiRows(previewList, previewLayout)
    for i, item in ipairs(selected) do
        make("TextLabel", {
            Size=UDim2.new(1, -4, 0, 34), BackgroundColor3=Color3.fromRGB(52, 39, 72),
            BorderSizePixel=0, Text=("Slot %02d  •  %s"):format(i, item.name),
            TextColor3=Color3.new(1,1,1), Font=Enum.Font.Gotham, TextSize=12
        }, previewList)
    end
    if #selected == 0 then
        make("TextLabel", {
            Size=UDim2.new(1, -4, 0, 40), BackgroundTransparency=1,
            Text="No Brainrot selected", TextColor3=Color3.fromRGB(170,160,185),
            Font=Enum.Font.Gotham, TextSize=13
        }, previewList)
    end
    task.defer(function()
        previewList.CanvasSize = UDim2.fromOffset(0, previewLayout.AbsoluteContentSize.Y + 8)
    end)
end

local function addItem(item)
    for _, existing in ipairs(selected) do
        if existing.name == item.name then return end
    end
    table.insert(selected, item)
    refreshPreview()
end

local function refreshCatalog()
    clearGuiRows(list, listLayout)
    for _, item in ipairs(catalog) do
        local matchesCategory = activeCategory == "All" or item.rarity == activeCategory
        local matchesSearch = string.find(string.lower(item.name), string.lower(query), 1, true)
        if matchesCategory and matchesSearch then
            local row = make("Frame", {
                Size=UDim2.new(1, -4, 0, 42), BackgroundColor3=Color3.fromRGB(48, 37, 65),
                BorderSizePixel=0
            }, list)
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
            make("TextLabel", {
                Size=UDim2.new(1, -66, 1, 0), Position=UDim2.fromOffset(8, 0),
                BackgroundTransparency=1, Text=item.name .. "\n" .. item.rarity,
                TextColor3=Color3.new(1,1,1), Font=Enum.Font.Gotham,
                TextSize=11, TextXAlignment=Enum.TextXAlignment.Left
            }, row)
            make("TextButton", {
                Size=UDim2.fromOffset(48, 28), Position=UDim2.new(1, -56, 0.5, -14),
                BackgroundColor3=Color3.fromRGB(126, 65, 190), Text="ADD",
                TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=11
            }, row).MouseButton1Click:Connect(function() addItem(item) end)
        end
    end
    task.defer(function()
        list.CanvasSize = UDim2.fromOffset(0, listLayout.AbsoluteContentSize.Y + 12)
    end)
end

for _, category in ipairs(categories) do
    local button = make("TextButton", {
        Size=UDim2.fromOffset(category == "Brainrot God" and 92 or 66, 30),
        BackgroundColor3=Color3.fromRGB(63, 46, 86), Text=category,
        TextColor3=Color3.new(1,1,1), Font=Enum.Font.Gotham, TextSize=10
    }, categoryBar)
    button.MouseButton1Click:Connect(function()
        activeCategory = category
        refreshCatalog()
    end)
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    query = search.Text
    refreshCatalog()
end)

local removeButton = make("TextButton", {
    Position=UDim2.new(0, 12, 1, -42), Size=UDim2.fromOffset(112, 30),
    BackgroundColor3=Color3.fromRGB(105, 55, 75), Text="REMOVE LAST",
    TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=11
}, root)
removeButton.MouseButton1Click:Connect(function()
    table.remove(selected, #selected)
    refreshPreview()
end)

local clearButton = make("TextButton", {
    Position=UDim2.new(0, 132, 1, -42), Size=UDim2.fromOffset(100, 30),
    BackgroundColor3=Color3.fromRGB(145, 50, 70), Text="CLEAR ALL",
    TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=11
}, root)
clearButton.MouseButton1Click:Connect(function()
    table.clear(selected)
    refreshPreview()
end)

local closeButton = make("TextButton", {
    Position=UDim2.new(1, -42, 0, 10), Size=UDim2.fromOffset(30, 28),
    BackgroundColor3=Color3.fromRGB(95, 48, 115), Text="X",
    TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=13
}, root)
closeButton.MouseButton1Click:Connect(function() gui:Destroy() end)

refreshCatalog()
refreshPreview()
