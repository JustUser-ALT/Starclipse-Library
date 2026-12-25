--[[
    STARCLIPSE UI
    A fresh, self-contained Roblox UI library.
    Runtime: Roblox LocalScript / compatible executor
    API: Window, Tab, Section, Button, Toggle, Slider, Dropdown, Input, Notify
]]

local Starclipse = {}
Starclipse.__index = Starclipse

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local VERSION = "0.1.0"
local THEME = {
    Background = Color3.fromRGB(11, 12, 20),
    Surface = Color3.fromRGB(17, 19, 31),
    SurfaceRaised = Color3.fromRGB(23, 26, 42),
    SurfaceHover = Color3.fromRGB(30, 34, 54),
    Stroke = Color3.fromRGB(43, 47, 70),
    Text = Color3.fromRGB(238, 240, 250),
    Muted = Color3.fromRGB(139, 145, 169),
    Accent = Color3.fromRGB(151, 119, 255),
    AccentDeep = Color3.fromRGB(103, 78, 214),
    Good = Color3.fromRGB(91, 207, 159),
    Warning = Color3.fromRGB(245, 190, 96),
    Bad = Color3.fromRGB(242, 111, 130),
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color or THEME.Stroke,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function padding(parent, left, right, top, bottom)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

local function label(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or THEME.Text,
        TextSize = size or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.None,
    }, parent)
end

local function button(parent, text, height, background)
    local item = make("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = background or THEME.SurfaceRaised,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height or 38),
        Text = text or "",
        TextColor3 = THEME.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
    }, parent)
    corner(item, 9)
    return item
end

