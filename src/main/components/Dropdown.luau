-- Inline selectors: single and multiple selection share the same layout and API.
-- All selections are local UI state; no game actions are performed here.
function Window:CloseDropdown()
    if self.inlineDropdownClose then self.inlineDropdownClose() end
    if self.closeDropdown then self.closeDropdown() end
end

local function inlineSelector(section, title: string, values: {string}, initial, onChanged, options: ControlOptions?, multiple: boolean)
    local owner = section.tab.owner
    local theme = owner.style.theme
    local style = owner.style
    local choices, allowed, selected = {}, {}, {}
    local function setChoices(nextValues)
        local nextChoices, nextAllowed = {}, {}
        for _, value in ipairs(nextValues) do
            if type(value) == "string" and value ~= "" and not nextAllowed[value] then
                nextAllowed[value] = true
                table.insert(nextChoices, value)
            end
        end
        local changed = #choices ~= #nextChoices
        if not changed then
            for index, value in ipairs(nextChoices) do
                if value ~= choices[index] then changed = true; break end
            end
        end
        choices, allowed = nextChoices, nextAllowed
        return changed
    end
    setChoices(values)
    local function assign(value)
        table.clear(selected)
        if multiple then
            if type(value) == "table" then
                for _, name in ipairs(value) do
                    if allowed[name] then selected[name] = true end
                end
            end
        elseif type(value) == "string" and allowed[value] then
            selected[value] = true
        elseif choices[1] and not (options and options.AllowEmpty) then
            selected[choices[1]] = true
        end
    end
    assign(initial)
    local function snapshot()
        local result = {}
        for _, name in ipairs(choices) do
            if selected[name] then table.insert(result, name) end
        end
        if multiple then return result end
        return result[1] or ""
    end
    local original = snapshot()
    local row, unusedLabel = section:Row(title, 0)
    unusedLabel.Visible = false
    unusedLabel.AutomaticSize = Enum.AutomaticSize.None
    row.AutomaticSize = Enum.AutomaticSize.None
    row.ClipsDescendants = true
    local headerHeight, optionHeight, optionGap, maximumRows = 44, 28, 2, 6
    local pitch = optionHeight + optionGap
    local gutter, listTop, listPadding = 8, 46, 2
    local function listHeightFor(count: number): number
        return math.max(1, count) * pitch - optionGap + 2 * listPadding
    end
    row.Size = UDim2.new(1, 0, 0, headerHeight)
    local open = false
    local setOpen
    local header = button(row, "", UDim2.new(1, -4, 0, headerHeight - 6), function() setOpen(not open) end)
    header.Position = UDim2.fromOffset(2, 3)
    styleButton(header, false)
    local nameLabel = text(header, "TextLabel", title, 15, {
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Font = Enum.Font.GothamMedium,
        TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
    })
    local summary = text(header, "TextLabel", "", 14, {
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextColor3 = style.textColors.Muted, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
    })
    local _, arrow = icon(header, "chevron", style.textColors.Muted, 16, UDim2.new(1, -18, 0.5, 0))
    if arrow then arrow.AnchorPoint = Vector2.new(0.5, 0.5) end
    local description
    local showDescription = false
    if options and options.Description and options.Description ~= "" then
        description = text(row, "TextLabel", options.Description, 12, {
            Position = UDim2.fromOffset(8, headerHeight), Size = UDim2.new(1, -16, 0, 0),
            TextColor3 = style.textColors.Muted, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Visible = false,
        })
    end
    local panel = frame(row, theme.rail, {Position = UDim2.fromOffset(2, headerHeight + 4), Size = UDim2.new(1, -4, 0, 0), Visible = false, ClipsDescendants = true})
    round(panel, 10)
    surface(panel)
    registerGlass(panel, 0.30)
    local searchBox = field(panel, "Search...", UDim2.new(1, -2 * gutter, 0, 32))
    searchBox.Position = UDim2.fromOffset(gutter, gutter)
    local listHeight = listHeightFor(math.min(maximumRows, #choices))
    local list = scrollingFrame(panel, {
        Position = UDim2.fromOffset(gutter, listTop), Size = UDim2.new(1, -2 * gutter, 0, listHeight),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        CanvasSize = UDim2.fromOffset(0, 0),
    })
    stack(list, optionGap).HorizontalAlignment = Enum.HorizontalAlignment.Center
    create("UIPadding", list, {PaddingTop = UDim.new(0, listPadding), PaddingBottom = UDim.new(0, listPadding)})
    local noResults = text(list, "TextLabel", "No matches", 13, {
        Size = UDim2.new(1, -2 * listPadding, 0, optionHeight), TextColor3 = style.textColors.Muted,
        TextYAlignment = Enum.TextYAlignment.Center, Visible = false, LayoutOrder = 0,
    })
    local footer = frame(panel, theme.rail, {
        Position = UDim2.fromOffset(gutter, listTop + listHeight + 4), Size = UDim2.new(1, -2 * gutter, 0, 34),
        BackgroundTransparency = 1, Visible = multiple,
    })
    local footerButtonWidth, footerButtonGap = 42, 5
    local footerStride = footerButtonWidth + footerButtonGap
    local countLabel = text(footer, "TextLabel", "", 13, {
        Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -3 * footerStride - 2, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = style.textColors.Muted,
    })
    local panelHeight
    local function resizeList()
        listHeight = listHeightFor(math.min(maximumRows, #choices))
        list.Size = UDim2.new(1, -2 * gutter, 0, listHeight)
        footer.Position = UDim2.fromOffset(gutter, listTop + listHeight + 4)
        panelHeight = listTop + listHeight + gutter + (multiple and 38 or 0)
        panel.Size = UDim2.new(1, -4, 0, panelHeight)
    end
    resizeList()
    local items = {}
    local function descriptionHeight()
        if not description or not showDescription then return 0 end
        local width = math.max(1, row.AbsoluteSize.X / math.max(0.01, owner.openScale.Scale) - 16)
        if width <= 1 then width = 260 end
        local bounds = TextService:GetTextSize(description.Text, description.TextSize, description.Font, Vector2.new(width, 10000))
        return math.max(description.TextSize + 4, bounds.Y + 5) + 6
    end
    local function fit(animated: boolean)
        local extra = descriptionHeight()
        if description then
            description.Visible = showDescription
            description.Size = UDim2.new(1, -16, 0, math.max(0, extra - 6))
        end
        panel.Position = UDim2.fromOffset(2, headerHeight + extra + 4)
        local height = headerHeight + extra + (open and panelHeight + 10 or 0)
        local goal = UDim2.new(1, 0, 0, height)
        if animated then
            animate(row, 0.22, {Size = goal}, Enum.EasingStyle.Quart, function()
                if not open then panel.Visible = false end
            end)
        else
            animate(row, 0, {Size = goal})
            if not open then panel.Visible = false end
        end
    end
    local function placeHeader()
        local width = header.AbsoluteSize.X / math.max(0.01, owner.openScale.Scale)
        if width <= 0 then width = 300 end
        local titleWidth = TextService:GetTextSize(title, nameLabel.TextSize, nameLabel.Font, Vector2.new(10000, 100)).X
        if titleWidth + 110 <= width - 52 then
            local left = math.ceil(titleWidth) + 24
            nameLabel.Position = UDim2.fromOffset(12, 0)
            nameLabel.Size = UDim2.fromOffset(math.ceil(titleWidth) + 4, headerHeight - 6)
            summary.Position = UDim2.fromOffset(left, 0)
            summary.Size = UDim2.new(1, -left - 38, 1, 0)
            summary.TextXAlignment = Enum.TextXAlignment.Right
        else
            nameLabel.Position = UDim2.fromOffset(12, 0)
            nameLabel.Size = UDim2.new(1, -48, 0.5, 0)
            summary.Position = UDim2.new(0, 12, 0.5, 0)
            summary.Size = UDim2.new(1, -48, 0.5, 0)
            summary.TextXAlignment = Enum.TextXAlignment.Left
        end
    end
    local function refresh()
        local listNames = {}
        for index, name in ipairs(choices) do
            local checked = selected[name] == true
            local item = items[name]
            if checked then table.insert(listNames, name) end
            if item then
                item.button.LayoutOrder = checked and index or #choices + index
                item.mark.Visible = checked
                item.box.BackgroundColor3 = checked and theme.accentSurface or theme.rail
                item.border.Color = checked and theme.accent or theme.line
                item.border.Transparency = checked and 0.12 or 0.45
                item.caption.TextColor3 = checked and theme.accent:Lerp(style.textColors.Primary, 0.28) or style.textColors.Muted
            end
        end
        local copy = #listNames > 0 and table.concat(listNames, ", ") or (options and options.Placeholder) or "None selected"
        if multiple and #listNames > 2 then copy = listNames[1] .. ", " .. listNames[2] .. " +" .. tostring(#listNames - 2) end
        summary.Text = copy
        summary.TextColor3 = #listNames > 0 and theme.accent:Lerp(style.textColors.Primary, 0.28) or style.textColors.Muted
        countLabel.Text = tostring(#listNames) .. " selected"
    end
    local function emit()
        if options and options.SaveKey then owner:QueueSave() end
        if onChanged then onChanged(snapshot()) end
    end
    local function selectValue(value)
        if not allowed[value] then return end
        if multiple then
            selected[value] = not selected[value] or nil
            refresh()
            emit()
        else
            local changed = not selected[value]
            assign(value)
            refresh()
            setOpen(false)
            if changed then emit() end
        end
    end
    local function addOption(index, value)
        local control = button(list, "", UDim2.new(1, -2 * listPadding, 0, optionHeight), function() selectValue(value) end)
        control.LayoutOrder = index
        styleButton(control, true)
        local box = frame(control, theme.rail, {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(16, 16), Active = false,
        })
        round(box, 4)
        local border = outline(box)
        local mark = frame(box, theme.accent, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Active = false})
        local parts, glyph = icon(mark, "check", theme.accent, 13, UDim2.fromScale(0.5, 0.5))
        if glyph then glyph.AnchorPoint = Vector2.new(0.5, 0.5) end
        for _, part in ipairs(parts or {}) do bindAccent(style, part, tintIconPart) end
        local caption = text(control, "TextLabel", value, 14, {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 35, 0.5, -1),
            Size = UDim2.new(1, -45, 0, 22), TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center, Active = false,
        })
        items[value] = {button = control, box = box, border = border, mark = mark, caption = caption}
    end
    local function updateOptions()
        for value, item in pairs(items) do
            if not allowed[value] then item.button:Destroy(); items[value] = nil end
        end
        for index, value in ipairs(choices) do
            if items[value] then items[value].button.LayoutOrder = index else addOption(index, value) end
        end
    end
    updateOptions()
    local function filter()
        local term = string.lower(searchBox.Text)
        local n = 0
        for _, name in ipairs(choices) do
            local visible = string.find(string.lower(name), term, 1, true) ~= nil
            items[name].button.Visible = visible
            if visible then n += 1 end
        end
        noResults.Visible = n == 0
        list.CanvasSize = UDim2.fromOffset(0, listHeightFor(n))
        list.CanvasPosition = Vector2.zero
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(filter)
    searchBox.FocusLost:Connect(function(enter)
        if not enter or not open then return end
        local first,order
        for _,name in ipairs(choices) do
            local item=items[name].button
            if item.Visible and (not order or item.LayoutOrder<order) then first,order=name,item.LayoutOrder end
        end
        if first then selectValue(first) end
    end)
    local function selectAll()
        if not multiple then return end
        local changed = false
        for _, value in ipairs(choices) do
            if not selected[value] then
                selected[value] = true
                changed = true
            end
        end
        if changed then refresh(); emit() end
    end
    local function clearSelection()
        if not multiple or next(selected) == nil then return end
        table.clear(selected)
        refresh()
        emit()
    end
    local function toggleAll()
        for _, value in ipairs(choices) do
            if not selected[value] then selectAll(); return end
        end
        clearSelection()
    end
    if multiple then
        local actions = {
            {title = "All", action = toggleAll},
            {title = "Clear", action = clearSelection},
            {title = "Done", action = function() setOpen(false) end},
        }
        for index, entry in ipairs(actions) do
            local control = button(footer, entry.title, UDim2.fromOffset(footerButtonWidth, 26), entry.action)
            control.AnchorPoint = Vector2.new(1, 0.5)
            control.Position = UDim2.new(1, -(#actions - index) * footerStride, 0.5, 0)
        end
    end
    local closeThis
    setOpen = function(value: boolean)
        if owner.destroyed or open == value then return end
        if value and owner.inlineDropdownClose and owner.inlineDropdownClose ~= closeThis then owner.inlineDropdownClose() end
        open = value
        if open then
            owner.inlineDropdownClose = closeThis
            owner.inlineDropdownSection = section
            panel.Visible = true
            searchBox.Text = ""
            filter()
        else
            if owner.inlineDropdownClose == closeThis then owner.inlineDropdownClose = nil; owner.inlineDropdownSection = nil end
            searchBox:ReleaseFocus()
        end
        if arrow then animate(arrow, 0.18, {Rotation = open and 180 or 0}) end
        fit(true)
    end
    closeThis = function() setOpen(false) end
    local lastWidth = -1
    row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        local width = math.round(row.AbsoluteSize.X / math.max(0.01, owner.openScale.Scale))
        if width == lastWidth then return end
        lastWidth = width
        placeHeader()
        fit(false)
    end)
    nameLabel:GetPropertyChangedSignal("Font"):Connect(placeHeader)
    if description then
        description:GetPropertyChangedSignal("Font"):Connect(function() fit(false) end)
        local record = owner.records[#owner.records]
        record.setDescription = function(visible)
            showDescription = visible == true
            fit(false)
        end
        showDescription = owner.descriptionsVisible
    end
    -- Keep the original button's own hover binding; selected marks update on accent changes.
    bindAccent(style, panel, function() refresh() end)
    placeHeader(); refresh(); filter(); fit(false)
    local handle = {
        Get = snapshot,
        Set = function(value, silent)
            assign(value); refresh(); if not silent then emit() end
        end,
        SetOptions = function(nextValues, value)
            if setChoices(nextValues) then
                updateOptions()
                resizeList()
                filter()
                fit(false)
            end
            if value == nil then value = snapshot() end
            assign(value)
            refresh()
        end,
        Reset = function() assign(original); refresh(); emit() end,
        SelectAll = multiple and selectAll or nil,
        Clear = clearSelection,
        SetOpen = setOpen,
    }
    trackConfig(owner, options, handle, multiple and "table" or "string")
    return handle
end

function Section:Dropdown(title: string, values: {string}, initial: string, onChanged: (string) -> (), options: ControlOptions?)
    return inlineSelector(self, title, values, initial, onChanged, options, false)
end

function Section:MultiDropdown(title: string, values: {string}, initial: {string}, onChanged: ({string}) -> (), options: ControlOptions?)
    return inlineSelector(self, title, values, initial, onChanged, options, true)
end


