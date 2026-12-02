-- A reusable, ordered list with direct manipulation and keyboard-friendly arrows.
function Section:Priority(title: string, initial: {string}, onChanged: ({string}) -> ())
    assert(#initial > 0, "Priority requires at least one item")
    local owner = self.tab.owner
    local theme = owner.style.theme
    local page = self.tab.page
    local row, label = self:Row(title, 0)
    local height, gap = 38, 5
    local pitch = height + gap
    local listHeight = #initial * pitch - gap
    local rankWidth = math.max(26, 10 + math.max(2, #tostring(#initial)) * 8)
    row.AutomaticSize = Enum.AutomaticSize.None
    row.Size = UDim2.new(1, 0, 0, 32 + listHeight)
    label.AutomaticSize = Enum.AutomaticSize.None
    label.Size = UDim2.new(1, 0, 0, 26)
    label.TextColor3 = owner.style.textColors.Muted
    local list = frame(row, theme.card, {Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, listHeight), BackgroundTransparency = 1})
    local ordered, original = {}, {}
    local held, activeDrag = nil, nil
    local function snapshot()
        local values = {}
        for index, item in ipairs(ordered) do values[index] = item.value end
        return values
    end
    local function layout(animated)
        for index, item in ipairs(ordered) do
            item.rank.Text = string.format("%02d", index)
            if item ~= held then
                local goal = UDim2.fromOffset(0, (index - 1) * pitch)
                if animated then animate(item.card, 0.20, {Position = goal}) else item.card.Position = goal end
            end
        end
    end
    local function reorder(item, index)
        local old = table.find(ordered, item)
        index = math.clamp(index, 1, #ordered)
        if old == index then return false end
        table.remove(ordered, old)
        table.insert(ordered, index, item)
        layout(true)
        return true
    end
    for index, value in ipairs(initial) do
        local card = frame(list, theme.control, {Position = UDim2.fromOffset(0, (index - 1) * pitch), Size = UDim2.new(1, 0, 0, height)})
        round(card, 8)
        local border = surface(card)
        registerGlass(card, 0.68)
        local grip = frame(card, theme.rail, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(10, 17), BackgroundTransparency = 1, Active = false,
        })
        local gripDots = {}
        local hovering = false
        local function highlightGrip()
            local color = hovering and theme.accent or owner.style.textColors.Muted
            for _, dot in ipairs(gripDots) do animate(dot, 0.14, {BackgroundColor3 = color}) end
        end
        for y = 0, 2 do
            for x = 0, 1 do
                local dot = frame(grip, owner.style.textColors.Muted, {
                    Size = UDim2.fromOffset(3, 3), Position = UDim2.fromOffset(x * 7, y * 7), Active = false,
                })
                round(dot, 2)
                table.insert(gripDots, dot)
            end
        end
        bindAccent(owner.style, grip, highlightGrip)
        local rank = text(card, "TextLabel", "", 12, {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0),
            Size = UDim2.fromOffset(rankWidth, 21), BackgroundColor3 = theme.accentSurface, BackgroundTransparency = 0,
            TextColor3 = theme.accent:Lerp(owner.style.textColors.Primary, 0.24), Font = Enum.Font.GothamBold,
        })
        round(rank, 6)
        bindAccent(owner.style, rank, function(object, color, background)
            object.TextColor3 = color:Lerp(owner.style.textColors.Primary, 0.24)
            object.BackgroundColor3 = background
        end)
        local labelInset = 19 + rankWidth
        text(card, "TextLabel", value, 14, {
            Position = UDim2.fromOffset(labelInset, 0), Size = UDim2.new(1, -labelInset - 34, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium,
        })
        local item = {card=card, rank=rank, value=value}
        table.insert(ordered,item); table.insert(original,item)
        local dragTarget = create("TextButton", card, {
            Name = "Reorder " .. value, Text = "", Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1, AutoButtonColor = false, Selectable = false, ZIndex = 2,
        })
        dragTarget.MouseEnter:Connect(function()
            hovering = true
            highlightGrip()
        end)
        dragTarget.MouseLeave:Connect(function()
            hovering = false
            highlightGrip()
        end)
        dragTarget.InputBegan:Connect(function(input)
            local kind = input.UserInputType
            local touch = kind == Enum.UserInputType.Touch
            if owner.pointerDrag or owner.modal.Visible or owner.closeDropdown
                or (kind ~= Enum.UserInputType.MouseButton1 and not touch) then return end
            local start = input.Position
            local startIndex = table.find(ordered, item)
            local oldScroll = page.ScrollingEnabled
            local scaleY = math.max(0.01, list.AbsoluteSize.Y / listHeight)
            local offset = (start.Y - card.AbsolutePosition.Y) / scaleY
            local drag
            local function begin()
                if owner.pointerDrag ~= drag or owner.destroyed then return end
                held = item
                animate(card, 0, {Position = card.Position})
                card.ZIndex = 4
                page.ScrollingEnabled = false
                animate(card, 0.15, {BackgroundColor3 = theme.accentSurface})
                animate(border, 0.15, {Color = theme.accent, Transparency = 0})
            end
            drag = {input = input, update = function(x, y)
                if held ~= item then
                    local distance = math.max(math.abs(x - start.X), math.abs(y - start.Y))
                    if touch then
                        if distance > 10 then owner:ReleasePointer() end
                        return
                    end
                    if distance < 4 then return end
                    begin()
                end
                local top = math.clamp((y - list.AbsolutePosition.Y) / scaleY - offset, 0, (#ordered - 1) * pitch)
                animate(card, 0, {Position = UDim2.fromOffset(0, top)})
                reorder(item, math.floor(top / pitch + 0.5) + 1)
            end, finish = function()
                activeDrag = nil
                if owner.destroyed or held ~= item then return end
                held = nil
                page.ScrollingEnabled = oldScroll
                card.ZIndex = 1
                animate(card, 0.20, {BackgroundColor3 = theme.control})
                animate(border, 0.20, {Color = theme.line, Transparency = 0.35})
                layout(true)
                if table.find(ordered, item) ~= startIndex then onChanged(snapshot()) end
            end}
            owner.pointerDrag = drag
            activeDrag = drag
            if touch then task.delay(0.18, begin) end
        end)
    end
    layout(false)
    return {
        Get = snapshot,
        Reset = function()
            if activeDrag and owner.pointerDrag == activeDrag then owner:ReleasePointer() end
            ordered = table.clone(original)
            layout(true)
            onChanged(snapshot())
        end,
    }
end

function Section:Progress(title: string, initial: number)
    local owner = self.tab.owner
    local theme = owner.style.theme
    local row = self:Row(title, 65, nil, true)
    row.Size = UDim2.new(1, 0, 0, 64)
    local readout = text(row, "TextLabel", "", 15, {Position = UDim2.new(1, -65, 0, 0), Size = UDim2.fromOffset(65, 32), TextColor3 = theme.muted, TextXAlignment = Enum.TextXAlignment.Right})
    local track = frame(row, theme.control, {Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 9), ClipsDescendants = true})
    round(track, 5)
    surface(track)
    local fill = frame(track, theme.accent, {Size = UDim2.fromScale(0, 1)})
    round(fill, 5)
    polish(fill, 1, 0.75)
    bindAccent(owner.style, fill, function(object, color) object.BackgroundColor3 = color end)
    local function set(value)
        value = bounded(value, 0, 0, 100)
        readout.Text = string.format("%d%%", math.round(value))
        animate(fill, 0.3, {Size = UDim2.fromScale(value / 100, 1)})
    end
    set(initial)
    return {Set = function(_, value) set(value) end}
end

