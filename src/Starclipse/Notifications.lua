local Notifications = {}

function Notifications.Bind(WindUI)
    assert(type(WindUI) == "table", "Notifications.Bind expects WindUI")

    return {
        Send = function(properties)
            return WindUI:Notification(properties)
        end,
        Alert = function(properties)
            return WindUI:Alert(properties)
        end,
        Progress = function(properties)
            return WindUI:IslandProgress(properties)
        end,
        OpenHistory = function()
            return WindUI:OpenHistory()
        end,
        ClearHistory = function()
            return WindUI:ClearHistory()
        end,
        GetHistory = function()
            return WindUI:GetHistory()
        end,
        SetLimit = function(limit)
            return WindUI:SetNotificationLimit(limit)
        end,
        SetStyle = function(style)
            return WindUI:SetNotificationStyle(style)
        end,
    }
end

return Notifications
