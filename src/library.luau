-- From Uiverse.io by Cybercom682 - https://uiverse.io/Cybercom682/empty-wolverine-58
-- MIT License, Copyright (c) Cybercom682
-- UI Library / Graphite V11: standalone, visual-only preview.
-- Inline single-select / multi-select dropdowns and two-column component lab.
-- Visual inspiration: https://uiverse.io/adamgiebl/wise-moth-35 (adamgiebl)
-- Native Luau styling; no CSS or third-party code downloaded.
-- No network requests, remote events, gameplay changes, or persistent storage.
-- Controls change only this interface and temporary example values.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

local defaultTheme = {
    background = Color3.fromRGB(22, 22, 23),
    rail = Color3.fromRGB(17, 17, 18),
    card = Color3.fromRGB(28, 28, 30),
    control = Color3.fromRGB(38, 38, 40),
    line = Color3.fromRGB(75, 75, 78),
    text = Color3.fromRGB(244, 245, 247),
    muted = Color3.fromRGB(167, 174, 185),
    accent = Color3.fromRGB(255, 160, 80),
    accentSurface = Color3.fromRGB(45, 36, 31),
    ink = Color3.fromRGB(31, 22, 16),
}

local windowStyles = setmetatable({}, { __mode = "k" })

local function styleFor(parent: Instance)
    local gui = parent:IsA("ScreenGui") and parent or parent:FindFirstAncestorWhichIsA("ScreenGui")
    return gui and windowStyles[gui] or { theme = defaultTheme, textColors = { Primary = defaultTheme.text, Button = defaultTheme.text, Input = defaultTheme.text, Placeholder = defaultTheme.muted }, font = Enum.Font.GothamMedium, textScale = 1, cornerRadius = 12 }
end

local function bounded(value: number?, default: number, minimum: number, maximum: number): number
    if type(value) ~= "number" or value ~= value then return default end
    return math.clamp(value, minimum, maximum)
end

type Properties = { [string]: any }
type Action = () -> ()

local function create(className: string, parent: Instance, properties: Properties): any
    local object = Instance.new(className) :: any
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end

local function round(parent: Instance, radius: number)
    local style = styleFor(parent)
    local corner = create("UICorner", parent, { CornerRadius = UDim.new(0, math.round(radius * style.cornerRadius / 12)) })
    if style.corners then style.corners[corner] = radius end
end

-- Neutral multipliers keep all gradients compatible with custom theme colors.
local function polish(parent: Instance, top: number?, bottom: number?)
    local gradient = create("UIGradient", parent, {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(top or 1, top or 1, top or 1)),
            ColorSequenceKeypoint.new(0.58, Color3.new(0.94, 0.94, 0.94)),
            ColorSequenceKeypoint.new(1, Color3.new(bottom or 0.82, bottom or 0.82, bottom or 0.82)),
        }),
    })
    return gradient
end

local function outline(parent: Instance)
    local stroke = create("UIStroke", parent, { Color = styleFor(parent).theme.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.22 })
    polish(stroke, 1, 0.48)
    return stroke
end

local function surface(parent: Instance)
    polish(parent, 1, 0.84)
    return outline(parent)
end

local function text(parent: Instance, className: string, value: string, size: number, props: Properties?)
    local style = styleFor(parent)
    local properties: Properties = {
        Text = value,
        TextSize = math.round(size * style.textScale),
        Font = style.font,
        TextColor3 = style.textColors.Primary,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }
    for key, setting in pairs(props or {}) do properties[key] = setting end
    return create(className, parent, properties)
end

local function frame(parent: Instance, color: Color3, props: Properties?)
    local properties: Properties = { BackgroundColor3 = color, BorderSizePixel = 0 }
    for key, setting in pairs(props or {}) do properties[key] = setting end
    return create("Frame", parent, properties)
end

local iconMasks = {
    info = "000000000001100000000000000000016adeeda6200000000000007efffeefffe810000000001bffa531125affc200000001cfc4000000003bfd2000000cfb100000000000afd100007fc100000bc100000bf90001ef3000000de1000002ef2006fb00000001100000009f800af500000000000000004fc00df20000000bc10000001ee11ee10000000ef20000000df21ee10000000cf20000000df20df20000000df20000001ee10af50000000df20000003fc006fa0000000df20000008f8002ef2000000cd1000001ef30008fb00000011000000afa00001dfa0000000000008fe2000002dfb2000000002afe400000002dfe94100138efe400000000019fffeddefffa200000000000027ceffec830000000000000000012210000000000",
    sidebar = "0000000000000000000000000000011111111111111100000008deeeeeeeeeeeeeee9100008ffeeeffeeeeeeeeeffa0000ef4111df3111111113ef2001ee0000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ef3000df2000000002ef20009fedddffdddddddddefb00001affffffffffffffffb100000022222222222222220000000000000000000000000000",
    sort = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001bc100000000000000000001bffc1000000000000000001bfdcfc10000000000000001bfd21cfc100000000000000bfd2001cfd10000000000000cd200001ce10000000000000110000001100000000000000000000000000000000000000000000000000000000000000000000000000000000000000bc100001bc10000000000000cfc1001bfe100000000000001cfc10bfd20000000000000001cfcbfd2000000000000000001cffd200000000000000000001cd20000000000000000000001100000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    search = "000000000000000000000000000000000000000000000000000000016cccc72000000000000001aefffffffb2000000000003dfe943349efd40000000002efb20000002bff300000000afb0000000000afb00000003fe200000000001ef40000009f90000000000007fa000000bf40000000000003fc000001ef20000000000001fe100001ef20000000000001ee100000bf40000000000003fc0000009f80000000000007fa0000004fe200000000001ef50000000afa00000000009fb000000003ffa10000001aff40000000004efd832237dfffb10000000002bffffffffb4cfc1000000000027dddd83001cfc1000000000000000000001cfc0000000000000000000001cc00000000000000000000000000000000000000000000000000",
    overview = "000000000000000000000000000000000069c700000000000000000009ffffa00000000000000001bfe65dfb100000000000002cfc2002cfc2000000000004efb100001bfd30000000005ff9000000009fe500000008ff700000000008ff6000005fe60000000000006ff70000cf6000000000000005fe0001ee1000000000000001fd0001ee10005bbcdeb10002fd0001ee1000bffffffb0002fd0001ee1000af6212ef1002fd0001ee1000bf3001ee1002fd0001ee1000bf4001ee1003fc0001ee1000bf3001ee1003fc0001ee1000cf3001ee1003fc0001ee1000cf2001ee1002fc0000cf7333df4223ee2116fd00004fffffffffffffeeeff8000008bbbbddccccddddec5000000000000000000100000000000000000000000000000000",
    controls = "0000000000000000000000000000000000000000000000000000bb00000bb00000bb00000001ff10001ff10001ff10000001ee10001ee10001ee10000001ee10001ee10001ee10000001ee10001ee10001ee10000001ee100beffeb001ee10000001ee100bffffb001ee10000001ff100022220001ee10000000bb000000000001ee100000000000000bb00001ff100000000000001ff10000bb000000bddddb001ee1000000000000bffffb001ee100000000000003ee30001ee100bddddb000001ee10001ee100bffffb000001ee10001ee10003ee30000001ee10001ee10001ee10000001ee10001ee10001ee10000001ff10001ff10001ff10000000bb00000bb00000bb0000000000000000000000000000000000000000000000000000",
    settings = "0000000000000000000000000000000000000000000000000000000000000bb0000000000001111111001ef31111100000beeeeeeeb00dfeeeeeeb0000beeeeeeeb00dfeeeeeeb000001111111001ef3111110000000000000000bb0000000000000000000000000000000000000000bb0000000000000000001111ef20011111111100000beeeeff20beeeeeeeeeb0000beeeeff20beeeeeeeeeb000001111ef2001111111110000000000bb000000000000000000000000000000000000000000000000000000bb0000000000111111111001ef311100000beeeeeeeeeb00dfeeeeb0000beeeeeeeeeb00dfeeeeb00000111111111001ef3111000000000000000000bb0000000000000000000000000000000000000000000000000000000",
    notice = "00000000000000000000000000000000137cc7310000000000000003dffffffd400000000000004efc7337bfe4000000000001ef90000008fe100000000005fc00000000bf60000000000cf5000000004fc0000000000ef2000000001ef1000000002fe1000000000df3000000003fc0000000000bf4000000005fa00000000009f6000000007f800000000007f800000001cf500000000004fd10000009fc100000000000bfa000005fe20000000000001ef60000bf7010000000000006fc0000dfddddddddddddddddfd00004cffffffffffffffffd4000000222222222222222200000000000000000000000000000000000008d65d90000000000000000008ffff800000000000000000004cc50000000000000000000000000000000000",
    pin = "0000000000010000000000000000000037adb8630000000000000007ffffffff92000000000002bff953469efe20000000001efd40000001afc100000000bfb1000000001cfa00000004fe20018ac71002ef50000007f9000bffffd2007f8000000af6009fd55cf9004fb000000df301ef3002fd102fe100001ef201ef2002fe101ee100000bf4009fc44bf9003fc0000009f8001cffffe3007fa0000003fe10028bd81001df40000000af800000000007fc000000003fe2000000001ef4000000000afc10000000bfb00000000001cfa0000009fd1000000000002df800007fe200000000000003ef7006ff40000000000000005ff98ff6000000000000000004effe500000000000000000002bc30000000000000000000000000000000000",
    close = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000cc1000000001bc0000000000cfc10000001bfc00000000001cfc100001bfc2000000000001cfc1001bfc200000000000001cfc10bfc20000000000000001cfbbfd2000000000000000001bffc10000000000000000000bffb1000000000000000001bfccfc10000000000000001bfd11cfc100000000000001bfc2001cfc1000000000001bfc200001cfc10000000000cfc20000001cfc0000000000cc2000000001cc00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    minus = "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000beddddddddddddeb00000000bffffffffffffffb0000000002222222222222200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    plus = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000bb0000000000000000000001ef2000000000000000000000df2000000000000000000000df2000000000000000000000df2000000000000000000000df2000000000000000000001df200000000000000bedddddffdddddeb00000000bffffffffffffffb000000000222222df3222220000000000000000df1000000000000000000000df2000000000000000000000df2000000000000000000000df2000000000000000000001ef2000000000000000000000bb00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    chevron = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000cc1000000001bc0000000000cfc10000001bfc00000000001cfc100001bfc2000000000001cfc1001bfc200000000000001cfc10bfc20000000000000001cfbbfd2000000000000000001cffd200000000000000000001bc20000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    layers = "00000000000000000000000000000000039cc9300000000000000004affffffa40000000000005bffe8338effc5000000016cffd72000017dffd610003dffc610000000015cffe300cfb4000000000000004afc00cfa30000000000000029fc003effb500000000004bffe300017dffc61000015cffe8200000016cffd7227dffd6100000bc00005bffffffb51000cb00cfb400004adda400004afc003dffc610000000015bffe300016cffd82000027dffd7100000004afffa339effb5100000bc000039effffe930000cb00cfb4000017dd7200004afc003dffc610000100015bffe300016cffd82000027dffd7100000004afffa339effb500000000000039effffe93000000000000000016cd72000000000000000000000000000000000",
    resize = "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001bc000000000000000000001bfc00000000000000000001bfc20000000000000000001bfc20000000000000000001bfc20000000000000000001bfc20000000000000000001bfc20000000000000000001bfc2000bc00000000000001bfc2001bfc0000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2001bfc2001bc0000000cfc2000cfc2000cfc0000000cc20000cc20000cc2000000000000000000000000000000000000000000000000000000000000000000000000000",
}

