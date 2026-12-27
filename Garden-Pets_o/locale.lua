-- ============================================================================
--  Garden Pets · textos do jogo / in-game texts (as telas têm os próprios textos em html/app.js)
-- ============================================================================
Locale = {
    pt = {
        lang_set = 'Idioma dos Pets: português.',
        no_money = 'Dinheiro insuficiente.', inv_full = 'Sem espaço no inventário.', no_perm = 'Sem permissão.', cooldown = 'Espere %ss.',
        need_item = 'Você precisa de: %s.', saved = 'Salvo.', none_near = 'Nenhum pet seu por perto.',
        -- loja / shop
        vip_only = 'A adoção é feita com a Coleira (VIP): encontre o bicho e use a coleira nele.', pet_died = '%s viveu seus dias e partiu. Descanse em paz.',
        pet_tired = 'Seu pet precisa descansar um pouco antes de fazer isso de novo.', steal_none = 'Ninguém por perto para furtar.', steal_ok = '%s voltou com alguma coisa na boca!',
        steal_fail = '%s foi pego no flagra e fugiu de mãos vazias.', sniff_none = '%s não sentiu nada de estranho por aqui.', sniff_found = '%s sentiu um cheiro e foi atrás de alguém!',
        adopted = '%s agora é seu! Use o Apito para chamar.', limit_owned = 'Você já tem %s pets (máximo).', limit_out = 'Já tem %s pets com você. Guarde um antes.',
        sold_out = 'Esse esgotou nesta rotação.', not_available = 'Não está disponível agora.', bought = 'Comprou %s× %s.', sold = 'Vendeu por $%s.',
        released = '%s voltou para a natureza.', transfer_ok = 'Você deu %s para %s.', transfer_got = 'Você ganhou o pet %s de %s.', transfer_far = 'A pessoa precisa estar perto.',
        transfer_full = 'A pessoa já tem pets demais.', renamed = 'Agora se chama %s.',
        -- pet
        called = '%s está vindo!', stored = '%s foi para casa.', fainted = '%s desmaiou! Reanime com o Tônico ou no Veterinário.', fainted_wait = '%s está desmaiado (%s min). Use o Tônico ou vá ao Veterinário.',
        revived = '%s acordou!', healed = '%s está melhor.', no_pet = 'Você não tem pets. Adote na Loja de Pets.',
        fed = '%s comeu.', drank = '%s bebeu água.', played = '%s se divertiu!', groomed = '%s ficou limpinho.',
        grumpy = '%s está de mau humor e não quis.', tired = '%s está cansado demais.', hungry = '%s está com fome!', thirsty = '%s está com sede!', dirty = '%s precisa de um banho.', bored = '%s está entediado.',
        level_up = '%s subiu para o nível %s!', grew = '%s cresceu um pouco.', adult = '%s virou adulto!',
        need_level = 'Precisa do nível %s.', cant = 'Esse bicho não faz isso.', no_birds = 'Pássaros não comem isso.', only_birds = 'Só pássaros.',
        trick_learned = '%s aprendeu: %s!', trick_progress = '%s · %s: %s%%', trick_unknown = '%s ainda não sabe esse truque.',
        treasure_start = '%s farejou algo! Siga ele.', treasure_found = '%s achou: %s!', treasure_lost = '%s perdeu o rastro.', treasure_cd = 'O faro precisa descansar (%s min).',
        guard_on = '%s está protegendo você.', hunt_go = '%s foi caçar!', no_players = 'Não dá para usar em jogadores.',
        fetch_need = 'Você precisa de uma Bola.', fetch_back = '%s trouxe a bola!',
        -- lugares / places
        place_title = 'Posicionar', place_keys = { 'colocar', 'girar', 'giro fino', 'altura', 'voltar' },
        place_limit = 'Você já colocou %s objetos (máximo).', place_ok = 'Colocado.', place_taken = 'Recolhido.',
        bowl_fill = 'Comedouro cheio (%s porções).', bowl_empty = 'O comedouro está vazio.', bed_sleep = '%s foi dormir.',
        cage_in = '%s entrou na gaiola.', cage_out = '%s saiu da gaiola.', cage_busy = 'Essa gaiola já tem um pássaro.',
        -- vet
        vet_done = 'Pronto! %s', vet_vaccine = '%s está vacinado por %s dias.',
        -- mira / aim
        aim_none = 'Mire em algo', aim_here = 'Aqui', t_animal = 'Animal', t_person = 'Pessoa', t_player = 'Jogador',
        k_send = 'mandar', k_back = 'voltar', k_throw = 'jogar',
        -- ALT
        alt_pet = 'Carinho', alt_feed = 'Dar ração', alt_water = 'Dar água', alt_play = 'Brincar', alt_follow = 'Seguir', alt_stay = 'Ficar', alt_wheel = 'Roda do pet', alt_sheet = 'Ficha',
        alt_brush = 'Escovar', alt_bowl_fill = 'Encher o comedouro', alt_bowl_eat = 'Mandar comer', alt_bed = 'Mandar dormir', alt_pick = 'Recolher',
        alt_cage_in = 'Pôr na gaiola', alt_cage_out = 'Tirar da gaiola', alt_shoulder = 'No ombro', alt_fly = 'Voar',
        alt_off_shoulder = 'Descer do ombro', alt_fit = 'Ajustar no ombro', shoulder_saved = 'Posição no ombro salva para %s.',
        fit_title = 'Ajustar no ombro', fit_fb = 'frente / trás', fit_lr = 'lados', fit_ud = 'subir / descer', fit_rot = 'girar', fit_fine = 'fino', fit_reset = 'padrão', fit_save = 'salvar', fit_cancel = 'cancelar',
        alt_tame = 'Conquistar', stray_tag = 'De rua', stray_none = 'Nenhum bicho por perto. Chegue bem pertinho dele.', stray_cant = 'Esse bicho não dá pra adotar.',
        stray_gone = 'Esse pet de rua já foi embora.', stray_busy = 'Alguém já está tentando conquistar esse pet.', stray_need_collar = 'Você precisa de uma %s (Loja de Pets).',
        stray_fled = 'Ele se assustou e fugiu...', stray_tamed = '%s agora é seu! Cuide bem dele.', stray_spawned = 'Um %s de rua apareceu por perto.',
        shelter_only_rescued = 'O abrigo só recebe pets resgatados da rua.', shelter_full = 'O abrigo está cheio. Espere uma família levar alguém.', shelter_given = '%s está no abrigo esperando uma família.',
        shelter_paid = '%s foi adotado por uma família! Você recebeu $%s.', shelter_paid_later = 'Seus pets foram adotados enquanto você estava fora. Você recebeu $%s.',
    },
    en = {
        lang_set = 'Pets language: English.',
        no_money = 'Not enough money.', inv_full = 'No room in your inventory.', no_perm = 'No permission.', cooldown = 'Wait %ss.',
        need_item = 'You need: %s.', saved = 'Saved.', none_near = 'None of your pets is nearby.',
        vip_only = 'Adoption is done with the Collar (VIP): find the animal and use the collar on it.', pet_died = '%s lived its days and passed away. Rest in peace.',
        pet_tired = 'Your pet needs to rest before doing that again.', steal_none = 'Nobody nearby to steal from.', steal_ok = '%s came back with something in its mouth!',
        steal_fail = '%s got caught and ran off empty-mouthed.', sniff_none = '%s smelled nothing odd around here.', sniff_found = '%s caught a scent and went after someone!',
        adopted = '%s is yours now! Use the Whistle to call it.', limit_owned = 'You already have %s pets (max).', limit_out = 'You already have %s pets out. Store one first.',
        sold_out = 'Sold out this rotation.', not_available = 'Not available right now.', bought = 'Bought %s× %s.', sold = 'Sold for $%s.',
        released = '%s went back to the wild.', transfer_ok = 'You gave %s to %s.', transfer_got = 'You got the pet %s from %s.', transfer_far = 'They need to be close.',
        transfer_full = 'They already have too many pets.', renamed = 'Now called %s.',
        called = '%s is coming!', stored = '%s went home.', fainted = '%s fainted! Revive with the Tonic or at the Vet.', fainted_wait = '%s is fainted (%s min). Use the Tonic or go to the Vet.',
        revived = '%s woke up!', healed = '%s feels better.', no_pet = 'You have no pets. Adopt one at the Pet Shop.',
        fed = '%s ate.', drank = '%s drank some water.', played = '%s had fun!', groomed = '%s is all clean.',
        grumpy = '%s is grumpy and refused.', tired = '%s is too tired.', hungry = '%s is hungry!', thirsty = '%s is thirsty!', dirty = '%s needs a bath.', bored = '%s is bored.',
        level_up = '%s reached level %s!', grew = '%s grew a little.', adult = '%s is an adult now!',
        need_level = 'Needs level %s.', cant = 'This animal cannot do that.', no_birds = 'Birds do not eat that.', only_birds = 'Birds only.',
        trick_learned = '%s learned: %s!', trick_progress = '%s · %s: %s%%', trick_unknown = '%s does not know that trick yet.',
        treasure_start = '%s smelled something! Follow it.', treasure_found = '%s found: %s!', treasure_lost = '%s lost the trail.', treasure_cd = 'The nose needs a rest (%s min).',
        guard_on = '%s is guarding you.', hunt_go = '%s went hunting!', no_players = 'Cannot be used on players.',
        fetch_need = 'You need a Ball.', fetch_back = '%s brought the ball back!',
        place_title = 'Place', place_keys = { 'place', 'rotate', 'fine turn', 'height', 'back' },
        place_limit = 'You already placed %s objects (max).', place_ok = 'Placed.', place_taken = 'Picked up.',
        bowl_fill = 'Bowl filled (%s portions).', bowl_empty = 'The bowl is empty.', bed_sleep = '%s went to sleep.',
        cage_in = '%s went into the cage.', cage_out = '%s left the cage.', cage_busy = 'That cage already has a bird.',
        vet_done = 'Done! %s', vet_vaccine = '%s is vaccinated for %s days.',
        aim_none = 'Aim at something', aim_here = 'Here', t_animal = 'Animal', t_person = 'Person', t_player = 'Player',
        k_send = 'send', k_back = 'back', k_throw = 'throw',
        alt_pet = 'Pet', alt_feed = 'Feed', alt_water = 'Give water', alt_play = 'Play', alt_follow = 'Follow', alt_stay = 'Stay', alt_wheel = 'Pet wheel', alt_sheet = 'Record',
        alt_brush = 'Brush', alt_bowl_fill = 'Fill the bowl', alt_bowl_eat = 'Send to eat', alt_bed = 'Send to sleep', alt_pick = 'Pick up',
        alt_cage_in = 'Put in the cage', alt_cage_out = 'Take out of the cage', alt_shoulder = 'On the shoulder', alt_fly = 'Fly',
        alt_off_shoulder = 'Off the shoulder', alt_fit = 'Adjust on shoulder', shoulder_saved = 'Shoulder spot saved for %s.',
        fit_title = 'Adjust on shoulder', fit_fb = 'front / back', fit_lr = 'sides', fit_ud = 'up / down', fit_rot = 'rotate', fit_fine = 'fine', fit_reset = 'default', fit_save = 'save', fit_cancel = 'cancel',
        alt_tame = 'Win over', stray_tag = 'Stray', stray_none = 'No animal close by. Get right next to it.', stray_cant = 'That animal cannot be adopted.',
        stray_gone = 'That stray is gone.', stray_busy = 'Someone is already trying to win that stray over.', stray_need_collar = 'You need a %s (Pet Shop).',
        stray_fled = 'It got scared and ran away...', stray_tamed = '%s is yours now! Take good care of it.', stray_spawned = 'A stray %s showed up nearby.',
        shelter_only_rescued = 'The shelter only takes rescued strays.', shelter_full = 'The shelter is full. Wait for a family to take someone.', shelter_given = '%s is at the shelter waiting for a family.',
        shelter_paid = '%s was adopted by a family! You got $%s.', shelter_paid_later = 'Your pets were adopted while you were away. You got $%s.',
    },
}

function LT(lang, key, ...)
    local t = Locale[lang] or Locale[Config.Language] or Locale.pt
    local s = t[key] or Locale.pt[key] or key
    if type(s) == 'string' and select('#', ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end

-- rótulo bilíngue {pt=,en=} / bilingual label
function LL(v, lang)
    if type(v) ~= 'table' then return tostring(v or '') end
    return v[lang or Config.Language] or v.pt or v.en or ''
end
