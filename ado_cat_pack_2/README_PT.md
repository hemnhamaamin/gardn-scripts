# ADO Cat Pack 2 — `ado_cat_pack_2`

Doze pelagens para o ped de gato doméstico **`a_c_cat_01`**
(hash JOAAT `0x573201B8`, decodificado offline a partir da lista de peds):
Salt and Pepper (Sal e Pimenta), Bengal, Cinnamon (Canela), Ghost Black
(Preto Fantasma), Dilute Calico (Calico Diluído) e Tuxedo — cada uma em
versão de pelo curto e pelo longo — mais três objetos colocáveis
(`ado_cat2_bowl`, `ado_cat2_post`, `ado_cat2_bed`).

> **Leia a caixa de status primeiro.** Esta versão é honesta sobre o que
> está pronto e o que não está. Nada abaixo está marcado como "verificado
> no servidor" até o dono testar em um servidor RedM build 1491.

## Status (build offline; teste ao vivo parcial em 2026-12-30)

| Parte | Estado | Evidência |
|---|---|---|
| Texturas de pelagem (12 × 512² BC1, cadeias de mip completas) | **CONSTRUÍDO** | Pintadas proceduralmente em `ado_cat_pack_2_source/coats/`; compiladas para `stream/ado_cat2_coats.ytd` por um escritor YTD RDR2 em Python puro, portado das regras de layout publicadas do openRAGE; o arquivo é reaberto e validado (`checks/inspection.log`) |
| Texturas difusas dos objetos (tigela / poste / cama) | **CONSTRUÍDO** | `stream/ado_cat2_bowl.ytd`, `ado_cat2_post.ytd`, `ado_cat2_bed.ytd` (mesmo escritor, reabertura OK) |
| Malhas dos objetos (fonte) | **CONSTRUÍDO (fonte)** | OBJ + PNG editáveis em `ado_cat_pack_2_source/props/` nos tamanhos especificados |
| Metadados de outfit (XML fonte, 3 vanilla + 12 novos) | **CONSTRUÍDO (fonte)** | `ado_cat_pack_2_source/meta/a_c_cat_01.ymt.xml`, gerado a partir do template vanilla exportado pelo dono; outfits vanilla 0–2 preservados |
| Metadados de outfit (**binário `.ymt`**) | **BLOQUEADO** | Ver "Status da construção — o que está bloqueado e por quê" |
| Binários dos objetos (`.ydr`, `.ytyp`) | **CONCLUÍDO (integrado)** | `.ydr` compilados (RSC8 v162), conjuntos `.ytd` de quatro mapas e um `.ytyp` em XML bruto integrados de `hemnhamaamin/ado-cat-pack-2` e reverificados offline; arquétipos registrados via `DLC_ITYP_REQUEST`. Spawn ao vivo **PENDENTE AO VIVO**; objetos sem colisão por design |
| Carregamento standalone no RedM | **CARREGA (testado pelo dono, b1491)** | O recurso carrega e o `a_c_cat_01` surge; precisa da linha `rdr3_warning` no manifesto (corrigido na v2.0.1 — apague cópias antigas sem ela). Os índices 3–14 ficam inertes até o `.ymt` compilado ser registrado (BLOQUEADO acima); os arquétipos dos objetos estão registrados (spawn ao vivo **PENDENTE AO VIVO**); o comportamento em jogo das 12 pelagens é **PENDENTE AO VIVO** |
| Coexistência com o Cat Pack 1 v1.0.2 | **NÃO TESTADO** | O Cat Pack 1 não está neste repositório; procedimento abaixo |
| Recurso de teste (`/adocat …`) | **CONSTRUÍDO (código)** | Lua com sintaxe verificada; comportamento em jogo **PENDENTE AO VIVO** |

## Instalação (standalone)

0. Se uma cópia antiga já estiver instalada (ex.: pasta duplicada como
   `ado_cat_pack_2 (1)`), apague-a primeiro — mantenha exatamente uma
   cópia. Cópias antigas não têm a linha `rdr3_warning` e falham ao
   carregar no RedM atual.
