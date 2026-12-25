--[[
    STARCLIPSE UI — LOADSTRING TEST
    Run in a compatible Roblox executor:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/JustUser-ALT/Starclipse-Library/main/Test-Loadstring.lua"))()

    This test fetches Starclipse.lua automatically, creates a test window,
    runs API/state checks, and leaves the UI open for manual interaction.
]]

local BASE_URL = "https://raw.githubusercontent.com/JustUser-ALT/Starclipse-Library/main/"
local LIBRARY_URL = BASE_URL .. "Starclipse.lua"

local function fetch(url)
    local ok, source = pcall(function()
        return game:HttpGet(url)
    end)
    assert(ok and type(source) == "string" and #source > 0,
        "Could not download: " .. url)
    return source
end

assert(type(loadstring) == "function",
    "This environment does not provide loadstring.")

local librarySource = fetch(LIBRARY_URL)
local libraryChunk, compileError = loadstring(librarySource)
assert(libraryChunk, "Starclipse compile error: " .. tostring(compileError))

local Starclipse = libraryChunk()
assert(type(Starclipse) == "table" and type(Starclipse.new) == "function",
    "Starclipse did not return a valid library table.")

local passed, failed = 0, 0
local function check(name, callback)
    local ok, result = pcall(callback)
    if ok and result ~= false then
        passed += 1
        print("[Starclipse Test] PASS:", name)
    else
        failed += 1
        warn("[Starclipse Test] FAIL:", name, result)
    end
end

print("====================================")
print(" STARCLIPSE LOADSTRING TEST")
print(" Version:", Starclipse.Version or "unknown")
print("====================================")

local Window
check("Create window", function()
    Window = Starclipse.new({
        Name = "Starclipse",
        Subtitle = "LOADSTRING TEST BUILD",
        Size = UDim2.fromOffset(900, 590),
    })
    assert(Window and Window.Gui and Window.Root, "Window GUI was not created")
    return true
end)

if not Window then
    warn("[Starclipse Test] Stopped: window creation failed.")
    return
end

local Main = Window:AddTab({
    Title = "Components",
    Description = "Interactive tests for Starclipse controls.",
})

local section = Main:AddSection({
    Title = "Core components",
    Description = "Use each control and watch the executor console.",
})

local buttonCount = 0
section:Button({
    Title = "Button callback",
    Description = "Click to increment the callback counter.",
    ButtonText = "Run test",
    Callback = function()
        buttonCount += 1
        print("[Starclipse Test] Button callback count:", buttonCount)
        Window:Notify({
            Title = "Button works",
            Content = "Callback executed successfully.",
        })
    end,
})

local toggle = section:Toggle({
    Title = "Toggle state",
    Description = "Switch it on and off.",
    Default = false,
    Callback = function(value)
        print("[Starclipse Test] Toggle callback:", value)
    end,
})

local slider = section:Slider({
    Title = "Slider range",
    Description = "Move between 0 and 100.",
    Min = 0,
    Max = 100,
    Default = 35,
    Step = 5,
    Callback = function(value)
        print("[Starclipse Test] Slider callback:", value)
    end,
})

local dropdown = section:Dropdown({
    Title = "Dropdown selection",
    Description = "Choose one of the available entries.",
    Options = { "First", "Second", "Third" },
    Default = "First",
    Callback = function(value)
        print("[Starclipse Test] Dropdown callback:", value)
    end,
})

section:Input({
    Title = "Text input",
    Description = "Type text, then press Enter or unfocus.",
    Placeholder = "Write something...",
    Callback = function(value, enterPressed)
        print("[Starclipse Test] Input:", value, "Enter pressed:", enterPressed)
    end,
})

local secondTab = Window:AddTab({
    Title = "Navigation",
    Description = "Switch pages to test navigation.",
})

local secondSection = secondTab:AddSection({
    Title = "Navigation test",
    Description = "Return to the Components page with the button.",
})

secondSection:Button({
    Title = "Return to components",
    ButtonText = "Go back",
    Callback = function()
        Window:_selectTab(Main)
    end,
})

secondSection:Button({
    Title = "Show notification",
    ButtonText = "Notify",
    Callback = function()
        Window:Notify({
            Title = "Notification test",
            Content = "The notification layer is working.",
            Duration = 4,
        })
    end,
})

check("Version field", function()
    assert(type(Starclipse.Version) == "string", "Version is missing")
    return true
end)

check("Toggle Get / Set", function()
    toggle.Set(true)
    assert(toggle.Get() == true, "Toggle did not become true")
    toggle.Set(false)
    assert(toggle.Get() == false, "Toggle did not become false")
    return true
end)

check("Slider Get / Set", function()
    slider.Set(80)
    assert(slider.Get() == 80, "Slider did not become 80")
    slider.Set(25)
    assert(slider.Get() == 25, "Slider did not become 25")
    return true
end)

check("Dropdown Get / Set", function()
    dropdown.Set("Third")
    assert(dropdown.Get() == "Third", "Dropdown did not select Third")
    dropdown.Set("First")
    assert(dropdown.Get() == "First", "Dropdown did not restore First")
    return true
end)

check("Notification method", function()
    assert(type(Window.Notify) == "function", "Notify method is missing")
    Window:Notify({
        Title = "API checks finished",
        Content = "Use the UI to complete the manual checks.",
        Duration = 5,
    })
    return true
end)

print("------------------------------------")
print(string.format(" API checks: %d passed / %d failed", passed, failed))
print(" MANUAL CHECKLIST:")
print(" 1. Click Button callback; counter should increase.")
print(" 2. Toggle the switch.")
print(" 3. Drag the slider.")
print(" 4. Open dropdown and select each option.")
print(" 5. Enter text and press Enter.")
print(" 6. Switch between Components and Navigation.")
print(" 7. Click Notify.")
print(" 8. Resize the viewport and inspect scaling.")
print("------------------------------------")

if failed == 0 then
    print("[Starclipse Test] API checks completed.")
else
    warn("[Starclipse Test] One or more API checks failed.")
end

-- Cleanup from another script if needed:
-- Window:Destroy()
