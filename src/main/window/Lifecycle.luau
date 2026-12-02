local function fitAxis(viewport: number, preferred: number, minimum: number, maximum: number, maximized: boolean): number
    local available = math.max(1, math.floor(viewport))
    if maximized then return available end
    local upper = math.min(available, math.max(1, maximum))
    local lower = math.min(upper, math.max(1, minimum))
    return math.round(math.clamp(preferred, lower, upper))
end

local function fittedOrigin(origin: number, extent: number, viewport: number): number
    return math.clamp(origin, 0, math.max(0, viewport - extent))
end

local function fittedCenter(center: number, extent: number, viewport: number): number
    return fittedOrigin(center - extent / 2, extent, viewport) + math.min(extent, viewport) / 2
end

function Window:PositionLauncher(center: Vector2?)
    if self.destroyed or not self.launcher then return end
    local size = self.viewport.AbsoluteSize
    if size.X <= 0 or size.Y <= 0 then return end
    local width, height = self.launcher.Size.X.Offset, self.launcher.Size.Y.Offset
    local p = center or self.launcherCenter or Vector2.new(size.X - width / 2 - 16, size.Y / 2)
    local x = fittedCenter(p.X, width, size.X)
    local y = fittedCenter(p.Y, height, size.Y)
    self.launcher.Position = UDim2.fromOffset(x, y)
    if center or self.launcherCenter then self.launcherCenter = Vector2.new(x, y) end
end

function Window:FitWindow()
    if self.destroyed then return end
    local viewport = self.viewport.AbsoluteSize
    if viewport.X <= 0 or viewport.Y <= 0 then return end
    self:PositionLauncher()
    local scale = self.uiScale
    local gripSize = math.max(44, math.ceil(28 / scale))
    self.grip.Size = UDim2.fromOffset(gripSize, gripSize)
    local width = fitAxis(viewport.X / scale, self.preferredSize.X, self.minSize.X, self.maxSize.X, self.maximized)
    local height = fitAxis(viewport.Y / scale, self.preferredSize.Y, self.minSize.Y, self.maxSize.Y, self.maximized)
    local w, h = width * scale, height * scale
    local position = self.windowPosition
    local left = viewport.X * position.X.Scale + position.X.Offset - w / 2
    local top = viewport.Y * position.Y.Scale + position.Y.Offset - h / 2
    if self.manualOrigin and not self.maximized then left, top = self.manualOrigin.X, self.manualOrigin.Y end
    left = fittedOrigin(left, w, viewport.X)
    top = fittedOrigin(top, h, viewport.Y)
    if self.manualOrigin and not self.maximized then self.manualOrigin = Vector2.new(left, top) end
    self.shell.Size = UDim2.fromOffset(width, height)
    self.updateGripShape()
    self.shell.Position = UDim2.fromOffset(left + w / 2, top + h / 2)
    if self.Resize then self:Resize() end
end

function Window:ReleasePointer()
    local drag = self.pointerDrag
    self.pointerDrag = nil
    if drag and drag.finish then drag.finish() end
end

function Window:SetTabBarVisible(visible: boolean)
    if self.destroyed or self.navigationHidden ~= visible then return end
    self.navigationHidden = not visible
    self:QueueSave()
    if self.navigationToggle then self.navigationToggle.Set(visible, true) end
    tintIcon(self.navigationIcon, self.navigationHidden and self.style.theme.accent or self.style.textColors.Muted)
    self:Resize(true, true)
end

function Window:SetDescriptionsVisible(visible: boolean)
    if self.destroyed or self.descriptionsVisible == visible then return end
    self:CloseDropdown()
    self.descriptionsVisible = visible
    self:QueueSave()
    if self.descriptionsToggle then self.descriptionsToggle.Set(visible, true) end
    tintIcon(self.descriptionIcon, visible and self.style.theme.accent or self.style.textColors.Muted)
    for _, record in ipairs(self.records) do
        if record.setDescription then record.setDescription(visible) end
    end
