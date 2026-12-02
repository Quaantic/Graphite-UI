local wheelRadius = 0.46

local function wheelCoordinates(x: number, y: number): (number, number)
    return (math.atan2(y, x) / (2 * math.pi)) % 1, math.min(1, math.sqrt(x * x + y * y))
end

local function circle(parent: Instance)
    create("UICorner", parent, { CornerRadius = UDim.new(0.5, 0) })
end

local function drawColorWheel(target: GuiObject, style)
    local resolution = 192
    local dimensions = Vector2.new(resolution, resolution)
    local image
    local ok = pcall(function()
        image = AssetService:CreateEditableImage({ Size = dimensions })
        assert(image, "Color wheel image budget unavailable")
        local pixels = buffer.create(resolution * resolution * 4)
        for y = 0, resolution - 1 do
            for x = 0, resolution - 1 do
                local dx = ((x + 0.5) / resolution - 0.5) / wheelRadius
                local dy = ((y + 0.5) / resolution - 0.5) / wheelRadius
                local distance = math.sqrt(dx * dx + dy * dy)
                local opacity = math.clamp((1 - distance) * resolution * wheelRadius + 0.5, 0, 1)
                if opacity > 0 then
                    local hue, saturation = wheelCoordinates(dx, dy)
                    local color = Color3.fromHSV(hue, saturation, 1)
                    local pixel = math.round(color.R * 255) + math.round(color.G * 255) * 256
                        + math.round(color.B * 255) * 65536 + math.round(opacity * 255) * 16777216
                    buffer.writeu32(pixels, (y * resolution + x) * 4, pixel)
                end
            end
        end
        image:WritePixelsBuffer(Vector2.zero, dimensions, pixels)
        create("ImageLabel", target, {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageContent = Content.fromObject(image),
        })
    end)
    if ok then
        style.wheelImage = image
        return
    end
    if image then image:Destroy() end
    local strips = 72
    for index = 0, strips - 1 do
        local y = 2 * ((index + 0.5) / strips) - 1
        local halfWidth = math.sqrt(1 - y * y)
        local strip = frame(target, Color3.new(1, 1, 1), {
            Position = UDim2.fromScale(0.5 - halfWidth * wheelRadius, 0.5 - wheelRadius + 2 * wheelRadius * index / strips),
            Size = UDim2.new(2 * halfWidth * wheelRadius, 0, 2 * wheelRadius / strips, 1),
        })
        local keys = table.create(17)
        for sample = 0, 16 do
            local t = sample / 16
            local hue, saturation = wheelCoordinates((2 * t - 1) * halfWidth, y)
            keys[sample + 1] = ColorSequenceKeypoint.new(t, Color3.fromHSV(hue, saturation, 1))
        end
        create("UIGradient", strip, { Color = ColorSequence.new(keys) })
    end
end

local function watchColorDrag(owner, target: GuiObject, move: (number, number) -> ())
    target.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if owner.pointerDrag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
        owner.pointerDrag = { input = input, update = move }
        move(input.Position.X, input.Position.Y)
    end)
end

local function rgbChannel(value: string, previous: number): number
    local number = tonumber(value)
    if not number or number ~= number then return previous end
    return math.round(math.clamp(number, 0, 255))
end

