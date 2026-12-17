local Driver = {}

Driver.name = "Monitor"

function Driver.supports(side)
    return peripheral.hasType(side, "monitor")
end

function Driver.load(side)
    local device = {
        side = side,
        type = peripheral.getType(side),
        object = peripheral.wrap(side)
    }

    function device:getTextScale()
        return self.object.getTextScale()
    end

    function device:write(text)
        self.object.write(text)
    end

    function device:scroll(y)
        self.object.scroll(y)
    end

    function device:getCursorPos()
        return self.object.getCursorPos()
    end

    function device:setCursorPos(x, y)
        self.object.setCursorPos(x, y)
    end

    function device:getCursorBlink()
        return self.object.getCursorBlink()
    end

    function device:setCursorBlink(blink)
        self.object.setCursorBlink(blink)
    end

    function device:getSize()
        return self.object.getSize()
    end

    function device:clear()
        self.object.clear()
    end

    function device:clearLine()
        self.object.clearLine()
    end

    function device:getTextColour()
        return self.object.getTextColour()
    end

    function device:getTextColor()
        return self.object.getTextColor()
    end

    function device:setTextColour(colour)
        self.object.setTextColour(colour)
    end

    function device:setTextColor(colour)
        self.object.setTextColor(colour)
    end

    function device:getBackgroundColour()
        return self.object.getBackgroundColour()
    end

    function device:getBackgroundColor()
        return self.object.getBackgroundColor()
    end

    function device:setBackgroundColour(colour)
        self.object.setBackgroundColour(colour)
    end

    function device:setBackgroundColor(colour)
        self.object.setBackgroundColor(colour)
    end

    function device:isColour()
        self.object.isColour()
    end

    function device:isColor()
        self.object.isColor()
    end

    function device:blit(text, textColour, backgroundColour)
        self.object.blit(text, textColour, backgroundColour)
    end

    function device:setPaletteColour(...)
        self.object.setPaletteColour(...)
    end

    function device:setPaletteColor(...)
        self.object.setPaletteColor(...)
    end

    function device:getPaletteColour(colour)
        return self.object.getPaletteColour(colour)
    end

    function device:getPaletteColor(colour)
        return self.object.getPaletteColor(colour)
    end

    return device

end

return Driver