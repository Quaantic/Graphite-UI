local Library = {
    ThemeNames = table.freeze(table.clone(themeNames)),
    PaletteNames = table.freeze(table.clone(themeNames)),
    PatternNames = table.freeze(table.clone(patternNames)),
    IconLicense = "https://lucide.dev/license",
    IconNames = table.freeze({"alert", "bolt", "bookmark", "box", "calendar", "cards", "cart", "chart", "chat", "check", "chevron", "clock", "close", "code", "coin", "compass", "controls", "crown", "download", "eye", "file", "flag", "flame", "folder", "gamepad", "gift", "heart", "info", "inventory", "key", "layers", "leaf", "link", "list", "lock", "mail", "map", "minus", "monitor", "notice", "overview", "palette", "pause", "phone", "pin", "play", "plus", "priority", "resize", "search", "settings", "shield", "shop", "sidebar", "sort", "sparkles", "sprout", "star", "swords", "target", "teleport", "terminal", "trophy", "upload", "user", "users", "webhook"}),
    Symbols = table.freeze({Home = "overview", Bell = "notice", Farm = "sprout", Quest = "star", GameModes = "gamepad", AutoEquip = "shield", Events = "calendar", Teleports = "teleport", Themes = "palette", MapPin = "pin", Alert = "alert", Bolt = "bolt", Bookmark = "bookmark", Box = "box", Calendar = "calendar", Cards = "cards", Cart = "cart", Chart = "chart", Chat = "chat", Check = "check", Chevron = "chevron", Clock = "clock", Close = "close", Code = "code", Coin = "coin", Compass = "compass", Controls = "controls", Crown = "crown", Download = "download", Eye = "eye", File = "file", Flag = "flag", Flame = "flame", Folder = "folder", Gamepad = "gamepad", Gift = "gift", Heart = "heart", Info = "info", Inventory = "inventory", Key = "key", Layers = "layers", Leaf = "leaf", Link = "link", List = "list", Lock = "lock", Mail = "mail", Map = "map", Minus = "minus", Monitor = "monitor", Notice = "notice", Overview = "overview", Palette = "palette", Pause = "pause", Phone = "phone", Pin = "pin", Play = "play", Plus = "plus", Priority = "priority", Resize = "resize", Search = "search", Settings = "settings", Shield = "shield", Shop = "shop", Sidebar = "sidebar", Sort = "sort", Sparkles = "sparkles", Sprout = "sprout", Star = "star", Swords = "swords", Target = "target", Teleport = "teleport", Terminal = "terminal", Trophy = "trophy", Upload = "upload", User = "user", Users = "users", Webhook = "webhook"}),
}

function Library:ColorText(value: string, color: Color3): string
    local escaped = value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    return string.format('<font color="#%02X%02X%02X">%s</font>', math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255), escaped)
end


