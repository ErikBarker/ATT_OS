eventManager = {}

eventManager.listeners = {}
eventManager.nextListenerId = 1


--- takes in a event name and callback and adds it to the 
--- listeners[eventName] table with a calculated event id
---@param eventName string the name of the event to subscribe to
---@param callback function the function to call when the event happens
---@param pryo integer the priority of the listener
---@param listenOnce boolean if true removes the listener after trigger
---@return integer id the event id that was calculated
function eventManager.register(eventName, callback, pryo, listenOnce)
    if eventManager.listeners[eventName] == nil then
        eventManager.listeners[eventName] = {}
    end

    local eventId = eventManager.nextListenerId
    eventManager.nextListenerId = eventManager.nextListenerId + 1

    table.insert(eventManager.listeners[eventName], {
        id = eventId,
        listenOnce = listenOnce,
        cancel = false,
        priority = pryo or 99,
        callback = callback
    })

    table.sort(eventManager.listeners[eventName], function (a, b)
        return a.priority > b.priority
    end)
    
    return eventId
end

--- unregisters the even with the given id
---@param id integer the event id
function eventManager.unregister(id)

    for _, listeners in pairs(eventManager.listeners) do
        
        for pos, callbackData in ipairs(listeners) do
            if callbackData.id == id then
                table.remove(listeners, pos)
                return
            elseif callbackData.id > id then
                break
            end
        end

    end

end

--- dispatches to each callback that is subscribed to the event
---@param eventdata table the data that was given with the event
function eventManager.dispatch(eventdata)

    local eventName = eventdata[1]

    if eventManager.listeners[eventName] == nil then
        return
    end

    for _, listener in ipairs(eventManager.listeners[eventName]) do
        listener.callback(eventdata)
        if listener.listenOnce then
            eventManager.unregister(listener);
        end
        if listener.cancel then
            return
        end
    end

end




return eventManager