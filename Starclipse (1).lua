--[[
    Starclipse v2 — standalone UI library (PC + телефон)
    Иконки Lucide вшиты по ID, внешние загрузки не нужны.

    Всё, что ниже строки "ДЕМО", можно удалить и писать своё.
    Подсказка: удерживай кнопку или тогл, чтобы вынести её на экран «спутником».
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local LP = Players.LocalPlayer
local ENV = (getgenv and getgenv()) or _G

if ENV.StarclipseWindow then
    pcall(function() ENV.StarclipseWindow:Destroy() end)
end

local TEXT = {
    search = "Поиск функций...", nothing = "Ничего не найдено", settings = "Настройки",
    theme = "Тема", layout = "Расположение", side = "Панель сбоку", bottom = "Панель снизу",
    col2 = "2 колонки", col3 = "3 колонки", size = "Размер UI", key = "Клавиша скрытия",
    stars = "Звёзды на фоне", unpin = "Убрать все спутники", unload = "Выгрузить Starclipse",
    notifications = "Уведомления", clear = "Очистить", empty = "Пока пусто",
    closeTitle = "Закрыть Starclipse?", closeText = "Все включённые функции выключатся.",
    cancel = "Отмена", close = "Закрыть", choose = "Выбрать", hold = "Удерживай",
    mini = "Узкая боковая панель", accent = "Акцент", themeAccent = "Тема", alpha = "Прозрачность",
    radius = "Скругление", sharp = "Строгое", normal = "Обычное", soft = "Мягкое", copied = "Скопировано",
    noClipboard = "Буфер обмена недоступен",
    pinned = "Спутник на экране", unpinned = "Спутник убран", pinHint = "Удерживай его, чтобы убрать",
}

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local THEMES = {
    Eclipse = { Bg = rgb(9,9,14), Panel = rgb(17,17,25), Card = rgb(22,22,32), Element = rgb(32,32,45),
        Text = rgb(244,243,250), Sub = rgb(143,141,166), Accent = rgb(255,184,77), OnAccent = rgb(26,17,4) },
    Nebula = { Bg = rgb(13,9,22), Panel = rgb(22,16,36), Card = rgb(29,21,47), Element = rgb(41,31,65),
        Text = rgb(246,241,255), Sub = rgb(157,142,188), Accent = rgb(170,128,255), OnAccent = rgb(17,6,38) },
    Aurora = { Bg = rgb(6,14,18), Panel = rgb(11,24,30), Card = rgb(15,31,38), Element = rgb(24,45,53),
        Text = rgb(234,250,248), Sub = rgb(127,164,164), Accent = rgb(62,224,186), OnAccent = rgb(2,28,22) },
    Supernova = { Bg = rgb(17,8,10), Panel = rgb(28,14,17), Card = rgb(37,18,22), Element = rgb(53,27,32),
        Text = rgb(255,240,239), Sub = rgb(184,139,141), Accent = rgb(255,92,92), OnAccent = rgb(36,3,3) },
    Daylight = { Bg = rgb(238,240,247), Panel = rgb(222,226,238), Card = rgb(255,255,255), Element = rgb(236,238,246),
        Text = rgb(24,25,36), Sub = rgb(108,112,134), Accent = rgb(56,104,255), OnAccent = rgb(255,255,255) },
}
local THEME_ORDER = { "Eclipse", "Nebula", "Aurora", "Supernova", "Daylight" }

local ACCENTS = { Amber = rgb(216,172,98), Steel = rgb(108,150,212), Sage = rgb(106,176,140),
    Rose = rgb(202,118,130), Indigo = rgb(134,132,214), Silver = rgb(186,192,206) }
local ACCENT_ORDER = { "Amber", "Steel", "Sage", "Rose", "Indigo", "Silver" }

local function buildTheme(name, accent)
    local theme = table.clone(THEMES[name])
    if accent then
        theme.Accent = accent
        local lum = 0.299 * accent.R + 0.587 * accent.G + 0.114 * accent.B
        theme.OnAccent = lum > 0.58 and rgb(16,18,22) or rgb(248,249,252)
    end
    return theme
end

---------------------------------------------------------------- helpers

local function new(class, props, children)
    local o = Instance.new(class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    if o:IsA("GuiButton") then o.AutoButtonColor = false end
    if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
        o.Font = Enum.Font.GothamMedium
        o.TextSize = 13
        o.Text = ""
    end
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then o[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end
local function round() return new("UICorner", { CornerRadius = UDim.new(1, 0) }) end

local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function safe(fn, ...)
    if fn then task.spawn(fn, ...) end
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function v2(input) return Vector2.new(input.Position.X, input.Position.Y) end

-- нижний регистр, включая кириллицу (для поиска)
local function lower(s)
    local out = {}
    for _, c in utf8.codes(s) do
        if c >= 0x410 and c <= 0x42F then c = c + 32
        elseif c == 0x401 then c = 0x451
        elseif c >= 65 and c <= 90 then c = c + 32 end
        out[#out + 1] = utf8.char(c)
    end
    return table.concat(out)
end

---------------------------------------------------------------- icons (Lucide)

local ICONS = {
    home = 10723407389, eye = 10723346959, box = 10709782497, user = 10747373176, users = 10747373426,
    electricity = 10723345749, list = 10723433811, palette = 10734910430, info = 10723415903,
    moon = 10734897102, sun = 10734974297, image = 10723415040, settings = 10734950309,
    ["sliders-horizontal"] = 10734963191, ["mouse-pointer-click"] = 10734898355, crosshair = 10709818534,
    shield = 10734951847, star = 10734966248, bell = 10709775704, check = 10709790644,
    ["check-circle"] = 10709790387, search = 10734943674, minus = 10734896206, plus = 10734924532,
    x = 10747384394, ["x-circle"] = 10747383819, ["alert-triangle"] = 10709753149,
    ["chevron-down"] = 10709790948, ["chevron-up"] = 10709791523, ["chevron-left"] = 10709791281,
    ["chevron-right"] = 10709791437, sidebar = 10734954301, ["layout-grid"] = 10723424838,
    keyboard = 10723416765, pin = 10734922324, ["pin-off"] = 10734922180, ["trash-2"] = 10747362241,
    ["log-out"] = 10723434906, ["wand-2"] = 10747376349, sword = 10734975486, swords = 10734975692,
    target = 10734977012, rocket = 10734934585, flame = 10723376114, gem = 10723396000,
    heart = 10723406885, crown = 10709818626, ["map-pin"] = 10734886004, gauge = 10723395708,
    ["gamepad-2"] = 10723395215, ghost = 10723396107, skull = 10734962068, globe = 10723404337,
    timer = 10734984606, bot = 10709782230, lock = 10723434711, wrench = 10747383470,
    copy = 10709812159, power = 10734930466, coins = 10709811110, car = 10709789810, ["person-standing"] = 10734920149,
}
ICONS.house, ICONS.zap = ICONS.home, ICONS.electricity

local function resolveIcon(name)
    if type(name) == "number" then return "rbxassetid://" .. name end
    if type(name) == "string" and name:find("rbxasset") then return name end
    return "rbxassetid://" .. (ICONS[name] or ICONS.star)
end

---------------------------------------------------------------- window core

local Window, Container, Tab = {}, {}, {}
Window.__index, Container.__index, Tab.__index = Window, Container, Tab

local W, H, TOP, SIDE, PAD, DOCK = 940, 560, 52, 176, 6, 66
local MINI, GAP = 58, 7
local SAVE = "Starclipse_ui.json"

function Window:Connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self.Connections, c)
    return c
end

function Window:paint(obj, prop, key)
    table.insert(self.Paints, { obj, prop, key })
    obj[prop] = type(key) == "function" and key(self.Theme) or self.Theme[key]
    return obj
end

function Window:frame(props, color, radius, children)
    local f = new("Frame", props, children)
    if color then self:paint(f, "BackgroundColor3", color) else f.BackgroundTransparency = 1 end
    if radius then corner(radius).Parent = f end
    return f
end

function Window:button(props, color, radius)
    local b = new("TextButton", props)
    if color then self:paint(b, "BackgroundColor3", color) else b.BackgroundTransparency = 1 end
    if radius then corner(radius).Parent = b end
    return b
end

function Window:label(props, color)
    local l = new("TextLabel", props)
    l.BackgroundTransparency = 1
    l.TextTruncate = Enum.TextTruncate.AtEnd
    if not props.TextXAlignment then l.TextXAlignment = Enum.TextXAlignment.Left end
    self:paint(l, "TextColor3", color or "Text")
    return l
end

function Window:stroke(obj, color, thickness)
    local s = new("UIStroke", { Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = obj })
    self:paint(s, "Color", color)
    return s
end

function Window:icon(parent, name, size, pos, color)
    local o = new("ImageLabel", { BackgroundTransparency = 1, Image = resolveIcon(name), ScaleType = Enum.ScaleType.Fit,
        Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = pos or UDim2.fromScale(0.5, 0.5) })
    self:paint(o, "ImageColor3", color or "Text")
    o.Parent = parent
    return o
end

function Window:iconButton(parent, name, pos, callback, size)
    local b = self:button({ Size = UDim2.fromOffset(size or 28, size or 28), Position = pos, Parent = parent }, "Element", 9)
    self:icon(b, name, 15)
    self:Connect(b.Activated, callback)
    return b
end

-- логотип: гладкая четырёхлучевая звезда поверх солнца
function Window:logo(parent, size, pos)
    local root = self:frame({ Size = UDim2.fromOffset(size, size), Position = pos,
        AnchorPoint = Vector2.new(0.5, 0.5), Parent = parent })
    local function disc(scale, transparency)
        local d = self:frame({ Size = UDim2.fromScale(scale, scale), Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5), Parent = root }, "Accent")
        d.BackgroundTransparency = transparency
        round().Parent = d
        return d
    end
    table.insert(self.Halos, disc(0.92, 0.86))
    disc(0.76, 0.7)
    disc(0.6, 0)
    local star = self:frame({ Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = root })
    local r = math.floor(size / 2)
    -- каждая четверть звезды: квадрат минус круг (круг «вырезается» толстой обводкой)
    for _, q in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
        local quad = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Parent = star,
            AnchorPoint = Vector2.new(q[1], q[2]), Position = UDim2.fromScale(q[1], q[2]),
            Size = UDim2.fromOffset(r + 1, r + 1) })
        local arc = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(q[1], q[2]), Size = UDim2.fromOffset(r * 2, r * 2), Parent = quad }, { round() })
        new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = r, Parent = arc })
    end
    return root, star
end

function Window:corona(obj)
    local stroke = self:stroke(obj, "Accent", 1.4)
    local g = new("UIGradient", { Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.35, 0.85),
        NumberSequenceKeypoint.new(0.75, 0.9), NumberSequenceKeypoint.new(1, 0.25) }), Parent = stroke })
    table.insert(self.Coronas, g)
end

function Window:beginDrag(input, onMove, onEnd, from)
    if self.Drag then return end
    local locked = {}
    local p = from
    while p and p ~= self.Gui do
        if p:IsA("ScrollingFrame") and p.ScrollingEnabled then
            p.ScrollingEnabled = false
            table.insert(locked, p)
        end
        p = p.Parent
    end
    self.Drag = { input = input, move = onMove, stop = onEnd, locked = locked }
end

-- нажатие + долгое удержание на одной кнопке
function Window:press(button, tap, long)
    local token, used = 0, false
    self:Connect(button.InputBegan, function(input)
        if not isPress(input) then return end
        token, used = token + 1, false
        local mine, start = token, v2(input)
        local mouseStart = UserInputService:GetMouseLocation()
        task.delay(0.55, function()
            if mine ~= token or self.Dead then return end
            local held, moved
            if input.UserInputType == Enum.UserInputType.Touch then
                held = input.UserInputState ~= Enum.UserInputState.End
                moved = (v2(input) - start).Magnitude
            else
                held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                moved = (UserInputService:GetMouseLocation() - mouseStart).Magnitude
            end
            if held and moved < 10 then
                used = true
                long()
            end
        end)
    end)
    self:Connect(button.InputEnded, function(input)
        if isPress(input) then token = token + 1 end
    end)
    self:Connect(button.Activated, function()
        token = token + 1
        if used then used = false return end
        tap()
    end)
end

function Window:viewport()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

-- на низких экранах (телефон боком) окно не сжимается до мелкого текста, а становится ниже
function Window:fitScale()
    local v = self:viewport()
    local dock = self.Compact and DOCK or 0
    local byWidth = math.min(1, (v.X - 16) / W)
    local full = math.min(byWidth, (v.Y - 62) / (H + dock))
    local readable = math.min(0.78, byWidth, (v.Y - 62) / (300 + dock))
    return math.max(0.35, full, readable)
end

