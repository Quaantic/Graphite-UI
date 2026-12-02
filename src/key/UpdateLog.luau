-- Standalone modal uses the same primitives and presentation palette as KeySystem:Open.
local function updatePanel(name, options, maximum, heightScale)
    local player = Players.LocalPlayer
    local parent = player and player:FindFirstChildOfClass("PlayerGui")
    if not parent then return end
    options = type(options) == "table" and options or {}
    local previous = parent:FindFirstChild(name)
    if previous then previous:Destroy() end
    local theme = table.clone(defaultTheme)
    for key, value in pairs(type(options.Theme) == "table" and options.Theme or {}) do
        if theme[key] and typeof(value) == "Color3" then theme[key] = value end
    end
    if typeof(options.Accent) == "Color3" then theme.accent = options.Accent end
    theme.accentSurface = theme.rail:Lerp(theme.accent, 0.15)
    local gui = create("ScreenGui", parent, {
        Name = name, ResetOnSpawn = false, DisplayOrder = 101,
        IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    windowStyles[gui] = {
        theme = theme, font = Enum.Font.GothamMedium, textScale = 1,
        cornerRadius = bounded(options.CornerRadius, 12, 0, 24),
        animations = options.Animations ~= false, animationSpeed = 1,
        textColors = {Primary = theme.text, Button = theme.text, Input = theme.text, Placeholder = theme.muted},
        accentBindings = setmetatable({}, {__mode = "k"}), corners = setmetatable({}, {__mode = "k"}),
    }
    local backdrop = create("TextButton", gui, {
        Text = "", AutoButtonColor = false, Modal = true, Selectable = false,
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.38,
        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
    })
    local panel = frame(backdrop, theme.background, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.92, 0, heightScale, 0), Active = true,
    })
    create("UISizeConstraint", panel, {MaxSize = maximum})
    round(panel, 16)
    surface(panel)
    local accentLine = frame(panel, theme.accent, {Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 0, 2)})
    round(accentLine, 2)
    local function close() if gui.Parent then gui:Destroy() end end
    gui.Destroying:Once(function() windowStyles[gui] = nil end)
    return gui, panel, theme, close
end

local function updateHeader(panel, theme, options, title, subtitle)
    options = type(options) == "table" and options or {}
    local inset = 18
    if type(options.Logo) == "string" and options.Logo:find("%S") then
        local image = create("ImageLabel", panel, {Image = options.Logo, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(18, 18), Size = UDim2.fromOffset(40, 40), ScaleType = Enum.ScaleType.Fit})
        round(image, 8)
        inset = 70
    end
    text(panel, "TextLabel", title, 20, {
        Position = UDim2.fromOffset(inset, 15), Size = UDim2.new(1, -inset - 88, 0, 28),
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    })
    text(panel, "TextLabel", subtitle, 11, {
        Position = UDim2.fromOffset(inset, 44), Size = UDim2.new(1, -inset - 18, 0, 16),
        TextColor3 = theme.muted, TextXAlignment = Enum.TextXAlignment.Left,
    })
end

function KeySystem:ShowUpdating(options)
    local gui, panel, theme, close = updatePanel("QuantiumUpdating", options, Vector2.new(420, 144), 0.45)
    if not gui then return end
    updateHeader(panel, theme, options, "Updating", "Preparing the published release")
    local track = frame(panel, theme.control, {Position = UDim2.fromOffset(18, 90), Size = UDim2.new(1, -36, 0, 7)})
    round(track, 5)
    local fill = frame(track, theme.accent, {Size = UDim2.fromScale(0.35, 1)})
    round(fill, 5)
    if not options or options.Animations ~= false then
        local tween = TweenService:Create(fill, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            {Position = UDim2.fromScale(0.65, 0)})
        tween:Play()
        gui.Destroying:Once(function() tween:Cancel() end)
    end
    task.delay(60, close)
    return close
end

function KeySystem:ShowUpdateLog(notes, options)
    if type(notes) == "string" then
        if #notes > 8000 or not notes:match("%S") then return end
        notes = {{Version = "Latest release", Changes = {notes}}}
    end
    if type(notes) ~= "table" or #notes == 0 then return end
    local gui, panel, theme, close = updatePanel("QuantiumUpdateLog", options, Vector2.new(550, 440), 0.77)
    if not gui then return end
    updateHeader(panel, theme, options, "What's new", "Release notes • Published update")
    local closeButton = button(panel, "Close", UDim2.fromOffset(66, 30), close)
    closeButton.Position = UDim2.new(1, -84, 0, 16)
    local card = frame(panel, theme.card, {Position = UDim2.fromOffset(18, 76), Size = UDim2.new(1, -36, 1, -132)})
    round(card, 11)
    surface(card)
    local scroll = create("ScrollingFrame", card, {
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
        ScrollingDirection = Enum.ScrollingDirection.Y, Active = true, ScrollBarImageColor3 = theme.accent,
        Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 1, -24),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    })
    renderReleaseNotes(scroll, notes, theme, theme.accent, true)
    local done = button(panel, "Got it", UDim2.new(1, -36, 0, 34), close)
    done.Position = UDim2.new(0, 18, 1, -46)
    done:SetAttribute("GraphiteButtonTint", theme.accentSurface)
    return close
end

return KeySystem
