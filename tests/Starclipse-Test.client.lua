local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/JustUser-ALT/Starclipse-Library/main/Starclipse.lua?cache=" .. tostring(os.clock())))()
local Starclipse = WindUI.Starclipse

local AccentColor = "Primary"
local AccentForegroundColor = "PrimaryForeground"

local ScriptImage = "https://i.imgur.com/kd65fBV.jpeg"

local UseKeySystem = false

if UseKeySystem then
    local KeyAccepted = false

    local KeySystem = WindUI:KeySystem({
        Title = "Starclipse",
        Author = "Starclipse Library",
        Body = "Enter the key to open the hub. The key for this example is: starclipse",
        Image = ScriptImage,
        Icon = "solar:bolt-bold",
        IconColor = AccentColor,
        ButtonAccentColor = AccentColor,
        ButtonTitleColor = AccentForegroundColor,
        GetKey = "https://example.com",
        SuccessTitle = "Key accepted",
        Sound = true,

        Thumbnail = {
            Enabled = true,
            Image = ScriptImage,
        },

        OnKey = function(key)
            KeyAccepted = key == "starclipse"
            return KeyAccepted
        end,
    })

    repeat task.wait() until KeyAccepted or KeySystem.Closed

    if not KeyAccepted then
        return
    end
end

local CloseGui = Instance.new("ScreenGui")
CloseGui.Name = "StarclipseCloseControl"
CloseGui.ResetOnSpawn = false
CloseGui.IgnoreGuiInset = false
CloseGui.DisplayOrder = 10000

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseHub"
CloseButton.AnchorPoint = Vector2.new(1, 0)
CloseButton.Position = UDim2.new(1, -12, 0, 72)
CloseButton.Size = UDim2.fromOffset(38, 38)
CloseButton.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
CloseButton.BackgroundTransparency = 0.08
CloseButton.BorderSizePixel = 0
CloseButton.Text = "×"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 28
CloseButton.Font = Enum.Font.GothamMedium
CloseButton.AutoButtonColor = true
CloseButton.Parent = CloseGui

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1, 0)
CloseCorner.Parent = CloseButton

local CloseStroke = Instance.new("UIStroke")
CloseStroke.Color = Color3.fromRGB(110, 110, 125)
CloseStroke.Transparency = 0.35
CloseStroke.Thickness = 1
CloseStroke.Parent = CloseButton

CloseGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

local function CloseStarclipse()
    if Window.ActiveTour and Window.ActiveTour.End then
        Window.ActiveTour:End()
    end
    if Window.Flash and Window.Flash.Parent then
        Window.Flash:Destroy()
    end
    if Window.DockFrame and Window.DockFrame.Parent then
        Window.DockFrame:Destroy()
    end
    if Window.Holder and Window.Holder.Parent then
        Window.Holder:Destroy()
    end
    if CloseGui and CloseGui.Parent then
        CloseGui:Destroy()
    end
end

CloseButton.Activated:Connect(CloseStarclipse)

local Window = WindUI:Window({
    Title = "Starclipse",
    Image = ScriptImage,
    Icon = "solar:moon-stars-bold",
    IconColor = AccentColor,
    AccentColor = AccentColor,
    AccentForegroundColor = AccentForegroundColor,

    IsRefraction = true,

    SidebarOnlyIcon = false,

    Dock = 2,

    Tour = false,

    Config = {
        Path = "StarclipseLibrary",
        AutoSave = true,
        AutoLoad = true,
    },

    User = {
        Enabled = true,
        Anonymous = false,
    },
})

Window:SetProfile({
    Description = "Starclipse Library feature test.",

    Key = {
        Title = "Key",
        Content = "18h left",
        Value = 18,
        Min = 0,
        Max = 24,
    },
})

local function AddTab(title, description, icon, badge)
    return Window:Tab({
        Title = title,
        Description = description,
        Icon = icon,
        IconColor = AccentColor,
        SelectedIconColor = AccentColor,
        Badge = badge,
    })
end

local function AddBox(tab, title)
    local box = tab:Group({
        Box = true,
        BoxBorder = true,
    })

    if title then
        box:Label({
            Text = title,
            Weight = "Medium",
            TextColor = "SecondaryForeground",
            IsPadding = true,
        })
    end

    return box
end

local function Notify(title, content, icon)
    WindUI:Notification({
        Title = title,
        Content = content,
        Icon = icon or "solar:bolt-bold",
        IconColor = AccentColor,
        Duration = 4,
    })
end

