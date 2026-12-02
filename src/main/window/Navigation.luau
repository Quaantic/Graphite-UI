function Window:CloseModal(immediate: boolean?)
    self:HideTooltip()
    self:CloseDropdown()
    local wasList = self.entries ~= nil and self.panel.Visible
    self.modalToken = (self.modalToken or 0) + 1
    local token = self.modalToken
    self.firstResult = nil
    self.entries = nil
    for index = 1, self.visibleResults do self.resultRows[index].action = nil end
    self.query:ReleaseFocus()
    if self.closeColorPicker then
        self:ReleasePointer()
        self.closeColorPicker()
        immediate = true
    end
    if wasList and self.modal.Visible and not immediate and self.style.animations then
        animate(self.panelScale, 0.16, {Scale = 0.97}, Enum.EasingStyle.Quad)
        animate(self.panel, 0.16, {Position = UDim2.new(0.5, 0, 0.5, 8)})
        animate(self.modal, 0.16, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, function()
            if not self.destroyed and self.modalToken == token then self.modal.Visible = false end
        end)
    else
        self.modal.Visible = false
        animate(self.modal, 0, {BackgroundTransparency = 0.38})
    end
end

function Window:MoveSearchSelection(delta: number, target: number?, skipScroll: boolean?, force: boolean?)
    if not self.entries or self.visibleResults == 0 then self.firstResult = nil; return end
    local chosen = math.clamp(target or ((self.searchIndex or 1) + delta), 1, self.visibleResults)
    local previous = self.searchIndex
    self.searchIndex = chosen
    self.firstResult = self.resultRows[chosen].action
    local theme = self.style.theme
    local function paint(index)
        local item = self.resultRows[index]
        if not item or index > self.visibleResults then return end
        local active = index == chosen
        local duration = force and 0 or 0.14
        animate(item.button, duration, {BackgroundColor3 = active and theme.accentSurface or theme.rail, BackgroundTransparency = active and 0 or 1})
        animate(item.stroke, duration, {Transparency = active and 0.45 or 1, Color = theme.accent})
        item.arrow.TextColor3 = active and theme.accent or self.style.textColors.Muted
    end
    if force then
        for index = 1, self.visibleResults do paint(index) end
    elseif previous ~= chosen then
        if previous then paint(previous) end
        paint(chosen)
    end
    if not skipScroll then
        local item = self.resultRows[chosen].button
        local factor = math.max(0.01, self.openScale.Scale * self.panelScale.Scale)
        local y = (item.AbsolutePosition.Y - self.results.AbsolutePosition.Y) / factor + self.results.CanvasPosition.Y
        local view = self.results.AbsoluteWindowSize.Y / factor
        local top = self.results.CanvasPosition.Y
        local goal = top
        if y < top then goal = y elseif y + item.AbsoluteSize.Y / factor > top + view then goal = y + item.AbsoluteSize.Y / factor - view end
        if goal ~= top then self.results.CanvasPosition = Vector2.new(0, math.max(0, goal)) end
    end
end

