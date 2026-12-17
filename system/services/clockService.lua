Clock = {}

Clock.name = 'clock'

Clock.region = nil
Clock.time = {
    hours = 0,
    minutes = 0,
    seconds = 0
}

Clock.timer = {
    ID = nil,
    time = 1
}

log = nil

function Clock.start(managers, logger)
    log = logger;
    log.info("Clock Started")
    Clock.region = managers.windowManager.createRegion("clock",{
        X=11,
        Y=1,
        width=8,
        height=1
    },
    {
        textColor = colors.white,
        bgColor = colors.black,
        monitor = managers.driverManager.getByType('monitor'),
        wrapType = "none",
        scrollType = "none"
    }
    )
    managers.eventManager.register("timer", Clock.tick, 1, false)
    Clock.timer.ID = os.startTimer(1)
end

function Clock.tick(eventData)

    if eventData[2] ~= Clock.timer.ID then
        return
    end

    local hourStr, minStr, secStr = '00', '00', '00';

    if Clock.time.hours < 10 then
        hourStr = '0' .. Clock.time.hours
    else
        hourStr = Clock.time.hours
    end

    if Clock.time.minutes < 10 then
        minStr = '0' .. Clock.time.minutes
    else
        minStr = Clock.time.minutes
    end

    if Clock.time.seconds < 10 then
        secStr = '0' .. Clock.time.seconds
    else
        secStr = Clock.time.seconds
    end

    Clock.region:clear()
    Clock.region:setCursorPos(1,1)
    Clock.region:write(hourStr .. ':' .. minStr .. ':' .. secStr)

    Clock.time.seconds = Clock.time.seconds + 1
    
    if Clock.time.seconds == 60 then
        Clock.time.seconds = 0
        Clock.time.minutes = Clock.time.minutes + 1
    end

    if Clock.time.minutes == 60 then
        Clock.time.minutes = 0
        Clock.time.hours = Clock.time.hours + 1
    end

    if Clock.time.hours == 24 then
        Clock.time.hours = 0
    end

    Clock.timer.ID = os.startTimer(Clock.timer.time)
end

function Clock.setTime(hours, minutes, seconds)
    log.info("Clock: Changed time to " .. tostring(hours) .. ":" .. tostring(minutes) .. ":" .. tostring(seconds))
    Clock.time = {
        hours = hours,
        minutes = minutes,
        seconds = seconds
    }
end

return Clock