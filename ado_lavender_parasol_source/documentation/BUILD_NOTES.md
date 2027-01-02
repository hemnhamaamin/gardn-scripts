# Lavender Lace Parasol (ado_parasol_09) — build notes

Second ADO parasol, made from the user's reference illustration
(`../reference/lavender_parasol_reference.png`). It reuses the fully
verified `ado_parasol_08` writer pipeline (native RSC8 YDR v162 /
YTD v2 / YTYP meta, `standard` shader, stride-32 FVF with white
COLOUR stream, DEC3N normals/tangents) and the same 31-island atlas
layout, dimensions and ricx_parasol attach assumptions. `ado_parasol_08`
sources and stream files are untouched.

## Reference breakdown → build mapping

| Reference element | Build feature |
|---|---|
| Pale lilac canopy, white lace overlay | `paint_canopy`: alternating lilac panels, white eyelet lace rings near rim, white lace flowers, pale seams |
| White lace border + scalloped edge | White hem band in texture + 48 flattened scallop bobbles around the rim geometry (`build_canopy`) |
| Gold vine embroidery + leaves | Gold vine arcs painted on canopy; gold `leaf` island; gold vine + blossoms painted on the enamel hook island |
| Gold star sparkles on cloth | Gold 4-point stars painted across the canopy disc |
| Soft pink roses + buds | Reuses the 08 rose geometry/placement (9 canopy roses/buds, gold-leaf flankers) with softer pink painting |
| Gold ribs crown→rim | Thin gold rib tubes laid over the cloth in `build_rib_tips`, brass tips at the edge |
| Big lavender satin bow at crown | Enlarged bow loops (0.088 m) + 3 back loops replacing the 08 leaf plume |
| Long flowing ribbon tails | Tails drape over the rim then hang ~0.49 m below it in an S-wave, widening toward the ends |
| Polished gold shaft + collar | Shaft atlas painted brushed gold (metallic specular), brass collar geometry retained |
| Gold finial ball | Finial island repainted gold, metallic specular |
| Purple cat clinging to handle | Cat head moved from crown medallion (08) to the shaft above the hook: purple face paint, open magenta eyes, pink inner ears/nose, neck bow; front paws grip the shaft (in `cat_head` mesh), existing hook paws retained; enamel body/tail tube follows shaft→hook curve (hook_band island, glossy dielectric specular); pink star prism inside the tail curl |
| Pink gems (bow centre, tail star, neck bow) | `gems`/`star_gem` islands repainted pink |

## Deliberate simplifications

- **Sheer fabric → opaque.** The reference canopy/ribbons are
  translucent; true alpha transparency in the `standard` shader
  (alpha bucket) was not risked on a proven-working pipeline. The
  cloth is painted very pale lilac/white lace to suggest sheerness.
- **Stylised cat.** The reference cat is a full sculpted figure; here
  it is head + gripping paws + enamel body/tail tube in the same
  stylised language as the 08 cat/paws, which read well in game.
- **Previews** are rough painter-algorithm renders (per-triangle
  centroid texture sampling); the faceted look and occasional dark
  rose facets are preview artifacts, not texture defects. The
  `.blend` source was not regenerated (no Blender available).

## Material parameters (learned from the 08 daylight-black bug)

Specular `_ma` packing is R=metallic, G=roughness, **B=ambient
occlusion — 255 on every island**. Lavender values: cloth/lace
(0, ~228–232, 255), satin bow/ribbons (0, ~190–195, 255) for sheen,
gold shaft/finial (235–240, 60–70, 255), enamel cat body
(0, 105, 255) glossy dielectric, gold-thread leaves (170, 145, 255),
pink gems dielectric (0, 50–60, 255). Decoded shipped `_ma`:
mean (12, 206, 255). Diffuse/normal packing unchanged from 08.

## Verification

`tools/verify_native.py`: **124 PASS** (log in `../checks/`).
Stream sizes: .ydr 526,233 B, .ytd ~598 KB, .ytyp 551 B.
**Not yet live-tested in RedM** — first check: overhead daylight view
(the decisive case from the 08 bug), then the usual lighting matrix.
Watch: long tails vs character collision at stock attach offsets,
and whether the bow plume loops read well at distance.
