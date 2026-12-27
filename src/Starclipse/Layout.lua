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
        Box = false,
        Direction = "Horizontal",
    })

    local columns = {}
    local elements = {}

    for index = 1, count do
        local definition = options.Columns and options.Columns[index] or {}
        local column = row:Group({
            Box = true,
            BoxBorder = true,
            Direction = "Vertical",
        })

        columns[index] = column

        if definition.Title then
            column:Label({
                Text = definition.Title,
                Weight = "Semibold",
                TextColor = options.TitleColor or "Foreground",
                IsPadding = true,
            })
        end

        local definitions = definition.Elements
        if not definitions then
            definitions = {
                {
                    Type = definition.Type or options.ElementType or "Paragraph",
                    Properties = definition.Properties or {
                        Title = definition.Title or ("Column " .. index),
                        Content = definition.Content or "",
                    },
                },
            }
        end

        elements[index] = {}

        for elementIndex, elementDefinition in ipairs(definitions) do
            local methodName = elementDefinition.Type or "Paragraph"
            local method = column[methodName]

            if type(method) ~= "function" then
                error("Unsupported WindUI column element: " .. tostring(methodName), 2)
            end

            local properties = table.clone(elementDefinition.Properties or {})
            elements[index][elementIndex] = method(column, properties)
        end
    end

    return row, elements, columns
end

return Layout