local Main = AddTab("Main", "Welcome page, Discord and Card.", "solar:home-2-bold")
local Inputs = AddTab("Inputs", "Switch, Slider, Dropdown and more.", "solar:slider-vertical-bold")
local Buttons = AddTab("Buttons", "Button, Dialog and Notification.", "solar:cursor-bold")
local Layout = AddTab("Layout", "Label, HStack, Group, Accordion and more.", "solar:widget-5-bold")
local Status = AddTab("Status", "Banner, Stat, Progress and Console.", "solar:shield-warning-bold")
local Data = AddTab("Data", "Graph and Table.", "solar:chart-bold-duotone", "New")
local Settings = AddTab("Settings", "Favorites, presets, keys and themes.", "solar:settings-bold")
local Premium = AddTab("Premium", "Lock with a key.", "solar:lock-bold", "Pro")

local TwoColumnOk, TwoColumnError = pcall(function()
    local TwoColumnRow, TwoColumnElements = Starclipse.Layout.CreateColumns(Layout, 2, {
        Gap = 10,
        Columns = {
            {
                Title = "Movement",
                Elements = {
                    {
                        Type = "Paragraph",
                        Properties = {
                            Title = "Character movement",
                            Content = "Movement options and speed controls.",
                            Icon = "solar:running-bold",
                        },
                    },
                    {
                        Type = "Switch",
                        Properties = {
                            Title = "Auto Run",
                            Content = "Enable automatic running.",
                            Value = false,
                            OnSwitch = function(value)
                                print("Auto Run:", value)
                            end,
                        },
                    },
                },
            },
            {
                Title = "Combat",
                Elements = {
                    {
                        Type = "Paragraph",
                        Properties = {
                            Title = "Combat settings",
                            Content = "Combat-related actions and options.",
                            Icon = "solar:shield-bold",
                        },
                    },
                    {
                        Type = "Button",
                        Properties = {
                            Title = "Test Action",
                            Content = "Run a sample action.",
                            OnClick = function()
                                Notify("Combat", "The action was triggered.")
                            end,
                        },
                    },
                },
            },
        },
    })
end)

local ThreeColumnOk, ThreeColumnError = pcall(function()
    
    
    local ThreeColumnRow, ThreeColumnElements = Starclipse.Layout.CreateColumns(Layout, 3, {
        Gap = 8,
        Columns = {
            {
                Title = "Player",
                Elements = {
                    {
                        Type = "Paragraph",
                        Properties = {
                            Title = "Player options",
                            Content = "Character settings.",
                            Icon = "solar:user-bold",
                        },
                    },
                    {
                        Type = "Switch",
                        Properties = {
                            Title = "Enabled",
                            Value = false,
                            OnSwitch = function(value)
                                print("Player enabled:", value)
                            end,
                        },
                    },
                },
            },
            {
                Title = "World",
                Elements = {
                    {
                        Type = "Paragraph",
                        Properties = {
                            Title = "World options",
                            Content = "Environment settings.",
                            Icon = "solar:planet-bold",
                        },
                    },
                    {
                        Type = "Button",
                        Properties = {
                            Title = "Refresh",
                            OnClick = function()
                                Notify("World", "World options refreshed.")
                            end,
                        },
                    },
                },
            },
            {
                Title = "Utility",
                Elements = {
                    {
                        Type = "Paragraph",
                        Properties = {
                            Title = "Utility tools",
                            Content = "Small helper controls.",
                            Icon = "solar:widget-5-bold",
                        },
                    },
                    {
                        Type = "Slider",
                        Properties = {
                            Title = "Amount",
                            Value = 50,
                            Min = 0,
                            Max = 100,
                            Step = 1,
                            OnChange = function(value)
                                print("Utility amount:", value)
                            end,
                        },
                    },
                },
            },
        },
    })
end)

if not TwoColumnOk or not ThreeColumnOk then
    local Errors = {}
    if not TwoColumnOk then
        table.insert(Errors, "2-column layout: " .. tostring(TwoColumnError))
    end
    if not ThreeColumnOk then
        table.insert(Errors, "3-column layout: " .. tostring(ThreeColumnError))
    end
    Notify("Layout initialization failed", table.concat(Errors, "\n"), "solar:danger-triangle-bold")
end


local StarclipsePanel = Starclipse.Status.CreatePanel(Status, {
    Title = "Starclipse Status",
    Progress = {
        Title = "Farming coins",
        Content = "65% completed",
        Value = 65,
        Min = 0,
        Max = 100,
        AccentColor = AccentColor,
    },
    Ring = {
        Title = "Cooldown",
        Content = "Circular progress",
        Value = 75,
    },
    Timer = {
        Title = "Session timer",
        Compact = true,
        CountUp = true,
    },
    Steps = {
        Title = "Automation steps",
        Steps = { "Connecting", "Farming", "Complete" },
    },
})

local Welcome = AddBox(Main)

Welcome:Paragraph({
    Title = "Welcome to Starclipse",
    Content = "Every description tells you which option is used.",
    Icon = "solar:widget-5-bold",
    IconColor = AccentColor,
})

