-- From Uiverse.io by adamgiebl - https://uiverse.io/adamgiebl/curvy-earwig-79
-- MIT License, Copyright (c) adamgiebl (Adam Giebl)
-- From Uiverse.io by SelfMadeSystem - https://uiverse.io/SelfMadeSystem/warm-lion-64
-- MIT License, Copyright (c) SelfMadeSystem (SelfMadeSystem), SelfMadeSystem (SelfMadeSystem)
-- From Uiverse.io by solowzrd - https://uiverse.io/solowzrd/wet-lionfish-63
-- MIT License, Copyright (c) solowzrd (solowzrd✨)
-- From Uiverse.io by whoisyourdeadie - https://uiverse.io/whoisyourdeadie/foolish-rabbit-13
-- MIT License, Copyright (c) whoisyourdeadie (daria)
-- Native GUI adaptations, not browser CSS. All patterns are window-local.
local RunService = game:GetService("RunService")
local function rgb(hex)
    return Color3.fromRGB(math.floor(hex / 65536) % 256, math.floor(hex / 256) % 256, hex % 256)
end
local function palette(bg, rail, card, control, line, accent, pattern)
    return { background = rgb(bg), rail = rgb(rail), card = rgb(card), control = rgb(control), line = rgb(line), accent = rgb(accent), pattern = pattern }
end
local themePresets = {
    Graphite = palette(0x161617, 0x111112, 0x1C1C1E, 0x262628, 0x4B4B4E, 0xFFA75E, "Solid"),
    Obsidian = palette(0x101111, 0x0B0C0C, 0x191A1A, 0x252727, 0x424545, 0xC4CECE, "Grid"),
    Midnight = palette(0x121A29, 0x0D1320, 0x1A2538, 0x26354E, 0x455A7B, 0x8CB8FF, "Solid"),
    Amethyst = palette(0x1B1427, 0x120D1D, 0x261C35, 0x342748, 0x59466F, 0xC69CFF, "Solid"),
}
themePresets["Neon Rain"] = palette(0x080D17, 0x0B1220, 0x152034, 0x1C2C43, 0x39526F, 0x5CBFFF, "Neon Rain")
themePresets["Neo Tokyo"] = palette(0x080A15, 0x101023, 0x1A1B32, 0x252640, 0x4C4670, 0xFF86C8, "Neo Tokyo")
themePresets["Matrix"] = palette(0x080F0B, 0x08130C, 0x112419, 0x1A3022, 0x345744, 0x55E88A, "Matrix")
themePresets["Starfield"] = palette(0x111B32, 0x10192D, 0x1C2A48, 0x2A3A5E, 0x506791, 0xA7C8FF, "Starfield")
themePresets["Aurora"] = palette(0x102523, 0x10201F, 0x183630, 0x24483F, 0x436E66, 0x7EF4C8, "Aurora")
themePresets["Prism"] = palette(0x141A35, 0x10162F, 0x222B48, 0x32385B, 0x626B9E, 0xBDC0FF, "Prism")
themePresets["Ember"] = palette(0x251819, 0x1C1315, 0x342123, 0x452A2B, 0x774E48, 0xFFAD78, "Ember")
themePresets["Tidal"] = palette(0x0C202C, 0x0C1A25, 0x173040, 0x214252, 0x456E82, 0x83DEEF, "Tidal")
themePresets["Dunes"] = palette(0x231D20, 0x1B171A, 0x33282C, 0x483640, 0x7C5D68, 0xEFC0A0, "Dunes")
themePresets["Pulse Grid"] = palette(0x101C24, 0x0D161E, 0x1B303A, 0x29434E, 0x4C7480, 0x88F2DB, "Pulse Grid")
local patternNames = {"Solid", "Aurora", "Starfield", "Prism", "Tidal", "Ember", "Dunes", "Pulse Grid", "Neon Rain", "Neo Tokyo", "Matrix", "Grid", "Dot Grid", "Carbon"}
local themeNames = {"Graphite", "Obsidian", "Midnight", "Amethyst", "Aurora", "Starfield", "Prism", "Tidal", "Ember", "Dunes", "Pulse Grid", "Neon Rain", "Neo Tokyo", "Matrix"}

local patternColors = {
    Grid = {0x0B111A, 0x23313B}, ["Dot Grid"] = {0x101522, 0x25324B}, Carbon = {0x14151B, 0x292D3C},
    ["Neon Rain"] = {0x081429, 0x184361}, ["Neo Tokyo"] = {0x17132D, 0x45264D}, Matrix = {0x091C15, 0x15452E},
    Starfield = {0x11122D, 0x293951}, Aurora = {0x132238, 0x295449}, Prism = {0x242752, 0x492C5C},
    Tidal = {0x0A2638, 0x185B6B}, Ember = {0x2B181D, 0x643527}, Dunes = {0x3C2C3F, 0x684939},
    ["Pulse Grid"] = {0x121E2C, 0x27474A},
}

