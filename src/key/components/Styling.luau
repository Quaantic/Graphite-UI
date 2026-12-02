local buttonStates = setmetatable({}, { __mode = "k" })
local function registerGlass(object: GuiObject, strength: number)
    local style = styleFor(object)
    if not style.glassBindings or not style.glassRoot or not object:IsDescendantOf(style.glassRoot) then
        return
    end
    local function refresh()
        animate(object, 0.18, { BackgroundTransparency = strength * (style.glassAmount or 0) })
    end
    style.glassBindings[object] = refresh
    refresh()
end

local function styleButton(element: TextButton, quiet: boolean?, variant: string?)
    local previous = buttonStates[element]
    if previous then
        previous.quiet = quiet == true
        previous.variant = variant or previous.variant
        previous.refresh(false)
        return
    end
    local style = styleFor(element)
    local theme = style.theme
    element.AutoButtonColor = false
    local state = { quiet = quiet == true, variant = variant or "Default" }
    local hover, focused, pressed = false, false, false
    local function centerPivot()
        local anchor = element.AnchorPoint
        if anchor.X == 0.5 and anchor.Y == 0.5 then
            return
        end
        local position = element.Position
        local size = element.Size
        local x, y = 0.5 - anchor.X, 0.5 - anchor.Y
        element.AnchorPoint = Vector2.new(0.5, 0.5)
        element.Position = UDim2.new(
            position.X.Scale + size.X.Scale * x,
            position.X.Offset + size.X.Offset * x,
            position.Y.Scale + size.Y.Scale * y,
            position.Y.Offset + size.Y.Offset * y
        )
    end
    local scale = create("UIScale", element, { Scale = 1 })
    local stroke = create(
        "UIStroke",
        element,
        { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1.2, Color = theme.line, Transparency = 1 }
    )
    local sheen = polish(element, 1, 0.90)
    polish(stroke, 1, 0.48)
    local function refresh(animated: boolean)
        local tint = element:GetAttribute("GraphiteButtonTint")
        local base = typeof(tint) == "Color3" and tint or theme.control
        local active = hover or focused or pressed
        local goal = {
            BackgroundColor3 = base:Lerp(pressed and theme.ink or theme.text, pressed and 0.24 or active and 0.10 or 0),
            BackgroundTransparency = state.quiet and not active and 1
                or (
                    (style.glassRoot and element:IsDescendantOf(style.glassRoot))
                        and (style.glassAmount or 0) * (pressed and 0.40 or active and 0.50 or 0.70)
                    or 0
                ),
        }
        local border = {
            Color = focused and theme.accent or active and theme.line:Lerp(theme.text, 0.25) or theme.line,
            Transparency = active and 0.12 or state.quiet and 1 or 0.28,
        }
        sheen.Enabled = not (state.quiet and not active)
        local offset = { Offset = Vector2.new(0, 0) }
        element.TextColor3 = style.textColors.Button
        local size = { Scale = pressed and 0.975 or (hover or focused) and 1.012 or 1 }
        if animated then
            animate(element, 0.14, goal)
            animate(stroke, 0.14, border)
            animate(scale, pressed and 0.10 or 0.18, size, Enum.EasingStyle.Cubic)
            animate(sheen, 0.20, offset)
        else
            for key, value in pairs(goal) do
                element[key] = value
            end
            for key, value in pairs(border) do
                stroke[key] = value
            end
            scale.Scale = size.Scale
            sheen.Offset = offset.Offset
        end
    end
    state.refresh = refresh
    if style.glassBindings and style.glassRoot and element:IsDescendantOf(style.glassRoot) then
        style.glassBindings[element] = function()
            refresh(true)
        end
    end
    buttonStates[element] = state
    bindAccent(style, element, function()
        refresh(true)
    end)
    element.MouseEnter:Connect(function()
        centerPivot()
        hover = true
        refresh(true)
    end)
    element.MouseLeave:Connect(function()
        hover, pressed = false, false
        refresh(true)
    end)
    element.SelectionGained:Connect(function()
        centerPivot()
        focused = true
        refresh(true)
    end)
    element.SelectionLost:Connect(function()
        focused, pressed = false, false
        refresh(true)
    end)
    element.InputBegan:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
            or input.KeyCode == Enum.KeyCode.ButtonA
        then
            centerPivot()
            pressed = true
            refresh(true)
        end
    end)
    element.InputEnded:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
            or input.KeyCode == Enum.KeyCode.ButtonA
        then
            pressed = false
            refresh(true)
        end
    end)
    element.Activated:Connect(function()
        pressed = false
        refresh(true)
    end)
    refresh(false)
end

local function button(parent: Instance, title: string, size: UDim2, action: Action, manual: boolean?)
    local element = text(parent, "TextButton", title, 15, {
        Size = size,
        BackgroundColor3 = styleFor(parent).theme.control,
        BackgroundTransparency = 0,
        TextColor3 = styleFor(parent).textColors.Button,
        AutoButtonColor = false,
    })
    round(element, 8)
    if not manual then
        styleButton(element)
    end
    element.Activated:Connect(action)
    return element
end

local function field(parent: Instance, placeholder: string, size: UDim2)
    local element = text(parent, "TextBox", "", 14, {
        Size = size,
        BackgroundColor3 = styleFor(parent).theme.control,
        BackgroundTransparency = 0,
        PlaceholderText = placeholder,
        PlaceholderColor3 = styleFor(parent).textColors.Placeholder,
        ClearTextOnFocus = false,
        TextColor3 = styleFor(parent).textColors.Input,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    round(element, 9)
    create("UIPadding", element, { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
    local theme = styleFor(element).theme
    element.BackgroundColor3 = theme.rail
    registerGlass(element, 0.60)
    polish(element, 1, 0.88)
    local stroke = outline(element)
    local function refresh()
        local focused = element:IsFocused()
        animate(stroke, 0.18, { Color = focused and theme.accent or theme.line, Transparency = focused and 0 or 0.22 })
        animate(element, 0.18, { BackgroundColor3 = focused and theme.card or theme.rail })
    end
    element.Focused:Connect(refresh)
    element.FocusLost:Connect(refresh)
    bindAccent(styleFor(element), element, refresh)
    return element
end

