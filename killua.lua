--=============================================================
-- redz Hub [BETA ACCESS] : Blox Fruits
-- single-file | carregue via loadstring
--=============================================================
if getgenv and getgenv().redzUnload then pcall(getgenv().redzUnload) end

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService  = game:GetService("HttpService")
local Lighting     = game:GetService("Lighting")
local VirtualUser  = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local CONFIG_FILE = "redz_hub_config.json"
local VERSION = "1.0.5"
local DISCORD = "https://discord.gg/redzhub"
local windowAlive = true
local UI = {}
local Visual = {}

--======================= FLAGS ===============================
local Flags = {
    -- farm
    AutoFarmLevel=false, FarmMethod="Melee", FarmDistance=60, FarmMob="Nearest",
    AutoFarmMoney=false, AutoChestFarm=false, AutoFarmBoss=false, BossName="",
    AutoFarmMaterials=false, BringMob=false, KillAura=false, KillAuraRange=45,
    AutoClicker=false, ClickCPS=8, BountyFarm=false, AutoRaidFarm=false, AutoUnlock=false,
    -- fishing
    AutoFish=false, Bait="Basic Bait", MaxBaits=90, AutoBuyBaits=false, AutoReel=false,
    AutoSellFish=false, IgnoreCommonFish=false,
    -- quests
    SkipQuests=false, AutoQuestSkip=false, AutoQuestGet=false, AutoQuestComplete=false,
    AutoBuyHaki=false, AutoBuyGear=false, AutoBuySwords=false, AutoBuyGuns=false,
    AutoCollectFruit=false, AutoStoreFruit=false, ItemESP=false,
    -- fruit
    AutoRaid=false, RaidName="", AutoBuyFruit=false, FruitTarget="", AutoStoreFruits=false,
    FruitSniper=false, AutoAwaken=false, AutoRoll=false, AutoSwap=false,
    -- hop
    AutoHopRegion=false, Region="SG", AutoHopRare=false, AutoReconnect=false, AntiAFK=false,
    -- stats
    AutoAllocate=false, StatMelee=1, StatDefense=1, StatSword=1, StatGun=1, StatFruit=1,
    -- visual
    ESPPlayers=false, ESPMobs=false, ESPChests=false, ESPFruits=false, ESPNPCs=false,
    ESPRange=1000, Fullbright=false, NoFog=false, RemoveWater=false, FPSBoost=false,
    -- misc
    AutoHaki=false, FastAttack=false, NoClip=false, WalkSpeed=32, JumpPower=50,
    InfiniteJump=false, AutoRejoin=false,
}

--======================= UTILS ===============================
local function char() return LP.Character end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function alive() local h = hum(); return h and h.Health > 0 end

local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
local CommF
if Remotes then CommF = Remotes:FindFirstChild("CommF_") end
if not CommF then pcall(function() CommF = Remotes:WaitForChild("CommF_", 10) end) end

local function invoke(...)
    if not CommF then return nil end
    local ok, res = pcall(function(...) return CommF:InvokeServer(...) end, ...)
    if ok then return res end
    return nil
end

local function notify(text)
    if UI and UI.Toast then UI.Toast(text) end
end

local function tpTo(cf)
    local r = hrp()
    if r and cf then pcall(function() r.CFrame = cf + Vector3.new(0, 3, 0) end) end
end

local function getEquipped()
    local c = char()
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then return t end
    end
    return nil
end

local function equipBest(method)
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    local want = ({ Melee = nil, Sword = "Sword", Gun = "Gun", Fruit = "Blox Fruit" })[method]
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local tt = t:GetAttribute("ToolType")
            if not want or tt == want then
                pcall(function() hum():EquipTool(t) end)
                return t
            end
        end
    end
    return nil
end

local function fastClick()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

local function attack()
    local t = getEquipped()
    if t then pcall(function() t:Activate() end) end
    fastClick()
end

local function getEnemies()
    local list = {}
    local folder = workspace:FindFirstChild("Enemies")
    if not folder then return list end
    for _, m in ipairs(folder:GetChildren()) do
        local h = m:FindFirstChildOfClass("Humanoid")
        local r = m:FindFirstChild("HumanoidRootPart")
        if h and r and h.Health > 0 then table.insert(list, { model = m, root = r, hum = h }) end
    end
    return list
end

local function nearestEnemy(maxDist)
    local r = hrp()
    if not r then return nil end
    local best, bestD = nil, maxDist or 1e9
    for _, e in ipairs(getEnemies()) do
        local d = (e.root.Position - r.Position).Magnitude
        if d < bestD then best, bestD = e, d end
    end
    return best
end

local function getChests()
    local list = {}
    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("ProximityPrompt") and o.Parent then
            local p = o.Parent
            if string.find(string.lower(p.Name), "chest") then table.insert(list, p) end
        end
    end
    return list
end

local function getFruits()
    local list = {}
    for _, o in ipairs(workspace:GetChildren()) do
        if o:IsA("Tool") and (string.find(string.lower(o.Name), "fruit") or o:FindFirstChild("Handle")) then
            table.insert(list, o)
        end
    end
    return list
end

local function openChest(chest)
    local prompt = chest:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then return end
    pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.12)
        prompt:InputHoldEnd()
    end)
end

--======================= CONFIG ==============================
local function saveConfig()
    if not writefile then return notify("Executor sem writefile") end
    local ok = pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(Flags)) end)
    notify(ok and "Config salva" or "Falha ao salvar")
end

local function loadConfig()
    if not (isfile and readfile and isfile(CONFIG_FILE)) then return notify("Nenhuma config salva") end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
    if not ok or type(data) ~= "table" then return notify("Config invalida") end
    for k, v in pairs(data) do if Flags[k] ~= nil then Flags[k] = v end end
    notify("Config carregada")
end

--======================= LOOP ENGINE =========================
local Loops = {}
local function runLoop(key, interval, fn)
    if Loops[key] then return end
    Loops[key] = task.spawn(function()
        while Flags[key] and windowAlive do
            pcall(fn)
            task.wait(interval)
        end
        Loops[key] = nil
    end)
end

local function stopLoop(key)
    Flags[key] = false
    if Loops[key] then pcall(task.cancel, Loops[key]); Loops[key] = nil end
end

local function bind(key, interval, fn)
    return function(state)
        Flags[key] = state
        if state then runLoop(key, interval, fn) else stopLoop(key) end
    end
end

