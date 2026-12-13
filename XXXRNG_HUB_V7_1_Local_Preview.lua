-- XXXRNG HUB V7.1 — LOCAL VISUAL PREVIEW
-- Local-only demo UI. Intended for a Roblox Studio project you own.
-- Does not duplicate server-owned items or alter any real game's inventory/trade.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local previous = guiParent:FindFirstChild("XXXRNG_HUB")
if previous then previous:Destroy() end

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
local category = "All"
local searchText = ""

local gui = Instance.new("ScreenGui")
gui.Name = "XXXRNG_HUB"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(650, 470)
main.Position = UDim2.new(0.5, -325, 0.5, -235)
main.BackgroundColor3 = Color3.fromRGB(20, 17, 31)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local outline = Instance.new("UIStroke", main)
outline.Color = Color3.fromRGB(160, 85, 245)
outline.Thickness = 2

local function create(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end

create("TextLabel", {
    Size=UDim2.new(1,-55,0,45), Position=UDim2.fromOffset(14,7),
    BackgroundTransparency=1, Text="XXXRNG HUB  •  V7.1",
    TextColor3=Color3.fromRGB(210,165,255), Font=Enum.Font.GothamBold,
    TextSize=23, TextXAlignment=Enum.TextXAlignment.Left
}, main)

local close = create("TextButton", {
    Size=UDim2.fromOffset(32,30), Position=UDim2.new(1,-43,0,12),
    BackgroundColor3=Color3.fromRGB(92,48,116), Text="×",
    TextColor3=Color3.new(1,1,1), TextSize=22, Font=Enum.Font.GothamBold
}, main)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local categories = {"All","Common","Rare","Epic","Legendary","Mythic","Brainrot God","Secret","OG"}
local catBar = create("ScrollingFrame", {
    Position=UDim2.fromOffset(14,55), Size=UDim2.new(1,-28,0,36),
    BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3,
    ScrollingDirection=Enum.ScrollingDirection.X, CanvasSize=UDim2.fromOffset(760,0)
}, main)
local catLayout = Instance.new("UIListLayout")
catLayout.FillDirection = Enum.FillDirection.Horizontal
catLayout.Padding = UDim.new(0,5)
catLayout.Parent = catBar

local search = create("TextBox", {
    Position=UDim2.fromOffset(14,98), Size=UDim2.new(1,-28,0,34),
    BackgroundColor3=Color3.fromRGB(39,31,54), TextColor3=Color3.new(1,1,1),
    PlaceholderText="Search Brainrot...", PlaceholderColor3=Color3.fromRGB(165,155,180),
    Text="", ClearTextOnFocus=false, Font=Enum.Font.Gotham, TextSize=14
}, main)
Instance.new("UICorner", search).CornerRadius=UDim.new(0,7)

local catalogFrame = create("ScrollingFrame", {
    Position=UDim2.fromOffset(14,143), Size=UDim2.new(0.49,-18,1,-203),
    BackgroundColor3=Color3.fromRGB(30,25,43), BorderSizePixel=0,
    ScrollBarThickness=5, CanvasSize=UDim2.new()
}, main)
Instance.new("UICorner", catalogFrame).CornerRadius=UDim.new(0,8)
local catalogLayout = Instance.new("UIListLayout")
catalogLayout.Padding=UDim.new(0,5)
catalogLayout.Parent=catalogFrame
create("UIPadding", {PaddingTop=UDim.new(0,7),PaddingLeft=UDim.new(0,7),
    PaddingRight=UDim.new(0,7)}, catalogFrame)

local right = create("Frame", {
    Position=UDim2.new(0.51,2,0,143), Size=UDim2.new(0.49,-16,1,-203),
    BackgroundColor3=Color3.fromRGB(30,25,43), BorderSizePixel=0
}, main)
Instance.new("UICorner", right).CornerRadius=UDim.new(0,8)

create("TextLabel", {
    Size=UDim2.new(1,-12,0,28), Position=UDim2.fromOffset(6,5),
    BackgroundTransparency=1, Text="MY LOCAL DUPLICATE PREVIEW",
    TextColor3=Color3.fromRGB(210,165,255), Font=Enum.Font.GothamBold,
    TextSize=12
}, right)

local slots = create("ScrollingFrame", {
    Position=UDim2.fromOffset(7,38), Size=UDim2.new(1,-14,1,-45),
    BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=4,
    CanvasSize=UDim2.new()
}, right)
local slotLayout=Instance.new("UIListLayout")
slotLayout.Padding=UDim.new(0,5)
slotLayout.Parent=slots

local function clearRows(frame, layout)
    for _, child in ipairs(frame:GetChildren()) do
        if child ~= layout and not child:IsA("UIPadding") then child:Destroy() end
    end
end

local function refreshSlots()
    clearRows(slots, slotLayout)
    if #selected == 0 then
        create("TextLabel", {
            Size=UDim2.new(1,-4,0,42), BackgroundTransparency=1,
            Text="No local previews yet", TextColor3=Color3.fromRGB(165,155,180),
            Font=Enum.Font.Gotham, TextSize=13
        }, slots)
    else
        for index, item in ipairs(selected) do
            local tile = create("Frame", {
                Size=UDim2.new(1,-4,0,54), BackgroundColor3=Color3.fromRGB(52,39,72),
                BorderSizePixel=0
            }, slots)
            Instance.new("UICorner",tile).CornerRadius=UDim.new(0,7)
            create("TextLabel", {
                Size=UDim2.new(1,-8,0,25), Position=UDim2.fromOffset(5,2),
                BackgroundTransparency=1, Text=item.name,
                TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold,
                TextSize=12, TextXAlignment=Enum.TextXAlignment.Left
            }, tile)
            create("TextLabel", {
                Size=UDim2.new(1,-8,0,20), Position=UDim2.fromOffset(5,27),
                BackgroundTransparency=1, Text=("Local copy #%d  •  %s"):format(index,item.rarity),
                TextColor3=Color3.fromRGB(196,175,220), Font=Enum.Font.Gotham,
                TextSize=10, TextXAlignment=Enum.TextXAlignment.Left
            }, tile)
        end
    end
    task.defer(function()
        slots.CanvasSize=UDim2.fromOffset(0,slotLayout.AbsoluteContentSize.Y+8)
    end)
end

local function add(item)
    table.insert(selected, {name=item.name, rarity=item.rarity})
    refreshSlots()
end

local function refreshCatalog()
    clearRows(catalogFrame,catalogLayout)
    for _, item in ipairs(catalog) do
        local categoryMatch = category=="All" or item.rarity==category
        local searchMatch = string.find(string.lower(item.name),string.lower(searchText),1,true)
        if categoryMatch and searchMatch then
            local row=create("Frame", {
                Size=UDim2.new(1,-4,0,43), BackgroundColor3=Color3.fromRGB(48,37,65),
                BorderSizePixel=0
            },catalogFrame)
            Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
            create("TextLabel", {
                Size=UDim2.new(1,-62,1,0), Position=UDim2.fromOffset(7,0),
                BackgroundTransparency=1, Text=item.name.."  ["..item.rarity.."]",
                TextColor3=Color3.new(1,1,1), Font=Enum.Font.Gotham,
                TextSize=11, TextXAlignment=Enum.TextXAlignment.Left
            },row)
            local addButton=create("TextButton", {
                Size=UDim2.fromOffset(46,27), Position=UDim2.new(1,-53,0.5,-13),
                BackgroundColor3=Color3.fromRGB(132,67,195), Text="ADD",
                TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=11
            },row)
            addButton.MouseButton1Click:Connect(function() add(item) end)
        end
    end
    task.defer(function()
        catalogFrame.CanvasSize=UDim2.fromOffset(0,catalogLayout.AbsoluteContentSize.Y+12)
    end)
end

for _, name in ipairs(categories) do
    local width = name=="Brainrot God" and 100 or 68
    local button=create("TextButton", {
        Size=UDim2.fromOffset(width,30), BackgroundColor3=Color3.fromRGB(67,48,91),
        Text=name, TextColor3=Color3.new(1,1,1), Font=Enum.Font.Gotham, TextSize=10
    },catBar)
    button.MouseButton1Click:Connect(function()
        category=name
        refreshCatalog()
    end)
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    searchText=search.Text
    refreshCatalog()
end)

local remove=create("TextButton", {
    Position=UDim2.new(0,14,1,-45), Size=UDim2.fromOffset(130,32),
    BackgroundColor3=Color3.fromRGB(111,57,82), Text="REMOVE LAST",
    TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=11
},main)
remove.MouseButton1Click:Connect(function()
    if #selected>0 then table.remove(selected,#selected) end
    refreshSlots()
end)

local clear=create("TextButton", {
    Position=UDim2.new(0,152,1,-45), Size=UDim2.fromOffset(110,32),
    BackgroundColor3=Color3.fromRGB(151,48,73), Text="CLEAR ALL",
    TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=11
},main)
clear.MouseButton1Click:Connect(function()
    table.clear(selected)
    refreshSlots()
end)

refreshCatalog()
refreshSlots()