1. Copie a pasta `ado_cat_pack_2` para a sua pasta de recursos.
2. No `server.cfg`, adicione exatamente:
   ```
   ensure ado_cat_pack_2
   ```
   (o nome da pasta e a linha de start coincidem).
3. Reinicie o servidor (ou `ensure ado_cat_pack_2` no console). Os
   clientes baixam os dicionários `.ytd` automaticamente.

Nenhum framework, VORP, loja ou banco de dados é necessário. O pacote
base não tem scripts de gameplay além de um pequeno arquivo client que
expõe uma export (ver "Selecionando uma pelagem").

### Remoção / restauração

1. Remova a linha `ensure ado_cat_pack_2` (ou `stop ado_cat_pack_2`).
2. Apague a pasta `ado_cat_pack_2`.
3. O jogo volta aos seus outfits vanilla de `a_c_cat_01` (0–2) e os gatos
   ambientes se comportam exatamente como antes do pacote. Nenhum arquivo
   do jogo foi modificado: tudo o que este pacote adiciona fica dentro da
   sua própria pasta.

## As doze pelagens

A ordem abaixo é a ordem de apresentação da fileira frontal. **Os índices
são as posições planejadas no array de outfits ADO2** (os três outfits
vanilla mantêm os índices 0–2; os ADO2 foram acrescentados depois deles
na fonte XML). Eles só se tornam os índices numéricos reais quando esse
XML for compilado para o `.ymt` binário (atualmente BLOQUEADO — ver
abaixo) e estão marcados como **planejados / derivados offline,
PENDENTES AO VIVO** em todo este pacote. Nunca adivinhe um índice a
partir de uma captura de tela; a tabela autoritativa será regenerada a
partir do arquivo compilado quando ele existir (`checks/outfits.csv`
será atualizado então).

| # (planejado) | Chave ADO | Nome de exibição | Pelo | Drawable da cabeça | Textura albedo (em `ado_cat2_coats.ytd`) | SLOD |
|---|---|---|---|---|---|---|
| 3 | `salt_short` | Sal e Pimenta (Curto) | curto | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_salt_short_ab` | — |
| 4 | `salt_fluffy` | Sal e Pimenta (Longo) | longo | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_salt_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 5 | `bengal_short` | Bengal (Curto) | curto | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_bengal_short_ab` | — |
| 6 | `bengal_fluffy` | Bengal (Longo) | longo | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_bengal_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 7 | `cinnamon_short` | Canela (Curto) | curto | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_cinnamon_short_ab` | — |
| 8 | `cinnamon_fluffy` | Canela (Longo) | longo | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_cinnamon_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 9 | `ghost_short` | Preto Fantasma (Curto) | curto | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_ghost_short_ab` | — |
| 10 | `ghost_fluffy` | Preto Fantasma (Longo) | longo | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_ghost_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 11 | `calico_short` | Calico Diluído (Curto) | curto | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_calico_short_ab` | — |
| 12 | `calico_fluffy` | Calico Diluído (Longo) | longo | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_calico_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 13 | `tuxedo_short` | Tuxedo (Curto) | curto | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_tuxedo_short_ab` | — |
| 14 | `tuxedo_fluffy` | Tuxedo (Longo) | longo | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_tuxedo_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |

Compartilhado por todos os outfits (assets vanilla inalterados,
referenciados por nome/hash nos metadados): drawable do corpo
`TzTWdGA_0xCC8D3D37` (olhos, `a_c_cat_01_task_000_c0_000_*`), drawable de
dentes/boca `FeQjTEA_0x477D98C6` (`a_c_cat_01_teef_000_c0_000_*`), normal/
material da cabeça (`a_c_cat_01_head_000_c0_000_nm`, material
`RDEMlXA_0x3AC11D65`) e a textura de ruído de pelo. Nenhuma textura ou
binário vanilla é enviado neste ZIP; esses nomes são resolvidos nos
dicionários do próprio jogo em tempo de execução.