function Window:dimensions()
    local v = self:viewport()
    if self.Portrait then -- узкий вертикальный экран: окно по ширине телефона, одна колонка
        return math.clamp(v.X - 24, 300, 560), math.clamp(v.Y - 96 - DOCK, 360, 620)
    end
    local height = math.floor((v.Y - 62) / self:fitScale()) - (self.Compact and DOCK or 0)
    return W, math.clamp(height, 300, H)
end

function Window:docked() return self.Compact or self.Portrait end

function Window:targetScale()
    if self:viewport().X < 620 then return math.clamp(self.UserScale, 0.72, 1.15) end
    return self:fitScale() * self.UserScale
end

function Window:basePosition()
    local lift = self:docked() and DOCK / 2 * self:targetScale() or 0
    return UDim2.new(0.5, self.Offset.X, 0.5, 22 + self.Offset.Y - lift)
end

function Window:applyTab(tab)
    local mini = self.Mini
    if tab.Label then tab.Label.Visible = not mini end
    if tab.Badge then tab.Badge.Visible = not mini end
    tab.Icon.Position = (mini or not tab.Label) and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 20, 0.5, 0)
end

function Window:updateDock()
    local n = #self.Tabs + 1
    local content = n * 42 - 4
    local width = self:dimensions()
    self.Dock.Size = UDim2.fromOffset(math.min(content + 12, 8 * 42 + 8, width), self.Dock.Size.Y.Offset)
    self.DockList.CanvasSize = UDim2.fromOffset(content, 0)
end

function Window:applyLayout()
    local c = self:docked()
    local side = self.Mini and MINI or SIDE
    tween(self.Side, 0.4, { Position = c and UDim2.new(0, 0, 1, 0) or UDim2.fromOffset(0, TOP),
        Size = UDim2.new(0, side, 1, -TOP) })
    tween(self.Sheet, 0.45, { Position = UDim2.fromOffset(c and PAD or side, TOP),
        Size = UDim2.new(1, -(c and PAD * 2 or side + PAD), 1, -TOP - PAD) })
    for _, tab in ipairs(self.Tabs) do self:applyTab(tab) end
    for _, obj in ipairs(self.ProfileExtra) do obj.Visible = not self.Mini end
    if c then
        if not self.Dock.Visible then
            self.Dock.Visible = true
            self.Dock.Position = UDim2.new(0.5, 0, 1, -48)
        end
        tween(self.Dock, 0.5, { Position = UDim2.new(0.5, 0, 1, 10) }, Enum.EasingStyle.Back)
    elseif self.Dock.Visible then
        tween(self.Dock, 0.3, { Position = UDim2.new(0.5, 0, 1, -48) })
        task.delay(0.3, function()
            if not self:docked() and not self.Dead then self.Dock.Visible = false end
        end)
    end
end

function Window:reflow()
    self.Portrait = self:viewport().X < 620
    local width, height = self:dimensions()
    self.Root.Size = UDim2.fromOffset(width, height)
    self:updateDock()
    for _, tab in ipairs(self.Tabs) do self:relayout(tab) end
    self:applyLayout()
    tween(self.Scale, 0.45, { Scale = self:targetScale() })
    tween(self.Root, 0.45, { Position = self:basePosition() })
end

function Window:save()
    if self.Loading or not writefile then return end
    pcall(function()
        writefile(SAVE, HttpService:JSONEncode({ theme = self.ThemeName, columns = self.Columns,
            scale = self.UserScale, compact = self.Compact, stars = self.Stars, key = self.Key.Name,
            mini = self.Mini, alpha = self.Alpha, radius = self.Radius,
            accent = self.AccentColor and self.AccentColor:ToHex() or nil }))
    end)
end

function Window:refresh()
    for _, fn in ipairs(self.Refreshers) do fn() end
end

function Window:SetScale(value)
    self.UserScale = math.clamp(value, 0.6, 1.4)
    self:reflow()
    self:save()
end

function Window:SetVisible(state)
    if self.Dead or state == self.Visible then return end
    self.Visible = state
    self.Token = (self.Token or 0) + 1
    local token = self.Token
    if state then
        self.Root.Visible = true
        self.Scale.Scale = self:targetScale() * 0.86
        tween(self.Scale, 0.38, { Scale = self:targetScale() }, Enum.EasingStyle.Back)
    else
        tween(self.Scale, 0.18, { Scale = self:targetScale() * 0.86 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.18, function()
            if token == self.Token and not self.Dead then self.Root.Visible = false end
        end)
    end
    self:refresh()
end

function Window:Toggle() self:SetVisible(not self.Visible) end

function Window:OnDestroy(fn) table.insert(self.Cleanups, fn) end

function Window:Destroy()
    if self.Dead then return end
    self.Dead = true
    for _, t in ipairs(self.Toggles) do
        if t.Value then
            t.Value = false
            safe(t.Callback, false)
        end
    end
    for _, fn in ipairs(self.Cleanups) do safe(fn) end
    for _, c in ipairs(self.Connections) do c:Disconnect() end
    table.clear(self.Connections)
    table.clear(self.Paints)
    table.clear(self.Index)
    self.Gui:Destroy()
    if ENV.StarclipseWindow == self then ENV.StarclipseWindow = nil end
end

function Window:SetTheme(name)
    if not THEMES[name] then return end
    self.Theme, self.ThemeName = buildTheme(name, self.AccentColor), name
    for i = #self.Paints, 1, -1 do
        local obj, prop, key = table.unpack(self.Paints[i])
        if obj.Parent == nil then
            table.remove(self.Paints, i)
        else
            local color = type(key) == "function" and key(self.Theme) or self.Theme[key]
            if obj:IsA("UIStroke") then obj[prop] = color else tween(obj, 0.3, { [prop] = color }) end
        end
    end
    self:refresh()
    self:save()
end

function Window:SetAccent(accent) -- Color3, имя из списка или nil (цвет темы)
    if typeof(accent) == "Color3" then self.AccentColor = accent
    else self.AccentColor = ACCENTS[accent] end
    self:SetTheme(self.ThemeName)
end

function Window:SetTransparency(alpha)
    self.Alpha = math.clamp(alpha, 0, 0.35)
    for _, obj in ipairs({ self.Main, self.Sheet, self.Dock }) do obj.BackgroundTransparency = self.Alpha end
    self:save()
end

function Window:SetCornerRadius(radius)
    self.Radius = math.clamp(radius, 4, 24)
    for obj, delta in pairs({ [self.Main] = 0, [self.Dock] = -2, [self.Sheet] = -4, [self.Settings] = -4 }) do
        local c = obj:FindFirstChildOfClass("UICorner")
        if c then c.CornerRadius = UDim.new(0, math.max(2, self.Radius + delta)) end
    end
    self:refresh()
    self:save()
end

function Window:SetCompactSidebar(state) -- только иконки в боковой панели
    self.Mini = state == true
    self:applyLayout()
    self:refresh()
    self:save()
end

function Window:SetToggleKey(key)
    self.Key = key
    self:save()
end

function Window:GetScale() return self.UserScale end

---------------------------------------------------------------- containers & elements

function Window:container(holder, path, onResize, reveal)
    new("UIListLayout", { Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
    return setmetatable({ Win = self, Holder = holder, Path = path, Items = {}, OnResize = onResize,
        Reveal = reveal }, Container)
end

function Container:Height()
    local h, n = 0, 0
    for _, f in ipairs(self.Items) do
        if f.Visible then h = h + f.Size.Y.Offset; n = n + 1 end
    end
    return h + math.max(0, n - 1) * GAP
end

function Container:add(frame, name)
    table.insert(self.Items, frame)
    frame.LayoutOrder = #self.Items
    frame.Parent = self.Holder
    self.Win:Connect(frame:GetPropertyChangedSignal("Size"), self.OnResize)
    if name then
        table.insert(self.Win.Index, { Name = name, Path = self.Path, Frame = frame, Reveal = self.Reveal })
    end
    self.OnResize()
end

local function row(win, height, color)
    local f = win:frame({ Size = UDim2.new(1, 0, 0, height), ClipsDescendants = true }, color or "Element", 8)
    return f
end

local function header(win, parent, text, right)
    return win:label({ Text = text, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -(right or 18), 0, 34),
        Parent = parent })
end

local function hit(parent, height)
    return new("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height or 34), Parent = parent })
end

function Container:Label(text, subText)
    local win = self.Win
    if type(text) == "table" then text, subText = text.Name, text.Desc end
    local f = row(win, 34)
    local main = win:label({ Text = text, Position = UDim2.fromOffset(9, 7), TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top, Parent = f }, subText and "Text" or "Sub")
    local sub = win:label({ Text = subText or "", TextSize = 11, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top, Visible = subText ~= nil, Parent = f }, "Sub")
    main.TextTruncate, sub.TextTruncate = Enum.TextTruncate.None, Enum.TextTruncate.None
    local function fit()
        local width = f.AbsoluteSize.X / win.Scale.Scale - 18
        if width < 40 then width = 210 end
        local function measure(label)
            return TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(width, 2000)).Y
        end
        local a = measure(main)
        local b = sub.Visible and measure(sub) + 3 or 0
        main.Size = UDim2.new(1, -18, 0, a)
        sub.Position = UDim2.fromOffset(9, 10 + a)
        sub.Size = UDim2.new(1, -18, 0, math.max(b - 3, 0))
        if f.Size.Y.Offset ~= a + b + 14 then f.Size = UDim2.new(1, 0, 0, a + b + 14) end
    end
    self:add(f, text)
    win:Connect(f:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()
    return { Set = function(_, t, st)
        main.Text = t
        if st then sub.Text, sub.Visible = st, true end
        fit()
    end }
end

local function titleRow(win, o, right, color, textColor)
    local height = o.Desc and 48 or 34
    local f = row(win, height, color)
    win:label({ Text = o.Name, Position = UDim2.fromOffset(9, o.Desc and 4 or 0),
        Size = UDim2.new(1, -right, 0, o.Desc and 22 or 34), Parent = f }, textColor)
    if o.Desc then
        win:label({ Text = o.Desc, Position = UDim2.fromOffset(9, 26), Size = UDim2.new(1, -right, 0, 15),
            TextSize = 10, Parent = f }, textColor or "Sub")
    end
    return f, height
end

function Container:Button(o)
    local win = self.Win
    local color, textColor
    if o.Variant == "Primary" then
        color, textColor = "Accent", "OnAccent"
    elseif o.Variant == "Danger" then
        color = function() return rgb(206, 76, 88) end
        textColor = function() return rgb(255, 245, 245) end
    end
    local f, height = titleRow(win, o, 40, color, textColor)
    local iconName = o.Icon or "mouse-pointer-click"
    win:icon(f, iconName, 15, UDim2.new(1, -17, 0.5, 0), textColor or "Accent")
    win:press(hit(f, height), function()
        local m = UserInputService:GetMouseLocation()
        local x = math.clamp(m.X - f.AbsolutePosition.X, 0, f.AbsoluteSize.X)
        local wave = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, x / win.Scale.Scale, 0.5, 0),
            Size = UDim2.fromOffset(0, 0), BackgroundColor3 = o.Variant and Color3.new(1, 1, 1) or win.Theme.Accent,
            BackgroundTransparency = 0.6, Parent = f })
        round().Parent = wave
        tween(wave, 0.5, { Size = UDim2.fromOffset(320, 320), BackgroundTransparency = 1 })
        task.delay(0.5, function() wave:Destroy() end)
        safe(o.Callback)
    end, function()
        win:Pin({ Key = self.Path .. o.Name, Name = o.Name, Icon = iconName, Tap = function() safe(o.Callback) end })
    end)
    self:add(f, o.Name)
    return { Fire = function() safe(o.Callback) end }
end

function Container:Toggle(o)
    local win = self.Win
    local f, height = titleRow(win, o, 52)
    local state = { Value = o.Default == true, Callback = o.Callback, Listeners = {} }
    local track = new("Frame", { Size = UDim2.fromOffset(32, 18), Position = UDim2.new(1, -40, 0.5, -9), Parent = f }, { round() })
    local knob = new("Frame", { Size = UDim2.fromOffset(12, 12), Parent = track }, { round() })
    local function trackColor(t) return state.Value and t.Accent or t.Card end
    local function knobColor(t) return state.Value and t.OnAccent or t.Sub end
    win:paint(track, "BackgroundColor3", trackColor)
    win:paint(knob, "BackgroundColor3", knobColor)
    function state:Set(v, silent)
        v = v == true
        if v == self.Value then return end
        self.Value = v
        tween(track, 0.2, { BackgroundColor3 = trackColor(win.Theme) })
        tween(knob, 0.25, { Position = UDim2.fromOffset(v and 17 or 3, 3),
            BackgroundColor3 = knobColor(win.Theme) }, Enum.EasingStyle.Back)
        for _, fn in ipairs(self.Listeners) do fn() end
        if not silent then safe(o.Callback, v) end
    end
    function state:Get() return self.Value end
    knob.Position = UDim2.fromOffset(state.Value and 17 or 3, 3)
    win:press(hit(f, height), function() state:Set(not state.Value) end, function()
        win:Pin({ Key = self.Path .. o.Name, Name = o.Name, Icon = o.Icon or "power", State = state,
            Tap = function() state:Set(not state.Value) end })
    end)
    -- настройки самого UI не сбрасываются при выгрузке
    if not o.Persistent then table.insert(win.Toggles, state) end
    self:add(f, o.Name)
    if state.Value and not o.Persistent then safe(o.Callback, true) end
    return state
