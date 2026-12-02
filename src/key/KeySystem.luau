function KeySystem:Open(options)
    options = options or {}
    assert(type(options.Validate) == "function", "KeySystem requires a Validate callback.")
    local player = Players.LocalPlayer
    assert(player, "Graphite Access requires a local Roblox client.")
    local parent = options.Parent or player:WaitForChild("PlayerGui", 10)
    assert(parent and parent:IsA("PlayerGui"), "PlayerGui unavailable.")
    local id = options.Id or "GraphiteKeySystem"
    local previous = parent:FindFirstChild(id)
    if previous then
        previous:Destroy()
    end

    local theme = table.clone(defaultTheme)
    if type(options.Theme) == "table" then
        for key, value in pairs(options.Theme) do
            if theme[key] and typeof(value) == "Color3" then
                theme[key] = value
            end
        end
    end
    local accent = typeof(options.Accent) == "Color3" and options.Accent or theme.accent
    theme.accent = accent
    theme.accentSurface = theme.rail:Lerp(accent, 0.15)
    local textColors = {
        Primary = theme.text,
        Button = theme.text,
        Input = theme.text,
        Placeholder = theme.muted,
    }
    for key, value in pairs(options.TextColors or {}) do
        if textColors[key] and typeof(value) == "Color3" then
            textColors[key] = value
        end
    end
    local style = {
        theme = theme,
        font = options.Font or Enum.Font.GothamMedium,
        textScale = 0.95,
        cornerRadius = bounded(options.CornerRadius, 12, 0, 24),
        animations = options.Animations ~= false,
        animationSpeed = bounded(options.AnimationSpeed, 1, 0.25, 4),
        textColors = textColors,
        corners = setmetatable({}, { __mode = "k" }),
        accentBindings = setmetatable({}, { __mode = "k" }),
        iconImages = {},
    }

    if self._notificationHost and not self._notificationHost.destroyed then
        self._notificationHost.gui:Destroy()
    end
    self._notificationAppearance = {
        theme = table.clone(theme),
        font = style.font,
        cornerRadius = style.cornerRadius,
        animations = style.animations,
        animationSpeed = style.animationSpeed,
        settings = options.Notifications,
    }
    local gui = create("ScreenGui", parent, {
        Name = id,
        ResetOnSpawn = false,
        DisplayOrder = options.DisplayOrder or 100,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    pcall(function()
        gui.ScreenInsets = Enum.ScreenInsets.None
    end)
    pcall(function()
        gui.ClipToDeviceSafeArea = false
    end)
    windowStyles[gui] = style
    local blur = create("BlurEffect", Lighting, { Name = id .. "_OwnedBlur", Size = 0, Enabled = true })
    local depthBlur = create("DepthOfFieldEffect", Lighting, {
        Name = id .. "_OwnedDepthBlur",
        Enabled = false,
        NearIntensity = 0,
        FarIntensity = 0,
        FocusDistance = 0.05,
        InFocusRadius = 0,
    })
    local root = create("TextButton", gui, {
        Text = "",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(4, 8, 10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Active = true,
        Modal = true,
        Selectable = false,
    })
    local width, height = 414, 344
    local displayHeight = height
    local loadingHeight = 148
    local leftWidth = options.ShowUserInfo == false and 0 or 176
    local rightWidth = options.ShowChangelog == false and 0 or 202
    local layoutWidth = width + (leftWidth > 0 and leftWidth + 12 or 0) + (rightWidth > 0 and rightWidth + 12 or 0)
    local displayWidth = layoutWidth
    local layoutOffset = ((leftWidth > 0 and leftWidth + 12 or 0) - (rightWidth > 0 and rightWidth + 12 or 0)) / 2
    local layoutShift = create("NumberValue", gui, { Value = layoutOffset })
    local compact = false
    local updateSides
    local sideVisibility = create("NumberValue", gui, { Value = 1 })
    local panel = create("CanvasGroup", root, {
        BackgroundColor3 = theme.background,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height),
        Active = true,
        ZIndex = 2,
    })
    round(panel, 12)
    surface(panel)
    local rim = panel:FindFirstChildWhichIsA("UIStroke")
    rim.Color = accent
    rim.Thickness = 1.2
    rim.Transparency = 0.18
    local rimGradient = rim:FindFirstChildWhichIsA("UIGradient")
    rimGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(0.18, 0.18, 0.18)),
        ColorSequenceKeypoint.new(0.35, Color3.new(0.4, 0.4, 0.4)),
        ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(0.65, Color3.new(0.4, 0.4, 0.4)),
        ColorSequenceKeypoint.new(1, Color3.new(0.18, 0.18, 0.18)),
    })
    local loadingRimGradient
    local sidePanels = {}
    local scale = create("UIScale", panel, { Scale = 1 })
    local closed, busy, opening = false, false, true
    local closing = false
    local visible = true
    local activeWork
    local show
    local launcher
    local loading
    local input
    local token = 0
    local connections = {}
    local blurTween
    local blurStrength = bounded(options.BlurSize, 56, 0, 56)
    local function tweenBlur(amount, duration, finished)
        local previous = blurTween
        blurTween = nil
        if previous then
            previous:Cancel()
            previous:Destroy()
        end
        if not blur.Parent then
            if finished then
                finished()
            end
            return
        end
        blur.Enabled = true
        if not style.animations or duration <= 0 then
            blur.Size = amount
            blur.Enabled = amount > 0
            if finished then
                finished()
            end
            return
        end
        local tween = TweenService:Create(
            blur,
            TweenInfo.new(duration / style.animationSpeed, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
            { Size = amount }
        )
        blurTween = tween
        tween.Completed:Once(function(state)
            if blurTween ~= tween then
                return
            end
            blurTween = nil
            tween:Destroy()
            if state ~= Enum.PlaybackState.Completed then
                return
            end
            if amount == 0 then
                blur.Enabled = false
            end
            if finished then
                finished()
            end
        end)
        tween:Play()
    end
    local function watch(signal, fn)
        local c = signal:Connect(fn)
        table.insert(connections, c)
        return c
    end
    local borderAngle = 0
    if style.animations then
        watch(MotionRunService.Heartbeat, function(dt)
            if closed or not visible then
                return
            end
            borderAngle = (borderAngle + math.min(dt, 0.1) * 72 * style.animationSpeed) % 360
            rimGradient.Rotation = borderAngle
            if loadingRimGradient then
                loadingRimGradient.Rotation = borderAngle
            end
            for _, item in ipairs(sidePanels) do
                item.gradient.Rotation = borderAngle
            end
        end)
    end
    local hiddenInterfaces = setmetatable({}, { __mode = "k" })
    local function hideInterface(screen)
        if options.HideOtherInterfaces == false or closed or not visible or closing then
            return
        end
        if
            screen == gui
            or not screen:IsA("ScreenGui")
            or (screen.Name == "GraphiteKeyNotifications" or screen.Name == "QuantiumUpdateLog")
        then
            return
        end
        if screen.Enabled then
            hiddenInterfaces[screen] = true
            screen.Enabled = false
        end
    end
    local function hideInterfaces()
        for _, screen in ipairs(parent:GetChildren()) do
            hideInterface(screen)
        end
    end
    local function restoreInterfaces()
        for screen in pairs(hiddenInterfaces) do
            if screen.Parent and not screen.Enabled then
                screen.Enabled = true
            end
        end
        table.clear(hiddenInterfaces)
    end
    watch(parent.ChildAdded, function(screen)
        task.defer(hideInterface, screen)
    end)
    local function syncDepthBlur()
        local amount = options.StrongBlur == false and 0 or math.clamp(blur.Size / 56, 0, 1)
        depthBlur.NearIntensity = amount
        depthBlur.FarIntensity = amount
        depthBlur.Enabled = amount > 0
    end
    watch(blur:GetPropertyChangedSignal("Size"), syncDepthBlur)
    local function fit()
        if closed then
            return
        end
        local size = root.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then
            return
        end
        compact = size.X < 600
        displayWidth = compact and width or layoutWidth
        if displayHeight == loadingHeight then
            displayWidth = width
        end
        animate(layoutShift, 0, { Value = (compact or displayHeight == loadingHeight) and 0 or layoutOffset })
        local target =
            math.min(1, math.max(0.1, (size.X - 28) / displayWidth), math.max(0.1, (size.Y - 32) / displayHeight))
        if updateSides then
            updateSides()
        end
        animate(scale, 0, { Scale = target * (opening and 0.94 or 1) })
    end
    watch(root:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()
    local function resizePanel(nextHeight)
        displayHeight = nextHeight
        displayWidth = nextHeight == loadingHeight and width or (compact and width or layoutWidth)
        animate(sideVisibility, 0.2, { Value = nextHeight == loadingHeight and 0 or 1 })
        animate(layoutShift, 0.26, { Value = (compact or nextHeight == loadingHeight) and 0 or layoutOffset })
        local size = root.AbsoluteSize
        local target =
            math.min(1, math.max(0.1, (size.X - 28) / displayWidth), math.max(0.1, (size.Y - 32) / displayHeight))
        animate(panel, 0.26, { Size = UDim2.fromOffset(width, displayHeight) }, Enum.EasingStyle.Cubic)
        animate(scale, 0.26, { Scale = target }, Enum.EasingStyle.Cubic)
    end

    local function label(copy, size, pos, dim, color, bold)
        return text(panel, "TextLabel", copy, size, {
            Position = pos,
            Size = dim,
            TextColor3 = color or theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Font = bold and Enum.Font.GothamBold or style.font,
        })
    end
    local function cleanup(reason, destroyGui)
        if closed then
            return
        end
        closed = true
        token += 1
        restoreInterfaces()
        if activeWork and activeWork ~= coroutine.running() and coroutine.status(activeWork) ~= "dead" then
            task.cancel(activeWork)
        end
        activeWork = nil
        for _, c in ipairs(connections) do
            c:Disconnect()
        end
        table.clear(connections)
        local pendingBlur = blurTween
        blurTween = nil
        if pendingBlur then
            pendingBlur:Cancel()
            pendingBlur:Destroy()
        end
        if blur.Parent then
            blur:Destroy()
        end
        if depthBlur.Parent then
            depthBlur:Destroy()
        end
        for target in pairs(runningTweens) do
            if target == gui or target:IsDescendantOf(gui) then
                runningTweens[target] = nil
            end
        end
        if destroyGui and gui.Parent then
            gui:Destroy()
        end
        for _, image in pairs(style.iconImages) do
            image:Destroy()
        end
        table.clear(style.iconImages)
        windowStyles[gui] = nil
        if reason == "cancel" and type(options.OnCancel) == "function" then
            task.defer(options.OnCancel)
        end
        if reason == "success" and type(options.OnSuccess) == "function" then
            task.defer(options.OnSuccess)
        end
    end
    watch(gui.Destroying, function()
        cleanup("cancel", false)
    end)

    local function dismiss(reason)
        if closed or closing or not visible then
            return
        end
        closing = true
        token += 1
        local transition = token
        restoreInterfaces()
        if input then
            input:ReleaseFocus()
        end
        if activeWork and activeWork ~= coroutine.running() and coroutine.status(activeWork) ~= "dead" then
            task.cancel(activeWork)
        end
        activeWork = nil
        local function finish()
            if closed or token ~= transition then
                return
            end
            if reason == "success" then
                cleanup("success", true)
                return
            end
            closing = false
            visible = false
            root.Visible = false
            panel.Visible = false
            loading.Visible = false
            for _, item in ipairs(sidePanels) do
                item.card.Visible = false
            end
            if launcher then
                launcher.Visible = options.ShowLauncher ~= false
            end
            if type(options.OnCancel) == "function" then
                task.defer(options.OnCancel)
            end
        end
        local pendingBlur = blurTween
        blurTween = nil
        if pendingBlur then
            pendingBlur:Cancel()
            pendingBlur:Destroy()
        end
        animate(root, 0.12, { BackgroundTransparency = 1 })
        animate(scale, 0.18, { Scale = scale.Scale * 0.97 })
        tweenBlur(0, 0.16)
        animate(panel, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, finish)
    end

    local function actionButton(copy, glyph, x, y, w, h, callback, tint, iconColor, quiet)
        local btn = button(panel, "", UDim2.fromOffset(w, h), function()
            if not closed and not closing and visible then
                callback()
            end
        end, true)
        btn.Position = UDim2.fromOffset(x, y)
        if tint then
            btn:SetAttribute("GraphiteButtonTint", tint)
        end
        styleButton(btn, quiet == true)
        local glyphSize = 17
        local cap
        if copy == "" then
            icon(btn, glyph, iconColor or theme.muted, 18, UDim2.new(0.5, -9, 0.5, -9))
        else
            local content = frame(btn, theme.control, {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Active = false,
            })
            create("UIListLayout", content, {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
            })
            local glyphSlot = frame(content, theme.control, {
                Size = UDim2.fromOffset(glyphSize, glyphSize),
                BackgroundTransparency = 1,
                LayoutOrder = 1,
            })
            icon(glyphSlot, glyph, iconColor or theme.text, glyphSize, UDim2.fromOffset(0, 0))
            cap = text(content, "TextLabel", copy, 14, {
                Size = UDim2.fromOffset(0, h),
                AutomaticSize = Enum.AutomaticSize.X,
                LayoutOrder = 2,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextColor3 = textColors.Button,
                Active = false,
            })
            create("UISizeConstraint", cap, { MaxSize = Vector2.new(math.max(0, w - glyphSize - 24), h) })
        end
        return btn, cap
    end

    local headerFeedback
    local mark =
        frame(panel, theme.accentSurface, { Position = UDim2.fromOffset(16, 15), Size = UDim2.fromOffset(34, 34) })
    round(mark, 9)
    local markStroke = outline(mark)
    markStroke.Color = theme.line
    markStroke.Transparency = 0.48
    if type(options.Logo) == "string" and options.Logo:find("%S") then
        mark.BackgroundTransparency = 1
        markStroke.Enabled = false
        local image = create("ImageLabel", mark, {
            Image = options.Logo,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ImageColor3 = Color3.new(1, 1, 1),
            ScaleType = Enum.ScaleType.Crop,
            ResampleMode = Enum.ResamplerMode.Default,
            BorderSizePixel = 0,
        })
        local radius = options.LogoShape == "Circle" and UDim.new(0.5, 0)
            or UDim.new(0, bounded(options.LogoCornerRadius, 8, 0, 17))
        mark:FindFirstChildWhichIsA("UICorner").CornerRadius = radius
        create("UICorner", image, { CornerRadius = radius })
    else
        icon(mark, "accessLock", accent, 20, UDim2.fromOffset(7, 7))
    end
    label(options.Title or "Graphite UI", 15, UDim2.fromOffset(60, 13), UDim2.fromOffset(220, 22), theme.text, true)
    label(options.Subtitle or "Key system", 12, UDim2.fromOffset(60, 35), UDim2.fromOffset(220, 16), theme.muted)
    if type(options.OnDiscord) == "function" then
        local discordButton = actionButton("", "accessDiscord", 326, 16, 32, 32, function()
            task.spawn(function()
                local ok, message = pcall(options.OnDiscord)
                if headerFeedback then
                    headerFeedback(ok and message or "Discord link unavailable.")
                end
            end)
        end, Color3.fromRGB(43, 48, 79), Color3.fromRGB(159, 172, 255), true)
        discordButton.Name = "DiscordInvite"
    end
    actionButton("", "close", 366, 16, 32, 32, function()
        dismiss("cancel")
    end, nil, theme.muted, true)
    frame(
        panel,
        theme.line,
        { Position = UDim2.fromOffset(16, 62), Size = UDim2.new(1, -32, 0, 1), BackgroundTransparency = 0.58 }
    )

    local headingRow = frame(panel, theme.background, {
        Position = UDim2.fromOffset(16, 75),
        Size = UDim2.fromOffset(382, 24),
        BackgroundTransparency = 1,
    })
    local stripe = frame(headingRow, accent, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(3, 18),
    })
    round(stripe, 2)
    text(headingRow, "TextLabel", options.Heading or "Unlock your interface", 16, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, -2),
        Size = UDim2.new(1, -12, 0, 24),
        TextColor3 = theme.text,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    })
    label(
        options.Description or "Enter your key to continue.",
        12,
        UDim2.fromOffset(28, 101),
        UDim2.fromOffset(365, 18),
        theme.muted
    )
    label("Key", 12, UDim2.fromOffset(16, 130), UDim2.fromOffset(220, 16), theme.muted, true)

    input = field(panel, options.Placeholder or "Enter your key", UDim2.fromOffset(382, 41))
    input.Position = UDim2.fromOffset(16, 150)
    input.TextSize = 14
    input.ClearTextOnFocus = false
    input.MultiLine = false
    local padding = input:FindFirstChildWhichIsA("UIPadding")
    padding.PaddingLeft = UDim.new(0, 38)
    padding.PaddingRight = UDim.new(0, 12)
    local iconSlot = frame(panel, theme.rail, {
        Name = "KeyGlyph",
        Position = UDim2.fromOffset(29, 161),
        Size = UDim2.fromOffset(19, 19),
        BackgroundTransparency = 1,
        Active = false,
        ZIndex = input.ZIndex + 1,
    })
    local keyParts = icon(iconSlot, "accessKey", theme.muted, 19, UDim2.fromOffset(0, 0))
    local inputEdge = input:FindFirstChildWhichIsA("UIStroke")
    local inputHalo = create(
        "UIStroke",
        input,
        { Color = accent, Thickness = 3, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )
    local function focusGlow(focused)
        if closed then
            return
        end
        animate(
            inputEdge,
            0.22,
            { Color = focused and accent or theme.line, Transparency = focused and 0.16 or 0.3, Thickness = 1 }
        )
        animate(inputHalo, 0.25, { Transparency = focused and 0.82 or 1 })
        animate(input, 0.22, {
            BackgroundColor3 = focused and theme.rail:Lerp(accent, 0.15) or theme.rail,
            TextColor3 = focused and theme.text:Lerp(accent, 0.25) or theme.text,
            TextStrokeColor3 = accent,
            TextStrokeTransparency = 1,
        })
        for _, part in ipairs(keyParts or {}) do
            animate(
                part,
                0.20,
                { [part:IsA("ImageLabel") and "ImageColor3" or "BackgroundColor3"] = focused and accent or theme.muted }
            )
        end
    end
    watch(input.Focused, function()
        focusGlow(true)
    end)
    watch(input.FocusLost, function()
        focusGlow(false)
    end)
    local statusBg =
        frame(panel, theme.rail, { Position = UDim2.fromOffset(16, 288), Size = UDim2.fromOffset(382, 42) })
    round(statusBg, 7)
    local dot = frame(statusBg, accent, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(6, 6),
    })
    round(dot, 3)
    local feedback = text(statusBg, "TextLabel", options.StatusText or "Ready to verify your key.", 12, {
        Position = UDim2.fromOffset(24, 0),
        Size = UDim2.new(1, -32, 1, 0),
        TextColor3 = theme.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None,
    })
    local function status(copy, color)
        if closed then
            return
        end
        feedback.Text = copy
        animate(feedback, 0.18, { TextColor3 = color or theme.muted })
        animate(dot, 0.18, { BackgroundColor3 = color or accent })
    end
    headerFeedback = status
    local submit, submitText
    loading = create("CanvasGroup", panel, {
        Name = "Loading",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = theme.background,
        GroupTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        Active = true,
        ZIndex = 10,
    })
    round(loading, 12)
    local loadingRim = create("UIStroke", loading, {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = accent,
        Thickness = rim.Thickness,
        Transparency = rim.Transparency,
    })
    loadingRimGradient = create("UIGradient", loadingRim, {
        Color = rimGradient.Color,
        Rotation = rimGradient.Rotation,
    })
    local loadingMark = frame(loading, theme.accentSurface, {
        Position = UDim2.fromOffset(16, 22),
        Size = UDim2.fromOffset(36, 36),
    })
    round(loadingMark, 9)
    icon(loadingMark, "accessCheck", accent, 20, UDim2.fromOffset(8, 8))
    text(loading, "TextLabel", options.LoadingTitle or "Preparing your interface", 15, {
        Position = UDim2.fromOffset(64, 15),
        Size = UDim2.new(1, -112, 0, 24),
        TextColor3 = textColors.Primary,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    })
    local loadingMessage = text(loading, "TextLabel", "Starting...", 12, {
        Position = UDim2.fromOffset(64, 40),
        Size = UDim2.new(1, -112, 0, 22),
        TextColor3 = theme.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    })
    local progressTrack = frame(loading, theme.control, {
        Position = UDim2.fromOffset(16, 94),
        Size = UDim2.new(1, -32, 0, 6),
        ClipsDescendants = true,
    })
    round(progressTrack, 3)
    local progressFill = frame(progressTrack, accent, { Size = UDim2.fromScale(0, 1) })
    round(progressFill, 3)
    text(loading, "TextLabel", "Loading", 12, {
        Position = UDim2.fromOffset(16, 110),
        Size = UDim2.new(1, -90, 0, 20),
        TextColor3 = theme.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local progressText = text(loading, "TextLabel", "0%", 12, {
        Position = UDim2.new(1, -72, 0, 110),
        Size = UDim2.fromOffset(56, 20),
        TextColor3 = theme.muted,
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    local loadingClose = button(loading, "", UDim2.fromOffset(24, 24), function()
        dismiss("cancel")
    end, true)
    styleButton(loadingClose, true)
    loadingClose.Position = UDim2.new(1, -40, 0, 14)
    icon(loadingClose, "close", theme.muted, 14, UDim2.fromOffset(5, 5))

    local function validate()
        if closed or closing or not visible or busy then
            return
        end
        local entered = input.Text:match("^%s*(.-)%s*$") or ""
        if #entered == 0 then
            status("Enter a key first.", Color3.fromRGB(245, 187, 98))
            return
        end
        busy = true
        token += 1
        local attempt = token
        submitText.Text = "Verifying..."
        input.TextEditable = false
        status("Checking key...", accent)
        activeWork = task.defer(function()
            local ok, accepted, message = pcall(options.Validate, entered)
            if closed or token ~= attempt then
                return
            end
            if ok and accepted == true then
                status("Access granted.", accent)
                input.Text = ""
                input:ReleaseFocus()
                loading.Visible = true
                loading.GroupTransparency = 1
                resizePanel(loadingHeight)
                tweenBlur(blurStrength, 0.18)
                progressFill.Size = UDim2.fromScale(0, 1)
                progressText.Text = "0%"
                loadingMessage.Text = "Starting..."
                animate(loading, 0.2, { GroupTransparency = 0 })
                local progress = 0
                local function report(value, copy)
                    if closed or closing or token ~= attempt then
                        return
                    end
                    if type(value) == "number" and value == value then
                        progress = math.max(progress, math.clamp(value, 0, 1))
                        animate(progressFill, 0.2, { Size = UDim2.fromScale(progress, 1) })
                        progressText.Text = tostring(math.floor(progress * 100 + 0.5)) .. "%"
                    end
                    if type(copy) == "string" then
                        loadingMessage.Text = copy
                    end
                end
                local loaded, result, failure = true, nil, nil
                if type(options.OnLoad) == "function" then
                    loaded, result, failure = pcall(options.OnLoad, report)
                end
                if closed or token ~= attempt then
                    return
                end
                if not loaded or result == false then
                    loading.Visible = false
                    resizePanel(height)
                    busy = false
                    input.TextEditable = true
                    submitText.Text = "Verify key"
                    status(
                        loaded and tostring(failure or "Loading failed. Try again.") or tostring(result),
                        Color3.fromRGB(255, 127, 135)
                    )
                    activeWork = nil
                    return
                end
                report(1, "Ready")
                task.wait(style.animations and 0.35 / style.animationSpeed or 0)
                if closed or token ~= attempt then
                    return
                end
                activeWork = nil
                dismiss("success")
            else
                activeWork = nil
                busy = false
                input.TextEditable = true
                submitText.Text = "Verify key"
                status(
                    ok and type(message) == "string" and message or "Unable to validate the key.",
                    Color3.fromRGB(255, 127, 135)
                )
            end
        end)
    end
    submit, submitText =
        actionButton("Verify key", "accessCheck", 16, 210, 382, 36, validate, theme.accentSurface, accent)
    watch(input.FocusLost, function(enter)
        if enter then
            validate()
        end
    end)
    local function externalAction(callback, missing)
        if busy or closed or closing then
            return
        end
        if type(callback) ~= "function" then
            status(missing)
            return
        end
        task.spawn(function()
            local ok, message = pcall(callback)
            if not closed then
                status(
                    ok and type(message) == "string" and message
                        or (ok and "Action completed." or "Action unavailable.")
                )
            end
        end)
    end
    if type(options.Providers) == "table" then
        local providers = options.Providers
        local count = math.min(#providers, 3)
        local gap = 8
        local buttonWidth = count > 0 and (382 - gap * (count - 1)) / count or 0
        for index = 1, count do
            local provider = providers[index]
            local caption = type(provider.Label) == "string" and provider.Label or "Provider"
            local glyphs = { workink = "bolt", linkvertise = "accessLink", lootlabs = "gift" }
            local tint = typeof(provider.Accent) == "Color3" and provider.Accent or accent
            local x = 16 + (index - 1) * (buttonWidth + gap)
            actionButton(caption, glyphs[provider.Id] or "accessLink", x, 253, buttonWidth, 29, function()
                if provider.Available ~= true then
                    status(provider.Reason or "Provider not configured.")
                    return
                end
                externalAction(function()
                    if type(options.OnProvider) == "function" then
                        return options.OnProvider(provider)
                    end
                    return "No provider handler configured."
                end, "No provider handler configured.")
            end, theme.rail:Lerp(tint, 0.16), tint)
        end
    else
        actionButton("Get key", "accessLink", 16, 253, 382, 29, function()
            externalAction(options.OnGetKey, "No key provider configured.")
        end, nil, accent)
    end

    launcher = button(gui, "", UDim2.fromOffset(48, 48), function()
        if show then
            show()
        end
    end, true)
    styleButton(launcher)
    launcher.Name = "ReopenKeySystem"
    launcher.AnchorPoint = Vector2.new(0.5, 0.5)
    launcher.Position = UDim2.new(1, -36, 0.5, 0)
    launcher.Visible = false
    launcher.ZIndex = 20
    launcher:FindFirstChildWhichIsA("UICorner").CornerRadius = UDim.new(0.5, 0)
    local launcherImage = options.LauncherImage or options.Logo
    if type(launcherImage) == "string" and launcherImage:find("%S") then
        launcher.BackgroundTransparency = 1
        for _, child in ipairs(launcher:GetChildren()) do
            if child:IsA("UIStroke") then
                child.Enabled = false
            end
        end
        local image = create("ImageLabel", launcher, {
            Image = launcherImage,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ImageColor3 = Color3.new(1, 1, 1),
            ScaleType = Enum.ScaleType.Crop,
            ResampleMode = Enum.ResamplerMode.Default,
            Active = false,
            ZIndex = 21,
        })
        create("UICorner", image, { CornerRadius = UDim.new(0.5, 0) })
    else
        icon(launcher, "accessLock", accent, 22, UDim2.fromOffset(13, 13))
    end
    local drag
    local suppressClickUntil = 0
    watch(launcher.InputBegan, function(inputObject)
        if
            inputObject.UserInputType ~= Enum.UserInputType.MouseButton1
            and inputObject.UserInputType ~= Enum.UserInputType.Touch
        then
            return
        end
        drag = {
            input = inputObject,
            start = Vector2.new(inputObject.Position.X, inputObject.Position.Y),
            center = launcher.AbsolutePosition + launcher.AbsoluteSize / 2,
            moved = false,
        }
    end)
    watch(UserInputService.InputChanged, function(inputObject)
        if
            not drag or (inputObject ~= drag.input and inputObject.UserInputType ~= Enum.UserInputType.MouseMovement)
        then
            return
        end
        local delta = Vector2.new(inputObject.Position.X, inputObject.Position.Y) - drag.start
        if not drag.moved and delta.Magnitude < 6 then
            return
        end
        drag.moved = true
        suppressClickUntil = os.clock() + 0.3
        local center = drag.center + delta
        local bounds = root.AbsoluteSize
        launcher.Position = UDim2.fromOffset(
            math.clamp(center.X, 24, math.max(24, bounds.X - 24)),
            math.clamp(center.Y, 24, math.max(24, bounds.Y - 24))
        )
    end)
    watch(UserInputService.InputEnded, function(inputObject)
        if drag and (inputObject == drag.input or inputObject.UserInputType == Enum.UserInputType.MouseButton1) then
            if drag.moved then
                suppressClickUntil = os.clock() + 0.3
            end
            drag = nil
        end
    end)
    show = function()
        if closed or (visible and not closing and not opening) or os.clock() < suppressClickUntil then
            return
        end
        token += 1
        visible = true
        closing = false
        opening = false
        busy = false
        drag = nil
        launcher.Visible = false
        root.Visible = true
        panel.Visible = true
        hideInterfaces()
        loading.Visible = false
        displayHeight = height
        displayWidth = compact and width or layoutWidth
        animate(sideVisibility, 0, { Value = 1 })
        animate(layoutShift, 0, { Value = compact and 0 or layoutOffset })
        animate(panel, 0, { Size = UDim2.fromOffset(width, height) })
        input.TextEditable = true
        submitText.Text = "Verify key"
        local size = root.AbsoluteSize
        local target =
            math.min(1, math.max(0.1, (size.X - 28) / displayWidth), math.max(0.1, (size.Y - 32) / displayHeight))
        animate(scale, 0.22, { Scale = target })
        animate(root, 0.22, { BackgroundTransparency = 0.84 })
        animate(panel, 0.22, { GroupTransparency = 0 })
        tweenBlur(blurStrength, 0.28)
    end
    local toggleKeys = options.ToggleKeys or { Enum.KeyCode.RightShift, Enum.KeyCode.RightControl }
    watch(UserInputService.InputBegan, function(inputObject, processed)
        if
            processed
            or UserInputService:GetFocusedTextBox()
            or inputObject.UserInputType ~= Enum.UserInputType.Keyboard
        then
            return
        end
        if table.find(toggleKeys, inputObject.KeyCode) then
            if visible and not closing then
                dismiss("cancel")
            else
                show()
            end
        end
    end)
    local function sidePanel(title, glyph, sideWidth, side)
        local card = create("CanvasGroup", root, {
            BackgroundColor3 = theme.background,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(sideWidth, height),
            ZIndex = 2,
        })
        round(card, 12)
        local border = surface(card)
        border.Color = accent
        border.Thickness = rim.Thickness
        border.Transparency = rim.Transparency
        local gradient = border:FindFirstChildWhichIsA("UIGradient")
        gradient.Color = rimGradient.Color
        gradient.Rotation = rimGradient.Rotation
        local cardScale = create("UIScale", card, { Scale = scale.Scale })
        table.insert(
            sidePanels,
            { card = card, scale = cardScale, width = sideWidth, side = side, gradient = gradient }
        )
        icon(card, glyph, accent, 15, UDim2.fromOffset(14, 17))
        text(card, "TextLabel", title, 12, {
            Position = UDim2.fromOffset(37, 10),
            Size = UDim2.new(1, -49, 0, 28),
            TextColor3 = theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.GothamBold,
        })
        frame(
            card,
            theme.line,
            { Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 0, 1), BackgroundTransparency = 0.6 }
        )
        return card
    end
    if leftWidth > 0 then
        local userCard = sidePanel("Player", "user", leftWidth, -1)
        local portrait = create("ImageLabel", userCard, {
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=420&h=420",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 66),
            Size = UDim2.fromOffset(60, 60),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScaleType = Enum.ScaleType.Crop,
            ResampleMode = Enum.ResamplerMode.Default,
        })
        create("UICorner", portrait, { CornerRadius = UDim.new(0, 8) })
        text(userCard, "TextLabel", player.DisplayName, 13, {
            Position = UDim2.fromOffset(12, 134),
            Size = UDim2.new(1, -24, 0, 22),
            TextColor3 = theme.text,
            Font = Enum.Font.GothamBold,
        })
        text(userCard, "TextLabel", "@" .. player.Name, 11, {
            Position = UDim2.fromOffset(12, 157),
            Size = UDim2.new(1, -24, 0, 18),
            TextColor3 = theme.muted,
        })
        local device = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "Touch"
            or "Keyboard / Mouse"
        local rows = {
            { "User ID", tostring(player.UserId) },
            { "Device", device },
            { "Executor", executorLabel(options.Executor) },
            { "Opened at", os.date("%H:%M") },
        }
        for index, row in ipairs(rows) do
            local y = 185 + (index - 1) * 36
            frame(
                userCard,
                theme.line,
                { Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, 1), BackgroundTransparency = 0.65 }
            )
            text(userCard, "TextLabel", row[1], 10, {
                Position = UDim2.fromOffset(14, y + 3),
                Size = UDim2.new(1, -28, 0, 14),
                TextColor3 = theme.muted,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            text(userCard, "TextLabel", row[2], 11, {
                Position = UDim2.fromOffset(14, y + 17),
                Size = UDim2.new(1, -28, 0, 18),
                TextColor3 = theme.text,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
        end
    end
    if rightWidth > 0 then
        local changesCard = sidePanel("Changelog", "clock", rightWidth, 1)
        local list = scrollingFrame(changesCard, {
            Position = UDim2.fromOffset(12, 61),
            Size = UDim2.new(1, -24, 1, -75),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollingEnabled = true,
            Active = true,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        })
        local entries = type(options.Changelog) == "table" and options.Changelog or {
            { Version = "Current", Changes = { "Three-panel interface", "Smooth loading", "Custom images" } },
        }
        renderReleaseNotes(list, entries, theme, accent, options.ChangelogSeparators)
    end
    updateSides = function()
        panel.Position = UDim2.new(0.5, layoutShift.Value * scale.Scale, 0.5, 0)
        for _, item in ipairs(sidePanels) do
            item.card.Visible = visible and not compact and sideVisibility.Value > 0.001
            item.card.GroupTransparency = 1 - (1 - panel.GroupTransparency) * sideVisibility.Value
            item.scale.Scale = scale.Scale
            item.card.Position = UDim2.new(
                0.5,
                (layoutShift.Value + item.side * (width / 2 + 12 + item.width / 2)) * scale.Scale,
                0.5,
                0
            )
        end
    end
    watch(scale:GetPropertyChangedSignal("Scale"), updateSides)
    watch(panel:GetPropertyChangedSignal("GroupTransparency"), updateSides)
    watch(sideVisibility:GetPropertyChangedSignal("Value"), updateSides)
    watch(layoutShift:GetPropertyChangedSignal("Value"), updateSides)
    fit()
    updateSides()
    task.defer(show)
    return {
        Open = show,
        SetOpen = function(value)
            if value then
                show()
            else
                dismiss("cancel")
            end
        end,
        Close = function()
            dismiss("cancel")
        end,
        Destroy = function()
            cleanup("cancel", true)
        end,
        IsOpen = function()
            return not closed and visible and not closing
        end,
    }
end
