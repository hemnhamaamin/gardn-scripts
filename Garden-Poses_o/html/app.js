// ============================================================================
//  Garden Poses · NUI (painel compacto, roda rápida, dica de tecla, mira do fantasma)
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Poses';
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then((r) => r.json()).catch(() => ({}));

const IC = {
  pose: '<circle cx="12" cy="4" r="2"/><path d="M12 6.5v6.5l-3 8M12 13l3 8M6 9.5l6 1.5 6-1.5"/>',
  bag: '<path d="M5 8h14l-1 12H6zM9 8V6a3 3 0 0 1 6 0v2"/>',
  fan: '<path d="M12 20 4 9a9 9 0 0 1 16 0z"/><path d="M12 20 8 8.5M12 20l4-11.5M12 20V7.5"/>',
  cup: '<path d="M4 8h12v6a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5z"/><path d="M16 10h1.5a2.5 2.5 0 0 1 0 5H16M8 3c0 1.5 1 1.5 1 3M12 3c0 1.5 1 1.5 1 3"/>',
  smoke: '<path d="M3 15h14v3H3zM19 15v3M21 15v3"/><path d="M17 11c0-2 2-2 2-4s-2-2-2-4"/>',
  music: '<path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/>',
  hand: '<path d="M18 11V6a2 2 0 0 0-4 0v5M14 10V4a2 2 0 0 0-4 0v6M10 10.5V6a2 2 0 0 0-4 0v8a8 8 0 0 0 16 0v-3a2 2 0 0 0-4 0"/>',
  smile: '<circle cx="12" cy="12" r="9"/><path d="M8 14s1.5 2 4 2 4-2 4-2M9 9h.01M15 9h.01"/>',
  bolt: '<path d="M13 2 4 14h7l-1 8 9-12h-7z"/>',
  dance: '<circle cx="13" cy="4" r="2"/><path d="m4 11 4-3 4 2 4-1 3 3M12 10l-1 5 4 3 1 4M11 15l-4 2-2 4"/>',
  hammer: '<path d="m15 12-8.5 8.5a2.1 2.1 0 0 1-3-3L12 9"/><path d="M17.6 15 22 10.6l-6.4-6.4a6 6 0 0 0-4.6-1.9L9 2.5l4 4-1 3 3 3 3-1z"/>',
  user: '<circle cx="12" cy="7" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>',
  chair: '<path d="M7 3v9M17 3v9M6 12h12l-1 3H7zM8 15v6M16 15v6M7 7h10"/>',
  bench: '<path d="M3 10h18M3 14h18M5 14v6M19 14v6M5 10V6h14v4"/>',
  ground: '<circle cx="12" cy="6" r="2"/><path d="M12 8v5l5 2M12 13l-5 2M3 20h18"/>',
  steps: '<path d="M3 20h5v-5h5v-5h5V5h3"/>',
  lean: '<path d="M18 3v18M14 5l-2 5 1 6-2 5M12 10l-4 3"/><circle cx="14" cy="3.5" r="1.5"/>',
  bed: '<path d="M2 18V6M2 12h20v6M22 18v-4M6 12V9h6v3"/><circle cx="5.5" cy="9" r="1.5"/>',
  star: '<path d="m12 2 3.1 6.3 6.9 1-5 4.9 1.2 6.8L12 17.8 5.8 21l1.2-6.8-5-4.9 6.9-1z"/>',
  x: '<path d="M18 6 6 18M6 6l12 12"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>',
  shield: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>',
  trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  tp: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  up: '<path d="m18 15-6-6-6 6"/>',
  down: '<path d="m6 9 6 6 6-6"/>',
  stop: '<rect x="6" y="6" width="12" height="12" rx="2"/>',
  play: '<path d="M7 4v16l13-8z"/>',
  pin: '<path d="M12 22s7-6.2 7-12a7 7 0 0 0-14 0c0 5.8 7 12 7 12z"/><circle cx="12" cy="10" r="2.5"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  hurt: '<path d="M10 3h4v7h7v4h-7v7h-4v-7H3v-4h7z"/>',
  chev: '<path d="m9 6 6 6-6 6"/>',
  wheel: '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="3"/><path d="M12 3v6M12 15v6M3 12h6M15 12h6"/>',
};
// 07/12 · ícones de cada animação (traço + preenchimento suave), escolhidos pelo nome
Object.assign(IC, {
  mirror: '<ellipse cx="12" cy="9" rx="5" ry="6" class="f"/><path d="M12 15v6M9.5 21h5M10 6.3c.5-.8 1.2-1.2 2-1.3"/>',
  watch: '<circle cx="12" cy="14" r="6.5" class="f"/><path d="M12 10.5V14l2.3 1.6M10.3 4.5h3.4M12 4.5v3"/>',
  lantern: '<path d="M9 7h6l1 3v7l-1 3H9l-1-3v-7z" class="f"/><path d="M10 4h4M12 2v2M10 7V5h4v2M12 11.5c1 1 1 2.5 0 3.5-1-1-1-2.5 0-3.5z"/>',
  notebook: '<rect x="5" y="3" width="13" height="18" rx="1.5" class="f"/><path d="M8.5 3v18M11.5 8h3.5M11.5 12h3.5"/>',
  paper: '<path d="M4 5h13v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z" class="f"/><path d="M17 9h3v10a2 2 0 0 1-2 2M7 9h7M7 13h7M7 17h4"/>',
  coin: '<circle cx="12" cy="12" r="8.5" class="f"/><circle cx="12" cy="12" r="5.6"/><path d="M12 9.5v5"/>',
  bottle: '<path d="M10 2.5h4v3.5l1.6 2.6V20a1.5 1.5 0 0 1-1.5 1.5H9.9A1.5 1.5 0 0 1 8.4 20V8.6L10 6z" class="f"/><path d="M8.4 12.5h7.2"/>',
  glass: '<path d="M8.5 3h7l-.6 6.2a2.9 2.9 0 0 1-5.8 0z" class="f"/><path d="M12 12.2V20M9 21h6M11 6.5h.01M13 5.5h.01"/>',
  mug: '<path d="M5 7h10v13H5z" class="f"/><path d="M15 10h2.4a2 2 0 0 1 2 2v2.5a2 2 0 0 1-2 2H15M5 7c0-2 2-3 3.2-1.8C9 3.5 12 3.5 13 5.2c1-.8 2 .1 2 1.8M8 11v6M11.5 11v6"/>',
  flask: '<rect x="6" y="7" width="12" height="14" rx="3" class="f"/><path d="M10 7V3.5h4V7M9 12h6"/>',
  cigar: '<path d="M3 14h15v3.2H3z" class="f"/><path d="M14 14v3.2M20.5 12.5c0-1.5 1.5-1.5 1.5-3s-1.5-1.5-1.5-3M18 11c0-1 1-1 1-2"/>',
  pipe: '<path d="M13 12h6.5v3.5a4.5 4.5 0 0 1-4.5 4.5h-.5a3.5 3.5 0 0 1-3.5-3.5z" class="f"/><path d="M2.5 10H10l3 3M15.5 9.5c0-1 1-1 1-2s-1-1-1-2M18.5 9.5c0-1 1-1 1-2"/>',
  violin: '<path d="M9.7 11.3c-1.6-.6-3.6 0-4.6 1.4-.9 1.3-.5 2.7.6 3.1-.6 1.1-.2 2.4 1 2.8 1.6.5 3.3-.6 3.9-2.2.4-1.2.3-2.4-.4-3.3z" class="f"/><path d="M9.5 14.5 19 5M17.5 3.5l3 3M7.5 13.5l3 3M3 21l3.3-3.3"/>',
  guitar: '<path d="M10.4 9.6c-1.6-1-4-.8-5.5.8-2 2-2 5 0 7l1.7 1.7c2 2 5 2 7 0 1.6-1.5 1.8-3.9.8-5.5" class="f"/><path d="m11 13 9-9M18 2.5l3.5 3.5"/><circle cx="9.3" cy="14.7" r="1.4"/>',
  banjo: '<circle cx="8.5" cy="15.5" r="5.5" class="f"/><circle cx="8.5" cy="15.5" r="2"/><path d="m12.5 11.5 7.5-7.5M18.5 2.5l3 3"/>',
  trumpet: '<path d="M13 13l7-5v10z" class="f"/><path d="M3 11v4M3 13h10M6.5 13v3M9 13v3M11.5 13v3"/>',
  piano: '<rect x="3" y="6" width="18" height="12" rx="1.5" class="f"/><path d="M3 11.5h18M7.5 11.5V18M12 11.5V18M16.5 11.5V18"/><path d="M6 11.5V9M10 11.5V9M14 11.5V9M18 11.5V9" stroke-width="2.6"/>',
  hat: '<path d="M6.3 16.4 7.6 8.2C7.9 6.6 9.9 6 12 6s4.1.6 4.4 2.2l1.3 8.2" class="f"/><path d="M3 16c3 2.2 15 2.2 18 0M7 12.5c3.2 1 6.8 1 10 0"/>',
  bow: '<circle cx="15.5" cy="5.5" r="2.2" class="f"/><path d="M14 8.2 7.5 11 7 21M7.5 11l6.5 2-1.5 8M13.5 13l4.5 1.5"/>',
  shake: '<path d="m2.5 12 4-4 4 2 3-2 4 .8 4 3.7" /><path d="m6.5 8 5.2 6a1.6 1.6 0 0 0 2.3-2.1L11 8.8M9.8 14.2l2 2a1.6 1.6 0 0 0 2.3-2.1M7.8 16.2l2 2a1.6 1.6 0 0 0 2.2-2.2" class="f"/>',
  heart: '<path d="M12 20s-7.5-4.6-7.5-10.2A4.2 4.2 0 0 1 12 7.2a4.2 4.2 0 0 1 7.5 2.6C19.5 15.4 12 20 12 20z" class="f"/>',
  thumb: '<path d="M7 11v9.5H3.5V11z" class="f"/><path d="M7 11l4-8a2.2 2.2 0 0 1 2.2 2.2V9h5.4a2 2 0 0 1 2 2.3l-1.2 6.9a2.2 2.2 0 0 1-2.2 1.8H7"/>',
  thumbd: '<g transform="rotate(180 12 12)"><path d="M7 11v9.5H3.5V11z" class="f"/><path d="M7 11l4-8a2.2 2.2 0 0 1 2.2 2.2V9h5.4a2 2 0 0 1 2 2.3l-1.2 6.9a2.2 2.2 0 0 1-2.2 1.8H7"/></g>',
  point: '<path d="M8 13V5.5a1.6 1.6 0 0 1 3.2 0V11h5.3a2.2 2.2 0 0 1 2.2 2.4l-.6 5a3 3 0 0 1-3 2.6h-4a4 4 0 0 1-3.2-1.6L5 16.5a1.6 1.6 0 0 1 2.4-2z" class="f"/>',
  eye: '<path d="M2 12s3.6-6.2 10-6.2S22 12 22 12s-3.6 6.2-10 6.2S2 12 2 12z" class="f"/><circle cx="12" cy="12" r="3"/>',
  ear: '<path d="M7 9a5 5 0 1 1 10 0c0 3-3 4-3 7a3 3 0 0 1-6 0" class="f"/><path d="M10 9a2 2 0 1 1 4 0c0 1.5-2 2-2 3.2"/>',
  clap: '<path d="M8.2 13.2 5 10a1.5 1.5 0 0 1 2.1-2.1l3.8 3.8M9.3 9.2 7.4 7.3a1.5 1.5 0 0 1 2.1-2.1l4.8 4.8M11.1 7.2l-.4-.4a1.5 1.5 0 0 1 2.1-2.1l5.4 5.4c2 2 2 5.2 0 7.2s-5.2 2-7.2 0L5 11.3" class="f"/><path d="M17 3.5l.8-1.6M20 6l1.6-.8"/>',
  laugh: '<circle cx="12" cy="12" r="9" class="f"/><path d="M7.5 13h9a4.5 4.5 0 0 1-9 0zM8.5 9.5c.5-.7 1.5-.7 2 0M13.5 9.5c.5-.7 1.5-.7 2 0"/>',
  cry: '<circle cx="12" cy="12" r="9" class="f"/><path d="M8.5 16.5c1-1.2 2.2-1.8 3.5-1.8s2.5.6 3.5 1.8M9 9.5h.01M15 9.5h.01M8 11.8c-.9 1.3-.9 2.2 0 2.6.9-.4.9-1.3 0-2.6z"/>',
  wow: '<circle cx="12" cy="12" r="9" class="f"/><circle cx="12" cy="15" r="2"/><path d="M8.5 9h.01M15.5 9h.01M7.5 6.5l2 1M16.5 6.5l-2 1"/>',
  pray: '<path d="M12 3c-1 2-1.6 4-1.6 7L6.5 15v6M12 3c1 2 1.6 4 1.6 7l3.9 5v6" class="f"/><path d="M10.4 10 12 12l1.6-2"/>',
  bulb: '<path d="M8 14.2a6 6 0 1 1 8 0c-.8.7-1 1.5-1 2.5H9c0-1-.2-1.8-1-2.5z" class="f"/><path d="M9 19h6M10 21.5h4M12 2V1M4 9H3M21 9h-1"/>',
  skull: '<path d="M5 11a7 7 0 0 1 14 0c0 2.5-1.3 4-3 5v3H8v-3c-1.7-1-3-2.5-3-5z" class="f"/><circle cx="9.5" cy="11" r="1.4"/><circle cx="14.5" cy="11" r="1.4"/><path d="M10.5 19v-2M13.5 19v-2"/>',
  fist: '<path d="M6.5 11V8.3a1.5 1.5 0 0 1 3 0V10M9.5 9.6V7a1.5 1.5 0 0 1 3 0v3M12.5 9.8V8a1.5 1.5 0 0 1 3 0v3M15.5 10.4a1.5 1.5 0 0 1 3 0v2.8a7 7 0 0 1-7 7H11a5 5 0 0 1-5-5v-2.5a1.5 1.5 0 0 1 3 0" class="f"/>',
  shout: '<path d="M4 9v6h3l6 4V5L7 9z" class="f"/><path d="M16.5 8.5a5 5 0 0 1 0 7M19 6a8.5 8.5 0 0 1 0 12"/>',
  broom: '<path d="M19 3 11.5 13.2"/><path d="M11.5 13.2c-2-1-5 0-6 3L3 21c3 0 7-1 9.2-3.2 1.5-1.5 1.1-3.6-.7-4.6z" class="f"/><path d="M6 19.5l3-3M9 20.5l2-2"/>',
  saw: '<path d="M3 15.5 16.5 5l3.5 3.5L9 20H5z" class="f"/><path d="M6 15.5l1 1M9 13.2l1 1M12 11l1 1M15 8.8l1 1"/>',
  shovel: '<path d="m14 10 6.5-6.5M18.8 2.2l3 3"/><path d="M14 10c-2-2-5-1.5-7.5 1L3 21l10-3.5c2.5-2.5 3-5.5 1-7.5z" class="f"/>',
  pick: '<path d="M4.5 19.5 13.5 10.5"/><path d="M6 7.5c4-3.5 9.5-3.5 13 0l-2 2c-3-2.2-6.6-2.2-9.5.3zM16.5 5 19 8" class="f"/>',
  pitchfork: '<path d="M12 22V11"/><path d="M7 3v5a5 5 0 0 0 10 0V3M12 3v8" class="f"/>',
  hen: '<path d="M7 14c0-4 2-8 6-8 2 0 3 1 3 3l3 1-3 1c0 3 0 6-3 8H9.5C7.5 19 7 17 7 14z" class="f"/><path d="M12.5 6c0-1.5.5-2.5 1.5-3 .5 1 .5 2 0 3M10 19v2.5M13 19v2.5M14.5 8.5h.01"/>',
  wrench: '<path d="M14.7 6.3a4 4 0 0 0 5 5L12 19a2.1 2.1 0 0 1-3-3l7.7-7.7a4 4 0 0 0-5-5l2.6 2.6-.6 2.4-2.4.6z" class="f"/>',
  wash: '<rect x="4" y="3.5" width="16" height="17" rx="1.5" class="f"/><path d="M7 8h10M7 11h10M7 14h10M7 17h10"/>',
  pot: '<path d="M4 10h16v5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5z" class="f"/><path d="M2 10h20M9 6.5c0-1 1-1 1-2M14 6.5c0-1 1-1 1-2"/>',
  door: '<path d="M6 3h12v18H6z" class="f"/><path d="M3 21h18"/><circle cx="15" cy="12.5" r="1"/>',
  rod: '<path d="M4 20.5 18.5 4"/><path d="M18.5 4v11"/><path d="M18.5 15c0 2.2-1.6 3.3-3.2 3.3-1 0-1.6-.6-1.6-1.3" class="f"/>',
  fire: '<path d="M12 2.5c1 3 5 5.2 5 10.2a5 5 0 0 1-10 0c0-2 1-3.6 2-4.6 0 2 1 3 2 3 0-3-1-5 1-8.6z" class="f"/><path d="M4.5 21.5h15"/>',
  grave: '<path d="M7 21V9a5 5 0 0 1 10 0v12z" class="f"/><path d="M12 9.5v6M9.5 12h5M4 21h16"/>',
  clock: '<circle cx="12" cy="12" r="9" class="f"/><path d="M12 7v5l3 2"/>',
  snow: '<path d="M12 2v20M3.4 7l17.2 10M20.6 7 3.4 17M9.5 3.5 12 5l2.5-1.5M9.5 20.5 12 19l2.5 1.5"/>',
  knife: '<path d="M13 11c3-3 6-6 8.3-8.3-1 4.2-3.2 8.3-6.3 10.3z" class="f"/><path d="M13 11 4 20l-1 1M8 16l-2-2"/>',
  gun: '<path d="M3 8.5h15.5l1 2H21v2.5h-6.5l-1 2h-3l-1 5H5.5l1-5H3z" class="f"/><path d="M12 13h2"/>',
  axe: '<path d="M14 6 4 20.5"/><path d="M12 4c2-2.2 6.2-2.2 8.3.8-3 1-5 3-6 6-2.1-1-3.2-4-2.3-6.8z" class="f"/>',
  book: '<path d="M4 5a2 2 0 0 1 2-2h13v15H6a2 2 0 0 0-2 2z" class="f"/><path d="M4 20a2 2 0 0 0 2 2h13v-4M8.5 7h7M8.5 10.5h5"/>',
  yarn: '<circle cx="11" cy="13" r="7" class="f"/><path d="M5 10.5c4 0 9 3 12 8M6.8 7.3c3 1 7.2 5 9 10M11.5 6c1 3 1 9-2 14M16.5 8l4.5-5"/>',
  pencil: '<path d="M16 3l5 5L9 20H4v-5z" class="f"/><path d="M13 6l5 5"/>',
  fork: '<path d="M7 3v8a2 2 0 0 0 2 2v8M5 3v5.5M9 3v5.5M16 21V3c2 1 3 4 3 7h-3" class="f"/>',
  mortar: '<path d="M4 11h16a8 8 0 0 1-16 0z" class="f"/><path d="M9 19.5h6M13.5 11l5.5-8.5"/>',
  cards: '<rect x="3.5" y="5.5" width="11" height="15" rx="1.5" transform="rotate(-9 9 13)" class="f"/><rect x="9.5" y="3.5" width="11" height="15" rx="1.5" class="f"/><path d="M15 9l1.2 2L15 13l-1.2-2z"/>',
  mask: '<path d="M3.5 5c3 1 6 1 8 0v6c0 3-2 5-4 5s-4-2-4-5z" class="f"/><path d="M12.5 8c2 1 5 1 8 0v6c0 3-2 5-4 5s-3.5-1.4-4-3M6 9.5h.01M9 9.5h.01M15 12.5h.01M18 12.5h.01"/>',
  spiral: '<path d="M12 12a1 1 0 1 1 1-1 3 3 0 1 1-3-3 5 5 0 1 1 5 5 7 7 0 1 1-7-7"/>',
  sick: '<circle cx="12" cy="11" r="8" class="f"/><path d="M8.5 9.5l2 1-2 1M15.5 9.5l-2 1 2 1M9.5 15.5c1.5-1 3.5-1 5 0M12 16v3.5c0 1.2.6 2 1.5 2"/>',
  hands: '<path d="M6 21v-7l-2.5-5a1.4 1.4 0 0 1 2.4-1.4L8 11V4.5a1.4 1.4 0 0 1 2.8 0V10M10.8 9.5V3.5a1.4 1.4 0 0 1 2.8 0V10M13.6 9.8V5a1.4 1.4 0 0 1 2.8 0V10M16.4 10.2V7.5a1.4 1.4 0 0 1 2.8 0V15a6 6 0 0 1-6 6H6" class="f"/>',
  standing: '<circle cx="12" cy="4.5" r="2.2" class="f"/><path d="M12 7.2V14l-2.5 7.5M12 14l2.5 7.5M8 10.5 12 9l4 1.5"/>',
  crouch: '<circle cx="11" cy="5" r="2.2" class="f"/><path d="M11 7.5 12 13l-4 2 1.5 5.5M12 13l4 1.5 1 6M8.5 10l3-1 3 2"/>',
  shush: '<circle cx="11" cy="12" r="8.5" class="f"/><path d="M8 15.5h6M15 9V4.5"/>',
});
const ICO_RULES = [
  [/mirror|espelho|groom|arrum/, 'mirror'], [/watch|relogio|hipnose|hypnosis/, 'watch'], [/lantern|lampiao/, 'lantern'],
  [/notebook|anotar|notas|take_notes|clipboard|prancheta|desk_writing|write/, 'notebook'], [/paper|jornal|newspaper/, 'paper'],
  [/eating|comendo|knife_fork/, 'fork'], [/coin|moeda|ouro/, 'coin'], [/coffee|cafe/, 'mug'], [/champagne|champanhe|whistle|brinde|whiskey|uisque/, 'glass'],
  [/beer|cerv/, 'mug'], [/flask|cantil/, 'flask'], [/drink|beber|moonshine|bebado/, 'bottle'],
  [/nazar|cachimbo|pipe/, 'pipe'], [/smoke|cigar|charuto|cigarro|tragada|baforada|fumar/, 'cigar'],
  [/fiddle|violino/, 'violin'], [/piano/, 'piano'], [/banjo/, 'banjo'], [/guitar|violao|doublebass|contrabaixo/, 'guitar'], [/trumpet|trompete/, 'trumpet'],
  [/hat_|chapeu/, 'hat'], [/bow|reverencia|respeito/, 'bow'], [/hand_shake|aperto/, 'shake'], [/kiss|beijo/, 'heart'],
  [/thumbsdown|negativo/, 'thumbd'], [/thumbsup|joinha/, 'thumb'], [/point_1|apontar|follow_me|siga|beckon|chamar|get_over|venca/, 'point'],
  [/look|olhar|alem|watching|olhando/, 'eye'], [/listen|ouvir/, 'ear'], [/applause|clap|palmas|aplaudir/, 'clap'],
  [/laugh|rir/, 'laugh'], [/sob|chorar|boohoo|chorao|sad|triste|pensativa/, 'cry'], [/amazed|surpresa|phew|ufa|scared|medo|nervosa|acuado|cower/, 'wow'],
  [/prayer|rezar|begmercy|piedade|mourning_kneel|ajoelhar/, 'pray'], [/idea|ideia|scheme|plano/, 'bulb'],
  [/spooky|assustar|frighten|assombrar|throat|degolar|cranio/, 'skull'], [/fist|flex|musculo|vibrar|gorilla|gorila|boast|gabar|tough|durao|bruising|briguento/, 'fist'],
  [/war_cry|grito|howl|uivar|yeehaw|cougar|onca/, 'shout'], [/hush|silencio/, 'shush'], [/cuckoo|doido|hissy|chilique/, 'spiral'],
  [/vomit|hurl|enjoo|hangover|ressaca|stink|fedor|cuspir|spit/, 'sick'], [/handsup|surrender|rendido|maosalto/, 'hands'],
  [/broom|varrer|vassoura|rodo/, 'broom'], [/saw|serrar|plane_wood|aplainar/, 'saw'], [/gravedig|cavar/, 'shovel'], [/pickaxe|picareta/, 'pick'],
  [/rake|rastelo|weeding|capinar|hay|feno/, 'pitchfork'], [/chicken|galinha|pigs|porcos/, 'hen'], [/wrench|oilcan|oleo|repair/, 'wrench'],
  [/washboard|lavar|wash_face|clean|limpar|copo|bartender_clean/, 'wash'], [/soup|sopa|mortar|pilao|pestle/, 'mortar'],
  [/knock|bater/, 'door'], [/fishing|pescar|fish|lure|crab/, 'rod'], [/fire|fogueira|firebreather|d_fogo/, 'fire'], [/grave|luto|mourning/, 'grave'],
  [/waiting|esperar|impaciente|clock/, 'clock'], [/cold|frio/, 'snow'], [/knife|faca|whittle|entalh|sword|espada/, 'knife'],
  [/pistol|revolver|slinger|pistoleiro|best_shot/, 'gun'], [/axe|machado/, 'axe'], [/read|lendo|livro/, 'book'], [/knit|sewing|tric|costur/, 'yarn'],
  [/sketch|desenh/, 'pencil'], [/cards|jogar|rock_paper|jokenpo/, 'cards'], [/cancan|snakedancer|serpente|show/, 'mask'],
  [/hammer|martelar/, 'hammer'], [/crouch|agachado|inspect|examinar/, 'crouch'], [/fan|leque/, 'fan'],
  [/lobby_standing|stare|serio|estoico|badass|marrento|stern|guard|vigiar|guarda|pose\d|elegante|cintura|cinto/, 'standing'],
];
function iconFor(x, fb) {
  const key = `${x.id} ${x.k || ''}`.toLowerCase();
  for (const [re, name] of ICO_RULES) if (re.test(key)) return name;
  return fb;
}
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.pose}</svg>`;

const T = {
  pt: {
    kick: 'Interações', title: 'Animações', count: '{n} animações',
    onWheel: 'Na roda · posição {n}', toWheel: 'Favoritar: vai para a roda',
    anim: 'Animar', sit: 'Sentar', fav: 'Favoritos', adm: 'Admin', all: 'Todas', search: 'Buscar animação...', searchSit: 'Buscar pose de sentar...', found: '{n} encontradas',
    stop: 'Parar', here: 'Aqui', none: 'Nada encontrado.',
    sitTip: 'Clique: escolher o lugar  ·  pino: fazer aqui',
    favTip: 'Os {n} primeiros vão para a roda ({k}).',
    favEmpty: 'Toque na estrela de uma animação para guardar aqui.',
    seats: 'Assentos fixos', noSeats: 'Nenhum assento fixo.', newSeat: 'Novo assento', pose: 'Pose', name: 'Nome (opcional)', blip: 'Blip no mapa', placeBtn: 'Colocar no mundo',
    placeTip: 'Abre o modo de colocar: clique coloca, roda gira, G troca o objeto (ou só o ponto).',
    prop: 'Objeto na mão', propNone: 'Nenhuma animação com objeto tocando.', print: 'Imprimir (F8)', refresh: 'Atualizar',
    keys: 'painel', wheelK: 'roda', stopK: 'parar', empty: 'vazio', wheelHelp: 'Solte a tecla ou clique', wheelStop: 'Clique para parar',
  },
  en: {
    kick: 'Interactions', title: 'Animations', count: '{n} animations',
    onWheel: 'On the wheel · slot {n}', toWheel: 'Favorite: goes to the wheel',
    anim: 'Animate', sit: 'Sit', fav: 'Favorites', adm: 'Admin', all: 'All', search: 'Search animation...', searchSit: 'Search sitting pose...', found: '{n} found',
    stop: 'Stop', here: 'Here', none: 'Nothing found.',
    sitTip: 'Click: pick the spot  ·  pin: do it here',
    favTip: 'The first {n} go to the wheel ({k}).',
    favEmpty: 'Tap the star on an animation to keep it here.',
    seats: 'Fixed seats', noSeats: 'No fixed seats.', newSeat: 'New seat', pose: 'Pose', name: 'Name (optional)', blip: 'Map blip', placeBtn: 'Place in the world',
    placeTip: 'Opens place mode: click places, wheel rotates, G cycles the object (or just the spot).',
    prop: 'Hand object', propNone: 'No object animation playing.', print: 'Print (F8)', refresh: 'Refresh',
    keys: 'panel', wheelK: 'wheel', stopK: 'stop', empty: 'empty', wheelHelp: 'Release the key or click', wheelStop: 'Click to stop',
  },
};
const S = { d: null, lang: 'pt', tab: 'anim', cat: 'all', kind: 'chair', q: '', qs: '', listKey: '', favs: [], current: null, view: null, prop: null, hov: -1, np: { pose: '', label: '', blip: false } };
const t = (k) => (T[S.lang] || T.pt)[k] ?? k;
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const fits = (x) => !x.sex || !S.d.sex || x.sex === S.d.sex;

function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.innerHTML = `<span class="tico">${ic(kind === 'error' ? 'x' : 'pose')}</span><span>${esc(msg)}</span>`;
  $('toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, 3800);
}

// ---------------------------------------------------------------------------- dados
let AID = {}, PID = {};
function index() {
  AID = Object.fromEntries((S.d.anims || []).map((a) => [a.id, a]));
  PID = Object.fromEntries((S.d.poses || []).map((p) => [p.id, p]));
}
function info(id) {
  const a = AID[id];
  if (a) { const c = (S.d.cats || []).find((x) => x.id === a.cat); return { id, label: L(a.label), icon: iconFor(a, c ? c.icon : 'pose'), sub: c ? L(c.label) : '', sit: false }; }
  const p = PID[id];
  if (p) { const k = (S.d.kinds || []).find((x) => x.id === p.kind); return { id, label: L(p.label), icon: iconFor(p, k ? k.icon : 'chair'), sub: k ? L(k.label) : '', sit: true }; }
  return null;
}
const isFav = (id) => S.favs.includes(id);
async function toggleFav(id) {
  S.favs = isFav(id) ? S.favs.filter((x) => x !== id) : [...S.favs, id];
  render();
  const r = await post('setFavs', { favs: S.favs });
  if (r && Array.isArray(r.favs)) S.favs = r.favs;
}
async function saveFavs() { const r = await post('setFavs', { favs: S.favs }); if (r && Array.isArray(r.favs)) S.favs = r.favs; render(); }

// ---------------------------------------------------------------------------- painel
function header() {
  const tabs = [['anim', 'pose'], ['sit', 'chair'], ['fav', 'star']];
  if (S.d.admin) tabs.push(['adm', 'shield']);
  const nA = (S.d.anims || []).filter(fits).length;
  return `<div class="head"><span class="sticker">${ic('pose')}</span><div class="ttl"><small>${esc(t('kick'))}</small><h1>${esc(t('title'))}</h1></div><span class="cnt">${esc(t('count').replace('{n}', nA))}</span>
    <button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>
    <div class="tabs">${tabs.map(([k, i]) => `<button class="tab${S.tab === k ? ' on' : ''}" data-t="${k}" title="${esc(t(k))}">${ic(i)}<span>${esc(t(k))}</span>${k === 'fav' && S.favs.length ? `<span class="n">${S.favs.length}</span>` : ''}</button>`).join('')}</div>`;
}

function tile(id, place) {
  const it = info(id);
  if (!it) return '';
  const fi = S.favs.indexOf(id), n = S.d.slots || 8;
  const slot = fi >= 0 && fi < n ? fi + 1 : 0;
  return `<button class="it${S.current === id ? ' on' : ''}${fi >= 0 ? ' faved' : ''}" data-play="${esc(id)}"${place ? ' data-place="1"' : ''} title="${esc(it.label)}" style="--i:${tile.n = (tile.n || 0) + 1}">
    ${slot ? `<span class="slotn" title="${esc(t('onWheel').replace('{n}', slot))}">${slot}</span>` : ''}
    <span class="ico"><i class="ring"></i>${ic(it.icon)}</span><b>${esc(it.label)}</b>
    <span class="fav${isFav(id) ? ' on' : ''}" data-fav="${esc(id)}" title="${esc(t('toWheel'))}">${ic('star')}</span>
    ${place ? `<span class="here" data-here="${esc(id)}" title="${esc(t('here'))}">${ic('pin')}</span>` : ''}</button>`;
}

function chips(list, cur, attr, withAll) {
  return `<div class="catbar"><button class="cnav l" data-cnav="-1" tabindex="-1">${ic('chev')}</button><div class="cats" data-hscroll>${withAll ? `<button class="cat${cur === 'all' ? ' on' : ''}" data-${attr}="all">${esc(t('all'))}</button>` : ''}${list.map((c) =>
    `<button class="cat${cur === c.id ? ' on' : ''}" data-${attr}="${c.id}">${ic(c.icon)}${esc(L(c.label))}</button>`).join('')}</div><button class="cnav r" data-cnav="1" tabindex="-1">${ic('chev')}</button></div>`;
}

function nowBar() {
  if (!S.current) return '';
  const it = info(S.current);
  return `<div class="now"><span class="dot"></span><b>${esc(it ? it.label : S.current)}</b><button class="btn sm" data-a="stop">${ic('stop')}${esc(t('stop'))}<kbd>${esc(S.d.keys.stop)}</kbd></button></div>`;
}

function foot() {
  const k = S.d.keys || {};
  return `<div class="foot"><span><kbd>${esc(k.panel || 'F3')}</kbd>${esc(t('keys'))}</span><span><kbd>${esc(k.wheel || 'F4')}</kbd>${esc(t('wheelK'))}</span><span><kbd>${esc(k.stop || 'X')}</kbd>${esc(t('stopK'))}</span><span><kbd>/e</kbd>chat</span></div>`;
}

function body() {
  if (S.tab === 'anim') {
    const q = S.q.trim().toLowerCase();
    const list = (S.d.anims || []).filter((a) => fits(a) && (q ? (L(a.label).toLowerCase().includes(q) || a.id.includes(q)) : (S.cat === 'all' || a.cat === S.cat)));
    S.listKey = 'anim:' + (q ? 'q' : S.cat);
    return `<div class="search">${ic('search')}<input class="inp" id="q" placeholder="${esc(t('search'))}" value="${esc(S.q)}" autocomplete="off">${q ? `<span class="qn">${esc(t('found').replace('{n}', list.length))}</span>` : ''}</div>
      ${q ? '' : chips(S.d.cats || [], S.cat, 'cat', true)}
      <div class="body" id="body"><div class="grid">${list.map((a) => tile(a.id)).join('') || `<div class="empty">${esc(t('none'))}</div>`}</div></div>`;
  }
  if (S.tab === 'sit') {
    const q = S.qs.trim().toLowerCase();
    const list = (S.d.poses || []).filter((p) => fits(p) && (q ? (L(p.label).toLowerCase().includes(q) || p.id.includes(q)) : p.kind === S.kind));
    S.listKey = 'sit:' + (q ? 'q' : S.kind);
    return `<div class="search">${ic('search')}<input class="inp" id="qs" placeholder="${esc(t('searchSit'))}" value="${esc(S.qs)}" autocomplete="off">${q ? `<span class="qn">${esc(t('found').replace('{n}', list.length))}</span>` : ''}</div>
      ${q ? '' : chips(S.d.kinds || [], S.kind, 'kind', false)}<div class="tip">${esc(t('sitTip'))}</div>
      <div class="body" id="body"><div class="grid">${list.map((p) => tile(p.id, true)).join('') || `<div class="empty">${esc(t('none'))}</div>`}</div></div>`;
  }
  if (S.tab === 'fav') {
    const n = S.d.slots || 8;
    const mini = Array.from({ length: n }, (_, i) => { const id = S.favs[i]; const it = id && info(id); const a = (i / n) * Math.PI * 2 - Math.PI / 2;
      return `<span class="mw${it ? '' : ' off'}" style="left:${50 + Math.cos(a) * 38}%;top:${50 + Math.sin(a) * 38}%" title="${esc(it ? it.label : t('empty'))}">${ic(it ? it.icon : 'plus')}<i>${i + 1}</i></span>`; }).join('');
    return `<div class="favtop"><div class="miniwheel">${mini}<span class="mwc">${ic('wheel')}<b>${esc((S.d.keys || {}).wheel || 'F4')}</b></span></div>
      <div class="favtxt"><b>${esc(t('fav'))} <em>${S.favs.length}</em></b><small>${esc(t('favTip').replace('{n}', n).replace('{k}', (S.d.keys || {}).wheel || 'F4'))}</small></div></div>
      <div class="body" id="body"><div class="list">${S.favs.map((id, i) => { const it = info(id); if (!it) return ''; return `<div class="li"><span class="slot${i < n ? '' : ' off'}">${i < n ? i + 1 : '·'}</span>
        <span class="ico">${ic(it.icon)}</span><div class="nm"><b>${esc(it.label)}</b><small>${esc(it.sub)}</small></div>
        <div class="acts"><button class="ib" data-play="${esc(id)}"${it.sit ? ' data-place="1"' : ''}>${ic('play')}</button><button class="ib" data-mv="${i}" data-dir="-1">${ic('up')}</button><button class="ib" data-mv="${i}" data-dir="1">${ic('down')}</button><button class="ib" data-fav="${esc(id)}">${ic('trash')}</button></div></div>`; }).join('') || `<div class="empty">${esc(t('favEmpty'))}</div>`}</div></div>`;
  }
  // admin
  const seats = S.d.seats || [];
  const p = S.prop;
  const names = ['X', 'Y', 'Z', 'RX', 'RY', 'RZ'];
  const poses = (S.d.poses || []);
  if (!S.np.pose && poses.length) S.np.pose = poses[0].id;
  const kinds = S.d.kinds || [];
  return `<div class="body" id="body">
    <h3>${esc(t('newSeat'))}</h3>
    <div class="card">
      <label class="fl"><span>${esc(t('pose'))}</span><select class="inp" id="np-pose">${kinds.map((k) => `<optgroup label="${esc(L(k.label))}">${poses.filter((x) => x.kind === k.id).map((x) => `<option value="${esc(x.id)}"${S.np.pose === x.id ? ' selected' : ''}>${esc(L(x.label))}${x.sex ? (x.sex === 'm' ? ' (M)' : ' (F)') : ''}</option>`).join('')}</optgroup>`).join('')}</select></label>
      <label class="fl"><span>${esc(t('name'))}</span><input class="inp" id="np-label" maxlength="60" value="${esc(S.np.label)}"></label>
      <label class="chk"><input type="checkbox" id="np-blip"${S.np.blip ? ' checked' : ''}><i></i>${esc(t('blip'))}</label>
      <button class="btn" data-a="seatnew">${ic('plus')}${esc(t('placeBtn'))}</button>
      <small class="muted">${esc(t('placeTip'))}</small>
    </div>
    <h3>${esc(t('seats'))}</h3>
    <div class="list">${seats.map((s) => `<div class="li"><span class="slot">${s.id}</span><div class="nm"><b>${esc(s.label || (PID[s.pose] ? L(PID[s.pose].label) : s.pose))}</b><small>${esc(s.pose)}${s.model ? ' · ' + esc(s.model) : ''}</small></div>
      <div class="acts"><button class="ib" data-tps="${s.id}">${ic('tp')}</button><button class="ib" data-dels="${s.id}">${ic('trash')}</button></div></div>`).join('') || `<div class="empty">${esc(t('noSeats'))}</div>`}</div>
    <h3>${esc(t('prop'))}</h3>
    ${p && p.id ? `<div class="card"><b>${esc(L(p.label))}</b>
      <div class="sliders">${names.map((nm, i) => { const rot = i >= 3; return `<label class="sl"><span>${nm}<b id="sv${i}">${Number(p.off[i] || 0).toFixed(rot ? 0 : 3)}</b></span><input type="range" data-ax="${i}" min="${rot ? -180 : -0.4}" max="${rot ? 180 : 0.4}" step="${rot ? 1 : 0.005}" value="${p.off[i] || 0}"></label>`; }).join('')}</div>
      <button class="btn sm" data-a="print">${esc(t('print'))}</button></div>`
      : `<div class="card row"><span class="muted" style="flex:1">${esc(t('propNone'))}</span><button class="btn gh sm" data-a="propinfo">${esc(t('refresh'))}</button></div>`}
  </div>`;
}

function render() {
  if (S.view !== 'panel') return;
  const root = $('panel');
  const sc = $('body') ? $('body').scrollTop : 0;
  const cs = root.querySelector('.cats') ? root.querySelector('.cats').scrollLeft : 0;
  root.hidden = false;
  const prevKey = S.listKey + '|' + S.tab;
  tile.n = 0;
  root.innerHTML = header() + body() + nowBar() + foot();
  if (S.listKey + '|' + S.tab !== prevKey) root.classList.add('enter'); else root.classList.remove('enter');
  bind(root);
  if ($('body')) $('body').scrollTop = sc;
  if (root.querySelector('.cats')) root.querySelector('.cats').scrollLeft = cs;
  edges(root);
}
// setas e sombras da barra de categorias + sombras da lista
function edges(root) {
  const c = root.querySelector('.cats'), bar = root.querySelector('.catbar');
  if (c && bar) {
    const upd = () => { bar.classList.toggle('at-l', c.scrollLeft < 4); bar.classList.toggle('at-r', c.scrollLeft + c.clientWidth > c.scrollWidth - 4); };
    c.onscroll = upd; upd();
    const on = c.querySelector('.cat.on');
    if (on && !c.dataset.seen) { c.dataset.seen = 1; }
  }
  const b = $('body');
  if (b) {
    const upd = () => { b.classList.toggle('sh-t', b.scrollTop > 4); b.classList.toggle('sh-b', b.scrollTop + b.clientHeight < b.scrollHeight - 4); };
    b.addEventListener('scroll', upd, { passive: true }); upd();
  }
}

function bind(root) {
  root.querySelector('[data-a="close"]').onclick = close;
  root.querySelector('[data-a="lang"]').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); };
  root.querySelectorAll('[data-t]').forEach((b) => b.onclick = async () => { S.tab = b.dataset.t; if (S.tab === 'adm') await loadProp(); render(); if ($('body')) $('body').scrollTop = 0; });
  root.querySelectorAll('[data-cat]').forEach((b) => b.onclick = () => { S.cat = b.dataset.cat; render(); $('body').scrollTop = 0; centerChip(); });
  root.querySelectorAll('[data-kind]').forEach((b) => b.onclick = () => { S.kind = b.dataset.kind; render(); $('body').scrollTop = 0; centerChip(); });
  root.querySelectorAll('[data-hscroll]').forEach((el) => el.onwheel = (e) => { if (Math.abs(e.deltaY) > Math.abs(e.deltaX)) { el.scrollLeft += e.deltaY; e.preventDefault(); } });
  const q = root.querySelector('#q');
  if (q) { q.oninput = () => { S.q = q.value; const pos = q.selectionStart; render(); const n = $('q'); n.focus(); n.setSelectionRange(pos, pos); }; }
  const qs = root.querySelector('#qs');
  if (qs) { qs.oninput = () => { S.qs = qs.value; const pos = qs.selectionStart; render(); const n = $('qs'); n.focus(); n.setSelectionRange(pos, pos); }; }
  root.querySelectorAll('[data-cnav]').forEach((b) => b.onclick = () => { const c = root.querySelector('.cats'); if (c) c.scrollBy({ left: Number(b.dataset.cnav) * c.clientWidth * .7, behavior: 'smooth' }); });
  root.querySelectorAll('.cats').forEach((c) => {   // arrastar com o mouse / drag to scroll
    c.onmousedown = (e) => { CDRAG = { c, x0: e.clientX, s0: c.scrollLeft, moved: false }; };
    c.addEventListener('click', (e) => { if (c.dataset.moved) { e.stopPropagation(); e.preventDefault(); delete c.dataset.moved; } }, true);
  });
  root.querySelectorAll('[data-fav]').forEach((b) => b.onclick = (e) => { e.stopPropagation(); toggleFav(b.dataset.fav); });
  root.querySelectorAll('[data-here]').forEach((b) => b.onclick = (e) => { e.stopPropagation(); post('play', { id: b.dataset.here }); });
  root.querySelectorAll('[data-play]').forEach((b) => b.onclick = () => post(b.dataset.place ? 'place' : 'play', { id: b.dataset.play }));
  root.querySelectorAll('[data-mv]').forEach((b) => b.onclick = () => {
    const i = Number(b.dataset.mv), j = i + Number(b.dataset.dir);
    if (j < 0 || j >= S.favs.length) return;
    [S.favs[i], S.favs[j]] = [S.favs[j], S.favs[i]];
    saveFavs();
  });
  const st = root.querySelector('[data-a="stop"]'); if (st) st.onclick = () => post('stop');
  root.querySelectorAll('[data-tps]').forEach((b) => b.onclick = () => post('seatTp', { id: Number(b.dataset.tps) }));
  root.querySelectorAll('[data-dels]').forEach((b) => b.onclick = () => post('seatDelete', { id: Number(b.dataset.dels) }));
  const npP = $('np-pose'); if (npP) npP.onchange = () => { S.np.pose = npP.value; };
  const npL = $('np-label'); if (npL) npL.oninput = () => { S.np.label = npL.value; };
  const npB = $('np-blip'); if (npB) npB.onchange = () => { S.np.blip = npB.checked; };
  const sn = root.querySelector('[data-a="seatnew"]'); if (sn) sn.onclick = () => post('seatNew', { pose: S.np.pose, label: S.np.label, blip: S.np.blip });
  const pi = root.querySelector('[data-a="propinfo"]'); if (pi) pi.onclick = async () => { await loadProp(); render(); };
  root.querySelectorAll('[data-ax]').forEach((r) => r.oninput = () => {
    const i = Number(r.dataset.ax);
    S.prop.off[i] = Number(r.value);
    $('sv' + i).textContent = S.prop.off[i].toFixed(i >= 3 ? 0 : 3);
    post('propAdjust', { off: S.prop.off });
  });
  const pr = root.querySelector('[data-a="print"]'); if (pr) pr.onclick = () => post('propAdjust', { off: S.prop.off, print: true });
}

let CDRAG = null;
window.addEventListener('mousemove', (e) => {
  if (!CDRAG) return;
  const dx = e.clientX - CDRAG.x0;
  if (Math.abs(dx) > 4) { CDRAG.moved = true; CDRAG.c.classList.add('drag'); CDRAG.c.dataset.moved = 1; }
  CDRAG.c.scrollLeft = CDRAG.s0 - dx;
});
window.addEventListener('mouseup', () => { if (CDRAG) { CDRAG.c.classList.remove('drag'); CDRAG = null; } });
function centerChip() {
  const c = document.querySelector('.cats'), on = c && c.querySelector('.cat.on');
  if (on) c.scrollTo({ left: on.offsetLeft - c.clientWidth / 2 + on.offsetWidth / 2, behavior: 'smooth' });
}
async function loadProp() {
  const r = await post('propInfo');
  S.prop = r && r.id ? { id: r.id, label: r.label, off: (r.off || [0, 0, 0, 0, 0, 0]).slice(0, 6).map(Number) } : null;
}

function close() {
  S.view = null;
  $('panel').hidden = true;
  $('wheel').hidden = true;
  post('close');
}

// ---------------------------------------------------------------------------- roda rápida
let wheelSlots = [];
function wheel() {
  const n = S.d.slots || 8;
  wheelSlots = Array.from({ length: n }, (_, i) => S.favs[i] || null);
  const el = $('wheel');
  el.hidden = false;
  const R = 10.5; // rem
  el.innerHTML = `<div class="wh"><div class="ring"></div>${wheelSlots.map((id, i) => {
    const ang = (i / n) * Math.PI * 2 - Math.PI / 2;
    const x = 14.5 + Math.cos(ang) * R, y = 14.5 + Math.sin(ang) * R;
    const it = id && info(id);
    return `<div class="sl8${it ? '' : ' empty'}" data-w="${i}" style="left:${x}rem;top:${y}rem"><small>${i + 1}</small><span class="ico">${ic(it ? it.icon : 'star')}</span><b>${esc(it ? it.label : t('empty'))}</b></div>`;
  }).join('')}<div class="center${S.current ? ' stop' : ''}" id="wc"><h2>${esc(S.current ? t('stop') : t('title'))}</h2><small>${esc(S.current ? t('wheelStop') : t('wheelHelp'))}</small></div></div>`;
  S.hov = -1;
  $('wc').onclick = () => { if (S.current) post('stop'); close(); };
  el.querySelectorAll('[data-w]').forEach((s) => {
    s.onmouseenter = () => hover(Number(s.dataset.w));
    s.onclick = () => pickWheel(Number(s.dataset.w));
  });
}
function hover(i) {
  S.hov = i;
  document.querySelectorAll('.sl8').forEach((s) => s.classList.toggle('hov', Number(s.dataset.w) === i));
  const id = wheelSlots[i];
  const it = id && info(id);
  const c = $('wc');
  if (c) { c.classList.remove('stop'); c.innerHTML = `<h2>${esc(it ? it.label : t('empty'))}</h2><small>${esc(it ? it.sub : '')}</small>`; }
}
function pickWheel(i) {
  const id = wheelSlots[i];
  if (!id) return;
  S.view = null;
  $('wheel').hidden = true;
  post('play', { id, fromWheel: true });
}
document.addEventListener('mousemove', (e) => {
  if (S.view !== 'wheel') return;
  const cx = window.innerWidth / 2, cy = window.innerHeight / 2;
  const dx = e.clientX - cx, dy = e.clientY - cy;
  if (Math.hypot(dx, dy) < 60) return;
  const n = wheelSlots.length;
  let a = Math.atan2(dy, dx) + Math.PI / 2;
  if (a < 0) a += Math.PI * 2;
  const i = Math.round(a / (Math.PI * 2 / n)) % n;
  if (i !== S.hov) hover(i);
});
// TAB / roda do mouse não chegam ao jogo enquanto a roda está aberta
document.addEventListener('keydown', (e) => { if (S.view && e.key === 'Tab') e.preventDefault(); });
document.addEventListener('wheel', (e) => { if (S.view === 'wheel') e.preventDefault(); }, { passive: false });
document.addEventListener('keyup', (e) => {
  if (e.key === 'Escape' && S.view) close();
  if (S.view === 'wheel' && e.key === (S.d.keys && S.d.keys.wheel || 'F4')) { if (S.hov >= 0 && wheelSlots[S.hov]) pickWheel(S.hov); else close(); }
});
document.addEventListener('contextmenu', (e) => { if (S.view === 'wheel') { e.preventDefault(); close(); } });

// ---------------------------------------------------------------------------- dica e mira
function hint(m) {
  const el = $('hint');
  if (!m.show) { el.hidden = true; gx('hint', []); return; }
  if (m.cancel) { el.hidden = true; gx('hint', [[m.key || 'X', m.text || '']]); return; }
  gx('hint', []);
  el.hidden = false;
  $('hint-k').textContent = m.key || 'X';
  $('hint-t').textContent = m.text || '';
}
function aimHud(m) {
  const el = $('aimhud');
  if (!m.show) { el.hidden = true; gx('aim', []); return; }
  el.hidden = false;
  el.classList.toggle('lock', !!m.lock);
  el.classList.toggle('far', !!m.far);
  el.querySelector('.ah-title').textContent = m.title || '';
  el.querySelector('.ah-far').textContent = m.far ? (S.lang === 'en' ? 'too far' : 'muito longe') : '';
  el.querySelector('.ah-target').textContent = m.target || '';
  el.querySelector('.ah-info').textContent = m.info || '';
  gx('aim', (m.keys || []).filter(gxIs));
  el.querySelector('.ah-keys').innerHTML = (m.keys || []).filter((x) => !gxIs(x)).map(([k, v]) => `<span><kbd>${esc(k)}</kbd>${esc(v)}</span>`).join('');
}

// ---------------------------------------------------------------------------- mensagens
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open' || m.action === 'wheel') {
    S.d = m.data || {}; S.lang = m.lang || S.lang; S.favs = (S.d.favs || []).slice(); S.current = S.d.current || null;
    index();
    if (m.action === 'open') {
      S.view = 'panel';
      if (m.tab) S.tab = m.tab;
      if (S.tab === 'adm' && !S.d.admin) S.tab = 'anim';
      $('wheel').hidden = true;
      render();
      const q = $(S.tab === 'sit' ? 'qs' : 'q'); if (q && (S.tab === 'anim' || S.tab === 'sit')) q.focus();
    } else {
      S.view = 'wheel';
      $('panel').hidden = true;
      wheel();
    }
  } else if (m.action === 'close') { S.view = null; $('panel').hidden = true; $('wheel').hidden = true; }
  else if (m.action === 'current') { S.current = m.id || null; if (S.view === 'panel') render(); }
  else if (m.action === 'seats') { if (S.d) { S.d.seats = m.seats || []; if (S.view === 'panel' && S.tab === 'adm') render(); } }
  else if (m.action === 'toast') toast(m.msg, m.kind);
  else if (m.action === 'hint') hint(m);
  else if (m.action === 'aim') aimHud(m);
});

// ============================================================================
//  Garden · cancelar discreto
//  O "X cancelar / voltar / parar" sai das caixas grandes e vira um botãozinho
//  no canto superior esquerdo, logo abaixo da hora, da voz e da temperatura.
// ============================================================================
const GX_KEYS = /^(x|alt|esc|backspace|bksp|\[x\])$/i;
const GX_WORDS = /^(cancelar|cancel|voltar|back|sair|exit|parar|stop|desistir|give up|levantar|stand up|largar|drop)\b/i;
const GX_EXACT = /^(cancelar|cancel|voltar|back|parar|stop|desistir|give up|levantar|stand up)$/i;
function gxIs(k) {
  if (!k) return false;
  if (k.cancel) return true;
  const key = String((Array.isArray(k) ? k[0] : (k.key ?? k.k)) ?? '').trim();
  const lb = String((Array.isArray(k) ? k[1] : (k.label ?? k.t ?? k.text)) ?? '').trim();
  return (GX_KEYS.test(key) && GX_WORDS.test(lb)) || GX_EXACT.test(lb);
}
const GX_SET = {};
function gx(id, list) {
  let box = document.getElementById('gx-cancel');
  if (!box) {
    const st = document.createElement('style');
    st.textContent = '#gx-cancel{position:fixed;left:1.4vw;top:13.5vh;z-index:9999;display:flex;flex-direction:column;align-items:flex-start;gap:.5vh;pointer-events:none}' +
      '#gx-cancel[hidden]{display:none!important}' +
      '#gx-cancel .gx{display:inline-flex;align-items:center;gap:.6vh;height:2.4vh;padding:0 1vh 0 .3vh;border-radius:99px;background:rgba(27, 28, 30, .78);border:1px solid rgba(255, 255, 255, .1);' +
      'font:600 1.05vh/1 Inter,sans-serif;letter-spacing:.05em;text-transform:uppercase;color:#c9cdd2;text-shadow:0 1px 3px rgba(0, 0, 2, .6);white-space:nowrap;animation:gxIn .25s ease}' +
      '#gx-cancel kbd{display:inline-grid;place-items:center;min-width:1.8vh;height:1.8vh;padding:0 .45vh;border-radius:99px;background:#2bb5d8;color:#1b1c1f;font:800 .95vh/1 Inter,sans-serif;box-shadow:none;margin:0;border:0}' +
      '@keyframes gxIn{from{opacity:0;transform:translateX(-.6vh)}}';
    document.head.appendChild(st);
    box = document.createElement('div');
    box.id = 'gx-cancel';
    box.hidden = true;
    document.body.appendChild(box);
  }
  GX_SET[id] = (list || []).map((k) => (Array.isArray(k) ? { key: k[0], label: k[1] } : { key: k.key ?? k.k, label: k.label ?? k.t ?? k.text }));
  const all = [];
  Object.keys(GX_SET).forEach((n) => GX_SET[n].forEach((i) => all.push(i)));
  const e = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  box.innerHTML = all.map((i) => '<span class="gx"><kbd>' + e(i.key) + '</kbd>' + e(i.label) + '</span>').join('');
  box.hidden = !all.length;
}
