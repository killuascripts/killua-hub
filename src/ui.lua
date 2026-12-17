local Ui = {}
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

Ui.theme = {
    bg     = Color3.fromRGB(16, 17, 22),
    panel  = Color3.fromRGB(24, 26, 33),
    stroke = Color3.fromRGB(46, 50, 62),
    accent = Color3.fromRGB(126, 214, 255),
    text   = Color3.fromRGB(234, 238, 246),
    dim    = Color3.fromRGB(152, 159, 174),
    font   = Enum.Font.Gotham,
    bold   = Enum.Font.GothamBold,
}

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = o
end

local function stroke(o, col, t)
    local s = Instance.new("UIStroke")
    s.Color = col or Ui.theme.stroke
    s.Thickness = t or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    return s
end

local function text(o, t, size, bold, col)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.fromScale(1, 1)
    l.Font = bold and Ui.theme.bold or Ui.theme.font
    l.Text = t
    l.TextSize = size or 13
    l.TextColor3 = col or Ui.theme.text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = o
    return l
end

function Ui.createWindow(opts)
    opts = opts or {}
    local win = {}
    local camera = workspace.CurrentCamera

    local screen = Instance.new("ScreenGui")
    screen.Name = "KilluaHub"
    screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true
    screen.DisplayOrder = 9999
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local root = Instance.new("Frame")
    root.Name = "Root"
    root.AnchorPoint = Vector2.new(0.5, 0.5)
    root.Size = UDim2.fromOffset(330, 440)
    root.BackgroundColor3 = Ui.theme.bg
    corner(root, 12)
    stroke(root)
    root.Parent = screen

    local scale = Instance.new("UIScale")
    scale.Parent = root

    local function clampPos()
        local vp = camera.ViewportSize
        local s = scale.Scale
        local w, h = 330 * s / 2, 440 * s / 2
        root.Position = UDim2.fromOffset(
            math.clamp(root.Position.X.Offset, w, math.max(w, vp.X - w)),
            math.clamp(root.Position.Y.Offset, h, math.max(h, vp.Y - h))
        )
    end

    local function recalc()
        local vp = camera.ViewportSize
        scale.Scale = math.clamp(math.min(vp.X / 380, vp.Y / 540), 0.62, 1)
        clampPos()
    end

    root.Position = UDim2.fromOffset(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    recalc()
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(recalc)

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 46)
    header.BackgroundTransparency = 1
    header.Parent = root

    local title = text(header, opts.title or "killua hub", 15, true)
    title.Position = UDim2.fromOffset(14, 8)
    title.Size = UDim2.new(1, -80, 0, 18)

    local sub = text(header, opts.subtitle or "", 11, false, Ui.theme.dim)
    sub.Position = UDim2.fromOffset(14, 26)
    sub.Size = UDim2.new(1, -80, 0, 14)

    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(30, 30)
    close.Position = UDim2.new(1, -38, 0, 8)
    close.BackgroundColor3 = Ui.theme.panel
    close.Text = "×"
    close.Font = Ui.theme.bold
    close.TextSize = 18
    close.TextColor3 = Ui.theme.text
    close.AutoButtonColor = false
    corner(close, 8)
    close.Parent = header
    close.Activated:Connect(function()
        screen.Enabled = not screen.Enabled
    end)

    local dragging, dragStart, posStart
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            posStart = root.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local d = input.Position - dragStart
        root.Position = UDim2.fromOffset(posStart.X.Offset + d.X, posStart.Y.Offset + d.Y)
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            clampPos()
        end
    end)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -16, 0, 34)
    bar.Position = UDim2.fromOffset(8, 46)
    bar.BackgroundColor3 = Ui.theme.panel
    corner(bar, 8)
    bar.Parent = root

    local barList = Instance.new("UIListLayout")
    barList.FillDirection = Enum.FillDirection.Horizontal
    barList.Padding = UDim.new(0, 4)
    barList.VerticalAlignment = Enum.VerticalAlignment.Center
    barList.Parent = bar

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -16, 1, -92)
    content.Position = UDim2.fromOffset(8, 86)
    content.BackgroundTransparency = 1
    content.Parent = root

    local pages = {}
    local buttons = {}

    function win:addTab(name)
        local tab = {}

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(0, 26)
        btn.AutomaticSize = Enum.AutomaticSize.X
        btn.BackgroundColor3 = Ui.theme.bg
        btn.Text = name
        btn.Font = Ui.theme.font
        btn.TextSize = 12
        btn.TextColor3 = Ui.theme.dim
        btn.AutoButtonColor = false
        corner(btn, 6)
        btn.Parent = bar

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 2
        page.ScrollBarImageColor3 = Ui.theme.stroke
        page.CanvasSize = UDim2.new()
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = content

        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 6)
        list.Parent = page

        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 4)
        pad.PaddingBottom = UDim.new(0, 12)
        pad.Parent = page

        local function select()
            for _, p in pairs(pages) do p.Visible = false end
            for _, b in pairs(buttons) do b.TextColor3 = Ui.theme.dim end
            page.Visible = true
            btn.TextColor3 = Ui.theme.accent
        end

        table.insert(pages, page)
        table.insert(buttons, btn)
        btn.Activated:Connect(select)
        if #pages == 1 then select() end

        function tab:section(t)
            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, 0, 0, 26)
            holder.BackgroundTransparency = 1
            holder.Parent = page
            local l = text(holder, t, 11, true, Ui.theme.dim)
            l.Position = UDim2.fromOffset(2, 8)
            l.Size = UDim2.new(1, -4, 0, 14)
            local line = Instance.new("Frame")
            line.Size = UDim2.new(1, -4, 0, 1)
            line.Position = UDim2.new(0, 2, 1, -2)
            line.BackgroundColor3 = Ui.theme.stroke
            line.BorderSizePixel = 0
            line.Parent = holder
        end

        function tab:label(t)
            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, 0, 0, 22)
            holder.BackgroundTransparency = 1
            holder.Parent = page
            local l = text(holder, t, 12, false, Ui.theme.dim)
            l.Position = UDim2.fromOffset(2, 4)
        end

        function tab:button(t, cb)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, 0, 0, 38)
            b.BackgroundColor3 = Ui.theme.panel
            b.Text = t
            b.Font = Ui.theme.font
            b.TextSize = 13
            b.TextColor3 = Ui.theme.text
            b.AutoButtonColor = true
            corner(b, 8)
            stroke(b)
            b.Parent = page
            b.Activated:Connect(function()
                local ok, err = pcall(cb)
                if not ok then warn("[killua] " .. tostring(err)) end
            end)
        end

        local function rowFrame(t)
            local r = Instance.new("Frame")
            r.Size = UDim2.new(1, 0, 0, 40)
            r.BackgroundColor3 = Ui.theme.panel
            corner(r, 8)
            stroke(r)
            r.Parent = page
            local l = text(r, t, 12)
            l.Position = UDim2.fromOffset(10, 0)
            l.Size = UDim2.new(1, -60, 1, 0)
            l.TextYAlignment = Enum.TextYAlignment.Center
            return r
        end

        function tab:toggle(t, default, cb)
            local r = rowFrame(t)

            local sw = Instance.new("Frame")
            sw.Size = UDim2.fromOffset(38, 20)
            sw.Position = UDim2.new(1, -48, 0.5, -10)
            sw.BackgroundColor3 = Ui.theme.stroke
            corner(sw, 10)
            sw.Parent = r

            local knob = Instance.new("Frame")
            knob.Size = UDim2.fromOffset(16, 16)
            knob.Position = UDim2.fromOffset(2, 2)
            knob.BackgroundColor3 = Ui.theme.text
            corner(knob, 8)
            knob.Parent = sw

            local hit = Instance.new("TextButton")
            hit.Size = UDim2.fromScale(1, 1)
            hit.BackgroundTransparency = 1
            hit.Text = ""
            hit.Parent = r

            local state = default and true or false

            local function render()
                TweenService:Create(sw, TweenInfo.new(0.12), {
                    BackgroundColor3 = state and Ui.theme.accent or Ui.theme.stroke,
                }):Play()
                TweenService:Create(knob, TweenInfo.new(0.12), {
                    Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
                }):Play()
            end

            render()
            hit.Activated:Connect(function()
                state = not state
                render()
                pcall(cb, state)
            end)

            return function(v)
                state = v
                render()
            end
        end

        function tab:slider(t, min, max, default, cb)
            local r = Instance.new("Frame")
            r.Size = UDim2.new(1, 0, 0, 52)
            r.BackgroundColor3 = Ui.theme.panel
            corner(r, 8)
            stroke(r)
            r.Parent = page

            local l = text(r, t, 12)
            l.Position = UDim2.fromOffset(10, 8)
            l.Size = UDim2.new(1, -60, 0, 14)

            local val = text(r, tostring(default), 12, true, Ui.theme.accent)
            val.Position = UDim2.new(1, -52, 0, 8)
            val.Size = UDim2.fromOffset(42, 14)
            val.TextXAlignment = Enum.TextXAlignment.Right

            local track = Instance.new("TextButton")
            track.Size = UDim2.new(1, -20, 0, 14)
            track.Position = UDim2.fromOffset(10, 32)
            track.BackgroundTransparency = 1
            track.Text = ""
            track.Parent = r

            local rail = Instance.new("Frame")
            rail.Size = UDim2.new(1, 0, 0, 4)
            rail.Position = UDim2.new(0, 0, 0.5, -2)
            rail.BackgroundColor3 = Ui.theme.stroke
            rail.BorderSizePixel = 0
            corner(rail, 2)
            rail.Parent = track

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(0, 0, 1, 0)
            fill.BackgroundColor3 = Ui.theme.accent
            fill.BorderSizePixel = 0
            corner(fill, 2)
            fill.Parent = rail

            local knob = Instance.new("Frame")
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Size = UDim2.fromOffset(14, 14)
            knob.Position = UDim2.fromScale(0, 0.5)
            knob.BackgroundColor3 = Ui.theme.text
            corner(knob, 7)
            knob.Parent = track

            local value = math.clamp(default, min, max)

            local function render()
                local a = (value - min) / math.max(max - min, 1e-6)
                fill.Size = UDim2.fromScale(a, 1)
                knob.Position = UDim2.fromScale(a, 0.5)
                val.Text = string.format("%.0f", value)
            end

            render()

            local sliding = false

            local function setFrom(x)
                local abs = track.AbsolutePosition.X
                local w = track.AbsoluteSize.X
                local a = math.clamp((x - abs) / math.max(w, 1), 0, 1)
                value = math.floor(min + (max - min) * a + 0.5)
                render()
            end

            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch
                    or input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = true
                    setFrom(input.Position.X)
                end
            end)
            UIS.InputChanged:Connect(function(input)
                if sliding and input.UserInputType == Enum.UserInputType.Touch then
                    setFrom(input.Position.X)
                end
            end)
            UIS.InputEnded:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.Touch
                    or input.UserInputType == Enum.UserInputType.MouseButton1) then
                    sliding = false
                    pcall(cb, value)
                end
            end)

            return function(v)
                value = math.clamp(v, min, max)
                render()
            end
        end

        function tab:textbox(t, default, cb)
            local r = rowFrame(t)
            r.Size = UDim2.new(1, 0, 0, 62)

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, -20, 0, 26)
            box.Position = UDim2.new(0, 10, 1, 30)
            box.BackgroundColor3 = Ui.theme.bg
            box.Font = Ui.theme.font
            box.TextSize = 12
            box.Text = default or ""
            box.PlaceholderText = t
            box.TextColor3 = Ui.theme.text
            box.ClearTextOnFocus = false
            corner(box, 6)
            box.Parent = r

            box.FocusLost:Connect(function(enter)
                if enter then pcall(cb, box.Text) end
            end)

            return box
        end

        return tab
    end

    function win:destroy()
        screen:Destroy()
    end

    return win, screen
end

return Ui
