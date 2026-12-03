-- Component tests only. No gameplay callbacks or network requests.
local symbols = library.Symbols
local orange = Color3.fromRGB(255, 167, 94)
local blue = Color3.fromRGB(125, 180, 255)
local green = Color3.fromRGB(117, 221, 165)
local red = Color3.fromRGB(255, 115, 125)
-- An isolated, in-memory settings adapter exercises saving without writing files.
local memory = {}
local window = library:CreateWindow({
    Title = "Graphite UI", Subtitle = "Complete component tests",
    Mark = symbols.Layers, Id = "GraphiteComponentTest",
    OpenOnLoad = true, ToggleKeys = {Enum.KeyCode.RightShift, Enum.KeyCode.RightControl},
    InitialSize = Vector2.new(1000, 620), MinSize = Vector2.new(390, 300), MaxSize = Vector2.new(1280, 900),
    Resizable = true, Font = Enum.Font.GothamMedium, TextScale = 1, CornerRadius = 12,
    Animations = true, AnimationSpeed = 1, ShowLauncher = true, LauncherText = "G",
    AutoExecuteOnTeleport = false, AutoRejoin = false,
    Theme = {accent = orange, background = Color3.fromRGB(22, 22, 23), rail = Color3.fromRGB(17, 17, 18),
        card = Color3.fromRGB(28, 28, 30), control = Color3.fromRGB(38, 38, 40), line = Color3.fromRGB(75, 75, 78)},
    Notifications = {Position = "BottomRight", Width = 350, MaxVisible = 4, Duration = 4},
    SaveSettings = true, SettingsId = "GraphiteComponentTest",
    SettingsStorage = {
        Read = function(path) return memory[path] end,
        Write = function(path, value) memory[path] = value; return true end,
    },
})
local tabs = {}
for _, spec in ipairs({
    {"Overview", symbols.Overview}, {"Button", symbols.Play}, {"Toggle", symbols.Controls},
    {"Dropdown", symbols.List}, {"MultiDropdown", symbols.Layers}, {"Slider", symbols.Settings},
    {"Input", symbols.File}, {"ColorPicker", symbols.Palette}, {"Priority", symbols.Priority},
    {"Progress", symbols.Chart}, {"Notifications", symbols.Notice}, {"Window", symbols.Monitor},
    {"Search", symbols.Search}, {"Configuration", symbols.Folder}, {"Icons", symbols.Star}, {"Media", symbols.Layers},
}) do
    tabs[spec[1]] = window:AddTab(spec[1], spec[2], {Columns = spec[1] == "Overview" and 1 or 2})
end
local settings = window:AddTab("Settings", symbols.Settings, {Dock = true})
local themes = window:AddTab("Themes", symbols.Palette, {Dock = true})
local summary = tabs.Overview:AddSection("Test output", {Collapsible = false})
local last = summary:Label("Last callback: none")
local count = summary:Label("Callback count: 0")
local events = 0
local function report(name, value)
    events += 1
    last.Text = name .. ": " .. tostring(value)
    count.Text = "Callback count: " .. tostring(events)
    print("[Graphite Test]", name, value)
end
local function names(values)
    return #values == 0 and "(empty)" or table.concat(values, ", ")
end
local function rgb(color)
    return string.format("%d, %d, %d", math.round(color.R*255), math.round(color.G*255), math.round(color.B*255))
end
local function output(section, method, getter)
    section:Button(method, "Test", function() report(method, getter()) end)
end
summary:Label("Standalone API test. All callbacks affect UI state only.")
summary:Label(library:ColorText("ColorText", orange) .. " / RichText / Label", {RichText = true})
summary:Label("Label / Accent", {Accent = true})
summary:Label("Label / Custom color", {Color = blue})
summary:Button("Reset callback count", "Reset", function() events = 0; count.Text = "Callback count: 0"; last.Text = "Last callback: none" end)
local navigation = tabs.Overview:AddSection("Select / Tabs")
for _, name in ipairs({"Button", "Toggle", "Dropdown", "MultiDropdown", "Slider", "Input", "ColorPicker", "Priority", "Progress", "Notifications", "Window", "Search", "Configuration", "Icons", "Media"}) do
    navigation:Button("Select / " .. name, "Open", function() window:Select(tabs[name]) end)
