-- ============================================================================
--  Garden Spawner · estado do editor
-- ============================================================================
GS = GS or {}

GS.S = {
    open = false,
    allowed = false,
    noLimit = false,

    -- câmera
    cam = nil,
    camPos = vector3(0.0, 0.0, 0.0),
    camPitch = 0.0,
    camYaw = 0.0,
    fov = Config.Camera.Fov,
    speedIndex = Config.Camera.DefaultSpeed,
    keys = {},
    fovHorizontal = false,
    aspect = 16 / 9,

    -- mouse (0..1 na tela) e o que está embaixo dele
    cursor = { x = 0.5, y = 0.5, inside = false },
    hit = { ok = false, pos = vector3(0.0, 0.0, 0.0), normal = vector3(0.0, 0.0, 1.0), ent = 0 },
    hoverEnt = 0,

    -- projeto
    db = {},          -- uid -> registro
    handles = {},     -- uid -> entidade
    byHandle = {},    -- entidade -> uid
    order = {},       -- lista de uids na ordem de criação
    nextUid = 1,
    deleted = {},     -- objetos do mapa apagados { model, name, x, y, z }
    layers = { { id = 'default', name = 'Padrão', visible = true, locked = false } },
    activeLayer = 'default',
    projectName = '',
    dirty = false,

    -- seleção
    sel = {},         -- lista de uids
    selSet = {},      -- uid -> true
    active = nil,     -- uid ativo (o último clicado)

    -- ferramentas
    tool = 'select',  -- select | place | eyedrop | measure | fill
    place = {
        items = nil,  -- { {kind, model, name, off = vec, rot = vec} }
        yaw = 0.0,
        align = 'up', -- up | normal
        wall = true,
        randomYaw = false,
        ghosts = {},
        source = nil, -- 'catalog' | 'kit' | 'paste' | 'import'
        label = '',
    },
    snap = { on = false, move = 0.25, rot = 15.0 },
    gizmo = nil,      -- estado do arraste atual
    measure = { a = nil, b = nil },
    fill = { points = {}, preview = {}, params = nil },
    showLabels = false,
    clipboard = nil,
    preview = nil,    -- prévia 3D do catálogo { ent, model }
    eyedrop = nil,
}

GS.dirtyDb = false   -- a lista da cena precisa ser reenviada para a interface
GS.dirtySel = false  -- o painel de propriedades precisa ser reenviado

function GS.markDb() GS.dirtyDb = true; GS.dirtySel = true; GS.S.dirty = true end
function GS.markSel() GS.dirtySel = true end

function GS.layerById(id)
    for _, l in ipairs(GS.S.layers) do
        if l.id == id then return l end
    end
    return nil
end

function GS.isLayerVisible(id)
    local l = GS.layerById(id or 'default')
    return not l or l.visible
end

function GS.isLayerLocked(id)
    local l = GS.layerById(id or 'default')
    return l and l.locked or false
end

function GS.count()
    local n = 0
    for _ in pairs(GS.S.db) do n = n + 1 end
    return n
end
