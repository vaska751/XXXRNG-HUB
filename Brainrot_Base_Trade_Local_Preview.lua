-- Steal a Brainrot: LOCAL Base + Trade Visual Preview
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts in your OWN
-- Roblox Studio experience. It creates a client-only preview UI.
-- It does NOT alter the live game's base, inventory, trade offer, or other players.
-- Add the remaining verified names to BRAINROTS; this starter list is not all 618.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BrainrotLocalPreview"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local BRAINROTS = {
    {"Noobini Pizzanini", "Common"},
    {"Lirilì Larilà", "Common"},
    {"Tim Cheese", "Common"},
    {"Trippi Troppi", "Rare"},
    {"Boneca Ambalabu", "Rare"},
    {"Brr Brr Patapim", "Epic"},
    {"Cappuccino Assassino", "Epic"},
    {"Chimpanzini Bananini", "Legendary"},
    {"Ballerina Cappuccina", "Legendary"},
    {"Bombardiro Crocodilo", "Mythic"},
    {"Tigroligre Frutonni", "Mythic"},
    {"Tralalero Tralala", "Brainrot God"},
    {"Cocofanto Elefanto", "Brainrot God"},
    {"Meowl", "OG"},
    {"Strawberry Elephant", "OG"},
    {"Spyder Elephant", "OG"},
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local root = make("Frame", {
    Size = UDim2.fromOffset(620, 440),
    Position = UDim2.new(0.5, -310, 0.5, -220),
    BackgroundColor3 = Color3.fromRGB(22, 23, 31),
    BorderSizePixel = 0
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, root)

make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 38), Position = UDim2.fromOffset(10, 6),
    BackgroundTransparency = 1, Text = "BRAINROT — LOCAL VISUAL PREVIEW",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 17
}, root)

local search = make("TextBox", {
    Size = UDim2.new(1, -20, 0, 32), Position = UDim2.fromOffset(10, 48),
    BackgroundColor3 = Color3.fromRGB(43, 44, 57), TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "Search Brainrots...", Text = "", ClearTextOnFocus = false,
    Font = Enum.Font.Gotham, TextSize = 14
}, root)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, search)

local function panel(title, x)
    local p = make("Frame", {
        Size = UDim2.fromOffset(292, 330), Position = UDim2.fromOffset(x, 92),
        BackgroundColor3 = Color3.fromRGB(31, 32, 43), BorderSizePixel = 0
    }, root)
    make("UICorner", {CornerRadius = UDim.new(0, 9)}, p)
    make("TextLabel", {
        Size = UDim2.new(1, -12, 0, 30), Position = UDim2.fromOffset(6, 4),
        BackgroundTransparency = 1, Text = title, TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold, TextSize = 15
    }, p)
    local body = make("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -42), Position = UDim2.fromOffset(6, 36),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5,
        CanvasSize = UDim2.new()
    }, p)
    local layout = make("UIListLayout", {
        Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder
    }, body)
    return body, layout
end

local baseBody, baseLayout = panel("YOUR BASE — PREVIEW", 10)
local tradeBody, tradeLayout = panel("TRADE — PREVIEW ONLY", 318)

local selected = {}
local function clearRows(body)
    for _, child in ipairs(body:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
end

local function addPreview(body, layout, name, rarity, index)
    local card = make("Frame", {
        Size = UDim2.new(1, -8, 0, 48),
        BackgroundColor3 = Color3.fromRGB(49, 50, 66),
        BorderSizePixel = 0, LayoutOrder = index
    }, body)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, card)
    make("TextLabel", {
        Size = UDim2.new(1, -12, 0, 23), Position = UDim2.fromOffset(8, 3),
        BackgroundTransparency = 1, Text = name, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 12
    }, card)
    make("TextLabel", {
        Size = UDim2.new(1, -12, 0, 17), Position = UDim2.fromOffset(8, 26),
        BackgroundTransparency = 1, Text = rarity .. " • local visual only",
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(190,190,205),
        Font = Enum.Font.Gotham, TextSize = 10
    }, card)
    task.defer(function()
        body.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
    end)
end

local function refresh()
    clearRows(baseBody)
    clearRows(tradeBody)
    local q = string.lower(search.Text)
    local baseIndex, tradeIndex = 0, 0
    for _, entry in ipairs(BRAINROTS) do
        local name, rarity = entry[1], entry[2]
        if q == "" or string.find(string.lower(name), q, 1, true) then
            baseIndex += 1
            addPreview(baseBody, baseLayout, name, rarity, baseIndex)
            if selected[name] then
                tradeIndex += 1
                addPreview(tradeBody, tradeLayout, name, rarity, tradeIndex)
            end
        end
    end
end

-- Clicking a name in the selector toggles it into the local trade-preview panel.
local selector = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 0, 0), Position = UDim2.fromOffset(10, 0),
    Visible = false, BackgroundTransparency = 1
}, root)

local hint = make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 1, -24),
    BackgroundTransparency = 1,
    Text = "To add/remove from Trade PREVIEW, click a name in the Base panel.",
    TextColor3 = Color3.fromRGB(190,190,205), Font = Enum.Font.Gotham, TextSize = 10
}, root)

-- Make base preview rows clickable to toggle the corresponding local trade preview.
local function refreshBaseClickable()
    clearRows(baseBody)
    local q = string.lower(search.Text)
    local i = 0
    for _, entry in ipairs(BRAINROTS) do
        local name, rarity = entry[1], entry[2]
        if q == "" or string.find(string.lower(name), q, 1, true) then
            i += 1
            local button = make("TextButton", {
                Size = UDim2.new(1, -8, 0, 48),
                BackgroundColor3 = selected[name] and Color3.fromRGB(66, 75, 105) or Color3.fromRGB(49, 50, 66),
                BorderSizePixel = 0, Text = name .. "\n" .. rarity .. " • click to toggle Trade preview",
                TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham,
                TextSize = 11, TextWrapped = true, LayoutOrder = i
            }, baseBody)
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
            button.Activated:Connect(function()
                selected[name] = not selected[name] or nil
                refresh()
                refreshBaseClickable()
            end)
        end
    end
    task.defer(function()
        baseBody.CanvasSize = UDim2.fromOffset(0, baseLayout.AbsoluteContentSize.Y + 8)
    end)
end

local function refreshAll()
    clearRows(tradeBody)
    local q = string.lower(search.Text)
    local i = 0
    for _, entry in ipairs(BRAINROTS) do
        local name, rarity = entry[1], entry[2]
        if selected[name] and (q == "" or string.find(string.lower(name), q, 1, true)) then
            i += 1
            addPreview(tradeBody, tradeLayout, name, rarity, i)
        end
    end
    refreshBaseClickable()
end

search:GetPropertyChangedSignal("Text"):Connect(refreshAll)
refreshAll()
