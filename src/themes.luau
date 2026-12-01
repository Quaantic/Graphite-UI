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
local patternNames = {"Solid", "Grid", "Neon Rain", "Neo Tokyo", "Matrix", "Starfield", "Aurora", "Dot Grid", "Carbon"}
local themeNames = {"Graphite", "Obsidian", "Midnight", "Amethyst", "Neon Rain", "Neo Tokyo", "Matrix"}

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
    for _, tab in ipairs(owner.tabs) do
        if tab ~= owner.active then animate(tab.button, 0, {BackgroundColor3 = theme.rail}) end
    end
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
local function stopPattern(owner)
    if owner.patternConnection then owner.patternConnection:Disconnect(); owner.patternConnection = nil end
    if owner.patternResize then owner.patternResize:Disconnect(); owner.patternResize = nil end
    if owner.patternContent then owner.patternContent:Destroy(); owner.patternContent = nil end
end
local function installPattern(owner, name)
    if not table.find(patternNames, name) then return false end
    stopPattern(owner)
    owner.patternName = name
    local root = owner.patternRoot
    root.Visible = name ~= "Solid"
    if name == "Solid" then return true end
    local time = 0
    local update = nil
    local lastWidth, lastHeight = -1, -1
    local function rebuild()
        if owner.destroyed or not root.Parent then return end
        local scale = math.max(0.01,owner.openScale.Scale)
        local width, height = math.ceil(root.AbsoluteSize.X / scale), math.ceil(root.AbsoluteSize.Y / scale)
        if width < 1 or height < 1 then return end
        if math.abs(width-lastWidth)<3 and math.abs(height-lastHeight)<3 then return end
        lastWidth,lastHeight=width,height
        if owner.patternContent then owner.patternContent:Destroy() end
        local base = name == "Grid" and rgb(0x191A1A) or name == "Neo Tokyo" and rgb(0x05050A) or rgb(0x050809)
        local content = patternPart(root, base, {Size = UDim2.fromScale(1,1), BackgroundTransparency = 0, ClipsDescendants = true, Active = false})
        owner.patternContent = content
        update = nil
        if name == "Grid" then
            local color = rgb(0x727272)
            for x = 0, width, 55 do
                for _, offset in ipairs({14, 41}) do
                    patternPart(content, color, {Position = UDim2.fromOffset(x+offset,0), Size = UDim2.new(0,1,1,0), BackgroundTransparency = 0.70})
                end
            end
            for y = 0, height, 55 do
                for _, offset in ipairs({14, 41}) do
                    patternPart(content, color, {Position = UDim2.fromOffset(0,y+offset), Size = UDim2.new(1,0,0,1), BackgroundTransparency = 0.70})
                end
            end
        elseif name == "Dot Grid" then
            for y=15,height,34 do
                for x=15,width,34 do
                    local dot=patternPart(content,rgb(0x8090AA),{Size=UDim2.fromOffset(2,2),Position=UDim2.fromOffset(x,y),BackgroundTransparency=0.48})
                    create("UICorner",dot,{CornerRadius=UDim.new(1,0)})
                end
            end
        elseif name == "Carbon" then
            for y=0,height,32 do
                local band=patternPart(content,rgb(0x242832),{Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,31),BackgroundTransparency=0.24})
                create("UIGradient",band,{Rotation=0,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb(0x858585)),ColorSequenceKeypoint.new(0.5,Color3.new(1,1,1)),ColorSequenceKeypoint.new(1,rgb(0x858585))})})
            end
            for x=0,width,32 do patternPart(content,rgb(0x111319),{Position=UDim2.fromOffset(x,0),Size=UDim2.new(0,2,1,0),BackgroundTransparency=0.28}) end
        elseif name == "Starfield" then
            local stars={}
            local rng=Random.new(87)
            for i=1,math.clamp(math.floor(width*height/4300),25,160) do
                local size=rng:NextInteger(1,3)
                local star=patternPart(content,rgb(i%4==0 and 0x9CC7FF or 0xE1E9FF),{Size=UDim2.fromOffset(size,size),Position=UDim2.fromOffset(rng:NextInteger(0,width),rng:NextInteger(0,height)),BackgroundTransparency=0.48})
                create("UICorner",star,{CornerRadius=UDim.new(1,0)})
                table.insert(stars,{part=star,phase=rng:NextNumber(0,6.28),speed=rng:NextNumber(0.5,1.5)})
            end
            update=function(t)
                for _,star in ipairs(stars) do star.part.BackgroundTransparency=0.48+0.30*math.sin(t*star.speed+star.phase) end
            end
        elseif name == "Aurora" then
            local bands={}
            local hues={0x3565B9,0x208D79,0x6741A6,0x267CB4}
            for i=1,4 do
                local band=patternPart(content,rgb(hues[i]),{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.new(1,0,0.40,0),Position=UDim2.fromScale(0.5,0.12+i*0.17),BackgroundTransparency=0.32})
                create("UIGradient",band,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.35,0.45),NumberSequenceKeypoint.new(0.5,0.05),NumberSequenceKeypoint.new(0.7,0.45),NumberSequenceKeypoint.new(1,1)})})
                table.insert(bands,band)
            end
            update=function(t)
                for i,band in ipairs(bands) do
                    band.Position=UDim2.fromScale(0.5,0.12+i*0.17+0.09*math.sin(t*0.25+i))
                    band.BackgroundColor3=rgb(hues[i]):Lerp(rgb(hues[i%4+1]),0.20+0.16*math.sin(t*0.2+i))
                end
            end
        elseif name == "Neon Rain" then
            local streaks = {}
            for x = 0, width, 25 do
                local i = #streaks + 1
                local length = 90 + (i*37)%112
                local glow = patternPart(content, rgb(0x0099FF), {Size = UDim2.fromOffset(7,length), BackgroundTransparency = 0.82})
                create("UICorner", glow, {CornerRadius = UDim.new(1,0)})
                create("UIGradient", glow, {Rotation=90, Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0.1),NumberSequenceKeypoint.new(1,1)})})
                local core = patternPart(content, rgb(0x0099FF), {Size = UDim2.fromOffset(2,length), BackgroundTransparency = 0.35})
                create("UIGradient", core, {Rotation=90, Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0),NumberSequenceKeypoint.new(1,1)})})
                table.insert(streaks,{glow=glow,core=core,x=x+4,length=length,speed=35+(i*19)%90,phase=(i*71)%(height+length)})
            end
            update = function(t)
                local hue = (0.57 + t/10)%1
                local color = Color3.fromHSV(hue,0.92,1)
                for _, item in ipairs(streaks) do
                    local y = (item.phase+t*item.speed)%(height+item.length)-item.length
                    item.glow.Position = UDim2.fromOffset(item.x-2,y)
                    item.core.Position = UDim2.fromOffset(item.x,y)
                    item.glow.BackgroundColor3 = color
                    item.core.BackgroundColor3 = color
                end
            end
        elseif name == "Neo Tokyo" then
            local pulsing = {}
            local index = 0
            for y = 0, height, 40 do
                for x = 0, width, 40 do
                    index += 1
                    local label = patternText(content, kana[(index-1)%#kana+1], {Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(40,40),Font=Enum.Font.Code,TextSize=29,TextColor3=rgb(0x0096FF),TextTransparency=0.68,TextStrokeTransparency=0.9,TextStrokeColor3=rgb(0x0096FF)})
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
                    item.label.TextTransparency = 0.68-0.49*intensity
                    item.label.TextStrokeTransparency = 0.94-0.28*intensity
                end
            end
        else
            local columns = {}
            for x=0,width,25 do
                local i=#columns+1
                local chars={}
                for j=1,24 do chars[j]=j%7==0 and tostring((i+j)%10) or kana[(i*13+j*7)%#kana+1] end
                local label=patternText(content,table.concat(chars,"\n"),{Size=UDim2.fromOffset(25,384),Font=Enum.Font.Code,TextSize=15,TextColor3=Color3.new(1,1,1),TextTransparency=0.27,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,TextTruncate=Enum.TextTruncate.None})
                create("UIGradient",label,{Rotation=90,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb(0x002D0C)),ColorSequenceKeypoint.new(0.45,rgb(0x007722)),ColorSequenceKeypoint.new(0.85,rgb(0x00FF41)),ColorSequenceKeypoint.new(1,Color3.new(1,1,1))}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.2,0.4),NumberSequenceKeypoint.new(1,0)})})
                table.insert(columns,{label=label,x=x,phase=(i*97)%(height+384),speed=100+(i*23)%100})
            end
            update=function(t)
                for _, item in ipairs(columns) do item.label.Position=UDim2.fromOffset(item.x,(item.phase+t*item.speed)%(height+384)-384) end
            end
        end
        -- A restrained overlay keeps the controls readable over every background.
        patternPart(content, Color3.new(0,0,0), {Size=UDim2.fromScale(1,1),BackgroundTransparency=name=="Grid" and 0.9 or 0.72, ZIndex=2, Active=false})
        if update then update(time) end
    end
    rebuild()
    local pending=false
    owner.patternResize = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if pending then return end
        pending=true
        task.delay(0.12,function()
            pending=false
            if not owner.destroyed and owner.patternName==name then rebuild() end
        end)
    end)
    if name ~= "Grid" and name ~= "Dot Grid" and name ~= "Carbon" then
        local accumulated=0
        owner.patternConnection=RunService.Heartbeat:Connect(function(dt)
            if owner.destroyed or not owner.isOpen or not owner.style.animations or owner.patternMotion==false then return end
            accumulated += dt
            if accumulated < 1/24 then return end
            time += accumulated * owner.style.animationSpeed
            accumulated=0
            if update then update(time) end
        end)
    end
    return true
end