function Window:RenderResults()
    if not self.entries then return end
    local query = string.lower(self.query.Text):match("^%s*(.-)%s*$") or ""
    local words = {}
    for word in query:gmatch("%S+") do table.insert(words, word) end
    local matches = {}
    for index, entry in ipairs(self.entries) do
        local match = true
        for _, word in ipairs(words) do if not string.find(entry.searchText, word, 1, true) then match = false; break end end
        if match then
            local title = string.lower(entry.title)
            local score = query == "" and 0 or title == query and 3 or title:sub(1, #query) == query and 2 or string.find(title, query, 1, true) and 1 or 0
            table.insert(matches, {entry = entry, index = index, score = score})
        end
    end
    table.sort(matches, function(a, b) if a.score == b.score then return a.index < b.index end return a.score > b.score end)
    local count = self.showAllListResults and #matches or math.min(#matches, 80)
    local theme = self.style.theme
    for index = 1, count do
        local entry = matches[index].entry
        local row = self.resultRows[index]
        if not row then
            local itemIndex = index
            local item = create("TextButton", self.results, {
                Text = "", Size = UDim2.new(1, -2, 0, 48), BackgroundColor3 = theme.rail,
                BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = index,
            })
            round(item, 8)
            local stroke = create("UIStroke", item, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = theme.accent, Transparency = 1, Thickness = 1})
            local tile = frame(item, theme.control, {Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(8, 9)})
            round(tile, 7)
            local name = text(item, "TextLabel", "", 15, {
                Position = UDim2.fromOffset(48, 4), Size = UDim2.new(1, -90, 0, 22), TextXAlignment = Enum.TextXAlignment.Left,
            })
            local path = text(item, "TextLabel", "", 12, {
                Position = UDim2.fromOffset(48, 25), Size = UDim2.new(1, -90, 0, 18),
                TextColor3 = self.style.textColors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
            })
            local arrow = text(item, "TextLabel", "›", 22, {
                Position = UDim2.new(1, -34, 0, 0), Size = UDim2.fromOffset(26, 48), TextColor3 = self.style.textColors.Muted,
            })
            row = {button = item, stroke = stroke, tile = tile, name = name, path = path, arrow = arrow}
            self.resultRows[index] = row
            item.Activated:Connect(function()
                local action = row.action
                if self.entries and action then action() end
            end)
            item.MouseEnter:Connect(function() if self.entries and row.action then self:MoveSearchSelection(0, itemIndex, true) end end)
            item.SelectionGained:Connect(function() if self.entries and row.action then self:MoveSearchSelection(0, itemIndex, true) end end)
        end
        row.action = entry.action
        row.name.Text = entry.title
        row.path.Text = entry.subtitle or "Action"
        local glyph = entry.glyph or "controls"
        if row.glyph ~= glyph then
            if row.glyphHolder then row.glyphHolder:Destroy() end
            local _, holder = icon(row.tile, glyph, self.style.textColors.Muted, 16, UDim2.fromOffset(7, 7))
            row.glyphHolder = holder
            row.glyph = glyph
        end
        row.button.Visible = true
    end
    for index = count + 1, self.visibleResults do
        local row = self.resultRows[index]
        row.action = nil
        row.button.Visible = false
    end
    self.visibleResults = count
    self.noResults.Visible = count == 0
    self.resultHeading.Text = query == "" and (self.isGlobalSearch and "QUICK NAVIGATION" or "AVAILABLE ACTIONS") or "SEARCH RESULTS"
    self.resultFooter.Text = string.format("%d%s results   •   ↑ ↓ Navigate   •   Enter Select   •   Esc Close", count, #matches > count and "+" or "")
    self.results.CanvasPosition = Vector2.zero
    self:MoveSearchSelection(0, 1, true, true)
end

function Window:OpenList(title: string, entries: {ListEntry}, showAll: boolean?)
    self:CloseModal(true)
    self.panel.Visible = true
    self.isGlobalSearch = title == "Search controls"
    self.showAllListResults = showAll == true
    self.entries = table.create(#entries)
    for index, entry in ipairs(entries) do
        self.entries[index] = { title = entry.title, subtitle = entry.subtitle, glyph = entry.glyph,
            searchText = string.lower(entry.title .. " " .. (entry.subtitle or "")), action = entry.action }
    end
    self:ReleasePointer()
    self.modalTitle.Text = self.isGlobalSearch and "Quick search" or title
    self.query.PlaceholderText = self.isGlobalSearch and "Find a tab or control..." or "Find an action..."
    self.query.Text = ""
    self.panel.Position = UDim2.new(0.5, 0, 0.5, self.style.animations and 12 or 0)
    animate(self.panelScale, 0, {Scale = self.style.animations and 0.965 or 1})
    self.modal.BackgroundTransparency = 1
    self.modal.Visible = true
    animate(self.panel, 0.26, {Position = UDim2.fromScale(0.5, 0.5)})
    animate(self.panelScale, 0.26, {Scale = 1}, Enum.EasingStyle.Quart)
    animate(self.modal, 0.22, {BackgroundTransparency = 0.38})
    self:RenderResults()
    if UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled then self.query:CaptureFocus() end
end

function Window:Search()
    local entries = {}
    for _, tab in ipairs(self.tabs) do
        table.insert(entries, { title = tab.name, subtitle = "Tab  /  Navigation", glyph = tab.glyph or "overview", action = function() self:CloseModal(); self:Select(tab) end })
    end
    for _, record in ipairs(self.records) do
        if record.searchable ~= false and record.title:match("%S") then
            table.insert(entries, {
                title = record.title, subtitle = record.tab.name .. "  /  " .. (record.section.title or "Controls"), glyph = "controls",
                action = function()
                    self:CloseModal()
                    self:Select(record.tab)
                    local wasCollapsed = record.section.collapsed
                    record.section:SetCollapsed(false)
                    local function reveal()
                        if self.destroyed or self.active ~= record.tab or not record.row.Parent then return end
                        self:StopTabScroll(record.tab, false)
                        local page = record.tab.page
                        local topOffset = (record.row.AbsolutePosition.Y - page.AbsolutePosition.Y) / self.uiScale + page.CanvasPosition.Y - 12
                        animate(page, 0.26, {CanvasPosition = Vector2.new(0, math.clamp(topOffset, 0, math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y)))})
                        record.row.BackgroundColor3 = self.style.theme.accentSurface
                        record.row.BackgroundTransparency = 0.3
                        animate(record.row, 0.70, {BackgroundTransparency = 1})
                    end
                    if wasCollapsed and self.style.animations then
                        task.delay(0.30 / self.style.animationSpeed, reveal)
                    else
                        task.defer(reveal)
                    end
                end,
            })
        end
    end
    self:OpenList("Search controls", entries)
end

function Window:StopTabScroll(tab, keepTarget: boolean)
    tab.scrollTicket = (tab.scrollTicket or 0) + 1
    if tab.restoringScroll then
        tab.restoringScroll = false
        animate(tab.page, 0, {CanvasPosition = tab.page.CanvasPosition})
    end
    if not keepTarget then tab.pendingScroll = nil end
end

function Window:ScheduleTabScroll(tab)
    if tab.pendingScroll == nil or tab.restoringScroll or self.active ~= tab or not self.isOpen then return end
    tab.scrollTicket = (tab.scrollTicket or 0) + 1
    local ticket = tab.scrollTicket
    task.delay(0.12, function()
        if self.destroyed or not self.isOpen or self.active ~= tab or tab.scrollTicket ~= ticket then return end
        local page = tab.page
        local requested = tab.pendingScroll
        if requested == nil or page.AbsoluteWindowSize.Y <= 0 then return end
        local maximum = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y)
        if requested > 0 and maximum == 0 then return end
        local goal = math.min(requested, maximum)
        local distance = math.abs(goal - page.CanvasPosition.Y)
        local duration = distance > 1 and math.clamp(0.24 + distance / 2400, 0.24, 0.58) or 0
        tab.restoringScroll = true
        animate(page, duration, {CanvasPosition = Vector2.new(0, goal)}, Enum.EasingStyle.Cubic, function()
            if self.destroyed or tab.scrollTicket ~= ticket then return end
            tab.restoringScroll = false
            tab.pendingScroll = nil
            self.tabOffsets[tab.name] = math.max(0, page.CanvasPosition.Y)
        end, Enum.EasingDirection.InOut)
    end)
