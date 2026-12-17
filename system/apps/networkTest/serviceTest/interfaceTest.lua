NetworkTester.internal.interfaceTest = {}
NetworkTester.internal.interfaceTest.helper = {}

NetworkTester.internal.interfaceTest.testResults = {}
NetworkTester.internal.interfaceTest.testResults.discovery = {}
NetworkTester.internal.interfaceTest.testResults.retreaval = {}
NetworkTester.internal.interfaceTest.testResults.enabale = {}
NetworkTester.internal.interfaceTest.testResults.disable = {}
NetworkTester.internal.interfaceTest.testResults.multiEnable = {}
NetworkTester.internal.interfaceTest.testResults.multiDisable = {}
NetworkTester.internal.interfaceTest.testResults.isolation = {}
NetworkTester.internal.interfaceTest.testResults.enabledFiltering = {}

--!IMPORTAINT use pcall to ensure error catching (use NetworkTester.internal.runTest)
--TODO finish all test functions
function NetworkTester.internal.interfaceTest.runTest()
    NetworkTester.instructions = {
        line1 = "Starting Interface Test",
        line2 = "-----------------------",
        line3 = "Registering Enable Test",
        buttons = {
            stop_test = {
                text = "stop test",
                callback = NetworkTester.internal.interfaceTest.stopTest
            },
            exit = nil
        }
    }
    sleep(1)
    --event trigger (peripheral) enable test
    eventManager.register("peripheral", 
                    NetworkTester.internal.interfaceTest.enableEVENTFUNCTION,
                    1, true)
    --disovery test
    NetworkTester.internal.RunTest("discovery", NetworkTester.internal.interfaceTest.discovery)
    --retreaval test
    NetworkTester.internal.RunTest("retreaval", NetworkTester.internal.interfaceTest.retreaval)
    --enable disabled interface
    NetworkTester.internal.RunTest("enabledisable", NetworkTester.internal.interfaceTest.enabledisable, interfaceName)
    --multiDisable test
    NetworkTester.internal.RunTest("multiDisable", NetworkTester.internal.interfaceTest.multiDisable, sidea, sideb)
    --multiEnable test
    NetworkTester.internal.RunTest("multiEnable", NetworkTester.internal.interfaceTest.multiEnable, sidea, sideb)
    --enabledFiltering test
end

function NetworkTester.internal.interfaceTest.stopTest()
    
end

function NetworkTester.internal.interfaceTest.discovery()
    --ask user to remove all modems
    if NetworkTester.internal.interfaceTest.helper.getInterfaceCount() > 0 then
        NetworkTester.instructions = {
            line1 = "please remove all modems"
        }

        while NetworkTester.internal.interfaceTest.helper.getInterfaceCount() > 0 do
            --wait for peripheral_detach event --todo schedular
            --scan for interfaces (should be 0)
        end
    end
    
    --ask user to add one modem
    NetworkTester.instructions = {
        line1 = "please add ONE modem"
    }
    
    
    --wait for peripheral event --todo schedular
    --scan for interfaces (should be 1)
    if NetworkTester.internal.interfaceTest.helper.getInterfaceCount() ~= 1 then
        NetworkTester.internal.interfaceTest.testResults.discovery["interfaceCreation"] = {
            name = "interface Creation",
            status = "FAILED",
            error = "invalid amount",
            details = "expected 1 interface got " .. NetworkTester.internal.interfaceTest.helper.getInterfaceCount()
        }
    end
    if NetworkTester.internal.interfaceTest.helper.getInterfaceCount() ~= #Network.interface.getInterfaces() then
        NetworkTester.internal.interfaceTest.testResults.discovery["getInterfaces"] = {
            name = "getInterfaces function",
            status = "FAILED",
            error = "invalid amount",
            details = "expected same amount of interfaces got " .. NetworkTester.internal.interfaceTest.helper.getInterfaceCount() .. " vs " .. #Network.interface.getInterfaces()
        }
    end
    --check interface structure
    --  -driver
    --  -enabled
    --  -channels
    --  -wireless
    local _, interface = next(Network.interface.getInterfaces())
    if type(interface.driver) ~= "table" then
        NetworkTester.internal.interfaceTest.testResults.discovery["interfaceDriver"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected table got " .. type(interface.driver)
        }
    end
    if type(interface.enabled) ~= "boolean" then
        NetworkTester.internal.interfaceTest.testResults.discovery["interfaceEnabled"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected boolean got " .. type(interface.enabled)
        }
    end
    if type(interface.channels) ~= "table" then
        NetworkTester.internal.interfaceTest.testResults.discovery["interfaceChannels"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected table got " .. type(interface.channels)
        }
    end
    if type(interface.wireless) ~= "boolean" then
        NetworkTester.internal.interfaceTest.testResults.discovery["interfaceWireless"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected boolean got " .. type(interface.wireless)
        }
    end

    --ask user to add second modem
    NetworkTester.instructions = {
        line1 = "please add another modem"
    }
    
    --wait for peripheral event --todo schedular
    --scan for interfaces (should be 2)
    if NetworkTester.internal.interfaceTest.helper.getInterfaceCount() ~= 2 then
        NetworkTester.internal.interfaceTest.testResults.discovery["secondInterfaceCreation"] = {
            name = "interface Creation",
            status = "FAILED",
            error = "invalid amount",
            details = "expected 2 interface got " .. NetworkTester.internal.interfaceTest.helper.getInterfaceCount()
        }
    end
    if NetworkTester.internal.interfaceTest.helper.getInterfaceCount() ~= #Network.interface.getInterfaces() then
        NetworkTester.internal.interfaceTest.testResults.discovery["secondIetInterfaces"] = {
            name = "getInterfaces function",
            status = "FAILED",
            error = "invalid amount",
            details = "expected same amount of interfaces got " .. NetworkTester.internal.interfaceTest.helper.getInterfaceCount() .. " vs " .. #Network.interface.getInterfaces()
        }
    end

    -- check 2nd interface structure
    _, interface = next(Network.interface.getInterfaces())
    if type(interface.driver) ~= "table" then
        NetworkTester.internal.interfaceTest.testResults.discovery["secondInterfaceDriver"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected table got " .. type(interface.driver)
        }
    end
    if type(interface.enabled) ~= "boolean" then
        NetworkTester.internal.interfaceTest.testResults.discovery["secondInterfaceEnabled"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected boolean got " .. type(interface.enabled)
        }
    end
    if type(interface.channels) ~= "table" then
        NetworkTester.internal.interfaceTest.testResults.discovery["secondInterfaceChannels"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected table got " .. type(interface.channels)
        }
    end
    if type(interface.wireless) ~= "boolean" then
        NetworkTester.internal.interfaceTest.testResults.discovery["secondInterfaceWireless"] = {
            name = "interface Driver",
            status = "FAILED",
            error = "wrong type",
            details = "expected boolean got " .. type(interface.wireless)
        }
    end
    --end discovery test
