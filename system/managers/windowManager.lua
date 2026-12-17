WindowManager = {}

WindowManager.regions = {}



function WindowManager.createRegion(name, box, display)
    WindowManager.regions[name] = {
        name = name,
        startX = box.X,
        startY = box.Y,
        width = box.width,
        height = box.height,
        fgColor = display.textColor,
        bgColor = display.bgColor,
        wrapType = display.wrapType,
        scrollType = display.scrollType,
        redrawing = false,
        cursor = {
            X = 1,
            Y = 1
        },
        monitor = display.monitor
    }

    local region = WindowManager.regions[name]

        region.buffer = {
            ""
        }
        region.bufferCursor = 1
        region.bufferMax = 256

        function region:write(text)

            self:setTextColor(self.fgColor);
            self:setBackgroundColor(self.bgColor);


            for char in string.gmatch(text, ".") do
                
                if char == "\n" then
                    self:newLine();
                else

                    self.buffer[#self.buffer] = self.buffer[#self.buffer] .. char
                    self:drawCharacter(char, true)
                end
            end
        end

        function region:drawCharacter(character,modBuf)

            assert(self.width > 0)
            assert(self.height > 0)
            assert(self.monitor)

            self:setCursorPos(self.cursor.X, self.cursor.Y)
            self.monitor:setTextColor(self.fgColor)
            self.monitor:setBackgroundColor(self.bgColor)
            self.monitor:write(character)
            self.cursor.X = self.cursor.X + 1
            if self.cursor.X > self.width and self.wrapType == "wrap" then
                
                if modBuf then
                    if self.cursor.X > self.width and self.wrapType == "wrap" then
                        self:newLine()
                    end
                end
            end
        end

        function region:newLine()
            self.cursor.X = 1;
            self.cursor.Y = self.cursor.Y + 1;
            if #self.buffer >= self.bufferMax then
                table.remove(self.buffer, 1);
                self.bufferCursor = self.bufferCursor - 1
            end

            table.insert(self.buffer, "");

            if self.cursor.Y > self.height and self.scrollType == "vertical" then
                print("autoScroll")
                
                self.cursor.Y = self.height-1
                if not self.redrawing then
                    self:autoscroll()
                end
            end

            self:setCursorPos(self.cursor.X, self.cursor.Y);

        end

        function region:writeNewLine(text)
            self:write(text)
            if self.cursor.X ~= 1 then
                self:newLine()
            end
        end

        function region:clearDisplay()

            self:setCursorPos(1,1);
            
            local clearString = ''
            
            for i=1,self.width do
                clearString = clearString .. " "
            end

            for i=1,self.height do
                self:setCursorPos(1,i);
                self.monitor:write(clearString);
            end

            self:setCursorPos(1,1);
        end

        function region:clear()

            self:clearDisplay();
            self.buffer = {""}
            self.bufferCursor = 1
            self.cursor.X = 1
            self.cursor.Y = 1
        end

        function region:redraw()
            self.redrawing = true
            print("redraw:", self.name)
            self:clearDisplay()

            self.cursor.X = 1
            self.cursor.Y = 1
            self:setCursorPos(self.cursor.X,self.cursor.Y)

            local start = self.bufferCursor
            local finish = math.min( #self.buffer, self.bufferCursor + self.height - 1 )

            for i=start, finish do
                local bufferLine = self.buffer[i]
                print(bufferLine)
                for char in string.gmatch(bufferLine, ".") do
                    self:drawCharacter(char,false)
                end
                if i ~= finish then
                    self:renderNewLine()
                end
            end
            self.redrawing = false
        end

        function region:renderNewLine()
            self.cursor.X = 1
            self.cursor.Y = self.cursor.Y + 1
            self:setCursorPos(self.cursor.X,self.cursor.Y)
        end

        function region:autoscroll()
            --TODO add scroll
            print("auto scrolling:")
            self.bufferCursor = math.max(1, #self.buffer - self.height + 1)
            self:redraw()
            
            self.cursor.Y = self.height
            self.cursor.X = 1
            self:setCursorPos(self.cursor.X, self.cursor.Y);
        end

        function region:scrollUp()
            if self.bufferCursor > 1 then
                self.bufferCursor = self.bufferCursor - 1
                self:redraw();
            end
        end

        function region:scrollDown()

            local maxCursor =  math.max(1, #self.buffer - self.height + 1)

            if self.bufferCursor < maxCursor then
                self.bufferCursor = self.bufferCursor + 1
                self:redraw();
            end
        end

        function region:setCursorPos(x, y)

            self.cursor.X = x
            self.cursor.Y = y

            if self.cursor.X > self.width then
                self.cursor.X = self.width
            end

            if self.cursor.Y > self.height then
                self.cursor.Y = self.height
            end

            local monitorX = self.startX + self.cursor.X - 1
            local monitorY = self.startY + self.cursor.Y - 1

            

            self.monitor:setCursorPos(monitorX, monitorY);
        end

        function region:getCursorPos()
            return {
                X = self.cursor.X,
                Y = self.cursor.Y
            }
        end

        function region:setTextColor(color)
            self.fgColor = color
        end

        function region:setBackgroundColor(color)
            self.bgColor = color
        end

        function region:setMonitor(monitorDriver)
            self.monitor = monitorDriver;
        end

        function region:getSize()          
            return {
                width = self.width,
                height = self.height
            }
        end

    return WindowManager.regions[name];
end

function WindowManager.deleteRegion(name)
    WindowManager.regions[name] = nil
end

function WindowManager.getRegion(name)
    return WindowManager.regions[name];
end



return WindowManager