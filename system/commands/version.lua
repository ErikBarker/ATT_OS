Version = {}

Version.name = "version"
Version.description = "displays vertions"
Version.usage = "version [app|driver|manager|service|api]"

function Version.execute(params)

    --show main os systems on empty
    --else search for specified driver catigory
    return {
            terminal = {
                "WIP"
            },
            log = {
                type = "info",
                string = "version"
            },
            command = Shutdown
        }

end

return Version