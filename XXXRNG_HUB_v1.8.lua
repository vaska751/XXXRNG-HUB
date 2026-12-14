-- XXXRNG HUB v1.8 | Steal a Brainrot | Xeno
-- Client-side helpers only. Server-owned actions may not be controllable locally.
-- AUTO GRAB attempts nearby ProximityPrompts whose ActionText/ObjectText contains "Steal".
-- It cannot bypass server checks, distance checks, cooldowns, or game-specific remotes.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove previous copy safely
local old = playerGui:FindFirstChild("XXXRNG_HUB")
if old then old:Destroy() end

local COLOR = Color3.fromRGB(160, 85, 240)
local DARK = Color3.fromRGB(22, 16, 31)
local PANEL = Color3.fromRGB(38, 27, 52)
local WHITE = Color3.fromRGB(245, 238, 255)

local gui = Instance.new("ScreenGui")
gui.Name = "XXXRNG_HUB"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 440)
main.Position = UDim2.new(0.5, -150, 0.5, -220)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local outline = Instance.new("UIStroke", main)
outline.Color = COLOR
outline.Thickness = 2

local title = Instance.new("TextButton")
title.Size = UDim2.new(1, -48, 0, 42)
title.Position = UDim2.fromOffset(10, 2)
title.BackgroundTransparency = 1
title.Text = "XXXRNG HUB"
title.TextColor3 = WHITE
title.Font = Enum.Font.GothamBlack
title.TextSize = 23
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 30)
close.Position = UDim2.new(1, -40, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(105, 45, 145)
close.Text = "X"
close.TextColor3 = WHITE
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 18)
subtitle.Position = UDim2.fromOffset(10, 43)
subtitle.BackgroundTransparency = 1
subtitle.Text = "STEAL A BRAINROT  •  XENO  •  v1.8"
subtitle.TextColor3 = Color3.fromRGB(185, 150, 215)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 18)
status.Position = UDim2.new(0, 10, 1, -20)
status.BackgroundTransparency = 1
status.Text = "READY — tap a switch"
status.TextColor3 = Color3.fromRGB(190, 155, 205)
status.Font = Enum.Font.Gotham
status.TextSize = 9
status.Parent = main

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -91)
list.Position = UDim2.fromOffset(10, 66)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = COLOR
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local state = {}
local connections = {}
local esp = {}
local closed = false
local baseSpeed = 16
local speedBoost = 32
local carryBoost = 60
local originalFov = Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView or 70
local autoGrabToken = 0
local speedConnection
local characterConnection
local playerConnections = {}
local cameraConnection
local inputChangedConnection

local function humanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function rootPart()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function report(message, isError)
    status.Text = message
    status.TextColor3 = isError and Color3.fromRGB(255, 115, 115)
        or Color3.fromRGB(195, 165, 235)
end

local function applySpeed()
    local hum = humanoid()
    if not hum or hum.Health <= 0 then return end

    local target = baseSpeed
    if state["AUTO CARRY"] then
        target = carryBoost
    elseif state["BOOST SPEED"] then
        target = speedBoost
    end

    pcall(function()
        hum.WalkSpeed = target
    end)
end

-- Re-apply local speed if the game resets WalkSpeed while a boost is enabled.
-- This remains client-side and cannot override server-authoritative movement.
if speedConnection then speedConnection:Disconnect() end
speedConnection = game:GetService("RunService").Heartbeat:Connect(function()
    if closed then return end
    if state["AUTO CARRY"] or state["BOOST SPEED"] then
        local hum = humanoid()
        if hum and hum.Health > 0 then
            local target = state["AUTO CARRY"] and carryBoost or speedBoost
            if math.abs(hum.WalkSpeed - target) > 0.1 then
                pcall(function() hum.WalkSpeed = target end)
            end
        end
    end
end)

local function clearESP()
    for plr, marker in pairs(esp) do
        if marker then marker:Destroy() end
        esp[plr] = nil
    end
end

local function addESP(plr)
    if plr == player or not plr.Character then return end
    -- Replace an old marker so it follows the player's newest character.
    if esp[plr] then
        esp[plr]:Destroy()
        esp[plr] = nil
    end
    local h = Instance.new("Highlight")
    h.Name = "XXXRNG_PlayerESP"
    h.Adornee = plr.Character
    h.FillColor = COLOR
    h.OutlineColor = WHITE
    h.FillTransparency = 0.65
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    -- Highlight must live under Workspace to render reliably.
    h.Parent = Workspace
    esp[plr] = h
end

local function setESP(on)
    clearESP()
    if on then
        for _, plr in ipairs(Players:GetPlayers()) do addESP(plr) end
    end
end

