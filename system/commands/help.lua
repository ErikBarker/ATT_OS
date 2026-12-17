Help = {}

Help.name = "help"
Help.description = "Displays a list of commands."
Help.usage = "help [command_name]"

function Help.execute(args)
    local commandMngr = Kernal.Managers["commandManager"];

    local commands = commandMngr.registry

    local response = {
                "command: " .. Help.name,
                "description: " .. Help.description,
                "usage: " .. Help.usage,
                "Commands",
                "---------------"
            }

    for name, value in pairs(commands) do
        table.insert(response, name)
    end

    if #args == 0 then
        return {
            terminal = response,
            log = {
                type = "info",
                string = "help"
            },
            command = Help
    }
    end

    --get commands

    local searchedCommand = commands[args[1]]

    if searchedCommand then
        return {
                    terminal = {
                        "command: " .. searchedCommand.name,
                        "description: " .. searchedCommand.description,
                        "usage: " .. searchedCommand.usage
                    },
                    log = {
                        type = "info",
                        string = "help"
                    },
                    command = Help
            }
    else
        return {
                    terminal = {
                        "No Command Found: ",
                        args[1]
                    },
                    log = {
                        type = "error",
                        string = "Command not found"
                    },
                    command = Help
            }
    end

end

return Help