Como a escolha dos drawables curto/longo foi derivada (evidência
offline): as larguras frontais decodificadas do YDD são EIrDKDA
0,1504 m < dQvNnCA 0,1530 m < BuRZpAA 0,1550 m, e os outfits vanilla
combinam EIrDKDA sem SLOD e BuRZpAA com `RgVWOBA_0xFFF69AE6`. Aqui usa-se
o par mais estreito/mais largo, com **confirmação visual PENDENTE AO
VIVO** (ver a prévia de silhuetas no arquivo fonte). O terceiro drawable
de cabeça (dQvNnCA) não é usado pelos outfits ADO2.

Resumo visual das pelagens (valores sRGB de trabalho do brief; ajuste
final após a primeira olhada ao vivo): Salt — mármore preto quebrado,
peito escuro, patas dianteiras claras. Bengal — dourado-mel, rosetas
abertas escuras, listras nas bochechas, pulseiras nas patas dianteiras.
Canela — marrom-avermelhado quente, babador marfim amplo, focinho branco,
pontas brancas curtas nos dedos. Preto Fantasma — carvão quase preto com
barras de fumaça de baixo contraste reveladas pela luz rasante. Calico
Diluído — base marfim, capa cinza-azulada assimétrica e manta no ombro,
ilhas damasco pálidas. Tuxedo — jaqueta preta, peito branco em escudo,
faixa branca no focinho, quatro meias brancas, cauda totalmente escura.
As versões de pelo longo mantêm o mesmo rosto/marcas/patas e adicionam
volume pelo drawable de pelo mais largo, além de mechas mais longas na
textura (a diferença de forma aparece na prévia de silhuetas).

## Selecionando uma pelagem

Com um `.ymt` compilado e verificado instalado, qualquer menu de ped,
spawner ou script compatível pode usar:

```lua
-- export (retorna true + info da pelagem, ou false + motivo)
exports.ado_cat_pack_2:ApplyAdoCat(ped, 'bengal_fluffy')

-- ou a forma de evento
TriggerEvent('ado_cat_pack_2:apply', ped, 'bengal_fluffy')
```

`ApplyAdoCat` veste somente o ped que você passar. Ele valida que o ped é
um gato `a_c_cat_01` e que a chave existe, depois chama o native de
preset de outfit (`_EQUIP_META_PED_OUTFIT_PRESET`, `0x77FF8D35EEC6BBC4` —
pista de pesquisa do brief; **verifique assinatura/resultado ao vivo**
antes de depender dele em produção). Ele nunca muda o modelo do jogador
nem mira gatos ambientes.

### Auxiliar de teste (recurso separado, fora do start de produção)

`ado_cat_pack_2_tester` é um recurso de teste standalone. Conceda acesso
no `server.cfg`:

```
add_ace group.admin adocat.test allow
add_principal identifier.<sua-license> group.admin
```

Inicie-o apenas durante os testes (`ensure ado_cat_pack_2_tester`) e então:

```
/adocat list                       mostra chaves e o mapeamento planejado
/adocat show bengal_short          gera (ou reveste) um gato de teste
/adocat show bengal_fluffy         troca o mesmo gato para o seu par
/adocat lineup short               seis pelagens curtas na ordem de referência
/adocat lineup fluffy              seis pelagens longas na ordem de referência
/adocat pair ghost                 Preto Fantasma curto + longo juntos
/adocat props                      coloca os três objetos uma vez
/adocat clear                      remove somente as entidades do tester
```

A geração é verificada no servidor contra a ACE `adocat.test`;
`/adocat clear` e a limpeza ao parar o recurso só apagam entidades que
este tester criou.

## Objetos

| Objeto | Tamanho (malha fonte) | Textura na versão | Status do binário |
|---|---|---|---|
| `ado_cat2_bowl` | Ø 18,2 cm × 5,2 cm, interior oco real | `stream/ado_cat2_bowl.ytd` (`ado_cat2_bowl_ab`) | `.ydr` + arquétipo **CONCLUÍDO** (integrado; spawn ao vivo PENDENTE AO VIVO) |
| `ado_cat2_post` | base quadrada 36 cm × 58 cm de altura, poste com corda de sisal | `stream/ado_cat2_post.ytd` (`ado_cat2_post_ab`) | `.ydr` + arquétipo **CONCLUÍDO** (integrado; spawn ao vivo PENDENTE AO VIVO) |
| `ado_cat2_bed` | almofada oval 56 × 43 × 11 cm, borda elevada, centro afundado | `stream/ado_cat2_bed.ytd` (`ado_cat2_bed_ab`) | `.ydr` + arquétipo **CONCLUÍDO** (integrado; spawn ao vivo PENDENTE AO VIVO) |

