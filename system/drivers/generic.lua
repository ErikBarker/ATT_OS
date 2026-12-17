local Driver = {}

Driver.name = "Generic"

function Driver.supports(side)
    return true
end

function Driver.load(side)
    return {
        side = side,
        type = peripheral.getType(side),
        object = peripheral.wrap(side),
        methods = peripheral.getMethods(side)
    }
end

return Driver