end
navigation:Button("Select / Themes", "Open", function() window:Select(themes) end)
navigation:Button("Select / Settings", "Open", function() window:Select(settings) end)

local buttons = tabs.Button:AddSection("Button")
local sampleButton = buttons:Button("Button", "Click", function() report("Button", "Activated") end, {Description = "Test hover, press and callback."})
buttons:Button("Button / Description", "Click", function() report("Button / Description", true) end, {Description = "Visible when descriptions are enabled."})
local buttonMethods = tabs.Button:AddSection("Button properties")
buttonMethods:Button("Button.Text", "Set", function() sampleButton.Text = "Changed"; report("Button.Text", sampleButton.Text) end)
buttonMethods:Button("Button.Text", "Reset", function() sampleButton.Text = "Click" end)
local collapsible = tabs.Button:AddSection("Section / Collapsed", {Collapsed = true})
collapsible:Label("Section content")
buttonMethods:Button("SetCollapsed(true)", "Test", function() collapsible:SetCollapsed(true) end)
buttonMethods:Button("SetCollapsed(false)", "Test", function() collapsible:SetCollapsed(false) end)

local toggles = tabs.Toggle:AddSection("Toggle")
local toggle = toggles:Toggle("Toggle", false, function(value) report("Toggle", value) end, {Description = "Click the label or switch.", SaveKey = "TestToggle"})
toggles:Toggle("Toggle / Default true", true, function(value) report("Toggle / Default true", value) end)
toggles:Toggle("Toggle / Description", false, function(value) report("Toggle / Description", value) end, {Description = "Description and label click test."})
local tm = tabs.Toggle:AddSection("Toggle methods")
output(tm, "Toggle.Get()", toggle.Get)
tm:Button("Toggle.Set(true)", "Test", function() toggle.Set(true) end)
tm:Button("Toggle.Set(false)", "Test", function() toggle.Set(false) end)
tm:Button("Toggle.Set / Silent", "Test", function() toggle.Set(not toggle.Get(), true); print("[Graphite Test] Silent Set", toggle.Get()) end)

local options = {"Option 01", "Option 02", "Option 03", "Option 04", "Option 05", "Option 06", "Option 07", "Option 08", "Option 09", "Option 10", "Option 11", "Option 12"}
local dropdowns = tabs.Dropdown:AddSection("Dropdown")
local dropdown = dropdowns:Dropdown("Dropdown", options, options[1], function(value) report("Dropdown", value) end, {Description = "Search and scroll through twelve options.", SaveKey = "TestDropdown"})
local empty = dropdowns:Dropdown("Dropdown / Empty", {}, "", function(value) report("Dropdown / Empty", value) end, {AllowEmpty = true, Placeholder = "No options"})
dropdowns:Dropdown("Dropdown / AllowEmpty", {"Option A", "Option B"}, "", function(value) report("Dropdown / AllowEmpty", value) end, {AllowEmpty = true, Placeholder = "Select an option"})
local dm = tabs.Dropdown:AddSection("Dropdown methods")
output(dm, "Dropdown.Get()", dropdown.Get)
dm:Button("Dropdown.Set()", "Test", function() dropdown.Set("Option 03") end)
dm:Button("Dropdown.SetOptions()", "Test", function() dropdown.SetOptions({"New 01", "New 02", "New 03"}, "New 02"); report("Dropdown.SetOptions", dropdown.Get()) end)
dm:Button("Dropdown / Restore options", "Test", function() dropdown.SetOptions(options, options[1]) end)
dm:Button("Dropdown.Reset()", "Test", function() dropdown.SetOptions(options); dropdown.Reset() end)
dm:Button("Dropdown.Clear()", "Test", function() empty.Clear(); report("Dropdown.Clear", empty.Get()) end)
dm:Button("Dropdown / Populate empty", "Test", function() empty.SetOptions({"Option A", "Option B"}, "Option A") end)
dm:Button("Dropdown.SetOpen(true)", "Test", function() dropdown.SetOpen(true) end)
dm:Button("Dropdown.SetOpen(false)", "Test", function() dropdown.SetOpen(false) end)