end

function Container:Slider(o)
    local win = self.Win
    local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
    local state = { Value = math.clamp(o.Default or min, min, max) }
    local f = row(win, 48)
    win:label({ Text = o.Name, Position = UDim2.fromOffset(9, 3), Size = UDim2.new(1, -66, 0, 24), Parent = f })
    local value = new("TextBox", { BackgroundTransparency = 1, Position = UDim2.new(1, -59, 0, 3),
        Size = UDim2.fromOffset(50, 24), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12,
        ClearTextOnFocus = false, Parent = f })
    win:paint(value, "TextColor3", "Accent")
    local bar = win:frame({ Position = UDim2.new(0, 11, 0, 33), Size = UDim2.new(1, -22, 0, 5), Parent = f }, "Card", 3)
    local fill = win:frame({ Parent = bar }, "Accent", 3)
    local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(11, 11),
        BackgroundColor3 = Color3.new(1,1,1), Parent = bar }, { round() })
    local function draw()
        local a = (state.Value - min) / math.max(max - min, 1e-6)
        tween(fill, 0.08, { Size = UDim2.fromScale(a, 1) })
        tween(knob, 0.08, { Position = UDim2.fromScale(a, 0.5) })
        local v = math.floor(state.Value * 100 + 0.5) / 100
        value.Text = tostring(v) .. (o.Suffix or "")
    end
    function state:Set(v, silent)
        v = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
        if v == self.Value then return end
        self.Value = v
        draw()
        if not silent then safe(o.Callback, v) end
    end
    function state:Get() return self.Value end
    draw()
    win:Connect(value.FocusLost, function()
        local n = tonumber((value.Text:gsub("[^%d%.%-]", "")))
        if n then
            state:Set(n)
            safe(o.Released, state.Value)
        end
        draw()
    end)
    local area = new("TextButton", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 24),
        Size = UDim2.new(1, 0, 0, 24), Parent = f })
    win:Connect(area.InputBegan, function(input)
        if not isPress(input) then return end
        local function move(p)
            state:Set(min + (max - min) * math.clamp((p.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
        end
        win:beginDrag(input, move, function() safe(o.Released, state.Value) end, f)
        move(v2(input))
    end)
    self:add(f, o.Name)
    return state
end

-- опция: "Имя" или { Name, Icon, Settings = { {Type="Toggle", ...}, ... } }
function Container:Dropdown(o)
    local win = self.Win
    local state = { Selected = {}, Open = false }
    local rows = {}
    local f = row(win, 34)
    win:label({ Text = o.Name, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(0.5, -9, 0, 34), Parent = f })
    local current = win:label({ Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, -28, 0, 34),
        TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12, Parent = f }, "Sub")
    local arrow = win:icon(f, "chevron-down", 13, UDim2.new(1, -14, 0, 17), "Sub")
    local list = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 34),
        Size = UDim2.new(1, -8, 1, -38), Parent = f })
    new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })

    local function total()
        local h = 0
        for _, r in ipairs(rows) do h = h + r.frame.Size.Y.Offset + 3 end
        return h
    end
    local function resize(animate)
        local h = total()
        local size = UDim2.new(1, 0, 0, state.Open and (38 + h) or 34)
        if animate then tween(f, 0.28, { Size = size }) else f.Size = size end
    end
    function state:Get()
        local out = {}
        for _, r in ipairs(rows) do
            if self.Selected[r.name] then table.insert(out, r.name) end
        end
        if o.Multi then return out end
        return out[1]
    end
    local function draw()
        local names = {}
        for _, r in ipairs(rows) do
            local on = state.Selected[r.name] == true
            if on then table.insert(names, r.name) end
            r.check.Visible = on
            tween(r.mark, 0.2, { BackgroundTransparency = on and 0 or 1 })
        end
        current.Text = #names == 0 and TEXT.choose or table.concat(names, ", ")
    end
    function state:Set(value, silent)
        table.clear(self.Selected)
        if type(value) == "table" then
            for _, n in ipairs(value) do self.Selected[n] = true end
        elseif value ~= nil then
            self.Selected[value] = true
        end
        draw()
        if not silent then safe(o.Callback, self:Get()) end
    end

    local function build(option, order)
        local info = type(option) == "table" and option or { Name = option }
        local r = { name = info.Name, expanded = false }
        r.frame = win:frame({ Size = UDim2.new(1, -3, 0, 29), ClipsDescendants = true, LayoutOrder = order, Parent = list }, "Card", 7)
        r.mark = win:frame({ Position = UDim2.fromOffset(3, 7), Size = UDim2.fromOffset(3, 15), Parent = r.frame }, "Accent", 2)
        local x = 11
        if info.Icon then
            win:icon(r.frame, info.Icon, 14, UDim2.fromOffset(19, 14))
            x = 31
        end
        local right = info.Settings and 48 or 24
        win:label({ Text = info.Name, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - right, 0, 29),
            TextSize = 12, Parent = r.frame })
        r.check = win:icon(r.frame, "check", 13, UDim2.new(1, info.Settings and -36 or -13, 0, 14), "Accent")
        win:Connect(hit(r.frame, 29).Activated, function()
            if o.Multi then
                state.Selected[r.name] = not state.Selected[r.name] or nil
                draw()
                safe(o.Callback, state:Get())
            else
                state:Set(r.name)
                state.Open = false
                tween(arrow, 0.2, { Rotation = 0 })
                resize(true)
            end
        end)
        if info.Settings then
            local body = win:frame({ Position = UDim2.fromOffset(4, 31), Size = UDim2.new(1, -8, 0, 0), Parent = r.frame })
            body.AutomaticSize = Enum.AutomaticSize.Y
            local sub
            local function subResize(animate)
                if not sub then return end
                local size = UDim2.new(1, -3, 0, r.expanded and (35 + sub:Height()) or 29)
                if animate then tween(r.frame, 0.25, { Size = size }) else r.frame.Size = size end
            end
            sub = win:container(body, self.Path .. " › " .. info.Name, function() subResize() end, function()
                if self.Reveal then self.Reveal() end
                state.Open, r.expanded = true, true
                resize()
                subResize()
            end)
            for _, s in ipairs(info.Settings) do
                if sub[s.Type] then sub[s.Type](sub, s) end
            end
            local gear = new("TextButton", { BackgroundTransparency = 1, Position = UDim2.new(1, -26, 0, 1),
                Size = UDim2.fromOffset(26, 27), ZIndex = 3, Parent = r.frame })
            win:icon(gear, "sliders-horizontal", 13, nil, "Sub")
            win:Connect(gear.Activated, function()
                r.expanded = not r.expanded
                subResize(true)
            end)
        end
        win:Connect(r.frame:GetPropertyChangedSignal("Size"), function() resize() end)
        table.insert(rows, r)
    end

    function state:Refresh(options)
        for _, r in ipairs(rows) do r.frame:Destroy() end
        table.clear(rows)
        for i, option in ipairs(options) do build(option, i) end
        draw()
        resize()
    end
    win:Connect(hit(f).Activated, function()
        state.Open = not state.Open
        tween(arrow, 0.25, { Rotation = state.Open and 180 or 0 })
        resize(true)
    end)
    self:add(f, o.Name)
    state:Refresh(o.Options or {})
    if o.Default ~= nil then state:Set(o.Default, true) end
    return state
end

function Container:ColorPicker(o)
    local win = self.Win
    local state = { Value = o.Default or Color3.fromRGB(255, 184, 77), Open = false }
    local h, s, v = state.Value:ToHSV()
    local f = row(win, 34)
    header(win, f, o.Name, 48)
    local swatch = new("Frame", { Size = UDim2.fromOffset(28, 18), Position = UDim2.new(1, -36, 0, 8), Parent = f }, { corner(6) })
    win:Connect(hit(f).Activated, function()
        state.Open = not state.Open
        tween(f, 0.28, { Size = UDim2.new(1, 0, 0, state.Open and 166 or 34) })
    end)
    local sv = new("TextButton", { Position = UDim2.fromOffset(9, 36), Size = UDim2.new(1, -18, 0, 90), Parent = f }, { corner(6) })
    for i = 1, 2 do
        new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = i == 1 and Color3.new(1,1,1) or Color3.new(0,0,0),
            Parent = sv }, { corner(6), new("UIGradient", { Rotation = i == 1 and 0 or 90,
            Transparency = i == 1 and NumberSequence.new(0, 1) or NumberSequence.new(1, 0) }) })
    end
    local dot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), ZIndex = 3, Parent = sv },
        { round(), new("UIStroke", { Color = Color3.new(1,1,1), Thickness = 2 }) })
    local keys = {}
    for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)) end
    local hue = new("TextButton", { Position = UDim2.fromOffset(9, 133), Size = UDim2.new(1, -18, 0, 12),
        BackgroundColor3 = Color3.new(1,1,1), Parent = f }, { round(), new("UIGradient", { Color = ColorSequence.new(keys) }) })
    local pin = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 16),
        BackgroundColor3 = Color3.new(1,1,1), Parent = hue }, { round() })
    local hex = win:label({ Position = UDim2.fromOffset(9, 148), Size = UDim2.new(1, -18, 0, 15),
        TextSize = 11, Parent = f }, "Sub")
    local function draw()
        swatch.BackgroundColor3 = state.Value
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        dot.Position = UDim2.fromScale(s, 1 - v)
        dot.BackgroundColor3 = state.Value
        pin.Position = UDim2.fromScale(h, 0.5)
        hex.Text = "#" .. state.Value:ToHex():upper()
    end
    function state:Set(color, silent)
        self.Value = color
        h, s, v = color:ToHSV()
        draw()
        if not silent then safe(o.Callback, color) end
    end
    function state:Get() return self.Value end
    local function update()
        state.Value = Color3.fromHSV(h, s, v)
        draw()
        safe(o.Callback, state.Value)
    end
    local function bind(obj, fn)
        win:Connect(obj.InputBegan, function(input)
            if not isPress(input) then return end
            local function move(p)
                local a = (p - obj.AbsolutePosition) / obj.AbsoluteSize
                fn(math.clamp(a.X, 0, 1), math.clamp(a.Y, 0, 1))
                update()
            end
            win:beginDrag(input, move, nil, obj)
            move(v2(input))
        end)
    end
    bind(sv, function(x, y) s, v = x, 1 - y end)
    bind(hue, function(x) h = x end)
    draw()
    self:add(f, o.Name)
    return state
end
Container.Pallet = Container.ColorPicker