local function tween(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local function resolveParent()
    if typeof(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end

    local player = Players.LocalPlayer
    if player then
        local playerGui = player:FindFirstChildOfClass("PlayerGui")
        if playerGui then return playerGui end
    end

    return game:GetService("CoreGui")
end

local function addList(parent, gap)
    return make("UIListLayout", {
        Padding = UDim.new(0, gap or 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

local function bindHover(target, normal, hovered)
    target.MouseEnter:Connect(function()
        tween(target, 0.14, { BackgroundColor3 = hovered })
    end)
    target.MouseLeave:Connect(function()
        tween(target, 0.14, { BackgroundColor3 = normal })
    end)
end

function Starclipse.new(options)
    options = options or {}
    local self = setmetatable({}, Starclipse)
    self.Name = options.Name or "Starclipse"
    self.Subtitle = options.Subtitle or "INTERFACE FRAMEWORK"
    self.Size = options.Size or UDim2.fromOffset(900, 590)
    self.Theme = options.Theme or THEME
    self.Tabs = {}
    self.Connections = {}
    self.Destroyed = false
    self.ActiveTab = nil

    local gui = make("ScreenGui", {
        Name = "Starclipse_" .. HttpService:GenerateGUID(false):sub(1, 8),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, resolveParent())
    self.Gui = gui

    local root = make("Frame", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = self.Size,
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Root = root
    corner(root, 16)
    stroke(root, self.Theme.Stroke, 0.12)

    local scale = make("UIScale", { Scale = 1 }, root)
    self.Scale = scale

    local top = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
    }, root)
    self.Topbar = top
    padding(top, 22, 20, 0, 0)

    local brandMark = make("Frame", {
        Size = UDim2.fromOffset(34, 34),
        Position = UDim2.fromOffset(0, 16),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
    }, top)
    corner(brandMark, 11)
    local mark = label(brandMark, "S", 18, Color3.new(1, 1, 1), Enum.Font.GothamBold)
    mark.Size = UDim2.fromScale(1, 1)
    mark.TextXAlignment = Enum.TextXAlignment.Center

    local title = label(top, self.Name, 15, self.Theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(46, 13)
    title.Size = UDim2.fromOffset(220, 20)
    local subtitle = label(top, self.Subtitle, 9, self.Theme.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(47, 34)
    subtitle.Size = UDim2.fromOffset(260, 15)

    local version = label(top, "BUILD " .. VERSION, 9, self.Theme.Muted, Enum.Font.GothamMedium)
    version.AnchorPoint = Vector2.new(1, 0)
    version.Position = UDim2.new(1, -82, 0, 25)
    version.Size = UDim2.fromOffset(100, 16)
    version.TextXAlignment = Enum.TextXAlignment.Right

    local close = button(top, "×", 30, self.Theme.SurfaceRaised)
    close.Name = "Close"
    close.Size = UDim2.fromOffset(30, 30)
    close.Position = UDim2.new(1, -52, 0, 18)
    close.TextSize = 20
    close.MouseButton1Click:Connect(function() self:Destroy() end)
    bindHover(close, self.Theme.SurfaceRaised, self.Theme.Bad)

    local body = make("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(1, 0, 1, -66),
        BackgroundTransparency = 1,
    }, root)

    local rail = make("Frame", {
        Name = "Navigation",
        Size = UDim2.new(0, 190, 1, 0),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
    }, body)
    self.Rail = rail
    padding(rail, 13, 13, 18, 14)

    local navCaption = label(rail, "WORKSPACE", 9, self.Theme.Muted, Enum.Font.GothamBold)
    navCaption.Size = UDim2.new(1, 0, 0, 18)

    local nav = make("Frame", {
        Name = "TabList",
        Position = UDim2.fromOffset(0, 27),
        Size = UDim2.new(1, 0, 1, -90),
        BackgroundTransparency = 1,
    }, rail)
    self.Nav = nav
    local navLayout = addList(nav, 6)

    local railFooter = make("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = self.Theme.SurfaceRaised,
        BorderSizePixel = 0,
    }, rail)
    corner(railFooter, 10)
    local statusDot = make("Frame", {
        Position = UDim2.fromOffset(12, 18),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = self.Theme.Good,
        BorderSizePixel = 0,
    }, railFooter)
    corner(statusDot, 5)
    local status = label(railFooter, "SYSTEM ONLINE", 9, self.Theme.Muted, Enum.Font.GothamMedium)
    status.Position = UDim2.fromOffset(26, 0)
    status.Size = UDim2.new(1, -32, 1, 0)

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(190, 0),
        Size = UDim2.new(1, -190, 1, 0),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
    }, body)
    self.Content = content

    local contentTop = make("Frame", {
        Name = "ContentHeader",
        Size = UDim2.new(1, 0, 0, 76),
        BackgroundTransparency = 1,
    }, content)
    padding(contentTop, 26, 26, 12, 0)

    self.PageTitle = label(contentTop, "Overview", 21, self.Theme.Text, Enum.Font.GothamBold)
    self.PageTitle.Size = UDim2.new(1, 0, 0, 28)
    self.PageDescription = label(contentTop, "Your workspace, at a glance.", 11, self.Theme.Muted)
    self.PageDescription.Position = UDim2.fromOffset(0, 34)
    self.PageDescription.Size = UDim2.new(1, 0, 0, 18)

    local pages = make("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(0, 76),
        Size = UDim2.new(1, 0, 1, -76),
        BackgroundTransparency = 1,
    }, content)
    self.Pages = pages

    -- Dragging is attached only to the topbar, so controls remain easy to use.
    local dragging, dragInput, dragStart, startPosition
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    table.insert(self.Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end))

    local function fit()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        local availableX = math.max(320, viewport.X - 30)
        local availableY = math.max(280, viewport.Y - 30)
        local factor = math.min(1, availableX / self.Size.X.Offset, availableY / self.Size.Y.Offset)
        scale.Scale = factor
    end
    fit()
    if workspace.CurrentCamera then
        table.insert(self.Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit))
    end

    return self
end

function Starclipse:_selectTab(tab)
    if self.ActiveTab == tab then return end
    self.ActiveTab = tab
    for _, item in ipairs(self.Tabs) do
        local selected = item == tab
        tween(item.NavButton, 0.14, {
            BackgroundColor3 = selected and self.Theme.SurfaceHover or self.Theme.Surface,
        })
        item.NavAccent.BackgroundTransparency = selected and 0 or 1
        item.NavText.TextColor3 = selected and self.Theme.Text or self.Theme.Muted
        item.Page.Visible = selected
    end
    self.PageTitle.Text = tab.Title
    self.PageDescription.Text = tab.Description
