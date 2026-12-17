ServiceManager = {}

ServiceManager.services = {}

--- registers the service to the serviceManager with the name as the key
---@param service table the service to add
function ServiceManager.register(service)
    ServiceManager.services[service.name] = service;
end

--- register all the services that are listed in the service startup config
function ServiceManager.registerAll()
    local startup = Kernal.Managers.configManager.getValue("services.startup")

    for _, service in ipairs(startup) do
        local path = "system/services/" .. service .. "Service.lua"
        ServiceManager.register(dofile(path))
    end

end

--- starts all the registered services
function ServiceManager.startAll(managers, logger)

    if ServiceManager.services["logger"] then
        local service = ServiceManager.services["logger"]

        print("logger", service)

        service.start(managers, logger)
        sleep(1)
    end

    for name, service in pairs(ServiceManager.services) do

        print(name, service)

        service.start(managers, logger)
        sleep(1)
    end
end

--- stops all the registered services
function ServiceManager.stopAll()
    for key, service in pairs(ServiceManager.services) do
        service.stop()
    end
end

--- gets the services via the name
---@param serviceName table
function ServiceManager.get(serviceName)
    return ServiceManager.services[serviceName]
end

function ServiceManager.verifyService(serviceName)
    return type(ServiceManager.services[serviceName]) == "table"
end

return ServiceManager