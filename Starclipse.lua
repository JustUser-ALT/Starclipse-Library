--[[
    STARCLIPSE UI — STUDIO EDITION
    A calm, responsive interface system for Roblox.
    API: Window:AddTab, Tab:AddSection, Section:Button/Toggle/Slider/Input/Dropdown.
]]

local Starclipse = {}
Starclipse.__index = Starclipse

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local VERSION = "1.1.0"

local DEFAULT_THEME = {
    Background = Color3.fromRGB(17, 21, 27),
    Header = Color3.fromRGB(23, 29, 37),
    Surface = Color3.fromRGB(28, 36, 45),
    SurfaceHover = Color3.fromRGB(37, 47, 58),
    Stroke = Color3.fromRGB(55, 67, 80),
    Text = Color3.fromRGB(239, 243, 244),
    Muted = Color3.fromRGB(157, 170, 179),
    Accent = Color3.fromRGB(174, 218, 198),
    AccentDark = Color3.fromRGB(35, 66, 57),
    Good = Color3.fromRGB(137, 210, 170),
    Bad = Color3.fromRGB(235, 125, 133),
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color,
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
        BorderSizePixel = 0,
        Text = text or "",
        TextColor3 = color,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local function tween(object, duration, props)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        props
    )
    animation:Play()
    return animation
end

local function layout(parent, gap, direction)
    return make("UIListLayout", {
        Padding = UDim.new(0, gap or 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = direction or Enum.FillDirection.Vertical,
    }, parent)
end

local function getGuiParent()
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

local function safeCallback(callback, ...)
    if type(callback) ~= "function" then return end
    local ok, err = pcall(callback, ...)
    if not ok then warn("[Starclipse] Callback error: " .. tostring(err)) end
end

local function mergeTheme(custom)
    local result = {}
    for key, value in pairs(DEFAULT_THEME) do result[key] = value end
    for key, value in pairs(custom or {}) do result[key] = value end
    return result
end

local function makeControlRow(section, titleText, descriptionText, height)
    local theme = section.Tab.Window.Theme
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, height or (descriptionText and 72 or 62)),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
    }, section.Container)
    corner(row, 8)

    local title = label(row, titleText or "Control", 14, theme.Text, Enum.Font.GothamMedium)
    title.Position = UDim2.fromOffset(15, descriptionText and 11 or 0)
    title.Size = UDim2.new(1, -160, 0, 22)

    if descriptionText then
        local desc = label(row, descriptionText, 11, theme.Muted)
        desc.Position = UDim2.fromOffset(15, 34)
        desc.Size = UDim2.new(1, -160, 0, 19)
    end
    return row
end

local SectionMethods = {}
local TabMethods = {}

