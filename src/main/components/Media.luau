-- Media presentation components. No external requests, asset extraction or game hooks.
do
    local function imageSource(value)
        if type(value) == "number" and value > 0 and value % 1 == 0 then
            return "rbxassetid://" .. string.format("%.0f", value)
        end
        if type(value) ~= "string" or #value > 250 then return "" end
        if value:match("^%d+$") then return "rbxassetid://" .. value end
        if value:match("^rbxassetid://%d+$") or value:match("^rbxthumb://[%w=&_%-]+$")
            or value:match("^rbxasset://[%w_/%.-]+$") then return value end
        return ""
    end

    local function mediaRow(section, title, height)
        local row, heading = section:Row(title, 1)
        heading.Size = UDim2.new(1, 0, 0, 30)
        row.Size = UDim2.new(1, 0, 0, height)
        return row
    end

    local function artwork(parent, size, position, mode)
        local theme = styleFor(parent).theme
        local holder = frame(parent, theme.rail, {Size = size, Position = position, ClipsDescendants = true})
        round(holder, 8)
        local fallback = text(holder, "TextLabel", "No image", 12, {
            Size = UDim2.fromScale(1, 1), TextWrapped = true,
            TextColor3 = styleFor(holder).textColors.Muted,
        })
        local image = create("ImageLabel", holder, {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            ScaleType = mode or Enum.ScaleType.Fit, Image = "",
        })
        local function refresh()
            fallback.Visible = image.Image == "" or not image.IsLoaded
        end
        image:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)
        local function set(value, caption)
            fallback.Text = tostring(caption or "No image")
            image.Image = imageSource(value)
            refresh()
        end
        return holder, image, set
    end

    function Section:Image(title, source, options)
        options = options or {}
        local height = math.round(bounded(options.Height, 140, 48, 420))
        local row = mediaRow(self, title, height + 36)
        local _, image, set = artwork(row, UDim2.new(1, 0, 0, height), UDim2.fromOffset(0, 32), options.ScaleType)
        local function assign(value) set(value, options.Fallback) end
        assign(source)
        return {
            Get = function() return image.Image end,
            Set = assign,
            SetColor = function(color) if typeof(color) == "Color3" then image.ImageColor3 = color end end,
            SetScaleType = function(mode) if typeof(mode) == "EnumItem" and mode.EnumType == Enum.ScaleType then image.ScaleType = mode end end,
        }
    end

    function Section:ImageGrid(title, items, onChanged, options)
        options = options or {}
        local owner, theme = self.tab.owner, self.tab.owner.style.theme
        local pageSize = math.round(bounded(options.PageSize, 9, 3, 24))
        local maxColumns = math.round(bounded(options.Columns, 6, 1, 6))
        local minCardWidth = math.round(bounded(options.MinCardWidth, 78, 60, 200))
        local cardHeight = math.round(bounded(options.CardHeight, 90, 76, 200))
        local multiple = options.Multiple == true
        local row = mediaRow(self, title, 150)
        local search = field(row, "Search images...", UDim2.new(1, 0, 0, 34))
        search.Position = UDim2.fromOffset(0, 33)
        local grid = frame(row, theme.card, {Position = UDim2.fromOffset(0, 76), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0)})
        local footer = frame(row, theme.card, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32)})
        local status = text(footer, "TextLabel", "", 12, {Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -88, 1, 0), TextColor3 = owner.style.textColors.Muted})
        local entries, index, filtered, selected, slots = {}, {}, {}, {}, {}
        local page, pages, selectedOnly = 1, 1, false
        local refresh
        local previous = button(footer, "<", UDim2.fromOffset(36, 30), function() if page > 1 then page -= 1; refresh() end end)
        local nextButton = button(footer, ">", UDim2.fromOffset(36, 30), function() if page < pages then page += 1; refresh() end end)
        nextButton.AnchorPoint = Vector2.new(1, 0)
        nextButton.Position = UDim2.fromScale(1, 0)
        local function snapshot()
            local result = {}
            for _, entry in ipairs(entries) do
                if selected[entry.Id] then table.insert(result, entry.Id) end
            end
            if multiple then return result end
            return result[1]
        end
        local function emit()
            if type(onChanged) == "function" then
                local ok, reason = pcall(onChanged, snapshot())
                if not ok then warn("[Graphite] ImageGrid callback: " .. tostring(reason)) end
            end
        end
        local function assign(value)
            table.clear(selected)
            if type(value) == "string" then value = {value} end
            if type(value) ~= "table" then return end
            for _, id in ipairs(value) do
                if type(id) == "string" and index[id] then
                    selected[id] = true
                    if not multiple then break end
                end
            end
        end
        local function replaceItems(values)
            table.clear(entries)
            table.clear(index)
            if type(values) ~= "table" then return end
            for _, value in ipairs(values) do
                if type(value) == "table" and type(value.Id) == "string" and value.Id ~= "" and not index[value.Id] then
                    local entry = {
                        Id = value.Id, Title = tostring(value.Title or value.Id),
                        Image = imageSource(value.Image), Subtitle = tostring(value.Subtitle or ""),
                        Color = typeof(value.Color) == "Color3" and value.Color or Color3.new(1, 1, 1),
                        Search = string.lower(tostring(value.Title or value.Id) .. " " .. value.Id .. " " .. tostring(value.Subtitle or "")),
                    }
                    index[entry.Id] = entry
                    table.insert(entries, entry)
                end
            end
        end
        local function paint(slot)
            if not slot.entry then return end
            local checked = selected[slot.entry.Id] == true
            slot.marker.Visible = checked
            slot.stroke.Color = checked and theme.accent or theme.line
            slot.stroke.Transparency = checked and 0.1 or 0.45
            slot.card.BackgroundColor3 = checked and theme.accentSurface or theme.control
        end
        for i = 1, pageSize do
            local slot = {}
            slot.card = button(grid, "", UDim2.fromOffset(100, cardHeight), function()
                if not slot.entry then return end
                local id = slot.entry.Id
                local wasSelected = selected[id] == true
                if not multiple then table.clear(selected) end
                selected[id] = not wasSelected or nil
                refresh()
                emit()
            end, true)
            slot.card.ClipsDescendants = true
            slot.stroke = outline(slot.card)
            local _, img, set = artwork(slot.card, UDim2.new(1, -8, 0, cardHeight - 40), UDim2.fromOffset(4, 4), Enum.ScaleType.Fit)
            slot.image = img
            slot.setImage = set
            slot.title = text(slot.card, "TextLabel", "", 11, {Position = UDim2.new(0, 3, 1, -33), Size = UDim2.new(1, -6, 0, 17), TextXAlignment = Enum.TextXAlignment.Center})
            slot.subtitle = text(slot.card, "TextLabel", "", 10, {Position = UDim2.new(0, 3, 1, -16), Size = UDim2.new(1, -6, 0, 13), TextColor3 = owner.style.textColors.Muted})
            slot.marker = frame(slot.card, theme.accent, {Position = UDim2.new(1, -11, 0, 5), Size = UDim2.fromOffset(6, 6), ZIndex = 3, Visible = false})
            round(slot.marker, 6)
            bindAccent(owner.style, slot.marker, function(object, color) object.BackgroundColor3 = color; paint(slot) end)
            slot.card.MouseEnter:Connect(function() if slot.entry then slot.stroke.Transparency = 0 end end)
            slot.card.MouseLeave:Connect(function() paint(slot) end)
            slots[i] = slot
        end
        local empty = text(grid, "TextLabel", "No matching items", 13, {Size = UDim2.new(1, 0, 0, 44), TextColor3 = owner.style.textColors.Muted})
        refresh = function()
            if not row.Parent then return end
            table.clear(filtered)
            local query = string.lower(search.Text)
            for _, entry in ipairs(entries) do
                if (not selectedOnly or selected[entry.Id]) and (query == "" or entry.Search:find(query, 1, true)) then
                    table.insert(filtered, entry)
                end
            end
            pages = math.max(1, math.ceil(#filtered / pageSize))
            page = math.clamp(page, 1, pages)
            local width = row.AbsoluteSize.X / math.max(0.01, owner.openScale.Scale)
            if width < 1 then width = 300 end
            local cols = math.clamp(math.floor((width + 8) / (minCardWidth + 8)), 1, maxColumns)
            local gap = 8
            local height = math.max(44, math.ceil(math.min(pageSize, math.max(0, #filtered - (page - 1) * pageSize)) / cols) * (cardHeight + gap) - gap)
            grid.Size = UDim2.new(1, 0, 0, height)
            footer.Position = UDim2.fromOffset(0, 76 + height + 5)
            local targetHeight = 76 + height + 40
            if row.Size.Y.Offset ~= targetHeight then row.Size = UDim2.new(1, 0, 0, targetHeight) end
            empty.Visible = #filtered == 0
            local selectionCount = 0
            for _ in pairs(selected) do selectionCount += 1 end
            status.Text = string.format("%d/%d | %d selected", page, pages, selectionCount)
            previous.TextTransparency = page == 1 and 0.5 or 0
            nextButton.TextTransparency = page == pages and 0.5 or 0
            for i, slot in ipairs(slots) do
                local entry = filtered[(page - 1) * pageSize + i]
                local changed = entry ~= slot.entry
                slot.entry = entry
                slot.card.Visible = entry ~= nil
                if entry then
                    local column, line = (i - 1) % cols, math.floor((i - 1) / cols)
                    slot.card.Size = UDim2.new(1 / cols, -gap * (cols - 1) / cols, 0, cardHeight)
                    slot.card.Position = UDim2.new(column / cols, gap * column / cols, 0, line * (cardHeight + gap))
                    if changed then
                        slot.title.Text, slot.subtitle.Text = entry.Title, entry.Subtitle
                        slot.setImage(entry.Image, entry.Title:sub(1, 2):upper())
                    end
                    slot.image.ImageColor3 = entry.Color
                    paint(slot)
                end
            end
        end
        replaceItems(items)
        assign(options.Selected)
        search:GetPropertyChangedSignal("Text"):Connect(function() page = 1; refresh() end)
        row:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
        refresh()
        return {
            Get = snapshot,
            Set = function(value, silent) assign(value); refresh(); if not silent then emit() end end,
            SetItems = function(values)
                local old = snapshot()
                replaceItems(values); assign(old); page = 1; refresh()
            end,
            SetSearch = function(value) search.Text = type(value) == "string" and value or ""; page = 1; refresh() end,
            SetSelectedOnly = function(value) selectedOnly = value == true; page = 1; refresh() end,
            SetItemColor = function(id, color)
                if typeof(color) ~= "Color3" or not index[id] then return false end
                index[id].Color = color; refresh(); return true
            end,
            SetPage = function(value) page = math.round(bounded(value, 1, 1, pages)); refresh() end,
            Clear = function() table.clear(selected); refresh(); emit() end,
        }
    end

end