function Container:Hold(o)
    local win = self.Win
    local duration = o.Duration or 1.5
    local f = row(win, 34)
    local fill = win:frame({ Size = UDim2.fromScale(0, 1), Parent = f }, "Accent", 8)
    fill.BackgroundTransparency = 0.55
    header(win, f, o.Name, 76)
    win:label({ Text = TEXT.hold, Position = UDim2.new(1, -72, 0, 0), Size = UDim2.fromOffset(63, 34),
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Parent = f }, "Sub")
    local b = hit(f)
    local token = 0
    local function cancel()
        token = token + 1
        tween(fill, 0.25, { Size = UDim2.fromScale(0, 1) })
    end
    win:Connect(b.InputBegan, function(input)
        if not isPress(input) then return end
        token = token + 1
        local mine, start = token, v2(input)
        tween(fill, duration, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
        local watch
        watch = win:Connect(RunService.Heartbeat, function()
            -- палец ушёл (скролл) или отпустил
            if mine ~= token or input.UserInputState == Enum.UserInputState.End
                or (v2(input) - start).Magnitude > 24 and input.UserInputType == Enum.UserInputType.Touch then
                watch:Disconnect()
                if mine == token then cancel() end
            end
        end)
        task.delay(duration, function()
            if mine == token and not win.Dead then
                safe(o.Callback)
                cancel()
            end
        end)
    end)
    win:Connect(b.InputEnded, function(input)
        if isPress(input) then cancel() end
    end)
    self:add(f, o.Name)
    return {}
end

function Container:PBar(o)
    local win = self.Win
    local state = { Value = 0, Max = o.Max or 5 }
    local f = row(win, 48)
    win:label({ Text = o.Name, Position = UDim2.fromOffset(9, 3), Size = UDim2.new(1, -66, 0, 24), Parent = f })
    local count = win:label({ Position = UDim2.new(1, -59, 0, 3), Size = UDim2.fromOffset(50, 24),
        TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12, Parent = f }, "Accent")
    local bar = win:frame({ Position = UDim2.new(0, 9, 0, 32), Size = UDim2.new(1, -18, 0, 8), Parent = f }, "Card", 4)
    local fill = win:frame({ Parent = bar }, "Accent", 4)
    local function draw()
        count.Text = state.Value .. " / " .. state.Max
        tween(fill, 0.3, { Size = UDim2.fromScale(state.Value / state.Max, 1) })
    end
    function state:Set(n)
        if win.Dead then return end
        local before = self.Value
        self.Value = math.clamp(n, 0, self.Max)
        draw()
        if self.Value == self.Max and before < self.Max then
            safe(o.Callback)
            if o.AutoReset ~= false then
                task.delay(0.9, function()
                    if not win.Dead then self.Value = 0; draw() end
                end)
            end
        end
    end
    function state:Add(n) self:Set(self.Value + (n or 1)) end
    function state:Reset() self:Set(0) end
    draw()
    self:add(f, o.Name)
    return state
end

function Container:Keybind(o)
    local win = self.Win
    local f = row(win, 34)
    header(win, f, o.Name, 74)
    local box = win:button({ Position = UDim2.new(1, -68, 0, 6), Size = UDim2.fromOffset(62, 22), Parent = f }, "Card", 7)
    local text = win:label({ Size = UDim2.fromScale(1, 1), TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = box }, "Accent")
    local state, waiting = { Value = o.Default }, false
    local function draw() text.Text = waiting and "..." or (state.Value and state.Value.Name or "—") end
    function state:Set(key)
        self.Value = key
        draw()
        safe(o.Changed, key)
    end
    win:Connect(box.Activated, function()
        waiting = true
        draw()
    end)
    win:Connect(UserInputService.InputBegan, function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if waiting then
            waiting = false
            state:Set(input.KeyCode)
        elseif not processed and input.KeyCode == state.Value then
            safe(o.Callback)
        end
    end)
    draw()
    self:add(f, o.Name)
    return state
end

function Container:Input(o)
    local win = self.Win
    local f = row(win, 58)
    win:label({ Text = o.Name, Position = UDim2.fromOffset(9, 2), Size = UDim2.new(1, -18, 0, 24), Parent = f })
    local bg = win:frame({ Position = UDim2.fromOffset(6, 28), Size = UDim2.new(1, -12, 0, 24), Parent = f }, "Card", 7)
    local box = new("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(1, -16, 1, 0), Text = o.Default or "", PlaceholderText = o.Placeholder or "",
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12,
        ClipsDescendants = true, Parent = bg })
    win:paint(box, "TextColor3", "Text")
    win:paint(box, "PlaceholderColor3", "Sub")
    win:Connect(box.FocusLost, function(enter) safe(o.Callback, box.Text, enter) end)
    self:add(f, o.Name)
    return { Get = function() return box.Text end, Set = function(_, v) box.Text = v end }
end

-- картинка (Image = id) или 3D объект (Model = Instance), который крутится пальцем/мышью
function Container:Frame(o)
    local win = self.Win
    local height = o.Height or 140
    local f = row(win, height + (o.Name and 26 or 0))
    if o.Name then
        win:label({ Text = o.Name, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -18, 0, 28), Parent = f })
    end
    local area = { Position = UDim2.new(0, 5, 0, o.Name and 27 or 5), Size = UDim2.new(1, -10, 0, height - 10),
        BackgroundTransparency = 1, Parent = f }
    if o.Image then
        area.Image = type(o.Image) == "number" and ("rbxassetid://" .. o.Image) or o.Image
        area.ScaleType = Enum.ScaleType.Fit
        new("ImageLabel", area, { corner(6) })
    elseif o.Model then
        area.Ambient = Color3.fromRGB(170, 170, 180)
        area.LightColor = Color3.new(1, 1, 1)
        local vp = new("ViewportFrame", area)
        local world = new("WorldModel", { Parent = vp })
        local model = o.Model:Clone()
        if model:IsA("BasePart") then
            local wrap = Instance.new("Model")
            model.Parent = wrap
            model = wrap
        end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("LuaSourceContainer") then d:Destroy() end
        end
        model.Parent = world
        local cf, size = model:GetBoundingBox()
        local cam = new("Camera", { FieldOfView = 30, Parent = vp })
        vp.CurrentCamera = cam
        local yaw, pitch, spin = math.pi, -0.15, true
        local dist = size.Magnitude / 2 / math.tan(math.rad(15))
        local function draw()
            cam.CFrame = CFrame.new(cf.Position) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, dist)
        end
        draw()
        win:Connect(RunService.RenderStepped, function(dt)
            if spin and win.Visible then
                yaw = yaw + dt * 0.6
                draw()
            end
        end)
        local grab = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = vp })
        win:Connect(grab.InputBegan, function(input)
            if not isPress(input) then return end
            spin = false
            local last = v2(input)
            win:beginDrag(input, function(p)
                yaw = yaw - (p.X - last.X) * 0.012
                pitch = math.clamp(pitch - (p.Y - last.Y) * 0.008, -1.2, 1.2)
                last = p
                draw()
            end, nil, f)
        end)
    end
    self:add(f, o.Name)
    return {}
end

local function copyText(text)
    local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
    return fn ~= nil and (pcall(fn, text))
end

function Container:Stat(o)
    local win = self.Win
    local height = o.Note and 52 or 38
    local f = row(win, height)
    local x = 10
    if o.Icon then
        win:icon(f, o.Icon, 17, UDim2.new(0, 19, 0.5, 0), "Accent")
        x = 36
    end
    win:label({ Text = o.Name, Position = UDim2.fromOffset(x, o.Note and 8 or 0),
        Size = UDim2.new(0.6, -x, 0, o.Note and 17 or height), TextSize = 12, Parent = f }, "Sub")
    local value = win:label({ Text = tostring(o.Value or "—"), Position = UDim2.new(0.6, 0, 0, o.Note and 7 or 0),
        Size = UDim2.new(0.4, -10, 0, o.Note and 19 or height), Font = Enum.Font.GothamBold, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Right, Parent = f })
    local note = win:label({ Text = o.Note or "", Position = UDim2.fromOffset(x, 29),
        Size = UDim2.new(1, -x - 10, 0, 15), TextSize = 10, Visible = o.Note ~= nil, Parent = f }, "Sub")
    self:add(f, o.Name)
    return { Set = function(_, v, n)
        value.Text = tostring(v)
        if n then note.Text = n end
    end }
end

function Container:Progress(o)
    local win = self.Win
    local f = row(win, 46)
    win:label({ Text = o.Name, Position = UDim2.fromOffset(9, 4), Size = UDim2.new(1, -62, 0, 22), Parent = f })
    local text = win:label({ Position = UDim2.new(1, -54, 0, 4), Size = UDim2.fromOffset(45, 22), TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right, Parent = f }, "Accent")
    local bar = win:frame({ Position = UDim2.fromOffset(9, 31), Size = UDim2.new(1, -18, 0, 6), Parent = f }, "Card", 3)
    local fill = win:frame({ Parent = bar }, "Accent", 3)
    local state = { Value = 0 }
    function state:Set(v)
        self.Value = math.clamp(v, 0, 100)
        text.Text = math.floor(self.Value + 0.5) .. "%"
        tween(fill, 0.3, { Size = UDim2.fromScale(self.Value / 100, 1) })
    end
    state:Set(o.Default or 0)
    self:add(f, o.Name)
    return state
end

function Container:CopyRow(o)
    local win = self.Win
    local current = tostring(o.Value or "")
    local f = row(win, 36)
    local text = win:label({ Text = o.Name .. ": " .. current, Position = UDim2.fromOffset(9, 0),
        Size = UDim2.new(1, -44, 1, 0), TextSize = 12, Parent = f })
    local icon = win:icon(f, "copy", 15, UDim2.new(1, -18, 0.5, 0), "Accent")
    win:Connect(hit(f, 36).Activated, function()
        local ok = copyText(current)
        icon.Image = resolveIcon(ok and "check" or "x")
        task.delay(1.2, function() icon.Image = resolveIcon("copy") end)
        win:Notify({ Title = ok and TEXT.copied or TEXT.noClipboard, Content = current,
            Type = ok and "success" or "warning", Duration = 2.5 })
    end)
    self:add(f, o.Name)
    return { Set = function(_, v)
        current = tostring(v)
        text.Text = o.Name .. ": " .. current
    end, Get = function() return current end }
end

