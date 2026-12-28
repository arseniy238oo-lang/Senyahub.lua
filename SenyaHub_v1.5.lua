-- SENYA HUB v1.5 - GET A GRIP EDITION
-- For a Roblox Studio LocalScript in your own experience.
-- Place in StarterPlayer > StarterPlayerScripts.
-- Client-side tools may not work in other people's experiences or with server-authoritative systems.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("SenyaHub")
if old then old:Destroy() end

local state = {
    speed = false,
    jump = false,
    noclip = false,
    fly = false,
    esp = false,
}
local normalSpeed = 16
local boostedSpeed = 50
local flySpeed = 55
local savedCollisions = {}
local highlights = {}
local flyConnection
local bodyVelocity
local bodyGyro

local gui = Instance.new("ScreenGui")
gui.Name = "SenyaHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(270, 430)
frame.Position = UDim2.new(0.5, -135, 0.5, -215)
frame.BackgroundColor3 = Color3.fromRGB(22, 22, 35)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(0, 255, 180)
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -18, 0, 44)
title.Position = UDim2.fromOffset(9, 4)
title.BackgroundTransparency = 1
title.Text = "SENYA HUB v1.5"
title.TextColor3 = Color3.fromRGB(0, 255, 180)
title.Font = Enum.Font.GothamBold
title.TextSize = 21
title.Parent = frame

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 20)
subtitle.Position = UDim2.fromOffset(10, 42)
subtitle.BackgroundTransparency = 1
subtitle.Text = "GET A GRIP EDITION"
subtitle.TextColor3 = Color3.fromRGB(180, 180, 200)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = frame

local function getCharacter()
    return player.Character
end

local function getHumanoid()
    local character = getCharacter()
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local character = getCharacter()
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function makeButton(text, y, height)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, height or 38)
    button.Position = UDim2.fromOffset(12, y)
    button.BackgroundColor3 = Color3.fromRGB(47, 47, 67)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.AutoButtonColor = true
    button.Parent = frame
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    return button
end

local function setToggle(button, label, enabled)
    button.Text = label .. (enabled and "  [ON]" or "  [OFF]")
    button.BackgroundColor3 = enabled
        and Color3.fromRGB(0, 125, 95)
        or Color3.fromRGB(47, 47, 67)
end

-- Drag the window with touch or mouse.
local dragging = false
local dragInput
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

-- Speed
local speedButton = makeButton("Speed [OFF]", 72)
setToggle(speedButton, "Speed", false)
speedButton.Activated:Connect(function()
    state.speed = not state.speed
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = state.speed and boostedSpeed or normalSpeed
    end
    setToggle(speedButton, "Speed", state.speed)
end)

-- Infinite jump
local jumpButton = makeButton("Infinite Jump [OFF]", 116)
setToggle(jumpButton, "Infinite Jump", false)
jumpButton.Activated:Connect(function()
    state.jump = not state.jump
    setToggle(jumpButton, "Infinite Jump", state.jump)
end)

