Network = {}

Network.name = 'network'

Network.CHANNEL_BROADCAST = rednet.CHANNEL_BROADCAST;
Network.CHANNEL_REPEAT = rednet.CHANNEL_REPEAT;
Network.MAX_ID_CHANNELS  = rednet.MAX_ID_CHANNELS ;
Network.interfaces = {}
Network.handlers = {}
Network.modemConnectEventId = nil
Network.modemMessageRecievedEventID = nil

Network.channel = {}
Network.interface = {}
Network.communication = {}
Network.communication.packet = {}
Network.communication.handlers = {}

log = nil
driverMngr = nil
eventMngr = nil



-- Network functions

function Network.start(managers, logger)
    log = logger
    driverMngr = managers.driverManager
    eventMngr = managers.eventManager
    log.info("network service booting")

    local modemDrivers = managers.driverManager.getAllByType("modem")
     
    Network.modemConnectEventId = eventMngr.register("peripheral", Network.deviceConnectedEvent, 1, false)
    Network.modemMessageRecievedEventID = eventMngr.register("modem_message", Network.communication.receivePacket, 1, false)

    local hasModem = false

    for name, driver in pairs(modemDrivers) do
        hasModem = true
        break
    end

    if not hasModem then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "failed to start network, modem not found.\nwaiting for device connection to start service"
            },
            reason = "modem not found"
        })
    end

    for name, driver in pairs(modemDrivers) do
        Network.interfaces[name] = {
            driver = driver,
            enabled = false,
            channels = {},
            wireless = driver:isWireless()
        }
        Network.interface.enable(name)

    end
end

function Network.terminate() 
     eventMngr.unregister(Network.modemConnectEventId)
     eventMngr.unregister(Network.modemMessageRecievedEventID)
    for name, interface in pairs(Network.interfaces) do
        Network.interface.disable(name)
    end
end

function Network.deviceConnectedEvent(eventData)
    if driverMngr.get(eventData[2]) then
        log.info("network service: connected Modem")
        
        if Network.interfaces[eventData[2]] then
            log.info("network service: creating new interface")
            Network.interfaces[eventData[2]] = {
                driver = driverMngr.get(eventData[2]),
                enabled = false,
                channels = {},
                wireless = driverMngr.get(eventData[2]):isWireless()
            }
            Network.interface.enable(eventData[2])
        else
            log.info("network service: attaching existing interface")
            Network.interfaces[eventData[2]].driver = driverMngr.get(eventData[2])
        end
    end
end

--TODO finish
function Network.deviceDisconnectedEvent(eventData)
    if driverMngr.get(eventData[2]) then
        -- body
    end
end

function Network.interface.enable(name, channels)
    
    local interface = Network.interface.getInterface(name)
    
    

    if not Network.channel.getChannels(interface)["broadcast"] then
        Network.channel.registerChannel(interface, "broadcast", Network.CHANNEL_BROADCAST)
    end

    if not Network.channel.isChannelOpen(interface, "broadcast") then
        Network.channel.openChannel(interface, "broadcast")
        interface.enabled = true
    end

    if channels then
        for _, channel in ipairs(channels) do
            if not Network.channel.getChannels(interface)[channel.name] then
                Network.channel.registerChannel(interface, channel.name, channel.sendid, channel.replyid)
            end
            
            if not Network.channel.isChannelOpen(interface, channel.name) then
                Network.channel.openChannel(interface, channel.name)
            end
        end
        interface.enabled = true
    end
    
end

function Network.interface.disable(name, channels)
    local interface = Network.interface.getInterface(name)

    if not channels then
        
        for channelName, _ in pairs(interface.channels) do
            if Network.channel.isChannelOpen(interface, channelName) then
                Network.channel.closeChannel(interface, channelName)
            end
        end

        interface.enabled = false
        return
    end

    if channels then
        for _, channel in ipairs(channels) do
            if Network.channel.isChannelOpen(interface, channel.name) then
                Network.channel.closeChannel(interface, channel.name)
            end
        end

        local isChannelStillEnabled = false;
        for _, channel in pairs(interface.channels) do
            if Network.channel.isChannelOpen(interface, channel.name) then
                isChannelStillEnabled = true
                break
            end
        end

        interface.enabled = isChannelStillEnabled
    end
    
end

function Network.interface.isenabled(name, channelName)
    local interface = Network.interface.getInterface(name)

    if channel then
        return Network.channel.isChannelOpen(interface, channelName)
    end

    return interface.enabled
end

function Network.maintainConnections()
    
end

-- channel managment

function Network.channel.getChannels( interface )
    return interface.channels;
end

