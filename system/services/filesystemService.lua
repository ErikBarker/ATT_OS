FileSystem = {}

FileSystem.name = "fileSystem"

FileSystem.file = {}
FileSystem.directory = {}
FileSystem.path = {}
FileSystem.info = {}

log = nil
config = nil

-- privet helper function

local function preparePath(path)
    local resolvedPath = FileSystem.path.resolve(path)
    local absolutePath = FileSystem.path.absolute(resolvedPath)
    local normalizedPath = FileSystem.path.normalize(absolutePath)
    
    return normalizedPath
end

--Start

function FileSystem.start(managers, logger)
    log = logger;
    config = managers.configManager

    log.info("FileSystem Service Started")

    --TODO test file code so far
    -- print(FileSystem.path.combine("a","b","c"))
    -- print(preparePath("$apps/app_name/appdata/../appassets/./img"))
    -- print(preparePath("$apps"))
    -- print(FileSystem.path.parent("$apps/app_name/appdata/../appassets/bkg.png"))
    -- print(FileSystem.path.filename("$apps/app_name/appdata/../appassets/bkg.png"))
    -- print(FileSystem.path.extension("$apps/app_name/appdata/../appassets/bkg.png"))
    -- FileSystem.file.create("$users/test.txt")
    -- FileSystem.file.write("$users/test.txt", "test data wooo\nnew line tooo")
    -- print(FileSystem.file.read("$users/test.txt", false))
    -- print(FileSystem.file.read("$users/test.txt", true))
    -- FileSystem.file.append("$users/test.txt", "\nmore dataaaaaaaa")
    -- FileSystem.file.delete("$users/test.txt")
end

--OS file managment

--- reads a file and returns the contents
--- on error the return value is a table containing the following
--- * log message that is sent
--- * reason of failure
---@param path string the path of the file to be red
---@param byLine boolean changes wether the result is a string or a table of each line as a string
---@return (table|string) the contents of the file 
function FileSystem.file.read(path, byLine)
    local filePath = preparePath(path)

    if not FileSystem.path.exists(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not open: \n" .. filePath .. "\nFile not found"
            },
            reason = "dose not exist"
        })
    end

    if not FileSystem.path.isFile(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not open: \n" .. filePath .. "\nPath is not file"
            },
            reason = "path is not file"
        })
    end

    local file = fs.open(filePath, "r")
    local contents
    if byLine then
        contents = {}

        while true do
            local line = file.readLine()

            if not line then break end --break if reached eof

            contents[#contents+1] = line
        end
    else
        contents = file.readAll()
    end

    file.close()

    return contents
end

--- writes to a file clearing all its current contents
--- on error the return value is a table containing the following
--- * log message that is sent
--- * reason of failure
---@param path string the path of the file to be red
---@param data string the data to be written
---@return table the error table
function FileSystem.file.write(path, data)
    local filePath = preparePath(path)

    if not FileSystem.path.exists(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not open: \n" .. filePath .. "\nFile not found"
            },
            reason = "dose not exist"
        })
    end

    if not FileSystem.path.isFile(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not open: \n" .. filePath .. "\nPath is not file"
            },
            reason = "path is not file"
        })
    end

    local file = fs.open(filePath, "w")
    file.write(data);
    file.close()

    return {
        status = "success",
        log = {
            type = "info",
            string = "data wrote to file\n" .. filePath
        }
    }
end

--- appends to a file
--- on error the return value is a table containing the following
--- * log message that is sent
--- * reason of failure
---@param path string the path of the file to be red
---@param data string the data to be appended
---@return table the error table
function FileSystem.file.append(path, data)
    local filePath = preparePath(path)

    if not FileSystem.path.exists(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not open: \n" .. filePath .. "\nFile not found"
            },
            reason = "dose not exist"
        })
    end

    if not FileSystem.path.isFile(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not open: \n" .. filePath .. "\nPath is not file"
            },
            reason = "path is not file"
        })
    end

    local file = fs.open(filePath, "a")
    file.write(data)
    file.close()

    return {
        status = "success",
        log = {
            type = "info",
            string = "data appended to file\n" .. filePath 
        }
    }
end


--- creates a file at the given path
--- on error the return value is a table containing the following
--- * log message that is sent
--- * reason of failure
---@param path string the file path
---@return table the error table
function FileSystem.file.create( path )
    local filePath = preparePath(path)

    if not FileSystem.path.exists(FileSystem.path.parent(filePath)) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not create file at: \n" .. filePath .. "\nparent directory not found"
            },
            reason = "parent directory not found"
        })
    end

    if FileSystem.path.isDirectory(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not create file at: \n" .. filePath .. "\npath is directory"
            },
            reason = "path is directory"
        })
    end

    if FileSystem.path.exists(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not create file at: \n" .. filePath .. "\nfile allready exist"
            },
            reason = "file allready exist"
        })
    end
    
    local file = fs.open(filePath, "w")
    file.write("")
    file.close()

    return {
        status = "success",
        log = {
            type = "info",
            string = "file created at\n" .. filePath
        }
    }