--======================= UI LIBRARY ==========================
local Theme = {
    bg = Color3.fromRGB(14, 14, 18),
    panel = Color3.fromRGB(20, 20, 26),
    card = Color3.fromRGB(26, 26, 34),
    stroke = Color3.fromRGB(44, 44, 58),
    accent = Color3.fromRGB(96, 118, 255),
    accent2 = Color3.fromRGB(150, 92, 255),
    text = Color3.fromRGB(232, 232, 240),
    dim = Color3.fromRGB(140, 140, 160),
    on = Color3.fromRGB(96, 118, 255),
}

local connections = {}

local function make(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    return inst
end

local function corner(inst, r)
    make("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = inst })
end

local function stroke(inst, color, thick)
    make("UIStroke", { Color = color or Theme.stroke, Thickness = thick or 1, Parent = inst })
end

local gui = make("ScreenGui", {
    Name = "redzHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
})
pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local blur = make("BlurEffect", { Size = 12, Parent = Lighting })

--=========== janela ===========
local win = make("Frame", {
    Size = UDim2.new(0, 620, 0, 420),
    Position = UDim2.new(0.5, -310, 0.5, -210),
    BackgroundColor3 = Theme.bg,
    BorderSizePixel = 0,
    Parent = gui,
})
corner(win, 14)
stroke(win, Theme.stroke, 1)
pcall(function()
    make("UIShadow", { Parent = win, BlurSize = 26, Transparency = 0.55, Color = Color3.new(0, 0, 0) })
end)

-- barra de titulo
local bar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = Theme.panel,
    BorderSizePixel = 0,
    Parent = win,
})
corner(bar, 14)
make("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = Theme.panel, BorderSizePixel = 0, Parent = bar })

make("TextLabel", {
    Text = "redz Hub",
    Font = Enum.Font.GothamBlack,
    TextSize = 17,
    TextColor3 = Theme.text,
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 120, 1, 0),
    Position = UDim2.new(0, 18, 0, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = bar,
})
make("TextLabel", {
    Text = " [BETA ACCESS] : Blox Fruits  v" .. VERSION,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = Theme.dim,
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 320, 1, 0),
    Position = UDim2.new(0, 78, 0, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = bar,
})

local closeBtn = make("TextButton", {
    Text = "X",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Theme.dim,
    BackgroundColor3 = Theme.card,
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -36, 0, 10),
    AutoButtonColor = false,
    Parent = bar,
})
corner(closeBtn, 7)

local minBtn = make("TextButton", {
    Text = "-",
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = Theme.dim,
    BackgroundColor3 = Theme.card,
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -68, 0, 10),
    AutoButtonColor = false,
    Parent = bar,
})
corner(minBtn, 7)

-- arrastar janela (mouse + toque)
do
    local dragging, startPos, startMouse
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startMouse = i.Position
            startPos = win.Position
        end
    end)
    connections[#connections + 1] = UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startMouse
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    connections[#connections + 1] = UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- sidebar
local sidebar = make("Frame", {
    Size = UDim2.new(0, 148, 1, -46),
    Position = UDim2.new(0, 0, 0, 46),
    BackgroundColor3 = Theme.panel,
    BorderSizePixel = 0,
    Parent = win,
})
make("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = Theme.stroke, BorderSizePixel = 0, Parent = sidebar })

local tabScroll = make("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Theme.stroke,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    Parent = sidebar,
})
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tabScroll })
make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = tabScroll })

local content = make("Frame", {
    Size = UDim2.new(1, -148, 1, -46),
    Position = UDim2.new(0, 148, 0, 46),
    BackgroundTransparency = 1,
    Parent = win,
})

-- holder das abas (sem layout, para nao empilhar)
local pageHolder = make("Frame", {
    Size = UDim2.new(1, -24, 1, -16),
    Position = UDim2.new(0, 14, 0, 8),
    BackgroundTransparency = 1,
    Parent = content,
})
local pageScroll = pageHolder

--=========== componentes ===========
local Tabs = {}
local activeTab

local function selectTab(name)
    for n, t in pairs(Tabs) do
        local on = n == name
        t.page.Visible = on
        TweenService:Create(t.btn, TweenInfo.new(0.15), {
            BackgroundColor3 = on and Theme.card or Theme.panel,
            TextColor3 = on and Theme.text or Theme.dim,
        }):Play()
        t.bar.Visible = on
    end
    activeTab = name
    if Tabs[name] then Tabs[name].page.CanvasPosition = Vector2.new(0, 0) end
end

local function addTab(name, icon)
    local btn = make("TextButton", {
        Text = "",
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 30),
        AutoButtonColor = false,
        TextColor3 = Theme.dim,
        Parent = tabScroll,
    })
    corner(btn, 7)
    local barInd = make("Frame", {
        Size = UDim2.new(0, 3, 0, 16),
        Position = UDim2.new(0, 0, 0.5, -8),
        BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0,
        Visible = false,
        Parent = btn,
    })
    corner(barInd, 2)
    local lbl = make("TextLabel", {
        Text = icon .. "  " .. name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.dim,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -18, 1, 0),
        Position = UDim2.new(0, 16, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = btn,
    })
    local page = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.stroke,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false,
        Parent = pageHolder,
    })
    make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })
    page.ChildAdded:Connect(function()
        task.defer(function() page.CanvasSize = UDim2.new(0, 0, 0, page.UIListLayout.AbsoluteContentSize.Y + 20) end)
    end)
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    btn.MouseEnter:Connect(function() if activeTab ~= name then lbl.TextColor3 = Theme.text end end)
    btn.MouseLeave:Connect(function() if activeTab ~= name then lbl.TextColor3 = Theme.dim end end)
    Tabs[name] = { btn = btn, page = page, bar = barInd }
    return page
end

local function addSection(page, title)
    local sec = make("Frame", {
        Size = UDim2.new(1, -4, 0, 34),
        BackgroundColor3 = Theme.card,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = page,
    })
    corner(sec, 8)
    stroke(sec, Theme.stroke)
    local head = make("TextButton", {
        Text = "",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
        Parent = sec,
    })
    make("TextLabel", {
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.text,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -34, 0, 32),
        Position = UDim2.new(0, 12, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = head,
    })
    local arrow = make("TextLabel", {
        Text = "v",
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Theme.dim,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 20, 0, 32),
        Position = UDim2.new(1, -26, 0, 0),
        Parent = head,
    })
    local body = make("Frame", {
        Size = UDim2.new(1, -20, 0, 0),
        Position = UDim2.new(0, 10, 0, 34),
        BackgroundTransparency = 1,
        Parent = sec,
    })
    make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = body })
    local open = true
    head.MouseButton1Click:Connect(function()
        open = not open
        arrow.Text = open and "v" or ">"
        local target = open and (body.UIListLayout.AbsoluteContentSize.Y + 40) or 34
        TweenService:Create(sec, TweenInfo.new(0.18), { Size = UDim2.new(1, -4, 0, target) }):Play()
    end)
    body.ChildAdded:Connect(function()
        task.defer(function()
            if open then sec.Size = UDim2.new(1, -4, 0, body.UIListLayout.AbsoluteContentSize.Y + 40) end
        end)
    end)
    return body