local multis = tabs.MultiDropdown:AddSection("MultiDropdown")
local multi = multis:MultiDropdown("MultiDropdown", options, {"Option 01", "Option 03"}, function(values) report("MultiDropdown", names(values)) end, {Description = "Search and select multiple options.", SaveKey = "TestMultiDropdown"})
multis:MultiDropdown("MultiDropdown / Empty selection", {"A", "B", "C"}, {}, function(values) report("MultiDropdown / Empty", names(values)) end)
local mm = tabs.MultiDropdown:AddSection("MultiDropdown methods")
output(mm, "MultiDropdown.Get()", function() return names(multi.Get()) end)
mm:Button("MultiDropdown.Set()", "Test", function() multi.Set({"Option 02", "Option 04"}) end)
mm:Button("MultiDropdown.SelectAll()", "Test", function() multi.SelectAll() end)
mm:Button("MultiDropdown.Clear()", "Test", function() multi.Clear() end)
mm:Button("MultiDropdown.Reset()", "Test", function() multi.SetOptions(options); multi.Reset() end)
mm:Button("MultiDropdown.SetOptions()", "Test", function() multi.SetOptions({"New A", "New B", "New C"}, {"New A", "New C"}); report("MultiDropdown.SetOptions", names(multi.Get())) end)
mm:Button("MultiDropdown / Restore options", "Test", function() multi.SetOptions(options, {"Option 01"}) end)
mm:Button("MultiDropdown.SetOpen(true)", "Test", function() multi.SetOpen(true) end)
mm:Button("MultiDropdown.SetOpen(false)", "Test", function() multi.SetOpen(false) end)

local sliders = tabs.Slider:AddSection("Slider")
local slider = sliders:Slider("Slider / Integer", 0, 100, 1, 50, function(value) report("Slider / Integer", value) end, {SaveKey = "TestSlider", Description = "Range 0–100, step 1"})
sliders:Slider("Slider / Decimal", 0, 1, 0.05, 0.5, function(value) report("Slider / Decimal", value) end)
sliders:Slider("Slider / Negative", -100, 100, 5, 0, function(value) report("Slider / Negative", value) end)
sliders:Slider("Slider / Step 10", 0, 100, 10, 30, function(value) report("Slider / Step 10", value) end)
local sm = tabs.Slider:AddSection("Slider methods")
output(sm, "Slider.Get()", slider.Get)
for _, value in ipairs({0, 50, 100, -10, 110}) do
    sm:Button("Slider.Set(" .. value .. ")", "Test", function() slider.Set(value); report("Slider / Result", slider.Get()) end)
end
sm:Button("Slider.Set / Silent", "Test", function() slider.Set(25, true); print("[Graphite Test] Silent Set", slider.Get()) end)

local inputs = tabs.Input:AddSection("Input")
local input = inputs:Input("Input", "", function(value) report("Input", value) end, {Description = "Type text and confirm.", SaveKey = "TestInput", Placeholder = "Test text"})
inputs:Input("Input / Default value", "Example text", function(value) report("Input / Default", value) end)
inputs:Input("Input / Description", "", function(value) report("Input / Description", value) end, {Description = "Check focus and text entry."})
local im = tabs.Input:AddSection("Input methods")
output(im, "Input.Get()", input.Get)
output(im, "Input.GetDraft()", input.GetDraft)
im:Button("Input.Set()", "Test", function() input.Set("Test value") end)
im:Button("Input.Set / Empty", "Test", function() input.Set("") end)

local colors = tabs.ColorPicker:AddSection("ColorPicker")
local picker = colors:ColorPicker("ColorPicker", orange, function(color) report("ColorPicker", rgb(color)) end, {SaveKey = "TestColor"})
colors:ColorPicker("ColorPicker / RGB", blue, function(color) report("ColorPicker / RGB", rgb(color)) end, {Description = "Test RGB/HSV fields and picker controls."})
local cm = tabs.ColorPicker:AddSection("ColorPicker methods")
output(cm, "ColorPicker.Get()", function() return rgb(picker.Get()) end)
cm:Button("ColorPicker.Set / Red", "Test", function() picker.Set(red, false) end)
cm:Button("ColorPicker.Set / Green", "Test", function() picker.Set(green, false) end)
cm:Button("ColorPicker.Set / Silent", "Test", function() picker.Set(blue, true); print("[Graphite Test] Silent Set", rgb(picker.Get())) end)
cm:Button("SetAccentColor()", "Test", function() window:SetAccentColor(picker.Get()) end)

