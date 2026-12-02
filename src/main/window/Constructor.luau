local pageScrollInset = 10
local pageContentInset = 8

local function patternCornerInset(radius: number): number
    return math.ceil(radius * (1 - 1 / math.sqrt(2)))
end

local function makePatternEdges(parent: GuiObject, color: Color3)
    local size = 12
    local fade = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.27, 0.24),
        NumberSequenceKeypoint.new(0.65, 0.78), NumberSequenceKeypoint.new(1, 1),
    })
    local sides = {
        {UDim2.fromOffset(0, 0), UDim2.new(0, size, 1, 0), 0},
        {UDim2.new(1, -size, 0, 0), UDim2.new(0, size, 1, 0), 180},
        {UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, size), 90},
        {UDim2.new(0, 0, 1, -size), UDim2.new(1, 0, 0, size), 270},
    }
    local edges = table.create(#sides)
    for index, side in ipairs(sides) do
        local part = frame(parent, color, {Position = side[1], Size = side[2], Active = false, ZIndex = 4})
        create("UIGradient", part, {Rotation = side[3], Transparency = fade})
        edges[index] = part
    end
    return edges
end

local function resizeGripSpan(edge: number, radius: number, y: number): (number, number)
    local dy = edge - y
    local start = edge - math.sqrt(math.max(0, edge * edge - dy * dy))
    local cornerStart = edge - radius
    if y <= cornerStart then return start, edge end
    local cornerY = y - cornerStart
    local finish = cornerStart + math.sqrt(math.max(0, radius * radius - cornerY * cornerY))
    return start, math.max(start, finish)
end

local gripMaskResolution = 96
local gripMaskSize = Vector2.new(gripMaskResolution, gripMaskResolution)

local function resizeGripCoverage(edge: number, radius: number, x: number, y: number): number
    local dx, dy = edge - x, edge - y
    local inner = math.clamp(edge - math.sqrt(dx * dx + dy * dy) + 0.5, 0, 1)
    if inner == 0 then return 0 end
    local cornerStart = edge - radius
    if x <= cornerStart or y <= cornerStart then return inner end
    local cx, cy = x - cornerStart, y - cornerStart
    local outer = math.clamp((radius - math.sqrt(cx * cx + cy * cy) - 0.15) / 0.8, 0, 1)
    return math.min(inner, outer)
end

local function drawResizeGripMask(pixels: buffer, edge: number, radius: number)
    local step = edge / gripMaskResolution
    for y = 0, gripMaskResolution - 1 do
        for x = 0, gripMaskResolution - 1 do
            local alpha = math.round(resizeGripCoverage(edge, radius, (x + 0.5) * step, (y + 0.5) * step) * 255)
            buffer.writeu32(pixels, (y * gripMaskResolution + x) * 4, 0xFFFFFF + alpha * 0x1000000)
        end
    end
end

local function highResolutionImage(content: string): string
    if content:sub(1, 11) ~= "rbxthumb://" then return content end
    local kind = content:match("[?&]type=([^&]+)") or content:match("^rbxthumb://type=([^&]+)")
    local supported = kind == "Asset" or kind == "Avatar" or kind == "AvatarBust"
        or kind == "AvatarHeadShot" or kind == "BundleThumbnail"
    local width = tonumber(content:match("[?&]w=(%d+)"))
    local height = tonumber(content:match("[?&]h=(%d+)"))
    if not supported or not width or not height or width ~= height or width >= 420 then return content end
    local upgraded = content:gsub("([?&]w=)%d+", "%1420"):gsub("([?&]h=)%d+", "%1420")
    return upgraded
end

function Window.new(parent: PlayerGui, title: string?, options: WindowOptions?)
    local settings = options or {}
    local guiName = settings.Id or "CustomScriptUI"
    local palette = table.clone(defaultTheme)
    for key, value in pairs(settings.Theme or {}) do
        if palette[key] and typeof(value) == "Color3" then palette[key] = value end
    end
    if settings.Theme and typeof(settings.Theme.accent) == "Color3" and typeof(settings.Theme.accentSurface) ~= "Color3" then
        palette.accentSurface = palette.rail:Lerp(palette.accent, 0.14)
    end
    local textColors = {
        Primary = palette.text, Muted = palette.muted, Heading = palette.text, Section = palette.muted,
        Navigation = palette.muted, NavigationActive = palette.accent, Button = palette.text,
        Input = palette.text, Placeholder = palette.muted, NotificationTitle = palette.accent, NotificationBody = palette.text,
    }
    for key, value in pairs(settings.TextColors or {}) do
        if textColors[key] and typeof(value) == "Color3" then textColors[key] = value end
    end
    local notificationSettings = settings.Notifications or {}
    local margin = notificationSettings.Offset or Vector2.new(14, 14)
    local style = {
        theme = palette, textColors = textColors, font = settings.Font or Enum.Font.GothamMedium, fontChoice = "Default",
        textScale = bounded(settings.TextScale, 0.95, 0.9, 1.2), compactText = settings.CompactText ~= false,
        cornerRadius = bounded(settings.CornerRadius, 12, 0, 24),
        animations = settings.Animations ~= false, iconImages = {},
        corners = {}, accentBindings = {},
        glassBindings = setmetatable({}, {__mode = "k"}), glassAmount = 0,
        animationSpeed = bounded(settings.AnimationSpeed, 1, 0.25, 4),
    }
    local toggleKeys = table.clone(settings.ToggleKeys or {Enum.KeyCode.RightShift, Enum.KeyCode.RightControl})
    if #toggleKeys == 0 then toggleKeys = {Enum.KeyCode.RightShift} end
    local pressedKeys = {}
    local self = setmetatable({
        tabs = {}, dockedTabs = {}, records = {}, connections = {}, notices = {}, tabOffsets = {}, textRows = {}, active = nil, destroyed = false,
        style = style, notificationSettings = notificationSettings, noticeMargin = margin, noticeSerial = 0, resultRows = {}, visibleResults = 0,
        windowPosition = settings.WindowPosition or UDim2.fromScale(0.5, 0.5),
        initialSize = settings.InitialSize or settings.MaxSize or Vector2.new(800, 480),
        minSize = settings.MinSize or Vector2.new(390, 300),
        maxSize = settings.MaxSize or Vector2.new(1280, 900),
        resizable = settings.Resizable ~= false,
        maximized = false, navigationHidden = false, descriptionsVisible = false,
        uiScale = UI_SCALE_DEFAULT, windowFocused = true, launcherEnabled = settings.ShowLauncher ~= false, autoHide = settings.AutoHide == true,
        mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled, toggleKeys = toggleKeys,
    }, Window)
    local existing = parent:FindFirstChild(guiName)
    if existing then existing:Destroy() end
    self.gui = create("ScreenGui", parent, {
        Name = guiName, ResetOnSpawn = false, Enabled = true, DisplayOrder = math.round(bounded(settings.DisplayOrder, 100, 0, 10000)),
        ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    windowStyles[self.gui] = style
    local camera = workspace.CurrentCamera
    if self.mobile and camera and math.min(camera.ViewportSize.X,camera.ViewportSize.Y) < 480 then self.uiScale = 0.5 end
    self.defaultUIScale = self.uiScale
    self.preferredSize = self.initialSize
    self.viewport = frame(self.gui, palette.background, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    })
    self.shell = frame(self.viewport, palette.background, {
        Size = UDim2.new(1, -24, 1, -24), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = self.windowPosition, ClipsDescendants = true, Visible = false,
    })
    local shellCorner = round(self.shell, 16)
    self.shellGradient = polish(self.shell, 1, 0.84)
    outline(self.shell)
    self.openScale = create("UIScale", self.shell, { Scale = self.uiScale })
    local patternInset = patternCornerInset(shellCorner.CornerRadius.Offset)
    self.backgroundIntensity = 0.85
    self.glassStrength = 0.85
    self.patternName = "Solid"
    self.patternRoot = frame(self.shell, palette.background, {
        Name = "ThemePattern", Position = UDim2.fromOffset(patternInset, patternInset),
        Size = UDim2.new(1, -2 * patternInset, 1, -2 * patternInset),
        BackgroundTransparency = 1, ClipsDescendants = true, Visible = false, Active = false,
    })
    self.patternShade = frame(self.patternRoot, palette.background, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = self.backgroundIntensity, Active = false, ZIndex = 3,
    })
    self.patternEdges = makePatternEdges(self.patternRoot, palette.background)

    local top = frame(self.shell, palette.rail, {
        Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, ZIndex = 3,
    })
    local navRegion = frame(self.shell, palette.rail, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    })
    local sidebar = frame(navRegion, palette.rail, { Size = UDim2.new(0, 180, 1, 0) })
    round(sidebar, 16)
    local sidebarEdge = frame(sidebar, palette.rail, { Size = UDim2.new(0, 32, 1, 0), Position = UDim2.new(1, -32, 0, 0) })
    local mobileHeader = frame(self.shell, palette.rail, { Size = UDim2.new(1, 0, 0, 56), Visible = false })
    round(mobileHeader, 16)
    local headerEdge = frame(mobileHeader, palette.rail, { Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 28) })
    local logo = type(settings.Logo) == "string" and settings.Logo:find("%S") and settings.Logo or nil
    local brandInset = (logo or settings.Mark) and 51 or 14
    if logo then
        local image = create("ImageLabel", top, {
            Name = "Logo", Image = highResolutionImage(logo), BackgroundTransparency = 1,
            ResampleMode = Enum.ResamplerMode.Default,
            ImageColor3 = Color3.new(1, 1, 1), ScaleType = Enum.ScaleType.Crop,
            Position = UDim2.fromOffset(13, 12), Size = UDim2.fromOffset(28, 28),
            BorderSizePixel = 0,
        })
        create("UICorner", image, {
            CornerRadius = settings.LogoShape == "Circle" and UDim.new(0.5, 0)
                or UDim.new(0, bounded(settings.LogoCornerRadius, 8, 0, 14)),
        })
    elseif settings.Mark then
        local mark = frame(top, palette.accentSurface, {
            Position = UDim2.fromOffset(13, 12), Size = UDim2.fromOffset(28, 28),
        })
        round(mark, 8)
        local parts = icon(mark, resolveIcon(settings.Mark) or "layers", palette.accent, 18, UDim2.fromOffset(5, 5))
        for _, part in ipairs(parts or {}) do bindAccent(style, part, tintIconPart) end
        bindAccent(style, mark, function(object, _, surface) object.BackgroundColor3 = surface end)
    end
    local brandTitle = text(top, "TextLabel", title or "", 15, {
        Position = UDim2.fromOffset(brandInset, settings.Subtitle and 7 or 0),
        Size = UDim2.fromOffset(168 - brandInset, settings.Subtitle and 24 or 56),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Heading,
    })
    local subtitle
    if settings.Subtitle then
        subtitle = text(top, "TextLabel", settings.Subtitle, 12, {
            Position = UDim2.fromOffset(brandInset, 29), Size = UDim2.fromOffset(168 - brandInset, 17),
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Muted,
        })
    end
    local findButton = button(top, "", UDim2.fromOffset(92, 36), function() self:Search() end)
    findButton.Position = UDim2.new(1, -228, 0, 10)
    icon(findButton, "search", textColors.Navigation, 16, UDim2.fromOffset(9, 10))
    local findCaption = text(findButton, "TextLabel", "Search", 13, {
        Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -35, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Button,
    })
    -- Drag only the title area; header buttons and search retain independent hit targets.
    local dragHandle = create("TextButton", top, {Name="WindowDrag", Text="", BackgroundTransparency=1,
        Size=UDim2.new(1,-240,1,0), Position=UDim2.fromOffset(0,0), AutoButtonColor=false, Selectable=false, ZIndex=3})
    dragHandle.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if self.pointerDrag or self.maximized or self.modal.Visible or not self.isOpen or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
        local start = input.Position
        local origin = Vector2.new(self.shell.Position.X.Offset - self.shell.Size.X.Offset * self.uiScale / 2, self.shell.Position.Y.Offset - self.shell.Size.Y.Offset * self.uiScale / 2)
        self.pointerDrag = {input=input, update=function(x,y)
            self.manualOrigin = origin + Vector2.new(x-start.X,y-start.Y)
            self:FitWindow()
        end, finish = function() self:QueueSave() end}
    end)
    local headerActions = {
        { name = "ToggleDescriptions", glyph = "info", hint = "Show or hide control descriptions", action = function() self:SetDescriptionsVisible(not self.descriptionsVisible) end },
        { name = "ToggleTabBar", glyph = "sidebar", hint = "Show or hide the tab bar", action = function() self:SetTabBarVisible(self.navigationHidden) end },
        { name = "Minimize", glyph = "minus", hint = "Minimize the window", action = function() self:SetOpen(false) end },
    }
    self.tooltip = text(self.shell, "TextLabel", "", 12, {
        BackgroundColor3 = palette.control, BackgroundTransparency = 0, Visible = false, ZIndex = 9,
        TextColor3 = textColors.Primary, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Active = false,
    })
    round(self.tooltip, 7)
    outline(self.tooltip)
    create("UIPadding", self.tooltip, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
    local headerGroup = frame(top, palette.rail, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(112, 32), BackgroundTransparency = 1,
    })
    local headerLayout = stack(headerGroup, 8)
    headerLayout.FillDirection = Enum.FillDirection.Horizontal
    headerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    for index, entry in ipairs(headerActions) do
        local control = button(headerGroup, "", UDim2.fromOffset(32, 32), entry.action)
        control.Name = entry.name
        control.LayoutOrder = index
        styleButton(control, true)
        bindTooltip(self, control, entry.hint)
        local parts = icon(control, entry.glyph, textColors.Muted, 16, UDim2.fromOffset(8, 8))
        if index == 1 then self.descriptionIcon = parts end
        if index == 2 then self.navigationIcon = parts end
    end

    self.grip = create("TextButton", self.shell, {
        Name = "ResizeGrip", Text = "", BackgroundTransparency = 1, AutoButtonColor = false,
        BorderSizePixel = 0, Size = UDim2.fromOffset(44, 44), AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.fromScale(1, 1), ZIndex = 4, Selectable = false, Visible = self.resizable,
    })
    local gripFace = frame(self.grip, palette.control, {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Active = false,
    })
    local gripBands = {}
    local gripMask, gripPixels
    if self.resizable then
        local image
        local ok = pcall(function()
            image = AssetService:CreateEditableImage({Size = gripMaskSize})
            assert(image, "Grip image budget unavailable")
            gripPixels = buffer.create(gripMaskResolution * gripMaskResolution * 4)
            gripMask = create("ImageLabel", gripFace, {
                ImageContent = Content.fromObject(image), ImageColor3 = palette.control,
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = false,
            })
        end)
        if ok then style.gripImage = image elseif image then image:Destroy() end
    end
    local gripParts, gripGlyph = icon(gripFace, "resize", textColors.Muted, 15, UDim2.fromScale(0.52, 0.52))
    if gripGlyph then
        gripGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
        gripGlyph.ZIndex = 2
    end
    local hovering = false
    local held = false
    local function updateGrip()
        local fill = hovering and palette.control:Lerp(palette.text, 0.10) or palette.control
        local color = held and palette.accent or hovering and textColors.Primary or textColors.Muted
        if gripMask then
            gripMask.ImageColor3 = fill
        else
            for _, band in ipairs(gripBands) do
                band.fill.BackgroundColor3 = fill
                band.leading.BackgroundColor3 = fill
                band.trailing.BackgroundColor3 = fill
            end
        end
        tintIcon(gripParts, color)
    end
    local lastGripRadius
    self.updateGripShape = function()
        if not self.resizable then return end
        local size = self.shell.Size
        local shortestSide = math.min(size.X.Offset, size.Y.Offset)
        local radius = shortestSide > 0 and math.min(shellCorner.CornerRadius.Offset, math.floor(shortestSide / 2))
            or shellCorner.CornerRadius.Offset
        if radius == lastGripRadius then return end
        lastGripRadius = radius
        local edge = math.max(24, radius + 10)
        gripFace.Size = UDim2.fromOffset(edge, edge)
        if gripMask and style.gripImage and gripPixels then
            drawResizeGripMask(gripPixels, edge, radius)
            local ok = pcall(style.gripImage.WritePixelsBuffer, style.gripImage, Vector2.zero, gripMaskSize, gripPixels)
            if ok then return end
            gripMask:Destroy()
            style.gripImage:Destroy()
            gripMask, style.gripImage, gripPixels = nil, nil, nil
        end
        local function placeBand(part, x, y, width, opacity)
            part.Position = UDim2.fromOffset(x, y)
            part.Size = UDim2.fromOffset(math.max(0, width), 1)
            part.BackgroundTransparency = 1 - opacity
            part.Visible = width > 0 and opacity > 0
        end
        for row = 1, edge do
            local band = gripBands[row]
            if not band then
                band = {
                    fill = frame(gripFace, palette.control, {Active = false}),
                    leading = frame(gripFace, palette.control, {Active = false}),
                    trailing = frame(gripFace, palette.control, {Active = false}),
                }
                gripBands[row] = band
            end
            local x = resizeGripSpan(edge, radius, row - 0.5)
            local _, boundary = resizeGripSpan(edge, radius, row)
            local left, right = math.ceil(x), math.floor(boundary)
            local hasTrailing = right < edge and right > left
            local solidRight = hasTrailing and right - 1 or right
            placeBand(band.fill, left, row - 1, solidRight - left, 1)
            placeBand(band.leading, left - 1, row - 1, right >= left and 1 or 0, left - x)
            local opacity = hasTrailing and resizeGripCoverage(edge, radius, right - 0.5, row - 0.5) or 0
            placeBand(band.trailing, solidRight, row - 1, hasTrailing and 1 or 0, opacity)
        end
        for index = edge + 1, #gripBands do
            local band = gripBands[index]
            band.fill.Visible = false
            band.leading.Visible = false
            band.trailing.Visible = false
        end
        updateGrip()
    end
    bindAccent(style, gripFace, updateGrip)
    self.updateGripShape()
    self.grip.MouseEnter:Connect(function()
        hovering = true
        updateGrip()
    end)
    self.grip.MouseLeave:Connect(function()
        hovering = false
        updateGrip()
    end)
    self.grip.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if not self.resizable or self.maximized or self.pointerDrag or self.modal.Visible or self.closeDropdown then return end
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        local start = input.Position
        local size = Vector2.new(self.shell.Size.X.Offset, self.shell.Size.Y.Offset)
        self.manualOrigin = self.shell.AbsolutePosition - self.viewport.AbsolutePosition
        held = true
        updateGrip()
        self.pointerDrag = { input = input, finish = function()
            held = false
            updateGrip()
            self:QueueSave()
        end, update = function(x: number, y: number)
            self.preferredSize = Vector2.new(
                bounded(size.X + (x - start.X) / self.uiScale, size.X, math.min(self.minSize.X, self.maxSize.X), self.maxSize.X),
                bounded(size.Y + (y - start.Y) / self.uiScale, size.Y, math.min(self.minSize.Y, self.maxSize.Y), self.maxSize.Y)
            )
            self:FitWindow()
        end }
    end)
    self.launcher = create("TextButton", self.gui, {
        Name = "Launcher", Text = "", Size = UDim2.fromOffset(48, 48),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -40, 0.5, 0),
        BackgroundColor3 = palette.control, BorderSizePixel = 0,
        AutoButtonColor = false, Visible = false, ZIndex = 30,
    })
    local launcherRadius = settings.LauncherShape == "Rounded"
        and UDim.new(0, bounded(settings.LauncherCornerRadius, 12, 0, 24)) or UDim.new(0.5, 0)
    create("UICorner", self.launcher, {CornerRadius = launcherRadius})
    styleButton(self.launcher)
    local launcherImage = type(settings.LauncherImage) == "string" and settings.LauncherImage:find("%S") and settings.LauncherImage or nil
    if launcherImage then
        local image = create("ImageLabel", self.launcher, {
            Name = "LauncherImage", Image = highResolutionImage(launcherImage), Size = UDim2.fromScale(1, 1),
            ResampleMode = Enum.ResamplerMode.Default,
            BackgroundTransparency = 1, ImageColor3 = Color3.new(1, 1, 1),
            ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0, Active = false, ZIndex = 31,
        })
        create("UICorner", image, {CornerRadius = launcherRadius})
    else
        local launcherIconName = resolveIcon(settings.Mark) or "layers"
        local launcherParts = icon(self.launcher, launcherIconName, palette.accent, 18, UDim2.fromOffset(15, 15))
        for _, part in ipairs(launcherParts or {}) do bindAccent(style, part, tintIconPart) end
    end
    local launcher = self.launcher
    launcher.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if self.destroyed or self.pointerDrag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
        local start = Vector2.new(input.Position.X, input.Position.Y)
        local center = launcher.AbsolutePosition + launcher.AbsoluteSize / 2 - self.viewport.AbsolutePosition
        local moved = false
        local drag
        drag = {input = input, update = function(x, y)
            local delta = Vector2.new(x, y) - start
            if not moved and delta.Magnitude < 7 then return end
            moved = true
            self:PositionLauncher(center + delta)
        end, finish = function()
            if self.destroyed then return end
            if moved then self:QueueSave()
            elseif drag.released then self:SetOpen(true) end
        end}
        self.pointerDrag = drag
    end)
    launcher.Activated:Connect(function(input)
        if input and input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then self:SetOpen(true) end
    end)
    self.notifications = frame(self.gui, palette.background, {
        Size = UDim2.new(1, -math.max(0, margin.X) * 2, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, ZIndex = 20,
    })
    create("UISizeConstraint", self.notifications, {
        MaxSize = Vector2.new(bounded(notificationSettings.Width, 330, 210, 600), 1000),
    })
    self.noticeLayout = stack(self.notifications, bounded(notificationSettings.Gap, 8, 0, 24))
    self:SetNotificationPosition(notificationSettings.Position or "TopRight")

    self.sideSearch = frame(navRegion, palette.rail, {
        Position = UDim2.fromOffset(0, 56), Size = UDim2.fromOffset(180, 51), BackgroundTransparency = 1,
    })
    local searchButton = button(self.sideSearch, "", UDim2.fromOffset(158, 32), function() self:Search() end)
    searchButton.Position = UDim2.fromOffset(10, 9)
    icon(searchButton, "search", textColors.Navigation, 16, UDim2.fromOffset(8, 8))
    text(searchButton, "TextLabel", "Search", 13, {
        Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -78, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Navigation, Active = false,
    })
    local shortcut = text(searchButton, "TextLabel", "Ctrl K", 11, {
        Position = UDim2.new(1, -45, 0, 6), Size = UDim2.fromOffset(38, 20),
        TextColor3 = textColors.Muted, BackgroundColor3 = palette.rail, BackgroundTransparency = 0, Active = false,
    })
    round(shortcut, 4)
    self.nav = scrollingFrame(navRegion, {
        BackgroundColor3 = palette.rail, BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 2, Position = UDim2.fromOffset(4, 56), ClipsDescendants = true,
    })
    create("UIPadding", self.nav, {
        PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 4),
    })
    self.navLayout = stack(self.nav, 3)
    self.dock = frame(navRegion, palette.rail, {
        Size = UDim2.fromOffset(160, 38), Position = UDim2.new(0, 10, 1, -48), Visible = false, BackgroundTransparency = 1,
    })
    function self:RefreshNavigationSurface()
        local textured = self.patternName ~= "Solid" and self.backgroundIntensity > 0
        local transparency = textured and (0.30 + self.glassStrength * 0.38) * math.min(1, self.backgroundIntensity / 0.65) or 0
        sidebar.BackgroundTransparency = transparency
        mobileHeader.BackgroundTransparency = transparency
        self.nav.BackgroundTransparency = self.compact and transparency or 1
        sidebarEdge.Visible = not textured
        headerEdge.Visible = not textured
    end
    stack(self.dock, 4)
    self.navDivider = frame(navRegion, palette.line, {
        Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromOffset(179, 0),
    })
    self.body = frame(self.shell, palette.background, { BackgroundTransparency = 1 })
    self.title = text(self.body, "TextLabel", "", 18, {
        Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -72, 0, 38),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Heading,
    })
    local pageBottomInset = self.resizable and 42 or 12
    self.pages = frame(self.body, palette.background, {
        BackgroundTransparency = 1, ClipsDescendants = true,
        Position = UDim2.fromOffset(pageScrollInset, 60),
        Size = UDim2.new(1, -2 * pageScrollInset, 1, -60 - pageBottomInset),
    })
    style.glassRoot = self.pages

    self.modal = frame(self.shell, Color3.new(0, 0, 0), {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.38, Visible = false, Active = true, ZIndex = 5,
    })
    round(self.modal, 16)
    local backdrop = create("TextButton", self.modal, { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Selectable = false })
    backdrop.Activated:Connect(function() self:CloseModal() end)
    self.panel = frame(self.modal, palette.rail, {
        Size = UDim2.new(1, -28, 0.88, 0), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Active = true, ZIndex = 2, ClipsDescendants = true,
    })
    round(self.panel, 14)
    outline(self.panel)
    self.panelScale = create("UIScale", self.panel, {Scale = 1})
    create("UISizeConstraint", self.panel, { MaxSize = Vector2.new(540, 460) })
    self.modalTitle = text(self.panel, "TextLabel", "", 17, {
        Position = UDim2.fromOffset(18, 9), Size = UDim2.new(1, -78, 0, 34), TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold,
    })
    local close = button(self.panel, "", UDim2.fromOffset(30, 30), function() self:CloseModal() end)
    styleButton(close, true)
    icon(close, "close", textColors.Muted, 16, UDim2.fromOffset(7, 7))
    close.Position = UDim2.new(1, -46, 0, 11)
    local searchSurface = frame(self.panel, palette.rail, {Position = UDim2.fromOffset(16, 49), Size = UDim2.new(1, -32, 0, 42)})
    round(searchSurface, 9)
    local searchStroke = surface(searchSurface)
    icon(searchSurface, "search", textColors.Muted, 18, UDim2.fromOffset(12, 12))
    self.query = text(searchSurface, "TextBox", "", 15, {
        Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -50, 1, 0),
        BackgroundTransparency = 1, ClearTextOnFocus = false, PlaceholderText = "Search...",
        PlaceholderColor3 = textColors.Placeholder, TextColor3 = textColors.Input,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local function searchFocus()
        animate(searchStroke, 0.18, {Color = self.query:IsFocused() and palette.accent or palette.line, Transparency = self.query:IsFocused() and 0 or 0.22})
    end
    self.query.Focused:Connect(searchFocus)
    self.query.FocusLost:Connect(searchFocus)
    bindAccent(style, searchSurface, searchFocus)
    self.resultHeading = text(self.panel, "TextLabel", "QUICK NAVIGATION", 11, {
        Position = UDim2.fromOffset(20, 99), Size = UDim2.new(1, -40, 0, 19),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Muted, Font = Enum.Font.GothamBold,
    })
    self.results = scrollingFrame(self.panel, {
        BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -32, 1, -166),
        Position = UDim2.fromOffset(16, 123), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.28,
    })
    stack(self.results, 4)
    create("UIPadding", self.results, {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 5)})
    self.noResults = text(self.results, "TextLabel", "No matching controls. Try another search.", 14, {
        Size = UDim2.new(1, -6, 0, 56), TextColor3 = textColors.Muted, Visible = false, TextWrapped = true,
    })
    frame(self.panel, palette.line, {Position = UDim2.new(0, 16, 1, -39), Size = UDim2.new(1, -32, 0, 1), BackgroundTransparency = 0.55})
    self.resultFooter = text(self.panel, "TextLabel", "", 11, {
        Position = UDim2.new(0, 18, 1, -34), Size = UDim2.new(1, -36, 0, 28),
        TextColor3 = textColors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
    })
    self.query:GetPropertyChangedSignal("Text"):Connect(function()
        if self.modal.Visible and self.entries then self:RenderResults() end
    end)
    self.query.FocusLost:Connect(function(enter)
        if enter and self.modal.Visible and self.firstResult then self.firstResult() end
    end)

    self.closeShield = create("TextButton", self.shell, {
        Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        AutoButtonColor = false, Selectable = false, Modal = true, ZIndex = 40, Visible = false,
    })

    function self:Resize(force: boolean?, moveNavigation: boolean?)
        local width = self.shell.Size.X.Offset
        self:HideTooltip()
        local compact = self.mobile or width < 650
        local narrow = width < 460
        local navigationHidden = self.navigationHidden
        local stacked = self.mobile or width - ((compact or navigationHidden) and 0 or 180) < 620
        if self.compact == compact and self.narrow == narrow and self.stacked == stacked and not force then return end
        local previousStacked = self.stacked
        local slide = moveNavigation and self.isOpen and self.style.animations and self.compact == compact
        self.compact, self.narrow, self.stacked = compact, narrow, stacked
        self:RefreshNavigationSurface()
        self.navigationToken = (self.navigationToken or 0) + 1
        local token = self.navigationToken
        self:CloseDropdown()
        findButton.Visible = compact or navigationHidden
        findCaption.Visible = not narrow
        findButton.Size = UDim2.fromOffset(narrow and 36 or 92, 36)
        findButton.Position = UDim2.new(1, narrow and -172 or -228, 0, 10)
        dragHandle.Size = UDim2.new(1, (compact or navigationHidden) and (narrow and -180 or -236) or -134, 1, 0)
        sidebar.Visible = not compact
        mobileHeader.Visible = compact or navigationHidden
        brandTitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 182 or 238), 0, settings.Subtitle and 24 or 56)
            or UDim2.fromOffset(168 - brandInset, settings.Subtitle and 24 or 56)
        if subtitle then
            subtitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 182 or 238), 0, 17) or UDim2.fromOffset(168 - brandInset, 17)
        end
        local dockHeight = #self.dockedTabs * 36 + math.max(0, #self.dockedTabs - 1) * 4
        self.dock.Size = UDim2.fromOffset(160, dockHeight)
        self.dock.Position = UDim2.new(0, 10, 1, -dockHeight - 12)
        self.dock.Visible = not compact and dockHeight > 0
        self.sideSearch.Visible = not compact
        self.nav.ScrollingEnabled = not navigationHidden
        self.nav.Position = UDim2.fromOffset(4, compact and 56 or 107)
        self.nav.Size = compact and UDim2.new(1, -8, 0, 53)
            or UDim2.new(0, 172, 1, -115 - (dockHeight > 0 and dockHeight + 20 or 0))
        self.navLayout.FillDirection = compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self.nav.ScrollingDirection = compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self.nav.AutomaticCanvasSize = compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        self.navDivider.Size = compact and UDim2.new(1, 0, 0, 1) or UDim2.new(0, 1, 1, 0)
        self.navDivider.Position = compact and UDim2.fromOffset(0, 111) or UDim2.fromOffset(179, 0)
        local left = (compact or navigationHidden) and 0 or 180
        local topInset = navigationHidden and 56 or compact and 112 or 0
        local regionPosition = UDim2.fromOffset(navigationHidden and not compact and -180 or 0, navigationHidden and compact and -56 or 0)
        local duration = slide and 0.25 or 0
        local layoutStacked = stacked
        if slide then layoutStacked = previousStacked end
        local transitionDirection = Enum.EasingDirection.InOut
        navRegion.Visible = not navigationHidden or slide == true
        animate(self.body, duration, {
            Position = UDim2.fromOffset(left, topInset), Size = UDim2.new(1, -left, 1, -topInset),
        }, Enum.EasingStyle.Cubic, nil, transitionDirection)
        if not slide then animate(navRegion, 0, {Position = regionPosition}) end
        for _, tab in ipairs(self.tabs) do
            local parent = not compact and tab.docked and self.dock or self.nav
            if tab.button.Parent ~= parent then tab.button.Parent = parent end
            tab.button.Size = compact and UDim2.fromOffset(118, 40) or UDim2.new(1, 0, 0, 36)
            local singleColumn = layoutStacked or tab.preferredColumns == 1
            if tab.compact ~= singleColumn then
                tab.compact = singleColumn
                tab.columns.Visible = not singleColumn
                for index, section in ipairs(tab.sections) do
                    section.container.Parent = singleColumn and tab.grid or tab.columnFrames[(index - 1) % 2 + 1]
                end
            end
        end
        if slide then
            animate(navRegion, duration, {Position = regionPosition}, Enum.EasingStyle.Cubic, function()
                if self.destroyed or self.navigationToken ~= token then return end
                if stacked ~= previousStacked then self:Resize(true) else navRegion.Visible = not navigationHidden end
            end, transitionDirection)
        end
    end

    self.shell:GetPropertyChangedSignal("Size"):Connect(function() self:Resize() end)
    self.viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:FitWindow() end)
    table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, processed)
        if self.closing then return end
        local key = input.KeyCode
        if self.bindCapture then
            if input.UserInputType == Enum.UserInputType.Keyboard and key ~= Enum.KeyCode.Unknown then
                local callback = self.bindCapture
                self.bindCapture = nil
                table.clear(pressedKeys)
                callback(key ~= Enum.KeyCode.Escape and key or nil)
            end
            return
        end
        if key == Enum.KeyCode.Escape and (self.modal.Visible or self.closeDropdown or self.inlineDropdownClose) then
            self:CloseModal()
            return
        end
        if self.entries and self.modal.Visible and (key == Enum.KeyCode.Up or key == Enum.KeyCode.Down) then
            self:MoveSearchSelection(key == Enum.KeyCode.Down and 1 or -1)
            return
        end
        if processed or UserInputService:GetFocusedTextBox() then return end
        if key == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            table.clear(pressedKeys)
            if not self.isOpen then self:SetOpen(true) end
            self:Search()
        elseif table.find(toggleKeys, key) then
            pressedKeys[key] = true
        end
    end))
    table.insert(self.connections, UserInputService.InputChanged:Connect(function(input)
        if self.tooltipSource and input.UserInputType == Enum.UserInputType.MouseMovement then self:PlaceTooltip() end
        local drag = self.pointerDrag
        if not drag then return end
        if input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
            drag.update(input.Position.X, input.Position.Y)
        end
    end))
    table.insert(self.connections, UserInputService.InputEnded:Connect(function(input)
        local drag = self.pointerDrag
        if drag and (input == drag.input or (input.UserInputType == Enum.UserInputType.MouseButton1
            and drag.input.UserInputType == Enum.UserInputType.MouseButton1)) then
            drag.released = true
            self:ReleasePointer()
        end
        local key = input.KeyCode
        if not pressedKeys[key] then return end
        table.clear(pressedKeys)
        if not UserInputService:GetFocusedTextBox() then self:SetOpen(not self.isOpen) end
    end))
    table.insert(self.connections, UserInputService.WindowFocusReleased:Connect(function()
        self.windowFocused = false
        syncPatternMotion(self)
        self:HideTooltip()
        table.clear(pressedKeys)
        self:ReleasePointer()
    end))
    table.insert(self.connections, UserInputService.WindowFocused:Connect(function()
        self.windowFocused = true
        syncPatternMotion(self)
    end))
    if UserInputService.TouchEnabled then
        table.insert(self.connections, UserInputService.TouchTap:Connect(function(positions, processed)
            if not processed and #positions == 2 and not self.launcherEnabled and not self.isOpen then self:SetOpen(true) end
        end))
    end
    self.gui.Destroying:Connect(function()
        if self.destroyed then return end
        self:FlushSettings()
        self.pointerDrag = nil
        self.destroyed = true
        for target in pairs(runningTweens) do
            if target == self.gui or target:IsDescendantOf(self.gui) then runningTweens[target] = nil end
        end
        stopPattern(self)
        for _, connection in ipairs(self.connections) do connection:Disconnect() end
        table.clear(self.connections)
        for _, notice in ipairs(self.notices) do
            if notice.timer then task.cancel(notice.timer) end
            if notice.progress then notice.progress:Cancel(); notice.progress:Destroy() end
        end
        table.clear(self.notices)
        for _, image in pairs(style.iconImages) do
            if image then image:Destroy() end
        end
        table.clear(style.iconImages)
        if style.wheelImage then style.wheelImage:Destroy() end
        if style.gripImage then style.gripImage:Destroy() end
        table.clear(style.corners)
        table.clear(style.accentBindings)
        table.clear(self.textRows)
    end)
    self:FitWindow()
    self:Resize()
    return self
end

