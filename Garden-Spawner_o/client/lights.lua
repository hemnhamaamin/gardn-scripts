-- ===========================================================================
--  Garden Spawner · Garden Studios
--  Luz sem vazar
--  O brilho (corona) da luz original dos lampiões atravessa a parede quando
--  o prop fica colado nela. Com "Luz sem vazar" ligado no objeto, a luz do
--  prop é zerada e o script desenha uma luz própria no lugar (sem corona).
--  Vale para a cena do editor e para os Mapas ao vivo.
-- ===========================================================================

local NL = {}          -- [entity] = tabela lights do registro
GS.noLeak = NL

local DEF_COLOR = { r = 255, g = 176, b = 96 }

local function drawLight(x, y, z, r, g, b, range, power)
    -- DRAW_LIGHT_WITH_RANGE
    Citizen.InvokeNative(0xD2D9E04C0DF927F4, x, y, z, r, g, b, range, power)
end

local function camCoord()
    -- GET_FINAL_RENDERED_CAM_COORD
    return Citizen.InvokeNative(0x5352E025EC2B416F, Citizen.ResultAsVector())
end

-- Chamado ao criar/atualizar um objeto (editor e mapas ao vivo)
function GS.noLeakApply(ent, l)
    if not ent or ent == 0 then return end
    if type(l) == 'table' and l.noleak then
        U.setLightsIntensity(ent, 0.0)
        NL[ent] = l
    elseif NL[ent] then
        NL[ent] = nil
        -- devolve a luz original do prop (ou a intensidade ajustada)
        U.setLightsIntensity(ent, (type(l) == 'table' and l.intensity) or 1.0)
    end
end

-- Laço de desenho (cada frame só quando tem luz perto)
CreateThread(function()
    while true do
        local wait = 400
        if next(NL) then
            local cam = camCoord()
            for ent, l in pairs(NL) do
                if DoesEntityExist(ent) then
                    local p = GetEntityCoords(ent)
                    if #(p - cam) < (tonumber(l.dist) or 120.0) and IsEntityVisible(ent) then
                        wait = 0
                        local c = l.color or DEF_COLOR
                        drawLight(p.x, p.y, p.z + (tonumber(l.oz) or 0.3),
                            math.floor(c.r or 255), math.floor(c.g or 176), math.floor(c.b or 96),
                            (tonumber(l.range) or 6.0) + 0.0, (tonumber(l.power) or 4.0) + 0.0)
                    end
                else
                    NL[ent] = nil
                end
            end
        end
        Wait(wait)
    end
end)

-- O jogo pode religar a luz do prop quando ele volta a carregar: reaplica de tempos em tempos
CreateThread(function()
    while true do
        Wait(1500)
        for ent in pairs(NL) do
            if DoesEntityExist(ent) then U.setLightsIntensity(ent, 0.0) end
        end
    end
end)