function Network.channel.registerChannel(interface, channelName, channelId, returnChannelId)
    if interface then

        if interface.channels[channelName] then
            return log.message({
                    status = "warn",
                    log = {
                        type = "warn",
                        string = "channel name allready exist.\n"..channelName
                    },
                    reason = "channel name allready exist"
                })
        end

        for name, channel in pairs(interface.channels) do
            if channel.sendid == channelId or channel.replyid == channelId then
                return log.message({
                    status = "warn",
                    log = {
                        type = "warn",
                        string = "channel id allready in use.\n"..channelId
                    },
                    reason = "channel id allready in use"
                })
            end
        end

        interface.channels[channelName] = {
            name = channelName,
            open = false,
            sendid = channelId,
            replyid = nil
        }

        if returnChannelId then

            for name, channel in pairs(interface.channels) do
                if channel.sendid == returnChannelId or channel.replyid == returnChannelId then
                    return log.message({
                        status = "warn",
                        log = {
                            type = "warn",
                            string = "channel id allready in use.\n"..channelId
                        },
                        reason = "channel id allready in use"
                    })
                end
            end

            interface.channels[channelName].replyid = returnChannelId
        else

            for name, channel in pairs(interface.channels) do
                if channel.sendid == channelId + 1 or channel.replyid == channelId + 1 then
                    return log.message({
                        status = "warn",
                        log = {
                            type = "warn",
                            string = "channel id allready in use.\n"..channelId + 1
                        },
                        reason = "channel id allready in use"
                    })
                end
            end

            interface.channels[channelName].replyid = channelId + 1
        end
    end
end

function Network.channel.openChannel(interface, channelName)
    if interface then
        if interface.channels[channelName] then
            if interface.channels[channelName].open then
                return log.message({
                    status = "warn",
                    log = {
                        type = "warn",
                        string = "channel all ready open.\n"..channelName
                    },
                    reason = "channel all ready open"
                })
            end

            local modem = interface.driver
            interface.channels[channelName].open = true
            modem:open(interface.channels[channelName].sendid)
            modem:open(interface.channels[channelName].replyid)

            return log.message({
                status = 'info',
                log = {
                    type = 'info',
                    string = 'channel opened.\nName: '..channelName..'\nID: '..interface.channels[channelName].sendid
                }
            })
        end
    end
    
    return log.message({
        status = 'error',
        log = {
            type = 'error',
            string = 'interface invalid'
        },
        reason = 'interface invalid'
    })

end

function Network.channel.closeChannel(interface, channelName)
    if interface then
        if interface.channels[channelName] then
            if not interface.channels[channelName].open then
                return log.message({
                    status = "warn",
                    log = {
                        type = "warn",
                        string = "channel all ready closed.\n"..channelName
                    },
                    reason = "channel all ready closed"
                })
            end

            local modem = interface.driver
            
            modem:close(interface.channels[channelName].sendid)
            modem:close(interface.channels[channelName].replyid)
            interface.channels[channelName].open = false

            return log.message({
                status = 'info',
                log = {
                    type = 'info',
                    string = 'channel closed.\nName: '..channelName..'\nID: '..interface.channels[channelName].sendid
                }
            })
        end
    end
    
    return log.message({
        status = 'error',
        log = {
            type = 'error',
            string = 'interface invalid'
        },
        reason = 'interface invalid'
    })
end

function Network.channel.isChannelOpen(interface, channelName)
    if interface then
        if interface.channels then
            if interface.channels[channelName] then
                return interface.channels[channelName].open
            end
        end
    end
end

-- communication

--- Sends a packet of data to a specified computer on a specific interface
---@param interface table the network interface to send the packet on
---@param packet table the packet to send as specified bellow
---
--- packets is a specific structure of data in a table used for the
--- sending, receaving, and proccessing of data from one computer to another
--- a packet for now is structured as such
--- 
--- {
---     sender, the device name that the data was sent from
---     recipient, the device to send the data to
---     channel, the channel data 
---     messageType
---     payload = {
---        the data sent
---     }
---     timeStamp, the time in which the data was sent
--- }
function Network.communication.sendPacket(interface, packet)
    if not Network.communication.packet.validateOutgoing(packet) then
        return log.message({
            status = 'error',
            log = {
                type = 'error',
                string = 'packet invalid'
            },
            reason = 'packet invalid'
        })
    end

    if not Network.channel.isChannelOpen(interface, packet.channel) then
        return log.message({
            status = 'error',
            log = {
                type = 'error',
                string = 'channel closed'
            },
            reason = 'channel closed'
        })
    end

    local modem = interface.driver;
    packet.sender = modem:getNameLocal()
    local sendid = interface.channels[packet.channel].sendid
    local replyid = interface.channels[packet.channel].replyid
    modem:transmit(sendid, replyid, packet)