local ambientLights = {
    Aurora = {{0x4384D1, -0.30, -0.22, 0.95, 0.78, 0.29, 26}, {0x45D4AD, 0.20, -0.03, 1.10, 0.83, 0.40, 114}, {0x6565C3, 0.12, 0.32, 0.85, 0.71, 0.30, -42}},
    Starfield = {{0x3F5199, -0.19, -0.24, 0.95, 0.88, 0.33, 70}, {0x634E8F, 0.32, 0.28, 0.83, 0.70, 0.26, 115}},
    Prism = {{0x695CD4, -0.31, -0.22, 0.94, 0.74, 0.42, 64}, {0x299DB6, 0.25, -0.02, 0.92, 0.86, 0.34, 108}, {0xB15FBA, 0.11, 0.37, 0.95, 0.68, 0.34, -115}},
    Tidal = {{0x227B9A, -0.25, -0.13, 0.90, 0.80, 0.34, 101}, {0x38BAAE, 0.30, 0.12, 0.98, 0.82, 0.32, 76}, {0x3B68B3, 0.05, 0.36, 0.90, 0.67, 0.26, 121}},
    Ember = {{0xB44C36, -0.22, 0.22, 1.04, 0.86, 0.44, 101}, {0xE28A55, 0.30, 0.38, 0.94, 0.81, 0.33, 112}},
    Dunes = {{0x82537E, -0.30, -0.27, 1.02, 0.79, 0.32, 84}, {0xAE6C5C, 0.06, 0.11, 1.08, 0.80, 0.33, 104}, {0xDF9D67, 0.34, 0.36, 0.92, 0.78, 0.36, 105}},
    ["Pulse Grid"] = {{0x77E8CF, -0.18, 0.01, 0.86, 1.00, 0.28, 6}, {0x378DAD, 0.27, 0.23, 0.94, 0.90, 0.22, 116}},
}

local function setPalette(owner, colors)
    local theme = owner.style.theme
    local old = table.clone(theme)
    local roles = {"rail", "background", "card", "control", "line", "accentSurface"}
    for _, role in ipairs(roles) do
        if typeof(colors[role]) == "Color3" then theme[role] = colors[role] end
    end
    local nextAccent = typeof(colors.accent) == "Color3" and colors.accent or theme.accent
    theme.accentSurface = theme.rail:Lerp(nextAccent, 0.14)
    -- Preserve notification colors, swatches, pattern objects, and explicit custom colors.
    for _, object in ipairs(owner.gui:GetDescendants()) do
        if object:IsA("ScrollingFrame") then object.ScrollBarImageColor3 = theme.line end
        if (object:IsA("GuiObject") or object:IsA("UIStroke")) and not object:GetAttribute("CustomColor") then
            local property = object:IsA("UIStroke") and "Color" or "BackgroundColor3"
            for _, role in ipairs(roles) do
                if (object :: any)[property] == old[role] then
                    animate(object, 0, {[property] = theme[role]})
                    break
                end
            end
        end
    end
    owner:SetAccentColor(nextAccent, theme.accentSurface)
    if owner.patternShade then owner.patternShade.BackgroundColor3 = theme.background end
    for _, edge in ipairs(owner.patternEdges) do edge.BackgroundColor3 = theme.background end
    if owner.refreshPatternPalette then owner.refreshPatternPalette() end
end

local kana = {"ア","イ","ウ","エ","オ","カ","キ","ク","ケ","コ","サ","シ","ス","セ","ソ","タ","チ","ツ","テ","ト","ナ","ニ","ヌ","ネ","ノ","ハ","ヒ","フ","ヘ","ホ","マ","ミ","ム","メ","モ","ヤ","ユ","ヨ","ラ","リ","ル","レ","ロ","ワ","ヲ","ン","ガ","ギ","グ","ゲ","ゴ","ザ","ジ","ズ","ゼ","ゾ","ダ","ヂ","ヅ","デ","ド","バ","ビ","ブ","ベ","ボ","パ","ピ","プ","ペ","ポ"}
local function patternPart(parent, color, properties)
    local part = frame(parent, color, properties)
    part:SetAttribute("CustomColor", true)
    return part
end
local function patternText(parent, value, properties)
    local part = text(parent, "TextLabel", value, 16, properties)
    part:SetAttribute("CustomColor", true)
    return part