Welcome:Switch({
    Title = "Auto Farm",
    Content = 'This is a Switch that saves. Uses Flag = "AutoFarm"',
    Value = false,
    Flag = "AutoFarm",
    EnabledAccentColor = AccentColor,
    EnabledIconColor = AccentForegroundColor,

    OnSwitch = function(value)
        print("Auto Farm:", value)
    end,
})

Welcome:Slider({
    Title = "Walk Speed",
    Content = "This is without a tooltip. No IsTooltip",
    Value = 16,
    Min = 16,
    Max = 200,
    Step = 1,
    Flag = "WalkSpeed",
    AccentColor = AccentColor,

    OnChange = function(value)
        print("Walk Speed:", value)
    end,
})

Welcome:Button({
    Title = "Pick favorites",
    Content = "This opens the favorites. Uses Window:OpenFavorites(Main)",
    Icon = "solar:star-bold",
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        Window:OpenFavorites(Main)
    end,
})

Main:Discord({
    Invite = "https://discord.gg/roblox",
    Banner = ScriptImage,
    ButtonTitle = "Join server",
})

Main:Card({
    Title = "Shiny Card",
    Content = "This is the shiny version. Uses Shiny = true",
    Image = ScriptImage,
    Icon = "solar:bolt-bold",
    Badge = "NEW",
    Tags = { "Badge", "Tags" },
    ButtonTitle = "Start",
    Shiny = true,
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        Notify("Shiny Card", "You pressed it.")
    end,
})

Main:Card({
    Title = "Normal Card",
    Content = "This is without Shiny = true",
    Image = ScriptImage,
    Icon = "solar:bolt-bold",
    ButtonTitle = "Start",
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        Notify("Normal Card", "You pressed it.")
    end,
})

local CloseCard
CloseCard = Main:Card({
    Title = "Icon Button Card",
    Content = 'This has a round button. Uses ButtonIcon = "lucide:x"',
    Image = ScriptImage,
    ButtonIcon = "lucide:x",
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        Notify("Icon Button Card", "You pressed the card.")
    end,

    OnButton = function()
        CloseCard:SetVisible(false)
        Notify("Icon Button Card", "You pressed X, the card is hidden.")
    end,
})

Main:Card({
    Title = "Arrow Button Card",
    Content = 'Uses ButtonIcon = "lucide:chevron-right"',
    Image = ScriptImage,
    ButtonIcon = "lucide:chevron-right",
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        Notify("Arrow Button Card", "You pressed the card.")
    end,

    OnButton = function()
        Notify("Arrow Button Card", "You pressed >.")
    end,
})

Main:Card({
    Title = "Many Buttons",
    Content = "Uses Buttons = { ... }",
    Image = ScriptImage,
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    Buttons = {
        {
            Icon = "lucide:x",
            Color = "Red",
            OnClick = function()
                Notify("Many Buttons", "You pressed X.")
            end,
        },
        {
            Icon = "lucide:copy",
            OnClick = function()
                Notify("Many Buttons", "You pressed copy.")
            end,
        },
        {
            Title = "Start",
            OnClick = function()
                Notify("Many Buttons", "You pressed Start.")
            end,
        },
    },
})

local Cards = Main:HStack({})

Cards:Card({
    Title = "Arrow",
    Content = "Without ButtonTitle",
    Image = ScriptImage,
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        Notify("Arrow", "You pressed it.")
    end,
})

local LockedCard
LockedCard = Cards:Card({
    Title = "Locked",
    Content = "Uses Locked = true",
    Image = ScriptImage,
    Icon = "solar:crown-bold",
    Locked = true,
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnLocked = function()
        task.wait(0.4)
        LockedCard:SetLocked(false):SetContent("Uses SetLocked(false)")
    end,
})

local Picture = AddBox(Main, "This is an Image. Uses Preview = true")

Picture:Image({
    Image = ScriptImage,
    AspectRatio = 16 / 9,
    ScaleType = "Crop",
    Preview = true,
})

local Toggles = AddBox(Inputs, "On and off")

Toggles:Switch({
    Title = "Switch",
    Content = "This is a Switch that starts on. Uses Value = true",
    Value = true,
    EnabledAccentColor = AccentColor,
    EnabledIconColor = AccentForegroundColor,

    OnSwitch = function(value)
        print("Switch:", value)
    end,
})

Toggles:Checkbox({
    Title = "Checkbox",
    Content = "This is a Checkbox that starts off. Uses Value = false",
    Value = false,
    Flag = "Checkbox",
    EnabledAccentColor = AccentColor,
    EnabledIconColor = AccentForegroundColor,

    OnCheckbox = function(value)
        print("Checkbox:", value)
    end,
})

local Numbers = AddBox(Inputs, "Numbers")

