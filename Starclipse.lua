--[[
    STARCLIPSE UI — ORBIT SYSTEM
    Mobile-first Roblox interface framework.
    Runtime: Roblox LocalScript / compatible executor environments.
    API: Window, Tab, Section, Button, Toggle, Slider, Dropdown, Input, Notify.
]]

local Starclipse = {}
Starclipse.__index = Starclipse

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local VERSION = "0.2.1"

local DEFAULT_THEME = {
    Background = Color3.fromRGB(9, 10, 17),
    Surface = Color3.fromRGB(15, 17, 28),
    SurfaceRaised = Color3.fromRGB(22, 25, 39),
    SurfaceHover = Color3.fromRGB(30, 34, 52),
    Stroke = Color3.fromRGB(43, 48, 69),
    Text = Color3.fromRGB(242, 243, 250),
    Muted = Color3.fromRGB(143, 149, 171),
    Accent = Color3.fromRGB(164, 135, 255),
    AccentSoft = Color3.fromRGB(72, 58, 117),
    Good = Color3.fromRGB(103, 216, 168),
    Bad = Color3.fromRGB(245, 112, 132),
}

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(parent, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, parent)
end

local function outline(parent, color, transparency)
    return make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function inset(parent, left, right, top, bottom)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

local function textLabel(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color,
        TextSize = size or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }, parent)
end

local function animate(object, duration, properties)
    local motion = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    motion:Play()
    return motion
end

local function getParent()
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

