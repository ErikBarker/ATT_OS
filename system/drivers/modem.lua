local Driver = {}

Driver.name = "Modem"

function Driver.supports(side)
    return peripheral.hasType(side, "modem")
end

function Driver.load(side)
    local device = {
        side = side,
        type = peripheral.getType(side),
        object = peripheral.wrap(side)
    }

    function device:open(channel)
        return self.object.open(channel)
    end

    function device:isOpen(channel)
        return self.object.isOpen(channel)
    end

    function device:close(channel)
        return self.object.close(channel)
    end

    function device:closeAll()
        return self.object.closeAll()
    end

    function device:transmit(channel, replyChannel, payload)
        return self.object.transmit(channel, replyChannel, payload)
    end
    
    function device:isWireless()
        return self.object.isWireless()
    end

    function device:getNamesRemote()
        return self.object.getNamesRemote()
    end

    function device:isPresentRemote(name)
        return self.object.isPresentRemote(name)
    end

    function device:getTypeRemote(name)
        return self.object.getTypeRemote(name)
    end

    function device:hasTypeRemote(name, type)
        return self.object.hasTypeRemote(name, type)
    end

    function device:getMethodsRemote(name)
        return self.object.getMethodsRemote(name)
    end

    function device:callRemote(remoteName, method, ...)
        return self.object.callRemote(remoteName, method, ...)
    end

    function device:getNameLocal()
        return self.object.getNameLocal()
    end

    return device
end

return Driver