local function addConfigControls(window, settingsTab)
    local store = window.settingsStore
    local saved = settingsTab:AddSection("Saved configurations")
    local createSection = settingsTab:AddSection("Create configuration")
    local autoloadSection = settingsTab:AddSection("Account autoload")
    local input = createSection:Input("Config name", "", function() end)
    local selected, chooser
    local status
    local autoloadLabel
    local function report(copy, kind, title)
        if window.destroyed then return end
        status.Text = copy
        if kind then window:Notify({Kind = kind, Title = title or "Configurations", Text = copy}) end
    end
    local function refresh(reset: boolean?, announceFailure: boolean?)
        local names = store.ListConfigs(window.settingsScope)
        local autoload = store.GetAutoload(window.settingsScope)
        autoloadLabel.Text = autoload and "Autoload: " .. autoload or "Autoload: None"
        if not names then
            report("Could not read the config list.", announceFailure and "Error" or nil)
            return nil
        end
        if reset or (selected and not table.find(names, selected)) then
            selected = autoload and table.find(names, autoload) and autoload or nil
        end
        chooser.SetOptions(names, selected or "")
        return names
    end
    local function run(action)
        return function()
            if window.configBusy or window.destroyed then return end
            window.configBusy = true
            local ok, reason = pcall(action)
            window.configBusy = false
            if not ok and not window.destroyed then
                report("Could not complete the config action.", "Error")
                warn("[Graphite] Config action failed: " .. tostring(reason))
            end
        end
    end
    chooser = saved:Dropdown("Saved config", {}, "", function(value)
        selected = value ~= "" and value or nil
        if selected then report("Selected " .. selected .. ".") end
    end, {AllowEmpty = true, Placeholder = "Select a config"})
    local function createConfig(autoload: boolean)
        local name, reason = store.SaveConfig(window.settingsScope, input.GetDraft(), window:SnapshotSettings(), false)
        if not name then report(reason, "Warning", "Create config"); return end
        selected = name
        local assigned = autoload and store.SetAutoload(window.settingsScope, name)
        refresh()
        if assigned then
            report("Created " .. name .. " and enabled autoload.", "Success", "Config created")
        elseif autoload then
            report("Created " .. name .. ". Could not set autoload.", "Warning", "Config created")
        else
            report("Created " .. name .. ".", "Success", "Config created")
        end
    end
    createSection:Button("Create config", "Create", run(function() createConfig(false) end))
    createSection:Button("Create as autoload", "Create & set", run(function() createConfig(true) end))
    saved:Button("Load selected config", "Load", run(function()
        if not selected then report("Select a config to load.", "Warning"); return end
        local profile, name = store.LoadConfig(window.settingsScope, selected)
        if not profile then refresh(); report("Could not load the selected config.", "Error"); return end
        window:CloseModal(true)
        window:ApplySettings(profile)
        window:QueueSave()
        report("Loaded " .. (name or selected) .. ".", "Success", "Config loaded")
    end))
    saved:Button("Overwrite selected config", "Overwrite", run(function()
        if not selected then report("Select a config to overwrite.", "Warning"); return end
        local scope, target = window.settingsScope, selected
        window:OpenList("Overwrite " .. target .. "?", {
            {title = "Keep existing config", action = function() window:CloseModal() end},
            {title = "Overwrite with current settings", glyph = "upload", action = run(function()
                window:CloseModal()
                if window.settingsScope ~= scope then return end
                local name, reason = store.SaveConfig(scope, target, window:SnapshotSettings(), true)
                if not name then refresh(); report(reason, "Error", "Overwrite config"); return end
                report("Updated " .. name .. ".", "Success", "Config overwritten")
            end)},
        })
    end))
    saved:Button("Refresh list", "Refresh", run(function()
        local names = refresh(false, true)
        if names then
            report(#names == 1 and "1 saved config." or tostring(#names) .. " saved configs.", "Info", "List refreshed")
        end
    end))
    autoloadSection:Button("Autoload selected config", "Set", run(function()
        local name = selected
        if not name then report("Select a config for autoload.", "Warning"); return end
        if not store.SetAutoload(window.settingsScope, name) then report("Could not set autoload.", "Error"); return end
        refresh()
        report(name .. " will load for this account next time.", "Success", "Autoload enabled")
    end))
    autoloadSection:Button("Clear account autoload", "Clear", run(function()
        if not store.SetAutoload(window.settingsScope, nil) then report("Could not clear autoload.", "Error"); return end
        refresh()
        report("Autoload cleared for this account.", "Info", "Autoload cleared")
    end))
    autoloadLabel = autoloadSection:Label("")
    status = saved:Label("Create or select a saved config.")
    window.refreshConfigs = refresh
    refresh(true)
end

local function addThemeControls(window, themes)
    local section = themes:AddSection("Custom themes", {Collapsible = false})
    local store = window.settingsStore
    if not store then section:Label("Named themes require local file storage."); return end
    local selected = ""
    local nameField = section:Input("Theme name", "", function() end)
    local picker = section:Dropdown("Saved theme", {}, "", function(value) selected = value end, {AllowEmpty = true, Placeholder = "Select a theme"})
    local function report(kind, message)
        window:Notify({Kind = kind, Title = "Custom themes", Text = message})
    end
    local function refresh()
        local names = store.ListThemes(window.settingsScope)
        if not names then report("Error", "Could not read saved themes."); return end
        if not table.find(names, selected) then selected = "" end
        picker.SetOptions(names, selected)
    end
    local function capture()
        local ui = window:SnapshotSettings().ui
        local appearance = {}
        for _, key in ipairs({"palette", "accent", "surface", "pattern", "glass", "patternMotion", "backgroundIntensity", "font", "compactText", "radius"}) do
            appearance[key] = ui[key]
        end
        return {version = 1, ui = appearance}
    end
    local function save(name, overwrite)
        local saved, reason = store.SaveTheme(window.settingsScope, name, capture(), overwrite)
        if not saved then report("Warning", reason or "Could not save theme."); return end
        selected = saved
        refresh()
        report("Success", "Saved " .. saved .. ".")
    end
    section:Button("Save current theme", "Save", function() save(nameField.GetDraft(), false) end)
    section:Button("Load selected theme", "Load", function()
        if selected == "" then report("Warning", "Select a theme first."); return end
        local profile = store.LoadTheme(window.settingsScope, selected)
        local ui = profile and profile.ui
        if type(ui) ~= "table" then report("Error", "Theme unavailable."); return end
        if type(ui.palette) ~= "string" or not window:SetPalette(ui.palette) then
            window.paletteName, window.surfaceTint = nil, nil
            setPalette(window, window.settingsBaseTheme)
            window.surfacePicker.Set(window.style.theme.background)
            window.themeSelector.Set("Graphite", true)
        end
        local tint, accent = configColor(ui.surface), configColor(ui.accent)
        if tint then window:SetSurfaceColor(tint) end
        if accent then window:SetAccentColor(accent) end
        if type(ui.pattern) == "string" then window:SetPattern(ui.pattern) end
        if configNumber(ui.backgroundIntensity) then window:SetBackgroundIntensity(ui.backgroundIntensity) end
        if configNumber(ui.glass) then window:SetGlassStrength(ui.glass) end
        if type(ui.patternMotion) == "boolean" then window:SetPatternMotion(ui.patternMotion) end
        if type(ui.compactText) == "boolean" then window:SetCompactText(ui.compactText) end
        if type(ui.font) == "string" then window:SetFont(ui.font) end
        if configNumber(ui.radius) then window:SetCornerRadius(ui.radius) end
        window.syncSettingControls()
        window:QueueSave()
        report("Success", "Loaded " .. selected .. ".")
    end)
    section:Button("Overwrite selected theme", "Overwrite", function()
        if selected == "" then report("Warning", "Select a theme first."); return end
        local target, scope = selected, window.settingsScope
        window:OpenList("Overwrite " .. target .. "?", {
            {title = "Cancel", action = function() window:CloseModal() end},
            {title = "Overwrite theme", action = function()
                window:CloseModal()
                if scope == window.settingsScope then save(target, true) end
            end},
        })
    end)
    section:Button("Refresh themes", "Refresh", refresh)
    refresh()
    window.refreshThemes = refresh
end

function Library:CreateWindow(options: WindowOptions?)
    local settings = options or {}
    local parent = settings.Parent
    if not parent then
        local player = Players.LocalPlayer
        local deadline = os.clock() + 10
        while not player and os.clock() < deadline do
            task.wait(0.1)
            player = Players.LocalPlayer
        end
        assert(player, "UI library requires a Roblox client with a LocalPlayer.")
        local instance = player:WaitForChild("PlayerGui", math.max(0.1, deadline - os.clock()))
        assert(instance and instance:IsA("PlayerGui"), "PlayerGui is not available.")
        parent = instance
    end
    local window = Window.new(parent, settings.Title, settings)
    window:StartSession(settings)
    local themes = window:AddTab("Themes", "palette", {Dock=true})
    local presets = themes:AddSection("Theme presets", {Collapsible = false})
    window.themeSelector = presets:Dropdown("Theme", themeNames, "Graphite", function(name)
        window:SetTheme(name)
    end, {Description = "Applies the theme's colors, accent, and matching background."})
    local patterns = themes:AddSection("Background", {Collapsible=false})
    window.patternSelector = patterns:Dropdown("Background style", patternNames, "Solid", function(name)
        window:SetPattern(name)
    end)
    patterns:Label("Choose a background without changing your accent or interface colors.")
    window.backgroundSlider = patterns:Slider("Background intensity", 0, 100, 5, 85, function(value)
        window:SetBackgroundIntensity(value / 100)
    end, {Description = "Blends the pattern into the theme across the window and sidebar."})
    local glass = themes:AddSection("Glass and motion", {Collapsible=false})
    local glassSlider = glass:Slider("Glass strength",0,100,5,85,function(value) window:SetGlassStrength(value/100) end)
    local motionToggle = glass:Toggle("Animate background",true,function(value) window:SetPatternMotion(value) end)
    glass:Label("Glass strength controls how much of the background shows through cards and controls.")
    local settingsTab = window:AddTab("Settings", "settings", {Dock=true})
    local ui = settingsTab:AddSection("UI", {Collapsible=false})
    local scaleSlider = ui:Slider("UI size",0,1,0.01,uiScaleToSlider(window.uiScale),function(value) window:SetUIScale(sliderToUIScale(value)) end,
        {Description = "Normalized 0–1; actual scale 0.25–0.95."})
    window.scaleSlider = scaleSlider
    ui:Button("Restore size","Restore",function() window:ResetSize() end)
    local bindButton
    bindButton = ui:Button("Change bind", window.toggleKeys[1] and window.toggleKeys[1].Name or "Set key",function()
        if not UserInputService.KeyboardEnabled then
            window:OpenList("Choose a toggle key", {{title="Right Shift",action=function() window:SetToggleKey(Enum.KeyCode.RightShift); bindButton.Text="RightShift"; window:CloseModal() end},{title="Right Ctrl",action=function() window:SetToggleKey(Enum.KeyCode.RightControl); bindButton.Text="RightControl"; window:CloseModal() end}})
            return
        end
        if window.bindCapture then window.bindCapture=nil; bindButton.Text=window.toggleKeys[1].Name; return end
        bindButton.Text="Press a key"
        window.bindCapture=function(key)
            if key then window:SetToggleKey(key) end
            bindButton.Text=window.toggleKeys[1].Name
        end
    end)
    local animationToggle = ui:Toggle("Animations",window.style.animations,function(value) window:SetAnimations(value) end)
    local speedSlider = ui:Slider("Animation speed",0.25,4,0.25,window.style.animationSpeed,function(value) window:SetAnimationSpeed(value) end)
    local launcherToggle = ui:Toggle("Show floating button", window.launcherEnabled, function(value)
        window:SetLauncherVisible(value)
    end, {Description = "Shows the draggable reopen button when minimized. Without it, use your shortcut or a two-finger tap."})
    window.autoHideToggle = ui:Toggle("Auto Hide UI", window.autoHide, function(value)
        window:SetAutoHide(value)
    end, {Description = "Start minimized the next time this UI runs."})
    ui:Button("Kill Hub","Unload",function() window:RequestClose() end)
    local session = settingsTab:AddSection("Session", {Collapsible = false})
    window.sessionSection = session
    window.teleportToggle = session:Toggle("Auto Execute on Teleport", false, function(value)
        window:SetAutoExecuteOnTeleport(value)
    end, {Description = "Runs the developer-provided TeleportScript after teleporting. Requires queue_on_teleport support."})
    window.rejoinToggle = session:Toggle("Auto Rejoin", false, function(value)
        window:SetAutoRejoin(value)
    end, {Description = "Reconnects after disconnecting, with up to five spaced attempts."})
    window:SetAutoExecuteOnTeleport(settings.AutoExecuteOnTeleport == true)
    window:SetAutoRejoin(settings.AutoRejoin == true)
    local display = settings.DisplayControls == false and ui or settingsTab:AddSection("Display")
    local descriptionsToggle = display:Toggle("Descriptions", window.descriptionsVisible, function(value) window:SetDescriptionsVisible(value) end)
    local navigationToggle = display:Toggle("Show tab bar", not window.navigationHidden, function(value) window:SetTabBarVisible(value) end)
    local noticeSelector = display:Dropdown("Notification position", {
        "TopLeft", "TopCenter", "TopRight", "BottomLeft", "BottomCenter", "BottomRight",
    }, window.notificationPosition, function(value) window:SetNotificationPosition(value) end)
    local colors = (settings.AppearanceInThemes and themes or settingsTab):AddSection("Appearance")
    window.compactTextToggle = colors:Toggle("Compact text", window.style.compactText, function(value)
        window:SetCompactText(value)
    end, {Description = "Reduces the space around short text and keeps wrapped text readable."})
    window.fontSelector = colors:Dropdown("Font", uiFontNames, window.style.fontChoice, function(value)
        window:SetFont(value)
    end, {Description = "Changes the typeface across the interface."})
    local radiusSlider = colors:Slider("Corner radius", 0, 24, 1, window.style.cornerRadius, function(value) window:SetCornerRadius(value) end)
    window.accentPicker = colors:ColorPicker("Accent color",window.style.theme.accent,function(color) window:SetAccentColor(color) end)
    window.surfacePicker = colors:ColorPicker("Surface tint",window.style.theme.background,function(color) window:SetSurfaceColor(color) end)
    if type(settings.DefaultTheme) == "string" and themePresets[settings.DefaultTheme] then
        window:SetTheme(settings.DefaultTheme)
        if settings.Theme and typeof(settings.Theme.accent) == "Color3" then window:SetAccentColor(settings.Theme.accent) end
    end
    window.launcherToggle = launcherToggle
    window.descriptionsToggle = descriptionsToggle
    window.navigationToggle = navigationToggle
    window.settingsStore = makeSettingsStore(settings, Players.LocalPlayer)
    window.savedControls, window.loadedValues = {}, {}
    local storage = settings.ConfigurationControls == false and nil or settingsTab:AddSection("Saving", {Collapsible = false})
    local startupNotice
    if window.settingsStore then
        window.settingsScope = window.settingsStore.Scope
        window.settingsBaseTheme = table.clone(window.style.theme)
        window.settingsDefaultKeys = table.clone(window.toggleKeys)
        window.settingsDefaults = window:SnapshotSettings()
        window.syncSettingControls = function()
            launcherToggle.Set(window.launcherEnabled, true)
            descriptionsToggle.Set(window.descriptionsVisible, true)
            navigationToggle.Set(not window.navigationHidden, true)
            noticeSelector.Set(window.notificationPosition, true)
            radiusSlider.Set(window.style.cornerRadius, true)
            animationToggle.Set(window.style.animations, true)
            motionToggle.Set(window.patternMotion ~= false, true)
            speedSlider.Set(window.style.animationSpeed, true)
            scaleSlider.Set(uiScaleToSlider(window.uiScale), true)
            glassSlider.Set(window.glassStrength * 100, true)
            bindButton.Text = window.toggleKeys[1].Name
        end
        if storage then window.scopeSelector = storage:Dropdown("Save scope", {"Per account", "For all accounts"}, window.settingsScope, function(scope)
            window:SetSettingsScope(scope)
            if window.refreshThemes then window.refreshThemes() end
        end)
        window.settingsStatus = storage:Label("Changes save automatically.") end
        if not storage then window.settingsStatus = {Text=""} end
        if settings.ConfigurationControls ~= false then addConfigControls(window, settingsTab) end
        if settings.CustomThemes then addThemeControls(window, themes) end
        local autoload = settings.ConfigurationControls ~= false and window.settingsStore.GetAutoload(window.settingsScope)
        local profile = autoload and window.settingsStore.LoadConfig(window.settingsScope, autoload)
        if profile then
            window:ApplySettings(profile)
            window.settingsStatus.Text = "Autoloaded " .. autoload .. "."
            startupNotice = {Kind = "Success", Title = "Autoload", Text = window.settingsStatus.Text}
        else
            profile = window.settingsStore.Load(window.settingsScope)
            if profile then window:ApplySettings(profile) else window:QueueSave() end
            if autoload then
                window.settingsStatus.Text = "Autoload unavailable. Using regular settings."
                startupNotice = {Kind = "Warning", Title = "Autoload", Text = window.settingsStatus.Text}
            elseif profile then
                window.settingsStatus.Text = "Saved settings loaded."
            end
        end
    else
        if settings.CustomThemes then addThemeControls(window, themes) end
        if storage then storage:Label(settings.SaveSettings == false and "Automatic saving is disabled for this window." or "Automatic saving requires file storage in this environment.") end
    end
    window:SetOpen(settings.OpenOnLoad ~= false and not window.autoHide)
    if window.isOpen and startupNotice then window:Notify(startupNotice) end
    return window
end

return Library