local function setAutoGrab(on)
    autoGrabToken += 1
    local myToken = autoGrabToken
    if not on then
        report("AUTO GRAB OFF")
        return
    end

    task.spawn(function()
        while not closed and state["AUTO GRAB"] and myToken == autoGrabToken do
            local root = rootPart()
            if root then
                for _, prompt in ipairs(Workspace:GetDescendants()) do
                    if myToken ~= autoGrabToken or not state["AUTO GRAB"] then break end
                    if prompt:IsA("ProximityPrompt") and prompt.Enabled then
                        local action = string.lower(prompt.ActionText or "")
                        local object = string.lower(prompt.ObjectText or "")
                        if string.find(action, "steal", 1, true)
                            or string.find(object, "steal", 1, true) then
                            local host = prompt.Parent
                            if host and host:IsA("Attachment") then host = host.Parent end
                            if host and host:IsA("BasePart") then
                                local maxDist = prompt.MaxActivationDistance or 10
                                if (root.Position - host.Position).Magnitude <= maxDist then
                                    if typeof(fireproximityprompt) == "function" then
                                        local ok = pcall(fireproximityprompt, prompt)
                                        if ok then report("AUTO GRAB: prompt triggered") end
                                    else
                                        report("AUTO GRAB: executor has no fireproximityprompt", true)
                                    end
                                    task.wait(0.35)
                                end
                            end
                        end
                    end
                end
            end
            task.wait(0.25)
        end
    end)
    report("AUTO GRAB ON — scanning nearby Steal prompts")
end

local function setInfiniteJump(on)
    if connections.jump then
        connections.jump:Disconnect()
        connections.jump = nil
    end

    if on then
        connections.jump = UIS.JumpRequest:Connect(function()
            local hum = humanoid()
            if not hum or hum.Health <= 0 then return end

            -- Do not force HumanoidStateType.Jumping: some mobile games react
            -- badly to repeated state changes. Re-request the normal jump instead.
            if hum.FloorMaterial == Enum.Material.Air then
                hum.Jump = true
            end
        end)
    end
end

local function setFov(on)
    local cam = Workspace.CurrentCamera
    if cam then cam.FieldOfView = on and 90 or originalFov end
end

local function setAntiRagdoll(on)
    local hum = humanoid()
    if not hum then
        report("ANTI RAGDOLL: character not ready", true)
        return
    end

    for _, name in ipairs({"FallingDown", "Ragdoll"}) do
        local enumState = Enum.HumanoidStateType[name]
        if enumState then
            pcall(function()
                hum:SetStateEnabled(enumState, not on)
            end)
        end
    end
end

local function addToggle(name, callback, note)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -2, 0, note and 54 or 42)
    row.BackgroundColor3 = PANEL
    row.BorderSizePixel = 0
    row.Parent = list
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -85, 0, note and 27 or 42)
    label.Position = UDim2.fromOffset(10, note and 1 or 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = WHITE
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Parent = row

    if note then
        local detail = Instance.new("TextLabel")
        detail.Size = UDim2.new(1, -20, 0, 18)
        detail.Position = UDim2.fromOffset(10, 29)
        detail.BackgroundTransparency = 1
        detail.Text = note
        detail.TextColor3 = Color3.fromRGB(185, 155, 205)
        detail.TextXAlignment = Enum.TextXAlignment.Left
        detail.Font = Enum.Font.Gotham
        detail.TextSize = 9
        detail.Parent = row
    end

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(58, 26)
    button.Position = UDim2.new(1, -68, 0.5, -13)
    button.BackgroundColor3 = Color3.fromRGB(75, 65, 85)
    button.Text = "OFF"
    button.TextColor3 = WHITE
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.Parent = row
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    state[name] = false
    button.Activated:Connect(function()
        state[name] = not state[name]
        button.Text = state[name] and "ON" or "OFF"
        button.BackgroundColor3 = state[name] and COLOR or Color3.fromRGB(75, 65, 85)
        local ok, err = pcall(callback, state[name])
        if ok then
            report(name .. (state[name] and " ON" or " OFF"))
        else
            report(name .. " ERROR: " .. tostring(err), true)
            warn("[XXXRNG HUB] " .. name .. ": " .. tostring(err))
        end
    end)
end

local function setAutoCarry(enabled)
    local hum = humanoid()
    if enabled and hum and not state["BOOST SPEED"] then
        -- Capture the actual pre-boost speed before AUTO CARRY changes it.
        baseSpeed = hum.WalkSpeed
    end
    applySpeed()
end

local function setBoostSpeed(enabled)
    local hum = humanoid()
    if enabled and hum and not state["AUTO CARRY"] then
        -- Capture the actual pre-boost speed before BOOST SPEED changes it.
        baseSpeed = hum.WalkSpeed
    end
    applySpeed()
end

addToggle("AUTO CARRY", setAutoCarry, "Uses the custom carry speed below")

-- Editable AUTO CARRY speed (client-side WalkSpeed setting).
local function addCarrySpeedControl()
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -2, 0, 44)
    row.BackgroundColor3 = PANEL
    row.BorderSizePixel = 0
    row.Parent = list
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -112, 1, 0)
    label.Position = UDim2.fromOffset(10, 0)
    label.BackgroundTransparency = 1
    label.Text = "CARRY SPEED"
    label.TextColor3 = WHITE
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Parent = row

    local input = Instance.new("TextBox")
    input.Size = UDim2.fromOffset(82, 28)
    input.Position = UDim2.new(1, -92, 0.5, -14)
    input.BackgroundColor3 = Color3.fromRGB(65, 45, 85)
    input.TextColor3 = WHITE
    input.PlaceholderColor3 = Color3.fromRGB(205, 185, 220)
    input.PlaceholderText = "16-100"
    input.Text = tostring(carryBoost)
    input.ClearTextOnFocus = false
    input.Font = Enum.Font.GothamBold
    input.TextSize = 12
    input.Parent = row
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 7)

    local function commit()
        local value = tonumber(input.Text)
        if not value then
            input.Text = tostring(carryBoost)
            report("CARRY SPEED: enter a number", true)
            return
        end
        carryBoost = math.clamp(math.floor(value), 16, 100)
        input.Text = tostring(carryBoost)
        if state["AUTO CARRY"] then applySpeed() end
        report("CARRY SPEED SET TO " .. carryBoost)
    end
    input.FocusLost:Connect(commit)