As fontes editáveis (OBJ + PNG + limites) estão em
`ado_cat_pack_2_source/props/`. Os objetos são independentes dos gatos e
de qualquer script de pet; nenhuma gameplay de comer/coçar/dormir é
necessária (nem fornecida) para usá-los após a exportação.

## Usando junto com o Cat Pack 1 v1.0.2

**Status: NÃO TESTADO** — o Cat Pack 1 não está neste repositório, então
sua versão instalada e a posse dos metadados não puderam ser verificadas
aqui. Procedimento quando você testar:

1. Confirme que o Cat Pack 1 instalado é realmente o v1.0.2 e anote qual
   recurso registra os metadados de gato dele (`PED_METADATA_FILE`). Dois
   recursos não devem registrar um arquivo de metadados para o mesmo ped:
   a ordem de start **não** mescla listas de outfits — o registro
   posterior vence e as pelagens do pacote anterior quebram em silêncio.
2. Modo standalone (só este pacote): `ensure ado_cat_pack_2`, Cat Pack 1
   parado. Outfits vanilla 0–2 mais ADO2 3–14 ficam selecionáveis.
3. Modo combinado: construa **um** `a_c_cat_01.ymt` combinado cujo array
   de outfits seja [vanilla 0–2, pelagens do Cat Pack 1 na ordem
   original, pelagens ADO2] a partir dos XMLs editáveis dos dois pacotes,
   registre esse único arquivo a partir de um recurso e pare o registro
   de metadados do outro pacote. Regenere a tabela de índices a partir
   do arquivo combinado compilado — nunca reutilize números de nenhum
   dos builds standalone.
4. Nunca envie o pacote de um criador dentro do ZIP do outro, e nunca
   faça os clientes dependerem dos assets de outro pacote. Após combinar,
   confira se cada pelagem do Cat Pack 1 continua resolvendo para o seu
   gato original (o checklist ao vivo abaixo tem essa etapa).

## Status da construção — o que está bloqueado e por quê

Última etapa concluída: **geração de texturas + compilação YTD RDR2 +
verificação offline** (ver `checks/`). Resta uma etapa de exportação — os metadados do ped
(`.ymt`) — e ela precisa de uma ferramenta que não existe no sandbox offline
(sem Rust/.NET, sem Blender/Sollumz, sem CodeWalker, e o proxy do sandbox
bloqueia downloads de binários de releases — só repositórios-fonte são
alcançáveis). Os arquivos exatos a entregar, as opções de conjunto de
texturas para o `.ymt` e o trecho de registro no manifesto estão em
`ado_cat_pack_2_source/meta/MISSING_ASSETS.md`; o checklist de teste ao
vivo do dono (build 1491) está em `ado_cat_pack_2_source/meta/CAT_TODO.md`:

1. **`.ymt` binário (outfits).** Os binários-template exportados pelo
   dono (`mycat/6`, `mycat/7`) **não** seguem o layout de seções PSO
   padrão (`PSIN` fica no offset 8, atrás de um prefixo de 8 bytes, e os
   marcadores `PMAP`/`PSCH`/`PSIG`/`CHKS` não estão em offsets alinhados
   a seções), então os leitores padrão (openRAGE `pso.rs`) os rejeitam.
   Os exports XML deles, porém, estão completos, e `build_ymt_xml.py`
   gera o XML ADO2 a partir deles. Para concluir: compile
   `meta/a_c_cat_01.ymt.xml` com um escritor RDR2 Meta/PSO funcional
   (openRAGE a partir do fonte, ou CodeWalker) usando o template como
   doador de esquema, salve como `stream/a_c_cat_01.ymt`, registre
   `data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'` no
   `fxmanifest.lua`, depois regenere `checks/outfits.csv` a partir do
   arquivo compilado e atualize a tabela de índices acima.
