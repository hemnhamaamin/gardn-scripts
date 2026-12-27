-- Garden Studios · nome oficial / store name
-- A pasta termina em _o, mas os outros scripts chamam exports['Garden-MercadoNoturno']. Este arquivo registra cada export nos dois nomes.
-- The folder ends in _o, but other scripts call exports['Garden-MercadoNoturno']. This file registers every export under both names.
local NAME, base = 'Garden-MercadoNoturno', exports
exports = setmetatable({}, {
    __index = function(_, k) return base[k] end,
    __newindex = function(_, k, v) base[k] = v end,
    __call = function(_, name, fn)
        base(name, fn)
        AddEventHandler(('__cfx_export_%s_%s'):format(NAME, name), function(setCB) setCB(fn) end)
    end,
})
