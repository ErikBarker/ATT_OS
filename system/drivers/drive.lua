local Driver = {}

Driver.name = 'Drive'

function Driver.supports(side)
    return peripheral.hasType(side, "drive")
end

function Driver.load(side)
    local device = {
        side = side,
        type = peripheral.getType(side),
        object = peripheral.wrap(side)
    }

    function device:isDiskPresent()
        return self.object.isDiskPresent()
    end

    function device:getDiskLabel()
        return self.object.getDiskLabel()
    end

    function device:setDiskLabel(label)	
        return self.object.setDiskLabel(label)	
    end

    function device:hasData()
        return self.object.hasData()
    end

    function device:getMountPath()	
        return self.object.getMountPath()	
    end

    function device:hasAudio()
        return self.object.hasAudio()
    end

    function device:getAudioTitle()
        return self.object.getAudioTitle()
    end

    function device:playAudio()
        return self.object.playAudio()
    end

    function device:stopAudio()
        return self.object.stopAudio()
    end

    function device:ejectDisk()	
        return self.object.ejectDisk()	
    end

    function device:getDiskID()
        return self.object.getDiskID()
    end
end

return Driver