end

local function row(parent, h)
    return make("Frame", { Size = UDim2.new(1, 0, 0, h or 30), BackgroundTransparency = 1, Parent = parent })
end

local function addToggle(parent, label, default, callback)
    local r = row(parent)
    make("TextLabel", {
        Text = label, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
        BackgroundTransparency = 1, Size = UDim2.new(1, -50, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, Parent = r,
    })
    local pill = make("TextButton", {
        Text = "", BackgroundColor3 = default and Theme.on or Theme.card,
        Size = UDim2.new(0, 36, 0, 18), Position = UDim2.new(1, -38, 0.5, -9),
        AutoButtonColor = false, Parent = r,
    })
    corner(pill, 9)
    stroke(pill, Theme.stroke)
    local knob = make("Frame", {
        Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 2, 0.5, -7),
        BackgroundColor3 = Theme.text, BorderSizePixel = 0, Parent = pill,
    })
    corner(knob, 7)
    local state = default
    local function render()
        TweenService:Create(pill, TweenInfo.new(0.15), { BackgroundColor3 = state and Theme.on or Theme.card }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
        }):Play()
    end
    pill.MouseButton1Click:Connect(function()
        state = not state
        render()
        task.spawn(callback, state)
    end)
    render()
    return r
end

local function addSlider(parent, label, min, max, default, callback)
    local r = make("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Parent = parent })
    make("TextLabel", {
        Text = label, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
        BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Left, Parent = r,
    })
    local val = make("TextLabel", {
        Text = tostring(default), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.accent,
        BackgroundTransparency = 1, Size = UDim2.new(0, 50, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Right, Parent = r,
    })
    local track = make("Frame", {
        Size = UDim2.new(1, 0, 0, 5), Position = UDim2.new(0, 0, 0, 24),
        BackgroundColor3 = Theme.stroke, BorderSizePixel = 0, Parent = r,
    })
    corner(track, 3)
    local pct = (default - min) / math.max(1, max - min)
    local fill = make("Frame", {
        Size = UDim2.new(pct, 0, 1, 0), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = track,
    })
    corner(fill, 3)
    local knob = make("Frame", {
        Size = UDim2.new(0, 12, 0, 12), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(pct, 0, 0.5, 0), BackgroundColor3 = Theme.text, BorderSizePixel = 0, Parent = track,
    })
    corner(knob, 6)
    local value = default
    local dragging = false
    local function set(v)
        value = math.clamp(math.floor(v + 0.5), min, max)
        local p = (value - min) / math.max(1, max - min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, 0, 0.5, 0)
        val.Text = tostring(value)
        task.spawn(callback, value)
    end
    local function fromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        set(min + rel * (max - min))
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(i.Position.X)
        end
    end)
    connections[#connections + 1] = UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end)
    connections[#connections + 1] = UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return r
end

local function addDropdown(parent, label, options, default, callback)
    local r = make("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, ClipsDescendants = false, Parent = parent })
    make("TextLabel", {
        Text = label, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Left, Parent = r,
    })
    local head = make("TextButton", {
        Text = "  " .. tostring(default or "Selecionar"),
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = Theme.bg, Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 0, 20),
        AutoButtonColor = false, Parent = r,
    })
    corner(head, 7)
    stroke(head, Theme.stroke)
    local list = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 120), Position = UDim2.new(0, 0, 0, 48),
        BackgroundColor3 = Theme.bg, BorderSizePixel = 0, Visible = false,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.stroke, CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 5, Parent = r,
    })
    corner(list, 7)
    stroke(list, Theme.stroke)
    make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
    make("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), Parent = list })

    local search = make("TextBox", {
        PlaceholderText = "Buscar...", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.text,
        PlaceholderColor3 = Theme.dim, BackgroundColor3 = Theme.card, Size = UDim2.new(1, -8, 0, 20),
        Position = UDim2.new(0, 4, 0, 4), ClearTextOnFocus = false, Parent = list, ZIndex = 6,
    })
    corner(search, 5)

    local sec = parent.Parent
    local closeList
    local entries = {}
    local function build(filter)
        for _, e in ipairs(entries) do e:Destroy() end
        entries = {}
        local y = 28
        for _, opt in ipairs(options) do
            if filter == "" or string.find(string.lower(opt), string.lower(filter), 1, true) then
                local b = make("TextButton", {
                    Text = "  " .. opt, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.text,
                    TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Theme.card,
                    Size = UDim2.new(1, -8, 0, 22), Position = UDim2.new(0, 4, 0, y),
                    AutoButtonColor = false, ZIndex = 6, Parent = list,
                })
                corner(b, 5)
                b.MouseButton1Click:Connect(function()
                    head.Text = "  " .. opt
                    closeList()
                    task.spawn(callback, opt)
                end)
                table.insert(entries, b)
                y += 24
            end
        end
        list.CanvasSize = UDim2.new(0, 0, 0, y + 6)
    end
    build("")
    search:GetPropertyChangedSignal("Text"):Connect(function() build(search.Text) end)
    function closeList()
        list.Visible = false
        sec.ClipsDescendants = true
        sec.Size = UDim2.new(1, -4, 0, parent.UIListLayout.AbsoluteContentSize.Y + 40)
    end
    head.MouseButton1Click:Connect(function()
        list.Visible = not list.Visible
        if list.Visible then
            search.Text = ""
            build("")
            sec.ClipsDescendants = false
            sec.Size = UDim2.new(1, -4, 0, parent.UIListLayout.AbsoluteContentSize.Y + 170)
        else
            closeList()
        end
    end)
    return r
end

local function addButton(parent, label, callback, confirm)
    local b = make("TextButton", {
        Text = label, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.text,
        BackgroundColor3 = Theme.accent, Size = UDim2.new(1, 0, 0, 28), AutoButtonColor = false, Parent = parent,
    })
    corner(b, 7)
    b.MouseButton1Click:Connect(function()
        if confirm and b.Text ~= "Confirmar?" then
            b.Text = "Confirmar?"
            task.delay(2.5, function() if b and b.Parent then b.Text = label end end)
            return
        end
        b.Text = label
        task.spawn(callback)
    end)
    return b
end

local function addLabel(parent, text)
    return make("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.dim,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = parent,
    })
