-- Local presentation only: the caller may supply a label; runtime detection is best effort.
local function executorLabel(override)
    local function clean(value)
        if type(value) ~= "string" then return nil end
        value = value:gsub("%c", " "):match("^%s*(.-)%s*$")
        if value == "" or #value > 160 then return nil end
        return value
    end
    local supplied = clean(override)
    if supplied then return supplied end
    local environment = getfenv()
    for _, name in ipairs({ "identifyexecutor", "getexecutorname" }) do
        local getter = environment[name]
        if type(getter) == "function" then
            local ok, result = pcall(getter)
            if ok then
                local value = clean(result)
                if value then return value end
            end
        end
    end
    return game:GetService("RunService"):IsStudio() and "Roblox Studio" or "Unknown"
end

-- Changelog entries are ordered as provided (usually newest first).
-- Each version is a separate auto-sized group; Roblox shows the scrollbar on overflow.
local function renderReleaseNotes(list, entries, theme, accent, separators)
    stack(list, 9)
    local order = 0
    for _, entry in ipairs(entries) do
        if type(entry) == "table" then
            if order > 0 and separators ~= false then
                order += 1
                frame(list, theme.line, {
                    Size = UDim2.new(1, -8, 0, 1),
                    BackgroundTransparency = 0.45,
                    LayoutOrder = order,
                })
            end
            order += 1
            local item = frame(list, theme.card, {
                Size = UDim2.new(1, -8, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = order,
            })
            stack(item, 4)
            text(item, "TextLabel", tostring(entry.Version or "Update"), 12, {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                TextColor3 = accent,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.GothamBold,
                LayoutOrder = 1,
            })
            if entry.Date then
                text(item, "TextLabel", tostring(entry.Date), 10, {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    TextWrapped = true,
                    TextTruncate = Enum.TextTruncate.None,
                    TextColor3 = theme.muted,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    LayoutOrder = 2,
                })
            end
            local changes = type(entry.Changes) == "table" and entry.Changes or { tostring(entry.Changes or "") }
            for index, change in ipairs(changes) do
                local value = tostring(change)
                if value:match("%S") then
                    text(item, "TextLabel", "• " .. value, 11, {
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        TextWrapped = true,
                        TextTruncate = Enum.TextTruncate.None,
                        TextColor3 = theme.muted,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        LayoutOrder = index + 2,
                    })
                end
            end
        end
    end
end
