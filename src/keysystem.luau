-- Graphite Access V12. Uses the same native Graphite component primitives.
-- The build prepends the shared styling, icons and motion engine from library.luau.
-- This is presentation only; enforce protected operations on an authoritative server.
iconMasks.accessKey = "0000000000000000000000000000000000000000000000000000028bb82000000000000000008ffffff80000000000000008fe6226ef800000000000002fe100001ef20000000000008f60000006f8000000000000bf20000002fb000000000000bf20000002fb0000000000008f60000006f80000000000002fe100001ef200000000000008fe6226efd1001ba0000000008ffffffdfc11cfb000000000028bb821cfccfc1000000000000000001cffc101ba0000000000000001cfc11cfb00000000000000001cfccfc1000000000000000001cffc100000000000000000001cfc1000000000000000000001cfc1000000000000000000001cf600000000000000000000016100000000000000000000000000000000000000000000000000"
iconMasks.accessLink = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000ab10000000000001bfffb100bfc100000000001cfffffc101cfc1000000001cfc101cfc101cfb00000001cfc2ba01cfb001ff0000001cfc2cfb001ff000ff000001cfc2cfc1000ff001ff00001cfc1bfc10001ff01cfb0000bfc10ff10001cfb1cfc10000ff100ff0001cfc2cfc100000ff000ff100bfc2cfc1000000ff100bfc10ab2cfc10000000bfc101cfc101cfc1000000001cfc101cfffffc100000000001cffffbbfffb10000000000001bfffa00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
iconMasks.accessCheck = "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001cc000000000000000000001cfc00000000000000000001cfc10000000000000000001cfc10000000000000000001cfc1000000000cc10000001cfc10000000000cfc100001cfc1000000000001cfc1001cfc100000000000001cfc11cfc10000000000000001cfccfc1000000000000000001cffc100000000000000000001cc1000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
iconMasks.accessDiscord = "000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001cc00000000cc10000000001cfd69beeb96dfc100000000cffffffffffffffc00000000cffffffffffffffc00000001cffffffffffffffc10000008ffffffffffffffff8000000efffa5cffffc5afffe000003fffc001ffff100cfff300004fffc001ffff100cfff400000ffffa5cffffc5affff000000affffffffffffffffa0000003effffffffffffffe300000006fff88888888fff60000000004df00000000fd400000000000060000000060000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
iconMasks.accessLock = "00000000000000000000000000000000000000000000000000000000000000000000000000000000affffffa0000000000000007ffffffff700000000000002ee200002ee2000000000000bf70000007fb000000000000ff00000000ff000000000000ff00000000ff0000000000affffffffffffffa00000000ffffffffffffffff00000000ff000000000000ff00000000ff000000000000ff00000000ff00000aa00000ff00000000ff00000ff00000ff00000000ff00000ff00000ff00000000ff00000aa00000ff00000000ff000000000000ff00000000ff000000000000ff00000000ffffffffffffffff00000000affffffffffffffa0000000000000000000000000000000000000000000000000000000000000000000000000000"
local Lighting = game:GetService("Lighting")
local KeySystem = {}