2. **`.ydr` dos objetos + `.ytyp` compartilhado — CONCLUÍDO (v2.1.0).** Os drawables compilados (`ado_cat2_bowl/post/bed.ydr`, RSC8 v162), seus dicionários de textura de quatro mapas e o `ado_cat2_props.ytyp` (arquétipos em XML bruto, com limites tirados dos cabeçalhos dos `.ydr`) foram integrados do repositório `hemnhamaamin/ado-cat-pack-2` do dono e reverificados offline (`checks/`). Os arquétipos estão registrados com `DLC_ITYP_REQUEST`. Ressalvas: se um build rejeitar o `.ytyp` em XML bruto, abra-o no editor YTYP do CodeX/CodeWalker e salve um `.ytyp` compilado por cima; e os drawables **não têm colisão** (decorativos). Spawn ao vivo, pivô no chão, orientação e escala junto de um gato são **PENDENTES AO VIVO**.

Até a etapa do `.ymt` ser feita, não espere que `/adocat show` mude a
pelagem de um gato no jogo (o conjunto vanilla de 3 outfits continua
carregado), e não trate nenhuma captura de tela do Pack 1 como evidência
deste pacote.

## Arquivo fonte e reconstrução

`ado_cat_pack_2_source.zip` contém tudo para reconstruir e ajustar:
PNGs das pelagens pintadas + mapa de regiões do atlas (`coats/`), OBJs/
PNGs dos objetos (`props/`), XML de outfits (`meta/`), notas de rig
(`rig/`), prévias (`previews/`, todas as prévias-fonte rotuladas —
nenhuma é captura ao vivo), checks e os scripts geradores (`tools/`).

Reconstrução (Python 3.11, Pillow, NumPy, texture2ddecoder):

```
cd ado_cat_pack_2_source/tools
python3 build_coats.py     # 12 PNGs de pelagem a partir da máscara de ilhas vanilla
python3 build_props.py     # OBJs + PNGs dos objetos
python3 build_ymt_xml.py   # XML com 15 outfits (3 vanilla + 12 ADO2)
python3 build_stream.py    # stream/*.ytd (BC1, reabertura verificada)
python3 build_previews.py  # folhas de contato, silhuetas, renders dos objetos
python3 verify.py          # checks/*.csv + inspection.log, auditoria do ZIP
```

Ferramentas usadas offline: Python 3.11.2, Pillow 13.0.0, NumPy 2.4.6,
texture2ddecoder (pip), gcc 12 (presente, não usado). As regras de layout
YTD/RSC8 foram portadas dos fontes Rust publicados do openRAGE
(Two-Play/openRAGE); o escritor em si é Python novo em
`tools/ytd_writer.py`.

Coordenadas/convenções: os OBJs dos objetos são Z-up em metros com o
pivô no centro do chão; a pose bind do YDD do gato tem origem no meio do
corpo (z de −0,202…0,225 m) — o renderizador de prévias trata isso
explicitamente. Os nomes de textura têm namespace ADO2
(`a_c_cat_01_head_ado2_<chave>_ab`, `ado_cat2_<objeto>_ab`) para nunca
colidirem com vanilla ou com o Cat Pack 1.

## Verificações offline

Execute `python3 verify.py` (em `ado_cat_pack_2_source/tools/`). Ele
reabre cada arquivo de stream enviado, identifica seu tipo, valida a
estrutura YTD e a tabela de texturas na reabertura, confere a lista de
outfits no XML e a sintaxe Lua, recalcula o SHA-256 de cada arquivo e
audita o ZIP de release contra a árvore. Saídas:

- `ado_cat_pack_2/checks/stream_files.csv` — caminho, tipo, bytes, SHA-256, estado (arquivos novos marcados `NEW`)
- `ado_cat_pack_2/checks/outfits.csv` — a tabela de mapeamento acima em CSV
- `ado_cat_pack_2/checks/rig_materials.csv` — drawables, shaders, texturas, bones e limites do YDD decodificado
- `ado_cat_pack_2/checks/inspection.log` — log legível da execução com os comandos exatos

Estados usados: `PASS`, `FAIL`, `BLOCKED`, `N/A`, `PENDING LIVE`. As
verificações offline provam apenas estrutura e referências. Movimento,
renderização, seleção de outfits e coexistência estão **PENDENTES AO
VIVO** até serem observados no jogo.

