NetworkTester = {}
NetworkTester.internal = {}

require("/serviceTest/interfaceTest.lua")

local instanceId
NetworkTester.instructions = {
    line1 = "*Note that running a network test will interupt",
    line2 = "*networking services, it is recommended to close",
    line3 = "*all applications before starting tests",
    buttons = {
        start_test = {
            text = "start test",
            callback = NetworkTester.internal.startTest
        },
        exit = {
            text = "exit",
            callback = NetworkTester.stop
        }
    }
}

function NetworkTester.start(id)
    instanceId = id
    print("started network testing app")
    --display ui for selecting test to run

    --                   Network Test
    --    [ ]api test
    --    [ ]driver test
    --    [ ]service test
    --
    --                Instructions
    --    *Note that running a network test will interupt
    --    *networking services, it is recommended to close
    --    *all applications before starting tests
    --    start test                   exit
end

function NetworkTester.stop()
    print("stopped network testing app")
end

function NetworkTester.internal.startTest()
    
end

function NetworkTester.internal.RunTest(name, testFunction, ...)
    local success, error = pcall(testFunction, ...)

    if success then
        return {
            name = name,
            status = "SUCCESS",
            error = nil,
            details = "Test Passed"
        }
    else
         return {
            name = name,
            status = "FAIL",
            error = error,
            details = "details unknown"
        }
    end
end

return NetworkTester