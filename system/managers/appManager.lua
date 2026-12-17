AppManager = {}

AppManager.apps = {}

function AppManager.registerApp( appFolder )
    -- body

    --check for app config file
    -- validate config json
    -- get startup object
    --   startup requirements
    --   - name
    --   - id
    --   - version
    --   - entry
    --   - author
    --   - description
    --   - catigory
    --
    
    

    --load config file into AppManager.apps
    local configFile = fs.open(ConfigManager.getValue("paths.apps") .. '/'.. appFolder .. "/config.json", 'r')
    local contentsJson = configFile:readAll()
    configFile:close();
    local success, parsedTable = pcall(textutils.unserializeJSON, contentsJson)
    local appid;

    if success then
        appid = parsedTable["startup"]["id"]
        local appname = parsedTable["startup"]["name"]

        if AppManager.apps[appid] then
           return Logger.message({
                status = "error",
                    log = {
                        type = "error",
                        string = "appid allready registered: \n" .. appid .. "\ncould not register app: " .. appname
                    },
                    reason = "error with config file"
            }) 
        end
        
        AppManager.apps[appid] = {
            running = false,
            dependencies = "missing",
            permissions = "unathorized",
            nextinstance = 1,
            instances = {},
            background = false,
            startup = false,
            single = true
        }
        AppManager.apps[appid]["folder"] = appFolder
        AppManager.apps[appid]["config"] = {}
        
        for key, value in pairs(parsedTable) do

            AppManager.apps[appid]["config"][key] = value
            
        end

        local entryPoint = AppManager.apps[appid]["config"]["startup"].entry
        local entryfile = ConfigManager.getValue("paths.apps") .. '/' .. AppManager.apps[appid]["folder"] .. '/' .. entryPoint

        local app = loadfile(entryfile)()

        AppManager.apps[appid].application = app

    else
       return Logger.message({
        status = "error",
            log = {
                type = "error",
                string = "error with config file: \n" .. appFolder .. "/config.json\ncould not parse to table"
            },
            reason = "error with config file"
       }) 
    end

    -- get dependencies object
    --   check for dependencies

    for _, value in ipairs(AppManager.apps[appid]["config"]["dependencies"].services) do
        if not ServiceManager.verifyService(value) then
            AppManager.apps[appid].dependencies = "missing"

            return Logger.message({
                status = "error",
                log = {
                    type = "error",
                    string = "unable to find required service depency:\n".. value
                },
                reason = "service missing"
            })
        end
    end
    AppManager.apps[appid].dependencies = "okay"

    for _, value in ipairs(AppManager.apps[appid]["config"]["dependencies"].libraries) do
        --TODO check for library dependencies
    end
    AppManager.apps[appid].permissions = "authorized"

    -- get permissions object
    --   verify permissions
    -- TODO ^

    -- get runtime object
    --    runtime requirements
    --     - autostart
    --     - runinbackground
    --     - singleinstance

    AppManager.apps[appid].startup = AppManager.apps[appid]["config"]["runtime"].autostart
    AppManager.apps[appid].background = AppManager.apps[appid]["config"]["runtime"].runinbackground
    AppManager.apps[appid].single = AppManager.apps[appid]["config"]["runtime"].singleinstance

    print(AppManager.apps[appid].startup)
    if AppManager.apps[appid].startup then
        AppManager.startApp(appid)
    end

end

function AppManager.registerAllApps()
    local apps = fs.list(ConfigManager.getValue("paths.apps"))
    for index, app in ipairs(apps) do
        AppManager.registerApp(app)
    end
end

function AppManager.startApp(appId)

    local app = AppManager.apps[appId]

    if not app then
        return Logger.message({
                status = "error",
                log = {
                    type = "error",
                    string = "unable to find app with id:\n".. appId
                },
                reason = "app does not exist"
            })
    end
    
    if app.dependencies ~= "okay" then
        return Logger.message({
                status = "error",
                log = {
                    type = "error",
                    string = "missing dependencies for app ".. appId
                },
                reason = "missing dependencies"
            })
    end

    if app.permissions ~= "authorized" then
        return Logger.message({
                status = "error",
                log = {
                    type = "error",
                    string = "invalid permisions for app" .. appId
                },
                reason = "unauthorized"
            })
    end

    if app.single then
        if #app.instances > 0 then
            return Logger.message({
                status = "warn",
                log = {
                    type = "warn",
                    string = "app (" .. appId .. ") is a single instance app, and a instance is allready running"
                },
                reason = "app allready running"
            })
        end
    end

    local application = app.application


    local instance = {
        id = app.nextinstance,
        status = "stopped",
        coroutine = coroutine.create( function(id)
            application.start(id)
        end)
    }
    app.nextinstance = app.nextinstance + 1

    table.insert(app.instances, instance)
    instance.status = "ready"
    app.running = true
    
    --todo replace starting app with schedular
    
    local success, error = coroutine.resume( instance.coroutine, instance.id )
    

end

function AppManager.stopApp(appId, instanceId)
    local app = AppManager.apps[appId]

    if not app then
        return Logger.message({
                status = "error",
                log = {
                    type = "error",
                    string = "unable to find app with id:\n".. appId
                },
                reason = "app does not exist"
            })
    end

    if #app.instances == 0 then
            return Logger.message({
                status = "warn",
                log = {
                    type = "warn",
                    string = "app (" .. appId .. ") hass no instances running"
                },
                reason = "app allready stopped"
            })
        end

    if instanceId then
        if not app.instances[instanceId] then
            return Logger.message({
                    status = "error",
                    log = {
                        type = "error",
                        string = "unable to find instance with id:\n".. instanceId .. "\n for app: " .. appId
                    },
                    reason = "instance does not exist"
                })
            end

        eventManager.dispatch({
                [1] = "app_stop",
                [2] = appId,
                [3] = instanceId
            })
    else
        for index, instance in ipairs(app.instances) do
            
            eventManager.dispatch({
                [1] = "app_stop",
                [2] = appId,
                [3] = instance.id
            })
        end

    end
end

function AppManager.getApps()
    return nil
end

function AppManager.getRunningApps()
    return nil
end


return AppManager