end

function Window:RestoreNavigation(activeName, offsets)
    table.clear(self.tabOffsets)
    if type(offsets) == "table" then
        for name, position in pairs(offsets) do
            if type(name) == "string" and configNumber(position) and position >= 0 then
                self.tabOffsets[name] = position
            end
        end
    end
    self.pendingTabName = type(activeName) == "string" and activeName ~= "" and activeName or nil
    self.restoredTabSelected = false
    local target
    for _, tab in ipairs(self.tabs) do
        self:StopTabScroll(tab, false)
        tab.pendingScroll = self.tabOffsets[tab.name] or 0
        if tab.name == self.pendingTabName then target = tab end
    end
    if target then
        self.pendingTabName = nil
        self.restoredTabSelected = true
        self:Select(target, true)
    elseif self.active then
        self:ScheduleTabScroll(self.active)
    end
end

function Window:PaintTabSurface(tab, duration: number)
    local palette = self.style.theme
    local selected = self.active == tab
    local hovering = tab.hovering == true
    local textured = self.patternName ~= "Solid" and self.backgroundIntensity > 0
    local transparency = textured and ((selected or hovering) and 0.15 or 0.88) or 0
    animate(tab.button, duration, {BackgroundColor3 = selected and palette.accentSurface or hovering and palette.control or palette.rail,
        BackgroundTransparency = transparency})
    if tab.stroke then
        animate(tab.stroke, duration, {Color = selected and palette.accent or palette.line,
            Transparency = selected and 0.65 or hovering and 0.40 or 1})
    end
end

function Window:Select(tab, preserveRestore: boolean?)
    self:CloseDropdown()
    self:ReleasePointer()
    local changed = self.active ~= tab
    local pending = self.pendingTabName
    if changed and self.active then self:StopTabScroll(self.active, true) end
    if not preserveRestore then self.pendingTabName = nil end
    if changed and tab.pendingScroll == nil then tab.pendingScroll = self.tabOffsets[tab.name] end
    self.active = tab
    self.title.Text = tab.name
    for _, candidate in ipairs(self.tabs) do
        local selected = candidate == tab
        candidate.page.Visible = selected
        self:PaintTabSurface(candidate, 0.19)
        local tint = selected and self.style.textColors.NavigationActive or self.style.textColors.Navigation
        candidate.button.TextColor3 = tint
        if candidate.caption then candidate.caption.TextColor3 = tint end
        tintIcon(candidate.iconParts, tint)
        candidate.marker.Visible = selected
        if selected and changed then
            candidate.marker.Size = UDim2.fromOffset(3, 6)
            candidate.marker.Position = UDim2.new(0, 3, 0.5, -3)
            animate(candidate.marker, 0.24, {Size = UDim2.fromOffset(3, 22), Position = UDim2.new(0, 3, 0.5, -11)})
        end
    end
    if changed then
        animate(tab.grid, 0, {Position = UDim2.fromOffset(pageContentInset + (self.style.animations and 4 or 0), 0)})
        animate(tab.grid, 0.30, {Position = UDim2.fromOffset(pageContentInset, 0)}, Enum.EasingStyle.Quart)
    end
    self:ScheduleTabScroll(tab)
    if not preserveRestore and (changed or pending) then self:QueueSave() end