end

--- deletes a file at the given path
--- on error the return value is a table containing the following
--- * log message that is sent
--- * reason of failure
---@param path string the file path
---@return table the error table
function FileSystem.file.delete( path )
    local filePath = preparePath(path)

    if FileSystem.path.isDirectory(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not delete file at: \n" .. filePath .. "\npath is directory"
            },
            reason = "path is directory"
        })
    end

    if not FileSystem.path.exists(filePath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not delete file at: \n" .. filePath .. "\nfile dose not exist"
            },
            reason = "file does not exist"
        })
    end
    
    fs.delete(filePath)

    return {
        status = "success",
        log = {
            type = "info",
            string = "deleted file at\n" .. filePath
        }
    }
end

--OS dir
function FileSystem.directory.create( path )
    local dirPath = preparePath(path)

    if FileSystem.path.isFile(dirPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not create directory at: \n" .. dirPath .. "\nspecified path is a file"
            },
            reason = "specified path is a file"
        })
    end

    if FileSystem.path.exists(dirPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not create directory at: \n" .. dirPath .. "\ndirectory allready exist"
            },
            reason = "directory allready exist"
        })
    end
    
    fs.makeDir(dirPath)
end

function FileSystem.directory.delete( path )
    local dirPath = preparePath(path)

    if FileSystem.path.isFile(dirPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not delete directory at: \n" .. dirPath .. "\nspecified path is a file"
            },
            reason = "specified path is a file"
        })
    end

    if not FileSystem.path.exists(padirPathth) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not delete directory at: \n" .. dirPath .. "\ndirectory does not exist"
            },
            reason = "directory does not exist"
        })
    end

    fs.delete(dirPath)
end

--OS checks

function FileSystem.path.exists(path)
    local prepPath = preparePath(path)

    return fs.exists(prepPath)
end

function FileSystem.path.isFile(path)
    local filePath = preparePath(path)

    if not FileSystem.path.exists(path) then
        return false
    end

    return not fs.isDir(filePath)
end

function FileSystem.path.isDirectory(path)
    local dirPath = preparePath(path)

    if not FileSystem.path.exists(path) then
        return false
    end

    return fs.isDir(dirPath)
end

function FileSystem.directory.isEmpty(path)
    local dirPath = preparePath(path)

    if not FileSystem.path.exists(path) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not get info at: \n" .. dirPath .. "\ndirectory does not exist"
            },
            reason = "directory does not exist"
        })
    end

    if not FileSystem.path.isDirectory(dirPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not get info at: \n" .. dirPath .. "\nspecified path is not a directory"
            },
            reason = "path is not directory"
        })
    end

    return #fs.list(dirPath) == 0
end

function FileSystem.directory.ls( path )
    local dirPath = preparePath(path)

    if not FileSystem.path.exists(path) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not get info at: \n" .. dirPath .. "\ndirectory does not exist"
            },
            reason = "directory does not exist"
        })
    end

    if not FileSystem.path.isDirectory(dirPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "Could not get info at: \n" .. dirPath .. "\nspecified path is not a directory"
            },
            reason = "path is not directory"
        })
    end

    return fs.list(dirPath)
    
end

function FileSystem.directory.find(pattern, path)
    local dirPath = preparePath(path)

    
end

--OS path managemnt

--- copys any file or directory from the source to the destination
---@param source string the source path
---@param destination string the destination path
function FileSystem.path.copy(source, destination)
    local sourcePath = preparePath(source)
    local destinationPath = preparePath(destination)

    if not FileSystem.path.exists(destinationPath) then
         return log.message({
            status = "error",
            log = {
                type = "error",
                string = destinationPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end

    if not FileSystem.path.exists(sourcePath) then
         return log.message({
            status = "error",
            log = {
                type = "error",
                string = sourcePath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end

    if not(FileSystem.path.isDirectory(destinationPath) and FileSystem.path.isDirectory(sourcePath)) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "type mismatch: \n".. sourcePath .."\n"..destinationPath.. "\npath types are not both directorys"
            },
            reason = "type mismatch"
        })
    end

    if not(FileSystem.path.isFile(destinationPath) and FileSystem.path.isFile(sourcePath)) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "type mismatch: \n".. sourcePath .."\n"..destinationPath.. "\npath types are not both files"
            },
            reason = "type mismatch"
        })
    end

    fs.copy(sourcePath, destinationPath);
end

--- moves any file or directory from the source to the destination
---@param source string the source path
---@param destination string the destination path
function FileSystem.path.move(source, destination)
    local sourcePath = preparePath(source)
    local destinationPath = preparePath(destination)
    
    if not FileSystem.path.exists(destinationPath) then
         return log.message({
            status = "error",
            log = {
                type = "error",
                string = destinationPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end

    if not FileSystem.path.exists(sourcePath) then
         return log.message({
            status = "error",
            log = {
                type = "error",
                string = sourcePath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end

    if not(FileSystem.path.isDirectory(destinationPath) and FileSystem.path.isDirectory(sourcePath)) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "type mismatch: \n".. sourcePath .."\n"..destinationPath.. "\npath types are not both directorys"
            },
            reason = "type mismatch"
        })
    end

    if not(FileSystem.path.isFile(destinationPath) and FileSystem.path.isFile(sourcePath)) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = "type mismatch: \n".. sourcePath .."\n"..destinationPath.. "\npath types are not both files"
            },
            reason = "type mismatch"
        })
    end

    fs.move(sourcePath, destinationPath);

