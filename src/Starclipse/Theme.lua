local Theme = {}

Theme.Palettes = {
    Eclipse = {
        Window = { 14, 15, 28 }, Card = { 23, 25, 46 }, Elevated = { 34, 37, 66 }, Stroke = { 52, 56, 92 },
        Text = { 238, 240, 255 }, SubText = { 146, 151, 190 }, Track = { 48, 52, 86 },
        Accent = { 255, 180, 94 }, Accent2 = { 255, 95, 143 }, OnAccent = { 30, 14, 18 },
        Success = { 61, 220, 132 }, Warning = { 255, 193, 69 }, Danger = { 255, 82, 98 }, Info = { 74, 168, 255 },
    },
    Nebula = {
        Window = { 17, 12, 32 }, Card = { 28, 21, 52 }, Elevated = { 41, 31, 73 }, Stroke = { 64, 50, 108 },
        Text = { 242, 238, 255 }, SubText = { 163, 150, 200 }, Track = { 56, 44, 96 },
        Accent = { 171, 138, 255 }, Accent2 = { 56, 189, 248 }, OnAccent = { 18, 10, 36 },
        Success = { 61, 220, 132 }, Warning = { 255, 193, 69 }, Danger = { 255, 82, 120 }, Info = { 96, 165, 250 },
    },
    Aurora = {
        Window = { 7, 21, 25 }, Card = { 13, 35, 40 }, Elevated = { 20, 50, 56 }, Stroke = { 34, 76, 82 },
        Text = { 232, 250, 247 }, SubText = { 135, 175, 174 }, Track = { 30, 66, 72 },
        Accent = { 52, 227, 176 }, Accent2 = { 74, 168, 255 }, OnAccent = { 4, 28, 24 },
        Success = { 61, 220, 132 }, Warning = { 255, 193, 69 }, Danger = { 255, 98, 98 }, Info = { 74, 168, 255 },
    },
    Crimson = {
        Window = { 22, 10, 15 }, Card = { 37, 18, 25 }, Elevated = { 54, 27, 36 }, Stroke = { 86, 44, 56 },
        Text = { 255, 238, 240 }, SubText = { 194, 148, 156 }, Track = { 72, 36, 47 },
        Accent = { 255, 82, 104 }, Accent2 = { 255, 143, 61 }, OnAccent = { 40, 6, 12 },
        Success = { 78, 214, 140 }, Warning = { 255, 193, 69 }, Danger = { 255, 72, 72 }, Info = { 96, 170, 255 },
    },
    Lunar = {
        Window = { 240, 241, 249 }, Card = { 255, 255, 255 }, Elevated = { 218, 221, 239 }, Stroke = { 198, 202, 228 },
        Text = { 27, 29, 46 }, SubText = { 94, 99, 132 }, Track = { 202, 206, 230 },
        Accent = { 92, 86, 222 }, Accent2 = { 160, 100, 240 }, OnAccent = { 255, 255, 255 },
        Success = { 24, 160, 92 }, Warning = { 201, 132, 0 }, Danger = { 218, 48, 68 }, Info = { 30, 120, 220 },
    },
}

Theme.Options = { "Starclipse", "Nebula", "Aurora", "Crimson", "Lunar" }

local PaletteByTheme = {
    Starclipse = "Eclipse",
    Nebula = "Nebula",
    Aurora = "Aurora",
    Crimson = "Crimson",
    Lunar = "Lunar",
}

local function color(Creator, values, transparency)
    return Creator:SetColor(Color3.fromRGB(values[1], values[2], values[3]), transparency or 0)
end

