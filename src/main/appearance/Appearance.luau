function Window:SetAutoHide(enabled: boolean)
    if self.destroyed then return end
    self.autoHide = enabled == true
    if self.autoHideToggle then self.autoHideToggle.Set(self.autoHide, true) end
    self:QueueSave()
end

function Window:SetCompactText(enabled: boolean)
    if self.destroyed or self.style.compactText == enabled then return end
    self.style.compactText = enabled
    for _, fit in pairs(self.textRows) do fit() end
    if self.compactTextToggle then self.compactTextToggle.Set(enabled, true) end
    self:QueueSave()
end

function Window:SetFont(name: string?)
    if self.destroyed or (name ~= "Default" and not uiFonts[name]) then return false end
    if self.style.fontChoice == name then return true end
    self.style.fontChoice = name
    self:HideTooltip()
    for _, object in ipairs(self.gui:GetDescendants()) do
        local role = object:GetAttribute("GraphiteFontRole")
        if role then object.Font = fontForRole(self.style, role) end
    end
    if self.fontSelector then self.fontSelector.Set(name, true) end
    self:QueueSave()
    return true
end

function Window:SetAnimations(enabled: boolean)
    self.style.animations = enabled == true
    syncPatternMotion(self)
    self:QueueSave()
end

function Window:SetAnimationSpeed(speed: number)
    self.style.animationSpeed = bounded(speed, 1, 0.25, 4)
    self:QueueSave()
end

function Window:SetCornerRadius(radius: number)
    if self.destroyed then return end
    local style = self.style
    style.cornerRadius = bounded(radius, style.cornerRadius, 0, 24)
    self:QueueSave()
    if self.patternRoot then
        local inset = patternCornerInset(math.round(16 * style.cornerRadius / 12))
        self.patternRoot.Position = UDim2.fromOffset(inset, inset)
        self.patternRoot.Size = UDim2.new(1,-2*inset,1,-2*inset)
    end
    for corner, baseRadius in pairs(style.corners) do
        if corner.Parent then
            corner.CornerRadius = UDim.new(0, math.round(baseRadius * style.cornerRadius / 12))
        end
    end
    if self.updateGripShape then self.updateGripShape() end
end

function Window:SetAccentColor(color: Color3, surface: Color3?)
    if self.destroyed or typeof(color) ~= "Color3" then return end
    local style = self.style
    local theme = style.theme
    if style.textColors.NavigationActive == theme.accent then style.textColors.NavigationActive = color end
    if style.textColors.NotificationTitle == theme.accent then style.textColors.NotificationTitle = color end
    theme.accent = color
    self:QueueSave()
    if self.accentPicker then self.accentPicker.Set(color) end
    if self.descriptionsVisible then tintIcon(self.descriptionIcon, color) end
    if self.navigationHidden then tintIcon(self.navigationIcon, color) end
    theme.accentSurface = surface or theme.rail:Lerp(color, 0.14)
    if self.entries and self.searchIndex then self:MoveSearchSelection(0, self.searchIndex, true, true) end
    for object, apply in pairs(style.accentBindings) do
        if object.Parent then apply(object, color, theme.accentSurface) end
    end
    for _, notice in ipairs(self.notices) do
        if notice.restyle then notice.restyle(false) end
    end
    for _, tab in ipairs(self.tabs) do self:PaintTabSurface(tab, 0) end
    if self.active then
        local tab = self.active
        local tint = style.textColors.NavigationActive
        tab.button.TextColor3 = tint
        if tab.caption then tab.caption.TextColor3 = tint end
        tintIcon(tab.iconParts, tint)
    end
end

function Window:SetTheme(name: string)
    local preset = themePresets[name]
    if self.destroyed then return false end
    if not preset then return self:SetPattern(name) end
    self:SetPalette(name)
    return self:SetPattern(preset.pattern)
end