local priorities = tabs.Priority:AddSection("Priority")
local orderLabel = priorities:Label("Order: Item 1, Item 2, Item 3, Item 4, Item 5")
local priority = priorities:Priority("Priority", {"Item 1", "Item 2", "Item 3", "Item 4", "Item 5"}, function(order)
    orderLabel.Text = "Order: " .. names(order)
    report("Priority", names(order))
end)
priorities:Label("Drag the handles to reorder.")
local pm = tabs.Priority:AddSection("Priority methods")
output(pm, "Priority.Get()", function() return names(priority.Get()) end)
pm:Button("Priority.Reset()", "Test", function() priority.Reset() end)

local progressSection = tabs.Progress:AddSection("Progress")
local progress = progressSection:Progress("Progress", 40)
progressSection:Slider("Progress.Set / Slider", 0, 100, 1, 40, function(value) progress:Set(value); report("Progress.Set", value) end)
local pg = tabs.Progress:AddSection("Progress methods")
for _, value in ipairs({0, 25, 50, 75, 100}) do
    pg:Button("Progress.Set(" .. value .. ")", "Test", function() progress:Set(value); report("Progress.Set", value) end)
end

local notifications = tabs.Notifications:AddSection("Notify / Kinds")
local duration = 4
notifications:Slider("Notify / Duration", 1, 15, 1, duration, function(value) duration = value end)
for _, kind in ipairs({"Info", "Success", "Warning", "Error"}) do
    notifications:Button("Notify / " .. kind, "Test", function() window:Notify({Kind = kind, Title = "Notify / " .. kind, Text = "Notification test.", Duration = duration}) end)
end
notifications:Button("Notify / Stack", "Test x3", function()
    for _ = 1, 3 do window:Notify({Kind = "Info", Title = "Stack test", Text = "Identical notification", Duration = duration}) end
end)
notifications:Button("Notify / Persistent", "Test", function() window:Notify({Title = "Persistent", Text = "Dismiss manually", Duration = 0, Icon = symbols.Pin}) end)
notifications:Button("Notify / Custom colors", "Test", function()
    window:Notify({Title = "Custom notification", Text = "Accent / BackgroundColor / TextColor", Icon = symbols.Star, Accent = blue, BackgroundColor = Color3.fromRGB(28, 36, 50), TextColor = Color3.fromRGB(240, 240, 255), Duration = duration})
end)
local nm = tabs.Notifications:AddSection("Notification settings")
nm:Dropdown("SetNotificationPosition()", {"TopLeft", "TopCenter", "TopRight", "BottomLeft", "BottomCenter", "BottomRight"}, "BottomRight", function(value)
    window:SetNotificationPosition(value); window:Notify({Title = "Position", Text = value, Duration = duration})
end)

local layout = tabs.Window:AddSection("Window methods")
layout:Slider("SetUIScale()", 0, 1, 0.01, 0.90, function(value) window:SetUIScale(value); report("Actual UI scale", window.uiScale) end,
    {Description = "Direct API test: clamps actual scale to 0.25–0.95. Settings UI uses normalized 0–1."})