end

--=========== toasts ===========
local toastHolder = make("Frame", {
    Size = UDim2.new(0, 250, 0, 200), Position = UDim2.new(1, -266, 0, 56),
    BackgroundTransparency = 1, Parent = gui,
})
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = toastHolder })

UI.Toast = function(text)
    local t = make("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.card, BorderSizePixel = 0, Parent = toastHolder })
    corner(t, 7)
    stroke(t, Theme.accent, 1)
    make("TextLabel", {
        Text = text, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Theme.text,
        BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = t,
    })
    task.delay(3, function()
        TweenService:Create(t, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
        task.wait(0.35)
        t:Destroy()
    end)
end

--=========== watermark ===========
local wm = make("Frame", {
    Size = UDim2.new(0, 190, 0, 26), Position = UDim2.new(0, 16, 0, 16),
    BackgroundColor3 = Theme.bg, BorderSizePixel = 0, Parent = gui,
})
corner(wm, 6)
stroke(wm, Theme.accent, 1)
make("TextLabel", {
    Text = "redz Hub  -  " .. VERSION, Font = Enum.Font.GothamBold, TextSize = 11,
    TextColor3 = Theme.text, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = wm,
})
do
    local dragging, startPos, startMouse
    wm.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; startMouse = i.Position; startPos = wm.Position
        end
    end)
    connections[#connections + 1] = UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startMouse
            wm.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    connections[#connections + 1] = UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

--=========== abas ===========
local pgFarm      = addTab("Farm", "F")
local pgFishing   = addTab("Fishing", "P")
local pgIslands   = addTab("Islands", "I")
local pgQuests    = addTab("Quests/Items", "Q")
local pgFruit     = addTab("Fruit/Raid", "R")
local pgHop       = addTab("Hop", "H")
local pgStats     = addTab("Stats", "S")
local pgTeleport  = addTab("Teleport", "T")
local pgVisual    = addTab("Visual", "V")
local pgShop      = addTab("Shop", "SH")
local pgMisc      = addTab("Misc", "M")
selectTab("Farm")

--======================= MÓDULOS =============================
------------- FARM -----------
local sFarm = addSection(pgFarm, "Auto Farm")
addToggle(sFarm, "Auto Farm Level", Flags.AutoFarmLevel, bind("AutoFarmLevel", 0.25, function()
    if not alive() then return end
    local e = nearestEnemy(Flags.FarmDistance)
    if not e then return end
    if Flags.FarmMob ~= "Nearest" and e.model.Name ~= Flags.FarmMob then
        for _, x in ipairs(getEnemies()) do
            if x.model.Name == Flags.FarmMob then e = x; break end
        end
    end
    tpTo(e.root.CFrame)
    attack()
end))
addDropdown(sFarm, "Método", { "Melee", "Sword", "Gun", "Fruit" }, "Melee", function(v) Flags.FarmMethod = v; equipBest(v) end)
addSlider(sFarm, "Distância", 10, 200, 60, function(v) Flags.FarmDistance = v end)
addDropdown(sFarm, "Mob alvo", { "Nearest", "Bandit", "Brute", "Pirate", "Sky Bandit", "Military Soldier", "Snow Bandit", "Dark Master", "Fishman", "Shark", "Magma Ninja", "Lava Pirate", "Water Fighter", "Mercenary", "Swan Pirate", "Raider" }, "Nearest", function(v) Flags.FarmMob = v end)

local sFarm2 = addSection(pgFarm, "Extras")
addToggle(sFarm2, "Auto Farm Money", Flags.AutoFarmMoney, bind("AutoFarmMoney", 0.4, function()
    if not alive() then return end
    local e = nearestEnemy(Flags.FarmDistance)
    if e then tpTo(e.root.CFrame); attack() end
end))
addToggle(sFarm2, "Auto Chest Farm", Flags.AutoChestFarm, bind("AutoChestFarm", 0.5, function()
    if not alive() then return end
    local r = hrp(); if not r then return end
    for _, c in ipairs(getChests()) do
        local part = c:FindFirstChild("Handle") or c.PrimaryPart
        if part then
            if (part.Position - r.Position).Magnitude < 400 then
                tpTo(CFrame.new(part.Position)); openChest(c); break
            end
        end
    end
end))
addToggle(sFarm2, "Auto Farm Boss", Flags.AutoFarmBoss, bind("AutoFarmBoss", 0.35, function()
    if not alive() then return end
    local boss
    for _, m in ipairs(workspace:GetChildren()) do
        if Flags.BossName ~= "" and m.Name == Flags.BossName then
            local h = m:FindFirstChildOfClass("Humanoid")
            local r = m:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 then boss = { root = r }; break end
        end
    end
    if boss then tpTo(boss.root.CFrame); attack() end
end))
addDropdown(sFarm2, "Boss", { "", "The Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral", "Saber Expert", "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Ice Admiral", "Diamond", "Greybeard", "Kilo Admiral", "Captain Caviar", "Cursed Captain", "Darkbeard" }, "", function(v) Flags.BossName = v end)
addToggle(sFarm2, "Auto Farm Materials", Flags.AutoFarmMaterials, bind("AutoFarmMaterials", 0.35, function()
    if not alive() then return end
    local e = nearestEnemy(Flags.FarmDistance)
    if e then tpTo(e.root.CFrame); attack() end
end))
addToggle(sFarm2, "Bring Mob", Flags.BringMob, bind("BringMob", 0.5, function()
    if not alive() then return end
    local r = hrp(); if not r then return end
    for _, e in ipairs(getEnemies()) do
        if (e.root.Position - r.Position).Magnitude < 250 then
            pcall(function() e.root.CFrame = r.CFrame * CFrame.new(0, 0, -3) end)
        end
    end
end))
addToggle(sFarm2, "Kill Aura", Flags.KillAura, bind("KillAura", 0.15, function()
    if not alive() then return end
    if nearestEnemy(Flags.KillAuraRange) then attack() end
end))
addSlider(sFarm2, "Kill Aura alcance", 10, 120, 45, function(v) Flags.KillAuraRange = v end)
addToggle(sFarm2, "Auto Clicker", Flags.AutoClicker, bind("AutoClicker", 0.02, function()
    if not alive() then return end
    fastClick()
    task.wait(1 / math.max(1, Flags.ClickCPS))
end))
addSlider(sFarm2, "CPS", 1, 30, 8, function(v) Flags.ClickCPS = v end)
addToggle(sFarm2, "Farm de Bounty/Honor", Flags.BountyFarm, bind("BountyFarm", 0.3, function()
    if not alive() then return end
    local closest, dist = nil, 1e9
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            local mine = hrp()
            if r and h and h.Health > 0 and mine then
                local d = (r.Position - mine.Position).Magnitude
                if d < dist then closest, dist = r, d end
            end
        end
    end
    if closest then tpTo(closest.CFrame); attack() end
end))

------------- FISHING -----------
local sFish = addSection(pgFishing, "Auto Fish")
addToggle(sFish, "Auto Fish", Flags.AutoFish, bind("AutoFish", 0.3, function()
    if not alive() then return end
    local tool = getEquipped()
    if not tool or not string.find(string.lower(tool.Name), "rod") then
        for _, t in ipairs(char():GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), "rod") then
                pcall(function() hum():EquipTool(t) end); tool = t; break
            end
        end
        local bp = LP:FindFirstChild("Backpack")
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and string.find(string.lower(t.Name), "rod") then
                    pcall(function() hum():EquipTool(t) end); tool = t; break
                end
            end
        end
    end
    if not tool then return end
    pcall(function() tool:Activate() end)
    task.wait(0.6)
    pcall(function() tool:Activate() end)
end))
addButton(sFish, "Save Fish Position", function()
    local r = hrp()
    if r then Flags.FishPos = { r.CFrame.X, r.CFrame.Y, r.CFrame.Z }; notify("Posição de pesca salva") end
end)
addButton(sFish, "Ir para posição salva", function()
    if Flags.FishPos then tpTo(CFrame.new(Flags.FishPos[1], Flags.FishPos[2], Flags.FishPos[3])) end
end)

local sBait = addSection(pgFishing, "Bait")
addDropdown(sBait, "Select Bait", { "Basic Bait", "Simple Bait", "Premium Bait", "Legendary Bait", "Mystic Bait" }, "Basic Bait", function(v) Flags.Bait = v end)
addSlider(sBait, "Max Baits", 1, 9999, 90, function(v) Flags.MaxBaits = v end)
addToggle(sBait, "Auto Buy Baits", Flags.AutoBuyBaits, bind("AutoBuyBaits", 1, function()
    if not alive() then return end
    invoke("Fishing", "BuyBait", Flags.Bait)
end))
addButton(sBait, "Buy Baits", function()
    for _ = 1, 5 do invoke("Fishing", "BuyBait", Flags.Bait); task.wait(0.25) end
    notify("Baits compradas")
end)

local sFish2 = addSection(pgFishing, "Extras")
addToggle(sFish2, "Auto Reel", Flags.AutoReel, bind("AutoReel", 0.5, function()
    if not alive() then return end
    invoke("Fishing", "ReelIn")
end))
addToggle(sFish2, "Auto Sell Fish", Flags.AutoSellFish, bind("AutoSellFish", 1.2, function()
    if not alive() then return end
    invoke("Fishing", "SellFish")
end))
addToggle(sFish2, "Ignorar peixes comuns", Flags.IgnoreCommonFish, function(s) Flags.IgnoreCommonFish = s end)

------------- ISLANDS -----------
local Islands = {
    { "Starter Island", 1, Vector3.new(1100, 6, 1100) },
    { "Marine Fortress", 15, Vector3.new(-260, 30, 1500) },
    { "Jungle", 30, Vector3.new(-1600, 20, 300) },
    { "Pirate Village", 50, Vector3.new(-1200, 5, 200) },
    { "Desert", 75, Vector3.new(-1000, 5, 3000) },
    { "Frozen Village", 100, Vector3.new(-300, 25, 3000) },
    { "Marine Ford", 150, Vector3.new(-1000, 25, 300) },
    { "Skylands", 175, Vector3.new(-1000, 300, 2500) },
    { "Prison", 200, Vector3.new(-1500, 50, 250) },
    { "Colosseum", 300, Vector3.new(-1000, 25, 250) },
    { "Magma Village", 350, Vector3.new(-1200, 10, 100) },
    { "Underwater City", 400, Vector3.new(-1500, -400, 100) },
    { "Fountain City", 500, Vector3.new(-1000, 10, 100) },
    { "Kingdom of Rose", 700, Vector3.new(500, 100, 500) },
    { "Cursed Ship", 1000, Vector3.new(900, 40, 1300) },
    { "Ice Castle", 1100, Vector3.new(-200, 90, 400) },
    { "Forgotten Island", 1300, Vector3.new(1500, 60, 300) },
    { "Haunted Castle", 1500, Vector3.new(2500, 30, 800) },
    { "Great Tree", 2000, Vector3.new(1200, 500, 500) },
    { "Port Town", 2300, Vector3.new(-500, 30, -2000) },
    { "Hydra Island", 2500, Vector3.new(3000, 40, 1000) },
    { "Great Hall", 2700, Vector3.new(-3000, 40, -2000) },
    { "Floating Turtle", 3000, Vector3.new(-3000, 200, 500) },
}
local sIsl = addSection(pgIslands, "Teleporte de ilha")
for _, isl in ipairs(Islands) do
    addButton(sIsl, isl[1] .. "  (nv. " .. isl[2] .. ")", function()
        tpTo(CFrame.new(isl[3]))
        notify("TP: " .. isl[1])
    end)
end
local sIsl2 = addSection(pgIslands, "Ações")
addToggle(sIsl2, "Auto Unlock de ilhas", Flags.AutoUnlock, function(s)
    Flags.AutoUnlock = s
    if not s then return end
    task.spawn(function()
        while Flags.AutoUnlock and windowAlive do
            local lvl = 1
            local lv = LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Level")
            if lv then lvl = tonumber(lv.Value) or 1 end
            for _, i in ipairs(Islands) do
                if i[2] <= lvl then pcall(function() invoke("UnlockIsland", i[1]) end) end
            end
            task.wait(4)
        end
    end)
end)
addButton(sIsl2, "Coletar nível atual", function()
    local lv = LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Level")
    notify("Nível: " .. tostring(lv and lv.Value or "?"))
end)

------------- QUESTS / ITEMS -----------
local sQ = addSection(pgQuests, "Auto Quest")
addToggle(sQ, "Skip Quests", Flags.SkipQuests, bind("SkipQuests", 1.5, function()
    invoke("SkipQuest")
end))
addToggle(sQ, "Auto Quest - Skip", Flags.AutoQuestSkip, bind("AutoQuestSkip", 2, function() invoke("SkipQuest") end))
addToggle(sQ, "Auto Quest - Get", Flags.AutoQuestGet, bind("AutoQuestGet", 3, function()
    if not alive() then return end
    invoke("GetQuest")
end))
addToggle(sQ, "Auto Quest - Complete", Flags.AutoQuestComplete, bind("AutoQuestComplete", 1.5, function()
    if not alive() then return end
    invoke("CompleteQuest")
end))

local sQ2 = addSection(pgQuests, "Compras automáticas")
addToggle(sQ2, "Auto Buy Haki", Flags.AutoBuyHaki, bind("AutoBuyHaki", 2, function()
    for _, h in ipairs({ "Busoshoku", "Kenbunshoku" }) do invoke("BuyHaki", h) end
end))
addToggle(sQ2, "Auto Buy Gear", Flags.AutoBuyGear, bind("AutoBuyGear", 2.5, function()
    for _, g in ipairs({ "Sword", "Gun", "Armor" }) do invoke("BuyGear", g) end
end))
addToggle(sQ2, "Auto Buy Swords", Flags.AutoBuySwords, bind("AutoBuySwords", 2.5, function()
    invoke("BuySword")
end))
addToggle(sQ2, "Auto Buy Guns", Flags.AutoBuyGuns, bind("AutoBuyGuns", 2.5, function()
    invoke("BuyGun")
end))

local sQ3 = addSection(pgQuests, "Frutas e itens")
addToggle(sQ3, "Auto Collect Fruit", Flags.AutoCollectFruit, bind("AutoCollectFruit", 0.5, function()
    if not alive() then return end
    local r = hrp(); if not r then return end
    for _, f in ipairs(getFruits()) do
        local h = f:FindFirstChild("Handle")
        if h and (h.Position - r.Position).Magnitude < 500 then
            tpTo(h.CFrame)
            if firetouchinterest then
                pcall(function() firetouchinterest(h, r, 0); firetouchinterest(h, r, 1) end)
            end
            break
        end
    end
end))
addToggle(sQ3, "Auto Store Fruit", Flags.AutoStoreFruit, bind("AutoStoreFruit", 1.5, function()
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t:GetAttribute("ToolType") == "Blox Fruit" then
            invoke("StoreFruit", t.Name)
        end
    end
end))
addToggle(sQ3, "Item ESP", Flags.ItemESP, function(s) Flags.ItemESP = s; Visual.refreshESP() end)

------------- FRUIT / RAID -----------
local Fruits = { "Rocket", "Spin", "Chop", "Spring", "Bomb", "Smoke", "Spike", "Flame", "Falcon", "Ice", "Sand", "Dark", "Diamond", "Light", "Rubber", "Barrier", "Ghost", "Magma", "Door", "Blizzard", "Quake", "Human: Buddha", "Love", "Spider", "Sound", "Phoenix", "Portal", "Rumble", "Pain", "Blade", "Gravity", "Mammoth", "T-Rex", "Dough", "Shadow", "Venom", "Control", "Spirit", "Dragon", "Leopard", "Yeti", "Kitsune", "Gas" }

local sF = addSection(pgFruit, "Raid")
addToggle(sF, "Auto Raid", Flags.AutoRaid, bind("AutoRaid", 3, function()
    if not alive() then return end
    invoke("Raids", "StartRaid")
end))
addDropdown(sF, "Raid", { "", "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Magma", "Buddha", "Rubber", "Sand", "Dough", "Shadow", "Control", "Venom", "Portal", "Rumble", "Blizzard", "Gravity", "Phoenix", "Soul" }, "", function(v) Flags.RaidName = v end)

local sF2 = addSection(pgFruit, "Frutas")
addToggle(sF2, "Auto Buy Fruit", Flags.AutoBuyFruit, bind("AutoBuyFruit", 2, function()
    if Flags.FruitTarget == "" then return end
    invoke("PurchaseRawFruit", Flags.FruitTarget)
end))
addDropdown(sF2, "Fruta alvo", Fruits, "Dough", function(v) Flags.FruitTarget = v end)
addToggle(sF2, "Auto Store Fruits", Flags.AutoStoreFruits, bind("AutoStoreFruits", 1.5, function()
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t:GetAttribute("ToolType") == "Blox Fruit" then invoke("StoreFruit", t.Name) end
    end
end))
addToggle(sF2, "Fruit Sniper", Flags.FruitSniper, function(s)
    Flags.FruitSniper = s
    if s then
        notify("Sniper ativo: " .. Flags.FruitTarget)
        runLoop("FruitSniper", 1, function()
            for _, f in ipairs(getFruits()) do
                if Flags.FruitTarget ~= "" and string.find(f.Name, Flags.FruitTarget, 1, true) then
                    notify("Fruta encontrada: " .. f.Name)
                    invoke("PurchaseRawFruit", f.Name)
                    break
                end
            end
        end)
    else
        stopLoop("FruitSniper")
    end
end)
addToggle(sF2, "Auto Awaken", Flags.AutoAwaken, bind("AutoAwaken", 4, function() invoke("AwakenFruit") end))
addToggle(sF2, "Auto Roll", Flags.AutoRoll, bind("AutoRoll", 4, function() invoke("Cousin", "Reroll") end))
addToggle(sF2, "Auto Swap", Flags.AutoSwap, bind("AutoSwap", 4, function() invoke("SwapFruit") end))

------------- HOP -----------
local sH = addSection(pgHop, "Servidores")
addToggle(sH, "Server Hop (região)", Flags.AutoHopRegion, function(s)
    Flags.AutoHopRegion = s
    if not s then return end
    local regions = { SG = "Singapore", US = "United States", EU = "Europe", BR = "Brazil" }
    task.spawn(function()
        local ok, res = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(
                "https://games.roblox.com/v1/games/2753915549/servers/Public?limit=100"))
        end)
        if not ok or not res or not res.data then return notify("Falha ao listar servidores") end
        for _, srv in ipairs(res.data) do
            if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                if (srv.region or ""):lower() == (regions[Flags.Region] or ""):lower() then
                    notify("Indo para " .. (srv.region or Flags.Region))
                    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) end)
                    return
                end
            end
        end
        notify("Nenhum servidor livre em " .. Flags.Region)
    end)
