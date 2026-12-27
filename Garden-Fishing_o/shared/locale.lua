GF_L = {
    pt = {
        prompt = 'Loja de Pesca', buy_ok = 'Você comprou %dx %s', sell_ok = 'Você vendeu %d peixe(s) por $%.2f',
        no_money = 'Dinheiro insuficiente', inv_full = 'Sem espaço no inventário', nothing = 'Nada pra vender',
        too_far = 'Você está longe da loja', blip = 'Loja de Pesca',
    },
    en = {
        prompt = 'Fishing Shop', buy_ok = 'You bought %dx %s', sell_ok = 'You sold %d fish for $%.2f',
        no_money = 'Not enough money', inv_full = 'No room in your inventory', nothing = 'Nothing to sell',
        too_far = 'You are too far from the shop', blip = 'Fishing Shop',
    },
}
function GF_T(k, ...)
    local d = GF_L[Config.Language] or GF_L.pt
    local s = d[k] or GF_L.pt[k] or k
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
function GF_Name(t) return type(t) == 'table' and (t[Config.Language] or t.pt) or tostring(t) end
