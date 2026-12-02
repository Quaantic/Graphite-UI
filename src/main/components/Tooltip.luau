local function tooltipPosition(pointer: Vector2, bounds: Vector2, size: Vector2): (number, number)
    local gap, margin = 6, 5
    local x, y = pointer.X + gap, pointer.Y + gap
    if x + size.X > bounds.X - margin then x = pointer.X - gap - size.X end
    if y + size.Y > bounds.Y - margin then y = pointer.Y - gap - size.Y end
    return math.round(math.clamp(x, margin, math.max(margin, bounds.X - size.X - margin))),
        math.round(math.clamp(y, margin, math.max(margin, bounds.Y - size.Y - margin)))
end

function Window:HideTooltip(source: GuiObject?)
    if source and self.tooltipSource ~= source then return end
    self.tooltipSource = nil
    if self.tooltip then self.tooltip.Visible = false end
end

function Window:PlaceTooltip()
    if not self.tooltipSource then return end
    local scale = math.max(0.01, self.openScale.Scale)
    local fullArea = GuiService:GetInsetArea(Enum.ScreenInsets.None)
    local viewportArea = GuiService:GetInsetArea(self.gui.ScreenInsets)
    local viewportOrigin = viewportArea.Min - fullArea.Min
    local windowOrigin = self.shell.AbsolutePosition - self.viewport.AbsolutePosition
    local pointer = UserInputService:GetMouseLocation() - viewportOrigin - windowOrigin
    local size = Vector2.new(self.tooltip.Size.X.Offset, self.tooltip.Size.Y.Offset) * scale
    local x, y = tooltipPosition(pointer, self.shell.AbsoluteSize, size)
    self.tooltip.Position = UDim2.fromOffset(x / scale, y / scale)
end

local function bindTooltip(owner, control: GuiButton, copy: string)
    control.MouseEnter:Connect(function()
        if not owner.isOpen or owner.pointerDrag or owner.modal.Visible then return end
        local label = owner.tooltip
        local available = math.max(1, math.min(264, owner.shell.Size.X.Offset - 28))
        local bounds = TextService:GetTextSize(copy, label.TextSize, label.Font, Vector2.new(available, 10000))
        label.Text = copy
        label.Size = UDim2.fromOffset(math.ceil(bounds.X) + 16, math.ceil(bounds.Y) + 12)
        owner.tooltipSource = control
        owner:PlaceTooltip()
        label.Visible = true
    end)
    control.MouseLeave:Connect(function() owner:HideTooltip(control) end)
    control.Activated:Connect(function() owner:HideTooltip(control) end)
end

