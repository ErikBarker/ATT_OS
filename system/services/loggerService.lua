Logger = {}

Logger.name = "logger"
Logger.region = nil

function Logger.start(managers)
    print("startingLogger")
    Logger.region = managers.windowManager.createRegion("logs",{
            X=10,
            Y=12,
            width=9,
            height=2
        },
        {
            textColor = colors.white,
            bgColor = colors.black,
            monitor = managers.driverManager.getByType('monitor'),
            wrapType = "none",
            scrollType = "none"
        }
        )
end

function Logger.message(message)
    if message.log.type == "info" then
        Logger.info(message.log.string)
    elseif message.log.type == "warn" then
        Logger.warn(message.log.string)
    elseif message.log.type == "error" then
        Logger.error(message.log.string)
    end

    return message
end

function Logger.info(text)
    term.setTextColor(colors.lightBlue)
    term.write(text)
    term.setTextColor(colors.white)
    term.write('\n')

    
    Logger.region:clear()
    Logger.region:setCursorPos(1,1)
    Logger.region:setTextColor(colors.lightBlue)
    Logger.region:write(text)
    Logger.region:setTextColor(colors.white)
    Logger.region:write('\n')
end

function Logger.warn(text)
    term.setTextColor(colors.yellow)
    term.write(text)
    term.setTextColor(colors.white)
    term.write('\n')

    Logger.region:clear()
    Logger.region:setCursorPos(1,1)
    Logger.region:setTextColor(colors.yellow)
    Logger.region:write(text)
    Logger.region:setTextColor(colors.white)
    Logger.region:write('\n')
end

function Logger.error(text)
    term.setTextColor(colors.red)
    term.write(text)
    term.setTextColor(colors.white)
    term.write('\n')

    Logger.region:clear()
    Logger.region:setCursorPos(1,1)
    Logger.region:setTextColor(colors.red)
    Logger.region:write(text)
    Logger.region:setTextColor(colors.white)
    Logger.region:write('\n')
end

return Logger