end
local softBand = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.22, 0.79),
    NumberSequenceKeypoint.new(0.5, 0.08), NumberSequenceKeypoint.new(0.78, 0.79),
    NumberSequenceKeypoint.new(1, 1),
})

local softGlow = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.04), NumberSequenceKeypoint.new(0.21, 0.16),
    NumberSequenceKeypoint.new(0.48, 0.55), NumberSequenceKeypoint.new(0.73, 0.87),
    NumberSequenceKeypoint.new(1, 1),
})

local function ambientMotion(content, name)
    local lights = {}
    for index, spec in ipairs(ambientLights[name]) do
        local glow = patternPart(content, rgb(spec[1]), {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 - spec[6],
        })
        local gradient = create("UIGradient", glow, {Rotation = spec[7], Transparency = softBand})
        local radial = pcall(function()
            gradient.Scale = Vector2.new(spec[4], spec[5])
            gradient.Type = Enum.GradientType.Elliptical
            gradient.Transparency = softGlow
        end)
        lights[index] = {part = glow, gradient = gradient, x = spec[2], y = spec[3],
            intensity = spec[6], angle = spec[7], radial = radial}
    end
    local particles = {}
    local rng = Random.new(87)
    local count = name == "Starfield" and 82 or (name == "Ember" and 30 or 0)
    for index = 1, count do
        local size = index % 18 == 0 and 3 or rng:NextInteger(1, 2)
        local hue = name == "Ember" and (index % 4 == 0 and 0xFFE0AB or 0xFF9672)
            or (index % 4 == 0 and 0x9DC9FF or 0xE7EFFF)
        local dot = patternPart(content, rgb(hue), {Size = UDim2.fromOffset(size, size)})
        create("UICorner", dot, {CornerRadius = UDim.new(0.5, 0)})
        particles[index] = {part = dot, x = rng:NextNumber(), y = rng:NextNumber(),
            phase = rng:NextNumber(0, 2 * math.pi), speed = rng:NextNumber(0.7, 1.9)}
    end
    return function(t)
        for index, light in ipairs(lights) do
            local phase = t * (0.24 + index * 0.045) + index * 1.7
            local spread = name == "Pulse Grid" and 0.28 or 0.15
            local x = (light.radial and light.x or 0) + spread * math.sin(phase)
            local y = (light.radial and light.y or 0) + 0.12 * math.cos(phase * 0.82)
            light.gradient.Offset = Vector2.new(x, y)
            light.gradient.Rotation = light.angle + 12 * math.sin(t * 0.17 + index)
            light.part.BackgroundTransparency = 1 - light.intensity * (0.89 + 0.11 * math.sin(phase * 0.74))
        end
        for _, dot in ipairs(particles) do
            local vertical = name == "Ember" and -0.032 or 0.003
            dot.part.Position = UDim2.fromScale((dot.x + t * dot.speed * 0.009) % 1, (dot.y + t * dot.speed * vertical) % 1)
            dot.part.BackgroundTransparency = 0.40 + 0.32 * math.sin(t * dot.speed + dot.phase)
        end
    end
end

local function syncPatternMotion(owner)
    if owner.syncPatternMotion then owner.syncPatternMotion() end
end
local function pausePattern(owner)
    if owner.patternConnection then owner.patternConnection:Disconnect(); owner.patternConnection = nil end
end
local function stopPattern(owner)
    pausePattern(owner)
    owner.syncPatternMotion = nil
    if owner.patternResize then
        for _, connection in ipairs(owner.patternResize) do connection:Disconnect() end
        owner.patternResize = nil
    end
    if owner.patternContent then owner.patternContent:Destroy(); owner.patternContent = nil end
    owner.refreshPatternPalette = nil
