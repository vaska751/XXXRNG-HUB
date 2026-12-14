-- XXXRNG HUB | Steal a Brainrot | Xeno
-- Client-side utility GUI. Some game-specific mechanics may differ by game update.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Clean up an older copy
pcall(function()
    PlayerGui:FindFirstChild("XXXRNG_HUB"):Destroy()
end)

local gui = Instance.new("ScreenGui")
gui.Name = "XXXRNG_HUB"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

local purple = Color3.fromRGB(155, 75, 235)
local dark = Color3.fromRGB(22, 16, 31)
local panel = Color3.fromRGB(35, 25, 48)
local white = Color3.fromRGB(245, 238, 255)

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(290, 430)
main.Position = UDim2.new(0.5, -145, 0.5, -215)
main.BackgroundColor3 = dark
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = purple
stroke.Thickness = 2
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -48, 0, 44)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "XXXRNG HUB"
title.TextColor3 = white
title.Font = Enum.Font.GothamBlack
title.TextSize = 23
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 30)
close.Position = UDim2.new(1, -40, 0, 9)
close.BackgroundColor3 = Color3.fromRGB(105, 45, 145)
close.Text = "X"
close.TextColor3 = white
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)
close.MouseButton1Click:Connect(function()
    autoGrabRunning = false
    if connections.jump then connections.jump:Disconnect() end
    setESP(false)
    gui:Destroy()
end)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 20)
subtitle.Position = UDim2.fromOffset(10, 44)
subtitle.BackgroundTransparency = 1
subtitle.Text = "STEAL A BRAINROT  •  XENO"
subtitle.TextColor3 = Color3.fromRGB(180, 145, 210)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = main

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -82)
list.Position = UDim2.fromOffset(10, 72)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = purple
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 6)
end)

-- Drag the window
local dragging, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local states = {}
local connections = {}
local espObjects = {}
local originalFov = (Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView) or 70
local speedValue = 32
local carrySpeedValue = 60
local originalWalkSpeed = 16
local autoGrabRunning = false
local ragdollStates = {
    Enum.HumanoidStateType.FallingDown,
    Enum.HumanoidStateType.Ragdoll,
}

local function getHumanoid()
    local character = LocalPlayer.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function clearESP()
    for player, object in pairs(espObjects) do
        if object then object:Destroy() end
        espObjects[player] = nil
    end
end

local function addESP(player)
    if player == LocalPlayer or espObjects[player] then return end
    local character = player.Character
    if not character then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "XXXRNG_ESP"
    highlight.FillColor = purple
    highlight.OutlineColor = Color3.fromRGB(230, 205, 255)
    highlight.FillTransparency = 0.65
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = character
    highlight.Parent = gui
    espObjects[player] = highlight
end

local function setESP(enabled)
    clearESP()
    if not enabled then return end
    for _, player in ipairs(Players:GetPlayers()) do addESP(player) end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.7)
        if states["ESP PLAYERS"] then addESP(player) end
    end)
end)
Players.PlayerRemoving:Connect(function(player)
    if espObjects[player] then espObjects[player]:Destroy() end
    espObjects[player] = nil
end)

local function applyMovementSpeed()
    local hum = getHumanoid()
    if not hum then return end
    if states["AUTO CARRY"] then
        hum.WalkSpeed = carrySpeedValue
    elseif states["BOOST SPEED"] then
        hum.WalkSpeed = speedValue
    else
        hum.WalkSpeed = originalWalkSpeed
    end
end

local function setSpeed(_enabled)
    applyMovementSpeed()
end

local function setAutoCarry(_enabled)
    applyMovementSpeed()
end

local function setAntiRagdoll(enabled)
    local hum = getHumanoid()
    if not hum then return end
    for _, state in ipairs(ragdollStates) do
        pcall(function()
            hum:SetStateEnabled(state, not enabled)
        end)
    end
end

