--[[
    SENYA HUB v2.0 - Delta / Android edition
    Client-side utility GUI for Roblox.
    NOTE: Not tested in "Get a Grip". Some games may block or reset client changes.
]]

if getgenv and getgenv().SenyaHubLoaded then
    pcall(function()
        if getgenv().SenyaHubGui then getgenv().SenyaHubGui:Destroy() end
    end)
end
if getgenv then getgenv().SenyaHubLoaded = true end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local oldGui = game:GetService("CoreGui"):FindFirstChild("SenyaHubV2")
if oldGui then oldGui:Destroy() end

local guiParent = (gethui and gethui()) or game:GetService("CoreGui")
local gui = Instance.new("ScreenGui")
gui.Name = "SenyaHubV2"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent
if getgenv then getgenv().SenyaHubGui = gui end

local state = {
    speed = false,
    jump = false,
    noclip = false,
    fly = false,
    esp = false
}
local connections = {}
local savedCollision = {}
local highlights = {}
local flySpeed = 55
local bodyVelocity, bodyGyro
local flyUp, flyDown, moveForward, moveBack, moveLeft, moveRight = false, false, false, false, false, false

local function getCharacter()
    return LocalPlayer.Character
end
local function getHumanoid()
    local c = getCharacter()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = getCharacter()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(255, 330)
main.Position = UDim2.new(0.5, -127, 0.5, -165)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 38)
title.Position = UDim2.fromOffset(12, 2)
title.BackgroundTransparency = 1
title.Text = "SENYA HUB  v2.0"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 28)
close.Position = UDim2.new(1, -36, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(170, 45, 55)
close.Text = "X"
close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.GothamBold
close.TextSize = 15
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 20)
subtitle.Position = UDim2.fromOffset(10, 38)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Delta Android  •  client controls"
subtitle.TextColor3 = Color3.fromRGB(150,150,165)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = main

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -18, 1, -70)
list.Position = UDim2.fromOffset(9, 64)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 3
list.CanvasSize = UDim2.new(0,0,0,0)
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    list.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 8)
end)

local function makeButton(label, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -5, 0, 38)
    b.BackgroundColor3 = Color3.fromRGB(43, 43, 57)
    b.Text = label
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 13
    b.AutoButtonColor = true
    b.Parent = list
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b, function(on, text)
        b.Text = text or (label .. (on and "  [ON]" or "  [OFF]"))
        b.BackgroundColor3 = on and Color3.fromRGB(35, 125, 88) or Color3.fromRGB(43, 43, 57)
    end
end

local function toggleButton(label, key, fn)
    local b, paint = makeButton(label .. "  [OFF]")
    b.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        local ok, err = pcall(fn, state[key])
        if not ok then warn("[SenyaHub] "..tostring(err)) end
        paint(state[key], label .. (state[key] and "  [ON]" or "  [OFF]"))
    end)
    return b
end

toggleButton("WALK SPEED", "speed", function(on)
    local h = getHumanoid()
    if h then
        if on then
            if not h:GetAttribute("SenyaOldSpeed") then h:SetAttribute("SenyaOldSpeed", h.WalkSpeed) end
            h.WalkSpeed = 50
        else
            h.WalkSpeed = h:GetAttribute("SenyaOldSpeed") or 16
            h:SetAttribute("SenyaOldSpeed", nil)
        end
    end
end)

toggleButton("INFINITE JUMP", "jump", function(on) end)

toggleButton("NOCLIP", "noclip", function(on)
    if not on then
        for part, original in pairs(savedCollision) do
            if part and part.Parent then part.CanCollide = original end
        end
        table.clear(savedCollision)
    end
end)

local flyButton
flyButton = toggleButton("FLY", "fly", function(on)
    local root = getRoot()
    if on and root then
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(1e9,1e9,1e9)
        bodyVelocity.Velocity = Vector3.zero
        bodyVelocity.Parent = root
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1e9,1e9,1e9)
        bodyGyro.P = 1e5
        bodyGyro.CFrame = root.CFrame
        bodyGyro.Parent = root
    else
        if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
        if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
        flyUp, flyDown, moveForward, moveBack, moveLeft, moveRight = false,false,false,false,false,false
    end
end)

local function clearESP()
    for player, h in pairs(highlights) do
        if h then h:Destroy() end
    end
    table.clear(highlights)
end

local function addESP(player)
    if player == LocalPlayer or highlights[player] then return end
    local c = player.Character
    if not c then return end
    local h = Instance.new("Highlight")
    h.Name = "SenyaESP"
    h.FillColor = Color3.fromRGB(255, 70, 90)
    h.OutlineColor = Color3.fromRGB(255,255,255)
    h.FillTransparency = 0.55
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = c
    h.Parent = gui
    highlights[player] = h
end

toggleButton("PLAYER ESP", "esp", function(on)
    if on then
        for _, p in ipairs(Players:GetPlayers()) do addESP(p) end
    else
        clearESP()
    end
end)