local iconDimensions = Vector2.new(24, 24)
local AssetService = game:GetService("AssetService")
local maskRuns = {}

local function iconTexture(style, name: string)
    if style.iconImagesDisabled then return nil end
    local cached = style.iconImages[name]
    if cached ~= nil then return cached or nil end
    local image
    local success = pcall(function()
        image = AssetService:CreateEditableImage({ Size = iconDimensions })
        assert(image, "Editable image budget unavailable")
        local pixels = buffer.create(24 * 24 * 4)
        local mask = iconMasks[name]
        for index = 1, #mask do
            local alpha = (tonumber(mask:sub(index, index), 16) or 0) * 17
            buffer.writeu32(pixels, (index - 1) * 4, 0xFFFFFF + alpha * 0x1000000)
        end
        image:WritePixelsBuffer(Vector2.zero, iconDimensions, pixels)
    end)
    if not success then
        if image then image:Destroy() end
        style.iconImagesDisabled = true
        return nil
    end
    style.iconImages[name] = image
    return image
end

local function iconRuns(name: string)
    local cached = maskRuns[name]
    if cached then return cached end
    local mask = iconMasks[name]
    local runs = {}
    local active = {}
    for row = 0, 23 do
        local nextActive = {}
        local col = 0
        while col < 24 do
            local digit = row * 24 + col + 1
            local alpha = math.round((tonumber(mask:sub(digit, digit), 16) or 0) / 3)
            local first = col
            repeat
                col += 1
                digit += 1
            until col >= 24 or math.round((tonumber(mask:sub(digit, digit), 16) or 0) / 3) ~= alpha
            if alpha > 0 then
                local key = (first * 25 + (col - first)) * 6 + alpha
                local run = active[key]
                if run then
                    run.height += 1
                else
                    run = { x = first, y = row, width = col - first, height = 1, alpha = alpha / 5 }
                    table.insert(runs, run)
                end
                nextActive[key] = run
            end
        end
        active = nextActive
    end
    maskRuns[name] = runs
    return runs
end

local function tintIconPart(part: GuiObject, color: Color3)
    if part:IsA("ImageLabel") then part.ImageColor3 = color else part.BackgroundColor3 = color end
end

local function tintIcon(parts, color: Color3)
    if not parts then return end
    for _, part in ipairs(parts) do tintIconPart(part, color) end
end

local function bindAccent(style, object: GuiObject, apply)
    style.accentBindings[object] = apply
end

local function icon(parent: Instance, name: string, color: Color3, size: number, position: UDim2)
    if not iconMasks[name] then return nil end
    local style = styleFor(parent)
    local image = style.iconImages and iconTexture(style, name)
    if image then
        local label = Instance.new("ImageLabel")
        local success = pcall(function() label.ImageContent = Content.fromObject(image) end)
        if success then
            label.Size = UDim2.fromOffset(size, size)
            label.Position = position
            label.BackgroundTransparency = 1
            label.Active = false
            label.ImageColor3 = color
            label.Parent = parent
            return {label}, label
        end
        label:Destroy()
        style.iconImagesDisabled = true
    end
    local holder = frame(parent, color, {
        Size = UDim2.fromOffset(size, size), Position = position, BackgroundTransparency = 1, Active = false,
    })
    local parts = {}
    for _, run in ipairs(iconRuns(name)) do
        local part = frame(holder, color, {
            Position = UDim2.fromScale(run.x / 24, run.y / 24),
            Size = UDim2.fromScale(run.width / 24, run.height / 24),
            BackgroundTransparency = 1 - run.alpha, Active = false,
        })
        table.insert(parts, part)
    end
    return parts, holder
end

local function stack(parent: Instance, gap: number)
    return create("UIListLayout", parent, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) })
end

-- One heartbeat driver, independent property channels, and interruption-safe completion.
-- Native GUI property interpolation avoids overlapping Tween cancellation across controls.
local MotionRunService = game:GetService("RunService")
local runningTweens = {}
local motionConnection
local function interpolate(from, goal, alpha)
    local kind = typeof(from)
    if kind == "number" then return from + (goal - from) * alpha end
    if kind == "Color3" or kind == "Vector2" or kind == "UDim2" or kind == "Vector3" then
        return from:Lerp(goal, alpha)
    end
    return alpha >= 1 and goal or from
end
local function retire(channel, cancelled, callbacks)
    local batch = channel.batch
    batch.remaining -= 1
    if cancelled then batch.cancelled = true end
    if batch.remaining == 0 and not batch.cancelled and batch.finished then
        table.insert(callbacks, batch.finished)
    end
end
local function startMotion()
    if motionConnection then return end
    motionConnection = MotionRunService.Heartbeat:Connect(function(dt)
        local callbacks = {}
        for target, channels in pairs(runningTweens) do
            for key, channel in pairs(channels) do
                if not target.Parent then
                    channels[key] = nil
                    retire(channel, true, callbacks)
                else
                    channel.elapsed += dt
                    local alpha = channel.style.animations == false and 1 or math.clamp(channel.elapsed / channel.duration, 0, 1)
                    local eased = TweenService:GetValue(alpha, channel.easing, Enum.EasingDirection.Out)
                    local ok = pcall(function()
                        (target :: any)[key] = alpha >= 1 and channel.goal or interpolate(channel.from, channel.goal, eased)
                    end)
                    -- Property-change callbacks may already have replaced this channel.
                    if channels[key] == channel and (not ok or alpha >= 1) then
                        channels[key] = nil
                        retire(channel, not ok, callbacks)
                    end
                end
            end
            if next(channels) == nil then runningTweens[target] = nil end
        end
        if next(runningTweens) == nil and motionConnection then
            motionConnection:Disconnect()
            motionConnection = nil
        end
        for _, callback in ipairs(callbacks) do callback() end
    end)
end
local function animate(target: Instance, duration: number, properties: Properties, easing: Enum.EasingStyle?, finished: (() -> ())?)
    if not target.Parent then return end
    local style = styleFor(target)
    local channels = runningTweens[target]
    if not channels then channels = {}; runningTweens[target] = channels end
    local callbacks = {}
    for key in pairs(properties) do
        local old = channels[key]
        if old then channels[key] = nil; retire(old, true, callbacks) end
    end
    if style.animations == false or duration <= 0 then
        for key, value in pairs(properties) do (target :: any)[key] = value end
        if next(channels) == nil then runningTweens[target] = nil end
        if finished then finished() end
        return
    end
    local batch = {remaining = 0, cancelled = false, finished = finished}
    for key, goal in pairs(properties) do
        local from = (target :: any)[key]
        if from ~= goal then
            batch.remaining += 1
            channels[key] = {from = from, goal = goal, elapsed = 0,
                duration = math.max(0.001, duration / (style.animationSpeed or 1)),
                easing = easing or Enum.EasingStyle.Quart, style = style, batch = batch}
        end
    end
    if batch.remaining == 0 then
        if next(channels) == nil then runningTweens[target] = nil end
        if finished then finished() end
    else
        startMotion()
    end
end

local buttonStates = setmetatable({}, { __mode = "k" })
-- Glass only applies to content controls, not modal dialogs or notifications.
local function registerGlass(object: GuiObject, strength: number)
    local style = styleFor(object)
    if not style.glassBindings or not style.glassRoot or not object:IsDescendantOf(style.glassRoot) then return end
    local function refresh()
        animate(object, 0.18, {BackgroundTransparency = strength * (style.glassAmount or 0)})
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
    local scale = create("UIScale", element, { Scale = 1 })
    local stroke = create("UIStroke", element, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1.2, Color = theme.line, Transparency = 1 })
    local sheen = polish(element, 1, 0.90)
    polish(stroke, 1, 0.48)
    local function refresh(animated: boolean)
        local tint = element:GetAttribute("GraphiteButtonTint")
        local base = typeof(tint) == "Color3" and tint or theme.control
        local active = hover or focused or pressed
        local goal = {
            BackgroundColor3 = base:Lerp(pressed and theme.ink or theme.text, pressed and 0.24 or active and 0.10 or 0),
            BackgroundTransparency = state.quiet and not active and 1 or ((style.glassRoot and element:IsDescendantOf(style.glassRoot)) and (style.glassAmount or 0) * (pressed and 0.40 or active and 0.50 or 0.70) or 0),
        }
        local border = { Color = focused and theme.accent or active and theme.line:Lerp(theme.text, 0.25) or theme.line, Transparency = active and 0.12 or state.quiet and 1 or 0.28 }
        sheen.Enabled = not (state.quiet and not active)
        local offset = { Offset = Vector2.new(0, pressed and -0.12 or active and 0.10 or 0) }
        element.TextColor3 = style.textColors.Button
        local size = { Scale = pressed and 0.975 or 1 }
        if animated then
            animate(element, 0.14, goal)
            animate(stroke, 0.14, border)
            animate(scale, 0.16, size, Enum.EasingStyle.Quad)
            animate(sheen, 0.20, offset)
        else
            for key, value in pairs(goal) do element[key] = value end
            for key, value in pairs(border) do stroke[key] = value end
            scale.Scale = size.Scale
            sheen.Offset = offset.Offset
        end
    end
    state.refresh = refresh
    if style.glassBindings and style.glassRoot and element:IsDescendantOf(style.glassRoot) then
        style.glassBindings[element] = function() refresh(true) end
    end
    buttonStates[element] = state
    bindAccent(style, element, function() refresh(true) end)
    element.MouseEnter:Connect(function() hover = true; refresh(true) end)
    element.MouseLeave:Connect(function() hover, pressed = false, false; refresh(true) end)
    element.SelectionGained:Connect(function() focused = true; refresh(true) end)
    element.SelectionLost:Connect(function() focused, pressed = false, false; refresh(true) end)
    element.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then pressed = true; refresh(true) end
    end)
    element.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then pressed = false; refresh(true) end
    end)
    element.Activated:Connect(function() pressed = false; refresh(true) end)
    refresh(false)
end

local function button(parent: Instance, title: string, size: UDim2, action: Action, manual: boolean?)
    local element = text(parent, "TextButton", title, 15, {
        Size = size, BackgroundColor3 = styleFor(parent).theme.control, BackgroundTransparency = 0,
        TextColor3 = styleFor(parent).textColors.Button, AutoButtonColor = false,
    })
    round(element, 8)
    if not manual then styleButton(element) end
    element.Activated:Connect(action)
    return element
