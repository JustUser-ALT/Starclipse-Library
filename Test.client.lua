--[[
    STARCLIPSE UI — TEST HARNESS
    Place this LocalScript beside the Starclipse ModuleScript in Roblox Studio.
    Expected sibling name: Starclipse

    This creates a visual test workspace and runs basic API/state checks.
    It does not execute game exploits or modify gameplay.
]]

local Starclipse = require(script.Parent:WaitForChild("Starclipse"))

local passed = 0
local failed = 0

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
print(" STARCLIPSE UI TEST")
print("====================================")

check("Library exposes constructor", function()
    assert(type(Starclipse.new) == "function", "Starclipse.new is missing")
    return true
end)

check("Library exposes version", function()
    assert(type(Starclipse.Version) == "string", "Version is missing")
    print("[Starclipse Test] Version:", Starclipse.Version)
    return true
end)

local Window
check("Window creation", function()
    Window = Starclipse.new({
        Name = "Starclipse",
        Subtitle = "INTERACTIVE COMPONENT TEST",
        Size = UDim2.fromOffset(900, 590),
    })
    assert(Window and Window.Gui and Window.Root, "Window did not create its GUI")
    return true
end)

if not Window then
    warn("[Starclipse Test] Cannot continue: window creation failed.")
    return
end

local Main = Window:AddTab({
    Title = "Components",
    Description = "Visual and interaction tests for every core control.",
})

local section = Main:AddSection({
    Title = "Basic controls",
    Description = "Click each control and inspect the output window.",
})

local buttonClicks = 0
section:Button({
    Title = "Button callback",
    Description = "Expected: callback counter increments.",
    ButtonText = "Run test",
    Callback = function()
        buttonClicks += 1
        print("[Starclipse Test] Button callback:", buttonClicks)
        Window:Notify({
            Title = "Button works",
            Content = "Callback executed successfully.",
        })
    end,
})

local toggleValue = nil
local toggle = section:Toggle({
    Title = "Toggle state",
    Description = "Expected: state changes on each click.",
    Default = false,
    Callback = function(value)
        toggleValue = value
        print("[Starclipse Test] Toggle:", value)
    end,
})

local sliderValue = nil
local slider = section:Slider({
    Title = "Slider range",
    Description = "Range 0–100, step 5.",
    Min = 0,
    Max = 100,
    Default = 35,
    Step = 5,
    Callback = function(value)
        sliderValue = value
        print("[Starclipse Test] Slider:", value)
    end,
})

local dropdownValue = nil
local dropdown = section:Dropdown({
    Title = "Dropdown selection",
    Options = { "First", "Second", "Third" },
    Default = "First",
    Callback = function(value)
        dropdownValue = value
        print("[Starclipse Test] Dropdown:", value)
    end,
})

local inputValue = nil
section:Input({
    Title = "Text input",
    Description = "Type a value and press Enter or unfocus.",
    Placeholder = "Starclipse test...",
    Callback = function(value, enterPressed)
        inputValue = value
        print("[Starclipse Test] Input:", value, "Enter:", enterPressed)
    end,
})

local layoutSection = Main:AddSection({
    Title = "Layout and notifications",
    Description = "Checks navigation, section spacing and toast rendering.",
})

layoutSection:Button({
    Title = "Show notification",
    ButtonText = "Notify",
    Callback = function()
        Window:Notify({
            Title = "Starclipse notification",
            Content = "Notification layer is visible and animated.",
            Duration = 4,
        })
    end,
})

local secondTab = Window:AddTab({
    Title = "Second page",
    Description = "Navigation test page.",
})

local secondSection = secondTab:AddSection({
    Title = "Navigation check",
    Description = "Switch between this page and Components.",
})

secondSection:Button({
    Title = "Return to components",
    ButtonText = "Go back",
    Callback = function()
        Window:_selectTab(Main)
    end,
})

-- API/state checks that do not require manual interaction.
check("Toggle Get and Set", function()
    toggle.Set(true)
    assert(toggle.Get() == true, "Toggle.Set(true) did not update state")
    toggle.Set(false)
    assert(toggle.Get() == false, "Toggle.Set(false) did not update state")
    return true
end)

check("Slider Get and Set", function()
    slider.Set(80)
    assert(slider.Get() == 80, "Slider.Set(80) did not update state")
    slider.Set(25)
    assert(slider.Get() == 25, "Slider.Set(25) did not update state")
    return true
end)

check("Dropdown Get and Set", function()
    dropdown.Set("Third")
    assert(dropdown.Get() == "Third", "Dropdown.Set did not update state")
    dropdown.Set("First")
    assert(dropdown.Get() == "First", "Dropdown could not restore initial value")
    return true
end)

check("Notification method", function()
    assert(type(Window.Notify) == "function", "Notify method is missing")
    Window:Notify({
        Title = "Automated checks passed",
        Content = "Interact with the controls to finish the visual test.",
        Duration = 5,
    })
    return true
end)

print("------------------------------------")
print(string.format(" API checks: %d passed / %d failed", passed, failed))
print(" Manual checks:")
print(" 1. Click the button and confirm its counter increases.")
print(" 2. Toggle the switch on and off.")
print(" 3. Drag the slider and inspect printed values.")
print(" 4. Select each dropdown option.")
print(" 5. Enter text and unfocus the input.")
print(" 6. Switch between the two navigation pages.")
print(" 7. Resize the game viewport and inspect scaling.")
print("------------------------------------")

if failed == 0 then
    print("[Starclipse Test] API checks completed successfully.")
else
    warn("[Starclipse Test] Some API checks failed. Review messages above.")
end

-- Keep the test window alive for manual interaction.
-- To remove it manually from another LocalScript, call Window:Destroy().
