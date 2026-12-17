local Driver = {}

Driver.name = 'Speaker'

function Driver.supports(side)
    return peripheral.hasType(side, "speaker")
end

function Driver.load(side)
    local device = {
        side = side,
        type = peripheral.getType(side),
        object = peripheral.wrap(side)
    }

    function device:playNote(instrument , volume , pitch)
        return self.object.playNote(instrument , volume , pitch)
    end

    function device:playSound(name , volume , pitch)
        return self.object.playSound(name , volume , pitch)
    end

    function device:playAudio(audio, volume)
        return self.object.playAudio(audio, volume)
    end

    function device:stop()
        return self.object.stop()
    end

    return device
end

return Driver