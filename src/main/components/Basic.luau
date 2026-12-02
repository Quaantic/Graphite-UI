local cardInset = 10
local cardPadding = 8
local cardGap = 3
local controlInset = 4
local controlRowHeight = 40
local sliderHeaderHeight = 26
local sliderRowHeight = 54
local function centerControl(control: GuiObject, headerHeight: number?)
    control.AnchorPoint = Vector2.new(1, 0.5)
    control.Position = UDim2.new(1, -controlInset, 0, (headerHeight or controlRowHeight) / 2)
end

function Tab:AddSection(title: string, options: SectionOptions?)
    local settings = options or {}
    local palette = self.owner.style.theme
    local section = setmetatable({ tab = self, size = 0, title = title }, Section)
    local order = #self.sections + 1
    local parent = self.compact and self.grid or self.columnFrames[(order - 1) % 2 + 1]
    section.container = frame(parent, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = order, BackgroundTransparency = 1,
    })
    stack(section.container, 4)
    local collapsible = settings.Collapsible ~= false
    local heading = text(section.container, collapsible and "TextButton" or "TextLabel", "", 14, {
        Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 1,
    })
    text(heading, "TextLabel", title, 14, {
        Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, collapsible and -26 or -4, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = self.owner.style.textColors.Section,
    })
    if collapsible then
        heading.AutoButtonColor = false
        local _, indicator = icon(heading, "chevron", self.owner.style.textColors.Muted, 16, UDim2.new(1, -11, 0.5, 0))
        if indicator then indicator.AnchorPoint = Vector2.new(0.5, 0.5) end
        section.indicator = indicator
        heading.Activated:Connect(function() section:SetCollapsed(not section.collapsed) end)
    end
    section.card = frame(section.container, palette.card, {
        Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 2,
    })
    round(section.card, 10)
    surface(section.card)
    registerGlass(section.card, 0.74)
    section.content = frame(section.card, palette.card, {
        Position = UDim2.fromOffset(cardInset, cardPadding), Size = UDim2.new(1, -2 * cardInset, 0, 0),
        BackgroundTransparency = 1,
    })
    local contentLayout = stack(section.content, cardGap)
    local function fitCard()
        local h, count = 0, 0
        for _, child in ipairs(section.content:GetChildren()) do
            if child:IsA("GuiObject") and child.Visible then
                h += child.Size.Y.Offset
                count += 1
            end
        end
        h += math.max(0, count - 1) * cardGap
        if section.expandedHeight == h + 2 * cardPadding then return end
        section.content.Size = UDim2.new(1, -2 * cardInset, 0, h)
        section.expandedHeight = h + 2 * cardPadding
        if not section.collapsed then
            if section.expanding then
                -- Content may change mid-transition; retarget from its current height.
                animate(section.card, 0.24, {Size = UDim2.new(1, 0, 0, section.expandedHeight)}, Enum.EasingStyle.Quart, function()
                    if not section.collapsed then section.expanding = false; section.card.ClipsDescendants = false end
                end)
            else
                section.card.Size = UDim2.new(1, 0, 0, section.expandedHeight)
            end
        end
    end
    contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitCard)
    fitCard()
    section:SetCollapsed(collapsible and settings.Collapsed == true)
    table.insert(self.sections, section)
    return section
end

function Section:SetCollapsed(collapsed: boolean)
    if self.collapsed == collapsed then return end
    local initial = self.collapsed == nil
    local owner = self.tab.owner
    self.collapsed = collapsed
    if collapsed and owner.inlineDropdownSection == self then owner:CloseDropdown() end
    if self.indicator then animate(self.indicator, initial and 0 or 0.22, {Rotation = collapsed and 0 or 180}) end
    local height = self.expandedHeight or 24
    self.expanding = not collapsed and not initial and owner.style.animations
    if initial or not owner.style.animations then
        animate(self.card, 0, {Size = UDim2.new(1, 0, 0, collapsed and 0 or height)})
        self.card.Visible = not collapsed
        self.card.ClipsDescendants = collapsed
        return
    end
    self.card.ClipsDescendants = true
    self.card.Visible = true
    animate(self.card, 0.26, {Size = UDim2.new(1, 0, 0, collapsed and 0 or height)}, Enum.EasingStyle.Quart, function()
        if self.collapsed == collapsed then
            self.expanding = false
            self.card.Visible = not collapsed
            self.card.ClipsDescendants = collapsed
        end
    end)
end

