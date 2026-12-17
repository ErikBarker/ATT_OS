Terminal = {}

Terminal.name = "Terminal";
Terminal.actions = {}

--Input vars
Terminal.inputRegion = nil;
Terminal.inputCursor = {
    x = 1,
    y = 1
}


Terminal.commandBuffer = '';

--Disiplay vars
Terminal.displayRegion = nil;


--Services
log = nil
commandMngr = nil

--- starts the Terminal
---@param managers table the mangers table
---@param logger table the logger
function Terminal.start(managers, logger)
    logger.info("Terminal Start");

    Terminal.inputRegion = managers.windowManager.createRegion("terminal_input",{
        X=1,
        Y=12,
        width=9,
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

    Terminal.displayRegion = managers.windowManager.createRegion("terminal_display",{
        X=1,
        Y=2,
        width=19,
        height=10
    },
    {
        textColor = colors.white,
        bgColor = colors.black,
        monitor = managers.driverManager.getByType('monitor'),
        wrapType = "wrap",
        scrollType = "vertical"
    }
    )

    log = logger
    commandMngr = managers.commandManager

    managers.eventManager.register("char", Terminal.onChar)
    managers.eventManager.register("key", Terminal.onKey)

    Terminal.actions["clear"] = {

    }
    
    
    Terminal.drawPrompt()
    Terminal.clear()
end

--- runs on any Charecter input
---@param eventData table the data for the char input
function Terminal.onChar(eventData)
    Terminal.inputRegion:setCursorPos(Terminal.inputCursor.x,1);
    Terminal.inputCursor.x = Terminal.inputCursor.x + 1
    Terminal.inputRegion:write(eventData[2]);
    Terminal.inputRegion:write('_');
    Terminal.commandBuffer = Terminal.commandBuffer .. eventData[2];
end

--- runs on any key input
---@param eventData table the data for the key input
function Terminal.onKey(eventData)
    print(eventData[2])
    if eventData[2] == 257 then --enter
        print(Terminal.commandBuffer)
        Terminal.inputRegion:clear();
        Terminal.runCommand()
        Terminal.commandBuffer = '';
        Terminal.drawPrompt()
        
    elseif eventData[2] == 259 then --backspace
        if #Terminal.commandBuffer > 0 then
            Terminal.commandBuffer = string.sub(Terminal.commandBuffer, 1, -2) --remove one char of the buffer

            Terminal.inputRegion:setCursorPos(Terminal.inputCursor.x,Terminal.inputCursor.y) -- move the cursor
            Terminal.inputRegion:write(' '); --clear the end _ char
            Terminal.inputCursor.x = Terminal.inputCursor.x - 1 -- move the cursor pos back
            Terminal.inputRegion:setCursorPos(Terminal.inputCursor.x,Terminal.inputCursor.y) -- move the cursor
            Terminal.inputRegion:write('_'); --overwrite the last char with _


        end
    elseif eventData[2] == 265 then --up arrow
        print("attemptingScroll")
        Terminal.displayRegion:scrollUp();
    elseif eventData[2] == 264 then --down arrow
        print("attemptingScroll")
        Terminal.displayRegion:scrollDown();
    end
end

--- sets up the base display for the terminal
function Terminal.drawPrompt()
    Terminal.inputRegion:clear()
    Terminal.inputCursor.x = 1
    Terminal.inputRegion:setCursorPos(Terminal.inputCursor.x,Terminal.inputCursor.y);
    Terminal.inputCursor.x = Terminal.inputCursor.x + 1
    Terminal.inputRegion:write('>');
    Terminal.inputRegion:setCursorPos(Terminal.inputCursor.x,Terminal.inputCursor.y);
    Terminal.inputRegion:write('_');
end

--- process and runs the command in the commandBuffer
function Terminal.runCommand()
    print("Running Command")
    print(Terminal.commandBuffer)
    local command = {}
    for commandBlock in string.gmatch(Terminal.commandBuffer, "%S+") do

        table.insert(command, commandBlock);
    end
    local response = commandMngr.execute(command)

    --logs the returned response
    if response.log then
        log.message(response)
    end

    --prints to the terminal
    if response.terminal then

        if type(response.terminal) == "table" then
            for _, value in ipairs(response.terminal) do
                Terminal.println(value)
            end
        end
    end

    --performs an action
    if response.action then
        local action = response.action[1]
        if action == "clear" then
            Terminal.clear()
        elseif action == "shutdown" then
            Kernal.shutdown()
        end
    end
end

function Terminal.clear()
    Terminal.displayRegion:clear();
end

function Terminal.print(text)
    Terminal.displayRegion:write(text)
end

function Terminal.println(text)
    Terminal.displayRegion:writeNewLine(text);
end

return Terminal

