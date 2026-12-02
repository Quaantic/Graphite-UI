local HttpService = game:GetService("HttpService")

local function configName(value: string): string
    local clean = value:gsub("[^%w_%-]", "_"):sub(1, 80)
    return clean ~= "" and clean or "Graphite"
end

local function fileSettingsStorage()
    local environment = getfenv()
    local read, write = environment.readfile, environment.writefile
    local make, exists = environment.makefolder, environment.isfolder
    if type(read) ~= "function" or type(write) ~= "function" or type(make) ~= "function" or type(exists) ~= "function" then return nil end
    return {
        Read = read,
        Write = function(path: string, content: string)
            local folder = ""
            for part in path:match("^(.*)/[^/]+$"):gmatch("[^/]+") do
                folder = folder == "" and part or folder .. "/" .. part
                if not exists(folder) then make(folder) end
            end
            write(path, content)
        end,
    }
end

local function configLabel(value)
    if type(value) ~= "string" then return nil end
    local name = value:match("^%s*(.-)%s*$")
    local length = utf8.len(name)
    if not length or length == 0 or length > 48 or name:find("%c") then return nil end
    return name, string.lower(name)
end

local function makeSettingsStore(options, player)
    if options.SaveSettings == false or not player then return nil end
    local storage = options.SettingsStorage or fileSettingsStorage()
    if not storage then return nil end
    local root = configName(options.SettingsFolder or "GraphiteUI")
    local identifier = configName(options.SettingsId or options.Id or "Default")
    local account = root .. "/Accounts/" .. configName(player.Name) .. "_" .. tostring(player.UserId) .. "/"
    local shared = root .. "/Shared/"
    local function read(path, maximumBytes)
        local ok, copy = pcall(storage.Read, path)
        if not ok or type(copy) ~= "string" then return nil end
        if #copy <= (maximumBytes or 262144) then
            local decoded, data = pcall(HttpService.JSONDecode, HttpService, copy)
            if decoded and type(data) == "table" and data.version == 1 then return data, copy end
        end
        return nil, nil, true
    end
    local function write(path, data, maximumBytes)
        local encoded, copy = pcall(HttpService.JSONEncode, HttpService, data)
        if not encoded or #copy > (maximumBytes or 262144) then return false end
        local ok, result = pcall(storage.Write, path, copy)
        return ok and result ~= false
    end
    local function replace(path, data, maximumBytes)
        local _, previous = read(path, maximumBytes)
        if previous then pcall(storage.Write, path .. ".bak", previous) end
        return write(path, data, maximumBytes)
    end
    local function scopedFolder(scope)
        return scope == "For all accounts" and shared or account
    end
    local function profile(scope)
        return scopedFolder(scope) .. identifier .. ".json"
    end
    local catalogLimit = 2097152
    local function readCatalog(mode, kind)
        local path = scopedFolder(mode) .. (kind == "Themes" and "Themes/" or "Configs/") .. identifier .. ".json"
        local primary, _, corrupt = read(path, catalogLimit)
        if primary and type(primary.entries) == "table" then return primary, path end
        local backup, _, backupCorrupt = read(path .. ".bak", catalogLimit)
        if backup and type(backup.entries) == "table" then return backup, path end
        if corrupt or backupCorrupt or primary or backup then return nil, path end
        return {version = 1, entries = {}}, path
    end
    local autoloadPath = account .. "Autoload/" .. identifier .. ".json"
    local function readAutoload()
        local primary = read(autoloadPath)
        local backup = not primary and read(autoloadPath .. ".bak")
        local data = primary or backup
        if data and type(data.names) == "table" then return data end
        return {version = 1, names = {}}
    end
    local function loadConfig(mode, name, kind)
        local _, key = configLabel(name)
        if not key then return nil end
        local catalog = readCatalog(mode, kind)
        local entry = catalog and catalog.entries[key]
        if type(entry) == "table" and type(entry.profile) == "table" and entry.profile.version == 1 then
            return entry.profile, configLabel(entry.name)
        end
        return nil
    end
    local function listConfigs(mode, kind)
        local catalog = readCatalog(mode, kind)
        if not catalog then return nil end
        local names = {}
        for _, entry in pairs(catalog.entries) do
            local name = type(entry) == "table" and configLabel(entry.name)
            if name then table.insert(names, name) end
        end
        table.sort(names, function(left, right) return string.lower(left) < string.lower(right) end)
        return names
    end
    local function saveConfig(mode, rawName, data, overwrite, kind)
        local name, key = configLabel(rawName)
        if not name then return nil, "Enter a config name up to 48 characters." end
        local catalog, path = readCatalog(mode, kind)
        if not catalog then return nil, "Could not read the config list." end
        local current = catalog.entries[key]
        if current and not overwrite then return nil, "A config with that name already exists." end
        if overwrite and not current then return nil, "That config no longer exists." end
        if current then name = configLabel(current.name) or name end
        catalog.entries[key] = {name = name, profile = data}
        if not replace(path, catalog, catalogLimit) then return nil, "Could not write the config." end
        return name
    end
    local scopePath = account .. "Scope/" .. identifier .. ".json"
    local scope = read(scopePath)
    return {
        Scope = scope and scope.mode == "For all accounts" and "For all accounts" or "Per account",
        Load = function(mode)
            local path = profile(mode)
            return read(path) or read(path .. ".bak")
        end,
        Save = function(mode, data) return replace(profile(mode), data) end,
        SaveScope = function(mode)
            return write(scopePath, {version = 1, mode = mode})
        end,
        ListConfigs = listConfigs,
        LoadConfig = loadConfig,
        SaveConfig = saveConfig,
        ListThemes = function(mode) return listConfigs(mode, "Themes") end,
        LoadTheme = function(mode, name) return loadConfig(mode, name, "Themes") end,
        SaveTheme = function(mode, name, profile, overwrite) return saveConfig(mode, name, profile, overwrite, "Themes") end,
        GetAutoload = function(mode)
            return configLabel(readAutoload().names[mode])
        end,
        SetAutoload = function(mode, name)
            local canonical
            if name ~= nil then
                local data
                data, canonical = loadConfig(mode, name)
                if not data or not canonical then return false end
            end
            local record = readAutoload()
            record.names[mode] = canonical
            return replace(autoloadPath, record)
        end,
    }
