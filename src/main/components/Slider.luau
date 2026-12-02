local function sliderValue(value: number, minimum: number, maximum: number, step: number): number
    if value <= minimum then return minimum end
    if value >= maximum then return maximum end
    return math.clamp(minimum + math.round((value - minimum) / step) * step, minimum, maximum)
end

function Section:Slider(title: string, minimum: number, maximum: number, step: number, initial: number, onChanged: (number) -> (), options: ControlOptions?)
    assert(minimum < maximum and minimum > -math.huge and maximum < math.huge, "Slider requires a finite increasing range")
    assert(step > 0 and step < math.huge, "Slider step must be positive and finite")
    local owner = self.tab.owner
    local palette = owner.style.theme
    local row = self:Row(title, 64, options, true)
    local value = sliderValue(initial == initial and initial or minimum, minimum, maximum, step)
    local readout = text(row, "TextLabel", "", 15, {
        Size = UDim2.fromOffset(58, sliderHeaderHeight), Position = UDim2.new(1, -58, 0, 0),
        TextColor3 = palette.accent:Lerp(owner.style.textColors.Primary, 0.28),
        TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center,
    })
    bindAccent(owner.style, readout, function(object, color)
        object.TextColor3 = color:Lerp(owner.style.textColors.Primary, 0.28)
    end)
    local target = create("TextButton", row, {
        Text = "", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, sliderHeaderHeight),
        BackgroundTransparency = 1, Selectable = false, AutoButtonColor = false,
    })
    local track = frame(target, palette.rail, {
        AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, -24, 0, 8),
        Position = UDim2.new(0, 12, 0.5, 0),
    })
    round(track, 5)
    surface(track)
    local fill = frame(track, palette.accent)
    bindAccent(owner.style, fill, function(object, color) object.BackgroundColor3 = color end)
    round(fill, 5)
    polish(fill, 1, 0.76)
    local thumb = frame(track, palette.text, { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5) })
    round(thumb, 8)
    polish(thumb, 1, 0.76)
    local thumbStroke = create("UIStroke", thumb, {Color = palette.accent, Thickness = 2, Transparency = 0.3})
    bindAccent(owner.style, thumbStroke, function(object, color) animate(object, 0, {Color = color}) end)
    local hovering = false
    target.MouseEnter:Connect(function() hovering = true; animate(thumb, 0.15, {Size = UDim2.fromOffset(18, 18)}) end)
    target.MouseLeave:Connect(function() hovering = false; if not owner.pointerDrag then animate(thumb, 0.15, {Size = UDim2.fromOffset(14, 14)}) end end)
    local function redraw(animated: boolean?)
        local fraction = (value - minimum) / (maximum - minimum)
        if animated then
            animate(fill, 0.16, {Size = UDim2.fromScale(fraction, 1)})
            animate(thumb, 0.16, {Position = UDim2.fromScale(fraction, 0.5)})
        else
            animate(fill, 0, {Size = UDim2.fromScale(fraction, 1)})
            animate(thumb, 0, {Position = UDim2.fromScale(fraction, 0.5)})
        end
        readout.Text = string.format("%.6g", value)
    end
    local function set(nextValue: number, animated: boolean?, silent: boolean?)
        if not configNumber(nextValue) then return end
        nextValue = sliderValue(nextValue, minimum, maximum, step)
        if value == nextValue then return end
        value = nextValue
        redraw(animated)
        if not silent then
            if options and options.SaveKey then owner:QueueSave() end
            onChanged(value)
        end
    end
    local dragX, dragWidth
    local function move(screenX: number)
        local width = dragWidth or track.AbsoluteSize.X
        if width <= 0 then return end
        local fraction = math.clamp((screenX - (dragX or track.AbsolutePosition.X)) / width, 0, 1)
        set(minimum + fraction * (maximum - minimum), false)
    end
    target.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if owner.pointerDrag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
        dragX, dragWidth = track.AbsolutePosition.X, track.AbsoluteSize.X
        animate(thumb, 0.12, {Size = UDim2.fromOffset(20, 20)})
        local scrolling = self.tab.page.ScrollingEnabled
        self.tab.page.ScrollingEnabled = false
        owner.pointerDrag = { input = input, update = move, finish = function()
            self.tab.page.ScrollingEnabled = scrolling
            dragX, dragWidth = nil, nil
            animate(thumb, 0.15, {Size = UDim2.fromOffset(hovering and 18 or 14, hovering and 18 or 14)})
        end }
        move(input.Position.X)
    end)
    redraw()
    local handle = {Get = function() return value end, Set = function(nextValue, silent) set(nextValue, not silent, silent) end}
    trackConfig(owner, options, handle, "number")
    return handle
end



