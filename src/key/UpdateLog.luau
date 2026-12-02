function KeySystem:ShowUpdateLog(notes)
    if not (type(notes) == "table" or (type(notes) == "string" and #notes <= 8000 and notes:match("%S"))) then
        return
    end
    local player = Players.LocalPlayer
    local parent = player and player:FindFirstChildOfClass("PlayerGui")
    if not parent then
        return
    end
    local previous = parent:FindFirstChild("QuantiumUpdateLog")
    if previous then
        previous:Destroy()
    end

    local gui = create("ScreenGui", parent, {
        Name = "QuantiumUpdateLog",
        ResetOnSpawn = false,
        DisplayOrder = 101,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local backdrop = create("TextButton", gui, {
        Text = "",
        AutoButtonColor = false,
        Modal = true,
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.42,
        Size = UDim2.fromScale(1, 1),
    })
    local panel = frame(backdrop, defaultTheme.background, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.9, 0, 0.75, 0),
        Active = true,
    })
    create("UISizeConstraint", panel, { MaxSize = Vector2.new(560, 430) })
    round(panel, 12)
    surface(panel)
    text(panel, "TextLabel", "Update log", 19, {
        Position = UDim2.fromOffset(18, 12),
        Size = UDim2.new(1, -92, 0, 34),
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold,
    })
    local function close()
        if gui.Parent then
            gui:Destroy()
        end
    end
    local closeButton = button(panel, "Close", UDim2.fromOffset(58, 30), close)
    closeButton.Position = UDim2.new(1, -74, 0, 14)
    local scroll = create("ScrollingFrame", panel, {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Active = true,
        ScrollBarImageColor3 = defaultTheme.line,
        Position = UDim2.fromOffset(18, 58),
        Size = UDim2.new(1, -36, 1, -76),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    })
    if type(notes) == "table" then
        renderReleaseNotes(scroll, notes, defaultTheme, defaultTheme.accent, true)
        return close
    end
    text(scroll, "TextLabel", notes, 15, {
        Size = UDim2.new(1, -10, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        RichText = false,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    return close
end

return KeySystem