end)
addDropdown(sH, "Região", { "SG", "US", "EU", "BR" }, "SG", function(v) Flags.Region = v end)
addButton(sH, "Hop agora", function()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/2753915549/servers/Public?limit=100"))
    end)
    if not ok or not res or not res.data then return notify("Falha ao listar servidores") end
    for _, srv in ipairs(res.data) do
        if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP); return
        end
    end
end)
addButton(sH, "Rejoin", function()
    TeleportService:Teleport(game.PlaceId, LP)
end)
addButton(sH, "Copiar JobId", function()
    if setclipboard then setclipboard(game.JobId) end
    notify("JobId copiado")
end)
addToggle(sH, "Auto Reconnect", Flags.AutoReconnect, function(s)
    Flags.AutoReconnect = s
    if not s then return end
    runLoop("AutoReconnect", 5, function()
        local map = workspace:FindFirstChild("Map")
        if not map then
            task.wait(20)
            if not workspace:FindFirstChild("Map") then TeleportService:Teleport(game.PlaceId, LP) end
        end
    end)
end)
addToggle(sH, "Anti AFK", Flags.AntiAFK, function(s)
    Flags.AntiAFK = s
    if s then
        connections[#connections + 1] = LP.Idled:Connect(function()
            pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
        end)
    end
end)