layout:Button("SetUIScale(1) / Clamp", "Test", function() window:SetUIScale(1); report("Expected 0.95", window.uiScale) end)
layout:Button("SetUIScale(0) / Clamp", "Test", function() window:SetUIScale(0); report("Expected 0.25", window.uiScale) end)
layout:Button("Pattern pause / resume", "Test", function()
    window:SetPattern("Neon Rain")
    window:SetAnimations(true)
    window:SetPatternMotion(true)
    window:SetOpen(false)
    report("Hidden pattern Heartbeat", window.patternConnection == nil and "Disconnected" or "Unexpected connection")
    task.delay(2, function()
        if window.destroyed then return end
        window:SetOpen(true)
        task.delay(0.4, function()
            if not window.destroyed then report("Visible pattern Heartbeat", window.patternConnection ~= nil and "Connected" or "Paused (check focus/visibility)") end
        end)
    end)
end)
layout:Button("SetSize()", "Test", function() window:SetSize(Vector2.new(850, 530)) end)
layout:Button("ResetSize()", "Test", function() window:ResetSize() end)
layout:Toggle("SetMaximized()", false, function(value) window:SetMaximized(value) end)
layout:Toggle("SetTabBarVisible()", true, function(value) window:SetTabBarVisible(value) end)
layout:Toggle("SetDescriptionsVisible()", true, function(value) window:SetDescriptionsVisible(value) end)
layout:Toggle("SetLauncherVisible()", true, function(value) window:SetLauncherVisible(value) end)
layout:Button("SetOpen(false)", "Test", function()
    window:SetLauncherVisible(true)
    window:SetOpen(false)
    task.delay(2, function() if not window.destroyed then window:SetOpen(true) end end)
end)
layout:Dropdown("SetToggleKey()", {"RightShift", "RightControl"}, "RightShift", function(value) window:SetToggleKey(Enum.KeyCode[value]) end)
layout:Button("RequestClose()", "Confirm", function() window:RequestClose() end)
layout:Button("Destroy()", "Confirm", function()
    window:OpenList("Destroy test window?", {
        {title = "Cancel", action = function() window:CloseModal() end},
        {title = "Destroy", action = function() window:Destroy() end},
    }, true)
end)
local appearance = tabs.Window:AddSection("Appearance methods")
appearance:Dropdown("SetTheme()", library.ThemeNames, "Graphite", function(value) window:SetTheme(value) end)
appearance:Dropdown("SetPalette()", library.PaletteNames, "Graphite", function(value) window:SetPalette(value) end)
appearance:Dropdown("SetPattern()", library.PatternNames, "Solid", function(value) window:SetPattern(value) end)
appearance:Slider("SetBackgroundIntensity()", 0, 100, 5, 85, function(value) window:SetBackgroundIntensity(value/100) end)
appearance:Slider("SetGlassStrength()", 0, 100, 5, 85, function(value) window:SetGlassStrength(value/100) end)
appearance:Toggle("SetPatternMotion()", true, function(value) window:SetPatternMotion(value) end)
appearance:Toggle("SetAnimations()", true, function(value) window:SetAnimations(value) end)
appearance:Slider("SetAnimationSpeed()", 0.25, 4, 0.25, 1, function(value) window:SetAnimationSpeed(value) end)
appearance:Slider("SetCornerRadius()", 0, 24, 1, 12, function(value) window:SetCornerRadius(value) end)
appearance:Dropdown("SetFont()", {"Default", "Builder Sans", "Gotham", "Source Sans", "Arial", "Nunito", "Roboto Mono"}, "Default", function(value) window:SetFont(value) end)
appearance:Toggle("SetCompactText()", false, function(value) window:SetCompactText(value) end)
appearance:Toggle("SetAutoHide()", false, function(value) window:SetAutoHide(value) end)
appearance:ColorPicker("SetAccentColor()", orange, function(color) window:SetAccentColor(color) end)
appearance:ColorPicker("SetSurfaceColor()", Color3.fromRGB(22, 22, 23), function(color) window:SetSurfaceColor(color) end)

local search = tabs.Search:AddSection("Search / OpenList")
search:Button("Search()", "Test", function() window:Search() end, {Description = "Search controls across tabs. Ctrl + K also opens search."})
search:Button("OpenList()", "Test", function()
    local entries = {}
    for i = 1, 15 do
        local value = "List item " .. i
        entries[i] = {title = value, subtitle = "Test entry", glyph = symbols.List, action = function()
            window:CloseModal(); report("OpenList", value)
        end}
    end
    window:OpenList("OpenList test", entries)
end)
search:Button("CloseModal()", "Test", function()
    window:OpenList("Closes in two seconds", {{title = "Close now", action = function() window:CloseModal() end}}, true)
    task.delay(2, function() if not window.destroyed then window:CloseModal() end end)
end)