local function makeColorPicker(owner)
    local style = owner.style
    local palette = style.theme
    local center = Vector2.new(0.5, 0.5)
    local panel = frame(owner.modal, palette.card, {
        Size = UDim2.new(1, -24, 1, -16), Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = center, ZIndex = 2, Active = true, Visible = false,
    })
    round(panel, 14)
    surface(panel)
    create("UISizeConstraint", panel, { MaxSize = Vector2.new(300, 358) })
    local heading = text(panel, "TextLabel", "", 17, {
        Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -88, 0, 40),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = style.textColors.Heading,
    })
    local close = button(panel, "", UDim2.fromOffset(34, 32), function() owner:CloseModal() end)
    close.Position = UDim2.new(1, -44, 0, 8)
    icon(close, "close", style.textColors.Muted, 16, UDim2.fromOffset(9, 8))
    local preview = frame(panel, palette.text, {
        Position = UDim2.new(1, -68, 0, 15), Size = UDim2.fromOffset(18, 18),
    })
    circle(preview)
    preview:SetAttribute("CustomColor", true)
    outline(preview)

    local wheel = create("TextButton", panel, {
        Text = "", Position = UDim2.new(0.5, 0, 0, 42), Size = UDim2.new(1, -32, 1, -159),
        AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Selectable = false,
    })
    create("UIAspectRatioConstraint", wheel, { AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize })
    drawColorWheel(wheel, style)
    text(panel, "TextLabel", "Brightness", 12, {
        Position = UDim2.new(0, 16, 1, -113), Size = UDim2.fromOffset(66, 27),
        TextColor3 = style.textColors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
    })
    local brightnessTarget = create("TextButton", panel, {
        Text = "", Position = UDim2.new(0, 86, 1, -113), Size = UDim2.new(1, -103, 0, 27),
        BackgroundTransparency = 1, Selectable = false,
    })
    local track = frame(brightnessTarget, Color3.new(1, 1, 1), {
        Position = UDim2.fromOffset(6, 9), Size = UDim2.new(1, -12, 0, 9),
    })
    circle(track)
    local gradient = create("UIGradient", track, {})
    local function marker(parent: GuiObject, size: number)
        local point = frame(parent, palette.text, {
            Size = UDim2.fromOffset(size, size), AnchorPoint = center, ZIndex = 3,
        })
        circle(point)
        create("UIStroke", point, { Color = Color3.new(1, 1, 1), Thickness = 2 })
        return point
    end
    local wheelMarker = marker(wheel, 12)
    outline(wheelMarker)
    local brightnessMarker = marker(track, 12)
    brightnessMarker:SetAttribute("CustomColor", true)

    local fields = {}
    local channels = { "R", "G", "B" }
    local hue, saturation, brightness = 0, 0, 1
    local color = Color3.new(1, 1, 1)
    local onChanged: ((Color3) -> ())?
    local function update(nextColor: Color3)
        local changed = color ~= nextColor
        color = nextColor
        local angle = hue * 2 * math.pi
        local radius = saturation * wheelRadius
        wheelMarker.Position = UDim2.fromScale(0.5 + math.cos(angle) * radius, 0.5 + math.sin(angle) * radius)
        preview.BackgroundColor3 = color
        brightnessMarker.Position = UDim2.fromScale(brightness, 0.5)
        brightnessMarker.BackgroundColor3 = color
        gradient.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(hue, saturation, 1))
        local values = { color.R, color.G, color.B }
        for index, box in ipairs(fields) do
            box.Text = tostring(math.round(values[index] * 255))
        end
        if changed and onChanged then onChanged(color) end
    end
    local function commit()
        local red = math.round(color.R * 255)
        local green = math.round(color.G * 255)
        local blue = math.round(color.B * 255)
        local nextRed = rgbChannel(fields[1].Text, red)
        local nextGreen = rgbChannel(fields[2].Text, green)
        local nextBlue = rgbChannel(fields[3].Text, blue)
        if nextRed == red and nextGreen == green and nextBlue == blue then
            update(color)
            return
        end
        local nextColor = Color3.fromRGB(nextRed, nextGreen, nextBlue)
        local nextHue, nextSaturation, nextBrightness = nextColor:ToHSV()
        if nextSaturation > 0 then hue = nextHue end
        if nextBrightness > 0 then saturation = nextSaturation end
        brightness = nextBrightness
        update(nextColor)
    end
    for index, channel in ipairs(channels) do
        local slot = frame(panel, palette.rail, {
            Position = UDim2.new((index - 1) / 3, 16 - (index - 1) * 32 / 3, 1, -81),
            Size = UDim2.new(1 / 3, -16, 0, 32), BackgroundTransparency = 1,
        })
        local box = field(slot, "0", UDim2.fromScale(1, 1))
        box.TextXAlignment = Enum.TextXAlignment.Right
        fields[index] = box
        text(slot, "TextLabel", channel, 12, {
            Position = UDim2.fromOffset(9, 0), Size = UDim2.new(0, 16, 1, 0),
            TextColor3 = style.textColors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
        })
        box.FocusLost:Connect(function()
            if onChanged and panel.Visible then commit() end
        end)
    end
    local done = button(panel, "Done", UDim2.new(1, -32, 0, 31), function() owner:CloseModal() end)
    done.Position = UDim2.new(0, 16, 1, -41)
    watchColorDrag(owner, wheel, function(x, y)
        local size = wheel.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then return end
        local position = wheel.AbsolutePosition
        local nextHue, nextSaturation = wheelCoordinates(
            ((x - position.X) / size.X - 0.5) / wheelRadius,
            ((y - position.Y) / size.Y - 0.5) / wheelRadius
        )
        if nextSaturation > 0.001 then hue = nextHue end
        saturation = nextSaturation
        if brightness == 0 then brightness = 1 end
        update(Color3.fromHSV(hue, saturation, brightness))
    end)
    watchColorDrag(owner, brightnessTarget, function(x)
        if track.AbsoluteSize.X <= 0 then return end
        brightness = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        update(Color3.fromHSV(hue, saturation, brightness))
    end)
    return function(title: string, initial: Color3, callback: (Color3) -> ())
        color = initial
        hue, saturation, brightness = initial:ToHSV()
        update(initial)
        onChanged = callback
        heading.Text = title
        owner.closeColorPicker = function()
            for _, box in ipairs(fields) do box:ReleaseFocus() end
            commit()
            panel.Visible = false
            onChanged = nil
            owner.closeColorPicker = nil
        end
        panel.Visible = true
        panel.Position = UDim2.new(0.5, 0, 0.5, 5)
        animate(panel, 0.16, { Position = UDim2.fromScale(0.5, 0.5) })
    end
end

function Section:ColorPicker(title: string, initial: Color3, onChanged: (Color3) -> (), options: ControlOptions?)
    local owner = self.tab.owner
    local row = self:Row(title, 46, options)
    local color = initial
    local swatch
    local function set(nextColor: Color3, silent: boolean?)
        if typeof(nextColor) ~= "Color3" or color == nextColor then return end
        color = nextColor
        swatch.BackgroundColor3 = color
        if not silent then
            if options and options.SaveKey then owner:QueueSave() end
            onChanged(color)
        end
    end
    local target = button(row, "", UDim2.fromOffset(36, 36), function()
        owner:CloseModal(true)
        owner.panel.Visible = false
        if not owner.showColorPicker then owner.showColorPicker = makeColorPicker(owner) end
        owner.modal.Visible = true
        owner.showColorPicker(title, color, set)
    end, true)
    target.BackgroundTransparency = 1
    centerControl(target)
    styleButton(target, true)
    swatch = frame(target, color, {
        Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(7, 7),
    })
    circle(swatch)
    swatch:SetAttribute("CustomColor", true)
    outline(swatch)
    local handle = {Get = function() return color end, Set = function(nextColor, silent) set(nextColor, silent ~= false) end}
    trackConfig(owner, options, handle, "Color3")
    return handle
end

