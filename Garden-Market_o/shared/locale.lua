GFE_TEXT = {
    pt = {
        title = 'Market',
        h_buy = 'Comprar mercadorias', h_sell = 'Vender meus itens', h_manage = 'Cuidar da minha barraca',
        noperm = 'Sem permissão.',
        nomoney = 'Dinheiro insuficiente. Precisa de %s %s.',
        bought = 'Você comprou %d %s por %s %s.',
        soldout = '%s esgotou.',
        notenough = 'Só restam %d de %s.',
        noroom = 'Sem espaço no inventário.',
        listed = 'Você colocou %dx %s à venda por %s cada.',
        maxlist = 'Você já tem %d anúncios nesta barraca.',
        badprice = 'Preço inválido.',
        toohigh = 'Preço acima do máximo para %s (%s).',
        blocked = 'Este item não pode ser vendido no Market.',
        fixedprice = 'Este item tem preço fixo no Market.',
        deals = 'Moradores estão vendendo %d item(ns) desta barraca mais barato. Veja a etiqueta em cada item.',
        noitem = 'Você não tem esse item.',
        removed = 'Anúncio retirado: %dx %s voltaram para você.',
        collected = 'Você recebeu %s %s das suas vendas.',
        noModel = 'Modelo do prop não encontrado.', notOwner = 'Essa barraca não é sua.', ownerFull = 'Sua barraca já está cheia de produtos.', ownerNoItem = 'Você não tem esse item.',
        ownerPut = 'Você colocou %s %s na barraca.', ownerTill = 'Atenção: o caixa do dono anterior tinha %s %s.',
        nothing = 'Nada para receber.',
        sale = '%s comprou %dx %s seu. +%s %s para retirar no Market.',
        gone = 'Esse anúncio não está mais disponível.',
        own = 'Esse anúncio é seu.',
        restocked = 'Barracas reabastecidas.',
        saved = 'Salvo.',
        fee = 'Taxa de anúncio: %s %s.',
    },
    en = {
        title = 'Market',
        h_buy = 'Browse goods', h_sell = 'Sell my items', h_manage = 'Manage my stall',
        noperm = 'No permission.',
        nomoney = 'Not enough money. You need %s %s.',
        bought = 'You bought %d %s for %s %s.',
        soldout = '%s is sold out.',
        notenough = 'Only %d %s left.',
        noroom = 'No room in your inventory.',
        listed = 'You listed %dx %s for %s each.',
        maxlist = 'You already have %d listings at this stall.',
        badprice = 'Invalid price.',
        toohigh = 'Price above the maximum for %s (%s).',
        blocked = 'This item cannot be sold at the market.',
        fixedprice = 'This item has a fixed price at the Market.',
        deals = 'Residents are selling %d item(s) from this stall for less. Check the tag on each item.',
        noitem = 'You do not have that item.',
        removed = 'Listing removed: %dx %s returned to you.',
        collected = 'You collected %s %s from your sales.',
        noModel = 'Prop model not found.', notOwner = 'This stall is not yours.', ownerFull = 'Your stall is already full of products.', ownerNoItem = 'You do not have this item.',
        ownerPut = 'You put %s %s in the stall.', ownerTill = 'Heads up: the previous owner till had %s %s.',
        nothing = 'Nothing to collect.',
        sale = '%s bought %dx of your %s. +%s %s to collect at the market.',
        gone = 'That listing is no longer available.',
        own = 'That listing is yours.',
        restocked = 'Stalls restocked.',
        saved = 'Saved.',
        fee = 'Listing fee: %s %s.',
    },
}

function GFE_T(key, lang, ...)
    local t = GFE_TEXT[lang] or GFE_TEXT.pt
    local s = t[key] or GFE_TEXT.pt[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end

function GFE_L(v, lang)
    if type(v) == 'table' then return v[lang] or v.pt or v.en or '' end
    return v or ''
end