local function listLayout(parent, gap, direction)
    return make("UIListLayout", {
        Padding = UDim.new(0, gap or 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = direction or Enum.FillDirection.Vertical,
    }, parent)
end

local function safeCallback(callback, ...)
    if type(callback) ~= "function" then return end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[Starclipse] Callback error:", err)
    end
end

local function copyTheme(theme)
    local result = {}
    for key, value in pairs(DEFAULT_THEME) do
        result[key] = value
    end
    for key, value in pairs(theme or {}) do
        result[key] = value
    end
    return result
end

function Starclipse.new(options)
    options = options or {}

    local self = setmetatable({}, Starclipse)
    self.Name = options.Name or "Starclipse"
    self.Subtitle = options.Subtitle or "A CONTROL SPACE"
    self.Theme = copyTheme(options.Theme)
    self.Size = options.Size or UDim2.fromOffset(960, 680)
    self.Tabs = {}
    self.Connections = {}
    self.Destroyed = false
    self.ActiveTab = nil
    self.IsMobile = false
    self.Minimized = false

    local gui = make("ScreenGui", {
        Name = "Starclipse_" .. HttpService:GenerateGUID(false):sub(1, 8),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, getParent())
    self.Gui = gui

    local root = make("Frame", {
        Name = "OrbitSurface",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = self.Size,
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Root = root
    round(root, 20)
    outline(root, self.Theme.Stroke, 0.12)

    local rootScale = make("UIScale", { Scale = 1 }, root)
    self.Scale = rootScale

    -- Header / identity band
    local header = make("Frame", {
        Name = "Identity",
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
    }, root)
    self.Header = header
    inset(header, 18, 14, 0, 0)

    local mark = make("Frame", {
        Name = "OrbitMark",
        Position = UDim2.fromOffset(0, 16),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = self.Theme.AccentSoft,
        BorderSizePixel = 0,
    }, header)
    round(mark, 13)
    local ring = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, mark)
    round(ring, 20)
    outline(ring, self.Theme.Accent, 0)
    local core = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(5, 5),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
    }, mark)
    round(core, 5)

    local brand = textLabel(header, self.Name, 14, self.Theme.Text, Enum.Font.GothamBold)
    brand.Position = UDim2.fromOffset(47, 13)
    brand.Size = UDim2.fromOffset(230, 20)
    local subtitle = textLabel(header, self.Subtitle, 9, self.Theme.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(48, 34)
    subtitle.Size = UDim2.fromOffset(250, 15)

    local status = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -92, 0.5, 0),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = self.Theme.Good,
        BorderSizePixel = 0,
    }, header)
    round(status, 8)

    local statusText = textLabel(header, "LIVE", 9, self.Theme.Muted, Enum.Font.GothamBold)
    statusText.AnchorPoint = Vector2.new(1, 0.5)
    statusText.Position = UDim2.new(1, -106, 0.5, 0)
    statusText.Size = UDim2.fromOffset(38, 18)
    statusText.TextXAlignment = Enum.TextXAlignment.Right

    local minimize = make("TextButton", {
        Name = "Minimize",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -48, 0.5, 0),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = self.Theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "—",
        TextColor3 = self.Theme.Text,
        TextSize = 17,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
    }, header)
    round(minimize, 11)

    local close = make("TextButton", {
        Name = "Close",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = self.Theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = self.Theme.Muted,
        TextSize = 20,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
    }, header)
    round(close, 11)

    -- Constellation navigation replaces the old sidebar.
    local constellation = make("Frame", {
        Name = "Constellation",
        Position = UDim2.fromOffset(0, 68),
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
    }, root)
    self.Constellation = constellation
    local constellationPadding = inset(constellation, 18, 18, 8, 8)

    local navCaption = textLabel(constellation, "NAVIGATE", 8, self.Theme.Muted, Enum.Font.GothamBold)
    navCaption.Size = UDim2.new(1, 0, 0, 12)

    local navScroll = make("ScrollingFrame", {
        Name = "OrbitTrack",
        Position = UDim2.fromOffset(0, 17),
        Size = UDim2.new(1, 0, 1, -17),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
    }, constellation)
    self.Nav = navScroll
    local navList = listLayout(navScroll, 8, Enum.FillDirection.Horizontal)
    navList.VerticalAlignment = Enum.VerticalAlignment.Center

    -- Content stage
    local stage = make("Frame", {
        Name = "Stage",
        Position = UDim2.fromOffset(0, 134),
        Size = UDim2.new(1, 0, 1, -134),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, root)
    self.Stage = stage

    local pageHeading = make("Frame", {
        Name = "PageHeading",
        Size = UDim2.new(1, 0, 0, 76),
        BackgroundTransparency = 1,
    }, stage)
    local headingPadding = inset(pageHeading, 22, 22, 12, 0)

    self.PageTitle = textLabel(pageHeading, "Overview", 21, self.Theme.Text, Enum.Font.GothamBold)
    self.PageTitle.Size = UDim2.new(1, 0, 0, 28)
    self.PageDescription = textLabel(pageHeading, "Your space is ready.", 11, self.Theme.Muted)
    self.PageDescription.Position = UDim2.fromOffset(1, 34)
    self.PageDescription.Size = UDim2.new(1, -2, 0, 18)

    local pageHost = make("Frame", {
        Name = "PageHost",
        Position = UDim2.fromOffset(0, 76),
        Size = UDim2.new(1, 0, 1, -76),
        BackgroundTransparency = 1,
    }, stage)
    self.PageHost = pageHost

    -- The minimized state is a branded capsule, not a generic floating icon.
    local capsule = make("TextButton", {
        Name = "StarclipseCapsule",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -18),
        Size = UDim2.fromOffset(210, 48),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 50,
    }, gui)
    self.Capsule = capsule
    round(capsule, 18)
    outline(capsule, self.Theme.Accent, 0.18)
    local capsuleDot = make("Frame", {
        Position = UDim2.fromOffset(15, 20),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 51,
    }, capsule)
    round(capsuleDot, 8)
    local capsuleText = textLabel(capsule, "STARCLIPSE", 10, self.Theme.Text, Enum.Font.GothamBold)
    capsuleText.Position = UDim2.fromOffset(30, 0)
    capsuleText.Size = UDim2.fromOffset(105, 48)
    capsuleText.ZIndex = 51
    local capsuleHint = textLabel(capsule, "OPEN", 9, self.Theme.Accent, Enum.Font.GothamBold)
    capsuleHint.AnchorPoint = Vector2.new(1, 0)
    capsuleHint.Position = UDim2.new(1, -15, 0, 0)
    capsuleHint.Size = UDim2.fromOffset(45, 48)
    capsuleHint.TextXAlignment = Enum.TextXAlignment.Right
    capsuleHint.ZIndex = 51

    local function minimizeWindow()
        if self.Destroyed or self.Minimized then return end
        self.Minimized = true
        root.Visible = false
        capsule.Visible = true
    end

    local function restoreWindow()
        if self.Destroyed or not self.Minimized then return end
        self.Minimized = false
        capsule.Visible = false
        root.Visible = true
    end

    minimize.MouseButton1Click:Connect(minimizeWindow)
    capsule.MouseButton1Click:Connect(restoreWindow)
    close.MouseButton1Click:Connect(function()
        self:Destroy()
    end)

    -- Responsive geometry: full-height phone surface, bounded desktop surface.
    local function updateLayout()
        if self.Destroyed then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        local mobile = viewport.X <= 680
        self.IsMobile = mobile

        if mobile then
            root.Size = UDim2.new(1, -16, 1, -18)
            rootScale.Scale = 1
            header.Size = UDim2.new(1, 0, 0, 62)
            constellation.Position = UDim2.fromOffset(0, 62)
            constellation.Size = UDim2.new(1, 0, 0, 64)
            stage.Position = UDim2.fromOffset(0, 126)
            stage.Size = UDim2.new(1, 0, 1, -126)
            pageHeading.Size = UDim2.new(1, 0, 0, 72)
            pageHost.Position = UDim2.fromOffset(0, 72)
            pageHost.Size = UDim2.new(1, 0, 1, -72)
            headingPadding.PaddingLeft = UDim.new(0, 16)
            headingPadding.PaddingRight = UDim.new(0, 16)
            headingPadding.PaddingTop = UDim.new(0, 10)
            constellationPadding.PaddingLeft = UDim.new(0, 15)
            constellationPadding.PaddingRight = UDim.new(0, 15)
            constellationPadding.PaddingTop = UDim.new(0, 7)
            constellationPadding.PaddingBottom = UDim.new(0, 7)
            for _, tab in ipairs(self.Tabs) do
                tab.PagePadding.PaddingLeft = UDim.new(0, 12)
                tab.PagePadding.PaddingRight = UDim.new(0, 12)
                tab.PagePadding.PaddingBottom = UDim.new(0, 18)
            end
            brand.Size = UDim2.fromOffset(150, 20)
            subtitle.Size = UDim2.fromOffset(150, 15)
            status.Visible = false
            statusText.Visible = false
            capsule.Size = UDim2.fromOffset(math.min(230, viewport.X - 36), 48)
            capsule.Position = UDim2.new(0.5, 0, 1, -14)
        else
            local width = math.min(self.Size.X.Offset, viewport.X - 48)
            local height = math.min(self.Size.Y.Offset, viewport.Y - 48)
            root.Size = self.Size
            rootScale.Scale = math.min(1, (viewport.X - 48) / self.Size.X.Offset, (viewport.Y - 48) / self.Size.Y.Offset)
            header.Size = UDim2.new(1, 0, 0, 68)
            constellation.Position = UDim2.fromOffset(0, 68)
            constellation.Size = UDim2.new(1, 0, 0, 66)
            stage.Position = UDim2.fromOffset(0, 134)
            stage.Size = UDim2.new(1, 0, 1, -134)
            pageHeading.Size = UDim2.new(1, 0, 0, 76)
            pageHost.Position = UDim2.fromOffset(0, 76)
            pageHost.Size = UDim2.new(1, 0, 1, -76)
            headingPadding.PaddingLeft = UDim.new(0, 22)
            headingPadding.PaddingRight = UDim.new(0, 22)
            headingPadding.PaddingTop = UDim.new(0, 12)
            constellationPadding.PaddingLeft = UDim.new(0, 18)
            constellationPadding.PaddingRight = UDim.new(0, 18)
            constellationPadding.PaddingTop = UDim.new(0, 8)
            constellationPadding.PaddingBottom = UDim.new(0, 8)
            for _, tab in ipairs(self.Tabs) do
                tab.PagePadding.PaddingLeft = UDim.new(0, 18)
                tab.PagePadding.PaddingRight = UDim.new(0, 18)
                tab.PagePadding.PaddingBottom = UDim.new(0, 22)
            end
            brand.Size = UDim2.fromOffset(230, 20)
            subtitle.Size = UDim2.fromOffset(250, 15)
            status.Visible = true
            statusText.Visible = true
            capsule.Size = UDim2.fromOffset(210, 48)
            capsule.Position = UDim2.new(0.5, 0, 1, -18)
        end
    end

    table.insert(self.Connections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or self.Destroyed then return end
        if input.KeyCode == (options.ToggleKey or Enum.KeyCode.RightShift) then
            if self.Minimized then restoreWindow() else minimizeWindow() end
        end
    end))

    if workspace.CurrentCamera then
        table.insert(self.Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout))
    end
    table.insert(self.Connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        local camera = workspace.CurrentCamera
        if camera then
            table.insert(self.Connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout))
            updateLayout()
        end
    end))

    updateLayout()
    return self