end
local function installPattern(owner, name)
    if not table.find(patternNames, name) then return false end
    stopPattern(owner)
    owner.patternName = name
    local root = owner.patternRoot
    root.Visible = name ~= "Solid" and owner.backgroundIntensity > 0
    if name == "Solid" then return true end
    local time = 0
    local update = nil
    local lastWidth, lastHeight = -1, -1
    local function rebuild()
        if owner.destroyed or not root.Parent then return end
        local shellSize = owner.shell.Size
        local width, height = shellSize.X.Offset, shellSize.Y.Offset
        if width < 1 or height < 1 then return end
        if math.abs(width-lastWidth)<3 and math.abs(height-lastHeight)<3 then return end
        lastWidth,lastHeight=width,height
        if owner.patternContent then owner.patternContent:Destroy() end
        local content = patternPart(root, Color3.new(1, 1, 1), {
            Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Active = false,
        })
        owner.patternContent = content
        local gradient = create("UIGradient", content, {Rotation = name == "Dunes" and 105 or 24})
        owner.refreshPatternPalette = function()
            local base = owner.style.theme.background
            local first, second = rgb(patternColors[name][1]), rgb(patternColors[name][2])
            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, base:Lerp(first, 0.60)),
                ColorSequenceKeypoint.new(0.57, base:Lerp(second, 0.64)),
                ColorSequenceKeypoint.new(1, base:Lerp(first, 0.77)),
            })
        end
        owner.refreshPatternPalette()
        update = nil
        if name == "Grid" or name == "Pulse Grid" then
            local color = name == "Grid" and rgb(0x7586A2) or rgb(0x6EB8AE)
            local spacing = name == "Grid" and 36 or 43
            for x = 0, width, spacing do
                patternPart(content, color, {Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundTransparency = 0.85})
            end
            for y = 0, height, spacing do
                patternPart(content, color, {Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.85})
            end
            if name == "Pulse Grid" then update = ambientMotion(content, name) end
        elseif name == "Dot Grid" then
            local spacing = math.max(39, math.ceil(math.sqrt(width * height / 260)))
            for y = 15, height, spacing do
                for x = 15, width, spacing do
                    local dot=patternPart(content,rgb(0x8090AA),{Size=UDim2.fromOffset(2,2),Position=UDim2.fromOffset(x,y),BackgroundTransparency=0.48})
                    create("UICorner",dot,{CornerRadius=UDim.new(1,0)})
                end
            end
        elseif name == "Carbon" then
            for y = 0, height, 12 do
                patternPart(content, rgb(0x52607D), {Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.91})
            end
            for x = 0, width, 12 do
                patternPart(content, rgb(0x182031), {Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundTransparency = 0.79})
            end
        elseif ambientLights[name] then
            update = ambientMotion(content, name)
        elseif name == "Neon Rain" then
            local streaks = {}
            for x = 0, width, 25 do
                local i = #streaks + 1
                local length = 90 + (i*37)%112
                local glow = patternPart(content, rgb(0x0099FF), {Size = UDim2.fromOffset(4,length), BackgroundTransparency = 0.85})
                create("UICorner", glow, {CornerRadius = UDim.new(1,0)})
                create("UIGradient", glow, {Rotation=90, Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0.1),NumberSequenceKeypoint.new(1,1)})})
                local core = patternPart(content, rgb(0x0099FF), {Size = UDim2.fromOffset(2,length), BackgroundTransparency = 0.59})
                create("UIGradient", core, {Rotation=90, Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0),NumberSequenceKeypoint.new(1,1)})})
                table.insert(streaks,{glow=glow,core=core,x=x+4,length=length,speed=35+(i*19)%90,phase=(i*71)%(height+length)})
            end
            update = function(t)
                local hue = 0.56 + 0.038 * math.sin(t * 0.4)
                local color = Color3.fromHSV(hue, 0.69, 0.91)
                for _, item in ipairs(streaks) do
                    local y = (item.phase + t * item.speed * 0.54) % (height + item.length) - item.length
                    item.glow.Position = UDim2.fromOffset(item.x - 1, y)
                    item.core.Position = UDim2.fromOffset(item.x,y)
                    item.glow.BackgroundColor3 = color
                    item.core.BackgroundColor3 = color
                end
            end
        elseif name == "Neo Tokyo" then
            local pulsing = {}
            local index = 0
            for y = 0, height, 57 do
                for x = 0, width, 57 do
                    index += 1
                    local label = patternText(content, kana[(index-1)%#kana+1], {Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(40,40),Font=Enum.Font.Code,TextSize=22,TextColor3=rgb(0xAB72D5),TextTransparency=0.84,TextStrokeTransparency=0.9,TextStrokeColor3=rgb(0x0096FF)})
                    if index%11==0 or index%19==2 or index%29==1 or index%17==9 then
                        table.insert(pulsing,{label=label,phase=(index%13)/13,duration=2.8+(index%28)/10})
                    end
                end
            end
            update = function(t)
                for _, item in ipairs(pulsing) do
                    local phase=(t/item.duration+item.phase)%1
                    local intensity=math.sin(phase*math.pi)^2
                    local hue = 0.58+0.33*intensity
                    local color = Color3.fromHSV(hue,1-intensity*0.72,1)
                    item.label.TextColor3 = color
                    item.label.TextStrokeColor3 = color
                    item.label.TextTransparency = 0.84 - 0.31 * intensity
                    item.label.TextStrokeTransparency = 0.94-0.28*intensity
                end
            end
        elseif name == "Matrix" then
            local columns = {}
            for x=0,width,25 do
                local i=#columns+1
                local chars={}
                for j=1,24 do chars[j]=j%7==0 and tostring((i+j)%10) or kana[(i*13+j*7)%#kana+1] end
                local label=patternText(content,table.concat(chars,"\n"),{Size=UDim2.fromOffset(25,384),Font=Enum.Font.Code,TextSize=15,TextColor3=Color3.new(1,1,1),TextTransparency=0.56,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,TextTruncate=Enum.TextTruncate.None})
                create("UIGradient",label,{Rotation=90,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb(0x002D0C)),ColorSequenceKeypoint.new(0.45,rgb(0x007722)),ColorSequenceKeypoint.new(0.85,rgb(0x00FF41)),ColorSequenceKeypoint.new(1,Color3.new(1,1,1))}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.2,0.4),NumberSequenceKeypoint.new(1,0)})})
                table.insert(columns,{label=label,x=x,phase=(i*97)%(height+384),speed=38+(i*23)%60})
            end
            update=function(t)
                for _, item in ipairs(columns) do item.label.Position=UDim2.fromOffset(item.x,(item.phase+t*item.speed)%(height+384)-384) end
            end
        end
        -- A restrained overlay keeps the controls readable over every background.
        local vignette = patternPart(content, rgb(0x0A0B10), {Size = UDim2.fromScale(1, 1), ZIndex = 2, Active = false})
        create("UIGradient", vignette, {Rotation = 90, Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.79), NumberSequenceKeypoint.new(0.27, 0.98),
            NumberSequenceKeypoint.new(0.72, 0.98), NumberSequenceKeypoint.new(1, 0.72),
        })})
        if update then update(time) end
    end
    rebuild()
    local pending = false
    local resizeConnections = {}
    owner.patternResize = resizeConnections
    local function queueRebuild()
        if pending then return end
        pending = true
        task.delay(0.08, function()
            pending = false
            if not owner.destroyed and owner.patternResize == resizeConnections then rebuild() end
        end)
    end
    if not ambientLights[name] or name == "Pulse Grid" then
        resizeConnections[1] = owner.shell:GetPropertyChangedSignal("Size"):Connect(queueRebuild)
    end
    if name ~= "Grid" and name ~= "Dot Grid" and name ~= "Carbon" then
        -- Visibility changes drive the connection lifetime: no background Heartbeat
        -- subscription while minimized, disabled, outside the viewport or unfocused.
        local elapsed = 0
        local function shouldAnimate()
            if owner.destroyed or owner.closing or not owner.isOpen or owner.windowFocused == false
                or not owner.style.animations or owner.patternMotion == false
                or not owner.gui.Enabled or not owner.gui:IsDescendantOf(game)
                or not owner.viewport.Visible or not owner.shell.Visible or not root.Visible then
                return false
            end
            local p, s = root.AbsolutePosition, root.AbsoluteSize
            local v, vs = owner.viewport.AbsolutePosition, owner.viewport.AbsoluteSize
            return s.X > 0 and s.Y > 0 and vs.X > 0 and vs.Y > 0
                and p.X < v.X + vs.X and p.X + s.X > v.X
                and p.Y < v.Y + vs.Y and p.Y + s.Y > v.Y
        end
        local function sync()
            if owner.patternResize ~= resizeConnections then return end
            if not shouldAnimate() then
                pausePattern(owner)
                elapsed = 0
            elseif not owner.patternConnection then
                owner.patternConnection = RunService.Heartbeat:Connect(function(dt)
                    -- Update decorative backgrounds at roughly 30 FPS; UI controls
                    -- retain their independent full-rate motion driver.
                    elapsed += math.min(dt, 0.05)
                    if elapsed < 1 / 30 then return end
                    time += elapsed
                    elapsed = 0
                    if update then update(time) end
                end)
            end
        end
        owner.syncPatternMotion = sync
        for _, object in ipairs({root, owner.shell, owner.viewport}) do
            table.insert(resizeConnections, object:GetPropertyChangedSignal("Visible"):Connect(sync))
        end
        for _, object in ipairs({root, owner.viewport}) do
            table.insert(resizeConnections, object:GetPropertyChangedSignal("AbsolutePosition"):Connect(sync))
            table.insert(resizeConnections, object:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync))
        end
        table.insert(resizeConnections, owner.gui:GetPropertyChangedSignal("Enabled"):Connect(sync))
        table.insert(resizeConnections, owner.gui.AncestryChanged:Connect(sync))
        sync()
    end
    return true
end
