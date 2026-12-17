commandManager = {}

commandManager.registry = {}

function commandManager.register(command)
    commandManager.registry[command.name] = command
end

--- register all the commands that are listed in the command enabled config
function commandManager.registerAll()
    local enabledCommands = Kernal.Managers.configManager.getValue("command.enabled")

    for _, command in ipairs(enabledCommands) do
        local path = "system/commands/" .. command .. ".lua"
        commandManager.register(dofile(path))
    end

end

function commandManager.execute(command)
    local commandName = command[1]
    local params = {}
    for i=2,#command do
        table.insert(params, command[i])
    end

    if commandManager.registry[commandName] == nil then
        return {
            log = {
                type = "error",
                string = "ERROR: Command Not Found"
            },
            command = command
        }
    end

    return commandManager.registry[commandName].execute(params)
end

return commandManager