-- таблетки выбора, сами переносятся на новую строку
function Container:Chips(o)
    local win = self.Win
    local options = o.Options or {}
    local state = { Value = o.Default or options[1] }
    local f = row(win, 40)
    if o.Name then
        win:label({ Text = o.Name, Position = UDim2.fromOffset(9, 2), Size = UDim2.new(1, -18, 0, 24), Parent = f })
    end
    local chips = {}
    local function bg(name, t) return state.Value == name and t.Accent or t.Card end
    local function fg(name, t) return state.Value == name and t.OnAccent or t.Sub end
    for _, name in ipairs(options) do
        local b = win:button({ Parent = f }, function(t) return bg(name, t) end, 13)
        local l = win:label({ Text = name, Size = UDim2.fromScale(1, 1), TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center, Parent = b }, function(t) return fg(name, t) end)
        chips[#chips + 1] = { name = name, button = b, label = l }
    end
    local function layout()
        local width = f.AbsoluteSize.X / win.Scale.Scale - 12
        if width < 40 then width = 210 end
        local x, y, top = 0, 0, o.Name and 28 or 7
        for _, c in ipairs(chips) do
            local text = TextService:GetTextSize(c.name, 11, Enum.Font.GothamMedium, Vector2.new(1000, 20)).X
            local w = math.min(width, text + 22)
            if x > 0 and x + w > width then x, y = 0, y + 31 end
            c.button.Position = UDim2.fromOffset(6 + x, top + y)
            c.button.Size = UDim2.fromOffset(w, 26)
            x = x + w + 6
        end
        if f.Size.Y.Offset ~= top + y + 33 then f.Size = UDim2.new(1, 0, 0, top + y + 33) end
    end
    function state:Set(name, silent)
        self.Value = name
        for _, c in ipairs(chips) do
            tween(c.button, 0.2, { BackgroundColor3 = bg(c.name, win.Theme) })
            tween(c.label, 0.2, { TextColor3 = fg(c.name, win.Theme) })
        end
        if not silent then safe(o.Callback, name) end
    end
    function state:Get() return self.Value end
    for _, c in ipairs(chips) do
        win:Connect(c.button.Activated, function() state:Set(c.name) end)
    end
    self:add(f, o.Name or options[1])
    win:Connect(f:GetPropertyChangedSignal("AbsoluteSize"), layout)
    layout()
    return state
end

function Container:Separator()
    local f = self.Win:frame({ Size = UDim2.new(1, 0, 0, 7) })
    self.Win:frame({ Position = UDim2.fromOffset(4, 3), Size = UDim2.new(1, -8, 0, 1), Parent = f }, "Element")
    self:add(f)
    return f
end

-- имена в стиле AddToggle({ Title = ..., Description = ... }) тоже работают
local function alias(o)
    if type(o) == "table" then
        o.Name = o.Name or o.Title
        o.Desc = o.Desc or o.Description
        o.Changed = o.Changed or o.OnChanged
    end
    return o
end
for _, name in ipairs({ "Label", "Button", "Toggle", "Slider", "Dropdown", "ColorPicker", "Hold", "PBar", "Frame",
    "Keybind", "Input", "Stat", "Progress", "CopyRow", "Chips", "Separator" }) do
    local method = Container[name]
    Container["Add" .. name] = function(self, o, ...)
        return method(self, alias(o), ...)
    end
end
function Window:AddTab(o) return self:Tab(alias(o)) end
function Tab:AddSection(o) return self:Section(alias(o)) end

---------------------------------------------------------------- tabs & sections

function Window:relayout(tab)
    local n = self.Portrait and 1 or self.Columns
    for i, col in ipairs(tab.Cols) do
        col.Visible = i <= n
        col.Size = UDim2.new(1 / n, -math.ceil(10 * (n - 1) / n), 0, 0)
    end
    local counts = { 0, 0, 0 }
    for _, card in ipairs(tab.Cards) do
        local c = tab.Wanted[card]
        if not c or c > n then
            c = 1
            for k = 2, n do
                if counts[k] < counts[c] then c = k end
            end
        end
        counts[c] = counts[c] + 1
        card.Parent = tab.Cols[c]
    end
    self:fitPage(tab)
end

function Window:fitPage(tab)
    local tallest = 0
    for _, col in ipairs(tab.Cols) do
        local height, count = 0, 0
        for _, card in ipairs(tab.Cards) do
            if card.Parent == col then
                height, count = height + card.Size.Y.Offset, count + 1
            end
        end
        height = height + math.max(0, count - 1) * 10
        col.Size = UDim2.new(col.Size.X.Scale, col.Size.X.Offset, 0, height)
        tallest = math.max(tallest, height)
    end
    tab.Page.CanvasSize = UDim2.fromOffset(0, tallest + 48)
end

function Window:SetColumns(n)
    self.Columns = n == 2 and 2 or 3
    for _, tab in ipairs(self.Tabs) do self:relayout(tab) end
    self:refresh()
    self:save()
end

function Window:select(tab)
    self:closeSettings()
    if self.Current == tab then return end
    self.Current = tab
    for _, t in ipairs(self.Tabs) do
        local on = t == tab
        t.Page.Visible = on
        tween(t.Button, 0.2, { BackgroundTransparency = on and 0 or 1 })
        tween(t.DockButton, 0.2, { BackgroundTransparency = on and 0 or 1 })
        tween(t.Bar, 0.3, { Size = UDim2.fromOffset(3, on and 18 or 0) })
    end
    tab.Page.Position = UDim2.fromOffset(0, 18)
    tween(tab.Page, 0.35, { Position = UDim2.fromOffset(0, 0) })
end

function Window:Tab(o)
    local tab = setmetatable({ Win = self, Name = o.Name or "", Cols = {}, Cards = {}, Wanted = {} }, Tab)
    local order = #self.Tabs + 1

    tab.Button = self:button({ Size = UDim2.new(1, -14, 0, 34), LayoutOrder = order, Parent = self.SideList }, "Element", 10)
    tab.Button.BackgroundTransparency = 1
    tab.Bar = self:frame({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 0), Parent = tab.Button }, "Accent", 2)
    local named = tab.Name ~= ""
    tab.Icon = self:icon(tab.Button, o.Icon or "star", 16, named and UDim2.new(0, 20, 0.5, 0) or nil, "Accent")
    if named then
        tab.Label = self:label({ Text = tab.Name, Position = UDim2.fromOffset(38, 0),
            Size = UDim2.new(1, o.Badge and -78 or -42, 1, 0), Parent = tab.Button })
    end
    if o.Badge then
        local badge = self:frame({ Position = UDim2.new(1, -38, 0.5, -8), Size = UDim2.fromOffset(32, 16),
            Parent = tab.Button }, "Accent", 8)
        tab.Badge = badge
        self:label({ Text = o.Badge, Size = UDim2.fromScale(1, 1), TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Center, Parent = badge }, "OnAccent")
    end

    tab.DockButton = self:button({ Size = UDim2.fromOffset(38, 36), LayoutOrder = order, Parent = self.DockList }, "Element", 11)
    tab.DockButton.BackgroundTransparency = 1
    self:icon(tab.DockButton, o.Icon or "star", 18, nil, "Accent")

    tab.Page = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = self.Sheet }, {
        new("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder }) })
    for i = 1, 3 do
        tab.Cols[i] = self:frame({ LayoutOrder = i, Parent = tab.Page }, nil, nil, {
            new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })
    end

    table.insert(self.Tabs, tab)
    self.SideList.CanvasSize = UDim2.fromOffset(0, #self.Tabs * 38)
    self:relayout(tab)
    self:Connect(tab.Button.Activated, function() self:select(tab) end)
    self:Connect(tab.DockButton.Activated, function() self:select(tab) end)
    if not self.Current then self:select(tab) end
    self:updateDock()
    self:applyTab(tab)
    return tab
end

function Tab:Section(o)
    local win = self.Win
    local open = o.Open ~= false
    local card = win:frame({ Size = UDim2.new(1, 0, 0, 36), ClipsDescendants = true, LayoutOrder = #self.Cards + 1 }, "Card", 10)
    local x = 10
    if o.Icon then
        win:icon(card, o.Icon, 14, UDim2.fromOffset(18, 18), "Accent")
        x = 31
    end
    win:label({ Text = o.Name, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 28, 0, 36),
        Font = Enum.Font.GothamBold, Parent = card })
    local arrow = win:icon(card, "chevron-down", 13, UDim2.new(1, -16, 0, 18), "Sub")
    arrow.Rotation = open and 0 or -90
    local body = win:frame({ Position = UDim2.fromOffset(9, 36), Size = UDim2.new(1, -18, 1, -36), Parent = card })
    local section
    local function resize(animate)
        if not section then return end
        local size = UDim2.new(1, 0, 0, open and (46 + section:Height()) or 36)
        if animate then tween(card, 0.3, { Size = size }) else card.Size = size end
    end
    local function setOpen(state, animate)
        open = state
        tween(arrow, 0.25, { Rotation = open and 0 or -90 })
        resize(animate)
    end
    section = win:container(body, self.Name .. " › " .. o.Name, function() resize() end, function()
        win:select(self)
        setOpen(true)
    end)
    win:Connect(hit(card, 36).Activated, function() setOpen(not open, true) end)
    table.insert(self.Cards, card)
    self.Wanted[card] = o.Column
    win:Connect(card:GetPropertyChangedSignal("Size"), function() win:fitPage(self) end)
    win:relayout(self)
    resize()
    return section
end

---------------------------------------------------------------- bottom dock (отдельная панель)

function Window:SetCompact(state)
    self.Compact = state == true
    self:reflow()
    self:refresh()
    self:save()
end

---------------------------------------------------------------- satellites (вынесенные кнопки)

function Window:Unpin(key)
    local pin = self.Pins[key]
    if not pin then return end
    self.Pins[key] = nil
    tween(pin, 0.2, { Size = UDim2.fromOffset(0, 0) })
    task.delay(0.2, function() pin:Destroy() end)
end

function Window:Pin(info)
    if self.Pins[info.Key] then return end
    local count = 0
    for _ in pairs(self.Pins) do count = count + 1 end
    local b = self:button({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0), ZIndex = 6,
        Position = UDim2.new(0, 40 + math.floor(count / 4) * 62, 0, 96 + (count % 4) * 62), Parent = self.Gui })
    b.BackgroundTransparency = 0
    round().Parent = b
    self:stroke(b, "Accent", 1.4)
    local function on() return info.State and info.State.Value end
    local function bg(t) return on() and t.Accent or t.Panel end
    local function fg(t) return on() and t.OnAccent or t.Accent end
    self:paint(b, "BackgroundColor3", bg)
    local icon = self:icon(b, info.Icon, 20, nil, fg)
    self:label({ Text = info.Name, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2),
        Size = UDim2.fromOffset(64, 12), TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center,
        TextStrokeTransparency = 0.4, Parent = b }, "Text")
    if info.State then
        table.insert(info.State.Listeners, function()
            if b.Parent then
                tween(b, 0.2, { BackgroundColor3 = bg(self.Theme) })
                tween(icon, 0.2, { ImageColor3 = fg(self.Theme) })
            end
        end)
    end
    self.Pins[info.Key] = b
    tween(b, 0.35, { Size = UDim2.fromOffset(46, 46) }, Enum.EasingStyle.Back)

    local moved = false
    self:Connect(b.InputBegan, function(input)
        if not isPress(input) then return end
        moved = false
        local start, pos = v2(input), b.Position
        self:beginDrag(input, function(p)
            local d = p - start
            if d.Magnitude > 8 then moved = true end
            if moved then
                b.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
            end
        end)
    end)
    self:press(b, function()
        if not moved then info.Tap() end
    end, function()
        self:Unpin(info.Key)
        self:Notify({ Title = TEXT.unpinned, Content = info.Name, Icon = "pin-off" })
    end)
    self:Notify({ Title = TEXT.pinned, Content = TEXT.pinHint, Icon = "pin" })
end

---------------------------------------------------------------- notifications (отдельные карточки)

local KINDS = {
    success = { Icon = "check-circle", Color = rgb(70, 214, 125) },
    warning = { Icon = "alert-triangle", Color = rgb(255, 188, 56) },
    error = { Icon = "x-circle", Color = rgb(255, 88, 96) },
}

function Window:Notify(o)
    if self.Dead then return end
    local kind = KINDS[o.Type] or {}
    local title, content = o.Title or "Starclipse", o.Content or ""
    local icon = o.Icon or kind.Icon or "bell"
    local color = kind.Color and function() return kind.Color end or "Accent"
    local key = title .. "\1" .. content

    local last = self.History[1]
    if last and last.Key == key then
        last.Count = last.Count + 1
    else
        table.insert(self.History, 1, { Key = key, Title = title, Content = content, Icon = icon, Color = color, Count = 1 })
        if #self.History > 30 then table.remove(self.History) end
    end
    self.Bell.Visible = true
    self.Dot.Visible = not self.HistoryPanel.Visible
    if self.HistoryPanel.Visible then self:drawHistory() end

    if self.Live[key] then return self.Live[key].bump() end

    local duration = o.Duration or (o.Buttons and 8 or 3.5)
    local height = o.Buttons and 92 or 58
    self.ToastCount = self.ToastCount + 1
    local wrap = self:frame({ Size = UDim2.new(1, 0, 0, 0), LayoutOrder = -self.ToastCount, Parent = self.ToastHolder })
    local card = self:button({ Size = UDim2.new(1, 0, 0, height), Position = UDim2.fromOffset(320, 0),
        ClipsDescendants = true, Parent = wrap }, "Panel", 14)
    self:stroke(card, "Element", 1)
    local chip = self:frame({ Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(34, 34), Parent = card }, "Element", 10)
    self:icon(chip, icon, 18, nil, color)
    self:label({ Text = title, Position = UDim2.fromOffset(52, 10), Size = UDim2.new(1, -92, 0, 18),
        Font = Enum.Font.GothamBold, Parent = card })
    self:label({ Text = content, Position = UDim2.fromOffset(52, 29), Size = UDim2.new(1, -62, 0, 17),
        TextSize = 11, Parent = card }, "Sub")
    local counter = self:label({ Position = UDim2.new(1, -40, 0, 10), Size = UDim2.fromOffset(30, 18), TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right, Parent = card }, "Sub")
    -- полоса с отступами, чтобы не вылезать за скруглённые углы
    local line = self:frame({ Position = UDim2.new(0, 14, 1, -5), Size = UDim2.new(1, -28, 0, 2), Parent = card }, nil, 1)
    line.BackgroundTransparency = 0
    self:paint(line, "BackgroundColor3", color)

    local toast = { count = 1, token = 0 }
    local closed = false
    function toast.close()
        if closed or self.Dead then return end
        closed = true
        self.Live[key] = nil
        local i = table.find(self.Order, toast)
        if i then table.remove(self.Order, i) end
        tween(card, 0.25, { Position = UDim2.fromOffset(320, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.22, function()
            tween(wrap, 0.25, { Size = UDim2.new(1, 0, 0, 0) })
            task.delay(0.28, function() wrap:Destroy() end)
        end)
    end
    local function arm()
        toast.token = toast.token + 1
        local mine = toast.token
        line.Size = UDim2.new(1, -28, 0, 2)
        tween(line, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
        task.delay(duration, function()
            if mine == toast.token then toast.close() end
        end)
    end
    function toast.bump()
        toast.count = toast.count + 1
        counter.Text = "×" .. toast.count
        arm()
    end
    if o.Buttons then
        local n = #o.Buttons
        for i, info in ipairs(o.Buttons) do
            local b = self:button({ Position = UDim2.new((i - 1) / n, i == 1 and 10 or 3, 0, 54),
                Size = UDim2.new(1 / n, -13, 0, 28), Parent = card }, info.Primary and "Accent" or "Element", 9)
            self:label({ Text = info.Text, Size = UDim2.fromScale(1, 1), TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Center, Parent = b }, info.Primary and "OnAccent" or "Text")
            b.Activated:Connect(function()
                safe(info.Callback)
                toast.close()
            end)
        end
    end
    -- смахнуть вправо или просто нажать, чтобы закрыть
    self:Connect(card.InputBegan, function(input)
        if not isPress(input) then return end
        local start, dx = v2(input), 0
        self:beginDrag(input, function(p)
            dx = p.X - start.X
            card.Position = UDim2.fromOffset(math.max(0, dx), 0)
        end, function()
            if dx > 50 or (math.abs(dx) < 6 and not o.Buttons) then
                toast.close()
            else
                tween(card, 0.2, { Position = UDim2.new() })
            end
        end)
    end)

    self.Live[key] = toast
    table.insert(self.Order, toast)
    if #self.Order > 4 then self.Order[1].close() end
    tween(wrap, 0.3, { Size = UDim2.new(1, 0, 0, height) })
    tween(card, 0.45, { Position = UDim2.new() }, Enum.EasingStyle.Back)
    arm()
    return toast
end

function Window:drawHistory()
    for _, c in ipairs(self.HistoryList:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
    for i, n in ipairs(self.History) do
        local r = self:frame({ Size = UDim2.new(1, -4, 0, 44), LayoutOrder = i, Parent = self.HistoryList }, "Card", 10)
        self:icon(r, n.Icon, 16, UDim2.fromOffset(19, 22), n.Color)
        self:label({ Text = n.Title, Position = UDim2.fromOffset(36, 5), Size = UDim2.new(1, -70, 0, 17), Parent = r })
        self:label({ Text = n.Content, Position = UDim2.fromOffset(36, 23), Size = UDim2.new(1, -42, 0, 15),
            TextSize = 11, Parent = r }, "Sub")
        if n.Count > 1 then
            self:label({ Text = "×" .. n.Count, Position = UDim2.new(1, -36, 0, 5), Size = UDim2.fromOffset(28, 17),
                TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Parent = r }, "Sub")
        end
    end
    if #self.History == 0 then
        self:label({ Text = TEXT.empty, Size = UDim2.new(1, 0, 0, 30), TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Center, Parent = self.HistoryList }, "Sub")
    end
    local h = math.max(#self.History * 48, 30)
    self.HistoryList.CanvasSize = UDim2.fromOffset(0, h)
    tween(self.HistoryPanel, 0.25, { Size = UDim2.fromOffset(270, 42 + math.min(h, 196)) })
end

---------------------------------------------------------------- search & dialog

function Window:runSearch(query)
    for _, c in ipairs(self.Results:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
    if query == "" then
        self.Results.Visible = false
        return
    end
    local q, count = lower(query), 0
    for _, e in ipairs(self.Index) do
        if count >= 20 then break end
        if e.Frame.Parent and lower(e.Name):find(q, 1, true) then
            count = count + 1
            local b = self:button({ Size = UDim2.new(1, -8, 0, 36), LayoutOrder = count, Parent = self.Results }, "Element", 8)
            self:label({ Text = e.Name, Position = UDim2.fromOffset(9, 3), Size = UDim2.new(1, -16, 0, 16), Parent = b })
            self:label({ Text = e.Path, Position = UDim2.fromOffset(9, 19), Size = UDim2.new(1, -16, 0, 13),
                TextSize = 10, Parent = b }, "Sub")
            b.Activated:Connect(function()
                self.SearchBox.Text = ""
                if e.Reveal then e.Reveal() end
                task.wait(0.4)
                if self.Dead or not e.Frame.Parent then return end
                local page = e.Frame:FindFirstAncestorWhichIsA("ScrollingFrame")
                while page and page.Parent and page.Parent:FindFirstAncestorWhichIsA("ScrollingFrame") do
                    page = page.Parent:FindFirstAncestorWhichIsA("ScrollingFrame")
                end
                if page then
                    local y = page.CanvasPosition.Y + e.Frame.AbsolutePosition.Y - page.AbsolutePosition.Y - 50
                    tween(page, 0.3, { CanvasPosition = Vector2.new(0, math.max(0, y)) })
                end
                local flash = new("UIStroke", { Color = self.Theme.Accent, Thickness = 2, Parent = e.Frame })
                tween(flash, 1.4, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                task.delay(1.4, function() flash:Destroy() end)
            end)
        end
    end
    if count == 0 then
        self:label({ Text = TEXT.nothing, Size = UDim2.new(1, -8, 0, 30),
            TextXAlignment = Enum.TextXAlignment.Center, Parent = self.Results }, "Sub")
    end
    local h = math.max(count * 39, 30)
    self.Results.CanvasSize = UDim2.fromOffset(0, h + 8)
    self.Results.Size = UDim2.fromOffset(280, math.min(h, 230) + 10)
    self.Results.Visible = true
end

function Window:Dialog(o)
    if self.DialogOpen then return end
    self.DialogOpen = true
    self:SetVisible(true)
    local shade = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1, ZIndex = 40, Parent = self.Main }, { corner(self.Radius) })
    tween(shade, 0.2, { BackgroundTransparency = 0.4 })
    local card = self:frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(300, 132), Active = true, Parent = shade }, "Panel", 16)
    self:corona(card)
    local zoom = new("UIScale", { Scale = 0.8, Parent = card })
    tween(zoom, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    self:label({ Text = o.Title, Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 22),
        Font = Enum.Font.GothamBold, TextSize = 15, Parent = card })
    self:label({ Text = o.Content, Position = UDim2.fromOffset(16, 40), Size = UDim2.new(1, -32, 0, 34),
        TextSize = 12, TextWrapped = true, Parent = card }, "Sub")
    local n = #o.Buttons
    for i, info in ipairs(o.Buttons) do
        local b = self:button({ Position = UDim2.new((i - 1) / n, i == 1 and 14 or 4, 1, -46),
            Size = UDim2.new(1 / n, -18, 0, 32), Parent = card }, info.Primary and "Accent" or "Element", 10)
        self:label({ Text = info.Text, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
            Parent = b }, info.Primary and "OnAccent" or "Text")
        b.Activated:Connect(function()
            self.DialogOpen = false
            shade:Destroy()
            safe(info.Callback)
        end)
    end
end

---------------------------------------------------------------- settings page

function Window:openSettings()
    self.ThemeMenu.Visible = false
    if self.SettingsOpen then return end
    self.SettingsOpen = true
    self.Settings.Visible = true
    self.Settings.Position = UDim2.new(1, 0, 0, TOP)
    tween(self.Settings, 0.4, { Position = UDim2.fromOffset(PAD, TOP) })
end

function Window:closeSettings()
    if not self.SettingsOpen then return end
    self.SettingsOpen = false
    tween(self.Settings, 0.3, { Position = UDim2.new(1, 0, 0, TOP) })
    task.delay(0.3, function()
        if not self.SettingsOpen and not self.Dead then self.Settings.Visible = false end
    end)
end

function Window:buildSettings()
    local page = self:frame({ Position = UDim2.new(1, 0, 0, TOP), Size = UDim2.new(1, -PAD * 2, 1, -TOP - PAD),
        Visible = false, Active = true, ClipsDescendants = true, ZIndex = 8, Parent = self.Main }, "Bg", 14)
    self.Settings = page
    local scroll = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.Y, Parent = page }, {
        new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local order, blocks = 0, {}
    local function fit()
        local total = 46 + math.max(0, #blocks - 1) * 8
        for _, b in ipairs(blocks) do total = total + b.Size.Y.Offset end
        scroll.CanvasSize = UDim2.fromOffset(0, total)
    end
    local function block(height)
        order = order + 1
        local b = self:frame({ Size = UDim2.new(1, 0, 0, height), LayoutOrder = order, Parent = scroll })
        table.insert(blocks, b)
        self:Connect(b:GetPropertyChangedSignal("Size"), fit)
        fit()
        return b
    end
    local function heading(text)
        self:label({ Text = text, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, Parent = block(18) }, "Sub")
    end
    local function reveal() self:openSettings() end
    local function index(name, frame)
        table.insert(self.Index, { Name = name, Path = TEXT.settings, Frame = frame, Reveal = reveal })
    end

    local head = block(30)
    self:iconButton(head, "chevron-left", UDim2.fromOffset(0, 1), function() self:closeSettings() end)
    self:label({ Text = TEXT.settings, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -38, 1, 0),
        Font = Enum.Font.GothamBold, TextSize = 18, Parent = head })

    local function choice(parent, i, n, text, selected, pick)
        local b = self:button({ Position = UDim2.new((i - 1) / n, i == 1 and 1 or 4, 0, 1),
            Size = UDim2.new(1 / n, -6, 1, -2), Parent = parent }, "Card", 12)
        local s = self:stroke(b, "Accent", 1.6)
        local art = new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -34),
            BackgroundTransparency = 1, Parent = b })
        self:label({ Text = text, Position = UDim2.new(0, 4, 1, -24), Size = UDim2.new(1, -8, 0, 20), TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center, Parent = b })
        table.insert(self.Refreshers, function() s.Enabled = selected() end)
        self:Connect(b.Activated, pick)
        return art
    end
    local function box(parent, x, xo, y, yo, w, wo, h, ho, color)
        return self:frame({ Position = UDim2.new(x, xo, y, yo), Size = UDim2.new(w, wo, h, ho), Parent = parent }, color, 4)
    end

    heading(TEXT.theme)
    local themes = block(76)
    index(TEXT.theme, themes)
    for i, name in ipairs(THEME_ORDER) do
        local t = THEMES[name]
        local art = choice(themes, i, #THEME_ORDER, name, function() return self.ThemeName == name end,
            function() self:SetTheme(name) end)
        -- мини-превью окна в цветах этой темы
        local mini = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = t.Panel, Parent = art }, { corner(7) })
        new("Frame", { Position = UDim2.new(0.28, 0, 0, 8), Size = UDim2.new(0.72, -4, 1, -12),
            BackgroundColor3 = t.Bg, Parent = mini }, { corner(5) })
        new("Frame", { Position = UDim2.fromOffset(5, 10), Size = UDim2.new(0.18, 0, 0, 5),
            BackgroundColor3 = t.Accent, Parent = mini }, { corner(3) })
        new("Frame", { Position = UDim2.new(0.36, 0, 0, 15), Size = UDim2.new(0.4, 0, 0, 7),
            BackgroundColor3 = t.Element, Parent = mini }, { corner(3) })
    end

    heading(TEXT.layout)
    local layout = block(84)
    index(TEXT.layout, layout)
    local art = choice(layout, 1, 4, TEXT.side, function() return not self.Compact end,
        function() if self.Compact then self:SetCompact(false) end end)
    box(art, 0, 0, 0, 0, 0.25, 0, 1, 0, "Element")
    box(art, 0.25, 4, 0, 0, 0.75, -4, 1, 0, "Element")
    art = choice(layout, 2, 4, TEXT.bottom, function() return self.Compact end,
        function() if not self.Compact then self:SetCompact(true) end end)
    box(art, 0, 0, 0, 0, 1, 0, 1, -12, "Element")
    box(art, 0.25, 0, 1, -8, 0.5, 0, 0, 8, "Accent")
    art = choice(layout, 3, 4, TEXT.col2, function() return self.Columns == 2 end, function() self:SetColumns(2) end)
    for i = 0, 1 do box(art, i / 2, i * 3, 0, 0, 0.5, -3, 1, 0, "Element") end
    art = choice(layout, 4, 4, TEXT.col3, function() return self.Columns == 3 end, function() self:SetColumns(3) end)
    for i = 0, 2 do box(art, i / 3, i * 2, 0, 0, 1 / 3, -3, 1, 0, "Element") end

    local rows = block(0)
    local list
    list = self:container(rows, TEXT.settings, function()
        if list then rows.Size = UDim2.new(1, 0, 0, list:Height()) end
    end, reveal)
    list:Slider({ Name = TEXT.size, Min = 60, Max = 140, Step = 5, Suffix = "%",
        Default = math.floor(self.UserScale * 100 + 0.5),
        -- применяется после отпускания, чтобы окно не дёргалось под пальцем
        Released = function(v) self:SetScale(v / 100) end })
    list:Keybind({ Name = TEXT.key, Default = self.Key, Changed = function(key)
        -- с задержкой, чтобы это же нажатие не скрыло окно
        task.defer(function()
            self.Key = key
            self:save()
        end)
    end })
    list:Toggle({ Name = TEXT.stars, Default = self.Stars, Persistent = true, Callback = function(v)
        self.Stars = v
        self.StarLayer.Visible = v
        self:save()
    end })
    local mini = list:Toggle({ Name = TEXT.mini, Default = self.Mini, Persistent = true,
        Callback = function(v) self:SetCompactSidebar(v) end })
    table.insert(self.Refreshers, function() mini:Set(self.Mini, true) end)
    local accents = { TEXT.themeAccent }
    local chosen = TEXT.themeAccent
    for _, name in ipairs(ACCENT_ORDER) do
        table.insert(accents, name)
        if self.AccentColor and self.AccentColor:ToHex() == ACCENTS[name]:ToHex() then chosen = name end
    end
    list:Chips({ Name = TEXT.accent, Options = accents, Default = chosen,
        Callback = function(name) self:SetAccent(name) end })
    list:Slider({ Name = TEXT.alpha, Min = 0, Max = 35, Step = 1, Suffix = "%",
        Default = math.floor(self.Alpha * 100 + 0.5),
        Callback = function(v) self:SetTransparency(v / 100) end })
    local radii = { [TEXT.sharp] = 8, [TEXT.normal] = 18, [TEXT.soft] = 24 }
    local radiusName = self.Radius <= 10 and TEXT.sharp or self.Radius >= 22 and TEXT.soft or TEXT.normal
    list:Chips({ Name = TEXT.radius, Options = { TEXT.sharp, TEXT.normal, TEXT.soft }, Default = radiusName,
        Callback = function(name) self:SetCornerRadius(radii[name]) end })
    list:Button({ Name = TEXT.unpin, Icon = "pin-off", Callback = function()
        local keys = {}
        for key in pairs(self.Pins) do table.insert(keys, key) end
        for _, key in ipairs(keys) do self:Unpin(key) end
    end })
    list:Button({ Name = TEXT.unload, Icon = "log-out", Callback = function() self:confirmClose() end })
    self:refresh()
