local Symbol = {}
Symbol.mFileReader = nil
Symbol.mDynstr = nil
Symbol.mSymbolInformation = nil

function Symbol:new(object, dynstr, symbolInformation)
    object = object or {}
    setmetatable(object, self)
    self.__index = self
    object.mDynstr = dynstr
    object.mSymbolInformation = symbolInformation
    return object
end

function Symbol:mGetTypeSymbol(info)
    local ST_TYPE = info & 0xf
    if ST_TYPE == 0 then return "NOTYPE"
    elseif ST_TYPE == 1 then return "OBJECT"
    elseif ST_TYPE == 2 then return "FUNC"
    elseif ST_TYPE == 3 then return "SECTION"
    elseif ST_TYPE == 4 then return "FILE"
    end
    return "UNKNOWN"
end

function Symbol:getSymbolTable()
    local symbolTable = {}
    for i = 1, #(self.mSymbolInformation or {}) do
        symbolTable[i] = {}
        local nameOffset = self.mSymbolInformation[i].name or 0
        local dynstr = self.mDynstr or ""
        local name = dynstr:sub(nameOffset + 1)
        local terminator = name:find("\0", 1, true)
        if terminator then
            name = name:sub(1, terminator - 1)
        end
        symbolTable[i].name = name
        symbolTable[i].offset = string.format("%x", self.mSymbolInformation[i].value)
        symbolTable[i].size = self.mSymbolInformation[i].size
        symbolTable[i].type = self:mGetTypeSymbol(self.mSymbolInformation[i].info)
    end
    return symbolTable
end

return Symbol