function KeySystem:Open(options)
    options = options or {}
    assert(type(options.Validate) == "function", "KeySystem requires a Validate callback.")
    local player = Players.LocalPlayer
    assert(player, "Graphite Access requires a local Roblox client.")
    local parent = options.Parent or player:WaitForChild("PlayerGui", 10)
    assert(parent and parent:IsA("PlayerGui"), "PlayerGui unavailable.")
    local id = options.Id or "GraphiteKeySystem"
    local previous = parent:FindFirstChild(id)
    if previous then previous:Destroy() end

    local accent = options.Accent or Color3.fromRGB(255, 167, 94)
    local theme = table.clone(defaultTheme)
    theme.accent = accent
    theme.background = Color3.fromRGB(17, 17, 19)
    theme.card = Color3.fromRGB(24, 24, 26)
    theme.rail = Color3.fromRGB(14, 14, 16)
    theme.control = Color3.fromRGB(29, 29, 31)
    theme.line = Color3.fromRGB(67, 65, 65)
    theme.ink = Color3.fromRGB(12, 11, 11)
    theme.accentSurface = theme.rail:Lerp(accent, 0.15)
    local style = {
        theme = theme, font = Enum.Font.GothamMedium, textScale = 1,
        cornerRadius = 12, animations = options.Animations ~= false,
        animationSpeed = bounded(options.AnimationSpeed, 1, 0.25, 4),
        textColors = {Primary = theme.text, Button = theme.text, Input = theme.text, Placeholder = theme.muted},
        corners = setmetatable({}, {__mode="k"}), accentBindings = setmetatable({}, {__mode="k"}), iconImages = {},
    }

    local gui = create("ScreenGui", parent, {
        Name=id, ResetOnSpawn=false, DisplayOrder=options.DisplayOrder or 100,
        IgnoreGuiInset=true, ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
    })
    -- Cover the top bar and device safe-area edges with the backdrop; keep controls centered.
    pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
    pcall(function() gui.ClipToDeviceSafeArea = false end)
    windowStyles[gui] = style
    local blur = create("BlurEffect", Lighting, {Name=id.."_OwnedBlur", Size=0})
    local root = create("TextButton", gui, {
        Text="", Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.fromRGB(4,8,10),
        BackgroundTransparency=1, BorderSizePixel=0, AutoButtonColor=false, Active=true,
        Modal=true, Selectable=false,
    })
    local width, height = 414, 344
    local panel = frame(root, theme.background, {
        AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5),
        Size=UDim2.fromOffset(width,height), Active=true, ZIndex=2,
    })
    round(panel, 14)
    surface(panel)
    local rim = panel:FindFirstChildWhichIsA("UIStroke")
    rim.Color=accent
    rim.Thickness=1.4
    rim.Transparency=0.34
    local rimGradient = rim:FindFirstChildWhichIsA("UIGradient")
    rimGradient.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(85,85,85)),
        ColorSequenceKeypoint.new(0.32,Color3.new(1,1,1)),
        ColorSequenceKeypoint.new(0.52,Color3.fromRGB(235,235,235)),
        ColorSequenceKeypoint.new(0.72,Color3.fromRGB(65,65,65)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(85,85,85)),
    })
    local scale=create("UIScale",panel,{Scale=1})
    local closed,busy,opening=false,false,true
    local token=0
    local connections={}
    local blurTween
    local function watch(signal,fn)
        local c=signal:Connect(fn); table.insert(connections,c); return c
    end
    local function fit()
        if closed then return end
        local size=root.AbsoluteSize
        if size.X<=0 or size.Y<=0 then return end
        local target=math.min(1,math.max(0.1,(size.X-28)/width),math.max(0.1,(size.Y-32)/height))
        animate(scale,0,{Scale=target*(opening and 0.94 or 1)})
    end
    watch(root:GetPropertyChangedSignal("AbsoluteSize"),fit)
    fit()

    local function label(copy,size,pos,dim,color,bold)
        return text(panel,"TextLabel",copy,size,{
            Position=pos,Size=dim,TextColor3=color or theme.text,
            TextXAlignment=Enum.TextXAlignment.Left,Font=bold and Enum.Font.GothamBold or style.font,
        })
    end
    local function cleanup(reason,destroyGui)
        if closed then return end
        closed=true
        token+=1
        for _,c in ipairs(connections) do c:Disconnect() end
        table.clear(connections)
        if blurTween then blurTween:Cancel(); blurTween:Destroy(); blurTween=nil end
        if blur.Parent then blur:Destroy() end
        for target in pairs(runningTweens) do
            if target==gui or target:IsDescendantOf(gui) then runningTweens[target]=nil end
        end
        if destroyGui and gui.Parent then gui:Destroy() end
        for _,image in pairs(style.iconImages) do image:Destroy() end
        table.clear(style.iconImages)
        windowStyles[gui]=nil
        if reason=="cancel" and type(options.OnCancel)=="function" then task.defer(options.OnCancel) end
    end
    watch(gui.Destroying,function() cleanup("cancel",false) end)

    local function actionButton(copy,glyph,x,y,w,h,callback,tint,iconColor,quiet)
        local btn=button(panel,"",UDim2.fromOffset(w,h),function() if not closed then callback() end end,true)
        btn.Position=UDim2.fromOffset(x,y)
        if tint then btn:SetAttribute("GraphiteButtonTint",tint) end
        styleButton(btn,quiet==true)
        local glyphSize=17
        local cap
        if copy=="" then
            icon(btn,glyph,iconColor or theme.muted,18,UDim2.new(0.5,-9,0.5,-9))
        else
            local measured=TextService:GetTextSize(copy,14,Enum.Font.GothamMedium,Vector2.new(1000,100)).X
            local start=math.max(8,math.floor((w-measured-glyphSize-8)/2))
            icon(btn,glyph,iconColor or theme.text,glyphSize,UDim2.new(0,start,0.5,-glyphSize/2))
            cap=text(btn,"TextLabel",copy,14,{
                Position=UDim2.fromOffset(start+glyphSize+8,0),Size=UDim2.new(1,-start-glyphSize-12,1,0),
                TextXAlignment=Enum.TextXAlignment.Left,TextColor3=theme.text,Active=false,
            })
        end
        return btn,cap
    end

    local headerFeedback
    -- Compact brand header, real Graphite close glyph, no oversized lock tile.
    local mark=frame(panel,theme.accentSurface,{Position=UDim2.fromOffset(16,15),Size=UDim2.fromOffset(34,34)})
    round(mark,9)
    local markStroke=outline(mark)
    markStroke.Color=accent; markStroke.Transparency=0.5
    icon(mark,"accessLock",accent,20,UDim2.fromOffset(7,7))
    label(options.Title or "Graphite UI",16,UDim2.fromOffset(60,13),UDim2.fromOffset(220,22),theme.text,true)
    label(options.Subtitle or "ACCESS CONTROL  /  KEY SYSTEM",11,UDim2.fromOffset(60,35),UDim2.fromOffset(220,16),theme.muted)
    if type(options.OnDiscord)=="function" then
        local discordButton=actionButton("","accessDiscord",326,16,32,32,function() task.spawn(function() local ok,message=pcall(options.OnDiscord);if headerFeedback then headerFeedback(ok and message or "Discord link unavailable.") end end) end,Color3.fromRGB(43,48,79),Color3.fromRGB(159,172,255),true)
        discordButton.Name="DiscordInvite"
    end
    actionButton("","close",366,16,32,32,function() cleanup("cancel",true) end,nil,theme.muted,true)
    frame(panel,theme.line,{Position=UDim2.fromOffset(16,62),Size=UDim2.new(1,-32,0,1),BackgroundTransparency=0.58})

    local stripe=frame(panel,accent,{Position=UDim2.fromOffset(17,76),Size=UDim2.fromOffset(3,21)})
    round(stripe,2)
    label("Authentication required",17,UDim2.fromOffset(28,75),UDim2.fromOffset(365,23),theme.text,true)
    label("Enter your license key to unlock access.",12,UDim2.fromOffset(28,101),UDim2.fromOffset(365,18),theme.muted)
    label("LICENSE KEY",11,UDim2.fromOffset(17,130),UDim2.fromOffset(220,16),theme.muted,true)

    local input=field(panel,options.Placeholder or "XXXX-XXXX-XXXX-XXXX",UDim2.fromOffset(380,41))
    input.Position=UDim2.fromOffset(17,150)
    input.TextSize=15
    input.MultiLine=false
    local padding=input:FindFirstChildWhichIsA("UIPadding")
    padding.PaddingLeft=UDim.new(0,38)
    padding.PaddingRight=UDim.new(0,12)
    -- A sibling glyph is not moved by the TextBox UIPadding.
    local iconSlot=frame(panel,theme.rail,{
        Name="KeyGlyph",Position=UDim2.fromOffset(29,161),
        Size=UDim2.fromOffset(19,19),BackgroundTransparency=1,
        Active=false,ZIndex=input.ZIndex+1,
    })
    local keyParts=icon(iconSlot,"accessKey",theme.muted,19,UDim2.fromOffset(0,0))
    local inputEdge=input:FindFirstChildWhichIsA("UIStroke")
    local inputHalo=create("UIStroke",input,{Color=accent,Thickness=4,Transparency=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    local function focusGlow(focused)
        if closed then return end
        animate(inputEdge,0.22,{Color=focused and accent or theme.line,Transparency=focused and 0 or 0.15,Thickness=focused and 1.6 or 1})
        animate(inputHalo,0.25,{Transparency=focused and 0.82 or 1})
        animate(input,0.22,{BackgroundColor3=focused and theme.rail:Lerp(accent,0.15) or theme.rail,TextColor3=focused and theme.text:Lerp(accent,0.25) or theme.text,TextStrokeColor3=accent,TextStrokeTransparency=focused and 0.76 or 1})
        for _,part in ipairs(keyParts or {}) do
            animate(part,0.20,{[part:IsA("ImageLabel") and "ImageColor3" or "BackgroundColor3"]=focused and accent or theme.muted})
        end
    end
    watch(input.Focused,function() focusGlow(true) end)
    watch(input.FocusLost,function() focusGlow(false) end)
    local maxLength=math.floor(bounded(options.MaxLength,50,1,512))
    local counter=label("0/"..maxLength,10,UDim2.fromOffset(320,193),UDim2.fromOffset(76,13),theme.muted)
    counter.TextXAlignment=Enum.TextXAlignment.Right
    local changing=false
    watch(input:GetPropertyChangedSignal("Text"),function()
        if changing then return end
        local length=utf8.len(input.Text)
        if length and length>maxLength then
            changing=true
            local cutoff=utf8.offset(input.Text,maxLength+1)
            if cutoff then input.Text=input.Text:sub(1,cutoff-1) end
            changing=false
        end
        counter.Text=tostring(utf8.len(input.Text) or #input.Text).."/"..maxLength
    end)

    local statusBg=frame(panel,theme.rail,{Position=UDim2.fromOffset(17,288),Size=UDim2.fromOffset(380,42)})
    round(statusBg,7)
    local dot=frame(statusBg,accent,{Position=UDim2.fromOffset(10,18),Size=UDim2.fromOffset(6,6)})
    round(dot,3)
    local feedback=text(statusBg,"TextLabel","Awaiting input...",11,{
        Position=UDim2.fromOffset(24,0),Size=UDim2.new(1,-32,1,0),
        TextColor3=theme.muted,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,TextTruncate=Enum.TextTruncate.None,
    })
    local function status(copy,color)
        if closed then return end
        feedback.Text=copy
        animate(feedback,0.18,{TextColor3=color or theme.muted})
        animate(dot,0.18,{BackgroundColor3=color or accent})
    end
    headerFeedback=status
    local submit,submitText
    local function validate()
        if closed or busy then return end
        local entered=input.Text:match("^%s*(.-)%s*$") or ""
        if #entered==0 then status("Enter a key first.",Color3.fromRGB(245,187,98)); return end
        if #entered>2048 then status("Key is too long.",Color3.fromRGB(255,127,135)); return end
        busy=true; token+=1
        local attempt=token
        submitText.Text="VALIDATING..."
        input.TextEditable=false
        status("Checking key...",accent)
        task.spawn(function()
            local ok,accepted,message=pcall(options.Validate,entered)
            if closed or token~=attempt then return end
            busy=false
            input.TextEditable=true
            submitText.Text="VALIDATE KEY"
            if ok and accepted==true then
                status("Access granted.",accent)
                input.Text=""
                task.delay(style.animations and 0.22 or 0,function()
                    if closed or token~=attempt then return end
                    cleanup("success",true)
                    if type(options.OnSuccess)=="function" then task.defer(options.OnSuccess) end
                end)
            else
                status(ok and type(message)=="string" and message or "Unable to validate the key.",Color3.fromRGB(255,127,135))
            end
        end)
    end
    submit,submitText=actionButton("VALIDATE KEY","accessCheck",17,210,380,36,validate,theme.rail:Lerp(accent,0.16),accent)
    watch(input.FocusLost,function(enter) if enter then validate() end end)
    local function externalAction(callback,missing)
        if busy or closed then return end
        if type(callback)~="function" then status(missing); return end
        task.spawn(function()
            local ok,message=pcall(callback)
            if not closed then status(ok and type(message)=="string" and message or (ok and "Action completed." or "Action unavailable.")) end
        end)
    end
    -- Global provider choices are supplied by the caller. Styling stays in Graphite.
    if type(options.Providers)=="table" then
        local providers=options.Providers
        for index=1,math.min(#providers,3) do
            local provider=providers[index]
            local caption=type(provider.Label)=="string" and provider.Label or "Provider"
            local colors={workink=Color3.fromRGB(70,205,134),linkvertise=Color3.fromRGB(255,163,63),lootlabs=Color3.fromRGB(174,111,255)}
            local glyphs={workink="bolt",linkvertise="accessLink",lootlabs="gift"}
            local tint=colors[provider.Id] or accent
            local x=17+(index-1)*129
            actionButton(caption,glyphs[provider.Id] or "accessLink",x,253,122,29,function()
                if provider.Available~=true then status(provider.Reason or "Provider not configured."); return end
                externalAction(function()
                    if type(options.OnProvider)=="function" then return options.OnProvider(provider) end
                    return "No provider handler configured."
                end,"No provider handler configured.")
            end,theme.rail:Lerp(tint,0.16),tint)
        end
    else
        actionButton("GET KEY","accessLink",17,253,185,29,function() externalAction(options.OnGetKey,"No key provider configured.") end,nil,accent)
        actionButton("DISCORD","accessDiscord",210,253,187,29,function() externalAction(options.OnDiscord,"No Discord invite configured.") end,Color3.fromRGB(43,48,79),Color3.fromRGB(159,172,255))
    end

    local elapsed,accum=0,0
    watch(MotionRunService.Heartbeat,function(dt)
        if closed or not style.animations then return end
        accum+=dt
        if accum<1/30 then return end
        elapsed+=accum*style.animationSpeed; accum=0
        rimGradient.Rotation=(elapsed*72)%360
        rim.Transparency=0.30+0.08*math.sin(elapsed*2)
    end)
    task.defer(function()
        if closed then return end
        opening=false
        local size=root.AbsoluteSize
        local target=math.min(1,math.max(0.1,(size.X-28)/width),math.max(0.1,(size.Y-32)/height))
        animate(scale,0.25,{Scale=target})
        animate(root,0.25,{BackgroundTransparency=0.23})
        local blurSize=bounded(options.BlurSize,32,0,56)
        if style.animations then
            blurTween=TweenService:Create(blur,TweenInfo.new(0.28,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=blurSize})
            blurTween:Play()
        else
            blur.Size=blurSize
        end
    end)
    return {Close=function() cleanup("cancel",true) end,Destroy=function() cleanup("cancel",true) end,IsOpen=function() return not closed end}
end
function KeySystem:ShowUpdateLog(notes)
    if type(notes) ~= "string" or #notes > 8000 or not notes:match("%S") then return end
    local player = Players.LocalPlayer
    local parent = player and player:FindFirstChildOfClass("PlayerGui")
    if not parent then return end
    local previous = parent:FindFirstChild("QuantiumUpdateLog")
    if previous then previous:Destroy() end

    local gui = create("ScreenGui", parent, {
        Name = "QuantiumUpdateLog", ResetOnSpawn = false, DisplayOrder = 101,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local backdrop = create("TextButton", gui, {
        Text = "", AutoButtonColor = false, Modal = true,
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.42,
        Size = UDim2.fromScale(1, 1),
    })
    local panel = frame(backdrop, defaultTheme.background, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.9, 0, 0.75, 0), Active = true,
    })
    create("UISizeConstraint", panel, {MaxSize = Vector2.new(560, 430)})
    round(panel, 12)
    surface(panel)
    text(panel, "TextLabel", "Update log", 19, {
        Position = UDim2.fromOffset(18, 12), Size = UDim2.new(1, -92, 0, 34),
        TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold,
    })
    local function close()
        if gui.Parent then gui:Destroy() end
    end
    local closeButton = button(panel, "Close", UDim2.fromOffset(58, 30), close)
    closeButton.Position = UDim2.new(1, -74, 0, 14)
    local scroll = create("ScrollingFrame", panel, {
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5,
        Position = UDim2.fromOffset(18, 58), Size = UDim2.new(1, -36, 1, -76),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    })
    text(scroll, "TextLabel", notes, 15, {
        Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        RichText = false, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    return close
end

return KeySystem