end

function Window:confirmClose()
    self:Dialog({ Title = TEXT.closeTitle, Content = TEXT.closeText, Buttons = {
        { Text = TEXT.cancel },
        { Text = TEXT.close, Primary = true, Callback = function() self:Destroy() end },
    } })
end

---------------------------------------------------------------- intro

function Window:intro()
    local splash = self:frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(200, 130), ZIndex = 30, Parent = self.Gui })
    local root, star = self:logo(splash, 72, UDim2.new(0.5, 0, 0, 45))
    local zoom = new("UIScale", { Scale = 0, Parent = root })
    tween(zoom, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
    -- «затмение»: звезда наезжает на солнце
    star.Position = UDim2.fromOffset(-60, 0)
    task.wait(0.25)
    if self.Dead then return end
    tween(star, 0.55, { Position = UDim2.new() }, Enum.EasingStyle.Quint)
    local name = self:label({ Text = self.Title, Position = UDim2.fromOffset(0, 100), Size = UDim2.new(1, 0, 0, 24),
        Font = Enum.Font.GothamBold, TextSize = 20, TextTransparency = 1, TextStrokeTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = splash })
    tween(name, 0.4, { TextTransparency = 0, Position = UDim2.fromOffset(0, 92) })
    task.wait(0.85)
    if self.Dead then return end
    tween(zoom, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    tween(name, 0.2, { TextTransparency = 1 })
    task.wait(0.25)
    if self.Dead then return end
    splash:Destroy()
    self:SetVisible(true)
end

---------------------------------------------------------------- build window

local Starclipse = {}

function Starclipse:CreateWindow(o)
    o = o or {}
    local saved = {}
    pcall(function()
        if isfile and isfile(SAVE) then saved = HttpService:JSONDecode(readfile(SAVE)) end
    end)
    local themeName = saved.theme or o.Theme
    local win = setmetatable({
        Connections = {}, Paints = {}, Index = {}, Toggles = {}, Cleanups = {}, Tabs = {}, Halos = {},
        Coronas = {}, History = {}, Live = {}, Order = {}, Pins = {}, Refreshers = {}, ToastCount = 0,
        Visible = false, Compact = false, Loading = true, Offset = Vector2.new(),
        Title = o.Title or "Starclipse", Stars = saved.stars ~= false,
        Columns = (saved.columns or o.Columns) == 2 and 2 or 3, UserScale = saved.scale or o.Size or o.Scale or 1,
        Mini = saved.mini == true or (saved.mini == nil and o.CompactSidebar == true),
        Alpha = saved.alpha or o.Transparency or 0, Radius = saved.radius or o.CornerRadius or 18,
        ProfileExtra = {}, Portrait = false,
        ThemeName = THEMES[themeName] and themeName or "Eclipse",
        Key = o.ToggleKey or Enum.KeyCode.RightShift,
    }, Window)
    pcall(function()
        if saved.key then win.Key = Enum.KeyCode[saved.key] end
    end)
    pcall(function()
        if saved.accent then win.AccentColor = Color3.fromHex(saved.accent)
        elseif typeof(o.Accent) == "Color3" then win.AccentColor = o.Accent
        else win.AccentColor = ACCENTS[o.Accent] end
    end)
    win.Theme = buildTheme(win.ThemeName, win.AccentColor)
    local title = win.Title

    local gui = new("ScreenGui", { Name = "Starclipse", ResetOnSpawn = false, IgnoreGuiInset = true,
        DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    if not pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) then
        gui.Parent = LP:WaitForChild("PlayerGui")
    end
    win.Gui = gui

    -- root не обрезает содержимое, поэтому нижняя панель живёт отдельно от окна
    local root = win:frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 22),
        Size = UDim2.fromOffset(W, H), Visible = false, Parent = gui })
    win.Root = root
    win.Scale = new("UIScale", { Scale = 0.5, Parent = root })

    win.Dock = win:frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.fromOffset(92, 46), Visible = false, Active = true, ZIndex = 1, Parent = root }, "Panel", 16)
    win:corona(win.Dock)
    win.DockList = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        Position = UDim2.fromOffset(6, 5), Size = UDim2.new(1, -12, 0, 36), CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.X, Parent = win.Dock }, {
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder }) })
    -- своя дорожка прокрутки под иконками, чтобы они её не перекрывали
    local track = win:frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 45),
        Size = UDim2.new(0.5, 0, 0, 4), Visible = false, Parent = win.Dock }, "Element", 2)
    local thumb = win:frame({ Parent = track }, "Accent", 2)
    local function dockHint()
        local list = win.DockList
        local total, view = list.AbsoluteCanvasSize.X, list.AbsoluteWindowSize.X
        local need = total > view + 2
        track.Visible = need
        win.Dock.Size = UDim2.fromOffset(win.Dock.Size.X.Offset, need and 54 or 46)
        if need then
            thumb.Size = UDim2.fromScale(view / total, 1)
            thumb.Position = UDim2.fromScale(math.clamp(list.CanvasPosition.X / total, 0, 1 - view / total), 0)
        end
    end
    for _, p in ipairs({ "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize" }) do
        win:Connect(win.DockList:GetPropertyChangedSignal(p), dockHint)
    end

    local dockGear = win:button({ Size = UDim2.fromOffset(38, 36), LayoutOrder = 10000, Parent = win.DockList }, "Element", 11)
    win:icon(dockGear, "settings", 18, nil, "Sub")
    win:Connect(dockGear.Activated, function() win:openSettings() end)

    -- одно цельное окно: верх и бок — общая поверхность, контент — вложенный лист
    local main = win:frame({ Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Active = true, ZIndex = 2,
        Parent = root }, "Panel", 18)
    win.Main = main
    win:corona(main)

    win.StarLayer = win:frame({ Size = UDim2.fromScale(1, 1), ZIndex = 0, Visible = win.Stars, Parent = main })
    local twinkles, rng = {}, Random.new(7)
    for i = 1, 30 do
        local x, y
        if i % 2 == 0 then x, y = rng:NextNumber(0.02, 0.98), rng:NextNumber(0.01, 0.11)
        else x, y = rng:NextNumber(0.01, 0.23), rng:NextNumber(0.12, 0.85) end
        local size = rng:NextInteger(1, 3)
        local dot = new("Frame", { Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(size, size),
            Parent = win.StarLayer }, { round() })
        win:paint(dot, "BackgroundColor3", "Text")
        twinkles[i] = { dot, rng:NextNumber(0, 6.28), rng:NextNumber(0.8, 2.2) }
    end

    win.Sheet = win:frame({ Position = UDim2.fromOffset(SIDE, TOP), Size = UDim2.new(1, -SIDE - PAD, 1, -TOP - PAD),
        ClipsDescendants = true, ZIndex = 2, Parent = main }, "Bg", 14)
    win.Side = win:frame({ Position = UDim2.fromOffset(0, TOP), Size = UDim2.new(0, SIDE, 1, -TOP), ZIndex = 2,
        Parent = main })
    win.SideList = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        Size = UDim2.new(1, 0, 1, -58), CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.Y, Parent = win.Side }, {
        new("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder }) })
    local function fade(atTop)
        local f = win:frame({ AnchorPoint = Vector2.new(0, atTop and 0 or 1),
            Position = atTop and UDim2.new() or UDim2.new(0, 0, 1, -58),
            Size = UDim2.new(1, 0, 0, 28), ZIndex = 3, Visible = false, Parent = win.Side }, "Panel")
        new("UIGradient", { Rotation = 90, Parent = f,
            Transparency = atTop and NumberSequence.new(0, 1) or NumberSequence.new(1, 0) })
        win:icon(f, atTop and "chevron-up" or "chevron-down", 13,
            UDim2.new(0.5, 0, atTop and 0.3 or 0.7, 0), "Accent")
        return f
    end
    local up, down = fade(true), fade(false)
    for _, p in ipairs({ "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize" }) do
        win:Connect(win.SideList:GetPropertyChangedSignal(p), function()
            local list = win.SideList
            local y = list.CanvasPosition.Y
            up.Visible = y > 2
            down.Visible = y + list.AbsoluteWindowSize.Y < list.AbsoluteCanvasSize.Y - 2
        end)
    end

    -- карточка профиля открывает настройки
    local profile = win:button({ Position = UDim2.new(0, 7, 1, -52), Size = UDim2.new(1, -14, 0, 46),
        Parent = win.Side }, "Card", 12)
    local avatar = new("ImageLabel", { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(32, 32), Parent = profile }, { round() })
    win:paint(avatar, "BackgroundColor3", "Element")
    task.spawn(function()
        local ok, url = pcall(Players.GetUserThumbnailAsync, Players, LP.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        if ok and avatar.Parent then avatar.Image = url end
    end)
    local display = win:label({ Text = LP.DisplayName, Position = UDim2.fromOffset(45, 7), Size = UDim2.new(1, -70, 0, 17),
        TextSize = 12, Font = Enum.Font.GothamBold, Parent = profile })
    local handle = win:label({ Text = "@" .. LP.Name, Position = UDim2.fromOffset(45, 24), Size = UDim2.new(1, -70, 0, 14),
        TextSize = 10, Parent = profile }, "Sub")
    local gear = win:icon(profile, "settings", 15, UDim2.new(1, -14, 0.5, 0), "Sub")
    win.ProfileExtra = { display, handle, gear }
    win:Connect(profile.Activated, function() win:openSettings() end)

    -- верхняя панель
    local top = win:frame({ Size = UDim2.new(1, 0, 0, TOP), Active = true, ZIndex = 5, Parent = main })
    win:logo(top, 28, UDim2.fromOffset(23, 26))
    win:label({ Text = title, Position = UDim2.fromOffset(40, 0), Size = UDim2.fromOffset(66, TOP),
        Font = Enum.Font.GothamBold, Parent = top })

    local themeMenu = win:frame({ Position = UDim2.fromOffset(100, TOP - 2), Size = UDim2.fromOffset(140, 0),
        ClipsDescendants = true, Visible = false, ZIndex = 20, Active = true, Parent = main }, "Card", 10)
    win.ThemeMenu = themeMenu
    for i, name in ipairs(THEME_ORDER) do
        local b = win:button({ Position = UDim2.fromOffset(5, 5 + (i - 1) * 30), Size = UDim2.new(1, -10, 0, 27),
            Parent = themeMenu }, "Element", 7)
        new("Frame", { Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(13, 13),
            BackgroundColor3 = THEMES[name].Accent, Parent = b }, { round() })
        win:label({ Text = name, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -30, 1, 0), Parent = b })
        win:Connect(b.Activated, function()
            win:SetTheme(name)
            themeMenu.Visible = false
        end)
    end
    win:iconButton(top, "palette", UDim2.fromOffset(108, 12), function()
        themeMenu.Visible = not themeMenu.Visible
        themeMenu.Size = UDim2.fromOffset(140, 0)
        tween(themeMenu, 0.3, { Size = UDim2.fromOffset(140, #THEME_ORDER * 30 + 7) })
    end)
    win:iconButton(top, "sidebar", UDim2.fromOffset(140, 12), function() win:SetCompact(not win.Compact) end)

    local searchBg = win:frame({ Position = UDim2.fromOffset(176, 11), Size = UDim2.new(1, -176 - 82, 0, 30),
        Parent = top }, "Bg", 10)
    win:icon(searchBg, "search", 14, UDim2.fromOffset(16, 15), "Sub")
    win.SearchBox = new("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -40, 1, 0), PlaceholderText = TEXT.search, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = searchBg })
    win:paint(win.SearchBox, "TextColor3", "Text")
    win:paint(win.SearchBox, "PlaceholderColor3", "Sub")
    win.Results = new("ScrollingFrame", { Position = UDim2.fromOffset(176, TOP - 2), BorderSizePixel = 0,
        ScrollBarThickness = 2, Visible = false, ZIndex = 20, Active = true, Parent = main }, {
        corner(10), new("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingLeft = UDim.new(0, 4) }),
        new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }) })
    win:paint(win.Results, "BackgroundColor3", "Card")
    win:Connect(win.SearchBox:GetPropertyChangedSignal("Text"), function() win:runSearch(win.SearchBox.Text) end)

    win:iconButton(top, "minus", UDim2.new(1, -72, 0, 12), function() win:SetVisible(false) end)
    win:iconButton(top, "x", UDim2.new(1, -39, 0, 12), function() win:confirmClose() end)

    win:Connect(top.InputBegan, function(input)
        if not isPress(input) then return end
        local start, from = v2(input), win.Offset
        win:beginDrag(input, function(p)
            local d, view = from + (p - start), win:viewport()
            win.Offset = Vector2.new(math.clamp(d.X, -view.X / 2, view.X / 2),
                math.clamp(d.Y, -view.Y / 2 + 60, view.Y / 2 + 100))
            root.Position = win:basePosition()
        end)
    end)

    -- кнопка скрытия/открытия и отдельный колокольчик
    local islandHolder = win:frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
        Size = UDim2.fromOffset(240, 36), ZIndex = 10, Parent = gui }, nil, nil, {
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10),
            HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }) })
    local island = win:button({ Size = UDim2.fromOffset(160, 36), LayoutOrder = 1, Parent = islandHolder }, "Panel", 18)
    win:corona(island)
    win:logo(island, 26, UDim2.new(0, 20, 0.5, 0))
    win:label({ Text = title, Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -66, 1, 0),
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center, Parent = island })
    local state = win:icon(island, "chevron-down", 14, UDim2.new(1, -18, 0.5, 0), "Sub")
    table.insert(win.Refreshers, function() tween(state, 0.3, { Rotation = win.Visible and 180 or 0 }) end)

    local bell = win:button({ Size = UDim2.fromOffset(36, 36), LayoutOrder = 2, Visible = false, Parent = islandHolder }, "Panel", 18)
    win.Bell = bell
    win:stroke(bell, "Element", 1)
    win:icon(bell, "bell", 17)
    win.Dot = win:frame({ Position = UDim2.fromOffset(23, 6), Size = UDim2.fromOffset(8, 8), Visible = false,
        Parent = bell }, "Accent", 4)

    local moved = false
    win:Connect(island.InputBegan, function(input)
        if not isPress(input) then return end
        moved = false
        local start, pos = v2(input), islandHolder.Position
        win:beginDrag(input, function(p)
            local d = p - start
            if d.Magnitude > 8 then moved = true end
            if moved then islandHolder.Position = UDim2.new(0.5, pos.X.Offset + d.X, 0, pos.Y.Offset + d.Y) end
        end)
    end)
    win:Connect(island.Activated, function()
        if not moved then win:Toggle() end
    end)

    win.HistoryPanel = win:frame({ AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(270, 46),
        ClipsDescendants = true, Visible = false, ZIndex = 12, Active = true, Parent = gui }, "Panel", 14)
    win:corona(win.HistoryPanel)
    win:label({ Text = TEXT.notifications, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(150, 36),
        Font = Enum.Font.GothamBold, Parent = win.HistoryPanel })
    local clear = win:button({ Position = UDim2.new(1, -84, 0, 6), Size = UDim2.fromOffset(76, 24),
        Parent = win.HistoryPanel }, "Element", 8)
    win:label({ Text = TEXT.clear, Size = UDim2.fromScale(1, 1), TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = clear })
    win.HistoryList = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        Position = UDim2.fromOffset(8, 36), Size = UDim2.new(1, -16, 1, -42), CanvasSize = UDim2.new(),
        Parent = win.HistoryPanel }, {
        new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
    win:Connect(clear.Activated, function()
        table.clear(win.History)
        win.HistoryPanel.Visible = false
        win.Bell.Visible = false
        win.Dot.Visible = false
    end)
    win:Connect(bell.Activated, function()
        local panel = win.HistoryPanel
        panel.Visible = not panel.Visible
        if panel.Visible then
            win.Dot.Visible = false
            panel.Position = UDim2.new(0.5, islandHolder.Position.X.Offset, 0, islandHolder.Position.Y.Offset + 44)
            panel.Size = UDim2.fromOffset(270, 0)
            win:drawHistory()
        end
    end)

    -- тап по экрану вне списка закрывает его
    win:Connect(UserInputService.InputBegan, function(input)
        if not isPress(input) or not win.HistoryPanel.Visible then return end
        local p = v2(input)
        local function inside(obj)
            local a, size = obj.AbsolutePosition, obj.AbsoluteSize
            return p.X >= a.X and p.X <= a.X + size.X and p.Y >= a.Y and p.Y <= a.Y + size.Y
        end
        if not inside(win.HistoryPanel) and not inside(bell) then win.HistoryPanel.Visible = false end
    end)

    -- всплывающие уведомления: отдельная стопка справа сверху
    win.ToastHolder = win:frame({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 58),
        Size = UDim2.new(0, 286, 1, -70), ZIndex = 15, Parent = gui }, nil, nil, {
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })

    local function same(input, drag)
        return input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1
            and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.MouseButton1))
    end
    win:Connect(UserInputService.InputChanged, function(input)
        if win.Drag and same(input, win.Drag) then win.Drag.move(v2(input)) end
    end)
    win:Connect(UserInputService.InputEnded, function(input)
        local drag = win.Drag
        if drag and same(input, drag) then
            win.Drag = nil
            for _, s in ipairs(drag.locked) do s.ScrollingEnabled = true end
            if drag.stop then drag.stop() end
        end
    end)
    -- подключается до настроек, чтобы назначение клавиши не скрывало окно
    win:Connect(UserInputService.InputBegan, function(input, processed)
        if not processed and input.KeyCode == win.Key then win:Toggle() end
    end)

    local t = 0
    win:Connect(RunService.RenderStepped, function(dt)
        t = t + dt
        for _, g in ipairs(win.Coronas) do g.Rotation = (t * 45) % 360 end
        local pulse = 0.9 + math.sin(t * 2) * 0.09
        for _, halo in ipairs(win.Halos) do halo.Size = UDim2.fromScale(pulse, pulse) end
        if win.Visible and win.Stars then
            for _, s in ipairs(twinkles) do
                s[1].BackgroundTransparency = 0.72 + math.sin(t * s[3] + s[2]) * 0.24
            end
        end
    end)
    local camera = workspace.CurrentCamera
    if camera then
        win:Connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
            win.Offset = Vector2.new()
            win:reflow()
            win:refresh()
        end)
    end

    win:buildSettings()
    win.Compact = saved.compact == true
    win:SetCornerRadius(win.Radius)
    win:SetTransparency(win.Alpha)
    win:reflow()
    win:refresh()
    win.Loading = false
    ENV.StarclipseWindow = win
    task.spawn(win.intro, win)
    return win