local function setAutoGrab(enabled)
    autoGrabRunning = enabled
    if not enabled then return end
    task.spawn(function()
        local lastTriggered = {}
        while autoGrabRunning and gui.Parent do
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if root then
                for _, item in ipairs(Workspace:GetDescendants()) do
                    if not autoGrabRunning then break end
                    if item:IsA("ProximityPrompt") and item.Enabled then
                        -- The supplied clip shows an "E / Steal" prompt.
                        -- Ignore unrelated prompts such as doors or buttons.
                        local actionText = string.lower(tostring(item.ActionText or ""))
                        local objectText = string.lower(tostring(item.ObjectText or ""))
                        local isStealPrompt =
                            string.find(actionText, "steal", 1, true) ~= nil
                            or string.find(objectText, "steal", 1, true) ~= nil
                        if isStealPrompt then
                        local part = item.Parent
                        if part and part:IsA("Attachment") then part = part.Parent end
                        if part and part:IsA("BasePart") then
                            local distance = (root.Position - part.Position).Magnitude
                            local maxDistance = item.MaxActivationDistance or 10
                            if distance <= maxDistance and not lastTriggered[item] then
                                lastTriggered[item] = true
                                pcall(function()
                                    if typeof(fireproximityprompt) == "function" then
                                        fireproximityprompt(item)
                                    else
                                        item:InputHoldBegin()
                                        task.wait(math.max(item.HoldDuration, 0.1))
                                        item:InputHoldEnd()
                                    end
                                end)
                                task.wait(0.12)
                            end
                        end
                        end -- isStealPrompt
                    end
                end
            end
            task.wait(0.2)
        end
    end)
end

local function setInfiniteJump(enabled)
    if connections.jump then connections.jump:Disconnect() connections.jump = nil end
    if enabled then
        connections.jump = UIS.JumpRequest:Connect(function()
            local hum = getHumanoid()
            if hum and hum.Health > 0 then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end

local function setFOV(enabled)
    local camera = Workspace.CurrentCamera
    if not camera then return end
    camera.FieldOfView = enabled and 90 or originalFov
end

local function makeRow(name, callback, note)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -2, 0, note and 54 or 42)
    row.BackgroundColor3 = panel
    row.BorderSizePixel = 0
    row.Parent = list
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -82, 0, note and 27 or 42)
    label.Position = UDim2.fromOffset(10, note and 2 or 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = white
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Parent = row

    if note then
        local info = Instance.new("TextLabel")
        info.Size = UDim2.new(1, -20, 0, 18)
        info.Position = UDim2.fromOffset(10, 29)
        info.BackgroundTransparency = 1
        info.Text = note
        info.TextXAlignment = Enum.TextXAlignment.Left
        info.TextColor3 = Color3.fromRGB(190, 155, 205)
        info.Font = Enum.Font.Gotham
        info.TextSize = 9
        info.Parent = row
    end

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(58, 26)
    button.Position = UDim2.new(1, -68, 0.5, -13)
    button.BackgroundColor3 = Color3.fromRGB(75, 65, 85)
    button.Text = "OFF"
    button.TextColor3 = white
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.Parent = row
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    states[name] = false
    button.MouseButton1Click:Connect(function()
        states[name] = not states[name]
        button.Text = states[name] and "ON" or "OFF"
        button.BackgroundColor3 = states[name] and purple or Color3.fromRGB(75, 65, 85)
        local ok, err = pcall(callback, states[name])
        if not ok then warn("[XXXRNG HUB] " .. name .. ": " .. tostring(err)) end
    end)
end

makeRow("AUTO CARRY", setAutoCarry, "Fast run while ON; normal speed when OFF")
makeRow("BOOST SPEED", setSpeed)
makeRow("INFINITE JUMP", setInfiniteJump)
makeRow("ANTI RAGDOLL", setAntiRagdoll, "Disables local ragdoll/fall states when possible")
makeRow("ESP PLAYERS", setESP)
makeRow("FIELD OF VIEW", setFOV)
makeRow("AUTO GRAB", setAutoGrab, "Triggers nearby ProximityPrompts automatically")
makeRow("UNWALK ANIM", function(on)
    warn("[XXXRNG HUB] Unwalk Anim needs the game's animation asset/API.")
end, "Game-specific: not connected")

-- Reapply local movement options after respawn.
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    local hum = getHumanoid()
    if hum then originalWalkSpeed = hum.WalkSpeed end
    if states["ANTI RAGDOLL"] then setAntiRagdoll(true) end
    applyMovementSpeed()
end)

print("XXXRNG HUB loaded.")