Numbers:Slider({
    Title = "Tooltip Slider",
    Content = "This is with a tooltip. Uses IsTooltip = true",
    Value = 50,
    Min = 0,
    Max = 100,
    Step = 1,
    AccentColor = AccentColor,
    IsTooltip = true,

    OnChange = function(value)
        print("Slider:", value)
    end,
})

Numbers:Slider({
    Title = "Normal Slider",
    Content = "This is without IsTooltip = true",
    Value = 50,
    Min = 0,
    Max = 100,
    Step = 1,
    AccentColor = AccentColor,

    OnChange = function(value)
        print("Normal Slider:", value)
    end,
})

Numbers:Slider({
    Title = "Step Slider",
    Content = "This moves by 10. Uses Step = 10",
    Value = 50,
    Min = 0,
    Max = 100,
    Step = 10,
    AccentColor = AccentColor,

    OnChange = function(value)
        print("Step Slider:", value)
    end,
})

Numbers:RangeSlider({
    Title = "Range Slider",
    Content = "This has two handles. Uses Value = { 10, 60 }",
    Min = 1,
    Max = 100,
    Value = { 10, 60 },
    Flag = "EnemyLevel",

    OnChange = function(low, high)
        print("Range:", low, high)
    end,
})

Numbers:Stepper({
    Title = "Stepper",
    Content = "This has - and + buttons. Hold to keep going. Uses Step = 1",
    Value = 5,
    Min = 0,
    Max = 50,
    Step = 1,
    Flag = "Stepper",

    OnChange = function(value)
        print("Stepper:", value)
    end,
})

local Writing = AddBox(Inputs, "Text, key and color")

Writing:Input({
    Title = "Input",
    Content = 'This is a text box. Uses Placeholder = "Player name"',
    Placeholder = "Player name",
    Value = "",
    Flag = "PlayerName",

    OnChange = function(text)
        print("Input:", text)
    end,
})

Writing:Keybind({
    Title = "Keybind",
    Content = "This is a key. Uses KeyCode = Enum.KeyCode.G",
    KeyCode = Enum.KeyCode.G,
    CanToggled = true,
    Flag = "ExampleKey",

    OnKeyCode = function(key)
        print("Key pressed:", key.Name)
    end,
})

Writing:Colorpicker({
    Title = "Color Picker",
    Content = "This is with transparency. Uses IsTransparent = true",
    Color = Color3.fromRGB(0, 230, 200),
    IsTransparent = true,
    Flag = "EspColor",

    OnChange = function(color, transparency)
        print("Color:", color, transparency)
    end,
})

local Lists = AddBox(Inputs, "Lists")

Lists:Dropdown({
    Title = "Dropdown",
    Content = 'This picks one. Uses Selected = "Sword"',
    Options = { "Sword", "Bow", "Staff" },
    Selected = "Sword",
    AllowNone = false,
    Flag = "Weapon",

    OnChange = function(value)
        print("Dropdown:", value)
    end,
})

Lists:Dropdown({
    Title = "Multi Dropdown",
    Content = "This picks many. Uses IsMulti = true",
    Options = { "Coins", "Gems", "Chests" },
    Selected = { "Coins" },
    IsMulti = true,
    AllowNone = true,

    OnChange = function(list)
        print("Multi Dropdown:", table.concat(list, ", "))
    end,
})

Lists:Dropdown({
    Title = "Search Dropdown",
    Content = "This has a search bar in the list. Uses IsSearchBar = true",
    Options = { "Katana", "Dagger", "Spear", "Hammer", "Scythe", "Crossbow", "Wand", "Shield", "Axe", "Trident" },
    Selected = "Katana",
    AllowNone = false,
    IsSearchBar = true,
    Flag = "SearchWeapon",

    OnChange = function(value)
        print("Search Dropdown:", value)
    end,
})

Lists:Segmented({
    Title = "Segmented",
    Content = "This is a row of choices. Uses Options = { ... }",
    Options = { "Safe", "Normal", "Fast" },
    Value = "Normal",
    Flag = "FarmMode",

    OnChange = function(value)
        print("Segmented:", value)
    end,
})

Lists:Radio({
    Title = "Radio",
    Content = 'This is a list with one choice. Uses Value = "Nearest"',
    Options = {
        { Title = "Nearest", Content = "Closest enemy first" },
        { Title = "Lowest HP", Content = "Finish weak enemies first" },
        { Title = "Boss only" },
    },
    Value = "Nearest",
    Flag = "TargetMode",

    OnChange = function(value)
        print("Radio:", value)
    end,
})

Lists:Chips({
    Title = "Chips",
    Content = 'This is many small choices. Uses Value = { "Coins", "Gems" }',
    Options = { "Coins", "Gems", "Chests", "Fruits", "Weapons", "Keys" },
    Value = { "Coins", "Gems" },
    Flag = "Collect",

    OnChange = function(list)
        print("Chips:", table.concat(list, ", "))
    end,
})

