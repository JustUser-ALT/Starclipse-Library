local BASE_URL = "https://raw.githubusercontent.com/JustUser-ALT/Starclipse-Library/main/"
local CACHE_KEY = tostring(os.clock()) .. "-" .. tostring(math.random(1, 999999999))

local function loadModule(path)
    local source = game:HttpGet(BASE_URL .. path .. "?cache=" .. CACHE_KEY)
    local chunk, compileError = loadstring(source)
    assert(chunk, compileError)
    return chunk()
end

local vendorSource = game:HttpGet(BASE_URL .. "vendor/WindUI2.lua?cache=" .. CACHE_KEY)
local vendorChunk, vendorError = loadstring(vendorSource)
assert(vendorChunk, vendorError)

local WindUI = vendorChunk()

local Modules = {
    Theme = loadModule("src/Starclipse/Theme.lua"),
    Layout = loadModule("src/Starclipse/Layout.lua"),
    Notifications = loadModule("src/Starclipse/Notifications.lua"),
    Status = loadModule("src/Starclipse/Status.lua"),
}

local Bootstrap = loadModule("src/Starclipse/init.lua")
return Bootstrap.Attach(WindUI, Modules)