UIS.JumpRequest:Connect(function()
    if state.jump then
        local humanoid = getHumanoid()
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- Noclip; remember and restore each part's original collision setting.
local noclipButton = makeButton("Noclip [OFF]", 160)
setToggle(noclipButton, "Noclip", false)
noclipButton.Activated:Connect(function()
    state.noclip = not state.noclip
    if not state.noclip then
        for part, canCollide in pairs(savedCollisions) do
            if part and part.Parent then
                part.CanCollide = canCollide
            end
        end
        table.clear(savedCollisions)
    end
    setToggle(noclipButton, "Noclip", state.noclip)
end)

RunService.Stepped:Connect(function()
    if state.noclip then
        local character = getCharacter()
        if character then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if savedCollisions[part] == nil then
                        savedCollisions[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- Fly with on-screen directional controls.
local flyButton = makeButton("Fly [OFF]", 204)
setToggle(flyButton, "Fly", false)

local flyControls = Instance.new("Frame")
flyControls.Size = UDim2.fromOffset(170, 112)
flyControls.Position = UDim2.new(1, -182, 1, -124)
flyControls.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
flyControls.BackgroundTransparency = 0.12
flyControls.Visible = false
flyControls.Parent = gui
Instance.new("UICorner", flyControls).CornerRadius = UDim.new(0, 12)

local move = {forward = false, back = false, left = false, right = false, up = false, down = false}
local function flyControlButton(label, x, y, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(48, 32)
    b.Position = UDim2.fromOffset(x, y)
    b.Text = label
    b.TextColor3 = Color3.new(1, 1, 1)
    b.BackgroundColor3 = Color3.fromRGB(55, 65, 90)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = flyControls
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    local function setDown(value) move[key] = value end
    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then setDown(true) end
    end)
    b.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then setDown(false) end
    end)
end

flyControlButton("↑", 60, 4, "forward")
flyControlButton("←", 8, 40, "left")
flyControlButton("↓", 60, 40, "back")
flyControlButton("→", 112, 40, "right")
flyControlButton("+", 112, 4, "up")
flyControlButton("−", 8, 4, "down")

local function stopFly()
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
    local humanoid = getHumanoid()
    if humanoid then humanoid.PlatformStand = false end
    flyControls.Visible = false
    table.clear(move)
    move.forward, move.back, move.left, move.right, move.up, move.down = false, false, false, false, false, false
end

local function startFly()
    local root = getRoot()
    local humanoid = getHumanoid()
    if not root or not humanoid then
        state.fly = false
        setToggle(flyButton, "Fly", false)
        return
    end
    flyControls.Visible = true
    humanoid.PlatformStand = true
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bodyGyro.P = 9000
    bodyGyro.CFrame = root.CFrame
    bodyGyro.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        local currentRoot = getRoot()
        local camera = workspace.CurrentCamera
        if not currentRoot or not camera or not bodyVelocity or not bodyGyro then
            stopFly()
            state.fly = false
            setToggle(flyButton, "Fly", false)
            return
        end
        local direction = Vector3.zero
        if move.forward then direction += camera.CFrame.LookVector end
        if move.back then direction -= camera.CFrame.LookVector end
        if move.right then direction += camera.CFrame.RightVector end
        if move.left then direction -= camera.CFrame.RightVector end
        if move.up then direction += Vector3.yAxis end
        if move.down then direction -= Vector3.yAxis end
        bodyVelocity.Velocity = direction.Magnitude > 0 and direction.Unit * flySpeed or Vector3.zero
        bodyGyro.CFrame = camera.CFrame
    end)
end

flyButton.Activated:Connect(function()
    state.fly = not state.fly
    setToggle(flyButton, "Fly", state.fly)
    if state.fly then startFly() else stopFly() end
end)

-- ESP for other players using Roblox Highlight instances.
local function clearESP()
    for _, highlight in pairs(highlights) do
        if highlight then highlight:Destroy() end
    end
    table.clear(highlights)
end

local function addESP(target)
    if target == player or not target.Character then return end
    local character = target.Character
    if highlights[target] then highlights[target]:Destroy() end
    local highlight = Instance.new("Highlight")
    highlight.Name = "SenyaESP"
    highlight.FillColor = Color3.fromRGB(0, 255, 180)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.55
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = character
    highlight.Parent = gui
    highlights[target] = highlight
end

local espButton = makeButton("ESP [OFF]", 248)
setToggle(espButton, "ESP", false)
espButton.Activated:Connect(function()
    state.esp = not state.esp
    if state.esp then
        for _, target in ipairs(Players:GetPlayers()) do addESP(target) end
    else
        clearESP()
    end
    setToggle(espButton, "ESP", state.esp)
end)

Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function()
        if state.esp then task.wait(0.5); addESP(target) end
    end)
end)

Players.PlayerRemoving:Connect(function(target)
    if highlights[target] then highlights[target]:Destroy(); highlights[target] = nil end
end)

-- Search Workspace descendants for a model or part with "train" in its name.
local tpButton = makeButton("TP TRAIN", 292)
tpButton.Activated:Connect(function()
    local root = getRoot()
    if not root then return end
    local found
    for _, item in ipairs(workspace:GetDescendants()) do
        if string.find(string.lower(item.Name), "train", 1, true) then
            if item:IsA("Model") then
                found = item:GetPivot()
                break
            elseif item:IsA("BasePart") then
                found = item.CFrame
                break
            end
        end
    end
    if found then
        root.CFrame = found + Vector3.new(0, 5, 0)
    else
        warn("SENYA HUB: train not found. The train may have a different name.")
    end
end)

local closeButton = makeButton("CLOSE HUB", 336)
closeButton.BackgroundColor3 = Color3.fromRGB(150, 45, 55)
closeButton.Activated:Connect(function()
    state.fly = false
    stopFly()
    state.noclip = false
    for part, canCollide in pairs(savedCollisions) do
        if part and part.Parent then part.CanCollide = canCollide end
    end
    clearESP()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = normalSpeed
        humanoid.PlatformStand = false
    end
    gui:Destroy()
end)

-- Restore character movement when respawning.
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = state.speed and boostedSpeed or normalSpeed
    end
    if state.fly then
        state.fly = false
        stopFly()
        setToggle(flyButton, "Fly", false)
    end
end)

-- Subtle animated RGB outline.
task.spawn(function()
    local hue = 0
    while gui.Parent do
        hue = (hue + 0.003) % 1
        stroke.Color = Color3.fromHSV(hue, 1, 1)
        task.wait(0.03)
    end
end)

print("SENYA HUB v1.5 loaded")