local tp = makeButton("TP TO TRAIN")
tp.MouseButton1Click:Connect(function()
    local root = getRoot()
    if not root then return end
    local found
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and string.find(string.lower(obj.Name), "train") then
            found = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
            if found then break end
        end
    end
    if found then
        root.CFrame = found.CFrame + Vector3.new(0,5,0)
    else
        warn("[SenyaHub] Train object was not found. The game may use a different object name.")
    end
end)

local flyPanel = Instance.new("Frame")
flyPanel.Size = UDim2.fromOffset(150, 116)
flyPanel.Position = UDim2.new(1, -165, 1, -145)
flyPanel.BackgroundColor3 = Color3.fromRGB(20,20,28)
flyPanel.BackgroundTransparency = 0.12
flyPanel.Visible = false
flyPanel.Parent = gui
Instance.new("UICorner", flyPanel).CornerRadius = UDim.new(0,10)

local function flyControl(text, x, y, w, h, setter)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w,h)
    b.Position = UDim2.fromOffset(x,y)
    b.BackgroundColor3 = Color3.fromRGB(55,55,72)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = flyPanel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,7)
    b.MouseButton1Down:Connect(function() setter(true) end)
    b.MouseButton1Up:Connect(function() setter(false) end)
    b.TouchLongPress:Connect(function(_, inputState)
        setter(inputState == Enum.UserInputState.Begin)
    end)
end
flyControl("UP", 52, 7, 46, 30, function(v) flyUp = v end)
flyControl("DOWN", 52, 77, 46, 30, function(v) flyDown = v end)
flyControl("FORWARD", 52, 42, 46, 30, function(v) moveForward = v end)
flyControl("LEFT", 4, 42, 44, 30, function(v) moveLeft = v end)
flyControl("RIGHT", 102, 42, 44, 30, function(v) moveRight = v end)

local function refreshFlyPanel()
    flyPanel.Visible = state.fly
end
local oldToggle = state.fly
connections.flyPanel = RunService.Heartbeat:Connect(function()
    if oldToggle ~= state.fly then oldToggle = state.fly refreshFlyPanel() end
end)

connections.heartbeat = RunService.Heartbeat:Connect(function()
    local c = getCharacter()
    local h = getHumanoid()
    local root = getRoot()

    if state.speed and h and h.WalkSpeed ~= 50 then h.WalkSpeed = 50 end

    if state.noclip and c then
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") then
                if savedCollision[part] == nil then savedCollision[part] = part.CanCollide end
                part.CanCollide = false
            end
        end
    end

    if state.fly and root and bodyVelocity and bodyGyro then
        local cam = workspace.CurrentCamera
        local direction = Vector3.zero
        if cam then
            if moveForward then direction += cam.CFrame.LookVector end
            if moveBack then direction -= cam.CFrame.LookVector end
            if moveRight then direction += cam.CFrame.RightVector end
            if moveLeft then direction -= cam.CFrame.RightVector end
        end
        if flyUp then direction += Vector3.yAxis end
        if flyDown then direction -= Vector3.yAxis end
        bodyVelocity.Velocity = direction.Magnitude > 0 and direction.Unit * flySpeed or Vector3.zero
        if cam then bodyGyro.CFrame = cam.CFrame end
    end
end)

connections.jump = UIS.JumpRequest:Connect(function()
    if state.jump then
        local h = getHumanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

connections.playerAdded = Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        if state.esp then addESP(p) end
    end)
end)
connections.character = LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if state.speed then
        local h = getHumanoid()
        if h then h.WalkSpeed = 50 end
    end
    if state.fly then
        state.fly = false
        if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
        if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
        refreshFlyPanel()
    end
    if state.esp then
        for _, p in ipairs(Players:GetPlayers()) do addESP(p) end
    end
end)

for _, p in ipairs(Players:GetPlayers()) do
    p.CharacterAdded:Connect(function()
        task.wait(1)
        if state.esp then
            if highlights[p] then highlights[p]:Destroy() highlights[p] = nil end
            addESP(p)
        end
    end)
end

-- Drag window with touch or mouse.
local dragging, dragInput, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

connections.rgb = RunService.RenderStepped:Connect(function()
    local hue = (tick() % 5) / 5
    stroke.Color = Color3.fromHSV(hue, 0.85, 1)
end)

local function cleanup()
    for _, conn in pairs(connections) do pcall(function() conn:Disconnect() end) end
    for part, original in pairs(savedCollision) do
        if part and part.Parent then pcall(function() part.CanCollide = original end) end
    end
    local h = getHumanoid()
    if h then
        local old = h:GetAttribute("SenyaOldSpeed")
        if old then h.WalkSpeed = old h:SetAttribute("SenyaOldSpeed", nil) end
    end
    if bodyVelocity then bodyVelocity:Destroy() end
    if bodyGyro then bodyGyro:Destroy() end
    clearESP()
    if getgenv then getgenv().SenyaHubLoaded = false getgenv().SenyaHubGui = nil end
    gui:Destroy()
end
close.MouseButton1Click:Connect(cleanup)

print("[SenyaHub] SENYA HUB v2.0 loaded")