end

function Window:SetMaximized(maximized: boolean)
    if self.destroyed then return end
    self:ReleasePointer()
    self.maximized = maximized
    self.grip.Visible = self.resizable and not maximized
    self:FitWindow()
end

function Window:SetSize(size: Vector2)
    if self.destroyed then return end
    local maxSize, minSize = self.maxSize, self.minSize
    self.preferredSize = Vector2.new(
        bounded(size.X, self.initialSize.X, math.min(minSize.X, maxSize.X), maxSize.X),
        bounded(size.Y, self.initialSize.Y, math.min(minSize.Y, maxSize.Y), maxSize.Y)
    )
    self:SetMaximized(false)
    self:QueueSave()
end

function Window:SetUIScale(value: number)
    if self.destroyed then return end
    self.uiScale = bounded(value, self.defaultUIScale or UI_SCALE_DEFAULT, UI_SCALE_MIN, UI_SCALE_MAX)
    if self.scaleSlider then self.scaleSlider.Set(uiScaleToSlider(self.uiScale), true) end
    self:QueueSave()
    if self.isOpen then animate(self.openScale, 0, {Scale = self.uiScale}) end
    self:FitWindow()
end

function Window:ResetSize()
    self.manualOrigin = nil
    self:SetUIScale(self.defaultUIScale or UI_SCALE_DEFAULT)
    self:SetSize(self.initialSize)
end

function Window:SetToggleKey(key: Enum.KeyCode)
    table.clear(self.toggleKeys)
    table.insert(self.toggleKeys, key)
    self:QueueSave()
end


function Window:SnapshotSettings()
    local values = table.clone(self.loadedValues)
    for key, control in pairs(self.savedControls) do values[key] = control.Read() end
    local keys = {}
    for index, key in ipairs(self.toggleKeys) do keys[index] = key.Name end
    return {version = 1, values = values, ui = {
        size = packVector(self.preferredSize), origin = packVector(self.manualOrigin), launcher = packVector(self.launcherCenter),
        scale = self.uiScale, showLauncher = self.launcherEnabled, toggleKeys = keys,
        autoHide = self.autoHide, font = self.style.fontChoice, compactText = self.style.compactText,
        autoRejoin = self.autoRejoin == true, autoExecuteOnTeleport = self.autoExecuteOnTeleport == true,
        animations = self.style.animations, speed = self.style.animationSpeed, radius = self.style.cornerRadius,
        palette = self.paletteName, accent = packColor(self.style.theme.accent), surface = packColor(self.surfaceTint),
        pattern = self.patternName, glass = self.glassStrength, patternMotion = self.patternMotion ~= false,
        backgroundIntensity = self.backgroundIntensity,
        notification = self.notificationPosition, showTabBar = not self.navigationHidden, descriptions = self.descriptionsVisible,
        activeTab = self.pendingTabName or (self.active and self.active.name), tabScroll = table.clone(self.tabOffsets),
    }}
end

function Window:FlushSettings()
    if not self.settingsStore or not self.settingsDirty or self.applyingSettings then return true end
    if self.saveThread then task.cancel(self.saveThread); self.saveThread = nil end
    local saved = self.settingsStore.Save(self.settingsScope, self:SnapshotSettings())
    self.settingsDirty = not saved
    if self.settingsStatus then self.settingsStatus.Text = saved and "Changes saved automatically." or "Could not write settings to storage." end
    if not saved and not self.saveFailure and self.isOpen and not self.closing then
        self:Notify({Kind = "Error", Title = "Autosave failed", Text = "Could not write settings to storage."})
    end
    self.saveFailure = not saved
    return saved
end