------------- STATS -----------
local sSt = addSection(pgStats, "Auto Allocate")
addToggle(sSt, "Auto Allocate Points", Flags.AutoAllocate, bind("AutoAllocate", 1.5, function()
    local stats = {
        { "Melee", Flags.StatMelee }, { "Defense", Flags.StatDefense }, { "Sword", Flags.StatSword },
        { "Gun", Flags.StatGun }, { "Blox Fruit", Flags.StatFruit },
    }
    for _, s in ipairs(stats) do
        if s[2] > 0 then invoke("AddPoint", s[1], s[2]) end
    end
end))
addSlider(sSt, "Melee", 0, 10, 1, function(v) Flags.StatMelee = v end)
addSlider(sSt, "Defense", 0, 10, 1, function(v) Flags.StatDefense = v end)
addSlider(sSt, "Sword", 0, 10, 1, function(v) Flags.StatSword = v end)
addSlider(sSt, "Gun", 0, 10, 1, function(v) Flags.StatGun = v end)
addSlider(sSt, "Blox Fruit", 0, 10, 1, function(v) Flags.StatFruit = v end)
addButton(sSt, "Reset Stats", function() invoke("ResetStats") end, true)

------------- TELEPORT -----------
local sTp = addSection(pgTeleport, "Waypoints")
local Waypoints = {}
addButton(sTp, "Salvar waypoint (posição atual)", function()
    local r = hrp()
    if not r then return end
    table.insert(Waypoints, { "WP " .. (#Waypoints + 1), r.CFrame })
    notify("Waypoint " .. #Waypoints .. " salvo")
end)
addButton(sTp, "Ir para waypoint", function()
    local wp = Waypoints[#Waypoints]
    if wp then tpTo(wp[2]) else notify("Nenhum waypoint salvo") end
end)
addButton(sTp, "Excluir último waypoint", function()
    if #Waypoints > 0 then table.remove(Waypoints); notify("Waypoint removido") end
end)

local sTp2 = addSection(pgTeleport, "NPCs e bosses")
local TpTargets = {
    "The Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral", "Saber Expert",
    "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God",
    "Cyborg", "Ice Admiral", "Diamond", "Greybeard", "Kilo Admiral", "Captain Caviar",
}
for _, name in ipairs(TpTargets) do
    addButton(sTp2, name, function()
        for _, o in ipairs(workspace:GetChildren()) do
            if o.Name == name then
                local r = o:FindFirstChild("HumanoidRootPart") or o.PrimaryPart
                if r then tpTo(r.CFrame); return end
            end
        end
        notify(name .. " não encontrado")
    end)
end)

------------- VISUAL -----------
local espFolder = make("Folder", { Name = "redzESP", Parent = workspace })
local espObjs = {}

local function addESP(obj, color, text)
    if not obj or not obj.Parent then return end
    if espObjs[obj] then return end
    local hl = make("Highlight", {
        FillColor = color, FillTransparency = 0.75,
        OutlineColor = color, OutlineTransparency = 0.2, Parent = espFolder,
    })
    local bill = make("BillboardGui", {
        Size = UDim2.new(0, 120, 0, 18), StudsOffset = Vector3.new(0, 3, 0),
        AlwaysOnTop = true, MaxDistance = Flags.ESPRange, Parent = espFolder,
    })
    make("TextLabel", {
        Text = text or obj.Name, Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = color, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
        Parent = bill,
    })
    task.spawn(function()
        while espObjs[obj] and obj.Parent and windowAlive do
            local target = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChild("Handle")
            hl.Adornee = target
            bill.Adornee = target
            if not target then break end
            task.wait(0.5)
        end
        hl:Destroy()
        bill:Destroy()
        espObjs[obj] = nil
    end)
    espObjs[obj] = { hl = hl, bill = bill }
end

function Visual.refreshESP()
    for obj, data in pairs(espObjs) do
        pcall(function() data.hl:Destroy() end)
        pcall(function() data.bill:Destroy() end)
        espObjs[obj] = nil
    end
    if not (Flags.ESPPlayers or Flags.ESPMobs or Flags.ESPChests or Flags.ESPFruits or Flags.ESPNPCs or Flags.ItemESP) then return end
    if Flags.ESPPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then addESP(p.Character, Color3.fromRGB(96, 118, 255)) end
        end
    end
    if Flags.ESPMobs then
        for _, e in ipairs(getEnemies()) do addESP(e.model, Color3.fromRGB(255, 92, 92)) end
    end
    if Flags.ESPChests then
        for _, c in ipairs(getChests()) do addESP(c, Color3.fromRGB(255, 200, 60)) end
    end
    if Flags.ESPFruits or Flags.ItemESP then
        for _, f in ipairs(getFruits()) do addESP(f, Color3.fromRGB(120, 255, 140)) end
    end
    if Flags.ESPNPCs then
        local npcs = workspace:FindFirstChild("NPCs")
        if npcs then for _, n in ipairs(npcs:GetChildren()) do addESP(n, Color3.fromRGB(180, 140, 255)) end end
    end
end

local sV = addSection(pgVisual, "ESP")
addToggle(sV, "Jogadores", Flags.ESPPlayers, function(s) Flags.ESPPlayers = s; Visual.refreshESP() end)
addToggle(sV, "Mobs", Flags.ESPMobs, function(s) Flags.ESPMobs = s; Visual.refreshESP() end)
addToggle(sV, "Baús", Flags.ESPChests, function(s) Flags.ESPChests = s; Visual.refreshESP() end)
addToggle(sV, "Frutas", Flags.ESPFruits, function(s) Flags.ESPFruits = s; Visual.refreshESP() end)
addToggle(sV, "NPCs", Flags.ESPNPCs, function(s) Flags.ESPNPCs = s; Visual.refreshESP() end)
addSlider(sV, "Distância máxima", 50, 5000, 1000, function(v) Flags.ESPRange = v; Visual.refreshESP() end)

local sV2 = addSection(pgVisual, "Ambiente")
addToggle(sV2, "Fullbright", Flags.Fullbright, function(s)
    Flags.Fullbright = s
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = s and 1000000 or 100000
end)
addToggle(sV2, "No Fog", Flags.NoFog, function(s)
    Flags.NoFog = s
    Lighting.FogEnd = s and 1000000 or 100000
end)
addToggle(sV2, "Remove Water", Flags.RemoveWater, function(s)
    Flags.RemoveWater = s
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        pcall(function()
            terrain.WaterWaveSize = s and 0 or 0.1
            terrain.WaterTransparency = s and 1 or 0.1
        end)
    end
end)
addToggle(sV2, "FPS Boost", Flags.FPSBoost, function(s)
    Flags.FPSBoost = s
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") then pcall(function() v.Enabled = not s end) end
    end
    if s and setfpscap then pcall(setfpscap, 240) end
end)

------------- SHOP -----------
local sShop = addSection(pgShop, "Compras")
addButton(sShop, "Auto Buy Tudo", function()
    for _, item in ipairs({ "Sword", "Gun", "Armor", "Haki", "Boat" }) do
        pcall(function() invoke("BuyItem", item) end)
        task.wait(0.3)
    end
    notify("Compras executadas")
end, true)
addButton(sShop, "Buy Haki (Buso + Ken)", function()
    invoke("BuyHaki", "Busoshoku"); task.wait(0.3); invoke("BuyHaki", "Kenbunshoku")
end)
addButton(sShop, "Buy Fighting Styles", function()
    for _, st in ipairs({ "Black Leg", "Electro", "Fishman Karate", "Superhuman", "Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon", "Sanguine Art" }) do
        pcall(function() invoke("BuyHaki", st) end)
        task.wait(0.3)
    end
end)
addButton(sShop, "Buy Swords", function() invoke("BuySword") end)
addButton(sShop, "Buy Guns", function() invoke("BuyGun") end)
addButton(sShop, "Buy Accessories", function() invoke("BuyGear", "Accessory") end)
addButton(sShop, "Buy Boat", function() invoke("BuyBoat") end)

------------- MISC -----------
local sM = addSection(pgMisc, "Player")
addSlider(sM, "WalkSpeed", 16, 300, 32, function(v)
    Flags.WalkSpeed = v
    local h = hum(); if h then h.WalkSpeed = v end
end)
addSlider(sM, "JumpPower", 50, 500, 50, function(v)
    Flags.JumpPower = v
    local h = hum(); if h then h.JumpPower = v end
end)
addToggle(sM, "Infinite Jump", Flags.InfiniteJump, function(s)
    Flags.InfiniteJump = s
    if s then
        connections[#connections + 1] = UIS.JumpRequest:Connect(function()
            if Flags.InfiniteJump and alive() then
                local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end)
    end
end)
addToggle(sM, "No Clip", Flags.NoClip, bind("NoClip", 0.2, function()
    local c = char()
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end))
addToggle(sM, "Auto Haki", Flags.AutoHaki, bind("AutoHaki", 1, function()
    invoke("BuyHaki", "Busoshoku")
    invoke("BuyHaki", "Kenbunshoku")
end))
addToggle(sM, "Fast Attack", Flags.FastAttack, bind("FastAttack", 0.1, function()
    local t = getEquipped()
    if t then pcall(function() t:Activate() end) end
end))
addToggle(sM, "Auto Rejoin (kick)", Flags.AutoRejoin, function(s)
    Flags.AutoRejoin = s
    if not s then return end
    connections[#connections + 1] = LP.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Failed then TeleportService:Teleport(game.PlaceId, LP) end
    end)
end)

local sM2 = addSection(pgMisc, "Hub")
addButton(sM2, "Salvar Config", saveConfig)
addButton(sM2, "Carregar Config", loadConfig)
addButton(sM2, "Discord", function()
    if setclipboard then setclipboard(DISCORD) end
    notify("Convite copiado: " .. DISCORD)
end)
addButton(sM2, "Destruir Hub", function()
    windowAlive = false
    for k in pairs(Loops) do stopLoop(k) end
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() blur:Destroy() end)
    pcall(function() espFolder:Destroy() end)
    gui:Destroy()
    if getgenv then getgenv().redzUnload = nil; getgenv().redzLoaded = false end
end, true)
addLabel(sM2, "redz Hub " .. VERSION .. " - use o botao R para abrir/fechar")

--======================= KEYBIND / INIT ======================
-- botao flutuante (mobile)
local floatBtn = make("TextButton", {
    Text = "R", Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = Theme.text,
    BackgroundColor3 = Theme.accent, Size = UDim2.new(0, 36, 0, 36),
    Position = UDim2.new(0, 16, 0, 54), AutoButtonColor = false, Parent = gui,
})
corner(floatBtn, 18)
stroke(floatBtn, Theme.stroke)
do
    local d, moved, sp, sm
    floatBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            d = true; moved = false; sm = i.Position; sp = floatBtn.Position
        end
    end)
    connections[#connections + 1] = UIS.InputChanged:Connect(function(i)
        if not d then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local delta = i.Position - sm
            if delta.Magnitude > 6 then moved = true end
            floatBtn.Position = UDim2.new(sp.X.Scale, sp.X.Offset + delta.X, sp.Y.Scale, sp.Y.Offset + delta.Y)
        end
    end)
    connections[#connections + 1] = UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if d and not moved then
                win.Visible = not win.Visible
                wm.Visible = win.Visible
            end
            d = false
        end
    end)
end

-- keybind PC
connections[#connections + 1] = UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        win.Visible = not win.Visible
        wm.Visible = win.Visible
    end
end)

minBtn.MouseButton1Click:Connect(function()
    win.Visible = false
    wm.Visible = true
end)
closeBtn.MouseButton1Click:Connect(function()
    win.Visible = false
    wm.Visible = true
end)

LP.CharacterAdded:Connect(function(c)
    c:WaitForChild("Humanoid")
    task.wait(0.4)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = Flags.WalkSpeed; h.JumpPower = Flags.JumpPower end
end)

if getgenv then
    getgenv().redzLoaded = true
    getgenv().redzUnload = function()
        windowAlive = false
        for k in pairs(Loops) do stopLoop(k) end
        for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
        pcall(function() gui:Destroy() end)
        pcall(function() blur:Destroy() end)
        pcall(function() espFolder:Destroy() end)
        getgenv().redzLoaded = false
    end
end

notify("redz Hub " .. VERSION .. " carregado")