end

local function field(parent: Instance, placeholder: string, size: UDim2)
    local element = text(parent, "TextBox", "", 14, {
        Size = size, BackgroundColor3 = styleFor(parent).theme.control, BackgroundTransparency = 0,
        PlaceholderText = placeholder, PlaceholderColor3 = styleFor(parent).textColors.Placeholder, ClearTextOnFocus = false,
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
        animate(stroke, 0.18, {Color = focused and theme.accent or theme.line, Transparency = focused and 0 or 0.22})
        animate(element, 0.18, {BackgroundColor3 = focused and theme.card or theme.rail})
    end
    element.Focused:Connect(refresh)
    element.FocusLost:Connect(refresh)
    bindAccent(styleFor(element), element, refresh)
    return element
end

type NotificationPosition = "TopLeft" | "TopCenter" | "TopRight" | "BottomLeft" | "BottomCenter" | "BottomRight"

type NotificationSettings = {
    Position: NotificationPosition?,
    Offset: Vector2?,
    Width: number?,
    Gap: number?,
    MaxVisible: number?,
    Duration: number?,
    Icon: string?,
    Dismissible: boolean?,
}

type WindowOptions = {
    Parent: PlayerGui?,
    Title: string?,
    Subtitle: string?,
    Mark: string?,
    Id: string?,
    OpenOnLoad: boolean?,
    ToggleKeys: {Enum.KeyCode}?,
    Theme: {[string]: Color3}?,
    TextColors: {
        Primary: Color3?, Muted: Color3?, Heading: Color3?, Section: Color3?,
        Navigation: Color3?, NavigationActive: Color3?, Button: Color3?,
        Input: Color3?, Placeholder: Color3?, NotificationTitle: Color3?, NotificationBody: Color3?,
    }?,
    Font: Enum.Font?,
    TextScale: number?,
    CornerRadius: number?,
    InitialSize: Vector2?,
    MinSize: Vector2?,
    MaxSize: Vector2?,
    Resizable: boolean?,
    WindowPosition: UDim2?,
    DisplayOrder: number?,
    LauncherText: string?,
    Animations: boolean?,
    AnimationSpeed: number?,
    Notifications: NotificationSettings?,
}

type NotificationOptions = {
    Kind: string?,
    Title: string?,
    Text: string,
    Duration: number?,
    Icon: string?,
    Accent: Color3?,
    BackgroundColor: Color3?,
    TextColor: Color3?,
    Dismissible: boolean?,
}

type LabelOptions = { Color: Color3?, RichText: boolean? }
type TabOptions = { Columns: number?, Dock: boolean? }
type ControlOptions = { Description: string?, Variant: string? }
type SectionOptions = { Collapsible: boolean?, Collapsed: boolean? }
type ListEntry = { title: string, action: Action, subtitle: string?, glyph: string? }

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

-- @THEMES@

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
        theme = palette, textColors = textColors, font = settings.Font or Enum.Font.GothamMedium,
        textScale = bounded(settings.TextScale, 1, 0.9, 1.2),
        cornerRadius = bounded(settings.CornerRadius, 12, 0, 24),
        animations = settings.Animations ~= false, iconImages = {},
        corners = setmetatable({}, {__mode = "k"}), accentBindings = setmetatable({}, {__mode = "k"}),
        glassBindings = setmetatable({}, {__mode = "k"}), glassAmount = 0,
        animationSpeed = bounded(settings.AnimationSpeed, 1, 0.25, 4),
    }
    local toggleKeys = table.clone(settings.ToggleKeys or {Enum.KeyCode.RightShift, Enum.KeyCode.RightControl})
    if #toggleKeys == 0 then toggleKeys = {Enum.KeyCode.RightShift} end
    local pressedKeys = {}
    local self = setmetatable({
        tabs = {}, dockedTabs = {}, records = {}, connections = {}, notices = {}, active = nil, destroyed = false,
        style = style, notificationSettings = notificationSettings, noticeMargin = margin, noticeSerial = 0, resultRows = {}, visibleResults = 0,
        windowPosition = settings.WindowPosition or UDim2.fromScale(0.5, 0.5),
        initialSize = settings.InitialSize or settings.MaxSize or Vector2.new(850, 530),
        minSize = settings.MinSize or Vector2.new(390, 300),
        maxSize = settings.MaxSize or Vector2.new(1280, 900),
        resizable = settings.Resizable ~= false,
        maximized = false, navigationHidden = false, descriptionsVisible = false,
        uiScale = 1,
        mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled, toggleKeys = toggleKeys,
    }, Window)
    local existing = parent:FindFirstChild(guiName)
    if existing then existing:Destroy() end
    self.gui = create("ScreenGui", parent, {
        Name = guiName, ResetOnSpawn = false, Enabled = true, DisplayOrder = math.round(bounded(settings.DisplayOrder, 100, 0, 10000)), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    windowStyles[self.gui] = style
    local camera = workspace.CurrentCamera
    if self.mobile and camera and math.min(camera.ViewportSize.X,camera.ViewportSize.Y) < 480 then self.uiScale = 0.5 end
    self.preferredSize = self.initialSize
    self.viewport = frame(self.gui, palette.background, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    })
    self.shell = frame(self.viewport, palette.background, {
        Size = UDim2.new(1, -24, 1, -24), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = self.windowPosition, ClipsDescendants = true,
    })
    round(self.shell, 16)
    surface(self.shell)
    self.openScale = create("UIScale", self.shell, { Scale = self.uiScale })

    local top = frame(self.shell, palette.rail, {
        Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, ZIndex = 3,
    })
    local sidebar = frame(self.shell, palette.rail, { Size = UDim2.new(0, 180, 1, 0) })
    round(sidebar, 16)
    frame(sidebar, palette.rail, { Size = UDim2.new(0, 32, 1, 0), Position = UDim2.new(1, -32, 0, 0) })
    local mobileHeader = frame(self.shell, palette.rail, { Size = UDim2.new(1, 0, 0, 56), Visible = false })
    round(mobileHeader, 16)
    frame(mobileHeader, palette.rail, { Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 28) })
    local brandInset = settings.Mark and 51 or 14
    if settings.Mark then
        local mark = frame(top, palette.accentSurface, {
            Position = UDim2.fromOffset(13, 12), Size = UDim2.fromOffset(28, 28),
        })
        round(mark, 8)
        local parts = icon(mark, iconMasks[settings.Mark] and settings.Mark or "layers", palette.accent, 18, UDim2.fromOffset(5, 5))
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
        end}
    end)
    local headerActions = {
        { name = "ToggleDescriptions", glyph = "info", hint = "Show or hide control descriptions", action = function() self:SetDescriptionsVisible(not self.descriptionsVisible) end },
        { name = "ToggleTabBar", glyph = "sidebar", hint = "Show or hide the tab bar", action = function() self:SetTabBarVisible(self.navigationHidden) end },
        { name = "Minimize", glyph = "minus", hint = "Minimize the window", action = function() self:SetOpen(false) end },
    }
    local headerHint = text(top, "TextLabel", "", 12, {
        Position = UDim2.new(1, -221, 0, 47), Size = UDim2.fromOffset(207, 27),
        BackgroundColor3 = palette.control, BackgroundTransparency = 0, Visible = false, ZIndex = 4,
    })
    round(headerHint, 7)
    outline(headerHint)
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
        control.MouseEnter:Connect(function()
            headerHint.Text = entry.hint
            headerHint.Visible = true
        end)
        control.MouseLeave:Connect(function() headerHint.Visible = false end)
        control.Activated:Connect(function() headerHint.Visible = false end)
        local parts = icon(control, entry.glyph, textColors.Muted, 16, UDim2.fromOffset(8, 8))
        if index == 1 then self.descriptionIcon = parts end
        if index == 2 then self.navigationIcon = parts end
    end

    self.grip = create("TextButton", self.shell, {
        Name = "ResizeGrip", Text = "", BackgroundTransparency = 1, AutoButtonColor = false,
        BorderSizePixel = 0, Size = UDim2.fromOffset(38, 38), AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2), ZIndex = 4, Selectable = false, Visible = self.resizable,
    })
    local gripParts = icon(self.grip, "resize", textColors.Muted, 17, UDim2.fromOffset(12, 12))
    local hovering = false
    local held = false
    local function updateGrip()
        local color = held and palette.accent or hovering and textColors.Primary or textColors.Muted
        tintIcon(gripParts, color)
    end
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
    create("UICorner", self.launcher, {CornerRadius = UDim.new(0.5, 0)})
    styleButton(self.launcher)
    local launcherIconName = settings.Mark and iconMasks[settings.Mark] and settings.Mark or "layers"
    local launcherParts = icon(self.launcher, launcherIconName, palette.accent, 18, UDim2.fromOffset(15, 15))
    for _, part in ipairs(launcherParts or {}) do bindAccent(style, part, tintIconPart) end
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
            if not self.destroyed and drag.released and not moved then self:SetOpen(true) end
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

    self.sideSearch = frame(self.shell, palette.rail, {
        Position = UDim2.fromOffset(0, 56), Size = UDim2.fromOffset(180, 51),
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
    self.nav = create("ScrollingFrame", self.shell, {
        BackgroundColor3 = palette.rail, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 2, Position = UDim2.fromOffset(0, 56),
    })
    create("UIPadding", self.nav, {
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
    })
    self.navLayout = stack(self.nav, 3)
    self.dock = frame(self.shell, palette.rail, {
        Size = UDim2.fromOffset(160, 38), Position = UDim2.new(0, 10, 1, -48), Visible = false,
    })
    stack(self.dock, 4)
    self.navDivider = frame(self.shell, palette.line, {
        Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromOffset(179, 0),
    })
    self.body = frame(self.shell, palette.background, { BackgroundTransparency = 1 })
    -- Keep procedural patterns inside the rounded shell at all corner radii.
    local patternInset = math.max(3, math.ceil(16 * style.cornerRadius / 12 * 0.30) + 2)
    self.patternRoot = frame(self.body, palette.background, {Name = "ThemePattern", Position = UDim2.fromOffset(patternInset, patternInset), Size = UDim2.new(1,-2*patternInset,1,-2*patternInset), BackgroundTransparency = 1, ClipsDescendants = true, Visible = false, Active = false})
    self.glassStrength = 0.85
    self.patternName = "Solid"
    self.title = text(self.body, "TextLabel", "", 18, {
        Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -72, 0, 38),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Heading,
    })
    self.pages = frame(self.body, palette.background, {
        BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 1, -60),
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
    self.results = create("ScrollingFrame", self.panel, {
        BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -32, 1, -166),
        Position = UDim2.fromOffset(16, 123), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = palette.line, ScrollBarImageTransparency = 0.28,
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

    function self:Resize(force: boolean?)
        local width = self.shell.Size.X.Offset
        headerHint.Visible = false
        local compact = self.mobile or width < 650
        local narrow = width < 460
        local navigationHidden = self.navigationHidden
        local stacked = self.mobile or width - ((compact or navigationHidden) and 0 or 180) < 710
        if self.compact == compact and self.narrow == narrow and self.stacked == stacked and not force then return end
        self.compact, self.narrow, self.stacked = compact, narrow, stacked
        self:CloseDropdown()
        findButton.Visible = compact or navigationHidden
        findCaption.Visible = not narrow
        findButton.Size = UDim2.fromOffset(narrow and 36 or 92, 36)
        findButton.Position = UDim2.new(1, narrow and -172 or -228, 0, 10)
        dragHandle.Size = UDim2.new(1, (compact or navigationHidden) and (narrow and -180 or -236) or -134, 1, 0)
        sidebar.Visible = not compact and not navigationHidden
        mobileHeader.Visible = compact or navigationHidden
        brandTitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 182 or 238), 0, settings.Subtitle and 24 or 56)
            or UDim2.fromOffset(168 - brandInset, settings.Subtitle and 24 or 56)
        if subtitle then
            subtitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 182 or 238), 0, 17) or UDim2.fromOffset(168 - brandInset, 17)
        end
        local dockHeight = #self.dockedTabs * 36 + math.max(0, #self.dockedTabs - 1) * 4
        self.dock.Size = UDim2.fromOffset(160, dockHeight)
        self.dock.Position = UDim2.new(0, 10, 1, -dockHeight - 12)
        self.dock.Visible = not compact and not navigationHidden and dockHeight > 0
        self.sideSearch.Visible = not compact and not navigationHidden
        self.nav.Visible = not navigationHidden
        self.nav.Position = UDim2.fromOffset(0, compact and 56 or 107)
        self.nav.Size = compact and UDim2.new(1, 0, 0, 56)
            or UDim2.new(0, 180, 1, -107 - (dockHeight > 0 and dockHeight + 20 or 0))
        self.navLayout.FillDirection = compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self.nav.ScrollingDirection = compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self.nav.AutomaticCanvasSize = compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        self.navDivider.Visible = not navigationHidden
        self.navDivider.Size = compact and UDim2.new(1, 0, 0, 1) or UDim2.new(0, 1, 1, 0)
        self.navDivider.Position = compact and UDim2.fromOffset(0, 111) or UDim2.fromOffset(179, 0)
        local left = (compact or navigationHidden) and 0 or 180
        local topInset = navigationHidden and 56 or compact and 112 or 0
        self.body.Position = UDim2.fromOffset(left, topInset)
        self.body.Size = UDim2.new(1, -left, 1, -topInset)
        for _, tab in ipairs(self.tabs) do
            local parent = not compact and tab.docked and self.dock or self.nav
            if tab.button.Parent ~= parent then tab.button.Parent = parent end
            tab.button.Size = compact and UDim2.fromOffset(118, 40) or UDim2.new(1, 0, 0, 36)
            local singleColumn = stacked or tab.preferredColumns == 1
            if tab.compact ~= singleColumn then
                tab.compact = singleColumn
                tab.columns.Visible = not singleColumn
                for index, section in ipairs(tab.sections) do
                    section.container.Parent = singleColumn and tab.grid or tab.columnFrames[(index - 1) % 2 + 1]
                end
            end
        end
    end

    self.shell:GetPropertyChangedSignal("Size"):Connect(function() self:Resize() end)
    self.viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:FitWindow() end)
    table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, processed)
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
        table.clear(pressedKeys)
        self:ReleasePointer()
    end))
    self.gui.Destroying:Connect(function()
        if self.destroyed then return end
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
        table.clear(style.corners)
        table.clear(style.accentBindings)
    end)
    self:FitWindow()
    self:Resize()
    self:SetOpen(settings.OpenOnLoad ~= false)
    return self
