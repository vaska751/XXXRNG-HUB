-- Steal a Brainrot — Local Brainrot Catalog (Roblox Studio)
-- LocalScript: place in StarterPlayer > StarterPlayerScripts.
-- This is a LOCAL visual catalogue only. It does not duplicate, grant, spawn,
-- steal, or alter real game items, inventories, bases, or trades.
--
-- Data note:
-- The referenced public catalogue reports 618 entries (checked Dec 2, 2026),
-- but its page renders the roster with JavaScript and does not expose the
-- complete name table in the readable page text. The names below are a small
-- verified starter subset, NOT all 618. Add the remaining names to BRAINROTS.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local BRAINROTS = {
    {name = "Noobini Pizzanini", rarity = "Common"},
    {name = "Lirilì Larilà", rarity = "Common"},
    {name = "Tim Cheese", rarity = "Common"},
    {name = "Trippi Troppi", rarity = "Rare"},
    {name = "Boneca Ambalabu", rarity = "Rare"},
    {name = "Brr Brr Patapim", rarity = "Epic"},
    {name = "Cappuccino Assassino", rarity = "Epic"},
    {name = "Chimpanzini Bananini", rarity = "Legendary"},
    {name = "Ballerina Cappuccina", rarity = "Legendary"},
    {name = "Bombardiro Crocodilo", rarity = "Mythic"},
    {name = "Tigroligre Frutonni", rarity = "Mythic"},
    {name = "Tralalero Tralala", rarity = "Brainrot God"},
    {name = "Cocofanto Elefanto", rarity = "Brainrot God"},
    {name = "Meowl", rarity = "OG"},
    {name = "Strawberry Elephant", rarity = "OG"},
    {name = "Spyder Elephant", rarity = "OG"},
}

local gui = Instance.new("ScreenGui")
gui.Name = "LocalBrainrotCatalog"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(360, 430)
frame.Position = UDim2.new(0, 24, 0.5, -215)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 38)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.Text = "Brainrot Catalog — LOCAL ONLY"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame

local search = Instance.new("TextBox")
search.Size = UDim2.new(1, -20, 0, 34)
search.Position = UDim2.fromOffset(10, 52)
search.PlaceholderText = "Search Brainrots..."
search.Text = ""
search.ClearTextOnFocus = false
search.BackgroundColor3 = Color3.fromRGB(42, 42, 54)
search.TextColor3 = Color3.new(1, 1, 1)
search.PlaceholderColor3 = Color3.fromRGB(170, 170, 180)
search.Font = Enum.Font.Gotham
search.TextSize = 14
search.Parent = frame
Instance.new("UICorner", search).CornerRadius = UDim.new(0, 8)

local count = Instance.new("TextLabel")
count.Size = UDim2.new(1, -20, 0, 22)
count.Position = UDim2.fromOffset(10, 92)
count.BackgroundTransparency = 1
count.TextXAlignment = Enum.TextXAlignment.Left
count.TextColor3 = Color3.fromRGB(190, 190, 205)
count.Font = Enum.Font.Gotham
count.TextSize = 12
count.Parent = frame

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -130)
list.Position = UDim2.fromOffset(10, 120)
list.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.CanvasSize = UDim2.new()
list.Parent = frame
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 8)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local function render()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end

    local query = string.lower(search.Text)
    local shown = 0

    for _, item in ipairs(BRAINROTS) do
        if query == "" or string.find(string.lower(item.name), query, 1, true) then
            shown += 1
            local row = Instance.new("TextLabel")
            row.Size = UDim2.new(1, -8, 0, 32)
            row.BackgroundColor3 = Color3.fromRGB(47, 47, 61)
            row.BorderSizePixel = 0
            row.Text = string.format("  %s   •   %s", item.name, item.rarity)
            row.TextColor3 = Color3.fromRGB(245, 245, 250)
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.Font = Enum.Font.Gotham
            row.TextSize = 13
            row.Parent = list
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
        end
    end

    count.Text = string.format("Showing %d / %d loaded entries", shown, #BRAINROTS)
    task.wait()
    list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
end

search:GetPropertyChangedSignal("Text"):Connect(render)
render()
