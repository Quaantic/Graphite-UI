-- From Uiverse.io by Cybercom682 - https://uiverse.io/Cybercom682/empty-wolverine-58
-- MIT License, Copyright (c) Cybercom682
local noticeKinds = {
    Success = {color = Color3.fromRGB(103, 232, 160), icon = "check"},
    Info = {icon = "info"},
    Warning = {color = Color3.fromRGB(255, 206, 111), icon = "alert"},
    Error = {color = Color3.fromRGB(255, 133, 151), icon = "alert"},
}

function Window:Notify(options: NotificationOptions)
    if self.destroyed then return end
    local settings = self.notificationSettings
    local kind = options.Kind or options.Title or "Info"
    if kind == "Information" then kind = "Info" end
    local tones = noticeKinds[kind] or noticeKinds.Info
    local title = options.Title or (noticeKinds[kind] and kind or "Info")
    local iconName = resolveIcon(options.Icon or settings.Icon) or tones.icon
    local dismissible = options.Dismissible
    if dismissible == nil then dismissible = settings.Dismissible ~= false end
    local duration = bounded(options.Duration or settings.Duration, 4, 0, 120)
    for _, existing in ipairs(self.notices) do
        if existing.kind == kind and existing.title == title and existing.message == options.Text
            and existing.base == options.BackgroundColor and existing.foreground == options.TextColor
            and existing.accent == options.Accent and existing.iconName == iconName
            and existing.dismissible == dismissible and existing.persistent == (duration == 0) then
            existing.bump(duration)
            return existing.dismiss
        end
    end
    if #self.notices >= math.floor(bounded(settings.MaxVisible, 3, 1, 6)) then self.notices[1].dismiss(true) end
    self.noticeSerial += 1
    local anchor = self.notifications.AnchorPoint
    local order = self.noticeSerial
    local theme = self.style.theme
    local textColors = self.style.textColors
    local slot = frame(self.notifications, theme.card, {
        Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1, ClipsDescendants = true,
        LayoutOrder = anchor.Y == 1 and order or -order,
    })
    local notice = {slot = slot, order = order, count = 1, kind = kind, title = title, message = options.Text,
        base = options.BackgroundColor, foreground = options.TextColor, accent = options.Accent,
        iconName = iconName, dismissible = dismissible, persistent = duration == 0}
    local card = frame(slot, theme.card, {
        Size = UDim2.new(1, -4, 0, 60), AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 2), Active = true,
    })
    card:SetAttribute("CustomColor", true)
    create("UICorner", card, {CornerRadius = UDim.new(0, 12)})
    local stroke = create("UIStroke", card, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    stroke:SetAttribute("CustomColor", true)
    local badgeIcon = frame(card, theme.control, {Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(11, 12)})
    badgeIcon:SetAttribute("CustomColor", true)
    create("UICorner", badgeIcon, {CornerRadius = UDim.new(0, 9)})
    local glyph = icon(badgeIcon, iconName, theme.accent, 17, UDim2.fromOffset(6, 6))
    local textInset = 51
    local bodyTail = dismissible and 35 or 13
    local heading = text(card, "TextLabel", title, 14, {
        Position = UDim2.fromOffset(textInset, 9), Size = UDim2.new(1, -textInset - bodyTail, 0, 20),
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    })
    local message = text(card, "TextLabel", options.Text, 13, {
        Position = UDim2.fromOffset(textInset, 30), Size = UDim2.new(1, -textInset - bodyTail, 0, 20),
        TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    })
    local badge = text(card, "TextLabel", "", 11, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -bodyTail, 0, 10),
        Size = UDim2.fromOffset(38, 18), BackgroundTransparency = 0, Visible = false, Font = Enum.Font.GothamBold,
    })
    badge:SetAttribute("CustomColor", true)
    create("UICorner", badge, {CornerRadius = UDim.new(0, 5)})
    local track = frame(card, theme.line, {
        Position = UDim2.new(0, 12, 1, -6), Size = UDim2.new(1, -24, 0, 2), Visible = duration > 0,
    })
    track:SetAttribute("CustomColor", true)
    local fill = frame(track, theme.accent, {Size = UDim2.fromScale(1, 1)})
    fill:SetAttribute("CustomColor", true)
    local hovered, dismissing = false, false
    notice.restyle = function(animated: boolean)
        if dismissing then return end
        local accent = options.Accent or tones.color or theme.accent
        local base = options.BackgroundColor or theme.card:Lerp(accent, 0.10)
        local brightAccent = accent:Lerp(textColors.Primary, 0.17)
        animate(card, animated and 0.20 or 0, {BackgroundColor3 = hovered and base:Lerp(accent, 0.10) or base})
        stroke.Color = theme.line:Lerp(accent, 0.37)
        badgeIcon.BackgroundColor3 = theme.control:Lerp(accent, 0.18)
        tintIcon(glyph, brightAccent)
        heading.TextColor3 = options.TextColor or textColors.Primary
        message.TextColor3 = options.TextColor or textColors.Primary:Lerp(textColors.Muted, 0.55)
        badge.TextColor3 = brightAccent
        badge.BackgroundColor3 = badgeIcon.BackgroundColor3
        track.BackgroundColor3 = theme.line
        fill.BackgroundColor3 = accent
    end
    notice.restyle(false)
    if dismissible then
        local close = button(card, "", UDim2.fromOffset(24, 24), function() notice.dismiss() end, true)
        close.Position = UDim2.new(1, -30, 0, 7)
        styleButton(close, true)
        icon(close, "close", textColors.Muted, 13, UDim2.fromOffset(5, 5))
    end
    local lastWidth = -1
    local function fit()
        if dismissing then return end
        local width = slot.AbsoluteSize.X
        if width <= 0 then width = bounded(settings.Width, 330, 210, 600) end
        if width == lastWidth then return end
        lastWidth = width
        local available = math.max(35, width - 4 - textInset - bodyTail)
        local measured = TextService:GetTextSize(options.Text, message.TextSize, message.Font, Vector2.new(available, 10000))
        local h = math.max(59, math.ceil(measured.Y) + 42)
        message.Size = UDim2.new(1, -textInset - bodyTail, 0, h - 41)
        card.Size = UDim2.new(1, -4, 0, h)
        slot.Size = UDim2.new(1, 0, 0, h + 4)
    end
    slot:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    message:GetPropertyChangedSignal("Font"):Connect(function()
        lastWidth = -1
        fit()
    end)
    fit()
    local function stopTimer()
        if notice.timer then task.cancel(notice.timer); notice.timer = nil end
        if notice.progress then notice.progress:Cancel(); notice.progress:Destroy(); notice.progress = nil end
    end
    local function slide(distance: number): UDim2
        local x = self.notifications.AnchorPoint.X
        if x == 0.5 then return UDim2.new(0.5, 0, 0, 2 + (self.notifications.AnchorPoint.Y == 1 and distance or -distance)) end
        return UDim2.new(0.5, x < 0.5 and -distance or distance, 0, 2)
    end
    notice.dismiss = function(immediate: boolean?)
        local index = table.find(self.notices, notice)
        if not index then return end
        dismissing = true
        table.remove(self.notices, index)
        stopTimer()
        if immediate or not self.style.animations then
            slot:Destroy()
        else
            animate(card, 0.19, {Position = slide(math.max(slot.AbsoluteSize.X, card.AbsoluteSize.Y))})
            animate(slot, 0.23, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Cubic, function()
                if slot.Parent then slot:Destroy() end
            end)
        end
    end
    card.MouseEnter:Connect(function() hovered = true; notice.restyle(true) end)
    card.MouseLeave:Connect(function() hovered = false; notice.restyle(true) end)
    table.insert(self.notices, notice)
    if self.style.animations then card.Position = slide(24) end
    animate(card, 0.29, {Position = UDim2.new(0.5, 0, 0, 2)})
    local function armTimer(seconds: number)
        stopTimer()
        track.Visible = seconds > 0 and self.style.animations
        if seconds <= 0 then return end
        if track.Visible then
            fill.Size = UDim2.fromScale(1, 1)
            notice.progress = TweenService:Create(fill, TweenInfo.new(seconds, Enum.EasingStyle.Linear), {Size = UDim2.fromScale(0, 1)})
            notice.progress:Play()
        end
        notice.timer = task.delay(seconds, function() notice.timer = nil; notice.dismiss() end)
    end
    notice.bump = function(seconds: number)
        notice.count += 1
        badge.Text = "x" .. (notice.count > 999 and "999+" or tostring(notice.count))
        badge.Visible = true
        heading.Size = UDim2.new(1, -textInset - bodyTail - 41, 0, 20)
        armTimer(seconds)
    end
    armTimer(duration)
    return notice.dismiss
end

