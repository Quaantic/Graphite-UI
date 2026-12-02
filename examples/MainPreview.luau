local symbols = library.Symbols
local accent = Color3.fromRGB(255, 167, 94)
local green = Color3.fromRGB(117, 221, 165)
local blue = Color3.fromRGB(125, 180, 255)
local red = Color3.fromRGB(255, 115, 125)

local window = library:CreateWindow({
    Title = "UI Library", Subtitle = "Graphite UI / component preview", Mark = symbols.Layers,
    Id = "CustomScriptUIExample", OpenOnLoad = true,
    ToggleKeys = {Enum.KeyCode.RightShift, Enum.KeyCode.RightControl},
    InitialSize = Vector2.new(1000, 620),
    MinSize = Vector2.new(390, 300), MaxSize = Vector2.new(1280, 900),
    Font = Enum.Font.GothamMedium, TextScale = 1, CornerRadius = 12,
    Animations = true, AnimationSpeed = 1,
    Theme = {
        accent = accent, background = Color3.fromRGB(22, 22, 23),
        rail = Color3.fromRGB(17, 17, 18), card = Color3.fromRGB(28, 28, 30),
        control = Color3.fromRGB(38, 38, 40), line = Color3.fromRGB(75, 75, 78),
    },
    Notifications = {Position = "BottomRight", Offset = Vector2.new(16, 16), Width = 350, Gap = 0, MaxVisible = 4, Duration = 4, Icon = symbols.Notice},
})

local overview = window:AddTab("Overview", symbols.Overview, {Columns = 1})
local controls = window:AddTab("Controls", symbols.Controls)
local feedback = window:AddTab("Feedback", symbols.Notice)
local priorities = window:AddTab("Priority", symbols.Priority, {Columns = 1})
local iconTab = window:AddTab("Icons", symbols.Sparkles, {Columns = 1})
local themes = window:AddTab("Themes", symbols.Layers, {Dock = true})
local settings = window:AddTab("Settings", symbols.Settings, {Dock = true})

local state = {events = 0, duration = 4, progress = 40, order = {"Interface", "Notifications", "Animations", "Appearance", "Accessibility"}}
local intro = overview:AddSection("Welcome", {Collapsible = false})
local introAccent = intro:Label("INTERACTIVE COMPONENT LAB", {Color = accent})
intro:Label("UI-only sandbox. All actions affect this panel or its temporary demo state only.")
local shortcuts = intro:Label("", {RichText = true})
local function updateShortcuts(color)
    shortcuts.Text = library:ColorText("Ctrl + K", color) .. "  Search controls    /    " .. library:ColorText("Configured toggle key", color) .. "  Toggle window"
end
updateShortcuts(accent)
local live = overview:AddSection("Live session")
local status = live:Label("Ready. Interact with any component to see its callback.")
local counter = live:Label("Events: 0")
local orderStatus = live:Label("Top priority: Interface")
local function report(message)
    state.events += 1
    status.Text = message
    counter.Text = "Events: " .. tostring(state.events)
end
local function notify(title, message, color, duration)
    window:Notify({Title = title, Text = message, Kind = title == "Success" and "Success" or title == "Warning" and "Warning" or title == "Error" and "Error" or "Info", Duration = duration or state.duration})
end
intro:Button("Explore the component lab", "Open", function() window:Select(controls) end)
intro:Button("Try drag and drop", "Priority", function() window:Select(priorities) end)
live:Button("Clear event counter", "Reset", function() state.events = 0; counter.Text = "Events: 0"; status.Text = "Session counter reset." end)

