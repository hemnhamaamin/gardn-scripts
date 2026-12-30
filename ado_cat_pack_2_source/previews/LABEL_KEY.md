# Preview label key (external — no text is burned into the images)

All images in this folder are **source previews**, not in-game screenshots.

## atlas_six_short.png / atlas_six_fluffy.png
One row, six coat albedo atlases (512², shown at 256²), left → right in
reference order:

1. Salt and Pepper (`salt_*`)
2. Bengal (`bengal_*`)
3. Cinnamon (`cinnamon_*`)
4. Ghost Black (`ghost_*`)
5. Dilute Calico (`calico_*`)
6. Tuxedo (`tuxedo_*`)

`atlas_six_short.png` = short versions, `atlas_six_fluffy.png` = fluffy versions.

## atlas_pairs.png
Six rows in the same coat order as above; in each row the **left** image is
the short version and the **right** image is the fluffy version of that coat.

## silhouette_lengths.png
Rendered from the real YDD vertex data (LodHigh geometry) of the three
`a_c_cat_01` head drawables. Top row = side view, bottom row = front view.
Left → right: `EIrDKDA_0x4EDA21A3` (short candidate used by ADO2 short
outfits), `dQvNnCA_0xF4156C13` (middle, unused by ADO2), `BuRZpAA_0xC6F111CB`
(fluffy candidate used by ADO2 fluffy outfits). Measured front widths are
in `silhouette_lengths.txt` next to this key.

## props_iso.png
Isometric renders of the three prop source meshes, left → right:
`ado_cat2_bowl` (feeding bowl), `ado_cat2_post` (scratching post),
`ado_cat2_bed` (pet bed). Each object is fitted to the frame individually —
use `scene_scale.png` for relative scale.

## scene_scale.png
True-scale side scene (900 px = 1 m, common ground line): the adult cat
silhouette (from the BuRZpAA YDD data, bind pose corrected so paws rest on
the ground line) followed left → right by the bowl, scratching post and bed
silhouettes from their source OBJs at their real sizes.
