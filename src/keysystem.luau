-- Graphite UI / optional key screen. Client presentation only.
-- Production access must be validated and enforced by an authoritative server.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local KeySystem = {}
local function make(class, parent, props)
    local object = Instance.new(class)
    for property, value in pairs(props) do object[property] = value end
    object.Parent = parent
    return object
end
local function rounded(object, pixels)
    make("UICorner", object, {CornerRadius = UDim.new(0, pixels)})
end
local function edge(object, color, alpha)
    return make("UIStroke", object, {Color=color, Thickness=1, Transparency=alpha or 0, ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function label(parent, copy, size, props)
    local values = {Text=copy, TextSize=size, Font=Enum.Font.GothamMedium, TextColor3=Color3.fromRGB(235,237,241), BackgroundTransparency=1, BorderSizePixel=0, TextXAlignment=Enum.TextXAlignment.Left}
    for k,v in pairs(props or {}) do values[k]=v end
    return make("TextLabel",parent,values)
end
local function tween(object, seconds, goals)
    local t=TweenService:Create(object,TweenInfo.new(seconds,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),goals)
    t:Play()
    t.Completed:Once(function() t:Destroy() end)
    return t
end

function KeySystem:Open(options)
    options = options or {}
    assert(type(options.Validate)=="function","KeySystem requires a Validate callback.")
    local player=Players.LocalPlayer
    assert(player,"KeySystem requires a local Roblox client.")
    local parent=options.Parent or player:WaitForChild("PlayerGui",10)
    assert(parent,"PlayerGui unavailable.")
    local id=options.Id or "GraphiteKeySystem"
    local previous=parent:FindFirstChild(id)
    if previous then previous:Destroy() end
    local accent=options.Accent or Color3.fromRGB(255,167,94)
    local neutral=Color3.fromRGB(31,32,36)
    local muted=Color3.fromRGB(157,164,176)
    local gui=make("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=options.DisplayOrder or 100,IgnoreGuiInset=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local blur=make("BlurEffect",Lighting,{Name=id.."_OwnedBlur",Size=0})
    local root=make("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(7,8,10),BackgroundTransparency=1,BorderSizePixel=0,Active=true})
    local panel=make("Frame",root,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(440,350),BackgroundColor3=Color3.fromRGB(20,21,24),BorderSizePixel=0,Active=true})
    rounded(panel,16)
    edge(panel,Color3.fromRGB(77,80,88),0.18)
    make("UIGradient",panel,{Rotation=90,Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,218,225))})
    local scale=make("UIScale",panel,{Scale=1})
    local closed,busy,opening=false,false,true
    local token=0
    local function fit()
        if closed then return end
        local size=root.AbsoluteSize
        if size.X<=0 or size.Y<=0 then return end
        local target=math.min(1,math.max(0.1,(size.X-24)/440),math.max(0.1,(size.Y-24)/350))
        scale.Scale=target*(opening and 0.96 or 1)
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    local function button(copy,position,size,action,primary)
        local base=primary and accent or neutral
        local foreground=primary and Color3.fromRGB(20,20,22) or Color3.fromRGB(235,237,241)
        local btn=make("TextButton",panel,{Text=copy,TextSize=14,Font=Enum.Font.GothamSemibold,TextColor3=foreground,Position=position,Size=size,BackgroundColor3=base,AutoButtonColor=false,BorderSizePixel=0})
        rounded(btn,9)
        local stroke=edge(btn,primary and accent:Lerp(Color3.new(1,1,1),0.35) or Color3.fromRGB(70,73,80),0.28)
        make("UIGradient",btn,{Rotation=90,Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(215,215,220))})
        local bs=make("UIScale",btn,{Scale=1})
        local hover=false
        local current,press
        local function setHover(on)
            hover=on
            if current then current:Cancel() end
            current=tween(btn,0.15,{BackgroundColor3=on and base:Lerp(Color3.new(1,1,1),0.09) or base})
        end
        btn.MouseEnter:Connect(function() setHover(true); tween(stroke,0.15,{Transparency=0.08}) end)
        btn.MouseLeave:Connect(function() setHover(false); tween(stroke,0.15,{Transparency=0.28}) end)
        btn.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                if press then press:Cancel() end
                press=tween(bs,0.10,{Scale=0.97})
            end
        end)
        btn.InputEnded:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                if press then press:Cancel() end
                press=tween(bs,0.13,{Scale=1})
            end
        end)
        btn.Activated:Connect(function() if not closed then action() end end)
        return btn
    end
    local icon=make("Frame",panel,{Position=UDim2.fromOffset(24,24),Size=UDim2.fromOffset(42,42),BackgroundColor3=accent:Lerp(neutral,0.76),BorderSizePixel=0})
    rounded(icon,11)
    edge(icon,accent,0.52)
    -- Native lock glyph built from simple shapes; no asset downloads.
    local shackle=make("Frame",icon,{Position=UDim2.fromOffset(15,9),Size=UDim2.fromOffset(12,15),BackgroundTransparency=1,BorderSizePixel=0})
    rounded(shackle,6)
    local lockEdge=edge(shackle,accent,0)
    lockEdge.Thickness=2
    local lock=make("Frame",icon,{Position=UDim2.fromOffset(11,19),Size=UDim2.fromOffset(20,15),BackgroundColor3=accent,BorderSizePixel=0})
    rounded(lock,4)
    local dot=make("Frame",lock,{Position=UDim2.fromOffset(8,4),Size=UDim2.fromOffset(4,6),BackgroundColor3=neutral,BorderSizePixel=0})
    rounded(dot,2)
    label(panel,options.Title or "Graphite Access",21,{Position=UDim2.fromOffset(78,24),Size=UDim2.fromOffset(294,26),Font=Enum.Font.GothamBold,TextTruncate=Enum.TextTruncate.AtEnd})
    label(panel,options.Subtitle or "Enter your access key to continue.",13,{Position=UDim2.fromOffset(78,50),Size=UDim2.fromOffset(292,20),TextColor3=muted,TextTruncate=Enum.TextTruncate.AtEnd})
    local function cleanup(reason,destroyGui)
        if closed then return end
        closed=true
        token+=1
        if blur.Parent then blur:Destroy() end
        if destroyGui and gui.Parent then gui:Destroy() end
        if reason=="cancel" and type(options.OnCancel)=="function" then task.defer(options.OnCancel) end
    end
    gui.Destroying:Connect(function() cleanup("cancel",false) end)
    button("×",UDim2.fromOffset(386,19),UDim2.fromOffset(34,34),function() cleanup("cancel",true) end,false)
    local divider=make("Frame",panel,{Position=UDim2.fromOffset(24,86),Size=UDim2.new(1,-48,0,1),BackgroundColor3=Color3.fromRGB(55,57,64),BorderSizePixel=0})
    label(panel,"ACCESS KEY",12,{Position=UDim2.fromOffset(24,105),Size=UDim2.fromOffset(392,18),TextColor3=muted})
    local input=make("TextBox",panel,{Position=UDim2.fromOffset(24,132),Size=UDim2.fromOffset(392,46),BackgroundColor3=Color3.fromRGB(14,15,18),BorderSizePixel=0,Text="",PlaceholderText="Enter your key",PlaceholderColor3=muted,TextColor3=Color3.fromRGB(240,241,244),TextSize=15,Font=Enum.Font.GothamMedium,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,MultiLine=false})
    rounded(input,9)
    local inputEdge=edge(input,Color3.fromRGB(72,75,82),0.12)
    make("UIPadding",input,{PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)})
    input.Focused:Connect(function() tween(inputEdge,0.16,{Color=accent,Transparency=0}) end)
    input.FocusLost:Connect(function() tween(inputEdge,0.16,{Color=Color3.fromRGB(72,75,82),Transparency=0.12}) end)
    local feedback=label(panel,"",13,{Position=UDim2.fromOffset(24,184),Size=UDim2.fromOffset(392,42),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Center,TextColor3=muted})
    local submit
    local function status(copy,color)
        if not closed then feedback.Text=copy; feedback.TextColor3=color or muted end
    end
    local function validate()
        if closed or busy then return end
        local key=input.Text:match("^%s*(.-)%s*$") or ""
        if #key==0 then status("Enter an access key first.",Color3.fromRGB(255,190,105)); return end
        if #key>512 then status("The key is too long.",Color3.fromRGB(255,125,125)); return end
        busy=true
        token+=1
        local attempt=token
        submit.Text="Checking..."
        input.TextEditable=false
        status("Validating your key…")
        task.spawn(function()
            local ok,accepted,message=pcall(options.Validate,key)
            if closed or attempt~=token then return end
            busy=false
            input.TextEditable=true
            submit.Text="Verify key"
            if ok and accepted==true then
                status("Access granted.",Color3.fromRGB(123,225,165))
                input.Text=""
                cleanup("success",true)
                if type(options.OnSuccess)=="function" then task.defer(options.OnSuccess) end
            else
                status(ok and type(message)=="string" and message or "Unable to validate the key.",Color3.fromRGB(255,127,135))
            end
        end)
    end
    submit=button("Verify key",UDim2.fromOffset(24,234),UDim2.fromOffset(392,46),validate,true)
    input.FocusLost:Connect(function(enter) if enter then validate() end end)
    local getKey=options.OnGetKey
    if type(getKey)=="function" then
        button("Get a key",UDim2.fromOffset(24,289),UDim2.fromOffset(392,37),function()
            if busy then return end
            local ok,message=pcall(getKey)
            if not closed then status(ok and type(message)=="string" and message or (ok and "Follow your provider's instructions." or "Key provider unavailable.")) end
        end,false)
    else
        label(panel,options.Footer or "Access is verified by your application.",12,{Position=UDim2.fromOffset(24,291),Size=UDim2.fromOffset(392,33),TextXAlignment=Enum.TextXAlignment.Center,TextWrapped=true,TextColor3=muted})
    end
    task.defer(function()
        if closed then return end
        opening=false
        local size=root.AbsoluteSize
        local target=math.min(1,math.max(0.1,(size.X-24)/440),math.max(0.1,(size.Y-24)/350))
        tween(scale,0.23,{Scale=target})
        tween(root,0.23,{BackgroundTransparency=0.38})
        tween(blur,0.23,{Size=math.clamp(options.BlurSize or 18,0,56)})
    end)
    return {
        Close=function() cleanup("cancel",true) end,
        Destroy=function() cleanup("cancel",true) end,
        IsOpen=function() return not closed end,
    }
end
return KeySystem
