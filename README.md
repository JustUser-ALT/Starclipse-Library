# Starclipse UI

**Starclipse / ORBIT** is a mobile-first Roblox UI framework written in Luau. It replaces the conventional sidebar-and-window layout with a horizontal constellation navigator, a focused content stage, and a branded minimized capsule.

## Design principles

- **Mobile first:** on phones, the interface expands to almost the full viewport.
- **Constellation navigation:** sections are arranged as horizontal nodes instead of a left sidebar.
- **One responsive system:** desktop gains space without switching to a different navigation model.
- **Touch-ready controls:** primary interactive targets are designed around 44 px hit areas.
- **No generic floating launcher:** minimize turns the interface into a branded Starclipse capsule.
- **No external UI framework required.**

## Runtime

- Roblox LocalScript
- Compatible executor environments where `gethui()` and `loadstring` are available
- Luau

## Loadstring

```lua
local Starclipse = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/JustUser-ALT/Starclipse-Library/main/Starclipse.lua"
))()

local Window = Starclipse.new({
    Name = "Starclipse",
    Subtitle = "CONTROL SPACE",
})

local Home = Window:AddTab({
    Title = "Home",
    Description = "Your controls, in one place.",
})

local section = Home:AddSection({
    Title = "Quick controls",
    Description = "A compact group of actions and settings.",
})

section:Button({
    Title = "Example action",
    ButtonText = "Execute",
    Callback = function()
        Window:Notify({
            Title = "Starclipse",
            Content = "The action was executed.",
        })
    end,
})

section:Toggle({
    Title = "Enable feature",
    Default = false,
    Callback = function(enabled)
        print("Enabled:", enabled)
    end,
})

section:Slider({
    Title = "Intensity",
    Min = 0,
    Max = 100,
    Default = 35,
    Step = 5,
    Callback = function(value)
        print("Intensity:", value)
    end,
})

section:Dropdown({
    Title = "Mode",
    Options = { "Balanced", "Performance", "Quality" },
    Default = "Balanced",
    Callback = function(value)
        print("Mode:", value)
    end,
})

section:Input({
    Title = "Player name",
    Placeholder = "Type here...",
    Callback = function(value, enterPressed)
        print(value, enterPressed)
    end,
})
```

## Navigation and window controls

- The default desktop toggle key is `RightShift`.
- On mobile, use the built-in minimize control. The window collapses into the branded capsule; tap it to restore the interface.
- The close control destroys the interface and disconnects window-level listeners.
- The interface detects phone-sized viewports and changes its geometry automatically.

## API

| Method | Description |
| --- | --- |
| `Starclipse.new(options)` | Creates the responsive window. |
| `Window:AddTab(options)` | Adds a node to the constellation navigation. |
| `Tab:AddSection(options)` | Adds a content panel to the active space. |
| `Section:Button(options)` | Action button with protected callback. |
| `Section:Toggle(options)` | Toggle; returns `Get()` and `Set(value)`. |
| `Section:Slider(options)` | Numeric slider; returns `Get()` and `Set(value)`. |
| `Section:Dropdown(options)` | Selection menu; returns `Get()` and `Set(value)`. |
| `Section:Input(options)` | Text input; returns the TextBox instance. |
| `Window:Notify(options)` | Displays a stacked notification. |
| `Window:Destroy()` | Disconnects window-level listeners and removes the UI. |

## Options

`Starclipse.new(options)` supports:

- `Name` — header title.
- `Subtitle` — short product descriptor.
- `Size` — desktop base size; defaults to 960×680.
- `Theme` — partial theme override.
- `ToggleKey` — desktop visibility key; defaults to `Enum.KeyCode.RightShift`.

## Quality status

The redesign has been committed to the repository. It has **not yet been runtime-tested in Roblox Studio or on a phone**. The included `Test-Loadstring.lua` checks loading and API state, but device layout, executor compatibility, touch gestures, and dropdown clipping still need real-device QA.