end

function NetworkTester.internal.interfaceTest.retreaval()
    --scan for specific interface by name (test both)
    local interfacecount = 1
    for interfaceName, interface in pairs(Network.interfaces) do
        local interfaceret = Network.interface.getInterface(interfaceName)
        
        if not interfaceret then
            NetworkTester.internal.interfaceTest.testResults.retreaval[interfacecount] = {
            name = "retreaval test",
            status = "FAILED",
            error = "nil error",
            details = "did not get expected interface"
        }
        else
            NetworkTester.internal.interfaceTest.testResults.retreaval[interfacecount] = {
            name = "retreaval test",
            status = "SUCCESS",
            error = "",
            details = ""
        }
        end
        interfacecount = interfacecount + 1
    end
end

function NetworkTester.internal.interfaceTest.enableEVENTFUNCTION(eventData)
    NetworkTester.internal.interfaceTest.testResults.enabale["enable"] = NetworkTester.internal.RunTest("enable",NetworkTester.internal.interfaceTest.enabledisable, eventData[2])
end

function NetworkTester.internal.interfaceTest.enabledisable(side)
    local interface = Network.interface.getInterface(side)
    
    NetworkTester.instructions = {
        line3 = "modem detected"
    }
    --check if interface starts enabled (isenabled function)
    if not Network.interface.isenabled(side) then
        NetworkTester.internal.interfaceTest.testResults.enabale["startsenabled"] = {
            name = "starts enabled",
            status = "FAILED",
            error = "wrong state",
            details = "expected true got " .. Network.interface.isenabled(side)
        }
    end
    --disable interface
    Network.interface.disable(side)
    --check interface status 
    --check modem status
    if not NetworkTester.internal.interfaceTest.helper.synced(interface) then
         NetworkTester.internal.interfaceTest.testResults.enabale["disableync"] = {
            name = "disable sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be disabled"
        }
    end
    --enable interface
    Network.interface.enable(side)
    --check interface status
    --check modem status
        if not NetworkTester.internal.interfaceTest.helper.synced(interface) then
         NetworkTester.internal.interfaceTest.testResults.enabale["enablesync"] = {
            name = "disabled sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be enable"
        }
    end
    --end test
end

