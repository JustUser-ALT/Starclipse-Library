local Layout = {}

function Layout.CreateColumns(parent, count, options)
    options = options or {}
    count = tonumber(count)

    if count ~= 2 and count ~= 3 then
        error("CreateColumns supports exactly 2 or 3 columns", 2)
    end

    if type(parent) ~= "table" or type(parent.Group) ~= "function" then
        error("CreateColumns expects a WindUI tab or container", 2)
    end

    local row = parent:Group({
        Box = options.Box ~= false,
        BoxBorder = options.BoxBorder ~= false,
        Direction = "Horizontal",
        BackgroundColor = options.BackgroundColor or "Element",
    })

    local elements = {}
    for index = 1, count do
        local definition = options.Columns and options.Columns[index] or {}
        local methodName = definition.Type or options.ElementType or "Paragraph"
        local properties = definition.Properties or {
            Title = definition.Title or ("Column " .. index),
            Content = definition.Content or "",
        }

        if type(row[methodName]) ~= "function" then
            error("Unsupported WindUI column element: " .. tostring(methodName), 2)
        end

        elements[index] = row[methodName](row, table.clone(properties))
    end

    return row, elements
end

return Layout