end

function Starclipse:AddTab(options)
    options = options or {}
    local tab = {
        Window = self,
        Title = options.Title or ("Tab " .. tostring(#self.Tabs + 1)),
        Description = options.Description or "Configure this section of your workspace.",
        Sections = {},
    }

    local navButton = make("TextButton", {
        Name = "Nav_" .. tostring(#self.Tabs + 1),
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, self.Nav)
    corner(navButton, 9)
    tab.NavButton = navButton

    local accent = make("Frame", {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.fromOffset(3, 23),
        BackgroundColor3 = self.Theme.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, navButton)
    corner(accent, 3)
    tab.NavAccent = accent

    local navText = label(navButton, tab.Title, 12, self.Theme.Muted, Enum.Font.GothamMedium)
    navText.Position = UDim2.fromOffset(14, 0)
    navText.Size = UDim2.new(1, -20, 1, 0)
    tab.NavText = navText

    local page = make("ScrollingFrame", {
        Name = "Page_" .. tostring(#self.Tabs + 1),
        Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.Pages)
    padding(page, 26, 26, 2, 28)
    local pageLayout = addList(page, 14)
    tab.Page = page

    navButton.MouseButton1Click:Connect(function() self:_selectTab(tab) end)
    bindHover(navButton, self.Theme.Surface, self.Theme.SurfaceHover)

    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then self:_selectTab(tab) end
    return tab
end

function Starclipse:AddSection(options)
    options = options or {}
    local section = { Tab = self, Items = {} }

    local wrap = make("Frame", {
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 44),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = self.Window.Theme.Surface,
        BorderSizePixel = 0,
    }, self.Page)
    corner(wrap, 12)
    stroke(wrap, self.Window.Theme.Stroke, 0.32)
    padding(wrap, 15, 15, 12, 14)
    local layout = addList(wrap, 9)

    local heading = label(wrap, options.Title or "Section", 12, self.Window.Theme.Text, Enum.Font.GothamBold)
    heading.Size = UDim2.new(1, 0, 0, 20)
    if options.Description then
        local desc = label(wrap, options.Description, 10, self.Window.Theme.Muted)
        desc.Size = UDim2.new(1, 0, 0, 17)
    end
    section.Container = wrap
    table.insert(self.Sections, section)
    return section
end

local function controlRow(section, titleText, descriptionText, height)
    local theme = section.Tab.Window.Theme
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, height or (descriptionText and 58 or 44)),
        BackgroundColor3 = theme.SurfaceRaised,
        BorderSizePixel = 0,
    }, section.Container)
    corner(row, 9)
    local title = label(row, titleText or "Control", 11, theme.Text, Enum.Font.GothamMedium)
    title.Position = UDim2.fromOffset(12, descriptionText and 8 or 0)
    title.Size = UDim2.new(1, -150, 0, 19)
    if descriptionText then
        local desc = label(row, descriptionText, 9, theme.Muted)
        desc.Position = UDim2.fromOffset(12, 29)
        desc.Size = UDim2.new(1, -150, 0, 15)
    end
    return row, title
end

function sectionButton(section, options)
    options = options or {}
    local theme = section.Tab.Window.Theme
    local row = controlRow(section, options.Title or "Action", options.Description, options.Description and 58 or 44)
    local action = button(row, options.ButtonText or "Run", 28, theme.AccentDeep)
    action.AnchorPoint = Vector2.new(1, 0.5)
    action.Position = UDim2.new(1, -9, 0.5, 0)
    action.Size = UDim2.fromOffset(84, 28)
    action.TextSize = 10
    action.MouseButton1Click:Connect(function()
        if options.Callback then
            local ok, err = pcall(options.Callback)
            if not ok then warn("[Starclipse] Button callback:", err) end
        end
    end)
    bindHover(action, theme.AccentDeep, theme.Accent)
    return row
end

function sectionToggle(section, options)
    options = options or {}
    local theme = section.Tab.Window.Theme
    local row = controlRow(section, options.Title or "Toggle", options.Description, options.Description and 58 or 44)
    local track = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(38, 21),
        BackgroundColor3 = theme.Stroke,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    corner(track, 12)
    local knob = make("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(15, 15),
        BackgroundColor3 = theme.Text,
        BorderSizePixel = 0,
    }, track)
    corner(knob, 9)

    local value = options.Default == true
    local function render()
        tween(track, 0.15, { BackgroundColor3 = value and theme.Accent or theme.Stroke })
        tween(knob, 0.15, { Position = value and UDim2.fromOffset(20, 3) or UDim2.fromOffset(3, 3) })
    end
    render()
    track.MouseButton1Click:Connect(function()
        value = not value
        render()
        if options.Callback then
            local ok, err = pcall(options.Callback, value)
            if not ok then warn("[Starclipse] Toggle callback:", err) end
        end
    end)
    return {
        Get = function() return value end,
        Set = function(nextValue)
            value = nextValue == true
            render()
        end,
    }
end

local function sectionSlider(section, options)
    options = options or {}
    local theme = section.Tab.Window.Theme
    local minimum = tonumber(options.Min) or 0
    local maximum = tonumber(options.Max) or 100
    if maximum <= minimum then maximum = minimum + 1 end
    local value = math.clamp(tonumber(options.Default) or minimum, minimum, maximum)
    local row = controlRow(section, options.Title or "Slider", options.Description, 66)
    local valueLabel = label(row, tostring(value), 10, theme.Accent, Enum.Font.GothamBold)
    valueLabel.AnchorPoint = Vector2.new(1, 0)
    valueLabel.Position = UDim2.new(1, -12, 0, 8)
    valueLabel.Size = UDim2.fromOffset(72, 18)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local bar = make("TextButton", {
        Position = UDim2.new(0, 12, 1, -19),
        Size = UDim2.new(1, -24, 0, 5),
        BackgroundColor3 = theme.Stroke,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    corner(bar, 5)
    local fill = make("Frame", {
        Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 5)
    local dragging = false

    local function setFromX(x)
        local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local raw = minimum + (maximum - minimum) * ratio
        local step = tonumber(options.Step) or 1
        value = math.clamp(math.floor(raw / step + 0.5) * step, minimum, maximum)
        value = math.floor(value * 1000 + 0.5) / 1000
        fill.Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0)
        valueLabel.Text = tostring(value)
        if options.Callback then
            local ok, err = pcall(options.Callback, value)
            if not ok then warn("[Starclipse] Slider callback:", err) end
        end
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    table.insert(section.Tab.Window.Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end))
    table.insert(section.Tab.Window.Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
    return {
        Get = function() return value end,
        Set = function(nextValue)
            value = math.clamp(tonumber(nextValue) or minimum, minimum, maximum)
            fill.Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0)
            valueLabel.Text = tostring(value)
        end,
    }
end

local function sectionInput(section, options)
    options = options or {}
    local theme = section.Tab.Window.Theme
    local row = controlRow(section, options.Title or "Input", options.Description, 66)
    local field = make("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0.48, 0, 0, 30),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "Enter value...",
        PlaceholderColor3 = theme.Muted,
        Text = options.Default or "",
        TextColor3 = theme.Text,
        TextSize = 10,
        Font = Enum.Font.Gotham,
    }, row)
    corner(field, 7)
    padding(field, 9, 9, 0, 0)
    field.FocusLost:Connect(function(enterPressed)
        if options.Callback then
            local ok, err = pcall(options.Callback, field.Text, enterPressed)
            if not ok then warn("[Starclipse] Input callback:", err) end
        end
    end)
    return field
end

local function sectionDropdown(section, options)
    options = options or {}
    local theme = section.Tab.Window.Theme
    local values = options.Options or {}
    local selected = options.Default or values[1] or "Select"
    local row = controlRow(section, options.Title or "Dropdown", options.Description, 52)
    local trigger = button(row, tostring(selected) .. "   ▾", 29, theme.Background)
    trigger.AnchorPoint = Vector2.new(1, 0.5)
    trigger.Position = UDim2.new(1, -10, 0.5, 0)
    trigger.Size = UDim2.new(0.48, 0, 0, 29)
    trigger.TextSize = 10

    local menu = make("Frame", {
        Visible = false,
        Position = UDim2.new(0, 0, 1, 5),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, trigger)
    corner(menu, 8)
    stroke(menu, theme.Stroke, 0)
    padding(menu, 5, 5, 5, 5)
    local menuLayout = addList(menu, 3)
    menuLayout.SortOrder = Enum.SortOrder.LayoutOrder
    for index, option in ipairs(values) do
        local choice = button(menu, tostring(option), 28, theme.Surface)
        choice.LayoutOrder = index
        choice.TextXAlignment = Enum.TextXAlignment.Left
        choice.TextSize = 10
        padding(choice, 9, 5, 0, 0)
        choice.ZIndex = 21
        choice.MouseButton1Click:Connect(function()
            selected = option
            trigger.Text = tostring(selected) .. "   ▾"
            menu.Visible = false
            if options.Callback then
                local ok, err = pcall(options.Callback, selected)
                if not ok then warn("[Starclipse] Dropdown callback:", err) end
            end
        end)
    end
    trigger.MouseButton1Click:Connect(function()
        menu.Visible = not menu.Visible
    end)
    return {
        Get = function() return selected end,
        Set = function(nextValue)
            selected = nextValue
            trigger.Text = tostring(selected) .. "   ▾"
        end,
    }
end

function Starclipse:Notify(options)
    options = options or {}
    local theme = self.Theme
    self.ToastLayer = self.ToastLayer or make("Frame", {
        Name = "ToastLayer",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(280, 300),
        BackgroundTransparency = 1,
    }, self.Gui)
    local toast = make("Frame", {
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = theme.SurfaceRaised,
        BorderSizePixel = 0,
    }, self.ToastLayer)
    corner(toast, 11)
    stroke(toast, theme.Stroke, 0)
    local accent = make("Frame", {
        Size = UDim2.new(0, 3, 1, -20),
        Position = UDim2.fromOffset(0, 10),
        BackgroundColor3 = options.Color or theme.Accent,
        BorderSizePixel = 0,
    }, toast)
    corner(accent, 3)
    local heading = label(toast, options.Title or "Starclipse", 11, theme.Text, Enum.Font.GothamBold)
    heading.Position = UDim2.fromOffset(14, 10)
    heading.Size = UDim2.new(1, -24, 0, 18)
    local message = label(toast, options.Content or "Action completed.", 10, theme.Muted)
    message.Position = UDim2.fromOffset(14, 31)
    message.Size = UDim2.new(1, -24, 0, 23)
    message.TextWrapped = true

    toast.BackgroundTransparency = 1
    toast.Position = UDim2.fromOffset(0, -8)
    tween(toast, 0.2, { BackgroundTransparency = 0, Position = UDim2.fromOffset(0, 0) })
    task.delay(tonumber(options.Duration) or 3, function()
        if toast and toast.Parent then
            tween(toast, 0.18, { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, -8) })
            task.delay(0.2, function()
                if toast then toast:Destroy() end
            end)
        end
    end)
end

function Starclipse:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    for _, connection in ipairs(self.Connections) do
        pcall(function() connection:Disconnect() end)
    end
    if self.Gui then self.Gui:Destroy() end
end

function Starclipse:CreateTab(options)
    return self:AddTab(options)
end

function Starclipse:Load()
    return self
end

function Starclipse:GetVersion()
    return VERSION
end

-- Attach the component constructors to every Section instance.
local sectionMeta = {}
sectionMeta.__index = sectionMeta
function sectionMeta:Button(options) return sectionButton(self, options) end
function sectionMeta:Toggle(options) return sectionToggle(self, options) end
function sectionMeta:Slider(options) return sectionSlider(self, options) end
function sectionMeta:Input(options) return sectionInput(self, options) end
function sectionMeta:Dropdown(options) return sectionDropdown(self, options) end

local originalAddSection = Starclipse.AddSection
function Starclipse:AddSection(options)
    local section = originalAddSection(self, options)
    return setmetatable(section, sectionMeta)
end

Starclipse.Version = VERSION
Starclipse.Theme = THEME

return Starclipse