-- CONTROLS / left column: selectors. Right column: UI-only feature switches.
local selectors = controls:AddSection("Selections")
selectors:Dropdown("Profile", {"Balanced", "Compact", "Detailed", "High contrast", "Minimal", "Presentation", "Reading", "Wide", "Workspace"}, "Balanced", function(value)
    report("Profile: " .. value)
end, {Description = "Single-select list. Search or choose one profile."})
local demoSelection = selectors:MultiDropdown("Components", {"Interface", "Notifications", "Animations", "Appearance", "Accessibility", "Typography", "Layout", "Feedback", "Search"}, {"Interface", "Notifications"}, function(values)
    local copy = #values > 0 and table.concat(values, ", ") or "None"
    report("Components: " .. copy)
end, {Description = "Choose several components. Selection is temporary and UI-only."})
selectors:MultiDropdown("Display options", {"Labels", "Icons", "Tooltips", "Borders", "Dividers", "Highlights"}, {"Labels", "Icons"}, function(values)
    report("Display options: " .. (#values > 0 and table.concat(values, ", ") or "None"))
end)
selectors:Button("Component selection", "Reset", function() demoSelection.Reset() end)

local toggles = controls:AddSection("Features")
toggles:Toggle("Focus mode", false, function(value) report("Demo focus: " .. tostring(value)) end)
toggles:Toggle("Show hints", true, function(value) report("Demo hints: " .. tostring(value)) end)
toggles:Toggle("Compact labels", false, function(value) report("Demo compact labels: " .. tostring(value)) end)
toggles:Toggle("Show icons", true, function(value) report("Demo icons: " .. tostring(value)) end)
toggles:Toggle("Live preview", false, function(value) report("Demo live preview: " .. tostring(value)) end)
toggles:Toggle("Highlight selection", true, function(value) report("Demo highlight: " .. tostring(value)) end)

local buttons = controls:AddSection("Buttons")
buttons:Button("Main action", "Continue", function() report("Primary action clicked."); notify("Success", "Primary button clicked (preview only).", green) end, {Description = "Animated graphite button with hover, border and press feedback."})
buttons:Button("Secondary action", "Preview", function() report("Secondary action clicked."); notify("Preview", "Secondary button clicked (preview only).", blue) end)
buttons:Button("Quiet action", "Delete", function()
    window:OpenList("Confirm demo action", {
        {title = "Cancel", action = function() window:CloseModal(); report("Action cancelled.") end},
        {title = "Confirm", action = function() window:CloseModal(); report("Demo action confirmed."); notify("Confirmed", "No real data was deleted.", red) end},
    })
end)
local inputs = controls:AddSection("Text fields")
inputs:Input("Display name", "", function(value) report(value == "" and "Display name cleared." or "Display name: " .. value) end)
inputs:Input("Workspace", "Default", function(value) report("Workspace: " .. value) end)
inputs:Dropdown("Demo quality", {"Low", "Medium", "High", "Ultra", "Custom"}, "High", function(value) report("Quality: " .. value) end)
local sliders = controls:AddSection("Sliders")
sliders:Slider("Intensity", 0, 100, 1, 65, function(value) report("Intensity: " .. value .. "%") end)
sliders:Slider("Sensitivity", 0.1, 3, 0.1, 1, function(value) report(string.format("Sensitivity: %.1f", value)) end)
sliders:Slider("Offset", -50, 50, 5, 0, function(value) report("Offset: " .. value) end, {Description = "Supports negative numbers and adjustable steps."})
local colors = controls:AddSection("Color pickers")
colors:ColorPicker("Demo color", blue, function(color) report(string.format("RGB: %d, %d, %d", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))) end)
local collapsed = controls:AddSection("Collapsible content", {Collapsed = true})
collapsed:Label("This section starts collapsed. Open and close it to test the heading transition.")
collapsed:Button("Callback test", "Run", function() report("Collapsed section button executed.") end)

local notices = feedback:AddSection("Notifications")
notices:Slider("Duration", 1, 15, 1, state.duration, function(value) state.duration = value; report("Notification duration: " .. value .. " seconds") end)
notices:Button("Success", "Show", function() notify("Success", "Everything went smoothly!", green) end)
notices:Button("Information", "Show", function() notify("Info", "This is some information for you.", blue) end)
notices:Button("Warning", "Show", function() notify("Warning", "Be careful with this next step.", accent) end)
notices:Button("Error", "Show", function() notify("Error", "Something went wrong.", red) end)
notices:Button("Persistent toast", "Pin", function() window:Notify({Title = "Pinned", Text = "Dismiss manually with the close button.", Duration = 0, Icon = symbols.Pin}) end)
notices:Button("Notification stack", "Test", function()
    notify("Success", "Everything went smoothly!", green)
    notify("Info", "This is some information for you.", blue)
    notify("Warning", "Be careful with this next step.", accent)
    notify("Error", "Something went wrong.", red)
end)
notices:Button("Repeat notification", "Test x3", function()
    for _ = 1, 3 do notify("Info", "Repeated alert preview.", blue) end
end)
local progressSection = feedback:AddSection("Progress indicators")
local progress = progressSection:Progress("Completion", state.progress)
progressSection:Slider("Set completion", 0, 100, 1, state.progress, function(value) state.progress = value; progress:Set(value); report("Completion: " .. value .. "%") end)
progressSection:Label("Move the slider to test live progress animation.")
local dialogs = feedback:AddSection("Dialogs and search")
dialogs:Button("Searchable list", "Open", function()
    local entries = {}
    for _, name in ipairs({"Alpha", "Beta", "Gamma", "Delta", "Epsilon"}) do
        table.insert(entries, {title = name, action = function() window:CloseModal(); report("Selected " .. name); notify("Selected", name, blue) end})
    end
    window:OpenList("Choose an item", entries)
end)
dialogs:Button("Global search", "Search", function() window:Search() end)

local queue = priorities:AddSection("Demo priority order", {Collapsible = false})
queue:Label("Drag the handle on the right to reorder. Changes are applied automatically.")
local currentOrder = queue:Label("Current order: " .. table.concat(state.order, " > "))
local priority = queue:Priority("Highest priority first", state.order, function(order)
    state.order = order
    currentOrder.Text = "Current order: " .. table.concat(order, " > ")
    orderStatus.Text = "Top priority: " .. order[1]
    report("Priority order updated.")
end)
queue:Button("Restore defaults", "Reset", function() priority.Reset() end)

local motion = settings:AddSection("Motion and appearance")
motion:Slider("Corner radius", 0, 24, 1, 12, function(value) window:SetCornerRadius(value) end)
local notificationSettings = settings:AddSection("Notification settings")
notificationSettings:Dropdown("Position", {"TopLeft", "TopCenter", "TopRight", "BottomLeft", "BottomCenter", "BottomRight"}, "BottomRight", function(value) window:SetNotificationPosition(value); notify("Position updated", value, blue) end)
local interface = settings:AddSection("Window controls")
interface:Toggle("Descriptions", false, function(value) window:SetDescriptionsVisible(value) end)
interface:Toggle("Show tab bar", true, function(value) window:SetTabBarVisible(value) end)
interface:Button("Maximize window", "Maximize", function() window:SetMaximized(true) end)
interface:Button("Minimize", "Hide", function() window:SetOpen(false) end)
interface:Button("Search", "Open", function() window:Search() end)
local iconSection = iconTab:AddSection("Icon catalog", {Collapsible=false})
local chosenIcon = "star"
iconSection:Label("Choose any native glyph, then preview it in a notification.")
iconSection:Dropdown("Icon", library.IconNames, chosenIcon, function(value) chosenIcon = value end)
iconSection:Button("Preview icon", "Show", function()
    window:Notify({Kind="Info",Title="Icon preview",Text=chosenIcon,Icon=chosenIcon})
end)
window:Select(controls)
notify("Showcase ready", "Try single and multiple selections.", accent)

return window