function Starclipse.new(options)
    options = options or {}
    local self = setmetatable({}, Starclipse)
    self.Name = options.Name or "Starclipse"
    self.Subtitle = options.Subtitle or "CONTROL CENTER"
    self.Theme = mergeTheme(options.Theme)
    self.Size = options.Size or UDim2.fromOffset(920, 640)
    self.Tabs = {}
    self.Connections = {}
    self.Destroyed = false
    self.Minimized = false
    self.ActiveTab = nil

    local gui = make("ScreenGui", {
        Name = "Starclipse_" .. HttpService:GenerateGUID(false):sub(1, 8),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, getGuiParent())
    self.Gui = gui

    local root = make("Frame", {
        Name = "StudioWindow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = self.Size,
        BackgroundColor3 = self.Theme.Background,
        BackgroundTransparency = 0.035,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Root = root
    corner(root, 16)
    stroke(root, self.Theme.Stroke, 0.38)

    local scale = make("UIScale", {Scale = 1}, root)
    self.Scale = scale

    -- Compact identity bar
    local header = make("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = self.Theme.Header,
        BorderSizePixel = 0,
    }, root)
    self.Header = header
    padding(header, 22, 16, 0, 0)

    local brandMark = make("Frame", {
        Position = UDim2.fromOffset(0, 17),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = self.Theme.AccentDark,
        BorderSizePixel = 0,
    }, header)
    corner(brandMark, 11)
    local markLine = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(13, 13),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, brandMark)
    corner(markLine, 4)
    stroke(markLine, self.Theme.Accent, 0)

    local brand = label(header, self.Name, 16, self.Theme.Text, Enum.Font.GothamBold)
    brand.Position = UDim2.fromOffset(47, 11)
    brand.Size = UDim2.fromOffset(250, 24)
    local subtitle = label(header, self.Subtitle, 10, self.Theme.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(48, 35)
    subtitle.Size = UDim2.fromOffset(250, 16)

    local statusDot = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -105, 0.5, 0),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = self.Theme.Good,
        BorderSizePixel = 0,
    }, header)
    corner(statusDot, 8)
    local statusText = label(header, "READY", 10, self.Theme.Muted, Enum.Font.GothamSemibold)
    statusText.AnchorPoint = Vector2.new(1, 0.5)
    statusText.Position = UDim2.new(1, -116, 0.5, 0)
    statusText.Size = UDim2.fromOffset(48, 18)
    statusText.TextXAlignment = Enum.TextXAlignment.Right

    local function headerButton(name, glyph, rightOffset)
        local button = make("TextButton", {
            Name = name,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -rightOffset, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = self.Theme.Surface,
            BorderSizePixel = 0,
            Text = glyph,
            TextColor3 = self.Theme.Text,
            TextSize = 17,
            Font = Enum.Font.GothamMedium,
            AutoButtonColor = false,
        }, header)
        corner(button, 9)
        button.MouseEnter:Connect(function()
            tween(button, 0.12, {BackgroundColor3 = self.Theme.SurfaceHover})
        end)
        button.MouseLeave:Connect(function()
            tween(button, 0.12, {BackgroundColor3 = self.Theme.Surface})
        end)
        return button
    end

    local minimizeButton = headerButton("Minimize", "–", 48)
    local closeButton = headerButton("Close", "×", 7)

    -- Horizontal navigation: no sidebar and no tiny category caption.
    local nav = make("Frame", {
        Name = "Navigation",
        Position = UDim2.fromOffset(0, 68),
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = self.Theme.Header,
        BorderSizePixel = 0,
    }, root)
    self.Nav = nav
    local navPadding = padding(nav, 20, 20, 6, 8)
    local navScroll = make("ScrollingFrame", {
        Name = "TabStrip",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
    }, nav)
    self.NavScroll = navScroll
    local navLayout = layout(navScroll, 7, Enum.FillDirection.Horizontal)
    navLayout.VerticalAlignment = Enum.VerticalAlignment.Center

    local divider = make("Frame", {
        Position = UDim2.fromOffset(0, 126),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = self.Theme.Stroke,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
    }, root)

    local stage = make("Frame", {
        Name = "ContentStage",
        Position = UDim2.fromOffset(0, 127),
        Size = UDim2.new(1, 0, 1, -127),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, root)
    self.Stage = stage

    local heading = make("Frame", {
        Name = "PageHeading",
        Size = UDim2.new(1, 0, 0, 104),
        BackgroundTransparency = 1,
    }, stage)
    local headingPadding = padding(heading, 24, 24, 18, 0)

    self.PageEyebrow = label(heading, "WORKSPACE", 10, self.Theme.Accent, Enum.Font.GothamBold)
    self.PageEyebrow.Size = UDim2.new(1, 0, 0, 16)
    self.PageTitle = label(heading, "Overview", 25, self.Theme.Text, Enum.Font.GothamBold)
    self.PageTitle.Position = UDim2.fromOffset(0, 18)
    self.PageTitle.Size = UDim2.new(1, 0, 0, 34)
    self.PageDescription = label(heading, "Your controls, arranged in one clear space.", 12, self.Theme.Muted)
    self.PageDescription.Position = UDim2.fromOffset(1, 55)
    self.PageDescription.Size = UDim2.new(1, -2, 0, 22)

    local pageHost = make("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(0, 104),
        Size = UDim2.new(1, 0, 1, -104),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, stage)
    self.PageHost = pageHost

    -- Minimized capsule
    local capsule = make("TextButton", {
        Name = "StarclipseRestore",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -16),
        Size = UDim2.fromOffset(196, 46),
        BackgroundColor3 = self.Theme.Header,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 50,
    }, gui)
    self.Capsule = capsule
    corner(capsule, 14)
    stroke(capsule, self.Theme.Stroke, 0.15)
    local capsuleMark = make("Frame", {
        Position = UDim2.fromOffset(15, 16),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 51,
    }, capsule)
    corner(capsuleMark, 4)
    local capsuleName = label(capsule, "STARCLIPSE", 11, self.Theme.Text, Enum.Font.GothamBold)
    capsuleName.Position = UDim2.fromOffset(39, 0)
    capsuleName.Size = UDim2.fromOffset(112, 46)
    capsuleName.ZIndex = 51
    local capsuleOpen = label(capsule, "OPEN", 9, self.Theme.Accent, Enum.Font.GothamBold)
    capsuleOpen.AnchorPoint = Vector2.new(1, 0)
    capsuleOpen.Position = UDim2.new(1, -14, 0, 0)
    capsuleOpen.Size = UDim2.fromOffset(35, 46)
    capsuleOpen.TextXAlignment = Enum.TextXAlignment.Right
    capsuleOpen.ZIndex = 51

    local function minimize()
        if self.Destroyed or self.Minimized then return end
        self.Minimized = true
        root.Visible = false
        capsule.Visible = true
    end
    local function restore()
        if self.Destroyed or not self.Minimized then return end
        self.Minimized = false
        capsule.Visible = false
        root.Visible = true
    end
    minimizeButton.MouseButton1Click:Connect(minimize)
    capsule.MouseButton1Click:Connect(restore)
    closeButton.MouseButton1Click:Connect(function() self:Destroy() end)

    -- Drag from the header; controls remain independently clickable.
    local dragging, dragStart, startPosition = false, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = root.Position
        end
    end)
    table.insert(self.Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end))
    table.insert(self.Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    local function updateLayout()
        if self.Destroyed then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        local mobile = viewport.X <= 720
        self.IsMobile = mobile

        if mobile then
            root.Size = UDim2.new(1, -12, 1, -12)
            scale.Scale = 1
            header.Size = UDim2.new(1, 0, 0, 60)
            nav.Position = UDim2.fromOffset(0, 60)
            nav.Size = UDim2.new(1, 0, 0, 54)
            divider.Position = UDim2.fromOffset(0, 114)
            stage.Position = UDim2.fromOffset(0, 115)
            stage.Size = UDim2.new(1, 0, 1, -115)
            heading.Size = UDim2.new(1, 0, 0, 96)
            pageHost.Position = UDim2.fromOffset(0, 96)
            pageHost.Size = UDim2.new(1, 0, 1, -96)
            headingPadding.PaddingLeft = UDim.new(0, 17)
            headingPadding.PaddingRight = UDim.new(0, 17)
            headingPadding.PaddingTop = UDim.new(0, 13)
            navPadding.PaddingLeft = UDim.new(0, 14)
            navPadding.PaddingRight = UDim.new(0, 14)
            brand.Size = UDim2.fromOffset(150, 24)
            subtitle.Size = UDim2.fromOffset(150, 16)
            statusDot.Visible = false
            statusText.Visible = false
            minimizeButton.Position = UDim2.new(1, -46, 0.5, 0)
            closeButton.Position = UDim2.new(1, -6, 0.5, 0)
            capsule.Size = UDim2.fromOffset(math.min(220, viewport.X - 30), 46)
            capsule.Position = UDim2.new(0.5, 0, 1, -10)
        else
            root.Size = self.Size
            scale.Scale = math.min(1, (viewport.X - 56) / self.Size.X.Offset, (viewport.Y - 56) / self.Size.Y.Offset)
            header.Size = UDim2.new(1, 0, 0, 68)
            nav.Position = UDim2.fromOffset(0, 68)
            nav.Size = UDim2.new(1, 0, 0, 58)
            divider.Position = UDim2.fromOffset(0, 126)
            stage.Position = UDim2.fromOffset(0, 127)
            stage.Size = UDim2.new(1, 0, 1, -127)
            heading.Size = UDim2.new(1, 0, 0, 104)
            pageHost.Position = UDim2.fromOffset(0, 104)
            pageHost.Size = UDim2.new(1, 0, 1, -104)
            headingPadding.PaddingLeft = UDim.new(0, 24)
            headingPadding.PaddingRight = UDim.new(0, 24)
            headingPadding.PaddingTop = UDim.new(0, 18)
            navPadding.PaddingLeft = UDim.new(0, 20)
            navPadding.PaddingRight = UDim.new(0, 20)
            brand.Size = UDim2.fromOffset(250, 24)
            subtitle.Size = UDim2.fromOffset(250, 16)
            statusDot.Visible = true
            statusText.Visible = true
            minimizeButton.Position = UDim2.new(1, -48, 0.5, 0)
            closeButton.Position = UDim2.new(1, -7, 0.5, 0)
            capsule.Size = UDim2.fromOffset(196, 46)
            capsule.Position = UDim2.new(0.5, 0, 1, -16)
        end

        for _, tab in ipairs(self.Tabs) do
            tab.PagePadding.PaddingLeft = UDim.new(0, mobile and 14 or 24)
            tab.PagePadding.PaddingRight = UDim.new(0, mobile and 14 or 24)
            tab.PagePadding.PaddingBottom = UDim.new(0, mobile and 18 or 24)
            tab.LeftColumn.Size = mobile and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -7, 0, 0)
            tab.RightColumn.Visible = not mobile
            for index, section in ipairs(tab.Sections) do
                section.Container.Parent = (mobile or index % 2 == 1) and tab.LeftColumn or tab.RightColumn
            end
        end
    end

    table.insert(self.Connections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or self.Destroyed then return end
        if input.KeyCode == (options.ToggleKey or Enum.KeyCode.RightShift) then
            if self.Minimized then restore() else minimize() end
        end
    end))
    local function bindCamera(camera)
        if not camera then return end
        table.insert(self.Connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout))
        updateLayout()
    end
    bindCamera(workspace.CurrentCamera)
    table.insert(self.Connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        bindCamera(workspace.CurrentCamera)
    end))

    self._Minimize = minimize
    self._Restore = restore
    updateLayout()
    return self