end

addCarrySpeedControl()
addToggle("BOOST SPEED", setBoostSpeed, "Local WalkSpeed boost")
addToggle("INFINITE JUMP", setInfiniteJump)
addToggle("ANTI RAGDOLL", setAntiRagdoll, "Disables local fall/ragdoll states when possible")
addToggle("ESP PLAYERS", setESP)
addToggle("FIELD OF VIEW", setFov, "Wider camera view while ON")
addToggle("AUTO GRAB", setAutoGrab, "Attempts nearby prompts containing 'Steal'")
addToggle("UNWALK ANIM", function()
    report("UNWALK ANIM unavailable: needs a game-compatible animation ID", true)
end, "Not active without a compatible animation ID")

-- Keep ESP current when players respawn/join.
local function watchPlayer(plr)
    if playerConnections[plr] then
        playerConnections[plr]:Disconnect()
    end
    playerConnections[plr] = plr.CharacterAdded:Connect(function()
        task.wait(0.8)
        if not closed and state["ESP PLAYERS"] then addESP(plr) end
    end)
end
for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
connections.playerAdded = Players.PlayerAdded:Connect(watchPlayer)
connections.playerRemoving = Players.PlayerRemoving:Connect(function(plr)
    if playerConnections[plr] then
        playerConnections[plr]:Disconnect()
        playerConnections[plr] = nil
    end
    if esp[plr] then esp[plr]:Destroy(); esp[plr] = nil end
end)

characterConnection = player.CharacterAdded:Connect(function()
    task.wait(1)
    local hum = humanoid()
    if hum then
        -- A respawn creates a new Humanoid; capture its normal speed as the new baseline.
        baseSpeed = hum.WalkSpeed
        applySpeed()
        if state["ANTI RAGDOLL"] then setAntiRagdoll(true) end
    end
    if state["ESP PLAYERS"] then setESP(true) end
end)

-- Drag window on touch and mouse.
local dragging, dragInput, dragStart, startPos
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
inputChangedConnection = UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

cameraConnection = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    local cam = Workspace.CurrentCamera
    if cam then
        originalFov = cam.FieldOfView
        if state["FIELD OF VIEW"] then cam.FieldOfView = 90 end
    end
end)

close.Activated:Connect(function()
    closed = true
    autoGrabToken += 1
    if connections.jump then connections.jump:Disconnect(); connections.jump = nil end
    if speedConnection then speedConnection:Disconnect(); speedConnection = nil end
    if characterConnection then characterConnection:Disconnect(); characterConnection = nil end
    if inputChangedConnection then inputChangedConnection:Disconnect(); inputChangedConnection = nil end
    if cameraConnection then cameraConnection:Disconnect(); cameraConnection = nil end
    for plr, conn in pairs(playerConnections) do
        if conn then conn:Disconnect() end
        playerConnections[plr] = nil
    end
    for _, conn in pairs(connections) do
        if typeof(conn) == "RBXScriptConnection" then conn:Disconnect() end
    end
    clearESP()
    local hum = humanoid()
    if hum then
        hum.WalkSpeed = baseSpeed
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        end)
    end
    local cam = Workspace.CurrentCamera
    if cam then cam.FieldOfView = originalFov end
    gui:Destroy()
end)

print("[XXXRNG HUB v1.8] Loaded. Client-side options only; server checks still apply.")
