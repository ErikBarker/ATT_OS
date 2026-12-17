DriverManager = {}

DriverManager.drivers = {}
DriverManager.devices = {}

--- registers the given driver to the drivers table
---@param driver table
function DriverManager.register(driver)
    print("Registered Driver: " .. driver.name)
    table.insert(DriverManager.drivers, driver);
end

--- register all the drivers that are listed in the driver config
function DriverManager.registerAll()
    local enabledDrivers = Kernal.Managers.configManager.getValue("drivers.enabled")

    for _, driver in ipairs(enabledDrivers) do
        local path = "system/drivers/" .. driver .. ".lua"
        DriverManager.register(dofile(path))
    end

end

--- loads all connected peripherals and assings the 
--- correct driver to the peripheral if one exist
--- else gives it the generic driver
function DriverManager.load()
    local sides = peripheral.getNames()

    for _, side in ipairs(sides) do
        for _, driver in ipairs(DriverManager.drivers) do
            if driver.supports(side) then
                DriverManager.devices[side] = driver.load(side)
                print("Loaded "..driver.name.." driver on " ..side)
                break
            end
        end
    end

    Kernal.Managers.eventManager.register("peripheral", DriverManager.deviceAttached)
    Kernal.Managers.eventManager.register("peripheral_detach", DriverManager.deviceDettached)
end

function DriverManager.get(side)
   return DriverManager.devices[side] 
end

function DriverManager.getByType(type)

    for _, device in pairs(DriverManager.devices) do
        if device.type == type then
            return device
        end
    end
end

function DriverManager.getAllByType(type)

    local peripherals = {}

    for _, device in pairs(DriverManager.devices) do
        if device.type == type then
            table.insert(peripherals, device)
        end
    end

    return peripherals
end

function DriverManager.exists(side)
    return not DriverManager.devices[side] == nil
end

function DriverManager.existsType(type)
    for _, device in pairs(DriverManager.devices) do
        if device.type == type then
            return true
        end
    end

    return false
end

function DriverManager.deviceAttached(eventData) 
    print(eventData[1],eventData[2])
    local side = eventData[2]

    for _, driver in ipairs(DriverManager.drivers) do
        if driver.supports(side) then
            DriverManager.devices[side] = driver.load(side)
            print("Loaded "..driver.name.." driver on " ..side)
            break
        end
    end
end

function DriverManager.deviceDettached(eventData) 
     print(eventData[1],eventData[2])

    local side = eventData[2]

    if DriverManager.devices[side] then
        print("Removed device on " ..side)
        DriverManager.devices[side] = nil
    end
end

return DriverManager;