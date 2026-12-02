function Window:SetAutoExecuteOnTeleport(enabled: boolean)
    if self.destroyed then return end
    local session = self.session
    local supported = session and session.queue and type(session.script) == "string" and session.script:find("%S")
    self.autoExecuteOnTeleport = enabled == true and supported and true or false
    if self.teleportToggle then self.teleportToggle.Set(self.autoExecuteOnTeleport, true) end
    if enabled and not supported and not self.applyingSettings then
        local message = not session or type(session.script) ~= "string" or not session.script:find("%S")
        if message then
            message = "Set TeleportScript in CreateWindow to the code that recreates your interface."
        else
            message = "This environment does not provide queue_on_teleport."
        end
        self:Notify({Kind = "Warning", Title = "Auto Execute", Text = message})
    end
    self:QueueSave()
end

function Window:SetAutoRejoin(enabled: boolean)
    if self.destroyed then return end
    self.autoRejoin = enabled == true and self.session and self.session.promptSupported == true or false
    if self.rejoinToggle then self.rejoinToggle.Set(self.autoRejoin, true) end
    if not self.autoRejoin and self.session and self.session.retry then
        task.cancel(self.session.retry)
        self.session.retry = nil
    end
    if enabled and not self.autoRejoin and not self.applyingSettings then
        self:Notify({Kind = "Warning", Title = "Auto Rejoin", Text = "Disconnect detection is unavailable in this environment."})
    end
    if self.autoRejoin then
        task.defer(function()
            if self.destroyed or self.closing or not self.autoRejoin then return end
            local ok, prompt = pcall(function()
                local root = game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui")
                return root and root:FindFirstChild("ErrorPrompt", true)
            end)
            if ok and prompt then self.session.rejoin() end
        end)
    end
    self:QueueSave()
end

function Window:StartSession(options)
    local player = Players.LocalPlayer
    if not player then return end
    local environment = getfenv()
    local environments = {environment, _G}
    if type(environment.getgenv) == "function" then
        local ok, globals = pcall(environment.getgenv)
        if ok and type(globals) == "table" then table.insert(environments, globals) end
    end
    local queue
    for _, globals in ipairs(environments) do
        for _, name in ipairs({"queue_on_teleport", "queueonteleport"}) do
            if type(globals[name]) == "function" then queue = globals[name]; break end
        end
        if not queue and type(globals.syn) == "table" and type(globals.syn.queue_on_teleport) == "function" then
            queue = globals.syn.queue_on_teleport
        end
        if queue then break end
    end
    local service = game:GetService("TeleportService")
    local session = {queue = type(queue) == "function" and queue or nil, script = options.TeleportScript}
    self.session = session
    local function rejoin()
        if not self.autoRejoin or self.destroyed or self.closing or session.retry then return end
        self:Notify({Kind = "Info", Title = "Rejoining", Text = "Disconnected. Attempting to reconnect."})
        session.retry = task.defer(function()
            for attempt = 1, 5 do
                if not self.autoRejoin or self.destroyed or self.closing then break end
                local ok, message = pcall(service.Teleport, service, game.PlaceId, player)
                if not ok then self:Notify({Kind = "Warning", Title = "Rejoin attempt " .. attempt, Text = tostring(message)}) end
                task.wait(math.min(10 * attempt, 30))
            end
            session.retry = nil
            if self.autoRejoin and not self.destroyed and not self.closing then
                self:Notify({Kind = "Warning", Title = "Auto Rejoin", Text = "Reconnect attempts exhausted. Toggle Auto Rejoin to retry."})
            end
        end)
    end
    session.rejoin = rejoin
    local ok, connection = pcall(function()
        return game:GetService("CoreGui").DescendantAdded:Connect(function(child)
            if child.Name == "ErrorPrompt" and child:FindFirstAncestor("RobloxPromptGui") then rejoin() end
        end)
    end)
    session.promptSupported = ok
    if ok then table.insert(self.connections, connection) end
    table.insert(self.connections, player.OnTeleport:Connect(function(state)
        if self.destroyed or self.closing then return end
        if state == Enum.TeleportState.Failed then session.queued = false; return end
        if state ~= Enum.TeleportState.Started or session.queued then return end
        self:FlushSettings()
        if not self.autoExecuteOnTeleport then return end
        local key = "GraphiteTeleport_" .. (options.Id or "CustomScriptUI")
        local payload = string.format(
            "local e = getgenv and getgenv() or _G local k = %q local j = game.JobId if e[k] == j then return end e[k] = j local f, m = loadstring(%q) if not f then e[k] = nil error(m, 0) end local o, r = pcall(f) if not o then e[k] = nil error(r, 0) end",
            key, session.script
        )
        session.queued = true
        local queued, message = pcall(session.queue, payload)
        if not queued then
            session.queued = false
            self:Notify({Kind = "Error", Title = "Auto Execute", Text = tostring(message)})
        end
    end))
    self.gui.Destroying:Once(function()
        if session.retry then task.cancel(session.retry); session.retry = nil end
    end)
end

