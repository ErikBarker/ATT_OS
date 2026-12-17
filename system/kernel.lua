Kernal = {}

Kernal.Managers = {}

Kernal.Managers["configManager"] = dofile("system/managers/configManager.lua")
Kernal.Managers["driverManager"] = dofile("system/managers/driverManager.lua");
Kernal.Managers["eventManager"] = dofile("system/managers/eventManager.lua");
Kernal.Managers["serviceManager"] = dofile("system/managers/serviceManager.lua");
Kernal.Managers["commandManager"] = dofile("system/managers/commandManager.lua");
Kernal.Managers["windowManager"] = dofile("system/managers/windowManager.lua");
Kernal.Managers["appManager"] = dofile("system/managers/appManager.lua");

function Kernal.boot()
    print("Booting...")
    -- Load configurations
    Kernal.Managers.configManager.load()
    os.setComputerLabel(Kernal.Managers.configManager.getValue("system.deviceName"))
    Kernal.Managers.configManager.setValue("system.deviceId", os.getComputerID())
    -- Load drivers
    if Kernal.Managers.configManager.getValue("boot.drivers") then
        Kernal.Managers.driverManager.registerAll()
        Kernal.Managers.driverManager.load();
        for side, device in pairs(Kernal.Managers.driverManager.devices) do
            print(side, device.type)
        end
    end

    -- Load commands
    Kernal.Managers.commandManager.registerAll()

   

    -- Start services
    if Kernal.Managers.configManager.getValue("boot.services") then
        Kernal.Managers.serviceManager.registerAll()
        Kernal.Managers.serviceManager.startAll(Kernal.Managers, dofile("system/services/loggerService.lua"));
    end
        
    
    Kernal.Managers.appManager.registerAllApps()
    
    Kernal.run()
end

function Kernal.run()
    while true do
        local eventdata = {os.pullEvent()}

        Kernal.Managers.eventManager.dispatch(eventdata)
    end
end

function Kernal.shutdown()
    print("Shutting down...")
    os.shutdown();
end

return Kernal