function Window:SetPalette(name: string)
    if self.destroyed or not themePresets[name] then return false end
    local preset = themePresets[name]
    self.paletteName = name
    self.surfaceTint = nil
    setPalette(self, preset)
    if self.surfacePicker then self.surfacePicker.Set(preset.background) end
    if self.themeSelector then self.themeSelector.Set(name, true) end
    return true
end

function Window:SetBackgroundIntensity(value: number)
    if self.destroyed then return end
    local current = bounded(value, 0.85, 0, 1)
    local wasVisible = self.patternRoot.Visible
    self.backgroundIntensity = current
    animate(self.patternShade, 0, {BackgroundTransparency = current})
    self.patternRoot.Visible = self.patternName ~= "Solid" and current > 0
    syncPatternMotion(self)
    if wasVisible ~= self.patternRoot.Visible then
        self:SetGlassStrength(self.glassStrength)
    else
        self:RefreshNavigationSurface()
        self:QueueSave()
    end
    if self.backgroundSlider then self.backgroundSlider.Set(current * 100, true) end
end

function Window:SetGlassStrength(value: number)
    if self.destroyed then return end
    self.glassStrength = bounded(value, 0.85, 0, 1)
    self:QueueSave()
    local textured = self.patternName ~= "Solid" and self.backgroundIntensity > 0
    self.shellGradient.Enabled = not textured
    self.style.glassAmount = textured and self.glassStrength or 0
    self:RefreshNavigationSurface()
    for _, tab in ipairs(self.tabs) do self:PaintTabSurface(tab, 0) end
    for object, refresh in pairs(self.style.glassBindings) do
        if object.Parent then refresh() end
    end
end

function Window:SetPattern(name: string)
    if self.destroyed or not table.find(patternNames, name) then return false end
    if self.patternName ~= name then
        installPattern(self, name)
        if self.patternRoot.Visible and self.isOpen and self.style.animations then
            animate(self.patternShade, 0, {BackgroundTransparency = 0})
            animate(self.patternShade, 0.28, {BackgroundTransparency = self.backgroundIntensity})
        end
    end
    self:SetGlassStrength(self.glassStrength)
    if self.patternSelector then self.patternSelector.Set(name, true) end
    return true
end

function Window:SetPatternMotion(enabled: boolean)
    self.patternMotion = enabled == true
    syncPatternMotion(self)
    self:QueueSave()
end

function Window:SetSurfaceColor(color: Color3)
    if self.destroyed or typeof(color) ~= "Color3" then return end
    self.surfaceTint = color
    if self.surfacePicker then self.surfacePicker.Set(color) end
    local hue, saturation, brightness = color:ToHSV()
    local function tone(level: number, strength: number)
        return Color3.fromHSV(hue, saturation * strength, level + 0.11 * brightness)
    end
    setPalette(self, {rail = tone(0.08, 0.43), background = tone(0.11, 0.48), card = tone(0.15, 0.52),
        control = tone(0.20, 0.55), line = tone(0.32, 0.48)})
end

function Window:SetNotificationPosition(position: NotificationPosition)
    local positions = {
        TopLeft = Vector2.new(0, 0), TopCenter = Vector2.new(0.5, 0), TopRight = Vector2.new(1, 0),
        BottomLeft = Vector2.new(0, 1), BottomCenter = Vector2.new(0.5, 1), BottomRight = Vector2.new(1, 1),
    }
    local anchor = positions[position]
    if not anchor then return false end
    local margin = self.noticeMargin
    self.notificationPosition = position
    self:QueueSave()
    self.notifications.AnchorPoint = anchor
    self.notifications.Position = UDim2.new(
        anchor.X, math.max(0, margin.X) * (1 - 2 * anchor.X),
        anchor.Y, math.max(0, margin.Y) * (1 - 2 * anchor.Y)
    )
    for _, notice in ipairs(self.notices) do
        notice.slot.LayoutOrder = anchor.Y == 1 and notice.order or -notice.order
    end
    return true
end