end

local function fitAxis(viewport: number, preferred: number, minimum: number, maximum: number, maximized: boolean): number
    local available = math.max(1, viewport - 24)
    if maximized then return available end
    local upper = math.min(available, math.max(1, maximum))
    local lower = math.min(upper, math.max(1, minimum))
    return math.round(math.clamp(preferred, lower, upper))
end

function Window:PositionLauncher(center: Vector2?)
    if self.destroyed or not self.launcher then return end
    local size = self.viewport.AbsoluteSize
    if size.X <= 0 or size.Y <= 0 then return end
    local p = center or self.launcherCenter or Vector2.new(size.X - 40, size.Y / 2)
    local margin = 32
    local x = size.X < 2*margin and size.X/2 or math.clamp(p.X, margin, size.X-margin)
    local y = size.Y < 2*margin and size.Y/2 or math.clamp(p.Y, margin, size.Y-margin)
    self.launcher.Position = UDim2.fromOffset(x, y)
    if center or self.launcherCenter then self.launcherCenter = Vector2.new(x, y) end
end

function Window:FitWindow()
    if self.destroyed then return end
    local viewport = self.viewport.AbsoluteSize
    if viewport.X <= 0 or viewport.Y <= 0 then return end
    self:PositionLauncher()
    local scale = self.uiScale
    local width = fitAxis((viewport.X - 24) / scale + 24, self.preferredSize.X, self.minSize.X, self.maxSize.X, self.maximized)
    local height = fitAxis((viewport.Y - 24) / scale + 24, self.preferredSize.Y, self.minSize.Y, self.maxSize.Y, self.maximized)
    local w, h = width * scale, height * scale
    local position = self.windowPosition
    local left = viewport.X * position.X.Scale + position.X.Offset - w / 2
    local top = viewport.Y * position.Y.Scale + position.Y.Offset - h / 2
    if self.manualOrigin and not self.maximized then left, top = self.manualOrigin.X, self.manualOrigin.Y end
    left = math.clamp(left, 12, math.max(12, viewport.X - w - 12))
    top = math.clamp(top, 12, math.max(12, viewport.Y - h - 12))
    self.shell.Size = UDim2.fromOffset(width, height)
    self.shell.Position = UDim2.fromOffset(left + w / 2, top + h / 2)
    if self.Resize then self:Resize() end
end

function Window:ReleasePointer()
    local drag = self.pointerDrag
    self.pointerDrag = nil
    if drag and drag.finish then drag.finish() end
end

function Window:SetTabBarVisible(visible: boolean)
    if self.destroyed or self.navigationHidden ~= visible then return end
    self.navigationHidden = not visible
    tintIcon(self.navigationIcon, self.navigationHidden and self.style.theme.accent or self.style.textColors.Muted)
    self:Resize(true)
end

function Window:SetDescriptionsVisible(visible: boolean)
    if self.destroyed or self.descriptionsVisible == visible then return end
    self:CloseDropdown()
    self.descriptionsVisible = visible
    tintIcon(self.descriptionIcon, visible and self.style.theme.accent or self.style.textColors.Muted)
    for _, record in ipairs(self.records) do
        if record.setDescription then record.setDescription(visible) end
    end
end

function Window:SetMaximized(maximized: boolean)
    if self.destroyed then return end
    self:ReleasePointer()
    self.maximized = maximized
    self.grip.Visible = self.resizable and not maximized
    self:FitWindow()
end

function Window:SetSize(size: Vector2)
    if self.destroyed then return end
    local maxSize, minSize = self.maxSize, self.minSize
    self.preferredSize = Vector2.new(
        bounded(size.X, self.initialSize.X, math.min(minSize.X, maxSize.X), maxSize.X),
        bounded(size.Y, self.initialSize.Y, math.min(minSize.Y, maxSize.Y), maxSize.Y)
    )
    self:SetMaximized(false)
end

function Window:SetUIScale(value: number)
    if self.destroyed then return end
    self.uiScale = bounded(value, 1, 0.25, 1)
    if self.isOpen then animate(self.openScale, 0, {Scale = self.uiScale}) end
    self:FitWindow()
end

function Window:ResetSize()
    self.manualOrigin = nil
    self:SetUIScale(1)
    self:SetSize(self.initialSize)
end

function Window:SetToggleKey(key: Enum.KeyCode)
    table.clear(self.toggleKeys)
    table.insert(self.toggleKeys, key)
end

function Window:RequestClose()
    self:OpenList("Close this window?", {
        {title = "Keep open", action = function() self:CloseModal() end},
        {title = "Close window", action = function() self:Destroy() end},
    })
end

function Window:Destroy()
    if not self.destroyed then self.gui:Destroy() end
end

function Window:SetOpen(visible: boolean)
    if self.destroyed or self.isOpen == visible then return end
    self.isOpen = visible
    self.openToken = (self.openToken or 0) + 1
    local token = self.openToken
    if visible then
        self.launcher.Visible = false
        local wasVisible = self.shell.Visible
        self.shell.Visible = true
        self:FitWindow()
        if not wasVisible or token == 1 then self.openScale.Scale = self.uiScale * (self.style.animations and 0.94 or 1) end
        animate(self.openScale, 0.26, {Scale = self.uiScale}, Enum.EasingStyle.Quart)
    else
        self:ReleasePointer()
        if self.bindCapture then local callback=self.bindCapture; self.bindCapture=nil; callback(nil) end
        self:CloseModal(true)
        self.launcher.Visible = true
        animate(self.openScale, 0.18, {Scale = self.uiScale * 0.94}, Enum.EasingStyle.Quad, function()
            if not self.destroyed and self.openToken == token then self.shell.Visible = false end
        end)
    end
end

function Window:SetAnimations(enabled: boolean)
    self.style.animations = enabled == true
end

function Window:SetAnimationSpeed(speed: number)
    self.style.animationSpeed = bounded(speed, 1, 0.25, 4)
end

function Window:SetCornerRadius(radius: number)
    if self.destroyed then return end
    local style = self.style
    style.cornerRadius = bounded(radius, style.cornerRadius, 0, 24)
    if self.patternRoot then
        local inset = math.max(3, math.ceil(16 * style.cornerRadius / 12 * 0.30) + 2)
        self.patternRoot.Position = UDim2.fromOffset(inset, inset)
        self.patternRoot.Size = UDim2.new(1,-2*inset,1,-2*inset)
    end
    for corner, baseRadius in pairs(style.corners) do
        if corner.Parent then
            corner.CornerRadius = UDim.new(0, math.round(baseRadius * style.cornerRadius / 12))
        end
    end
end

function Window:SetAccentColor(color: Color3, surface: Color3?)
    if self.destroyed or typeof(color) ~= "Color3" then return end
    local style = self.style
    local theme = style.theme
    if style.textColors.NavigationActive == theme.accent then style.textColors.NavigationActive = color end
    if style.textColors.NotificationTitle == theme.accent then style.textColors.NotificationTitle = color end
    theme.accent = color
    if self.descriptionsVisible then tintIcon(self.descriptionIcon, color) end
    if self.navigationHidden then tintIcon(self.navigationIcon, color) end
    theme.accentSurface = surface or theme.rail:Lerp(color, 0.14)
    for object, apply in pairs(style.accentBindings) do
        if object.Parent then apply(object, color, theme.accentSurface) end
    end
    if self.active then
        local tab = self.active
        if tab.stroke then animate(tab.stroke, 0.15, {Color = color}) end
        animate(tab.button, 0.15, {BackgroundColor3 = theme.accentSurface})
        local tint = style.textColors.NavigationActive
        tab.button.TextColor3 = tint
        if tab.caption then tab.caption.TextColor3 = tint end
        tintIcon(tab.iconParts, tint)
    end
