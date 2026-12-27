local Status = {}

function Status.CreatePanel(parent, options)
    options = options or {}

    if type(parent) ~= "table" or type(parent.Group) ~= "function" then
        error("CreatePanel expects a WindUI tab or container", 2)
    end

    local group = parent:Group({
        Box = options.Box ~= false,
        BoxBorder = options.BoxBorder ~= false,
        Direction = options.Direction or "Vertical",
        BackgroundColor = options.BackgroundColor,
    })

    if options.Title then
        group:Label({
            Text = options.Title,
            Weight = "Medium",
            TextSize = options.TitleSize or 18,
            IsPadding = true,
        })
    end

    local function add(methodName, properties)
        if properties == nil then
            return nil
        end

        if type(properties) ~= "table" then
            error(methodName .. " properties must be a table", 2)
        end

        return group[methodName](group, table.clone(properties))
    end

    local stats = {}
    for _, properties in ipairs(options.Stats or {}) do
        table.insert(stats, add("Stat", properties))
    end

    return {
        Container = group,
        Stats = stats,
        Progress = add("Progress", options.Progress),
        Ring = add("Ring", options.Ring),
        Timer = add("Timer", options.Timer),
        Steps = add("Steps", options.Steps),
    }
end

return Status
