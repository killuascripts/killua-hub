-- KILLUA HUB | Studio starter (legitimate experience only)
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- This file is intended for your own Roblox experience, not for injecting
-- cheats or automating gameplay in someone else's experience.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("KilluaHub")
if old then old:Destroy() end

local COLORS = {
    background = Color3.fromRGB(12, 16, 31),
    panel = Color3.fromRGB(20, 28, 49),
    accent = Color3.fromRGB(54, 174, 255),
    text = Color3.fromRGB(235, 243, 255),
    muted = Color3.fromRGB(145, 165, 190),
}

local gui = Instance.new("ScreenGui")
gui.Name = "KilluaHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(560, 360)
main.Position = UDim2.new(0.5, -280, 0.5, -180)
main.BackgroundColor3 = COLORS.background
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
local outline = Instance.new("UIStroke", main)
outline.Color = COLORS.accent
outline.Thickness = 1.5

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -24, 0, 54)
header.Position = UDim2.fromOffset(16, 0)
header.BackgroundTransparency = 1
header.Text = "⚡ KILLUA HUB"
header.TextColor3 = COLORS.accent
header.Font = Enum.Font.GothamBlack
header.TextSize = 23
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -24, 0, 18)
subtitle.Position = UDim2.fromOffset(18, 38)
subtitle.BackgroundTransparency = 1
subtitle.Text = "BLUE LIGHTNING  •  STUDIO STARTER"
subtitle.TextColor3 = COLORS.muted
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 9
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = main

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(14, 66)
sidebar.Size = UDim2.new(0, 142, 1, -80)
sidebar.BackgroundColor3 = COLORS.panel
sidebar.BorderSizePixel = 0
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 10)

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(168, 66)
content.Size = UDim2.new(1, -182, 1, -80)
content.BackgroundTransparency = 1
content.Parent = main

local pages = {}
local function makePage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = content
    pages[name] = page
    return page
end

local function label(parent, text, y, size, color)
    local item = Instance.new("TextLabel")
    item.Position = UDim2.fromOffset(8, y)
    item.Size = UDim2.new(1, -16, 0, size + 10)
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = color or COLORS.text
    item.Font = Enum.Font.GothamSemibold
    item.TextSize = size
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    return item
end

local function button(parent, text, y, callback)
    local item = Instance.new("TextButton")
    item.Position = UDim2.fromOffset(8, y)
    item.Size = UDim2.new(1, -16, 0, 38)
    item.BackgroundColor3 = COLORS.panel
    item.BorderSizePixel = 0
    item.Text = text
    item.TextColor3 = COLORS.text
    item.Font = Enum.Font.GothamSemibold
    item.TextSize = 13
    item.AutoButtonColor = true
    item.Parent = parent
    Instance.new("UICorner", item).CornerRadius = UDim.new(0, 8)
    item.MouseButton1Click:Connect(callback)
    return item
end

local home = makePage("Home")
label(home, "Bem-vindo ao KILLUA HUB", 8, 20, COLORS.accent)
label(home, "Estrutura inicial para desenvolver sua própria experiência Roblox.", 42, 12, COLORS.muted)
label(home, "Use as abas para testar configurações locais do personagem.", 68, 11, COLORS.muted)

local playerPage = makePage("Player")
label(playerPage, "PLAYER SETTINGS", 8, 18, COLORS.accent)
local speed = 16
local jump = 50
local function applyCharacterSettings()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = speed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = jump
    end
end

local speedText = label(playerPage, "WalkSpeed: 16", 44, 13)
button(playerPage, "Aumentar velocidade (+2)", 76, function()
    speed = math.clamp(speed + 2, 8, 32)
    speedText.Text = "WalkSpeed: " .. speed
    applyCharacterSettings()
end)
button(playerPage, "Diminuir velocidade (-2)", 120, function()
    speed = math.clamp(speed - 2, 8, 32)
    speedText.Text = "WalkSpeed: " .. speed
    applyCharacterSettings()
end)

local jumpText = label(playerPage, "JumpPower: 50", 166, 13)
button(playerPage, "Aumentar pulo (+5)", 198, function()
    jump = math.clamp(jump + 5, 25, 80)
    jumpText.Text = "JumpPower: " .. jump
    applyCharacterSettings()
end)
button(playerPage, "Diminuir pulo (-5)", 242, function()
    jump = math.clamp(jump - 5, 25, 80)
    jumpText.Text = "JumpPower: " .. jump
    applyCharacterSettings()
end)
button(playerPage, "Restaurar padrões", 286, function()
    speed, jump = 16, 50
    speedText.Text = "WalkSpeed: 16"
    jumpText.Text = "JumpPower: 50"
    applyCharacterSettings()
end)

local info = makePage("Info")
label(info, "ABOUT KILLUA HUB", 8, 18, COLORS.accent)
label(info, "Versão: 0.1.0", 46, 13)
label(info, "Ambiente: Roblox Studio / experiência própria", 74, 12, COLORS.muted)
label(info, "As opções desta versão alteram apenas o personagem no seu próprio jogo.", 104, 11, COLORS.muted)

local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
end

for index, name in ipairs({"Home", "Player", "Info"}) do
    local tab = Instance.new("TextButton")
    tab.Position = UDim2.fromOffset(8, 10 + (index - 1) * 46)
    tab.Size = UDim2.new(1, -16, 0, 38)
    tab.BackgroundColor3 = COLORS.background
    tab.BorderSizePixel = 0
    tab.Text = name
    tab.TextColor3 = COLORS.text
    tab.Font = Enum.Font.GothamSemibold
    tab.TextSize = 13
    tab.Parent = sidebar
    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 8)
    tab.MouseButton1Click:Connect(function()
        showPage(name)
    end)
end

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -42, 0, 12)
close.BackgroundColor3 = COLORS.panel
close.Text = "×"
close.TextColor3 = COLORS.text
close.TextSize = 20
close.Font = Enum.Font.GothamBold
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)
close.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(46, 46)
reopen.Position = UDim2.new(0, 18, 0.5, -23)
reopen.BackgroundColor3 = COLORS.background
reopen.Text = "⚡"
reopen.TextColor3 = COLORS.accent
reopen.TextSize = 24
reopen.Font = Enum.Font.GothamBlack
reopen.Visible = false
reopen.Parent = gui
Instance.new("UICorner", reopen).CornerRadius = UDim.new(1, 0)
local reopenStroke = Instance.new("UIStroke", reopen)
reopenStroke.Color = COLORS.accent
close.MouseButton1Click:Connect(function()
    reopen.Visible = true
end)
reopen.MouseButton1Click:Connect(function()
    gui.Enabled = true
    reopen.Visible = false
end)

-- Drag the panel with the mouse or touch.
local dragging, dragInput, dragStart, startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

player.CharacterAdded:Connect(function()
    task.wait(0.5)
    applyCharacterSettings()
end)

showPage("Home")
print("[KILLUA HUB] Studio starter carregado.")