end

function Starclipse:_selectTab(tab)
    if self.ActiveTab == tab then return end
    self.ActiveTab = tab
    for _, item in ipairs(self.Tabs) do
        local active = item == tab
        tween(item.NavButton, 0.14, {
            BackgroundColor3 = active and self.Theme.AccentDark or self.Theme.Header,
        })
        item.NavText.TextColor3 = active and self.Theme.Accent or self.Theme.Muted
        item.ActiveMark.Visible = active
        item.Page.Visible = active
    end
    self.PageEyebrow.Text = string.upper(tab.Title)
    self.PageTitle.Text = tab.Title
    self.PageDescription.Text = tab.Description
end

function Starclipse:AddTab(options)
    options = options or {}
    local index = #self.Tabs + 1
    local tab = setmetatable({
        Window = self,
        Title = options.Title or ("Page " .. index),
        Description = options.Description or "A focused space for your controls.",
        Sections = {},
    }, {__index = TabMethods})

    local button = make("TextButton", {
        Name = "Tab_" .. index,
        Size = UDim2.fromOffset(132, 40),
        BackgroundColor3 = self.Theme.Header,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index,
    }, self.NavScroll)
    corner(button, 9)
    tab.NavButton = button

    local activeMark = make("Frame", {
        Position = UDim2.fromOffset(11, 12),
        Size = UDim2.fromOffset(3, 16),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        Visible = false,
    }, button)
    corner(activeMark, 3)
    tab.ActiveMark = activeMark

    local navText = label(button, tab.Title, 12, self.Theme.Muted, Enum.Font.GothamSemibold)
    navText.Position = UDim2.fromOffset(23, 0)
    navText.Size = UDim2.new(1, -30, 1, 0)
    tab.NavText = navText

    local page = make("ScrollingFrame", {
        Name = "Page_" .. index,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.PageHost)
    local pagePadding = padding(page, self.IsMobile and 14 or 24, self.IsMobile and 14 or 24, 8, self.IsMobile and 18 or 24)
    tab.PagePadding = pagePadding
    local columns = make("Frame", {
        Name = "SectionColumns",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, page)
    tab.Columns = columns
    local columnsLayout = layout(columns, 14, Enum.FillDirection.Horizontal)
    columnsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    columnsLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    local leftColumn = make("Frame", {
        Name = "PrimaryColumn",
        Size = UDim2.new(0.5, -7, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, columns)
    local rightColumn = make("Frame", {
        Name = "SecondaryColumn",
        Size = UDim2.new(0.5, -7, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, columns)
    layout(leftColumn, 14)
    layout(rightColumn, 14)
    tab.LeftColumn = leftColumn
    tab.RightColumn = rightColumn
    tab.Page = page

    button.MouseButton1Click:Connect(function() self:_selectTab(tab) end)
    button.MouseEnter:Connect(function()
        if self.ActiveTab ~= tab then tween(button, 0.12, {BackgroundColor3 = self.Theme.SurfaceHover}) end
    end)
    button.MouseLeave:Connect(function()
        if self.ActiveTab ~= tab then tween(button, 0.12, {BackgroundColor3 = self.Theme.Header}) end
    end)

    table.insert(self.Tabs, tab)
    if index == 1 then self:_selectTab(tab) end
    return tab
end

function TabMethods:AddSection(options)
    options = options or {}
    local section = setmetatable({Tab = self, Items = {}}, {__index = SectionMethods})
    local theme = self.Window.Theme

    local sectionIndex = #self.Sections + 1
    local container = make("Frame", {
        Name = "Section_" .. sectionIndex,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
        LayoutOrder = math.ceil(sectionIndex / 2),
    }, (self.Window.IsMobile or sectionIndex % 2 == 1) and self.LeftColumn or self.RightColumn)
    corner(container, 13)
    stroke(container, theme.Stroke, 0.68)
    padding(container, 13, 13, 13, 13)
    layout(container, 9)

    local heading = make("Frame", {
        Size = UDim2.new(1, 0, 0, options.Description and 48 or 32),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, container)
    local indexLabel = label(heading, string.format("%02d", sectionIndex), 10, theme.Accent, Enum.Font.GothamBold)
    indexLabel.Size = UDim2.fromOffset(24, 18)
    local title = label(heading, options.Title or "Section", 15, theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(30, 0)
    title.Size = UDim2.new(1, -30, 0, 22)
    if options.Description then
        local description = label(heading, options.Description, 11, theme.Muted)
        description.Position = UDim2.fromOffset(30, 23)
        description.Size = UDim2.new(1, -30, 0, 19)
    end
    local rule = make("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.38,
        BorderSizePixel = 0,
    }, container)

    section.Container = container
    table.insert(self.Sections, section)
    return section
end

function SectionMethods:Button(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local row = makeControlRow(self, options.Title or "Action", options.Description, options.Description and 72 or 58)
    local button = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(104, 40),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        Text = options.ButtonText or "Run",
        TextColor3 = Color3.fromRGB(20, 34, 29),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, row)
    corner(button, 8)
    button.MouseButton1Click:Connect(function() safeCallback(options.Callback) end)
    button.MouseEnter:Connect(function() tween(button, 0.12, {BackgroundColor3 = theme.Text}) end)
    button.MouseLeave:Connect(function() tween(button, 0.12, {BackgroundColor3 = theme.Accent}) end)
    return row
end

function SectionMethods:Toggle(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local row = makeControlRow(self, options.Title or "Toggle", options.Description, options.Description and 72 or 58)
    local track = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(48, 28),
        BackgroundColor3 = theme.Stroke,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    corner(track, 14)
    local knob = make("Frame", {
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = theme.Text,
        BorderSizePixel = 0,
    }, track)
    corner(knob, 12)
    local value = options.Default == true
    local function render()
        tween(track, 0.14, {BackgroundColor3 = value and theme.AccentDark or theme.Stroke})
        tween(knob, 0.14, {Position = value and UDim2.fromOffset(24, 4) or UDim2.fromOffset(4, 4)})
    end
    render()
    track.MouseButton1Click:Connect(function()
        value = not value
        render()
        safeCallback(options.Callback, value)
    end)
    return {
        Get = function() return value end,
        Set = function(nextValue)
            value = nextValue == true
            render()
        end,
    }
end

function SectionMethods:Slider(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local minimum = tonumber(options.Min) or 0
    local maximum = tonumber(options.Max) or 100
    if maximum <= minimum then maximum = minimum + 1 end
    local step = math.max(tonumber(options.Step) or 1, 0.000001)
    local value = math.clamp(tonumber(options.Default) or minimum, minimum, maximum)
    local row = makeControlRow(self, options.Title or "Slider", options.Description, 82)

    local valueLabel = label(row, tostring(value), 12, theme.Accent, Enum.Font.GothamBold)
    valueLabel.AnchorPoint = Vector2.new(1, 0)
    valueLabel.Position = UDim2.new(1, -14, 0, 9)
    valueLabel.Size = UDim2.fromOffset(72, 20)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local track = make("TextButton", {
        Position = UDim2.new(0, 14, 1, -27),
        Size = UDim2.new(1, -28, 0, 8),
        BackgroundColor3 = theme.Stroke,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    corner(track, 5)
    local fill = make("Frame", {
        Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
    }, track)
    corner(fill, 5)

    local dragging = false
    local function setValue(nextValue, invoke)
        local raw = math.clamp(tonumber(nextValue) or minimum, minimum, maximum)
        value = minimum + math.floor((raw - minimum) / step + 0.5) * step
        value = math.clamp(math.floor(value * 1000 + 0.5) / 1000, minimum, maximum)
        fill.Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0)
        valueLabel.Text = tostring(value)
        if invoke then safeCallback(options.Callback, value) end
    end
    local function updateFromX(x)
        if track.AbsoluteSize.X <= 0 then return end
        local ratio = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        setValue(minimum + (maximum - minimum) * ratio, true)
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(input.Position.X)
        end
    end)
    table.insert(self.Tab.Window.Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end))
    table.insert(self.Tab.Window.Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
    return {
        Get = function() return value end,
        Set = function(nextValue) setValue(nextValue, false) end,
    }
end

function SectionMethods:Input(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local row = makeControlRow(self, options.Title or "Input", options.Description, options.Description and 76 or 62)
    local field = make("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0.46, 0, 0, 40),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "Enter value",
        PlaceholderColor3 = theme.Muted,
        Text = options.Default or "",
        TextColor3 = theme.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
    }, row)
    corner(field, 8)
    padding(field, 11, 11, 0, 0)
    field.FocusLost:Connect(function(enterPressed)
        safeCallback(options.Callback, field.Text, enterPressed)
    end)
    return field
end

function SectionMethods:Dropdown(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local values = options.Options or {}
    local selected = options.Default or values[1] or "Select"
    local row = makeControlRow(self, options.Title or "Dropdown", options.Description, options.Description and 76 or 62)
    row.ClipsDescendants = false

    local trigger = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0.48, 0, 0, 40),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        Text = tostring(selected) .. "   ▾",
        TextColor3 = theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        ZIndex = 5,
    }, row)
    corner(trigger, 8)

    local menu = make("Frame", {
        Name = "DropdownMenu",
        Visible = false,
        Position = UDim2.new(0, 0, 1, 5),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.Header,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, trigger)
    corner(menu, 8)
    stroke(menu, theme.Stroke, 0.15)
    padding(menu, 5, 5, 5, 5)
    layout(menu, 3)

    local function choose(value)
        selected = value
        trigger.Text = tostring(selected) .. "   ▾"
        menu.Visible = false
        safeCallback(options.Callback, selected)
    end
    for index, value in ipairs(values) do
        local choice = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = theme.Header,
            BorderSizePixel = 0,
            Text = tostring(value),
            TextColor3 = theme.Text,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            LayoutOrder = index,
            ZIndex = 21,
        }, menu)
        corner(choice, 6)
        padding(choice, 10, 8, 0, 0)
        choice.MouseButton1Click:Connect(function() choose(value) end)
        choice.MouseEnter:Connect(function() tween(choice, 0.1, {BackgroundColor3 = theme.SurfaceHover}) end)
        choice.MouseLeave:Connect(function() tween(choice, 0.1, {BackgroundColor3 = theme.Header}) end)
    end
    trigger.MouseButton1Click:Connect(function() menu.Visible = not menu.Visible end)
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
    if not self.ToastLayer then
        self.ToastLayer = make("Frame", {
            Name = "Notifications",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -16, 0, 16),
            Size = UDim2.fromOffset(300, 240),
            BackgroundTransparency = 1,
            ZIndex = 70,
        }, self.Gui)
        layout(self.ToastLayer, 8)
    end

    local toast = make("Frame", {
        Size = UDim2.new(1, 0, 0, 72),
        BackgroundColor3 = self.Theme.Header,
        BorderSizePixel = 0,
        ZIndex = 71,
    }, self.ToastLayer)
    corner(toast, 10)
    stroke(toast, self.Theme.Stroke, 0.2)

    local accent = make("Frame", {
        Position = UDim2.fromOffset(0, 12),
        Size = UDim2.new(0, 3, 1, -24),
        BackgroundColor3 = options.Color or self.Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 72,
    }, toast)
    corner(accent, 3)

    local title = label(toast, options.Title or "Starclipse", 13, self.Theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(15, 9)
    title.Size = UDim2.new(1, -25, 0, 22)
    title.ZIndex = 72
    local message = label(toast, options.Content or "Notification received.", 11, self.Theme.Muted)
    message.Position = UDim2.fromOffset(15, 34)
    message.Size = UDim2.new(1, -25, 0, 25)
    message.TextWrapped = true
    message.ZIndex = 72

    toast.BackgroundTransparency = 1
    tween(toast, 0.16, {BackgroundTransparency = 0})
    task.delay(tonumber(options.Duration) or 3, function()
        if toast and toast.Parent then
            tween(toast, 0.14, {BackgroundTransparency = 1})
            task.delay(0.16, function()
                if toast and toast.Parent then toast:Destroy() end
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

Starclipse.Version = VERSION
Starclipse.Theme = DEFAULT_THEME

return Starclipse
