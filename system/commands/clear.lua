Clear = {}

Clear.name = "clear"
Clear.description = "clears the terminal"
Clear.usage = "clear"

function Clear.execute()

    

    -- return the message to be logged
    return {
            action = {
                "clear"
            },
            log = {
                type = "info",
                string = "Cleared Terminal"
            },
            command = Clear
        }

end

return Clear