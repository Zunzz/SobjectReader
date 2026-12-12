local FileReader = {}
FileReader.mFile = nil
FileReader.mBytesHandler = nil


function FileReader:new(object, filename, mode)
    object = object or {}
    setmetatable(object, self)
    self.__index = self
    object.mFile = io.open(filename, mode or "rb")
    if not object.mFile then
        error("Unable to open file: " .. tostring(filename))
    end
    object.mBytesHandler = nil
    return object
end

function FileReader:setBytesHandler(bytesHandler)
    self.mBytesHandler = bytesHandler
end

function FileReader:readDataByOffset(offset, length)
    if not self.mFile then
        error("File is not open")
    end
    local currentPosition = self.mFile:seek("cur")
    self.mFile:seek("set", offset)
    local buffer = self.mFile:read(length)
    self.mFile:seek("set", currentPosition)
    return buffer
end

function FileReader:readByteByOffset(offset)
    local buffer = self:readDataByOffset(offset, 1)
    if not buffer then return nil end
    local byte = buffer:byte(1, 1)
    return byte
end

function FileReader:readInteger16ByOffset(offset)
    local buffer = self:readDataByOffset(offset, 2)
    if not buffer then return nil end
    local bytes = {buffer:byte(1, -1)}
    if #bytes ~= 2 or not self.mBytesHandler then return nil end
    return self.mBytesHandler:toInteger(bytes)
end

function FileReader:readInteger32ByOffset(offset)
    local buffer = self:readDataByOffset(offset, 4)
    if not buffer then return nil end
    local bytes = {buffer:byte(1, -1)}
    if #bytes ~= 4 or not self.mBytesHandler then return nil end
    return self.mBytesHandler:toInteger(bytes)
end

function FileReader:readInteger64ByOffset(offset)
    local buffer = self:readDataByOffset(offset, 8)
    if not buffer then return nil end
    local bytes = {buffer:byte(1, -1)}
    if #bytes ~= 8 or not self.mBytesHandler then return nil end
    return self.mBytesHandler:toInteger(bytes)
end

function FileReader:close()
    self.mFile:close()
end

return FileReader