end

function Starclipse:_selectTab(tab)
    if self.ActiveTab == tab then return end
    self.ActiveTab = tab

    for _, item in ipairs(self.Tabs) do
        local active = item == tab
        animate(item.NavButton, 0.16, {
            BackgroundColor3 = active and self.Theme.AccentSoft or self.Theme.SurfaceRaised,
        })
        item.NavDot.BackgroundColor3 = active and self.Theme.Accent or self.Theme.Muted
        item.NavDot.Size = active and UDim2.fromOffset(6, 6) or UDim2.fromOffset(4, 4)
        item.NavText.TextColor3 = active and self.Theme.Text or self.Theme.Muted
        item.Page.Visible = active
    end

    self.PageTitle.Text = tab.Title
    self.PageDescription.Text = tab.Description
end

function Starclipse:AddTab(options)
    options = options or {}
    local index = #self.Tabs + 1
    local tab = setmetatable({
        Window = self,
        Title = options.Title or ("Space " .. tostring(index)),
        Description = options.Description or "A focused space for your controls.",
        Sections = {},
    }, {
        __index = function(_, key)
            if key == "AddSection" then
                return Starclipse.AddSection
            end
        end,
    })

    local navButton = make("TextButton", {
        Name = "Node_" .. tostring(index),
        Size = UDim2.fromOffset(142, 44),
        BackgroundColor3 = self.Theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index,
    }, self.Nav)
    round(navButton, 12)
    tab.NavButton = navButton

    local dot = make("Frame", {
        Position = UDim2.fromOffset(12, 14),
        Size = UDim2.fromOffset(4, 4),
        BackgroundColor3 = self.Theme.Muted,
        BorderSizePixel = 0,
    }, navButton)
    round(dot, 6)
    tab.NavDot = dot

    local navText = textLabel(navButton, tab.Title, 10, self.Theme.Muted, Enum.Font.GothamSemibold)
    navText.Position = UDim2.fromOffset(23, 0)
    navText.Size = UDim2.new(1, -30, 1, 0)
    tab.NavText = navText

    local page = make("ScrollingFrame", {
        Name = "Space_" .. tostring(index),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.PageHost)
    local pagePadding = inset(page, self.IsMobile and 12 or 18, self.IsMobile and 12 or 18, 2, self.IsMobile and 18 or 22)
    tab.PagePadding = pagePadding
    listLayout(page, 12)
    tab.Page = page

    navButton.MouseButton1Click:Connect(function()
        self:_selectTab(tab)
    end)
    navButton.MouseEnter:Connect(function()
        if self.ActiveTab ~= tab then
            animate(navButton, 0.12, { BackgroundColor3 = self.Theme.SurfaceHover })
        end
    end)
    navButton.MouseLeave:Connect(function()
        if self.ActiveTab ~= tab then
            animate(navButton, 0.12, { BackgroundColor3 = self.Theme.SurfaceRaised })
        end
    end)

    table.insert(self.Tabs, tab)
    if index == 1 then self:_selectTab(tab) end
    return tab
end

function Starclipse:AddSection(options)
    options = options or {}
    local section = setmetatable({
        Tab = self,
        Items = {},
    }, {
        __index = function(_, key)
            return Starclipse.SectionMethods[key]
        end,
    })

    local theme = self.Window.Theme
    local wrap = make("Frame", {
        Name = "Panel",
        Size = UDim2.new(1, 0, 0, 48),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, self.Page)
    round(wrap, 15)
    outline(wrap, theme.Stroke, 0.42)
    inset(wrap, 12, 12, 12, 12)
    listLayout(wrap, 9)

    local heading = textLabel(wrap, options.Title or "Panel", 12, theme.Text, Enum.Font.GothamBold)
    heading.Size = UDim2.new(1, 0, 0, 20)

    if options.Description then
        local description = textLabel(wrap, options.Description, 10, theme.Muted)
        description.Size = UDim2.new(1, 0, 0, 17)
    end

    section.Container = wrap
    table.insert(self.Sections, section)
    return section
end

local SectionMethods = {}
Starclipse.SectionMethods = SectionMethods

local function createControlRow(section, titleText, descriptionText, height)
    local theme = section.Tab.Window.Theme
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, height or (descriptionText and 64 or 52)),
        BackgroundColor3 = theme.SurfaceRaised,
        BorderSizePixel = 0,
    }, section.Container)
    round(row, 11)

    local title = textLabel(row, titleText or "Control", 11, theme.Text, Enum.Font.GothamMedium)
    title.Position = UDim2.fromOffset(12, descriptionText and 8 or 0)
    title.Size = UDim2.new(1, -150, 0, 20)

    if descriptionText then
        local description = textLabel(row, descriptionText, 9, theme.Muted)
        description.Position = UDim2.fromOffset(12, 30)
        description.Size = UDim2.new(1, -150, 0, 17)
    end

    return row
