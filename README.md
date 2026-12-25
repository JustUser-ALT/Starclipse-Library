# Starclipse UI

A clean, self-contained Roblox UI library written in Luau.

## Design direction

Starclipse starts from a new visual system: a deep ink canvas, violet accent, compact top bar, left navigation rail, and spacious content pages. Controls use consistent spacing, restrained borders, and short transitions. No emoji or third-party UI framework is required.

## Runtime

- Roblox LocalScript
- Compatible executor environments where `gethui()` is available
- Luau

## Quick start

```lua
local Starclipse = loadstring(game:HttpGet("https://raw.githubusercontent.com/JustUser-ALT/Starclipse-Library/main/Starclipse.lua"))()

local Window = Starclipse.new({
    Name = "Starclipse",
    Subtitle = "CONTROL CENTER",
    Size = UDim2.fromOffset(900, 590),
})

local General = Window:AddTab({
    Title = "General",
    Description = "Main controls and live settings.",
})

local Actions = General:AddSection({
    Title = "Quick actions",
    Description = "Run common actions from one place.",
})

Actions:Button({
    Title = "Example action",
    Description = "A short explanation of what this does.",
    ButtonText = "Execute",
    Callback = function()
        Window:Notify({
            Title = "Action complete",
            Content = "Your callback was executed.",
        })
    end,
})

Actions:Toggle({
    Title = "Enable feature",
    Description = "A stateful switch with a callback.",
    Default = false,
    Callback = function(enabled)
        print("Enabled:", enabled)
    end,
})

Actions:Slider({
    Title = "Intensity",
    Description = "Adjust a numeric value.",
    Min = 0,
    Max = 100,
    Default = 35,
    Step = 5,
    Callback = function(value)
        print("Intensity:", value)
    end,
})

Actions:Dropdown({
    Title = "Mode",
    Options = { "Balanced", "Performance", "Quality" },
    Default = "Balanced",
    Callback = function(value)
        print("Mode:", value)
    end,
})

Actions:Input({
    Title = "Player name",
    Description = "Submit text when the field loses focus.",
    Placeholder = "Type here...",
    Callback = function(text, enterPressed)
        print(text, enterPressed)
    end,
})
```

## API

| Method | Description |
| --- | --- |
| `Starclipse.new(options)` | Creates the window and ScreenGui. |
| `Window:AddTab(options)` | Adds a page to the navigation rail. |
| `Tab:AddSection(options)` | Adds a grouped panel to the current page. |
| `Section:Button(options)` | Action button with protected callback. |
| `Section:Toggle(options)` | Toggle; returns `Get()` and `Set(value)`. |
| `Section:Slider(options)` | Numeric slider; returns `Get()` and `Set(value)`. |
| `Section:Dropdown(options)` | Selection menu; returns `Get()` and `Set(value)`. |
| `Section:Input(options)` | Text input; returns the TextBox instance. |
| `Window:Notify(options)` | Displays a timed toast notification. |
| `Window:Destroy()` | Disconnects window-level listeners and removes the UI. |

## Notes

- The default theme is exposed as `Starclipse.Theme`; pass a theme table to `Starclipse.new({ Theme = ... })` to override colors.
- UI callbacks are protected with `pcall`; callback errors are sent to the Roblox output.
- This is the first foundation release. The API and layout are intentionally small so the design system can evolve without inheriting the old library's structure.
