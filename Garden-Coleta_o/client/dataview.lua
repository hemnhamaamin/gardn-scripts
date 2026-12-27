-- DataView mínimo para ler os dados dos eventos do jogo (GET_EVENT_DATA escreve no buffer).
-- O buffer é longo (128 bytes) para não ser uma string "curta" compartilhada pelo Lua.
DataView = {}
DataView.__index = DataView
function DataView.ArrayBuffer(length)
    length = math.max(length or 0, 128)
    return setmetatable({ blob = string.rep('\0', length - 1) .. '\1', length = length }, DataView)
end
function DataView:Buffer() return self.blob end
function DataView:SetInt32(offset, value)
    self.blob = self.blob:sub(1, offset) .. string.pack('<i4', value) .. self.blob:sub(offset + 5)
end
function DataView:GetInt32(offset) return (string.unpack('<i4', self.blob, offset + 1)) end
