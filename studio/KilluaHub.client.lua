-- KILLUA HUB | Lite v0.2.0
-- Para uma experiência Roblox sua.
-- Instale como LocalScript em StarterPlayer > StarterPlayerScripts.
-- Interface leve: sem imagens, gradientes, loops ou animações.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("KilluaHubLite")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "KilluaHubLite"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = object
end

local toggle = Instance.new("TextButton")
toggle.Name = "OpenButton"
toggle.Size = UDim2.fromOffset(42, 42)
toggle.Position = UDim2.new(0, 10, 0.5, -21)
toggle.BackgroundColor3 = Color3.fromRGB(22, 30, 48)
toggle.TextColor3 = Color3.fromRGB(90, 190, 255)
toggle.Text = "K"
toggle.TextSize = 20
toggle.Font = Enum.Font.GothamBold
toggle.Parent = gui
corner(toggle, 9)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(210, 154)
panel.Position = UDim2.new(0, 60, 0.5, -77)
panel.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
corner(panel, 8)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 155, 225)
stroke.Thickness = 1
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -42, 0, 32)
title.Position = UDim2.fromOffset(10, 4)
title.BackgroundTransparency = 1
title.Text = "KILLUA HUB LITE"
title.TextColor3 = Color3.fromRGB(100, 190, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 28)
close.Position = UDim2.new(1, -33, 0, 4)
close.BackgroundTransparency = 1
close.Text = "×"
close.TextColor3 = Color3.fromRGB(230, 235, 245)
close.TextSize = 20
close.Font = Enum.Font.Gotham
close.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 22)
status.Position = UDim2.fromOffset(10, 38)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(205, 215, 230)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = panel

local speed = 16
local function applySpeed()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.WalkSpeed = speed end
    status.Text = "Velocidade: " .. speed
end

local function makeButton(text, x, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(58, 34)
    b.Position = UDim2.fromOffset(x, 78)
    b.BackgroundColor3 = Color3.fromRGB(34, 48, 70)
    b.TextColor3 = Color3.fromRGB(240, 245, 255)
    b.Text = text
    b.TextSize = 12
    b.Font = Enum.Font.GothamSemibold
    b.Parent = panel
    corner(b, 6)
    b.Activated:Connect(callback)
end

makeButton("-2", 10, function()
    speed = math.clamp(speed - 2, 8, 32)
    applySpeed()
end)

makeButton("+2", 76, function()
    speed = math.clamp(speed + 2, 8, 32)
    applySpeed()
end)

makeButton("Reset", 142, function()
    speed = 16
    applySpeed()
end)

toggle.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

close.Activated:Connect(function()
    panel.Visible = false
end)

player.CharacterAdded:Connect(function()
    task.wait(0.2)
    applySpeed()
end)

status.Text = "Velocidade: " .. speed
print("[KILLUA HUB LITE] carregado")