local Press = AddBox(Buttons, "Buttons")

Press:Button({
    Title = "Badge Button",
    Content = 'This is with a badge. Uses Badge = "Beta"',
    Icon = "solar:cursor-bold",
    Badge = "Beta",

    OnClick = function()
        Notify("Button", "You pressed it.")
    end,
})

Press:Button({
    Title = "Color Button",
    Content = "This is with a color. Uses AccentColor",
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        Notify("Color Button", "You pressed it.")
    end,
})

Press:ButtonGroup({
    Title = "Button Group",
    Content = "This is two buttons. Uses Actions = { ... }",
    Actions = {
        {
            Title = "Yes",
            AccentColor = AccentColor,
            TitleColor = AccentForegroundColor,
            OnClick = function()
                print("Yes")
            end,
        },
        {
            Title = "No",
            AccentColor = AccentColor,
            TitleColor = AccentForegroundColor,
            OnClick = function()
                print("No")
            end,
        },
    },
})

Press:HoldButton({
    Title = "Hold Button",
    Content = "This must be held. Uses Duration = 1.2",
    ButtonTitle = "Hold",
    Duration = 1.2,

    OnClick = function()
        Notify("Hold Button", "Confirmed.")
    end,
})

Press:HoldMenu({
    Title = "Hold Menu",
    Content = "This opens a menu when held. Uses Options = { ... }",
    Options = {
        {
            Title = "Copy name",
            Icon = "lucide:copy",
            OnClick = function()
                print("Copy name")
            end,
        },
        {
            Title = "Delete",
            Icon = "solar:close-circle-bold",
            Color = "Red",
            OnClick = function()
                print("Delete")
            end,
        },
    },
})

local Messages = AddBox(Buttons, "Messages")

Messages:Button({
    Title = "Starclipse Island Widgets",
    Content = "Shows an island alert, progress pill and notification.",
    Icon = "solar:moon-stars-bold",
    OnClick = function()
        Starclipse.Notifications.Alert({
            Title = "Starclipse",
            Content = "Status updated",
            Icon = "solar:moon-stars-bold",
            IconColor = AccentColor,
            Duration = 4,
        })

        Starclipse.Notifications.Send({
            Title = "Starclipse Library",
            Content = "Notification API is active.",
            Icon = "solar:bell-bold",
            IconColor = AccentColor,
            Duration = 4,
        })

        local IslandProgress = Starclipse.Notifications.Progress({
            Title = "Farming coins",
            Icon = "solar:bolt-bold",
            Color = AccentColor,
        })

        if IslandProgress then
            task.spawn(function()
                for value = 5, 100, 5 do
                    task.wait(0.1)
                    IslandProgress:Set(value)
                end
            end)
        end
    end,
})

Messages:Button({
    Title = "Open History via Module",
    Content = "Opens the notification history panel.",
    Icon = "solar:history-bold",
    OnClick = function()
        Starclipse.Notifications.OpenHistory()
    end,
})

Messages:Button({
    Title = "Clear History via Module",
    Content = "Clears stored notification history.",
    Icon = "solar:trash-bin-trash-bold",
    OnClick = function()
        Starclipse.Notifications.ClearHistory()
    end,
})

