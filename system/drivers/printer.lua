local Driver = {}

Driver.name = "Printer"

function Driver.supports(side)
     return peripheral.hasType(side, "printer")
end

function Driver.load(side)
    local device = {
        side = side,
        type = peripheral.getType(side),
        object = peripheral.wrap(side)
    }

    function device:write(text)
        return self.object.write(text)
    end

    function device:getCursorPos()
       return self:getCursorPos()
    end

    function device:setCursorPos(x, y)
       return self.object.setCursorPos(x, y)
    end

    function device:getPageSize()
        return self.object.getPageSize()
    end

    function device:newPage()
        return self.object.newPage()
    end

    function device:endPage()
        return self.object.endPage()
    end

    function device:setPageTitle(title)
        return self.setPageTitle(title)
    end

    function device:getInkLevel()
        return self.object.getInkLevel()
    end

    function device:getPaperLevel()
        return self.object.getPaperLevel()
    end

    return device
end

return Driver