end

function Window:AddTab(name: string, iconName: string?, options: TabOptions?)
    for _, existingTab in ipairs(self.tabs) do if existingTab.name == name then return existingTab end end
    local palette = self.style.theme
    local tab = setmetatable({ owner = self, name = name, glyph = iconName, sections = {}, preferredColumns = options and options.Columns }, Tab)
    iconName = resolveIcon(iconName)
    tab.glyph = iconName
    local namedIcon = iconName ~= nil
    tab.button = button(self.nav, namedIcon and "" or name, UDim2.fromOffset(118, 40), function()
        self:CloseModal()
        self:Select(tab)
    end, true)
    tab.button.LayoutOrder = name == "Themes" and 10000 or name == "Settings" and 10001 or #self.tabs + 1
    tab.button.TextXAlignment = Enum.TextXAlignment.Left
    polish(tab.button, 1, 0.85)
    local navStroke = outline(tab.button)
    navStroke.Transparency = 1
    tab.stroke = navStroke
    tab.button.MouseEnter:Connect(function() tab.hovering = true; self:PaintTabSurface(tab, 0.16) end)
    tab.button.MouseLeave:Connect(function() tab.hovering = false; self:PaintTabSurface(tab, 0.16) end)
    if namedIcon and iconName then
        tab.iconParts = icon(tab.button, iconName, self.style.textColors.Navigation, 16, UDim2.new(0, 12, 0.5, -8))
        tab.caption = text(tab.button, "TextLabel", name, 13, {
            Position = UDim2.fromOffset(35, 0), Size = UDim2.new(1, -41, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Active = false,
        })
    else
        create("UIPadding", tab.button, { PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 6) })
    end
    if options and options.Dock then tab.docked = true; table.insert(self.dockedTabs, tab) end
    tab.marker = frame(tab.button, palette.accent, { Size = UDim2.fromOffset(3, 20), Position = UDim2.new(0, 3, 0.5, -10) })
    round(tab.marker, 2)
    bindAccent(self.style, tab.marker, function(object, color) object.BackgroundColor3 = color end)
    tab.page = scrollingFrame(self.pages, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = 3, ScrollBarImageTransparency = 0.15, Visible = false,
    })
    local grid = frame(tab.page, palette.background, {
        Position = UDim2.fromOffset(pageContentInset, 0), Size = UDim2.new(1, -2 * pageContentInset, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    create("UIPadding", tab.page, { PaddingBottom = UDim.new(0, 14) })
    tab.grid = grid
    stack(grid, 12)
    tab.columns = frame(grid, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    stack(tab.columns, 12).FillDirection = Enum.FillDirection.Horizontal
    tab.columnFrames = {}
    for index = 1, 2 do
        local column = frame(tab.columns, palette.background, {
            Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = index,
        })
        stack(column, 12)
        tab.columnFrames[index] = column
    end
    tab.pendingScroll = self.tabOffsets[name]
    local page = tab.page
    page:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function() self:ScheduleTabScroll(tab) end)
    page:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function() self:ScheduleTabScroll(tab) end)
    local function recordScroll()
        if self.active ~= tab or tab.pendingScroll ~= nil or not self.isOpen then return end
        local position = page.CanvasPosition.Y
        if position < 0 or position == (self.tabOffsets[name] or 0) then return end
        self.tabOffsets[name] = position
        self:QueueSave()
    end
    local function interruptScroll()
        if self.active == tab and self.isOpen and tab.pendingScroll ~= nil then
            self:StopTabScroll(tab, false)
            recordScroll()
        end
    end
    page:GetPropertyChangedSignal("CanvasPosition"):Connect(recordScroll)
    page.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseWheel then interruptScroll() end
    end)
    page.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then interruptScroll() end
    end)
    table.insert(self.tabs, tab)
    if name == self.pendingTabName then
        self.pendingTabName = nil
        self.restoredTabSelected = true
        self:Select(tab, true)
    else
        local preferNew = not self.active or (not self.restoredTabSelected and self.active.docked and not tab.docked)
        self:Select(preferNew and tab or self.active, true)
    end
    self:Resize(true)
    return tab
end

