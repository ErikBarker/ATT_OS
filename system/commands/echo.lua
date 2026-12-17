Echo = {}

Echo.name = "echo"
Echo.description = "displays the users input"
Echo.usage = "echo [text]"

function Echo.execute(args)
    print(#args)
    -- return the message to be logged
    return {
            terminal = args,
            log = {
                type = "info",
                string = "echo"
            },
            command = Echo
        }

end

return Echo