Messages:Button({
    Title = "Notification Limit",
    Content = "Sets the notification history limit.",
    Icon = "solar:settings-bold",
    OnClick = function()
        Starclipse.Notifications.SetStyle("Island")
        Starclipse.Notifications.SetLimit(8)
        print("Notification history limit:", #Starclipse.Notifications.GetHistory())
    end,
})

Messages:Button({
    Title = "Notification",
    Content = "This goes away by itself. Uses Duration = 4",
    Icon = "solar:bell-bold",

    OnClick = function()
        Notify("Starclipse", "Notification test.")
    end,
})

Messages:Button({
    Title = "Notification with buttons",
    Content = "This waits for an answer. Uses OnProceed and OnCancel",
    OnClick = function()
        WindUI:Notification({
            Title = "Teleport to the boss?",
            Content = "You will leave this area.",
            Icon = "solar:bolt-bold",
            IconColor = AccentColor,
            AccentColor = AccentColor,
            AccentForegroundColor = AccentForegroundColor,
            ProceedTitle = "Proceed",
            CancelTitle = "Cancel",

            OnProceed = function()
                Notify("Teleport", "You pressed Proceed.")
            end,

            OnCancel = function()
                Notify("Teleport", "You pressed Cancel.")
            end,
        })
    end,
})

Messages:Button({
    Title = "Notification bounce icon",
    Content = 'This has a moving icon. Uses IconAnimation = "bounce"',
    Icon = "solar:bell-bold",

    OnClick = function()
        WindUI:Notification({
            Title = "Bounce",
            Content = 'Try "pulse", "wiggle", "spin" or false.',
            Icon = "solar:bolt-bold",
            IconColor = AccentColor,
            IconAnimation = "bounce",
            Duration = 6,
        })
    end,
})

Messages:Button({
    Title = "Notification queue (7)",
    Content = "This sends 7 in a row. They wait in line.",
    Icon = "solar:bell-bold",

    OnClick = function()
        for number = 1, 7 do
            Notify("Notification " .. number, "Shown in order.")
        end
    end,
})

Messages:Button({
    Title = "Island alert",
    Content = "This shows in the island. Uses WindUI:Alert({ ... })",
    Icon = "solar:bell-bing-bold",

    OnClick = function()
        WindUI:Alert({
            Title = "Boss",
            Content = "Spawned",
            Icon = "solar:bolt-bold",
            IconColor = AccentColor,
            Duration = 3,
        })
    end,
})

Messages:Button({
    Title = "Notification history",
    Content = "This opens the list. You can also tap the bell in the island.",
    Icon = "solar:history-bold",

    OnClick = function()
        WindUI:OpenHistory()
    end,
})

Messages:Button({
    Title = "Dialog",
    Content = "This asks a question. Uses Window:Dialog({ ... })",
    Icon = "solar:info-circle-bold",

    OnClick = function()
        Window:Dialog({
            Title = "Reset everything?",
            Content = "This is only a test.",
            Icon = "solar:info-circle-bold",
            Actions = {
                {
                    Title = "Cancel",
                    OnClick = function(dialog)
                        dialog:Close()
                    end,
                },
                {
                    Title = "Reset",
                    AccentColor = AccentColor,
                    TitleColor = AccentForegroundColor,
                    OnClick = function(dialog)
                        dialog:Close()
                        Notify("Dialog", "Reset pressed.")
                    end,
                },
            },
        }):Open()
    end,
})

Layout:Label({
    Text = "Label. Uses TextSize = 22",
    Weight = "Medium",
    TextSize = 22,
    IsPadding = true,
})

Layout:Divider({ IsPadding = true })
Layout:Space({ Height = 4 })

local Row = Layout:HStack({})
Row:Button({ Title = "HStack 1", Content = "Side by side", OnClick = function() print("Left") end })
Row:Button({ Title = "HStack 2", Content = "Side by side", OnClick = function() print("Right") end })

local Column = Layout:VStack({})
Column:Paragraph({ Title = "VStack 1", Content = "This is on top. Uses Layout:VStack({})" })
Column:Paragraph({ Title = "VStack 2", Content = "This is below it." })

local Pair = Layout:Group({
    Box = true,
    BoxBorder = true,
    Direction = "Horizontal",
})
Pair:Paragraph({ Title = "Group", Content = "Direction = \"Horizontal\"" })
Pair:Paragraph({ Title = "Group", Content = "Box = true" })

local More = Layout:Accordion({
    Title = "Accordion",
    Content = "This starts closed. Uses Opened = false",
    Icon = "solar:info-circle-bold",
    Opened = false,
})

More:Paragraph({
    Title = "Hidden content",
    Content = "This is a Paragraph in an Accordion. Uses More:Paragraph({ ... })",
})

More:Switch({
    Title = "Switch in an accordion",
    Content = "This starts off. Uses Value = false",
    Value = false,
    EnabledAccentColor = AccentColor,
    EnabledIconColor = AccentForegroundColor,
})

Layout:Code({
    Title = "Code",
    Code = '-- This is a Code box with a copy button\nlocal message = "Hello"\nprint(message)',
})

local Cube = Instance.new("Part")
Cube.Size = Vector3.new(4, 4, 4)
Cube.Color = Color3.fromRGB(0, 230, 200)
Cube.Material = Enum.Material.Neon

Layout:Viewport({
    Object = Cube,
    Height = 180,
    Interactive = false,
})

Status:Warning({
    Title = "Do not close this window",
    Content = "This stays on top. Uses Pinned = true",
    Pinned = true,
})

local State = Status:Banner({
    Type = "Info",
    Title = "Ready",
    Content = 'This is a Banner. Uses Type = "Info"',
})

local Cash = Status:Stat({
    Title = 'Cash. Uses Prefix = "$"',
    Value = 40000,
    Prefix = "$",
})

local StatRow = Status:Group({
    Box = true,
    BoxBorder = true,
    Direction = "Horizontal",
})

StatRow:Stat({
    Title = "Health. Uses Source",
    Icon = "solar:heart-bold",
    Source = "Character.Humanoid.Health",
    Decimals = 0,
})

StatRow:Stat({
    Title = "Ping. Uses LowerIsBetter",
    Suffix = " ms",
    LowerIsBetter = true,
    Interval = 1,

    Source = function()
        return math.round(game:GetService("Players").LocalPlayer:GetNetworkPing() * 1000)
    end,
})

local CashButtons = AddBox(Status)

CashButtons:ButtonGroup({
    Title = "Change the cash",
    Content = "This changes the Stat. Uses Cash:Add(5000)",
    Actions = {
        {
            Title = "Gain",
            AccentColor = AccentColor,
            TitleColor = AccentForegroundColor,
            OnClick = function()
                Cash:Add(5000)
                State:Set("Success", "Cash went up", "+$5,000")
            end,
        },
        {
            Title = "Lose",
            AccentColor = AccentColor,
            TitleColor = AccentForegroundColor,
            OnClick = function()
                Cash:Add(-5000)
                State:Set("Error", "Cash went down", "-$5,000")
            end,
        },
    },
})

local Waiting = AddBox(Status, "Progress")

local Bar = Waiting:Progress({
    Title = "Progress",
    Content = "This is a bar. Uses Bar:Set(value)",
    Value = 40,
    Min = 0,
    Max = 100,
    AccentColor = AccentColor,
})

Waiting:Button({
    Title = "Island progress",
    Content = "This fills in the island. Uses WindUI:IslandProgress({ ... })",
    Icon = "solar:download-minimalistic-bold",

    OnClick = function()
        local Farm = WindUI:IslandProgress({
            Title = "Farming coins",
            Icon = "solar:bolt-bold",
            Color = AccentColor,
        })

        for value = 5, 100, 5 do
            task.wait(0.25)
            Farm:Set(value)
        end
    end,
})

local Cooldown = Waiting:Ring({
    Title = "Ring",
    Content = "This is a round bar. Uses Cooldown:Countdown(5)",
    Value = 75,
})

Waiting:Timer({
    Title = "Timer",
    Content = "This counts down. It also shows in the island",
    Time = 60,
    AddTime = 60,

    OnEnd = function()
        Notify("Timer", "The time is up.", "solar:alarm-bold")
    end,
})

Waiting:Timer({
    Title = "Farm time",
    Compact = true,
    CountUp = true,
})

local Teleport = Waiting:Steps({
    Title = "Steps",
    Content = "This shows steps. Uses Teleport:Next()",
    Steps = { "Loading", "Teleporting", "Done" },
})

Waiting:Button({
    Title = "Run all three",
    Content = "This runs the Progress, Ring and Steps.",
    AccentColor = AccentColor,
    TitleColor = AccentForegroundColor,

    OnClick = function()
        State:Set("Loading", "Working", "This takes 5 seconds.")
        Cooldown:Countdown(5)
        Teleport:Set(1)

        for value = 0, 100, 5 do
            Bar:Set(value)
            if value == 50 then
                Teleport:Next()
            end
            task.wait(0.25)
        end

        Teleport:Finish()
        State:Set("Success", "Finished", "All steps are done.")
    end,
})

local Log = Status:Console({
    Title = "Console",
    Content = 'This shows logs. Uses Log:Log("text")',
    Height = 150,
})

Log:Log("Hub loaded")
Log:Success("All components are ready")
Log:Warn("This is a warning")
Log:Error("This is an error")

Data:Graph({
    Type = "Line",
    Title = "FPS",
    Content = "This is live. Uses Source = function",
    Suffix = " fps",
    FromZero = true,
    MaxPoints = 30,
    Interval = 1,

    Source = function()
        return math.floor(1 / task.wait())
    end,
})

Data:Graph({
    Type = "Line",
    Title = "Coins per hour",
    Content = "This has two lines. Uses Series = { ... }",
    Labels = { "1h", "2h", "3h", "4h", "5h" },
    Series = {
        { Title = "Earned", Data = { 1200, 1900, 1700, 2600, 3100 } },
        { Title = "Spent", Data = { 400, 900, 1500, 1100, 1300 } },
    },
})

local Kills = Data:Graph({
    Type = "Bar",
    Title = "Kills this week",
    Content = 'This has bars. Uses Type = "Bar"',
    Labels = { "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" },
    Data = { 12, 25, 18, 30, 22, 41, 36 },
})

Data:Button({
    Title = "New random week",
    Content = "This changes the bars. Uses Kills:Set(week)",

    OnClick = function()
        local week = {}
        for day = 1, 7 do
            week[day] = math.random(5, 50)
        end
        Kills:Set(week)
    end,
})

Data:Graph({
    Type = "Pie",
    Title = "Loot",
    Content = 'This is a circle. Uses Type = "Pie"',
    TotalText = "Items",
    Data = {
        { Title = "Common", Value = 120 },
        { Title = "Rare", Value = 54 },
        { Title = "Epic", Value = 21 },
        { Title = "Legendary", Value = 5 },
    },
})

local Players = Data:Table({
    Title = "Table",
    Content = 'Tap a column to sort. Uses SortBy = "Level"',
    Height = 170,
    Columns = {
        { Title = "Name", Width = 1.6 },
        { Title = "Level", Align = "Right" },
        { Title = "Coins", Align = "Right" },
    },
    Rows = {
        { "Ana", 42, 15300 },
        { "Ben", 17, 2100 },
        { "Cleo", 88, 90450 },
        { "Dan", 5, 320 },
    },
    SortBy = "Level",
    Descending = true,

    OnRowClick = function(row)
        print("Row:", row[1])
    end,
})

Data:Button({
    Title = "Add player",
    Content = "This adds a row. Uses Players:Add({ ... })",

    OnClick = function()
        Players:Add({ "Guest" .. math.random(100, 999), math.random(1, 99), math.random(100, 99999) })
    end,
})

local Manage = AddBox(Settings, "Hub tools")

Manage:Button({
    Title = "Open Key System",
    Content = "Opens the Starclipse access dialog.",
    Icon = "solar:lock-keyhole-bold",
    OnClick = function()
        WindUI:KeySystem({
            Title = "Starclipse Access",
            Author = "Starclipse Library",
            Body = "Enter starclipse to continue.",
            Image = ScriptImage,
            Icon = "solar:moon-stars-bold",
            IconColor = AccentColor,
            ButtonAccentColor = AccentColor,
            ButtonTitleColor = AccentForegroundColor,
            GetKey = "https://example.com",
            OnKey = function(key)
                return key == "starclipse"
            end,
        })
    end,
})

Manage:Button({
    Title = "Favorites",
    Content = "This pins what you like. Uses Window:OpenFavorites(Main)",
    OnClick = function()
        Window:OpenFavorites(Main)
    end,
})

Manage:Button({
    Title = "Presets",
    Content = "This saves and shares settings. Uses Window:OpenPresets()",
    OnClick = function()
        Window:OpenPresets()
    end,
})

Manage:Button({
    Title = "Keybinds",
    Content = "This shows every key. Uses Window:OpenKeybinds()",
    OnClick = function()
        Window:OpenKeybinds()
    end,
})

Manage:Button({
    Title = "Theme editor",
    Content = "This makes your own theme. Uses Window:EditTheme()",
    OnClick = function()
        Window:EditTheme()
    end,
})

Manage:Button({
    Title = "Search",
    Content = "This finds anything. Uses Window:Search()",
    OnClick = function()
        Window:Search()
    end,
})

Manage:Button({
    Title = "Show tour",
    Content = "This shows the tabs again. Uses Window:Tour()",
    OnClick = function()
        Window:Tour()
    end,
})

local WindowBox = AddBox(Settings, "Window")

WindowBox:Segmented({
    Title = "Dock System",
    Content = "2 keeps the sidebar. 3 moves tab navigation to the bottom dock.",
    Options = { "2", "3" },
    Value = tostring(Window.Dock or 2),
    OnChange = function(value)
        Window:SetDock(value)
    end,
})

WindowBox:Dropdown({
    Title = "Theme",
    Content = "Switches between the Starclipse palettes.",
    Options = Starclipse.ThemeOptions,
    Selected = "Starclipse",
    AllowNone = false,

    OnChange = function(value)
        Starclipse.SetTheme(value)
    end,
})

WindowBox:Switch({
    Title = "Glass Refraction",
    Content = "This bends the glass. Uses Window.IsRefraction = value",
    Value = Window.IsRefraction,
    EnabledAccentColor = AccentColor,
    EnabledIconColor = AccentForegroundColor,

    OnSwitch = function(value)
        Window.IsRefraction = value
    end,
})

WindowBox:Switch({
    Title = "Anonymous Profile",
    Content = "This hides your profile. Uses Window.User.Anonymous = value",
    Value = false,
    EnabledAccentColor = AccentColor,
    EnabledIconColor = AccentForegroundColor,

    OnSwitch = function(value)
        Window.User.Anonymous = value
    end,
})

WindowBox:Button({
    Title = "Go to Main",
    Content = "This opens a tab. Uses Main:Select()",
    Icon = "solar:home-2-bold",

    OnClick = function()
        Main:Select()
    end,
})

local PremiumBox = AddBox(Premium)

PremiumBox:Paragraph({
    Title = "Premium tools",
    Content = "This is behind the Lock below.",
    Icon = "solar:star-bold",
    IconColor = AccentColor,
})

Premium:Lock({
    Title = "Locked",
    Content = 'This needs a key. Uses Key = "premium"',
    Icon = "solar:lock-bold",
    Prompt = "Have a premium? Type the key here",
    Key = "premium",

    OnUnlock = function()
        Notify("Premium", "Premium unlocked.", "solar:check-circle-bold")
    end,
})

Window.OnValueChange:Connect(function(key, value)
    print("Changed:", key, value)
end)
