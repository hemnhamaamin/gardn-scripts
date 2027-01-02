# Kawaii Cat Wand (ado_cat_wand_01) — build notes

Made from the user's reference illustration
(`../reference/cat_wand_reference.png`) with the verified ADO parasol
writer pipeline (native RSC8 YDR v162 / YTD v2 / YTYP, `standard`
shader, stride-32 FVF, DEC3N). Only the painting and part builders are
new; writers and the 31-island atlas layout are shared with
`ado_parasol_08/09`.

## Height — exactly 75 cm (user requirement)

Parts are modelled along +Z (bell at -Z, cat at +Z) at ~0.95 m span,
then uniformly scaled in `build_prop._scale_to_height` so the Z
bounding-box span is **0.7500 m**, and shifted so the grip origin sits
0.30 m above the bell bottom (top at +0.45 m). Built bbox:
x [-0.198, 0.205] (≈40 cm wingspan), y [-0.075, 0.121], z [-0.30, +0.45].

## Reference breakdown → build mapping

| Reference element | Build feature |
|---|---|
| Big round pink cat head, tilted charm | Single head sphere (face painted on it — cheek/muzzle sub-spheres were tried and removed: each repeats the whole face texture); left ear slightly lower/outward |
| Huge glossy oval eyes, blue reflection, tiny nose/ω mouth, blush strokes, whiskers | Painted on the `cat_face` island (face_cyl UV: features centred u≈0.42/0.58, v≈0.45) |
| Pointed pink ears, white inner fluff | Cone ears + painted inner-ear tuft island |
| Faceted gold gem on ear + small floating gold star | Flattened low-seg sphere (`gems` island, pale-gold facets) + star prism (`star_gem`) above-left of the ear |
| White angel wings, one up / one down-left | 3 custom smooth feathers per wing fanning from behind the head (right wing up-right, left wing down-left), white feather painting with rachis/barbs |
| Huge pink satin bow, pearl centre | Teardrop ribbon loops that curl back to the knot, two ribbon tails, cream pearl sphere (`gold` island) |
| Tiny gold paw under the bow | Small gold paw spheres with cream toe beans gripping below the pearl |
| Pink/white candy-striped stick | Tube with diagonal-stripe painted `shaft` island (2 u-cycles × 9 v-cycles ≈45°) |
| Pink heart bead | Extruded heart prism above the bell |
| Gold bell end with slit | Lathe bell profile, banded gold painting + dark slit stripe |

## Material parameters

Same verified packing as the fixed parasols: R=metallic,
G=roughness, B=AO=255 on every island. Satin (0,185,255), face/ears
(0,232–238,255), glossy candy stick (0,120,255), gold parts
(235,65,255), gem (185,95,255), wings matte (0,240,255).

## Verification

`tools/verify_native.py`: **119 PASS** (`../checks/verify_native.log`).
Stream sizes: .ydr 67,405 B, .ytd 169,883 B, .ytyp 568 B.
**Not yet live-tested in RedM.** Previews (`../previews/`) are
per-pixel software renders with flat shading — in game, smooth vertex
normals soften the wings/face. First checks in game: face readability
at holding distance, bow loop shape from the front, wing look from
behind, and hand-grip attach offset (origin = grip).
