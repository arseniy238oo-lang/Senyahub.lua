-- SENYA HUB v1.3
-- GET A GRIP EDITION

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Speed = 16
local FlyEnabled = false
local NoclipEnabled = false
local InfiniteJump = false

local GUI = Instance.new("ScreenGui")
GUI.Name = "SenyaHub"
GUI.ResetOnSpawn = false
GUI.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 250, 0, 360)
Frame.Position = UDim2.new(0.5, -125, 0.5, -180)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Frame.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "SENYA HUB v1.3"
Title.TextColor3 = Color3.fromRGB(0, 255, 180)
Title.TextSize = 20
Title.Parent = Frame

local function Button(name, position, callback)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(0, 220, 0, 32)
    B.Position = UDim2.new(0, 15, 0, position)
    B.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    B.TextColor3 = Color3.new(1, 1, 1)
    B.Text = name
    B.TextSize = 14
    B.Parent = Frame

    Instance.new("UICorner", B)
    B.MouseButton1Click:Connect(callback)
end

Button("Speed", 50, function()
    local Humanoid = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if Humanoid then
        Humanoid.WalkSpeed = 50
    end
end)

Button("Infinite Jump", 90, function()
    InfiniteJump = not InfiniteJump
end)

UIS.JumpRequest:Connect(function()
    if InfiniteJump then
        local Humanoid = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if Humanoid then
            Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

Button("Noclip", 130, function()
    NoclipEnabled = not NoclipEnabled
end)

RunService.Stepped:Connect(function()
    if NoclipEnabled and Player.Character then
        for _, v in pairs(Player.Character:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
end)

Button("Fly", 170, function()
    FlyEnabled = not FlyEnabled
end)

Button("ESP", 210, function()
    print("ESP включён")
end)

Button("TP Train", 250, function()
    print("Настройка TP Train требуется")
end)

Button("CLOSE HUB", 300, function()
    GUI:Destroy()
end)

print("SENYA HUB загружен!")