function Window:QueueSave()
    if not self.settingsStore or self.applyingSettings or self.destroyed then return end
    self.settingsDirty = true
    self.saveAt = os.clock() + 0.35
    if self.saveThread then return end
    local function flushWhenIdle()
        self.saveThread = nil
        if self.destroyed then return end
        local delay = self.saveAt - os.clock()
        if delay > 0 then self.saveThread = task.delay(delay, flushWhenIdle) else self:FlushSettings() end
    end
    self.saveThread = task.delay(0.35, flushWhenIdle)
end

function Window:ApplySettings(profile)
    self.applyingSettings = true
    self.loadedValues = type(profile.values) == "table" and profile.values or {}
    local defaults = self.settingsDefaults.ui
    local ui = type(profile.ui) == "table" and profile.ui or {}
    local function bool(key)
        local value = ui[key]
        if type(value) == "boolean" then return value end
        return defaults[key]
    end
    local function number(key)
        local value = ui[key]
        return configNumber(value) and value or defaults[key]
    end
    self:SetAnimations(bool("animations"))
    self:SetAnimationSpeed(number("speed"))
    self:SetCornerRadius(number("radius"))
    self:SetLauncherVisible(bool("showLauncher"))
    self:SetAutoHide(bool("autoHide"))
    self:SetAutoExecuteOnTeleport(bool("autoExecuteOnTeleport"))
    self:SetAutoRejoin(bool("autoRejoin"))
    self:SetCompactText(bool("compactText"))
    if not self:SetFont(ui.font) then self:SetFont(defaults.font) end
    self:SetTabBarVisible(bool("showTabBar"))
    self:SetDescriptionsVisible(bool("descriptions"))
    self:SetPatternMotion(bool("patternMotion"))
    if type(ui.palette) ~= "string" or not self:SetPalette(ui.palette) then
        self.paletteName, self.surfaceTint = nil, nil
        setPalette(self, self.settingsBaseTheme)
        self.themeSelector.Set("Graphite", true)
        self.surfacePicker.Set(self.style.theme.background)
    end
    local tint = configColor(ui.surface)
    if tint then self:SetSurfaceColor(tint) end
    local accent = configColor(ui.accent)
    if accent then self:SetAccentColor(accent) end
    self:SetBackgroundIntensity(number("backgroundIntensity"))
    if type(ui.pattern) ~= "string" or not self:SetPattern(ui.pattern) then self:SetPattern(defaults.pattern) end
    self:SetGlassStrength(number("glass"))
    if type(ui.notification) ~= "string" or not self:SetNotificationPosition(ui.notification) then
        self:SetNotificationPosition(defaults.notification)
    end
    local keys = {}
    local storedKeys = type(ui.toggleKeys) == "table" and ui.toggleKeys or defaults.toggleKeys
    for _, key in ipairs(Enum.KeyCode:GetEnumItems()) do
        if key ~= Enum.KeyCode.Unknown and table.find(storedKeys, key.Name) then
            keys[table.find(storedKeys, key.Name)] = key
        end
    end
    local validKeys = {}
    for index = 1, #storedKeys do if keys[index] then table.insert(validKeys, keys[index]) end end
    if #validKeys == 0 then validKeys = table.clone(self.settingsDefaultKeys) end
    table.clear(self.toggleKeys)
    for _, key in ipairs(validKeys) do table.insert(self.toggleKeys, key) end
    self:SetUIScale(number("scale"))
    self.manualOrigin = configVector(ui.origin)
    self.launcherCenter = configVector(ui.launcher)
    self:SetSize(configVector(ui.size) or configVector(defaults.size))
    self:RestoreNavigation(ui.activeTab, ui.tabScroll)
    self.syncSettingControls()
    for key, control in pairs(self.savedControls) do
        local ok, reason = pcall(control.Apply, self.loadedValues[key])
        if not ok then warn("[Graphite] Could not apply setting " .. key .. ": " .. tostring(reason)) end
    end
    self.applyingSettings = false
end