end

function Window:SetTheme(name: string)
    -- Background-only themes; accept legacy names as aliases.
    local preset = themePresets[name]
    return self:SetPattern(preset and preset.pattern or name)
end

function Window:SetPalette(name: string)
    if self.destroyed or not themePresets[name] then return false end
    setPalette(self, themePresets[name])
    return true
end

function Window:SetGlassStrength(value: number)
    if self.destroyed then return end
    self.glassStrength = bounded(value, 0.85, 0, 1)
    self.style.glassAmount = self.patternName == "Solid" and 0 or self.glassStrength
    for object, refresh in pairs(self.style.glassBindings) do
        if object.Parent then refresh() end
    end
end

function Window:SetPattern(name: string)
    if self.destroyed or not table.find(patternNames, name) then return false end
    if self.patternName ~= name then installPattern(self, name) end
    self:SetGlassStrength(self.glassStrength)
    if self.patternSelector then self.patternSelector.Set(name, true) end
    return true
end

function Window:SetPatternMotion(enabled: boolean)
    self.patternMotion = enabled == true
end

function Window:SetSurfaceColor(color: Color3)
    if self.destroyed or typeof(color) ~= "Color3" then return end
    local function tone(level, amount)
        return Color3.fromRGB(level, level, level + 1):Lerp(color, amount)
    end
    setPalette(self, {rail = tone(17,0.12), background = tone(22,0.16), card = tone(28,0.20), control = tone(38,0.23), line = tone(75,0.22)})
end

function Window:SetNotificationPosition(position: NotificationPosition)
    local positions = {
        TopLeft = Vector2.new(0, 0), TopCenter = Vector2.new(0.5, 0), TopRight = Vector2.new(1, 0),
        BottomLeft = Vector2.new(0, 1), BottomCenter = Vector2.new(0.5, 1), BottomRight = Vector2.new(1, 1),
    }
    local anchor = positions[position]
    if not anchor then return false end
    local margin = self.noticeMargin
    self.notifications.AnchorPoint = anchor
    self.notifications.Position = UDim2.new(
        anchor.X, math.max(0, margin.X) * (1 - 2 * anchor.X),
        anchor.Y, math.max(0, margin.Y) * (1 - 2 * anchor.Y)
    )
    for _, notice in ipairs(self.notices) do
        notice.slot.LayoutOrder = anchor.Y == 1 and notice.order or -notice.order
    end
    return true
end

-- From Uiverse.io by Cybercom682 - https://uiverse.io/Cybercom682/empty-wolverine-58
-- MIT License, Copyright (c) Cybercom682
-- Native Luau adaptation of the dark alert cards. Semantic colors are independent of the UI accent.
local alertPalettes = {
    Success = {fill = Color3.fromRGB(20, 83, 45), hover = Color3.fromRGB(22, 101, 52), edge = Color3.fromRGB(21, 128, 61), icon = Color3.fromRGB(74, 222, 128), text = Color3.fromRGB(220, 252, 231)},
    Info = {fill = Color3.fromRGB(30, 58, 138), hover = Color3.fromRGB(30, 64, 175), edge = Color3.fromRGB(29, 78, 216), icon = Color3.fromRGB(96, 165, 250), text = Color3.fromRGB(219, 234, 254)},
    Warning = {fill = Color3.fromRGB(113, 63, 18), hover = Color3.fromRGB(133, 77, 14), edge = Color3.fromRGB(161, 98, 7), icon = Color3.fromRGB(250, 204, 21), text = Color3.fromRGB(254, 249, 195)},
    Error = {fill = Color3.fromRGB(127, 29, 29), hover = Color3.fromRGB(153, 27, 27), edge = Color3.fromRGB(185, 28, 28), icon = Color3.fromRGB(248, 113, 113), text = Color3.fromRGB(254, 226, 226)},
}

function Window:Notify(options: NotificationOptions)
    if self.destroyed then return end
    local settings = self.notificationSettings
    local kind = options.Kind or options.Title or "Info"
    if kind == "Information" then kind = "Info" end
    local colors = alertPalettes[kind] or alertPalettes.Info
    local base = options.BackgroundColor or colors.fill
    local hoverColor = options.BackgroundColor and base:Lerp(Color3.new(1, 1, 1), 0.10) or colors.hover
    local dismissible = options.Dismissible
    if dismissible == nil then dismissible = settings.Dismissible ~= false end
    local duration = bounded(options.Duration or settings.Duration, 4, 0, 120)
    local message = (options.Title or (alertPalettes[kind] and kind or "Info")) .. " - " .. options.Text
    local iconName = options.Icon and iconMasks[options.Icon] and options.Icon or "info"
    local foreground = options.TextColor or colors.text
    for _, existing in ipairs(self.notices) do
        if existing.kind == kind and existing.message == message and existing.base == base
            and existing.foreground == foreground and existing.iconName == iconName
            and existing.dismissible == dismissible and existing.persistent == (duration == 0) then
            existing.bump(duration)
            return existing.dismiss
        end
    end
    if #self.notices >= math.floor(bounded(settings.MaxVisible, 3, 1, 6)) then self.notices[1].dismiss(true) end
    self.noticeSerial += 1
    local anchor = self.notifications.AnchorPoint
    local order = self.noticeSerial
    local slot = frame(self.notifications, base, {
        Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, ClipsDescendants = true,
        LayoutOrder = anchor.Y == 1 and order or -order,
    })
    local notice = {timer = nil, slot = slot, order = order, count = 1,
        kind = kind, message = message, base = base, foreground = foreground,
        iconName = iconName, dismissible = dismissible, persistent = duration == 0}
    local card = frame(slot, base, {
        Size = UDim2.new(1, -20, 1, -8), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), Active = true, ClipsDescendants = true,
    })
    card:SetAttribute("CustomColor", true)
    create("UICorner", card, {CornerRadius = UDim.new(0, 8)})
    -- Rounded left edge as in the reference; contained within the card, no overhanging stroke.
    local stripe = frame(card, colors.edge, {Position = UDim2.fromOffset(2, 5), Size = UDim2.new(0, 4, 1, -10)})
    stripe:SetAttribute("CustomColor", true)
    create("UICorner", stripe, {CornerRadius = UDim.new(0, 3)})
    local inset = 38
    icon(card, iconName, colors.icon, 18, UDim2.new(0, 12, 0.5, -9))
    local tail = dismissible and 84 or 58
    local caption = text(card, "TextLabel", message, 14, {
        Position = UDim2.fromOffset(inset, 6), Size = UDim2.new(1, -inset - tail, 1, -12),
        Font = Enum.Font.GothamBold, TextColor3 = options.TextColor or colors.text,
        TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
    })
    local badge = text(card, "TextLabel", "x1", 13, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, dismissible and -34 or -10, 0.5, 0),
        Size = UDim2.fromOffset(42, 24), BackgroundColor3 = base:Lerp(Color3.new(0, 0, 0), 0.24),
        BackgroundTransparency = 0, TextColor3 = foreground, Font = Enum.Font.GothamBold,
    })
    badge:SetAttribute("CustomColor", true)
    create("UICorner", badge, {CornerRadius = UDim.new(0, 6)})
    local badgeScale = create("UIScale", badge, {Scale = 1})
    local scale = create("UIScale", card, {Scale = 1})
    local dismissing = false
    local lastWidth = -1
    local function fit()
        if dismissing then return end
        local width = slot.AbsoluteSize.X
        if width <= 0 then width = bounded(settings.Width, 330, 210, 600) end
        if width == lastWidth then return end
        lastWidth = width
        local available = math.max(35, width - 20 - inset - tail)
        local measured = TextService:GetTextSize(message, caption.TextSize, caption.Font, Vector2.new(available, 10000))
        local h = math.max(38, math.ceil(measured.Y) + 16)
        slot.Size = UDim2.new(1, 0, 0, h + 12)
    end
    slot:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    notice.dismiss = function(immediate: boolean?)
        local index = table.find(self.notices, notice)
        if not index then return end
        dismissing = true
        table.remove(self.notices, index)
        if notice.timer then task.cancel(notice.timer); notice.timer = nil end
        if immediate or not self.style.animations then slot:Destroy() else
            animate(card, 0.16, {Position = UDim2.new(0.5, self.notifications.AnchorPoint.X < 0.5 and -340 or 340, 0.5, 0)})
            animate(slot, 0.18, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quad, function()
                if slot.Parent then slot:Destroy() end
            end)
        end
    end
    if dismissible then
        local close = create("TextButton", card, {Text = "", BackgroundTransparency = 1, AutoButtonColor = false,
            Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0)})
        icon(close, "close", colors.text, 13, UDim2.fromOffset(6, 6))
        close.Activated:Connect(function() notice.dismiss() end)
    end
    card.MouseEnter:Connect(function()
        if dismissing then return end
        animate(card, 0.30, {BackgroundColor3 = hoverColor})
        animate(scale, 0.30, {Scale = 1.05}, Enum.EasingStyle.Quad)
    end)
    card.MouseLeave:Connect(function()
        if dismissing then return end
        animate(card, 0.30, {BackgroundColor3 = base})
        animate(scale, 0.30, {Scale = 1}, Enum.EasingStyle.Quad)
    end)
    table.insert(self.notices, notice)
    card.Position = UDim2.new(0.5, anchor.X < 0.5 and -24 or 24, 0.5, 0)
    animate(card, 0.22, {Position = UDim2.fromScale(0.5, 0.5)})
    local function armTimer(seconds)
        if notice.timer then task.cancel(notice.timer); notice.timer = nil end
        if seconds > 0 then
            notice.timer = task.delay(seconds, function() notice.timer = nil; notice.dismiss() end)
        end
    end
    notice.bump = function(seconds)
        if dismissing then return end
        notice.count += 1
        badge.Text = "x" .. (notice.count > 999 and "999+" or tostring(notice.count))
        if self.style.animations then
            animate(badgeScale, 0, {Scale = 1.12})
            animate(badgeScale, 0.26, {Scale = 1}, Enum.EasingStyle.Back)
        else
            animate(badgeScale, 0, {Scale = 1})
        end
        armTimer(seconds)
    end
    armTimer(duration)
    return notice.dismiss
end