end

function SectionMethods:Button(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local row = createControlRow(self, options.Title or "Action", options.Description, options.Description and 64 or 52)

    local action = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -9, 0.5, 0),
        Size = UDim2.fromOffset(92, 44),
        BackgroundColor3 = theme.AccentSoft,
        BorderSizePixel = 0,
        Text = options.ButtonText or "Run",
        TextColor3 = theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, row)
    round(action, 10)
    action.MouseButton1Click:Connect(function()
        safeCallback(options.Callback)
    end)
    action.MouseEnter:Connect(function()
        animate(action, 0.12, { BackgroundColor3 = theme.Accent })
    end)
    action.MouseLeave:Connect(function()
        animate(action, 0.12, { BackgroundColor3 = theme.AccentSoft })
    end)
    return row
end

function SectionMethods:Toggle(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local row = createControlRow(self, options.Title or "Toggle", options.Description, options.Description and 64 or 52)

    local track = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(52, 44),
        BackgroundColor3 = theme.Stroke,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    round(track, 16)

    local knob = make("Frame", {
        Position = UDim2.fromOffset(4, 12),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = theme.Text,
        BorderSizePixel = 0,
    }, track)
    round(knob, 12)

    local value = options.Default == true
    local function render()
        animate(track, 0.14, { BackgroundColor3 = value and theme.Accent or theme.Stroke })
        animate(knob, 0.14, {
            Position = value and UDim2.fromOffset(28, 12) or UDim2.fromOffset(4, 12),
        })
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

    local value = math.clamp(tonumber(options.Default) or minimum, minimum, maximum)
    local row = createControlRow(self, options.Title or "Slider", options.Description, 76)

    local valueText = textLabel(row, tostring(value), 10, theme.Accent, Enum.Font.GothamBold)
    valueText.AnchorPoint = Vector2.new(1, 0)
    valueText.Position = UDim2.new(1, -12, 0, 7)
    valueText.Size = UDim2.fromOffset(72, 18)
    valueText.TextXAlignment = Enum.TextXAlignment.Right

    local bar = make("TextButton", {
        Position = UDim2.new(0, 12, 1, -30),
        Size = UDim2.new(1, -24, 0, 24),
        BackgroundColor3 = theme.Stroke,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    round(bar, 6)

    local fill = make("Frame", {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 0, 8),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
    }, bar)
    round(fill, 6)

    local dragging = false
    local function setValue(nextValue, invoke)
        local step = tonumber(options.Step) or 1
        local raw = math.clamp(tonumber(nextValue) or minimum, minimum, maximum)
        value = math.clamp(minimum + math.floor((raw - minimum) / step + 0.5) * step, minimum, maximum)
        value = math.floor(value * 1000 + 0.5) / 1000
        fill.Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 0, 8)
        valueText.Text = tostring(value)
        if invoke then safeCallback(options.Callback, value) end
    end

    local function fromX(x)
        if bar.AbsoluteSize.X <= 0 then return end
        local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        setValue(minimum + (maximum - minimum) * ratio, true)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(input.Position.X)
        end
    end)

    table.insert(self.Tab.Window.Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromX(input.Position.X)
        end
    end))

    table.insert(self.Tab.Window.Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    return {
        Get = function() return value end,
        Set = function(nextValue) setValue(nextValue, false) end,
    }
end

function SectionMethods:Input(options)
    options = options or {}
    local theme = self.Tab.Window.Theme
    local row = createControlRow(self, options.Title or "Input", options.Description, 68)

    local field = make("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0.48, 0, 0, 44),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "Enter value",
        PlaceholderColor3 = theme.Muted,
        Text = options.Default or "",
        TextColor3 = theme.Text,
        TextSize = 11,
        Font = Enum.Font.Gotham,
    }, row)
    round(field, 9)
    inset(field, 10, 10, 0, 0)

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
    local row = createControlRow(self, options.Title or "Dropdown", options.Description, 60)

    local trigger = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0.5, 0, 0, 44),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        Text = tostring(selected) .. "   ˅",
        TextColor3 = theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
    }, row)
    round(trigger, 9)

    local menu = make("Frame", {
        Name = "Choices",
        Visible = false,
        Position = UDim2.new(0, 0, 1, 5),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, trigger)
    round(menu, 10)
    outline(menu, theme.Stroke, 0)
    inset(menu, 5, 5, 5, 5)
    listLayout(menu, 3)

    local function choose(value)
        selected = value
        trigger.Text = tostring(selected) .. "   ˅"
        menu.Visible = false
        safeCallback(options.Callback, selected)
    end

    for index, value in ipairs(values) do
        local choice = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = theme.Surface,
            BorderSizePixel = 0,
            Text = tostring(value),
            TextColor3 = theme.Text,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            LayoutOrder = index,
            ZIndex = 21,
        }, menu)
        round(choice, 7)
        inset(choice, 10, 8, 0, 0)
        choice.MouseButton1Click:Connect(function()
            choose(value)
        end)
        choice.MouseEnter:Connect(function()
            animate(choice, 0.1, { BackgroundColor3 = theme.SurfaceHover })
        end)
        choice.MouseLeave:Connect(function()
            animate(choice, 0.1, { BackgroundColor3 = theme.Surface })
        end)
    end

    trigger.MouseButton1Click:Connect(function()
        menu.Visible = not menu.Visible
    end)

    return {
        Get = function() return selected end,
        Set = function(nextValue)
            selected = nextValue
            trigger.Text = tostring(selected) .. "   ˅"
        end,
    }