end

--- broadcast a packet of data to a all computers on a specific interface
--- this is done by replacing the packet.recipient with a *
---@param interface table the network interface to send the packet on
---@param packet table the packet to send as specified bellow
---
--- packets is a specific structure of data in a table used for the
--- sending, receaving, and proccessing of data from one computer to another
--- a packet for now is structured as such
--- 
--- {
---     sender, the device name that the data was sent from
---     recipient, the device to send the data to
---     channel, the channel data 
---     messageType
---     payload = {
---        the data sent
---     }
---     timeStamp, the time in which the data was sent
--- }
function Network.communication.broadcastPacket(interface, packet)
    if not Network.communication.packet.validateOutgoing(packet) then
        return log.message({
            status = 'error',
            log = {
                type = 'error',
                string = 'packet invalid'
            },
            reason = 'packet invalid'
        })
    end

    if not Network.channel.isChannelOpen(interface, packet.channel) then
        return log.message({
            status = 'error',
            log = {
                type = 'error',
                string = 'channel closed'
            },
            reason = 'channel closed'
        })
    end

    local modem = interface.driver;
    packet.sender = modem:getNameLocal()
    packet.recipient = "*"
    local sendid = interface.channels[packet.channel].sendid
    local replyid = interface.channels[packet.channel].replyid
    modem:transmit(sendid, replyid, packet)
end

function Network.communication.receivePacket(eventData)
    local _, side, channel, replyChannel, packet, distance = table.unpack(eventData)

    if not Network.communication.packet.validateinComming(packet) then

        return log.message({
            status = 'error',
            log = {
                type = 'error',
                string = 'packet invalid'
            },
            reason = 'packet invalid'
        })
    end

    log.info("Packet reciaved on chanel: " .. channel)

    local handler = Network.communication.getHandler(packet.messageType)

    if not handler then
        log.warn("Unhandled packet type: " .. tostring(packet.messageType))
        return
    end

    

    if packet.recipient == "*" or packet.recipient == os.getComputerLabel() or packet.recipient == os.getComputerID() then
        
        pcall(handler, packet, {
            side = side,
            channel = channel,
            replyChannel = replyChannel,
            distance = distance
        })
    end
end

-- Packet functions

--- generates a packet for now is structured as such
--- 
--- {
---     sender, the device name that the data was sent from
---     recipient, the device to send the data to
---     channel, the channel name 
---     messageType
---     payload = {
---        the data sent
---     }
---     timeStamp, the time in which the data was sent
--- }
function Network.communication.packet.generate(recipient, messageType, channel, payload)
    return {
        sender = nil,
        recipient,
        channel,
        messageType,
        payload,
        timeStamp = os.epoch("utc")
    }
end

function Network.communication.packet.validateOutgoing(packet)
    if not packet then
        return false
    end

    return packet.recipient and packet.channel and packet.payload and packet.messageType
end

function Network.communication.packet.validateinComming(packet)
    if not packet then
        return false
    end

    return packet.sender and packet.recipient and packet.channel and packet.payload and packet.timeStamp and packet.messageType
end

-- Interface functions

function Network.interface.getInterface(name)
    local interface = Network.interfaces[name]

    if not interface then
        log.message({
            status = 'error',
            log = {
                type = 'error',
                string = 'no modem with the name: ' .. name .. ' was found'
            },
            reason = 'modem not found'
        })
        return nil
    end

    return interface
end

function Network.interface.getInterfaces()
    return Network.interfaces
end

function Network.interface.getEnabledInterfaces()
    local retTable = {}
    
    for name, interface in pairs(Network.interfaces) do
        if interface.enabled then
            retTable[name] = interface
        end
    end

    return retTable
end

-- handler functions

function Network.communication.registerHandler(messageType, callback)
    if Network.handlers[messageType] then
        return log.message({
            status = "warn",
            log = {
                type = "warn",
                string = "Packet handler already registered for '" .. messageType .. "'"
            },
            reason = "handler already exists"
        })
    end

    if type(callback) ~= "function" then
        return log.message({
            status = "warn",
            log = {
                type = "warn",
                string = "callback '" .. callback .. "' is not a function"
            },
            reason = "callback is not a function"
        })
    end

    Network.handlers[messageType] = callback

    return {
        status = "success"
    }
end

function Network.communication.unregisterHandler(messageType)
    Network.handlers[messageType] = nil
end

function Network.communication.getHandler(messageType)
    return Network.handlers[messageType]
end

return Network