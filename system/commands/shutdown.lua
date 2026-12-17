Shutdown = {}

Shutdown.name = "shutdown"
Shutdown.description = "shuts down the system"
Shutdown.usage = "shutdown [time]"

function Shutdown.execute(args)

    -- return the message to be logged
    return {
            terminal = {
                "Shutting Down..."
            },
            action = {
                "shutdown"
            },
            log = {
                type = "info",
                string = "Shutting Down"
            },
            command = Shutdown
        }

end

return Shutdown