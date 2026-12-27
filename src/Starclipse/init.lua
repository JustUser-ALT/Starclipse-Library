local Bootstrap = {}

Bootstrap.Version = "2.0.0"

function Bootstrap.Attach(WindUI, Modules)
    assert(type(WindUI) == "table", "WindUI failed to initialize")
    assert(type(Modules) == "table", "Starclipse modules are missing")

    Modules.Theme.Apply(WindUI, "Starclipse")

    local notifications = Modules.Notifications.Bind(WindUI)
    local status = {
        CreatePanel = function(parent, options)
            return Modules.Status.CreatePanel(parent, options)
        end,
        IslandProgress = function(properties)
            return WindUI:IslandProgress(properties)
        end,
        Alert = notifications.Alert,
    }

    local api = {
        Version = Bootstrap.Version,
        Themes = Modules.Theme.Palettes,
        ThemeOptions = Modules.Theme.Options,
        Notifications = notifications,
        Status = status,
        Layout = {
            CreateColumns = function(parent, count, options)
                return Modules.Layout.CreateColumns(parent, count, options)
            end,
        },
        SetTheme = function(themeName)
            return Modules.Theme.Set(WindUI, themeName)
        end,
    }

    api.CreateColumns = api.Layout.CreateColumns
    api.CreateStatusPanel = api.Status.CreatePanel

    WindUI.Starclipse = api
    return WindUI
end

return Bootstrap