function Window:CloseModal(immediate: boolean?)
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
    local count = math.min(#matches, 80)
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

function Window:OpenList(title: string, entries: {ListEntry})
    self:CloseModal(true)
    self.panel.Visible = true
    self.isGlobalSearch = title == "Search controls"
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

function Window:Select(tab)
    self:CloseDropdown()
    self:ReleasePointer()
    local palette = self.style.theme
    local changed = self.active ~= tab
    self.active = tab
    self.title.Text = tab.name
    for _, candidate in ipairs(self.tabs) do
        local selected = candidate == tab
        candidate.page.Visible = selected
        animate(candidate.button, 0.19, {BackgroundColor3 = selected and palette.accentSurface or palette.rail})
        local tint = selected and self.style.textColors.NavigationActive or self.style.textColors.Navigation
        candidate.button.TextColor3 = tint
        if candidate.caption then candidate.caption.TextColor3 = tint end
        tintIcon(candidate.iconParts, tint)
        candidate.marker.Visible = selected
        if candidate.stroke then animate(candidate.stroke, 0.18, {Color = selected and palette.accent or palette.line, Transparency = selected and 0.65 or 1}) end
        if selected and changed then
            candidate.marker.Size = UDim2.fromOffset(3, 6)
            candidate.marker.Position = UDim2.new(0, 3, 0.5, -3)
            animate(candidate.marker, 0.24, {Size = UDim2.fromOffset(3, 22), Position = UDim2.new(0, 3, 0.5, -11)})
        end
    end
    if changed then
        animate(tab.page, 0, {Position = UDim2.fromOffset(self.style.animations and 10 or 0, 0)})
        animate(tab.page, 0.30, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quart)
    end
end

function Window:AddTab(name: string, iconName: string?, options: TabOptions?)
    for _, existingTab in ipairs(self.tabs) do if existingTab.name == name then return existingTab end end
    local palette = self.style.theme
    local tab = setmetatable({ owner = self, name = name, glyph = iconName, sections = {}, preferredColumns = options and options.Columns }, Tab)
    local namedIcon = iconName and iconMasks[iconName] ~= nil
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
    tab.button.MouseEnter:Connect(function()
        if self.active ~= tab then animate(tab.button, 0.16, {BackgroundColor3 = palette.control}); animate(navStroke, 0.16, {Transparency = 0.4}) end
    end)
    tab.button.MouseLeave:Connect(function()
        if self.active ~= tab then animate(tab.button, 0.16, {BackgroundColor3 = palette.rail}); animate(navStroke, 0.16, {Transparency = 1}) end
    end)
    if namedIcon and iconName then
        tab.iconParts = icon(tab.button, iconName, self.style.textColors.Navigation, 16, UDim2.new(0, 12, 0.5, -8))
        tab.caption = text(tab.button, "TextLabel", name, 13, {
            Position = UDim2.fromOffset(35, 0), Size = UDim2.new(1, -41, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, Active = false,
        })
    else
        create("UIPadding", tab.button, { PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 6) })
    end
    if options and options.Dock then tab.docked = true; table.insert(self.dockedTabs, tab) end
    tab.marker = frame(tab.button, palette.accent, { Size = UDim2.fromOffset(3, 20), Position = UDim2.new(0, 3, 0.5, -10) })
    round(tab.marker, 2)
    bindAccent(self.style, tab.marker, function(object, color) object.BackgroundColor3 = color end)
    tab.page = create("ScrollingFrame", self.pages, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = 3, ScrollBarImageColor3 = palette.line, ScrollBarImageTransparency = 0.15, Visible = false,
    })
    local grid = frame(tab.page, palette.background, {
        Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -36, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    create("UIPadding", tab.page, { PaddingBottom = UDim.new(0, 40) })
    tab.grid = grid
    stack(grid, 16)
    tab.columns = frame(grid, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    stack(tab.columns, 16).FillDirection = Enum.FillDirection.Horizontal
    tab.columnFrames = {}
    for index = 1, 2 do
        local column = frame(tab.columns, palette.background, {
            Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = index,
        })
        stack(column, 16)
        tab.columnFrames[index] = column
    end
    table.insert(self.tabs, tab)
    self:Select((not self.active or (self.active.docked and not tab.docked)) and tab or self.active)
    self:Resize(true)
    return tab
end

local cardInset = 12
local controlRowHeight = 48
local sliderHeaderHeight = 32
local sliderRowHeight = 66
local function centerControl(control: GuiObject, headerHeight: number?)
    control.AnchorPoint = Vector2.new(1, 0.5)
    control.Position = UDim2.new(1, -1, 0, (headerHeight or controlRowHeight) / 2)
end

function Tab:AddSection(title: string, options: SectionOptions?)
    local settings = options or {}
    local palette = self.owner.style.theme
    local section = setmetatable({ tab = self, size = 0, title = title }, Section)
    local order = #self.sections + 1
    local parent = self.compact and self.grid or self.columnFrames[(order - 1) % 2 + 1]
    section.container = frame(parent, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = order, BackgroundTransparency = 1,
    })
    stack(section.container, 6)
    local collapsible = settings.Collapsible ~= false
    local heading = text(section.container, collapsible and "TextButton" or "TextLabel", "", 14, {
        Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1,
    })
    text(heading, "TextLabel", title, 14, {
        Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, collapsible and -26 or -4, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = self.owner.style.textColors.Section,
    })
    if collapsible then
        heading.AutoButtonColor = false
        local _, indicator = icon(heading, "chevron", self.owner.style.textColors.Muted, 16, UDim2.new(1, -19, 0, 5))
        section.indicator = indicator
        heading.Activated:Connect(function() section:SetCollapsed(not section.collapsed) end)
    end
    section.card = frame(section.container, palette.card, {
        Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 2,
    })
    round(section.card, 12)
    surface(section.card)
    registerGlass(section.card, 0.74)
    section.content = frame(section.card, palette.card, {
        Position = UDim2.fromOffset(cardInset, 12), Size = UDim2.new(1, -2 * cardInset, 0, 0),
        BackgroundTransparency = 1,
    })
    local contentLayout = stack(section.content, 4)
    local function fitCard()
        local h, count = 0, 0
        for _, child in ipairs(section.content:GetChildren()) do
            if child:IsA("GuiObject") and child.Visible then
                h += child.Size.Y.Offset
                count += 1
            end
        end
        h += math.max(0, count - 1) * 4
        if section.expandedHeight == h + 24 then return end
        section.content.Size = UDim2.new(1, -2 * cardInset, 0, h)
        section.expandedHeight = h + 24
        if not section.collapsed then
            if section.expanding then
                -- Content may change mid-transition; retarget from its current height.
                animate(section.card, 0.24, {Size = UDim2.new(1, 0, 0, section.expandedHeight)}, Enum.EasingStyle.Quart, function()
                    if not section.collapsed then section.expanding = false; section.card.ClipsDescendants = false end
                end)
            else
                section.card.Size = UDim2.new(1, 0, 0, section.expandedHeight)
            end
        end
    end
    contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitCard)
    fitCard()
    section:SetCollapsed(collapsible and settings.Collapsed == true)
    table.insert(self.sections, section)
    return section
end

function Section:SetCollapsed(collapsed: boolean)
    if self.collapsed == collapsed then return end
    local initial = self.collapsed == nil
    local owner = self.tab.owner
    self.collapsed = collapsed
    if collapsed and owner.inlineDropdownSection == self then owner:CloseDropdown() end
    if self.indicator then animate(self.indicator, initial and 0 or 0.22, {Rotation = collapsed and 0 or 180}) end
    local height = self.expandedHeight or 24
    self.expanding = not collapsed and not initial and owner.style.animations
    if initial or not owner.style.animations then
        animate(self.card, 0, {Size = UDim2.new(1, 0, 0, collapsed and 0 or height)})
        self.card.Visible = not collapsed
        self.card.ClipsDescendants = collapsed
        return
    end
    self.card.ClipsDescendants = true
    self.card.Visible = true
    animate(self.card, 0.26, {Size = UDim2.new(1, 0, 0, collapsed and 0 or height)}, Enum.EasingStyle.Quart, function()
        if self.collapsed == collapsed then
            self.expanding = false
            self.card.Visible = not collapsed
            self.card.ClipsDescendants = collapsed
        end
    end)
end

local function addControlDescription(owner, row: GuiObject, label: TextLabel, width: number, title: string, copy: string, slider: boolean)
    local shown = false
    local description = text(row, "TextLabel", copy, 12, {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.fromOffset(0, slider and sliderRowHeight or controlRowHeight),
        TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = owner.style.textColors.Muted, Visible = false,
    })
    local setVisible
    local help = button(row, "", UDim2.fromOffset(26, 28), function() setVisible(not shown) end)
    help.Name = title .. " Description"
    styleButton(help, true)
    local parts = icon(help, "info", owner.style.textColors.Muted, 15, UDim2.fromOffset(6, 6))
    for _, part in ipairs(parts or {}) do
        bindAccent(owner.style, part, function(object, color)
            if shown then tintIconPart(object, color) end
        end)
    end
    local function place()
        local measured = math.min(label.TextBounds.X, label.AbsoluteSize.X)
        local fraction = math.clamp(measured / math.max(1, row.AbsoluteSize.X), 0, 1)
        local titleHeight = slider and sliderHeaderHeight or controlRowHeight
        help.Position = UDim2.new(fraction, 2, 0, math.floor((titleHeight - 28) / 2))
    end
    local function resizeDescription()
        local base = slider and sliderRowHeight or controlRowHeight
        local measured = TextService:GetTextSize(copy, description.TextSize, description.Font, Vector2.new(row.AbsoluteSize.X > 0 and row.AbsoluteSize.X / math.max(0.01, owner.openScale.Scale) or 300, 10000))
        local h = math.max(description.TextSize + 4, measured.Y + 4)
        description.Size = UDim2.new(1, 0, 0, h)
        row.Size = UDim2.new(1, 0, 0, base + (shown and h + 9 or 0))
    end
    local function update(visible: boolean)
        shown = visible
        description.Visible = visible
        row.AutomaticSize = Enum.AutomaticSize.None
        label.Size = UDim2.new(1, -width - 36, 0, slider and sliderHeaderHeight or controlRowHeight)
        tintIcon(parts, visible and owner.style.theme.accent or owner.style.textColors.Muted)
        resizeDescription()
        place()
    end
    row:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeDescription)
    setVisible = update
    label:GetPropertyChangedSignal("TextBounds"):Connect(place)
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
    update(owner.descriptionsVisible)
    return update
end