end

---------------------------------------------------------------- ДЕМО

local UI = Starclipse:CreateWindow({ Title = "Starclipse", Theme = "Eclipse", Columns = 3 })

local Lighting = game:GetService("Lighting")
local oldAmbient = Lighting.Ambient
local function humanoid()
    return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
end
UI:OnDestroy(function() -- при выгрузке всё возвращается как было
    Lighting.Ambient = oldAmbient
    if humanoid() then humanoid().WalkSpeed = 16 end
end)

local Main = UI:Tab({ Name = "Главная", Icon = "home" })
local Visual = UI:Tab({ Name = "Визуал", Icon = "eye" })
local Preview = UI:Tab({ Name = "Превью", Icon = "box", Badge = "New" })

local Move = Main:Section({ Name = "Персонаж", Icon = "user" })
Move:Slider({ Name = "Скорость", Min = 16, Max = 100, Default = 16, Callback = function(v)
    if humanoid() then humanoid().WalkSpeed = v end
end })
Move:Toggle({ Name = "Высокий прыжок", Desc = "Удерживай, чтобы вынести", Callback = function(on)
    local h = humanoid()
    if h then
        h.UseJumpPower = true
        h.JumpPower = on and 90 or 50
    end
end })
Move:Keybind({ Name = "Присесть", Default = Enum.KeyCode.C, Callback = function()
    if humanoid() then humanoid().Sit = true end
end })