function NetworkTester.internal.interfaceTest.multiEnable(sidea, sideb)
    
    --ensure both interfaces are disabled
    if Network.interface.isenabled(sidea) then
        Network.interface.disable(sidea)
    end
    
    if Network.interface.isenabled(sideb) then
        Network.interface.disable(sideb)
    end
    --check interfaces with modems states
    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sidea)) then
       NetworkTester.internal.interfaceTest.testResults.multiEnable["sideadisablesync"] = {
            name = "disabled sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be disabled"
        }
    end

    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sideb)) then
       NetworkTester.internal.interfaceTest.testResults.multiEnable["sidebdisablesync"] = {
            name = "disabled sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be disabled"
        }
    end
    --enable first interface
    Network.interface.enable(sidea)
    --check first interface and modem (enabled)
    if not Network.interface.isenabled(sidea) then
        NetworkTester.internal.interfaceTest.testResults.multiEnable["sideafinalstate"] = {
            name = "side a enabled",
            status = "FAILED",
            error = "wrong value",
            details = "expected interface to be enabled got: " .. Network.interface.isenabled(sidea)
        }
    end
    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sidea)) then
       NetworkTester.internal.interfaceTest.testResults.multiEnable["sideaenablesync"] = {
            name = "disabled sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be enabled"
        }
    end
    --check second interface and modem (disabled)
    if not Network.interface.isenabled(sideb) then
        NetworkTester.internal.interfaceTest.testResults.multiEnable["sidebfinalstate"] = {
            name = "side b disabled",
            status = "FAILED",
            error = "wrong value",
            details = "expected interface to be disabled got: " .. Network.interface.isenabled(sideb)
        }
    end
    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sideb)) then
       NetworkTester.internal.interfaceTest.testResults.multiEnable["sidebenablesync"] = {
            name = "disabled sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be disabled"
        }
    end
    --end test
end

function NetworkTester.internal.interfaceTest.multiDisable(sidea, sideb)
    --ensure both interfaces are enabled
    if not Network.interface.isenabled(sidea) then
        Network.interface.enable(sidea)
    end
    
    if not Network.interface.isenabled(sideb) then
        Network.interface.enable(sideb)
    end
    --check interfaces with modems states
    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sidea)) then
       NetworkTester.internal.interfaceTest.testResults.multiDisable["sideaenablesync"] = {
            name = "enable sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be disabled"
        }
    end

    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sideb)) then
       NetworkTester.internal.interfaceTest.testResults.multiDisable["sidebenablesync"] = {
            name = "enable sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be disabled"
        }
    end
    --enable first interface
    Network.interface.disable(sidea)
    --check first interface and modem (disabled)
    if Network.interface.isenabled(sidea) then
        NetworkTester.internal.interfaceTest.testResults.multiDisable["sideafinalstate"] = {
            name = "side a disabled",
            status = "FAILED",
            error = "wrong value",
            details = "expected interface to be disabled got: " .. Network.interface.isenabled(sidea)
        }
    end
    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sidea)) then
       NetworkTester.internal.interfaceTest.testResults.multiDisable["sideaenablesync"] = {
            name = "disabled sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be disabled"
        }
    end
    --check second interface and modem (enabled)
    if not Network.interface.isenabled(sideb) then
        NetworkTester.internal.interfaceTest.testResults.multiDisable["sidebfinalstate"] = {
            name = "side b enabled",
            status = "FAILED",
            error = "wrong value",
            details = "expected interface to be enabled got: " .. Network.interface.isenabled(sideb)
        }
    end
    if not NetworkTester.internal.interfaceTest.helper.synced(Network.interface.getInterface(sideb)) then
       NetworkTester.internal.interfaceTest.testResults.multiDisable["sidebenablesync"] = {
            name = "disabled sync",
            status = "FAILED",
            error = "state missmatch",
            details = "expected both modem and interface to be enabled"
        }
    end
    --end test
end



function NetworkTester.internal.interfaceTest.enabledFiltering()
    --ask user to add 3rd modem
    --enable first and third interfaces disable second interface
    --check interface and modem states
    --retrieve filterd list of interfaces
    --end test
end

function NetworkTester.internal.interfaceTest.helper.synced(interface)

    for _, channel in pairs(interface.channels) do
        local sendChannel = interface.driver:isOpen(channel.sendid) 
        local replyChannel = interface.driver:isOpen(channel.replyid)

        if sendChannel ~= channel.open then
            return false
        end

        if replyChannel ~= channel.open then
            return false
        end

        if sendChannel ~= interface.enabled then
            return false
        end

        if replyChannel ~= interface.enabled then
            return false
        end
    end

    return true
end

function NetworkTester.internal.interfaceTest.helper.getInterfaceCount()
    local count = 0
    for channelName, channel in pairs(Network.interfaces) do
         count = count + 1
    end

    return count
end

return NetworkTester.internal.interfaceTest