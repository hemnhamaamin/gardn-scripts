-- ============================================================================
--  Garden-Radio · cliente: programa do ESTÚDIO (site) nos postes e rádios de mesa
--   client: STUDIO (website) program on posts and table radios
--   Rádios de mesa: o som já sai pelo modo "music" (client/radio.lua + html).
--   Postes: aqui calcula o quanto se ouve do poste mais perto (com sinal).
--   Locutor ao vivo nos postes: o programa fica mudo enquanto ele fala.
-- ============================================================================
GRD = GRD or {}

-- o programa está no ar para este destino? / is the program on air for this target?
function GRD.progOn(dest)
    local p = GRD.station and GRD.station.prog
    if not p or not p.url then return false end
    if not p.loop and (p.dur or 0) > 0 and GRD.serverTime() > (p.t0 or 0) + p.dur + 1 then return false end
    return p.dest == 'tudo' or p.dest == dest
end

local function postLevel(pc)
    local best, sig = 0, 100
    for _, p in pairs(GRD.Points) do
        if p.type == 'poste' then
            local r = p.radius or Config.Post.Radius
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < r then
                local s = GRD.signal(p.x, p.y)
                if s > 0 then
                    local f = 1.0 - (d / r) ^ 2
                    if f > best then best, sig = f, s end
                end
            end
        end
    end
    return best, sig
end

CreateThread(function()
    local last = ''
    while true do
        local lvl, weak = 0.0, false
        if GRD.progOn('postes') then
            local l = GRD.live
            if not (l and l.posts) then   -- ao vivo nos postes tem prioridade / live on posts wins
                local f, s = postLevel(GetEntityCoords(PlayerPedId()))
                lvl, weak = f, s < Config.Antenna.Weak
            end
        end
        local sig = ('%.2f%s'):format(lvl, tostring(weak))
        if sig ~= last then
            last = sig
            SendNUIMessage({ action = 'progpost', level = lvl, weak = weak, master = (Config.Estudio or {}).Volume or 0.6 })
        end
        Wait(lvl > 0 and 300 or 900)
    end
end)
