# Starclipse UI

**Starclipse Studio Edition 1.1.0** is a responsive Roblox UI framework written in Luau. It uses a calm graphite palette, a compact horizontal tab strip, spacious typography, low-noise control rows, and a branded minimized capsule.

## Design principles

- **Mobile first:** on phones, the interface expands to almost the full viewport.
- **Quiet visual language:** graphite surfaces, restrained mint accent, and minimal borders.
- **Horizontal navigation:** no conventional left sidebar; tabs remain easy to reach on touch screens.
- **Dashboard composition:** sections flow into two balanced columns on desktop instead of one long stack.
- **Mobile reflow:** the same sections become a single readable column on phone-sized viewports.
- **Distinct modules:** numbered section headers, clearer grouping, and flatter control rows.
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
    Subtitle = "CONTROL CENTER",
})

local Home = Window:AddTab({
    Title = "Home",
    Description = "Your controls, arranged in one clear space.",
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
- `Size` — desktop base size; defaults to 920×640.
- `Theme` — partial theme override.
- `ToggleKey` — desktop visibility key; defaults to `Enum.KeyCode.RightShift`.

## Quality status

The 1.1.0 dashboard redesign has been committed to the repository. It has **not yet been runtime-tested in Roblox Studio or on a physical phone**. The included `Test-Loadstring.lua` checks loading and API state, but device layout, executor compatibility, touch gestures, and dropdown clipping still need real-device QA.