function Section:Row(title: string, width: number, options: ControlOptions?, slider: boolean?)
    local owner = self.tab.owner
    local palette = owner.style.theme
    self.size += 1
    local row = frame(self.content, palette.card, {
        Size = UDim2.new(1, 0, 0, slider and sliderRowHeight or controlRowHeight),
        LayoutOrder = self.size, BackgroundTransparency = 1,
    })
    if width > 0 and self.size > 1 then
        frame(row, palette.line, {
            Position = UDim2.fromOffset(2, -2),
            Size = UDim2.new(1, -4, 0, 1),
            BackgroundTransparency = 0.72,
        })
    end
    local label = text(row, "TextLabel", title, 15, {
        Size = UDim2.new(1, -width - 10, 0, slider and sliderHeaderHeight or controlRowHeight),
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None,
    })
    if width == 0 then
        label.Size = UDim2.new(1, 0, 0, 0)
        label.TextWrapped = true
        label.TextTruncate = Enum.TextTruncate.None
        label.AutomaticSize = Enum.AutomaticSize.Y
        row.Size = UDim2.new(1, 0, 0, 4)
        row.AutomaticSize = Enum.AutomaticSize.Y
    end
    local setDescription
    if options and options.Description and options.Description ~= "" then
        setDescription = addControlDescription(owner, row, label, width, title, options.Description, slider == true)
    end
    table.insert(owner.records, { tab = self.tab, section = self, title = title, row = row, setDescription = setDescription, searchable = true })
    return row, label
end

function Section:Label(value: string, options: LabelOptions?)
    local settings = options or {}
    local row, label = self:Row(value, 0)
    self.tab.owner.records[#self.tab.owner.records].searchable = false
    label.TextColor3 = settings.Color or self.tab.owner.style.textColors.Muted
    label.RichText = settings.RichText == true
    label.AutomaticSize = Enum.AutomaticSize.None
    row.AutomaticSize = Enum.AutomaticSize.None
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.Position = UDim2.fromOffset(0, 8)
    local function fitLabel()
        local copy = label.RichText and label.Text:gsub("<[^>]+>", "") or label.Text
        local bounds = TextService:GetTextSize(copy, label.TextSize, label.Font, Vector2.new(row.AbsoluteSize.X > 0 and row.AbsoluteSize.X / math.max(0.01, self.tab.owner.openScale.Scale) or 300, 10000))
        local h = math.max(label.TextSize + 4, bounds.Y + 4)
        label.Size = UDim2.new(1, 0, 0, h)
        row.Size = UDim2.new(1, 0, 0, h + 18)
    end
    label:GetPropertyChangedSignal("Text"):Connect(fitLabel)
    row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitLabel)
    fitLabel()
    return label
end

function Section:Toggle(title: string, initial: boolean, onChanged: (boolean) -> (), options: ControlOptions?)
    local palette = self.tab.owner.style.theme
    local row = self:Row(title, 56, options)
    local value = initial
    local update
    local control = create("TextButton", row, {
        Name = "ToggleRow", Text = "", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BackgroundColor3 = palette.control, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 1,
    })
    round(control, 7)
    control.Activated:Connect(function()
        value = not value
        update(true)
        onChanged(value)
    end)
    -- Keep title readable above the transparent click surface; the help button has its own hit target.
    for _, child in ipairs(row:GetChildren()) do
        if child:IsA("TextLabel") then child.ZIndex = 2; child.Active = false end
        if child:IsA("TextButton") and child ~= control then child.ZIndex = 3 end
    end
    local track = frame(control, palette.control, {
        Size = UDim2.fromOffset(38, 22), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0, controlRowHeight / 2),
        Active = false,
    })
    round(track, 12)
    polish(track, 1, 0.68)
    local trackStroke = outline(track)
    control.MouseEnter:Connect(function()
        animate(control, 0.16, {BackgroundTransparency = 0.76})
        animate(trackStroke, 0.16, {Color = palette.accent, Transparency = 0.12})
    end)
    control.MouseLeave:Connect(function()
        animate(control, 0.18, {BackgroundTransparency = 1})
        animate(trackStroke, 0.18, {Color = value and palette.accent or palette.line, Transparency = 0.22})
    end)
    bindAccent(self.tab.owner.style, track, function(object, color)
        if value then object.BackgroundColor3 = color; trackStroke.Color = color end
    end)
    local thumb = frame(track, palette.text, { Size = UDim2.fromOffset(16, 16) })
    round(thumb, 9)
    polish(thumb, 1, 0.76)
    update = function(animated: boolean)
        local trackColor = value and palette.accent or palette.control
        local thumbColor = palette.text
        local thumbPosition = UDim2.fromOffset(value and 19 or 3, 3)
        animate(trackStroke, animated and 0.18 or 0, {Color = value and palette.accent or palette.line})
        if animated then
            animate(track, 0.22, { BackgroundColor3 = trackColor })
            animate(thumb, 0.22, { BackgroundColor3 = thumbColor, Position = thumbPosition })
        else
            track.BackgroundColor3 = trackColor
            thumb.BackgroundColor3 = thumbColor
            thumb.Position = thumbPosition
        end
    end
    update(false)
end

function Section:Button(title: string, caption: string, action: Action, options: ControlOptions?)
    local row = self:Row(title, 116, options)
    local element = button(row, caption, UDim2.fromOffset(112, 34), action)
    centerControl(element)
    styleButton(element, false, options and options.Variant)
    return element
end

function Section:Input(title: string, initial: string, onChanged: (string) -> (), options: ControlOptions?)
    local row = self:Row(title, 146, options)
    local control = field(row, title, UDim2.fromOffset(142, 34))
    centerControl(control)
    control.Text = initial
    local value = initial
    control.FocusLost:Connect(function()
        if control.Text ~= value then
            value = control.Text
            onChanged(value)
        end
    end)
end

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
    for _, value in ipairs(values) do
        if type(value) == "string" and not allowed[value] then
            allowed[value] = true
            table.insert(choices, value)
        end
    end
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
        elseif choices[1] then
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
    local headerHeight, pitch, maximumRows = 52, 36, 6
    row.Size = UDim2.new(1, 0, 0, headerHeight)
    local open = false
    local setOpen
    local header = button(row, "", UDim2.new(1, -4, 0, headerHeight - 6), function() setOpen(not open) end)
    header.Position = UDim2.fromOffset(2, 3)
    styleButton(header, false)
    local nameLabel = text(header, "TextLabel", title, 15, {
        TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium,
        TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
    })
    local summary = text(header, "TextLabel", "", 14, {
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = style.textColors.Muted,
        TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
    })
    local _, arrow = icon(header, "chevron", style.textColors.Muted, 16, UDim2.new(1, -26, 0.5, -8))
    if arrow then arrow.Rotation = 0 end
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
    local searchBox = field(panel, "Search...", UDim2.new(1, -16, 0, 32))
    searchBox.Position = UDim2.fromOffset(8, 8)
    local listHeight = math.max(1, math.min(maximumRows, #choices)) * pitch + 4
    local list = create("ScrollingFrame", panel, {
        Position = UDim2.fromOffset(8, 46), Size = UDim2.new(1, -16, 0, listHeight),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.line, CanvasSize = UDim2.fromOffset(0, 0),
    })
    local layout = stack(list, 2)
    create("UIPadding", list, {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2)})
    local noResults = text(list, "TextLabel", "No matches", 13, {
        Size = UDim2.new(1, -5, 0, 32), TextColor3 = style.textColors.Muted, Visible = false, LayoutOrder = 0,
    })
    local footer = frame(panel, theme.rail, {
        Position = UDim2.fromOffset(8, 50 + listHeight), Size = UDim2.new(1, -16, 0, 34),
        BackgroundTransparency = 1, Visible = multiple,
    })
    local countLabel = text(footer, "TextLabel", "", 14, {
        Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -112, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = style.textColors.Muted,
    })
    local clearButton, doneButton
    local panelHeight = 46 + listHeight + (multiple and 46 or 8)
    panel.Size = UDim2.new(1, -4, 0, panelHeight)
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
            nameLabel.Position = UDim2.fromOffset(12, 3)
            nameLabel.Size = UDim2.new(1, -48, 0, 20)
            summary.Position = UDim2.fromOffset(12, 23)
            summary.Size = UDim2.new(1, -48, 0, 19)
            summary.TextXAlignment = Enum.TextXAlignment.Left
        end
    end
    local function refresh()
        local listNames = {}
        for _, name in ipairs(choices) do
            local checked = selected[name] == true
            local item = items[name]
            if checked then table.insert(listNames, name) end
            if item then
                item.mark.Visible = checked
                item.box.BackgroundColor3 = checked and theme.accentSurface or theme.rail
                item.border.Color = checked and theme.accent or theme.line
                item.border.Transparency = checked and 0.12 or 0.45
                item.caption.TextColor3 = checked and style.textColors.Primary or style.textColors.Muted
            end
        end
        local copy = #listNames > 0 and table.concat(listNames, ", ") or "None selected"
        if multiple and #listNames > 2 then copy = listNames[1] .. ", " .. listNames[2] .. " +" .. tostring(#listNames - 2) end
        summary.Text = copy
        countLabel.Text = tostring(#listNames) .. " selected"
    end
    local function emit()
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
    for index, name in ipairs(choices) do
        local value = name
        local control = button(list, "", UDim2.new(1, -5, 0, pitch - 2), function() selectValue(value) end)
        control.LayoutOrder = index
        styleButton(control, true)
        local box = frame(control, theme.rail, {
            Position = UDim2.new(0, 9, 0.5, -8), Size = UDim2.fromOffset(16, 16),
        })
        round(box, 4)
        local border = outline(box)
        local mark = frame(box, theme.accent, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Active = false})
        local tickA = frame(mark, theme.accent, {Position = UDim2.fromOffset(3, 8), Size = UDim2.fromOffset(6, 2), Rotation = 45})
        local tickB = frame(mark, theme.accent, {Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(9, 2), Rotation = -45})
        round(tickA, 1); round(tickB, 1)
        bindAccent(style, tickA, function(object, color) object.BackgroundColor3 = color end)
        bindAccent(style, tickB, function(object, color) object.BackgroundColor3 = color end)
        local caption = text(control, "TextLabel", value, 15, {
            Position = UDim2.fromOffset(35, 0), Size = UDim2.new(1, -45, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Active = false,
        })
        items[value] = {button = control, box = box, border = border, mark = mark, caption = caption}
    end
    local function filter()
        local term = string.lower(searchBox.Text)
        local n = 0
        for _, name in ipairs(choices) do
            local visible = string.find(string.lower(name), term, 1, true) ~= nil
            items[name].button.Visible = visible
            if visible then n += 1 end
        end
        noResults.Visible = n == 0
        list.CanvasSize = UDim2.fromOffset(0, math.max(1, n) * pitch + 4)
        list.CanvasPosition = Vector2.zero
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(filter)
    searchBox.FocusLost:Connect(function(enter)
        if not enter or not open then return end
        for _, name in ipairs(choices) do
            if items[name].button.Visible then selectValue(name); break end
        end
    end)
    clearButton = button(footer, "Clear", UDim2.fromOffset(50, 28), function()
        if next(selected) == nil then return end
        table.clear(selected); refresh(); emit()
    end)
    clearButton.Position = UDim2.new(1, -106, 0, 1)
    doneButton = button(footer, "Done", UDim2.fromOffset(50, 28), function() setOpen(false) end)
    doneButton.Position = UDim2.new(1, -50, 0, 1)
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
    if description then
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
    return {
        Get = snapshot,
        Set = function(value, silent)
            assign(value); refresh(); if not silent then emit() end
        end,
        Reset = function() assign(original); refresh(); emit() end,
        Clear = function()
            if multiple then table.clear(selected); refresh(); emit() end
        end,
        SetOpen = setOpen,
    }
end

function Section:Dropdown(title: string, values: {string}, initial: string, onChanged: (string) -> (), options: ControlOptions?)
    return inlineSelector(self, title, values, initial, onChanged, options, false)
end

function Section:MultiDropdown(title: string, values: {string}, initial: {string}, onChanged: ({string}) -> (), options: ControlOptions?)
    return inlineSelector(self, title, values, initial, onChanged, options, true)
end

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
        TextColor3 = owner.style.textColors.Muted, TextXAlignment = Enum.TextXAlignment.Right,
    })
    local target = create("TextButton", row, {
        Text = "", Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 32),
        BackgroundTransparency = 1, Selectable = false, AutoButtonColor = false,
    })
    local track = frame(target, palette.rail, { Size = UDim2.new(1, -24, 0, 8), Position = UDim2.fromOffset(12, 11) })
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
    bindAccent(owner.style, thumbStroke, function(object, color) object.Color = color end)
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
    local function set(nextValue: number, animated: boolean?)
        nextValue = sliderValue(nextValue, minimum, maximum, step)
        if value == nextValue then return end
        value = nextValue
        redraw(animated)
        onChanged(value)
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
    return {Get = function() return value end, Set = function(nextValue) set(nextValue, true) end}