end

local function configNumber(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function configVector(value)
    if type(value) == "table" and configNumber(value[1]) and configNumber(value[2]) then return Vector2.new(value[1], value[2]) end
    return nil
end

local function configColor(value)
    if type(value) ~= "table" or not configNumber(value[1]) or not configNumber(value[2]) or not configNumber(value[3]) then return nil end
    return Color3.new(math.clamp(value[1], 0, 1), math.clamp(value[2], 0, 1), math.clamp(value[3], 0, 1))
end

local function packColor(value)
    return value and {value.R, value.G, value.B} or nil
end

local function packVector(value)
    return value and {value.X, value.Y} or nil
end

local function trackConfig(owner, options, handle, kind)
    local key = options and options.SaveKey
    if not owner.settingsStore or type(key) ~= "string" or key == "" or #key > 100 or owner.savedControls[key] then return end
    local function read()
        local value = handle.Get()
        return kind == "Color3" and packColor(value) or value
    end
    local default = read()
    local function apply(value)
        if kind == "Color3" then
            handle.Set(configColor(value) or configColor(default), false)
        else
            handle.Set(type(value) == kind and value or default, false)
        end
    end
    owner.savedControls[key] = {Read = read, Apply = apply}
    if owner.loadedValues[key] ~= nil then
        task.defer(function()
            if not owner.destroyed and owner.loadedValues[key] ~= nil then apply(owner.loadedValues[key]) end
        end)
    end
end

