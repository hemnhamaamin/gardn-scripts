-- Garden-Comando · caixinha de comandos no lugar do chat (nada é exibido)
local open, opening = false, false
local commands = {}   -- [name] = help

local function L() return Config.Text[Config.Language] or Config.Text.pt end

-- eventos do chat antigo: aceitos e ignorados (nada aparece na tela)
for _, ev in ipairs({ 'chatMessage', 'chat:addTemplate', 'chat:addMessage', 'chat:addMode', 'chat:removeMode', 'chat:clear', '__cfx_internal:serverPrint' }) do
  RegisterNetEvent(ev)
  AddEventHandler(ev, function() end)
end
exports('addMessage', function() end)

-- sugestões: só a lista do config (+ comandos do Painel do Tester para a staff)
local RSGCore = nil
CreateThread(function()
  if GetResourceState('Garden-UI') == 'started' then RSGCore = GardenCore end
end)

local function started(prefix)
  if not prefix then return true end
  if GetResourceState(prefix) == 'started' then return true end
  for i = 0, GetNumResources() - 1 do
    local r = GetResourceByFindIndex(i)
    if r and r:sub(1, #prefix) == prefix and GetResourceState(r) == 'started' then return true end
  end
  return false
end

local function myJob()
  local pd = RSGCore and RSGCore.Functions.GetPlayerData() or nil
  return pd and pd.job and pd.job.name or nil
end

local function has(list, v) for _, x in ipairs(list or {}) do if x == v then return true end end return false end

local function staffCommands()
  local src = LoadResourceFile('Garden-TesterPanel', 'shared/commands.lua')
  if not src then return {} end
  local env = setmetatable({}, { __index = _G })
  local fn = load(src, 'tp_commands', 't', env)
  if not fn or not pcall(fn) or type(env.GP_Commands) ~= 'table' then return {} end
  local out = {}
  for _, block in ipairs(env.GP_Commands) do
    if block.res ~= 'Garden-Nome' and started(block.res) then
      for _, c in ipairs(block.cmds or {}) do out[#out + 1] = { cmd = c.cmd, pt = c.pt, en = c.en } end
    end
  end
  return out
end

local function sendSuggestions()
  local lang, job = Config.Language, myJob()
  local seen, list = {}, {}
  local function add(c)
    if not c.cmd or seen[c.cmd] then return end
    seen[c.cmd] = true
    list[#list + 1] = { name = '/' .. c.cmd, help = (lang == 'en' and c.en or c.pt) or '' }
  end
  for _, c in ipairs(Config.Player) do
    if started(c.res) and (not c.jobs or has(c.jobs, job)) then add(c) end
  end
  if job and has(Config.StaffJobs, job) then
    for _, c in ipairs(staffCommands()) do add(c) end
  end
  SendNUIMessage({ type = 'suggestions', list = list })
end

-- eventos de sugestão dos outros scripts: aceitos, mas não entram na lista
for _, ev in ipairs({ 'chat:addSuggestion', 'chat:addSuggestions', 'chat:removeSuggestion' }) do
  RegisterNetEvent(ev)
  AddEventHandler(ev, function() end)
end
exports('addSuggestion', function() end)

local pending = false
local function refresh()
  if pending then return end
  pending = true
  SetTimeout(1500, function() pending = false sendSuggestions() end)
end

AddEventHandler('onClientResourceStart', refresh)
AddEventHandler('onClientResourceStop', refresh)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', refresh)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', refresh)

RegisterNUICallback('loaded', function(_, cb)
  SendNUIMessage({ type = 'config', text = L(), max = Config.MaxSuggestions, history = Config.History })
  refresh()
  cb('ok')
end)

local waitRelease = false

local function closeBox()
  open, opening = false, false
  waitRelease = true
  SetNuiFocusKeepInput(false)
  SetNuiFocus(false, false)
end

RegisterNUICallback('submit', function(data, cb)
  closeBox()
  local msg = tostring(data and data.message or ''):gsub('^%s+', ''):gsub('%s+$', '')
  if msg ~= '' then
    if msg:sub(1, 1) == '/' then msg = msg:sub(2) end
    if msg ~= '' then ExecuteCommand(msg) end
  end
  cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
  closeBox()
  cb('ok')
end)

local T = `INPUT_MP_TEXT_CHAT_ALL`

CreateThread(function()
  SetTextChatEnabled(false)
  SetNuiFocus(false, false)
  while true do
    Wait(0)
    if open and not opening then
      -- caixinha aberta: teclado vai pra caixinha, mouse continua girando a câmera
      DisableAllControlActions(0)
      EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
      EnableControlAction(0, `INPUT_LOOK_LR`, true)
      EnableControlAction(0, `INPUT_LOOK_UD`, true)
      if IsPauseMenuActive() then
        SendNUIMessage({ type = 'close' })
        closeBox()
      end
    else
      if waitRelease then
        if not IsControlPressed(0, T) and not IsDisabledControlPressed(0, T) then waitRelease = false end
      elseif not open and not IsPauseMenuActive() and IsControlPressed(0, T) then
        open, opening = true, true
      end
      if opening and not IsControlPressed(0, T) then
        opening = false
        SendNUIMessage({ type = 'open' })
        SetNuiFocus(true, false)
        SetNuiFocusKeepInput(true)
      end
    end
  end
end)