end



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
    local panel = frame(owner.modal, palette.rail, {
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
    local shade = frame(wheel, Color3.new(), {
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = center, ZIndex = 2,
        Size = UDim2.fromScale(wheelRadius * 2, wheelRadius * 2),
    })
    circle(shade)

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
        shade.BackgroundTransparency = brightness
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
    local target = button(row, "", UDim2.fromOffset(44, 44), function()
        owner:CloseModal(true)
        owner.panel.Visible = false
        if not owner.showColorPicker then owner.showColorPicker = makeColorPicker(owner) end
        owner.modal.Visible = true
        owner.showColorPicker(title, color, function(nextColor)
            color = nextColor
            swatch.BackgroundColor3 = color
            onChanged(color)
        end)
    end, true)
    target.BackgroundTransparency = 1
    centerControl(target)
    styleButton(target, true)
    swatch = frame(target, color, {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(10, 10),
    })
    circle(swatch)
    swatch:SetAttribute("CustomColor", true)
    outline(swatch)
end

-- A reusable, ordered list with direct manipulation and keyboard-friendly arrows.
function Section:Priority(title: string, initial: {string}, onChanged: ({string}) -> ())
    assert(#initial > 0, "Priority requires at least one item")
    local owner = self.tab.owner
    local theme = owner.style.theme
    local page = self.tab.page
    local row, label = self:Row(title, 0)
    local pitch, height = 72, 62
    row.AutomaticSize = Enum.AutomaticSize.None
    row.Size = UDim2.new(1, 0, 0, 32 + #initial * pitch)
    label.AutomaticSize = Enum.AutomaticSize.None
    label.Size = UDim2.new(1, 0, 0, 26)
    label.TextColor3 = owner.style.textColors.Muted
    local list = frame(row, theme.card, {Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, #initial * pitch), BackgroundTransparency = 1})
    local ordered, original = {}, {}
    local held = nil
    local function snapshot()
        local values = {}
        for index, item in ipairs(ordered) do values[index] = item.value end
        return values
    end
    local function layout(animated)
        for index, item in ipairs(ordered) do
            item.rank.Text = string.format("%02d.", index)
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
        round(card, 10)
        local border = surface(card)
        registerGlass(card, 0.68)
        local grip = text(card, "TextButton", "", 24, {AnchorPoint=Vector2.new(1,0.5), Position=UDim2.new(1,-8,0.5,0), Size=UDim2.fromOffset(56,48), BackgroundColor3=theme.rail, BackgroundTransparency=0, TextColor3=theme.muted, AutoButtonColor=false, Selectable=false})
        round(grip,8)
        outline(grip)
        local gripDots = {}
        for dy=0,2 do
            for dx=0,1 do
                local dot=frame(grip,theme.muted,{Size=UDim2.fromOffset(5,5), Position=UDim2.fromOffset(19+dx*12,9+dy*12),Active=false})
                round(dot,2)
                table.insert(gripDots,dot)
            end
        end
        local rank = text(card, "TextLabel", "", 23, {Position=UDim2.fromOffset(14,0), Size=UDim2.fromOffset(50,height), TextColor3=theme.accent, Font=Enum.Font.GothamBold, TextXAlignment=Enum.TextXAlignment.Left})
        bindAccent(owner.style, rank, function(object, color) object.TextColor3 = color end)
        text(card, "TextLabel", value, 18, {Position=UDim2.fromOffset(70,0), Size=UDim2.new(1,-144,1,0), TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.GothamMedium})
        local item = {card=card, rank=rank, value=value}
        table.insert(ordered,item); table.insert(original,item)
        grip.MouseEnter:Connect(function() for _, dot in ipairs(gripDots) do animate(dot,0.14,{BackgroundColor3=theme.accent}) end end)
        grip.MouseLeave:Connect(function() for _, dot in ipairs(gripDots) do animate(dot,0.14,{BackgroundColor3=theme.muted}) end end)
        grip.InputBegan:Connect(function(input)
            local kind = input.UserInputType
            if owner.pointerDrag or owner.modal.Visible or owner.closeDropdown or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
            local startIndex = table.find(ordered, item)
            local oldScroll = page.ScrollingEnabled
            local scaleY = math.max(0.01, list.AbsoluteSize.Y / (#ordered * pitch))
            local offset = (input.Position.Y - card.AbsolutePosition.Y) / scaleY
            held = item
            animate(card, 0, {Position = card.Position})
            card.ZIndex = 4
            page.ScrollingEnabled = false
            animate(card, 0.15, {BackgroundColor3 = theme.accentSurface})
            animate(border, 0.15, {Color = theme.accent, Transparency = 0})
            owner.pointerDrag = {input = input, update = function(_, y)
                local top = math.clamp((y - list.AbsolutePosition.Y) / scaleY - offset, 0, (#ordered - 1) * pitch)
                animate(card, 0, {Position = UDim2.fromOffset(0, top)})
                reorder(item, math.floor(top / pitch + 0.5) + 1)
            end, finish = function()
                if owner.destroyed then return end
                held = nil
                page.ScrollingEnabled = oldScroll
                card.ZIndex = 1
                animate(card, 0.20, {BackgroundColor3 = theme.control})
                animate(border, 0.20, {Color = theme.line, Transparency = 0.35})
                layout(true)
                if table.find(ordered, item) ~= startIndex then onChanged(snapshot()) end
            end}
        end)
    end
    layout(false)
    return {
        Get = snapshot,
        Reset = function()
            if held then owner:ReleasePointer() end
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

local Library = {
    ThemeNames = table.freeze(table.clone(patternNames)),
    PaletteNames = table.freeze(table.clone(themeNames)),
    PatternNames = table.freeze(table.clone(patternNames)),
    IconLicense = "https://lucide.dev/license",
    Symbols = table.freeze({ Search = "search", Overview = "overview", Controls = "controls", Settings = "settings", Notice = "notice", Pin = "pin", Close = "close", Layers = "layers", Chevron = "chevron", Plus = "plus", Minus = "minus" }),
}

function Library:ColorText(value: string, color: Color3): string
    local escaped = value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    return string.format('<font color="#%02X%02X%02X">%s</font>', math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255), escaped)
end

function Library:CreateWindow(options: WindowOptions?)
    local settings = options or {}
    local parent = settings.Parent
    if not parent then
        local player = Players.LocalPlayer
        local deadline = os.clock() + 10
        while not player and os.clock() < deadline do
            task.wait(0.1)
            player = Players.LocalPlayer
        end
        assert(player, "UI library requires a Roblox client with a LocalPlayer.")
        local instance = player:WaitForChild("PlayerGui", math.max(0.1, deadline - os.clock()))
        assert(instance and instance:IsA("PlayerGui"), "PlayerGui is not available.")
        parent = instance
    end
    local window = Window.new(parent, settings.Title, settings)
    local themes = window:AddTab("Themes", "layers", {Dock=true})
    local patterns = themes:AddSection("Background", {Collapsible=false})
    window.patternSelector = patterns:Dropdown("Background style", patternNames, "Solid", function(name)
        window:SetPattern(name)
    end)
    patterns:Label("Choose a background without changing your accent or interface colors.")
    local glass = themes:AddSection("Glass and motion", {Collapsible=false})
    glass:Slider("Glass strength",0,100,5,85,function(value) window:SetGlassStrength(value/100) end)
    glass:Toggle("Animate background",true,function(value) window:SetPatternMotion(value) end)
    glass:Label("Higher glass strength reveals more of the pattern through cards and buttons. Solid backgrounds remain opaque.")
    local settingsTab = window:AddTab("Settings", "settings", {Dock=true})
    local ui = settingsTab:AddSection("UI", {Collapsible=false})
    local scaleSlider = ui:Slider("UI size",0.25,1,0.05,window.uiScale,function(value) window:SetUIScale(value) end)
    ui:Button("Restore size","Restore",function() window:ResetSize(); scaleSlider.Set(1) end)
    local bindButton
    bindButton = ui:Button("Change bind", window.toggleKeys[1] and window.toggleKeys[1].Name or "Set key",function()
        if not UserInputService.KeyboardEnabled then
            window:OpenList("Choose a toggle key", {{title="Right Shift",action=function() window:SetToggleKey(Enum.KeyCode.RightShift); bindButton.Text="RightShift"; window:CloseModal() end},{title="Right Ctrl",action=function() window:SetToggleKey(Enum.KeyCode.RightControl); bindButton.Text="RightControl"; window:CloseModal() end}})
            return
        end
        if window.bindCapture then window.bindCapture=nil; bindButton.Text=window.toggleKeys[1].Name; return end
        bindButton.Text="Press a key"
        window.bindCapture=function(key)
            if key then window:SetToggleKey(key) end
            bindButton.Text=window.toggleKeys[1].Name
        end
    end)
    ui:Toggle("Animations",window.style.animations,function(value) window:SetAnimations(value) end)
    ui:Slider("Animation speed",0.25,2.5,0.25,window.style.animationSpeed,function(value) window:SetAnimationSpeed(value) end)
    ui:Button("Kill Hub","Unload",function() window:RequestClose() end)
    local colors = settingsTab:AddSection("Appearance")
    colors:ColorPicker("Accent color",window.style.theme.accent,function(color) window:SetAccentColor(color) end)
    colors:ColorPicker("Surface tint",window.style.theme.background,function(color) window:SetSurfaceColor(color) end)
    return window
end

return Library
