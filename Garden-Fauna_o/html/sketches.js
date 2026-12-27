/* ==========================================================================
   Garden Fauna · ícones desenhados (traço preto e branco) para os props
   O editor escolhe o desenho pelo nome do prop: vaso, arbusto, flor, árvore...
   ========================================================================== */
(() => {
const G = '<path d="M6 58h52" stroke-width="1.6"/><path d="M12 61h10M30 61h6M44 61h8" stroke-width="1"/>';   // chão
const ICON = {
  // ---------------- vasos
  pot: G + '<path d="M20 38h24l-3 20H23z"/><path d="M18 34h28v4H18z"/><path d="M25 44l-1 10M32 44v10M39 44l1 10" stroke-width="1"/><path d="M32 34c0-8-6-12-12-14 2 6 6 10 12 14zM32 34c0-9 5-14 12-16-2 7-6 12-12 16zM32 34V18c-4-3-4-8 0-11 4 3 4 8 0 11"/>',
  potflower: G + '<path d="M21 40h22l-3 18H24z"/><path d="M19 36h26v4H19z"/><path d="M26 36c-1-6-3-10-6-12M32 36V22M38 36c1-6 3-10 6-12"/><circle cx="19" cy="22" r="3.2"/><circle cx="32" cy="18" r="3.6"/><circle cx="45" cy="22" r="3.2"/><path d="M28 30c-3 0-5-2-5-4M36 30c3 0 5-2 5-4" stroke-width="1"/>',
  potfern: G + '<path d="M22 42h20l-2 16H24z"/><path d="M20 38h24v4H20z"/><path d="M32 38c-4-8-12-12-20-12M32 38c4-8 12-12 20-12M32 38c-2-10-6-18-12-22M32 38c2-10 6-18 12-22M32 38V12"/><path d="M16 27l2-3M20 26l1-4M24 26l1-4M48 27l-2-3M44 26l-1-4M40 26l-1-4" stroke-width="1"/>',
  hang: '<path d="M32 4v12M32 16L20 30M32 16l12 14"/><path d="M18 30h28l-4 12H22z"/><path d="M22 42c-2 6-2 10 0 14M28 42c-1 5-1 9 1 12M36 42c1 5 1 9-1 12M42 42c2 6 2 10 0 14"/><path d="M21 48l-3 2M43 48l3 2M27 50l-2 2M37 50l2 2" stroke-width="1"/>',
  vase: G + '<path d="M26 58c-6-4-8-12-4-20l2-6h16l2 6c4 8 2 16-4 20z"/><path d="M24 32c0-2 2-4 8-4s8 2 8 4"/><path d="M28 28c-2-8-6-12-10-14M32 28V10M36 28c2-8 6-12 10-14"/><path d="M27 44h10M25 50h14" stroke-width="1"/>',
  basket: G + '<path d="M16 38h32l-4 20H20z"/><path d="M20 38c0-14 24-14 24 0"/><path d="M18 44h28M19 50h26M22 38l2 20M30 38v20M38 38l-1 20M45 38l-2 20" stroke-width="1"/>',
  jar: G + '<path d="M22 24h20v4c4 2 6 6 6 12v14c0 2-2 4-4 4H20c-2 0-4-2-4-4V40c0-6 2-10 6-12z"/><path d="M24 18h16v6H24z"/><path d="M32 52c0-8-4-12-8-14M32 52c0-6 3-10 7-12M32 52V40" stroke-width="1.2"/>',
  // ---------------- plantas
  herb: G + '<path d="M32 58V30M32 44c-6-2-10-6-12-12 6 0 10 4 12 12zM32 40c6-2 10-6 12-12-6 0-10 4-12 12zM32 32c-4-4-5-10-3-16 4 4 5 10 3 16z"/><path d="M26 48c-3 0-5-2-6-4M38 48c3 0 5-2 6-4M24 58c1-4 3-6 6-8M40 58c-1-4-3-6-6-8" stroke-width="1"/>',
  flower: G + '<path d="M32 58V26M24 58c0-10 2-16 6-20M40 58c0-8-2-14-4-18"/><circle cx="32" cy="20" r="4"/><path d="M32 16c-2-4-2-8 0-10 2 2 2 6 0 10zM36 20c4-2 8-2 10 0-2 2-6 2-10 0zM28 20c-4-2-8-2-10 0 2 2 6 2 10 0zM32 24c-2 4-2 8 0 10 2-2 2-6 0-10z" stroke-width="1.4"/><path d="M32 44c-4-2-8-2-10 0 2 3 6 3 10 0zM32 38c4-2 8-2 10 0-2 3-6 3-10 0z" stroke-width="1.2"/>',
  flowers: G + '<path d="M18 58c0-12 2-20 4-26M32 58V22M46 58c0-12-2-20-4-26"/><circle cx="22" cy="28" r="3.5"/><circle cx="32" cy="18" r="4"/><circle cx="42" cy="28" r="3.5"/><path d="M22 24v-3M25.5 28h3M18.5 28h-3M32 14v-4M36 18h4M28 18h-4M42 24v-3M45.5 28h3M38.5 28h-3" stroke-width="1.2"/><path d="M24 46c-3-1-6 0-8 2M40 46c3-1 6 0 8 2" stroke-width="1"/>',
  orchid: G + '<path d="M24 58c0-14 4-22 10-28M34 30c4-4 8-6 12-6"/><path d="M40 24c-3-5-2-10 2-12 2 4 1 9-2 12zM40 24c5-3 10-2 12 2-4 2-9 1-12-2zM40 24c-1 5-4 8-8 8 0-4 3-7 8-8zM40 24c4 2 6 6 5 10-4-1-6-5-5-10z" stroke-width="1.4"/><circle cx="40" cy="24" r="1.6"/><path d="M24 58c-6-2-10-6-10-10 6 0 9 4 10 10zM26 58c6-3 10-6 12-10-6 0-10 4-12 10z"/>',
  berry: G + '<path d="M14 58c0-12 6-22 18-24 12 2 18 12 18 24"/><path d="M20 46c4-2 8-2 12 0M32 46c4-2 8-2 12 0M24 38c3-1 6 0 8 2M32 40c3-2 6-2 8-1" stroke-width="1"/><circle cx="22" cy="42" r="2.2"/><circle cx="27" cy="50" r="2.2"/><circle cx="38" cy="40" r="2.2"/><circle cx="43" cy="48" r="2.2"/><circle cx="33" cy="52" r="2.2"/><circle cx="30" cy="38" r="2.2"/>',
  mushroom: G + '<path d="M14 34c0-12 8-18 18-18s18 6 18 18z"/><path d="M26 34l-2 24h16l-2-24"/><circle cx="24" cy="24" r="2.2"/><circle cx="36" cy="22" r="2.6"/><circle cx="42" cy="29" r="1.8"/><path d="M27 40h10" stroke-width="1"/><path d="M44 58c0-4 2-6 5-6s5 2 5 6z" stroke-width="1.4"/>',
  root: G + '<path d="M32 30v14M32 44c-2 4-6 6-10 8M32 44c2 4 6 6 10 8M32 48v8M26 50c-2 2-4 3-7 3M38 50c2 2 4 3 7 3" stroke-width="1.4"/><path d="M32 30c-6-2-10-8-10-14 6 2 10 6 10 14zM32 30c6-2 10-8 10-14-6 2-10 6-10 14zM32 30V12"/><path d="M8 44h48" stroke-dasharray="3 3" stroke-width="1"/>',
  bush: G + '<path d="M12 56c-4-6-2-14 6-16-2-8 6-14 14-10 4-8 16-6 16 4 8 0 12 8 8 14 4 2 4 6 2 8"/><path d="M22 46c2-2 4-2 6 0M34 40c2-2 4-2 6 0M40 50c2-2 4-2 6 0M18 52c2-2 4-2 6 0" stroke-width="1"/><path d="M30 58v-6M38 58v-4" stroke-width="1.2"/>',
  deadbush: G + '<path d="M32 58V40M32 40l-10-12M32 40l10-14M32 48l-14-6M32 46l14-4M22 28l-6 2M22 28l-2-6M42 26l6 0M42 26l2-6M18 42l-4-4M46 42l4-4" />',
  fern: G + '<path d="M32 58c-2-14-8-26-20-34M32 58c2-14 8-26 20-34M32 58V14"/><path d="M16 28l1-4M20 32l1-4M24 38l1-4M48 28l-1-4M44 32l-1-4M40 38l-1-4M30 20l-3-2M34 20l3-2M30 28l-3-2M34 28l3-2M30 36l-3-2M34 36l3-2" stroke-width="1.2"/>',
  reeds: G + '<path d="M20 58V18M28 58V12M36 58V16M44 58V22"/><path d="M20 18c-1-4 0-8 0-10M28 12c-1-3 0-6 0-8M36 16c-1-4 0-7 0-9" stroke-width="3.2"/><path d="M16 58c2-10 4-18 8-24M48 58c-2-10-4-16-8-22" stroke-width="1.2"/>',
  vine: '<path d="M12 6v52M12 14c10 0 14 6 14 12M12 30c12 0 18 6 18 14M12 46c8 0 12 4 12 10"/><path d="M26 26c4-2 8 0 8 4-4 2-8 0-8-4zM30 44c4-2 8 0 8 4-4 2-8 0-8-4zM24 56c4-2 7 0 7 3M18 18c3-3 7-2 8 1-3 3-7 2-8-1zM20 36c3-3 7-2 8 1-3 3-7 2-8-1z" stroke-width="1.4"/>',
  cactus: G + '<path d="M28 58V14c0-4 8-4 8 0v44"/><path d="M28 36h-6c-3 0-4-2-4-4V24c0-3 5-3 5 0v6h5M36 30h6V20c0-3 5-3 5 0v10c0 3-2 5-5 5h-6"/><path d="M31 20v4M33 30v4M31 42v4M33 50v4" stroke-width="1"/>',
  agave: G + '<path d="M32 58c-1-12-2-26 0-40M32 58c-4-10-10-18-18-22M32 58c4-10 10-18 18-22M32 58c-8-6-16-8-24-8M32 58c8-6 16-8 24-8M32 58c-2-12-6-22-10-28M32 58c2-12 6-22 10-28"/>',
  palm: G + '<path d="M32 58c-2-14 0-28 4-38"/><path d="M36 20c-6-6-14-6-20-2M36 20c6-6 14-6 20-2M36 20c-8-2-14 2-16 10M36 20c8-2 14 2 16 10M36 20c0-6-2-10-6-12M36 20c2-6 6-9 10-10"/><path d="M33 30h4M33 38h4M32 46h4" stroke-width="1"/>',
  water: '<path d="M6 46c6-3 10-3 16 0s10 3 16 0 10-3 16 0" stroke-width="1.4"/><path d="M6 54c6-3 10-3 16 0s10 3 16 0 10-3 16 0" stroke-width="1"/><path d="M22 46c-2-10 0-20 4-28M32 46c0-12 4-22 8-28M42 46c-2-8-2-14 0-20"/><path d="M24 30c-3 0-5-2-6-4M38 28c3 0 5-2 6-4" stroke-width="1"/>',
  grass: G + '<path d="M14 58c0-10 2-18 6-24M20 58c0-14 0-22-2-30M26 58c0-12 2-22 6-28M32 58V26M38 58c0-12-2-20-6-26M44 58c0-10 0-18 4-24M50 58c0-8-2-14-4-18"/>',
  sapling: G + '<path d="M32 58V30M32 40c-5-1-8-4-9-8M32 36c5-1 8-4 9-8"/><path d="M32 30c-8 0-12-6-10-12 6-2 10 2 10 12zM32 30c8 0 12-6 10-12-6-2-10 2-10 12zM32 30c-3-6-2-12 0-16 2 4 3 10 0 16z"/><path d="M26 58l6-3 6 3" stroke-width="1"/>',
  // ---------------- árvores
  tree: G + '<path d="M28 58c2-8 2-16 1-22M36 58c-2-8-2-16-1-22"/><path d="M29 36c-12 2-20-6-16-16 0-8 10-12 16-8 4-8 18-6 18 4 8 2 10 12 4 18-4 4-12 4-16 2"/><path d="M32 40l-6-6M33 38l6-6M24 22c2-2 5-2 7 0M36 18c2-2 5-2 7 0M38 30c2-2 5-2 7 0" stroke-width="1"/>',
  oak: G + '<path d="M26 58c3-6 4-14 3-20M38 58c-3-6-4-14-3-20M29 38c-4 0-8-2-10-4M35 38c4 0 8-2 10-4"/><path d="M10 30c-4-10 6-18 14-14 2-8 16-10 20-2 8-2 14 6 10 14 4 6-2 12-8 10-4 6-14 6-18 2-8 4-18-2-18-10z"/><path d="M20 26c2-2 4-2 6 0M32 22c2-2 4-2 6 0M42 28c2-2 4-2 6 0M26 34c2-2 4-2 6 0" stroke-width="1"/>',
  conifer: G + '<path d="M30 58v-8M34 58v-8"/><path d="M32 6l-8 12h4l-10 12h5L12 42h5L10 50h44l-7-8h5l-11-12h5L36 18h4z"/><path d="M26 26l-3 3M38 26l3 3M22 38l-3 3M42 38l3 3" stroke-width="1"/>',
  snowpine: G + '<path d="M30 58v-8M34 58v-8"/><path d="M32 6l-8 12h4l-10 12h5L12 42h5L10 50h44l-7-8h5l-11-12h5L36 18h4z"/><path d="M24 18c3 1 6 1 8-1 2 2 5 2 8 1M19 30c4 2 9 2 13-1 4 3 9 3 13 1M15 42c5 2 11 2 17-1 6 3 12 3 17 1" stroke-width="1.2"/>',
  cypress: G + '<path d="M30 58V44M34 58V44M26 58c2-4 4-6 6-6s4 2 6 6"/><path d="M32 6c-8 8-12 18-12 28 0 6 4 10 12 10s12-4 12-10c0-10-4-20-12-28z"/><path d="M28 18l-2 4M36 20l2 4M26 30l-3 3M38 30l3 3M30 38l-2 3M34 38l2 3" stroke-width="1"/>',
  birch: G + '<path d="M28 58V24M34 58V24"/><path d="M28 30h4M30 38h4M28 46h5M30 52h4" stroke-width="2.4"/><path d="M31 24c-10 2-16-4-12-12 2-6 12-8 14-2 6-4 14 2 10 8 2 6-6 10-12 6"/><path d="M34 34l6-6" stroke-width="1.2"/>',
  joshua: G + '<path d="M30 58V36c0-6-6-8-10-12M34 58V30c0-6 6-8 8-14M30 44c-6 0-10-4-12-8"/><path d="M20 24l-4-6M20 24l-6-2M20 24l0-7M42 16l2-7M42 16l6-4M42 16l6 2M18 36l-6-2M18 36l-2-6" stroke-width="1.4"/>',
  bamboo: G + '<path d="M22 58V8M30 58V12M38 58V6M46 58V16"/><path d="M20 22h4M20 38h4M28 26h4M28 44h4M36 18h4M36 34h4M36 50h4M44 30h4M44 46h4" stroke-width="1.4"/><path d="M24 14c4-2 8-2 10 0M40 10c4-2 8 0 10 2M32 20c-4-2-8-2-10 0" stroke-width="1.2"/>',
  fruit: G + '<path d="M29 58c1-6 1-12 0-18M35 58c-1-6-1-12 0-18"/><path d="M29 40c-12 0-18-8-14-16 0-8 10-12 16-8 4-6 16-4 16 4 6 2 8 10 4 16-4 4-12 6-18 4"/><circle cx="22" cy="26" r="2.2"/><circle cx="36" cy="22" r="2.2"/><circle cx="42" cy="32" r="2.2"/><circle cx="28" cy="34" r="2.2"/>',
  deadtree: G + '<path d="M28 58c2-10 2-20 0-30l-6-12M34 58c-2-10-1-18 2-26l8-10M28 28l-10-4M36 32l12-2M22 16l-6-2M22 16v-6M44 22l2-6M44 22l6 0"/><path d="M30 44h4M30 50h3" stroke-width="1"/>',
  stump: G + '<path d="M18 58V40c0-4 28-4 28 0v18"/><ellipse cx="32" cy="40" rx="14" ry="4"/><ellipse cx="32" cy="40" rx="8" ry="2" stroke-width="1"/><ellipse cx="32" cy="40" rx="3" ry="0.8" stroke-width="1"/><path d="M18 58c-4 0-6-2-6-4M46 58c4 0 6-2 6-4M24 46v8M38 46v6" stroke-width="1.2"/>',
  log: G + '<path d="M10 48l38-14c4-1 8 2 8 6s-2 7-6 8L12 58"/><ellipse cx="11" cy="53" rx="4" ry="5"/><ellipse cx="11" cy="53" rx="1.8" ry="2.4" stroke-width="1"/><path d="M22 47l18-7M24 52l20-7" stroke-width="1"/>',
  nest: '<path d="M10 40c4 10 40 10 44 0"/><path d="M8 40c6-4 42-4 48 0"/><path d="M12 44c8 4 32 4 40 0M14 48c8 3 28 3 36 0" stroke-width="1"/><ellipse cx="26" cy="38" rx="4" ry="3"/><ellipse cx="36" cy="37" rx="4" ry="3"/><path d="M6 36l8 4M58 36l-8 4M20 42l-4 6M44 42l4 6" stroke-width="1.2"/>',
};

const POT_RULES = [
  [/hang/, 'hang'], [/wall/, 'hang'], [/fern/, 'potfern'], [/flowerarng|flowertable|potflower/, 'potflower'],
  [/vase|leafy/, 'vase'], [/basket|bowl/, 'basket'], [/jar|terrarium|belljar/, 'jar'],
];
const RULES = [
  [/fern/, 'fern'], [/orchid/, 'orchid'], [/shroom|mush|bolete|chanterelle|parasol|ramshead/, 'mushroom'],
  [/agave|aloe/, 'agave'], [/cactus|pricklypear|chollo|beavertail/, 'cactus'],
  [/reed|bulrush|cat_tail|cattail/, 'reeds'], [/ivy|kudzu|vine/, 'vine'],
  [/coral|seaweed|algae|riverweed|seagroup/, 'water'], [/palm|banana/, 'palm'],
  [/ginseng|burdock|carrot/, 'root'],
  [/berry|currant|raspberry|huckle|plum|agarita|wintergreen/, 'berry'],
  [/flw|flower|poppy|petunia|lupin|daisy|bloodfl|cardinal|bonnet|texasbon|wisteria|snwdrp|snowdrop|dandy|rhub|bitterweed|milkweed|chamomile|butterfly|yarrow|thyme|feverfew|oleander|orleander|sage|mace|tobacco|oregano|saltbush|mint|garlic|harrietum/, 'flowers'],
  [/sap_|sapling|seedling/, 'sapling'],
  [/dead|burnt|brush_dead/, 'deadbush'], [/weed|grass|proc_|strip|moss/, 'grass'],
  [/bush|hedge|junip|scruboak|creosote|broom|boxwood|manzanita|catclaw|ironwood|snakeweed|ficus|leaf/, 'bush'],
];
const TREE_RULES = [
  [/stump|woodsplit/, 'stump'], [/fallen|log|bark|trunk|cobalt_wood/, 'log'], [/nest/, 'nest'],
  [/joshua/, 'joshua'], [/cactus/, 'cactus'], [/palm|banana/, 'palm'], [/bamboo/, 'bamboo'],
  [/snow/, 'snowpine'], [/cypress/, 'cypress'], [/pine|fir|lodgepole|cedar|douglas|juniper|spruce/, 'conifer'],
  [/birch/, 'birch'], [/sap_|sapling/, 'sapling'], [/dead|lightning|broken|hanging/, 'deadtree'],
  [/apple|orange/, 'fruit'], [/oak|banyan|hickory|sycamore|beech|cottonwood/, 'oak'],
];

function pick(name, group) {
  const n = String(name || '').toLowerCase();
  if (group === 'tree') { for (const [re, k] of TREE_RULES) if (re.test(n)) return k; return 'tree'; }
  if (group === 'pot') { for (const [re, k] of POT_RULES) if (re.test(n)) return k; return 'pot'; }
  for (const [re, k] of RULES) if (re.test(n)) return k;
  for (const [re, k] of TREE_RULES) if (re.test(n)) return k;
  return 'herb';
}

window.GNAT_SKETCH = (name, group) => {
  const k = pick(name, group);
  return `<svg class="sk" viewBox="0 0 64 64" fill="none" stroke="#141414" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">${ICON[k] || ICON.herb}</svg>`;
};
window.GNAT_SKETCH_GROUP = (name, catalog) => {
  if (!catalog) return 'plant';
  if ((catalog.tree || []).includes(name)) return 'tree';
  if ((catalog.pot || []).includes(name)) return 'pot';
  return 'plant';
};
})();