end

function Starclipse:Notify(options)
    options = options or {}
    local theme = self.Theme

    if not self.ToastLayer then
        self.ToastLayer = make("Frame", {
            Name = "Signals",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -14, 0, 14),
            Size = UDim2.fromOffset(290, 260),
            BackgroundTransparency = 1,
            ZIndex = 70,
        }, self.Gui)
        listLayout(self.ToastLayer, 8)
    end

    local toast = make("Frame", {
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = theme.SurfaceRaised,
        BorderSizePixel = 0,
        ZIndex = 71,
    }, self.ToastLayer)
    round(toast, 12)
    outline(toast, theme.Stroke, 0.12)

    local signal = make("Frame", {
        Position = UDim2.fromOffset(0, 11),
        Size = UDim2.new(0, 3, 1, -22),
        BackgroundColor3 = options.Color or theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 72,
    }, toast)
    round(signal, 3)

    local title = textLabel(toast, options.Title or "Starclipse", 11, theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(14, 9)
    title.Size = UDim2.new(1, -24, 0, 20)
    title.ZIndex = 72

    local message = textLabel(toast, options.Content or "Signal received.", 10, theme.Muted)
    message.Position = UDim2.fromOffset(14, 31)
    message.Size = UDim2.new(1, -24, 0, 26)
    message.TextWrapped = true
    message.ZIndex = 72

    toast.BackgroundTransparency = 1
    animate(toast, 0.18, { BackgroundTransparency = 0 })
    task.delay(tonumber(options.Duration) or 3, function()
        if toast and toast.Parent then
            animate(toast, 0.16, { BackgroundTransparency = 1 })
            task.delay(0.18, function()
                if toast and toast.Parent then toast:Destroy() end
            end)
        end
    end)
end

function Starclipse:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true

    for _, connection in ipairs(self.Connections) do
        pcall(function()
            connection:Disconnect()
        end)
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