local function buildTheme(Creator, palette, displayName)
    return {
        Name = displayName,
        Background = color(Creator, palette.Window),
        Foreground = color(Creator, palette.Text),
        Accent = color(Creator, palette.Accent),
        Accent2 = color(Creator, palette.Accent2),
        Primary = "Accent",
        PrimaryForeground = color(Creator, palette.OnAccent),
        PrimaryTransparent = Creator:SetColor("Accent", 0.88),
        SecondaryForeground = color(Creator, palette.SubText),
        TertiaryForeground = color(Creator, palette.SubText, 0.04),
        Indicator = Creator:SetColor("Foreground", 0.42),
        Icon = color(Creator, palette.SubText),
        WindowIcon = color(Creator, palette.SubText),
        TabHiddenForeground = color(Creator, palette.SubText, 0.04),
        TabHiddenTitle = color(Creator, palette.SubText, 0.04),
        TabHiddenIcon = color(Creator, palette.SubText, 0.02),
        TabHoverTitle = color(Creator, palette.Text, 0.02),
        TabHoverIcon = color(Creator, palette.Text, 0.02),
        BottomButtonIcon = color(Creator, palette.SubText, 0.04),
        BottomButtonTitle = color(Creator, palette.SubText, 0.04),
        Shadow = Creator:SetColor(Color3.fromRGB(0, 0, 0), 0.58),
        Hover = color(Creator, palette.Elevated, 0.92),
        Panel = color(Creator, palette.Card),
        Element = color(Creator, palette.Elevated),
        Element2 = color(Creator, palette.Track),
        Track = color(Creator, palette.Track),
        Stroke = color(Creator, palette.Stroke),
        Divider = color(Creator, palette.Stroke),
        White = Creator:SetColor(Color3.fromRGB(255, 255, 255)),
        Black = Creator:SetColor(Color3.fromRGB(0, 0, 0)),
        Transparent = Creator:SetColor(Color3.fromRGB(255, 255, 255), 1),
        Red = color(Creator, palette.Danger),
        Orange = color(Creator, palette.Warning),
        Yellow = color(Creator, palette.Warning),
        Green = color(Creator, palette.Success),
        Blue = color(Creator, palette.Info),
        Cyan = color(Creator, palette.Info),
        Purple = color(Creator, palette.Accent2),
        Pink = color(Creator, palette.Accent2),
        SwitchEnabled = "Accent",
        CheckboxEnabled = "Accent",
        SliderAccent = "Accent",
        TagAccent = "Accent",
        Island = color(Creator, palette.Card),
        IslandStroke = color(Creator, palette.Stroke, 0.72),
        IslandShadow = Creator:SetColor(Color3.fromRGB(0, 0, 0), 0.58),
        IslandForeground = color(Creator, palette.Text, 0.05),
        IslandTitle = "IslandForeground",
        IslandContent = color(Creator, palette.SubText, 0.18),
        IslandIcon = color(Creator, palette.Accent),
    }
end

function Theme.Apply(WindUI, defaultTheme)
    local Creator = assert(WindUI and WindUI.Creator, "WindUI Creator is unavailable")
    local ThemeModule = assert(Creator.ThemeModule, "WindUI ThemeModule is unavailable")
    assert(type(ThemeModule.AllThemes) == "table", "WindUI theme registry is unavailable")

    for themeName, paletteName in pairs(PaletteByTheme) do
        ThemeModule.AllThemes[themeName] = buildTheme(Creator, Theme.Palettes[paletteName], themeName)
    end

    return Theme.Set(WindUI, defaultTheme or "Starclipse")
end

function Theme.Set(WindUI, themeName)
    local normalized = themeName == "Eclipse" and "Starclipse" or themeName
    local paletteName = PaletteByTheme[normalized]
    assert(paletteName, "Unknown Starclipse theme: " .. tostring(themeName))

    local ThemeModule = assert(WindUI and WindUI.Creator and WindUI.Creator.ThemeModule, "WindUI ThemeModule is unavailable")
    if not ThemeModule.AllThemes[normalized] then
        ThemeModule.AllThemes[normalized] = buildTheme(WindUI.Creator, Theme.Palettes[paletteName], normalized)
    end

    ThemeModule:SetTheme(normalized)
    return WindUI
end

return Theme
