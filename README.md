# Starclipse Library

Starclipse Library bundles the Forked WindUI V2 runtime and adds the Starclipse theme system and modular helpers.

## Loader

```lua
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/JustUser-ALT/Starclipse-Library/main/Starclipse.lua?cache=" .. tostring(os.clock())))()
local Starclipse = WindUI.Starclipse
```

The loader uses a per-execution cache key and initializes the default Starclipse palette.

## Included runtime

The bundled runtime is the `windUI2` build from `IsnowDev7/Wind2`, pinned to commit `b8111ca5365888b59dd846c9871b61ed8afa2ba0`. The vendor file is preserved as a byte-identical copy of that upstream blob.

The bundled WindUI runtime includes windows, tabs, element groups, forms, cards, notifications, island alerts, notification history, island progress, timers, rings, steps, console, charts, tables, dialogs, key systems, localization, configuration, favorites, presets, keybinds, and theme editing.

## Starclipse modules

| Module | Purpose |
| --- | --- |
| `Theme.lua` | Imports the original Eclipse, Nebula, Aurora, Crimson, and Lunar palettes and registers them with WindUI. |
| `Layout.lua` | Creates two-column and three-column HStack layouts. |
| `Notifications.lua` | Exposes notification, island alert, island progress, history, and notification limit helpers. |
| `Status.lua` | Builds grouped status panels with optional stats, progress bars, rings, timers, and steps. |
| `init.lua` | Attaches the modules to `WindUI.Starclipse`. |

Default theme name: `Starclipse` (the original `Eclipse` palette).

Available themes: `Starclipse`, `Nebula`, `Aurora`, `Crimson`, `Lunar`.

## Examples

```lua
Starclipse.SetTheme("Lunar")

local row, columns = Starclipse.Layout.CreateColumns(MainTab, 3, {
    Columns = {
        { Type = "Paragraph", Properties = { Title = "First", Content = "Column one" } },
        { Type = "Paragraph", Properties = { Title = "Second", Content = "Column two" } },
        { Type = "Paragraph", Properties = { Title = "Third", Content = "Column three" } },
    },
})

local panel = Starclipse.Status.CreatePanel(StatusTab, {
    Title = "Session Status",
    Progress = { Title = "Progress", Value = 65, Min = 0, Max = 100 },
    Ring = { Title = "Cooldown", Value = 75 },
    Timer = { Title = "Elapsed", CountUp = true, Compact = true },
    Steps = { Title = "Steps", Steps = { "Connect", "Run", "Complete" } },
})

Starclipse.Notifications.Alert({
    Title = "Boss",
    Content = "Spawned",
    Icon = "solar:bolt-bold",
})
```

## Test

The single comprehensive test script is `tests/Starclipse-Test.client.lua`. It is based on the Forked WindUI example and also exercises the Starclipse theme, two-column and three-column layouts, status panel, island widgets, and notification helpers.
