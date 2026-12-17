local Driver = {}

Driver.name = "Redstone Relay"

function Driver.supports(side)
    return peripheral.hasType(side, "redstone_relay")
end

function Driver.load(side)
    local device = {
        side = side,
        type = peripheral.getType(side),
        object = peripheral.wrap(side)
    }

    function device:setOutput(side, on)
        return self.object.setOutput(side, on)
    end

    function device:getOutput(side)	
        return self.object.getOutput(side)	
    end

    function device:getInput(side)
        return self.object.getInput(side)
    end

    function device:setAnalogOutput(side, value)
        return self.object.setAnalogOutput(side, value)
    end

    function device:setAnalogueOutput(side, value)
        return self.object.setAnalogueOutput(side, value)
    end

    function device:getAnalogOutput(side)
        return self.object.getAnalogOutput(side)
    end

    function device:getAnalogInput(side)
        return self.object.getAnalogInput(side)
    end
    
    function device:getAnalogueOutput(side)
        return self.object.getAnalogueOutput(side)
    end
    
    function device:getAnalogueInput(side)
        return self.object.getAnalogueInput(side)
    end

    function device:setBundledOutput(side, output)
        return self.object.setBundledOutput(side, output)
    end

    function device:getBundledOutput(side)
        return self.object.getBundledOutput(side)
    end

    function device:getBundledInput(side)
        return self.object.getBundledInput(side)
    end

    function device:testBundledInput(side, mask)
        return self.object.testBundledInput(side, mask)
    end


    return device
end

return Driver