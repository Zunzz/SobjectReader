local ELFSectionHeaderTable32 = require("ELFSectionHeaderTable32")
local ELFSectionHeaderTable64 = require("ELFSectionHeaderTable64")
local SymbolDynamicSectionTable32 = require("SymbolDynamicSectionTable32")
local SymbolDynamicSectionTable64 = require("SymbolDynamicSectionTable64")
local ELFHeader32 = require("ELFHeader32")
local ELFHeader64 = require("ELFHeader64")
local FileReader = require("FileReader")
local BigEndianHandler = require("BigEndianHandler")
local LittleEndianHandler = require("LittleEndianHandler")
local Symbol = require("Symbol")
local SharedLibrarySymbol = {}

function SharedLibrarySymbol.create(path)
    if not path or path == "" then
        return nil
    end
    local fileReader = FileReader:new(nil, path, "rb")
    local bytesMagic = fileReader:readDataByOffset(0, 4)
    if bytesMagic ~= "\x7fELF" then
        fileReader:close()
        return nil
    end
    local data = fileReader:readByteByOffset(5)
    if data ~= 1 and data ~= 2 then
        fileReader:close()
        return nil
    end
    fileReader:setBytesHandler(data == 1 and LittleEndianHandler:new() or BigEndianHandler:new())
    local class = fileReader:readByteByOffset(4)
    local header, sectionHeader
    if class == 1 then
        header = ELFHeader32:new(nil, fileReader)
        sectionHeader = ELFSectionHeaderTable32:new(nil, fileReader, header)
    elseif class == 2 then
        header = ELFHeader64:new(nil, fileReader)
        sectionHeader = ELFSectionHeaderTable64:new(nil, fileReader, header)
    else
        fileReader:close()
        return nil
    end
    local informationDynamicLinkingSections = sectionHeader:readInformationDynamicLinkingSections()
    if not informationDynamicLinkingSections.dynsym or not informationDynamicLinkingSections.dynstr then
        fileReader:close()
        return nil
    end
    local symbolDynamicSectionTable
    if class == 1 then
        symbolDynamicSectionTable = SymbolDynamicSectionTable32:new(nil, fileReader, informationDynamicLinkingSections.dynsym)
    else
        symbolDynamicSectionTable = SymbolDynamicSectionTable64:new(nil, fileReader, informationDynamicLinkingSections.dynsym)
    end
    local symbolInformation = symbolDynamicSectionTable:readInformationFromSymbols()
    local dynstr = fileReader:readDataByOffset(informationDynamicLinkingSections.dynstr.offset, informationDynamicLinkingSections.dynstr.size)
    if not dynstr then
        fileReader:close()
        return nil
    end
    local symbol = Symbol:new(nil, dynstr, symbolInformation)
    local symbolTable = symbol:getSymbolTable()
    fileReader:close()
    return symbolTable
end

return SharedLibrarySymbol