local Actions = Main:Section({ Name = "Действия", Icon = "zap" })
Actions:Button({ Name = "Уведомление", Callback = function()
    UI:Notify({ Title = "Монеты собраны", Content = "Получено 500 монет", Icon = "coins" })
end })
Actions:Button({ Name = "Спросить", Icon = "info", Callback = function()
    UI:Notify({ Title = "Открыть зону?", Content = "Нужен твой ответ", Type = "warning", Buttons = {
        { Text = "Нет" },
        { Text = "Да", Primary = true, Callback = function()
            UI:Notify({ Title = "Готово", Content = "Зона открыта", Type = "success" })
        end },
    } })
end })
Actions:Hold({ Name = "Сброс", Duration = 1.5, Callback = function()
    if humanoid() then humanoid().Health = 0 end
end })
local Jumps = Actions:PBar({ Name = "Прыгни 5 раз", Max = 5, Callback = function()
    UI:Notify({ Title = "Готово", Content = "5 прыжков выполнено", Type = "success" })
end })

local function watchJumps(character)
    local h = character:WaitForChild("Humanoid", 5)
    if h and not UI.Dead then
        UI:Connect(h.StateChanged, function(_, state)
            if state == Enum.HumanoidStateType.Jumping then Jumps:Add(1) end
        end)
    end
end
if LP.Character then task.spawn(watchJumps, LP.Character) end
UI:Connect(LP.CharacterAdded, watchJumps)

local Lists = Main:Section({ Name = "Списки", Icon = "list" })
Lists:Dropdown({ Name = "Режим", Options = { "Легит", "Быстрый", "Безумный" }, Default = "Легит",
    Callback = function(v) print("Режим:", v) end })
Lists:Dropdown({ Name = "Функции", Multi = true, Callback = function(list) print(table.concat(list, ", ")) end,
    Options = {
        { Name = "Подсветка", Icon = "eye", Settings = {
            { Type = "Toggle", Name = "Через стены", Callback = print },
            { Type = "ColorPicker", Name = "Цвет", Callback = print },
        } },
        { Name = "Радиус", Icon = "crosshair", Settings = {
            { Type = "Slider", Name = "Размер", Min = 10, Max = 300, Default = 90, Callback = print },
        } },
        { Name = "Защита", Icon = "shield" },
    } })
Lists:Input({ Name = "Имя цели", Placeholder = "Ник игрока", Callback = function(v) print("Цель:", v) end })

local Info = Main:Section({ Name = "Инфо и копирование", Icon = "info" })
Info:CopyRow({ Name = "Ник", Value = LP.Name })
Info:CopyRow({ Name = "PlaceId", Value = game.PlaceId })
Info:Stat({ Name = "Режим", Value = "Обычный", Note = "Карточка со значением", Icon = "gauge" })
local Ready = Info:Progress({ Name = "Готовность", Default = 40 })
Info:Separator()
Info:Chips({ Name = "Профиль", Options = { "Эконом", "Баланс", "Макс" }, Default = "Баланс", Callback = function(v)
    Ready:Set(v == "Эконом" and 30 or v == "Баланс" and 65 or 100)
end })
Info:Button({ Name = "Главная кнопка", Variant = "Primary", Callback = function()
    UI:Notify({ Title = "Primary", Content = "Нажата", Type = "success" })
end })
Info:Button({ Name = "Опасная кнопка", Variant = "Danger", Icon = "trash-2", Callback = function()
    UI:Notify({ Title = "Danger", Content = "Нажата", Type = "error" })
end })

local Look = Visual:Section({ Name = "Цвета", Icon = "palette" })
Look:ColorPicker({ Name = "Свет вокруг", Default = Color3.fromRGB(128, 128, 128), Callback = function(c)
    Lighting.Ambient = c
end })
Visual:Section({ Name = "Инфо", Icon = "info" }):Label("Островок сверху или RightShift скрывает окно.")
Visual:Section({ Name = "Закрытая секция", Icon = "moon", Open = false }):Button({ Name = "Привет",
    Callback = function() print("Привет") end })

local View = Preview:Section({ Name = "3D", Icon = "box" })
local model
if LP.Character then
    local was = LP.Character.Archivable
    LP.Character.Archivable = true
    model = LP.Character:Clone()
    LP.Character.Archivable = was
end
if not model then
    model = Instance.new("Part")
    model.Size = Vector3.new(3, 3, 3)
    model.Color = Color3.fromRGB(255, 184, 77)
end
View:Frame({ Name = "Крути пальцем", Model = model, Height = 170 })
model:Destroy()
Preview:Section({ Name = "Картинка", Icon = "image" }):Frame({ Image = "rbxasset://textures/ui/GuiImagePlaceholder.png" })

task.delay(2.2, function()
    UI:Notify({ Title = "Подсказка", Content = "Удерживай тогл — вынесешь на экран", Icon = "pin", Duration = 5 })
end)

return Starclipse