local config = tabs.Configuration:AddSection("Settings API")
local snapshot
config:Label("The test uses isolated memory storage. It does not write settings to disk.")
config:Button("SnapshotSettings()", "Capture", function() snapshot = window:SnapshotSettings(); report("SnapshotSettings", "Captured") end)
config:Button("ApplySettings()", "Restore", function() if snapshot then window:ApplySettings(snapshot); report("ApplySettings", "Restored") else report("ApplySettings", "Capture first") end end)
config:Button("QueueSave()", "Test", function() window:QueueSave(); report("QueueSave", "Requested") end)
config:Button("FlushSettings()", "Test", function() window:FlushSettings(); report("FlushSettings", "Requested") end)
config:Dropdown("SetSettingsScope()", {"Per account", "For all accounts"}, "Per account", function(value) window:SetSettingsScope(value); report("SetSettingsScope", value) end)
config:Button("Saved configurations", "Open", function() window:Select(settings) end)
config:Label("Test Create, Load, Overwrite, Refresh and Autoload in Settings. Session options are not exercised.")

local icons = tabs.Icons:AddSection("IconNames / Symbols")
local icon = "star"
icons:Label("All canonical icon names")
icons:Dropdown("IconNames", library.IconNames, icon, function(value) icon = value; report("IconNames", value) end)
icons:Button("Notify / Icon", "Test", function() window:Notify({Title = "Icon test", Text = icon, Icon = icon}) end)
icons:Label("Symbols.Layers = " .. tostring(symbols.Layers))
local media = tabs.Media:AddSection("Image / ImageGrid")
local picture = media:Image("Image", "rbxthumb://type=AvatarHeadShot&id=1&w=150&h=150", {Height = 130})
local samples = {}
for i = 1, 15 do
    samples[i] = {Id = "test" .. i, Title = "Image " .. i, Subtitle = "Test item", Image = "rbxthumb://type=AvatarHeadShot&id=" .. i .. "&w=150&h=150"}
end
local gallery = media:ImageGrid("ImageGrid / Multiple", samples, function(ids) report("ImageGrid", names(ids)) end, {Multiple = true, PageSize = 6})
local mediaMethods = tabs.Media:AddSection("Media methods")
mediaMethods:Button("Image.Set()", "Test", function() picture.Set("rbxthumb://type=AvatarHeadShot&id=2&w=150&h=150") end)
mediaMethods:Button("Image / Fallback", "Test", function() picture.Set("") end)
mediaMethods:Button("ImageGrid.Get()", "Test", function() report("ImageGrid.Get", names(gallery.Get())) end)
mediaMethods:Button("ImageGrid.Set()", "Test", function() gallery.Set({"test1", "test4"}) end)
mediaMethods:Button("ImageGrid.Clear()", "Test", function() gallery.Clear() end)
mediaMethods:Toggle("ImageGrid.SetSelectedOnly()", false, function(value) gallery.SetSelectedOnly(value) end)
mediaMethods:Button("ImageGrid.SetSearch()", "Test", function() gallery.SetSearch("Image 1") end)
mediaMethods:Button("ImageGrid.SetItems()", "Test", function() gallery.SetItems(samples) end)
mediaMethods:Button("ImageGrid.SetPage()", "Test", function() gallery.SetSearch(""); gallery.SetPage(2) end)
local samplePart = Instance.new("Part")
samplePart.Shape = Enum.PartType.Ball
samplePart.Size = Vector3.new(4, 4, 4)
samplePart.Color = orange
local viewport = mediaMethods:Viewport("Viewport / Static model", samplePart, {Height = 150})
samplePart:Destroy()
mediaMethods:Button("Viewport.Clear()", "Test", function() viewport.Clear() end)
mediaMethods:Button("Viewport.Set()", "Test", function()
    local part = Instance.new("Part")
    part.Size = Vector3.new(3, 4, 2)
    part.Color = blue
    viewport.Set(part)
    part:Destroy()
end)
window:Select(tabs.Dropdown)
window:Notify({Kind = "Success", Title = "Graphite test ready", Text = "Select a component tab to test its API."})
return window