local function addControlDescription(owner, row: GuiObject, label: TextLabel, width: number, title: string, copy: string, slider: boolean)
    local shown = false
    local description = text(row, "TextLabel", copy, 12, {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.fromOffset(0, slider and sliderRowHeight or controlRowHeight),
        TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = owner.style.textColors.Muted, Visible = false,
    })
    local setVisible
    local help = button(row, "", UDim2.fromOffset(26, 28), function() setVisible(not shown) end)
    help.Name = title .. " Description"
    styleButton(help, true)
    bindTooltip(owner, help, copy)
    local parts, glyph = icon(help, "info", owner.style.textColors.Muted, 15, UDim2.fromScale(0.5, 0.5))
    if glyph then glyph.AnchorPoint = Vector2.new(0.5, 0.5) end
    for _, part in ipairs(parts or {}) do
        bindAccent(owner.style, part, function(object, color)
            if shown then tintIconPart(object, color) end
        end)
    end
    local function place()
        local measured = math.min(label.TextBounds.X, label.AbsoluteSize.X)
        local fraction = math.clamp(measured / math.max(1, row.AbsoluteSize.X), 0, 1)
        local titleHeight = slider and sliderHeaderHeight or controlRowHeight
        help.Position = UDim2.new(fraction, 2, 0, math.floor((titleHeight - 28) / 2))
    end
    local function resizeDescription()
        local base = slider and sliderRowHeight or controlRowHeight
        local measured = TextService:GetTextSize(copy, description.TextSize, description.Font, Vector2.new(row.AbsoluteSize.X > 0 and row.AbsoluteSize.X / math.max(0.01, owner.openScale.Scale) or 300, 10000))
        local h = math.max(description.TextSize + 4, measured.Y + 4)
        description.Size = UDim2.new(1, 0, 0, h)
        row.Size = UDim2.new(1, 0, 0, base + (shown and h + 9 or 0))
    end
    local function update(visible: boolean)
        shown = visible
        description.Visible = visible
        row.AutomaticSize = Enum.AutomaticSize.None
        label.Size = UDim2.new(1, -width - 36, 0, slider and sliderHeaderHeight or controlRowHeight)
        tintIcon(parts, visible and owner.style.theme.accent or owner.style.textColors.Muted)
        resizeDescription()
        place()
    end
    row:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeDescription)
    description:GetPropertyChangedSignal("Font"):Connect(resizeDescription)
    setVisible = update
    label:GetPropertyChangedSignal("TextBounds"):Connect(place)
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
    update(owner.descriptionsVisible)
    return update
end

function Section:Row(title: string, width: number, options: ControlOptions?, slider: boolean?)
    local owner = self.tab.owner
    local palette = owner.style.theme
    self.size += 1
    local row = frame(self.content, palette.card, {
        Size = UDim2.new(1, 0, 0, slider and sliderRowHeight or controlRowHeight),
        LayoutOrder = self.size, BackgroundTransparency = 1,
    })
    if width > 0 and self.size > 1 then
        frame(row, palette.line, {
            Position = UDim2.fromOffset(2, -2),
            Size = UDim2.new(1, -4, 0, 1),
            BackgroundTransparency = 0.72,
        })
    end
    local label = text(row, "TextLabel", title, 15, {
        Size = UDim2.new(1, -width - 10, 0, slider and sliderHeaderHeight or controlRowHeight),
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
    })
    if width == 0 then
        label.Size = UDim2.new(1, 0, 0, 0)
        label.TextWrapped = true
        label.TextTruncate = Enum.TextTruncate.None
        label.AutomaticSize = Enum.AutomaticSize.Y
        row.Size = UDim2.new(1, 0, 0, 4)
        row.AutomaticSize = Enum.AutomaticSize.Y
    end
    local setDescription
    if options and options.Description and options.Description ~= "" then
        setDescription = addControlDescription(owner, row, label, width, title, options.Description, slider == true)
    end
    table.insert(owner.records, { tab = self.tab, section = self, title = title, row = row, setDescription = setDescription, searchable = true })
    return row, label
end