## Checklist de teste ao vivo para o dono (RedM build 1491)

Deixe cada item desmarcado até ele ser realmente executado. Em caso de
problema, registre: chave da pelagem, ID do outfit, versões dos recursos,
horário do dia, entidades próximas, passos exatos de reprodução e o erro
verbatim do cliente/servidor.

- [ ] Antes de iniciar o recurso, registre as pelagens originais do gato e uma amostra de animais que surgem naturalmente.
- [ ] Inicie o recurso standalone sem o pacote de gatos anterior. Confira os logs quanto a erros de metadados, textura, rig, modelo e streaming.
- [ ] Selecione cada uma das doze aparências explicitamente. Confirme pelo, rosto, patas, olhos e cauda correspondentes. Verifique ausência de crash, de fallback padrão e de corpo invisível/faltante.
- [ ] Compare curto e longo lado a lado em cada pelagem. Confira o volume de pelo nas bochechas, no peito e na cauda, depois compare as mesmas marcas em movimento.
- [ ] Ande, corra, vire, sente, pisque e descanse. Inspecione todas as patas, olhos, focinho, ombros e cauda. Procure buracos, pés deslizantes, juntas colapsadas e pelo descolado.
- [ ] Confira meio-dia, sombra nublada, interior quente e luzes pontuais noturnas. Compare as duas pelagens pretas e os dois padrões preto-e-branco de alto contraste. Confira se o pelo mais claro não perde detalhe.
- [ ] Aproxime-se e afaste-se do grupo atravessando todas as mudanças de LOD. Confira cintilação do pelo, formato do focinho, sumiço de pelo, culling e reaparecimento.
- [ ] Coloque os três acessórios em uma superfície plana. Confira escala, orientação, clipping, colisão e limpeza.
- [ ] Teste a troca de outfit no mesmo gato. Reconecte, saia e volte da área de streaming, reinicie o auxiliar de teste e confira o resultado em um segundo cliente quando houver rede.
- [ ] Confira novamente os gatos originais e as aparências ambientes normais. Teste a instalação combinada separadamente quando disponível. Verifique se as pelagens antigas continuam resolvendo para os seus gatos originais.
- [ ] Remova as entidades de teste, pare o add-on e restaure a base. Confirme que animais não relacionados permanecem intactos.

## Solução de problemas

- **`/adocat` diz permissão negada** — conceda a ACE `adocat.test` (acima) e reinicie o recurso.
- **O gato surge mas a pelagem não muda** — esperado até o `stream/a_c_cat_01.ymt` compilado ser registrado (ver Status da construção). O tester e a export `ApplyAdoCat` agora informam a contagem real de presets de outfit do ped via `GetNumOutfitPresets`: `3` = só o conjunto vanilla carregado (sem `.ymt`), `15` = metadados ADO2 registrados. A confirmação visual é PENDENTE AO VIVO.
- **O gato parece vanilla / fallback padrão** — mesma causa: nenhum metadado ADO2 compilado carregado ainda.
- **Textura faltante (quadriculado/rosa)** — confirme que `ado_cat2_coats.ytd` está dentro de `ado_cat_pack_2/stream/` e que o recurso está iniciado antes de entrar; os nomes de textura no outfit devem coincidir exatamente com `checks/outfits.csv` (sem diferenciar maiúsculas).
- **Dois pacotes de gatos iniciados juntos** — ver a seção de coexistência: só um registro `PED_METADATA_FILE` para `a_c_cat_01` pode estar ativo.

## Créditos e direitos

ADO Cat Pack 2 por ADO. Construído a partir das descrições escritas do
brief e dos arquivos de referência `a_c_cat_01` exportados pelo próprio
dono (usados apenas como referência de rig/UV). Nenhuma textura, modelo
ou binário de jogo da Rockstar é enviado nesta versão; os assets vanilla
são referenciados por nome/hash e resolvidos a partir do jogo em tempo
de execução. As regras de layout YTD/RSC8 seguem a documentação/fonte
publicada do openRAGE (Two-Play/openRAGE).
