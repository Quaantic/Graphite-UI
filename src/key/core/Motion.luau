local MotionRunService = game:GetService("RunService")
local runningTweens = {}
local motionConnection
local function interpolate(from, goal, alpha)
    local kind = typeof(from)
    if kind == "number" then
        return from + (goal - from) * alpha
    end
    if kind == "Color3" or kind == "Vector2" or kind == "UDim2" or kind == "Vector3" then
        return from:Lerp(goal, alpha)
    end
    return alpha >= 1 and goal or from
end
local function retire(channel, cancelled, callbacks)
    local batch = channel.batch
    batch.remaining -= 1
    if cancelled then
        batch.cancelled = true
    end
    if batch.remaining == 0 and not batch.cancelled and batch.finished then
        table.insert(callbacks, batch.finished)
    end
end
local function startMotion()
    if motionConnection then
        return
    end
    motionConnection = MotionRunService.Heartbeat:Connect(function(dt)
        local callbacks = {}
        for target, channels in pairs(runningTweens) do
            for key, channel in pairs(channels) do
                if not target.Parent then
                    channels[key] = nil
                    retire(channel, true, callbacks)
                else
                    channel.elapsed += dt
                    local alpha = channel.style.animations == false and 1
                        or math.clamp(channel.elapsed / channel.duration, 0, 1)
                    local eased = TweenService:GetValue(alpha, channel.easing, channel.direction)
                    local ok = pcall(function()
                        (target :: any)[key] = alpha >= 1 and channel.goal
                            or interpolate(channel.from, channel.goal, eased)
                    end)
                    if channels[key] == channel and (not ok or alpha >= 1) then
                        channels[key] = nil
                        retire(channel, not ok, callbacks)
                    end
                end
            end
            if next(channels) == nil then
                runningTweens[target] = nil
            end
        end
        if next(runningTweens) == nil and motionConnection then
            motionConnection:Disconnect()
            motionConnection = nil
        end
        for _, callback in ipairs(callbacks) do
            callback()
        end
    end)
end
local function animate(
    target: Instance,
    duration: number,
    properties: Properties,
    easing: Enum.EasingStyle?,
    finished: (() -> ())?,
    direction: Enum.EasingDirection?
)
    if not target.Parent then
        return
    end
    local style = styleFor(target)
    local channels = runningTweens[target]
    if not channels then
        channels = {}
        runningTweens[target] = channels
    end
    local callbacks = {}
    for key in pairs(properties) do
        local old = channels[key]
        if old then
            channels[key] = nil
            retire(old, true, callbacks)
        end
    end
    if style.animations == false or duration <= 0 then
        for key, value in pairs(properties) do
            (target :: any)[key] = value
        end
        if next(channels) == nil then
            runningTweens[target] = nil
        end
        if finished then
            finished()
        end
        return
    end
    local batch = { remaining = 0, cancelled = false, finished = finished }
    for key, goal in pairs(properties) do
        local from = (target :: any)[key]
        if from ~= goal then
            batch.remaining += 1
            channels[key] = {
                from = from,
                goal = goal,
                elapsed = 0,
                duration = math.max(0.001, duration / (style.animationSpeed or 1)),
                easing = easing or Enum.EasingStyle.Cubic,
                direction = direction or Enum.EasingDirection.Out,
                style = style,
                batch = batch,
            }
        end
    end
    if batch.remaining == 0 then
        if next(channels) == nil then
            runningTweens[target] = nil
        end
        if finished then
            finished()
        end
    else
        startMotion()
    end
end

