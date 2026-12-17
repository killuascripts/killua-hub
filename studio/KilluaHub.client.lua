-- KILLUA HUB | Lite v0.3.0
-- LocalScript para uma experiência Roblox sua.
-- Instale em StarterPlayer > StarterPlayerScripts.
-- Interface compacta e otimizações visuais locais, com restauração.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("KilluaHubLite")
if old then old:Destroy() end

local COLORS = {
    bg = Color3.fromRGB(12, 16, 27),
    panel = Color3.fromRGB(20, 27, 43),
    card = Color3.fromRGB(27, 36, 55),
    accent = Color3.fromRGB(65, 190, 255),
    text = Color3.fromRGB(240, 245, 255),
    muted = Color3.fromRGB(145, 160, 184),
    green = Color3.fromRGB(75, 210, 150),
}

local gui = Instance.new("ScreenGui")
gui.Name = "KilluaHubLite"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius)}, obj)
end

local open = make("TextButton", {
    Name = "OpenButton", Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0, 14, 0.5, -24),
    BackgroundColor3 = COLORS.panel, Text = "K",
    TextColor3 = COLORS.accent, TextSize = 22,
    Font = Enum.Font.GothamBlack, AutoButtonColor = true,
}, gui)
round(open, 15)
make("UIStroke", {Color = COLORS.accent, Transparency = 0.25, Thickness = 1.3}, open)

local panel = make("Frame", {
    Name = "Main", Size = UDim2.fromOffset(292, 360),
    Position = UDim2.new(0.5, -146, 0.5, -180),
    BackgroundColor3 = COLORS.bg, BorderSizePixel = 0, Visible = false,
}, gui)
round(panel, 16)
make("UIStroke", {Color = Color3.fromRGB(48, 76, 110), Transparency = 0.15, Thickness = 1}, panel)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 76), BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, panel)
round(header, 16)
make("Frame", {
    Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -16),
    BackgroundColor3 = COLORS.panel, BorderSizePixel = 0,
}, header)

make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 12),
    Size = UDim2.new(1, -58, 0, 25), Text = "KILLUA HUB",
    TextColor3 = COLORS.text, TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBlack, TextSize = 18,
}, header)
make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(17, 39),
    Size = UDim2.new(1, -60, 0, 18), Text = "LITE  •  MOBILE PERFORMANCE",
    TextColor3 = COLORS.accent, TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold, TextSize = 9,
}, header)

local close = make("TextButton", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -42, 0, 13),
    BackgroundColor3 = COLORS.card, Text = "×", TextColor3 = COLORS.text,
    TextSize = 21, Font = Enum.Font.GothamMedium,
}, header)
round(close, 9)

local content = make("Frame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 88),
    Size = UDim2.new(1, -28, 1, -100),
}, panel)

local function label(text, y, color, size)
    return make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(2, y),
        Size = UDim2.new(1, -4, 0, 18), Text = text,
        TextColor3 = color or COLORS.muted, TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold, TextSize = size or 11,
    }, content)
end

label("OTIMIZAÇÃO VISUAL", 0)
local status = label("Modo econômico desligado", 20, COLORS.muted, 10)

local saved = {}
local optimized = false

local function rememberAndSet(obj, property, value)
    local ok, original = pcall(function() return obj[property] end)
    if not ok then return end
    if saved[obj] == nil then saved[obj] = {} end
    if saved[obj][property] == nil then saved[obj][property] = original end
    pcall(function() obj[property] = value end)
end

local function optimize()
    rememberAndSet(Lighting, "GlobalShadows", false)
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
            or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            rememberAndSet(obj, "Enabled", false)
        elseif obj:IsA("PostEffect") then
            rememberAndSet(obj, "Enabled", false)
        elseif obj:IsA("BasePart") then
            rememberAndSet(obj, "CastShadow", false)
        end
    end
    optimized = true
    status.Text = "Modo econômico ligado"
    status.TextColor3 = COLORS.green
end

local function restore()
    for obj, properties in pairs(saved) do
        if obj and obj.Parent then
            for property, value in pairs(properties) do
                pcall(function() obj[property] = value end)
            end
        end
    end
    table.clear(saved)
    optimized = false
    status.Text = "Configurações visuais restauradas"
    status.TextColor3 = COLORS.muted
end

local function actionButton(text, y, callback, accent)
    local b = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, y),
        BackgroundColor3 = accent and Color3.fromRGB(20, 66, 91) or COLORS.card,
        Text = text, TextColor3 = accent and COLORS.accent or COLORS.text,
        TextSize = 12, Font = Enum.Font.GothamBold, AutoButtonColor = true,
    }, content)
    round(b, 9)
    b.Activated:Connect(callback)
    return b
end

actionButton("⚡  ATIVAR MODO ECONÔMICO", 44, function()
    if optimized then restore() else optimize() end
end, true)
actionButton("↺  RESTAURAR VISUAIS", 88, restore, false)

label("MOVIMENTO", 142)
local speed = 16
local speedText = label("Velocidade: 16", 163, COLORS.text, 12)

local function applySpeed()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.WalkSpeed = speed end
    speedText.Text = "Velocidade: " .. speed
end

local speedRow = make("Frame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 187),
    Size = UDim2.new(1, 0, 0, 38),
}, content)

local function speedButton(text, x, width, callback)
    local b = make("TextButton", {
        Position = UDim2.new(0, x, 0, 0), Size = UDim2.new(0, width, 0, 36),
        BackgroundColor3 = COLORS.card, Text = text,
        TextColor3 = COLORS.text, TextSize = 12, Font = Enum.Font.GothamBold,
    }, speedRow)
    round(b, 9)
    b.Activated:Connect(callback)
end

speedButton("−", 0, 54, function() speed = math.clamp(speed - 2, 8, 32); applySpeed() end)
speedButton("+", 62, 54, function() speed = math.clamp(speed + 2, 8, 32); applySpeed() end)
speedButton("RESET", 124, 140, function() speed = 16; applySpeed() end)

label("Otimizações afetam apenas os visuais deste cliente.", 244, COLORS.muted, 9)

open.Activated:Connect(function() panel.Visible = not panel.Visible end)
close.Activated:Connect(function() panel.Visible = false end)

player.CharacterAdded:Connect(function()
    task.wait(0.2)
    applySpeed()
end)

print("[KILLUA HUB LITE] v0.3.0 carregado")
