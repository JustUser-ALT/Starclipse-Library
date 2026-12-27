local Layout = {}

function Layout.CreateColumns(parent, count, options)
    options = options or {}
    count = tonumber(count)

    if count ~= 2 and count ~= 3 then
        error("CreateColumns supports exactly 2 or 3 columns", 2)
    end

    if type(parent) ~= "table" or type(parent.HStack) ~= "function" then
        error("CreateColumns expects a WindUI tab or container", 2)
    end

    local row = parent:HStack({})
    local columns = {}

    for index = 1, count do
        columns[index] = row:Group({
            Box = options.Box ~= false,
            BoxBorder = options.BoxBorder ~= false,
            Direction = "Vertical",
            BackgroundColor = options.BackgroundColor,
        })
    end

    return row, columns
end

return Layout