end

--- Combines all the given arguments into one path
--- @param ... (table|string[]) the arguments to be combined
--- @return string combinedPath the combined path
function FileSystem.path.combine(...)

    
    
    local args = {...}
    if #args == 1 and type(args[1]) == "table" then
        args = args[1]
    end

    if #args == 0 then
        return nil
    end

    local combinedPath = args[1]

    for i=2, #args do
        combinedPath = fs.combine(combinedPath, args[i])
    end

    return combinedPath
end

--- Takes in a path and normalizes it by adjusting 
--- the path to remove any . or .. in the path
---@param path string the path to normalize
function FileSystem.path.normalize(path)
    local sections = {}
    local resolvedPath = FileSystem.path.resolve(path)

    for section in string.gmatch(resolvedPath,"[^/]+") do
        table.insert(sections, section)
    end

    return FileSystem.path.combine(sections)
    
end

--- returns the parent directory to the given path
---@param path string a path
---@return string the parent directory
function FileSystem.path.parent(path)
    return fs.getDir(path)
end

--- returns the file name of the given path (this includes directorys)
---@param path string
---@return string filename
function FileSystem.path.filename(path)
    local fileName = fs.getName(path)

    return fileName:match("(.+)%.[^.]+$") or fileName
end

--- returns the file extension of the given path
---@param path string
---@return string extension
function FileSystem.path.extension(path)
    local fileName = fs.getName(path)

    return fileName:match("%.([^.]+)$")
end

--TODO impliment with current/working directory system
function FileSystem.path.relative(path)
    return path
end

function FileSystem.path.absolute(path)
    return path
end

--- completes a path baised on where the current path is
--- @param path string
--- @param location string
--- @param includeFiles? boolean
--- @param includeDirectorys? boolean
--- @param includeHidden? boolean
function FileSystem.path.autocomplete(path, location, includeFiles, includeDirectorys, includeHidden)
    local paramTable = {
        includeFiles = false,
        includeDirectorys = false,
        includeHidden = false
    }
    
    if includeFiles then
        paramTable.includeFiles = true
    end

    if includeDirectorys then
        paramTable.includeDirectorys = true
    end

    if includeHidden then
        paramTable.includeHidden = true
    end

    local resolvedPath = preparePath(path);
    local resolvedLocation = preparePath(location);

    if not FileSystem.path.exists(resolvedPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = sourcePath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end
    if not FileSystem.path.exists(resolvedLocation) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = sourcePath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end

    fs.complete(resolvedPath, resolvedLocation, paramTable)
end

--- resolves a path given by cheching for any "%$(.-)/" pattern in the path
--- example: "/$drivers/generic.lua" will resolve to "/system/drivers/gereric.lua"
--- if lets say the drivers config was changed to "/system/hardware/drivers"
--- then the resulting path would be "/system/hardware/drivers/generic.lua"
---@param path any
function FileSystem.path.resolve( path )
    local resultArray = {}
    
    local sections = path:gmatch("[^/]+")
    for section in sections do
        local resolvable = string.match(section, "%$(.+)")
        if resolvable then
            local resolvedValue = config.getValue("paths."..resolvable)
            table.insert(resultArray, resolvedValue)
        else
            table.insert(resultArray, section)
        end
    end

    return FileSystem.path.combine(resultArray);
end

--OS info

function FileSystem.info.get( path )
    local infoPath = preparePath(path)
    
    if not FileSystem.path.exists(infoPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = infoPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end
end

function FileSystem.info.attribute( path )
    local infoPath = preparePath(path)

    if not FileSystem.path.exists(infoPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = infoPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end
    
    return fs.attributes(infoPath)
end

function FileSystem.info.size( path )
    local infoPath = preparePath(path)

    if not FileSystem.path.exists(infoPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = infoPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end
    
    return fs.getSize(infoPath)
end

function FileSystem.info.freeSpace( path )
    local infoPath = preparePath(path)

    if not FileSystem.path.exists(infoPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = infoPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end

    return fs.getFreeSpace(infoPath)
    
end

function FileSystem.info.drive( path )
    local infoPath = preparePath(path)

    if not FileSystem.path.exists(infoPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = infoPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end
    
    return fs.getDrive(infoPath)
end

function FileSystem.info.capacity( path )
   local infoPath = preparePath(path)

   if not FileSystem.path.exists(infoPath) then
        return log.message({
            status = "error",
            log = {
                type = "error",
                string = infoPath .. "\ndirectory does not exist"
            },
            reason = "path does not exist"
        })
    end

   return fs.getCapacity(infoPath);
    
end


return FileSystem