function Section:Label(value: string, options: LabelOptions?)
    local settings = options or {}
    local row, label = self:Row(value, 0)
    local owner = self.tab.owner
    owner.records[#owner.records].searchable = false
    local style = owner.style
    label.TextColor3 = settings.Color or (settings.Accent and style.theme.accent or style.textColors.Muted)
    if settings.Accent and not settings.Color then
        bindAccent(style, label, function(object, color) object.TextColor3 = color end)
    end
    label.RichText = settings.RichText == true
    label.AutomaticSize = Enum.AutomaticSize.None
    row.AutomaticSize = Enum.AutomaticSize.None
    label.TextYAlignment = Enum.TextYAlignment.Top
    local function fitLabel()
        local copy = label.RichText and label.Text:gsub("<[^>]+>", "") or label.Text
        local width = row.AbsoluteSize.X > 0 and row.AbsoluteSize.X / math.max(0.01, owner.openScale.Scale) or 300
        local bounds = TextService:GetTextSize(copy, label.TextSize, label.Font, Vector2.new(width, 10000))
        local padding = style.compactText and 1 or 8
        local clearance = style.compactText and 1 or 4
        local height = math.ceil(math.max(label.TextSize, bounds.Y)) + clearance
        label.Position = UDim2.fromOffset(0, padding)
        label.Size = UDim2.new(1, 0, 0, height)
        row.Size = UDim2.new(1, 0, 0, height + 2 * padding)
    end
    owner.textRows[label] = fitLabel
    label.Destroying:Once(function() owner.textRows[label] = nil end)
    label:GetPropertyChangedSignal("Text"):Connect(fitLabel)
    label:GetPropertyChangedSignal("Font"):Connect(fitLabel)
    row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitLabel)
    fitLabel()
    return label
end

function Section:Toggle(title: string, initial: boolean, onChanged: (boolean) -> (), options: ControlOptions?)
    local palette = self.tab.owner.style.theme
    local row = self:Row(title, 56, options)
    local owner = self.tab.owner
    local value = initial
    local update, set
    local control = create("TextButton", row, {
        Name = "ToggleRow", Text = "", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BackgroundColor3 = palette.control, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 1,
    })
    round(control, 7)
    control.Activated:Connect(function()
        set(not value)
    end)
    -- Keep title readable above the transparent click surface; the help button has its own hit target.
    for _, child in ipairs(row:GetChildren()) do
        if child:IsA("TextLabel") then child.ZIndex = 2; child.Active = false end
        if child:IsA("TextButton") and child ~= control then child.ZIndex = 3 end
    end
    local track = frame(control, palette.control, {
        Size = UDim2.fromOffset(36, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -controlInset, 0, controlRowHeight / 2),
        Active = false,
    })
    round(track, 12)
    polish(track, 1, 0.68)
    local trackStroke = outline(track)
    local hovering = false
    local thumb = frame(track, palette.text, { Size = UDim2.fromOffset(14, 14) })
    round(thumb, 9)
    polish(thumb, 1, 0.76)
    update = function(animated: boolean)
        local duration = animated and 0.18 or 0
        animate(trackStroke, duration, {
            Color = (hovering or value) and palette.accent or palette.line,
            Transparency = hovering and 0.12 or 0.22,
        })
        animate(control, duration, {BackgroundTransparency = hovering and 0.76 or 1})
        animate(track, duration, {BackgroundColor3 = value and palette.accent or palette.control})
        animate(thumb, duration, {Position = UDim2.fromOffset(value and 19 or 3, 3)})
    end
    control.MouseEnter:Connect(function() hovering = true; update(true) end)
    control.MouseLeave:Connect(function() hovering = false; update(true) end)
    bindAccent(owner.style, track, function() update(false) end)
    set = function(nextValue: boolean, silent: boolean?)
        if type(nextValue) ~= "boolean" or nextValue == value then return end
        value = nextValue
        update(not silent)
        if not silent then
            if options and options.SaveKey then owner:QueueSave() end
            onChanged(value)
        end
    end
    update(false)
    local handle = {Get = function() return value end, Set = set}
    trackConfig(owner, options, handle, "boolean")
    return handle
end

function Section:Button(title: string, caption: string, action: Action, options: ControlOptions?)
    local row = self:Row(title, 116, options)
    local element = button(row, caption, UDim2.fromOffset(110, 28), action)
    centerControl(element)
    styleButton(element, false, options and options.Variant)
    return element
end

function Section:Input(title: string, initial: string, onChanged: (string) -> (), options: ControlOptions?)
    local row = self:Row(title, 146, options)
    local owner = self.tab.owner
    local control = field(row, title, UDim2.fromOffset(140, 28))
    centerControl(control)
    control.Text = initial
    local value = initial
    local function set(nextValue: string, silent: boolean?)
        if type(nextValue) ~= "string" or nextValue == value then return end
        value = nextValue
        control.Text = nextValue
        if not silent then
            if options and options.SaveKey then owner:QueueSave() end
            onChanged(value)
        end
    end
    control.FocusLost:Connect(function() set(control.Text) end)
    local handle = {Get = function() return value end, GetDraft = function() return control.Text end, Set = set}
    trackConfig(owner, options, handle, "string")
    return handle
end