function Window:SetSettingsScope(scope: string)
    if not self.settingsStore or scope == self.settingsScope then return end
    if scope ~= "Per account" and scope ~= "For all accounts" then return end
    if self.configBusy then
        self.scopeSelector.Set(self.settingsScope, true)
        return
    end
    if not self:FlushSettings() or not self.settingsStore.SaveScope(scope) then
        self.scopeSelector.Set(self.settingsScope, true)
        self.settingsStatus.Text = "Could not change where settings are saved."
        if not self.saveFailure then self:Notify({Kind = "Error", Title = "Save scope", Text = self.settingsStatus.Text}) end
        return
    end
    self.settingsScope = scope
    local profile = self.settingsStore.Load(scope)
    if profile then
        self:ApplySettings(profile)
        self.settingsStatus.Text = "Saved settings loaded."
    else
        self:QueueSave()
    end
    if self.refreshConfigs then self.refreshConfigs(true) end
    self:Notify({Kind = "Info", Title = "Save scope", Text = "Now saving " .. string.lower(scope) .. "."})
end

function Window:RequestClose()
    self:OpenList("Close this window?", {
        {title = "Keep open", action = function() self:CloseModal() end},
        {title = "Close window", action = function() self:Destroy() end},
    })
end

function Window:AnimatePresentation(visible: boolean, finished: (() -> ())?)
    local duration = visible and 0.29 or 0.24
    local direction = visible and Enum.EasingDirection.Out or Enum.EasingDirection.InOut
    local targetScale = self.uiScale * (visible and 1 or 0.08)
    animate(self.openScale, duration, {Scale = targetScale}, Enum.EasingStyle.Cubic, finished, direction)
end

function Window:Destroy(immediate: boolean?)
    if self.destroyed then return end
    if immediate or not self.shell.Visible or not self.style.animations then
        self.gui:Destroy()
        return
    end
    if self.closing then return end
    self.closing = true
    self.isOpen = false
    syncPatternMotion(self)
    self.openToken = (self.openToken or 0) + 1
    self:ReleasePointer()
    self:HideTooltip()
    self.closeShield.Visible = true
    self.launcher.Visible = false
    self:AnimatePresentation(false, function()
        if not self.destroyed then self.gui:Destroy() end
    end)
end

function Window:SetOpen(visible: boolean)
    if self.destroyed or self.closing or self.isOpen == visible then return end
    self.isOpen = visible
    syncPatternMotion(self)
    self.openToken = (self.openToken or 0) + 1
    local token = self.openToken
    if visible then
        self.launcher.Visible = false
        self.closeShield.Visible = false
        local wasVisible = self.shell.Visible
        if not wasVisible then
            self.openScale.Scale = self.uiScale * (self.style.animations and 0.92 or 1)
        end
        self.shell.Visible = true
        self:FitWindow()
        syncPatternMotion(self)
        if self.active then self:ScheduleTabScroll(self.active) end
        self:AnimatePresentation(true)
    else
        if self.active then
            local tab = self.active
            if tab.pendingScroll == nil then tab.pendingScroll = self.tabOffsets[tab.name] end
            self:StopTabScroll(tab, true)
        end
        self:ReleasePointer()
        if self.bindCapture then local callback = self.bindCapture; self.bindCapture = nil; callback(nil) end
        self:CloseModal()
        local function finish()
            if self.destroyed or self.openToken ~= token then return end
            self.shell.Visible = false
            self.closeShield.Visible = false
            self.launcher.Visible = self.launcherEnabled
        end
        if self.shell.Visible then
            self.closeShield.Visible = true
            self:AnimatePresentation(false, finish)
        else
            finish()
        end
    end
end

function Window:SetLauncherVisible(enabled: boolean)
    self.launcherEnabled = enabled == true
    if self.launcherToggle then self.launcherToggle.Set(self.launcherEnabled, true) end
    self.launcher.Visible = self.launcherEnabled and self.isOpen == false and not self.shell.Visible and not self.closing
    self:QueueSave()
end

