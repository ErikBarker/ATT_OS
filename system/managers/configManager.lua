ConfigManager = {}

ConfigManager.name = "configManager"

ConfigManager.configs = {}
ConfigManager.configPath = "system/config"

function ConfigManager.load()
    --read all config.json files and store it in configs
    -- store each config in a sub table for example to store
    -- the path file it will store in the configs table
    -- path = {
    --  root = "/",
    --  system = "/system",
    --  .etc
    -- }

    local files = fs.list(ConfigManager.configPath)
    
    for _, file in pairs(files) do
        local configFile = fs.open(ConfigManager.configPath .. "/" .. file, 'r')
        local contentsJson = configFile:readAll()
        configFile:close();
        local success, parsedTable = pcall(textutils.unserializeJSON, contentsJson)
        
        if success then
            local filename = file:match("(.+)%.json$")
            
            ConfigManager.configs[filename] = {}
            
            for key, value in pairs(parsedTable) do

                ConfigManager.configs[filename][key] = value
                
            end
        end
    end
end

function ConfigManager.getValue(key)
    print(key)
    local pos = string.find(key, ".", 1, true)
    if pos then
        local configFile = string.sub(key, 1, pos-1);
        local configKey = string.sub(key, pos+1, #key);
        print(configFile, configKey)
        print(ConfigManager.configs[configFile])
        return ConfigManager.configs[configFile][configKey]
    else
       return  ConfigManager.configs[key]
    end
end

function ConfigManager.setValue(key, value)
    local pos = string.find(key, ".", 1, true)
    if pos then
        local configFile = string.sub(key, 1, pos-1);
        local configKey = string.sub(key, pos+1, #key);
        ConfigManager.configs[configFile][configKey] = value

    else
        -- Logger.message({
        --     log = {
        --         type = "warn",
        --         string = "can not replace config file table"
        --     }
        -- })
    end
end


--- save memory to the specified config file
---@param configName string the name of the config table to save
function ConfigManager.save(configName)
    local files = fs.list(ConfigManager.configPath);

    for _, file in ipairs(files) do
        if file == configName .. ".json" then
            
                
            local _, jsonString = pcall(textutils.serializeJSON, ConfigManager.configs[configName])

            local configFile = fs.open(ConfigManager.configPath .. "/".. file, "w")
  
            configFile.write(jsonString)
            
            configFile.close()
            
            -- Logger.message({
            --     log = {
            --         type = "info",
            --         string = "Config file saved (" .. configName .. ") memory values saved"
            --     }
            -- })
            
            return
        end
    end

    --  Logger.message({
    --         log = {
    --             type = "error",
    --             string = "Config file not found (" .. configName .. ") memory values not saved"
    --         }
    --     })
end

--- saves the memory to all config files
function ConfigManager.saveAll()
    for key, _ in pairs(ConfigManager.configs) do
        ConfigManager.save(key)
    end

    os.exit(1)
end

return ConfigManager