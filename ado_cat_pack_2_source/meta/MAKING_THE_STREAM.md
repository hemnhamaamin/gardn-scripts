# MAKING THE STREAM FILES — what is built, what is not, and how to finish

**Eight of the ten stream files exist and are real.** Seven were compiled here,
without the game, with [openRAGE](https://github.com/Two-Play/openRAGE)'s RDR2
writers; every one was read back and checked before being written into
`stream/`. The eighth, `ado_cat2_props.ytyp`, is the archetype description in
raw XML — the form RedM's metadata loader reads directly.

| File | Size | Contents |
| --- | --- | --- |
| `ado_cat2_cat.ytd` | 4.94 MB | all 42 cat textures: 6 × (albedo 2048², normal 1024², packed 1024², iris 512² BC3, cornea 256²) + 12 fur control maps 512², BC1/BC3 with full mip chains |
| `ado_cat2_bowl.ytd` | 295 kB | the bowl's four maps (1024² BC1 + the 4×4 profile block) |
| `ado_cat2_post.ytd` | 149 kB | the post's four maps |
| `ado_cat2_bed.ytd` | 280 kB | the bed's four maps |
| `ado_cat2_bowl.ydr` | 18 kB | the bowl mesh: 3 195 vertices, 1 065 triangles, bounds 18 × 18 × 5.07 cm |
| `ado_cat2_post.ydr` | 40 kB | the post mesh: 7 440 vertices, 2 480 triangles, 36 × 36 × 58 cm |
| `ado_cat2_bed.ydr` | 80 kB | the bed mesh: 13 248 vertices, 4 416 triangles, 56 × 43.2 × 10.2 cm |
| `ado_cat2_props.ytyp` | 3 kB | three archetypes — `ado_cat2_bowl`, `ado_cat2_post`, `ado_cat2_bed` — bounding boxes taken from the `.ydr` headers |

Check them yourself, with a reader that shares no code with the writer:

```bash
python3 source/tools/check_stream_files.py --dir ado_cat_pack_2/stream
# [  ok  ] ado_cat2_cat.ytd   4,935,806 B  RSC8 v2  pages 9,328+29,753,344 B
# ... 8 ok, 0 failures, 2 missing
```

The check is not cosmetic. For an RSC8 file it inflates the pages with a plain
zlib inflater and compares their length with the two page sizes in the header —
an implementation independent of the Rust writer that produced them. For the
`.ytyp` it parses the XML and requires the three archetypes to be named and
bounded.

---

## The two that are still missing, and the exact reason

| File | What it needs | Why that cannot be done here |
| --- | --- | --- |
| `a_c_cat_01.ydd` | the vanilla cat's skeleton and its vertex weighting | every one of the twelve variations must be skinned to the game's own bones, and bend with the game's animations. Those bones exist only inside `a_c_cat_01.ydd` in your installation. A drawable built without them loads and then falls apart or crashes. |
| `peds.ymt` (or `ado_cat2_cat.ymt`) | a vanilla `peds.ymt` as a template | RDR2 metadata is a structure-described binary: openRAGE's writer rebuilds a file *from its own XML* and takes the layout from the original — `crates/rage-formats/src/meta/write_rdr2.rs` states it in its first paragraph. Only your `peds.ymt` describes `a_c_cat_01`'s three vanilla presets, and a hand-written one would break every ped on the server. |

Nothing here pretends otherwise: `check_stream_files.py` lists exactly these two
as missing, `stream_manifest.csv` records each file's status, and
`data/ado_cat2_outfits.lua` keeps its indices `nil` until they are decoded.

## Why the `.ytyp` is raw XML and not compiled

Same reason as the metadata: there is no offline compiler that can create an
RDR2 meta file from nothing. The raw XML form is the supported alternative —
RedM parses an XML-content `.ytyp` when the extension is `.ytyp` — and
Disquse's template (the one distributed with the Cfx custom-model tutorial) is
what `source/tools/make_ytyp.py` reproduces field for field, with our own
numbers. It is already wired:

```lua
files { 'stream/ado_cat2_props.ytyp' }
data_file 'DLC_ITYP_REQUEST' 'stream/ado_cat2_props.ytyp'
```

If a build does not register the archetypes, open the file in CodeWalker's RDR2
YTYP editor and save it as compiled — three items, nothing to retype — then run
`finalize_stream.py --write --disable-ytyp` if you need the line off for a
different file name.

**The props have no collision.** The `.ydr` files carry none, so they are
decorative: a cat walks through them. Collision is a separate asset (a physics
dictionary); it is not faked here.

---

## Finishing it — two steps, about an hour

You need a Windows machine with Red Dead Redemption 2 installed, CodeWalker, and
your own copies of `a_c_cat_01.ydd`, `a_c_cat_01.ytd` and `peds.ymt` (extracted
from your game with OpenIV or CodeWalker — your files, your pack).

### Step 1 — the twelve cats (30–45 minutes, no art work)

The art is finished: 42 textures compiled into `ado_cat2_cat.ytd`, and the
working atlas layout in `source/authoring/atlas_layout.json`.

1. In CodeWalker, export `a_c_cat_01.ydd` to XML — this is the *template
   drawable*: skeleton, shaders, vertex layout, all already correct.
2. Duplicate its drawable twelve times, one per key, in the order in
   `checks/outfits.csv`. For each copy change only the **texture names** to that
   key's set (`ado_cat2_salt_ab`, `ado_cat2_salt_n`, `ado_cat2_salt_ma`,
   `ado_cat2_salt_iris`, `ado_cat2_salt_cornea`, `ado_cat2_salt_short_fur` …)
   and keep the skeleton, the weights and the shaders exactly as they are.
3. Save as `a_c_cat_01.ydd.xml` and compile it — either re-import the XML in
   CodeWalker, or with openRAGE once you have the template file:
   `openrage replace-model a_c_cat_01.ydd a_c_cat_01.ydd.xml --out a_c_cat_01.ydd`
4. Open `peds.ymt` in CodeWalker's meta editor, find the `a_c_cat_01` entry and
   add twelve outfit presets pointing at the twelve drawables, leaving presets
   0–2 exactly where they are. Save it as `peds.ymt` — or as
   `ado_cat2_cat.ymt` if you prefer the pack's own name; `finalize_stream.py`
   accepts either and there must be **one** metadata owner
   (`docs/COEXISTENCE.md`).
5. Copy both files into `stream/` and dump the metadata to XML:
   ```bash
   openrage-cli xml stream/ado_cat2_cat.ymt > /tmp/peds_ymt.xml   # or CodeWalker
   ```
6. Read the twelve real indices out of the dump — never off a row count:
   ```bash
   python3 source/tools/decode_ymt.py --dump /tmp/peds_ymt.xml
   python3 source/tools/decode_ymt.py --dump /tmp/peds_ymt.xml \
       --map salt_short=3,salt_fluffy=4,... --ymt stream/ado_cat2_cat.ymt --apply
   ```
7. Wire and verify:
   ```bash
   python3 source/tools/finalize_stream.py --write
   python3 source/tools/check_stream_files.py --dir ado_cat_pack_2/stream --strict
   python3 source/tools/test_lua.py
   ```
   The selector stops saying `0/12 indices resolved`; `/adocat list` shows all
   twelve with their real indices.

### Step 2 — test

Install, start the server, and work through `docs/TEST_PLAN.md`. Nothing in this
pack claims a live result until you have done that.

---

## Rebuilding the eight files from source

They are reproducible from this repository:

```bash
# one-time: build the compiler (see source/tools/ado_build/README.md)
git clone --depth 1 https://github.com/Two-Play/openRAGE
cp -r source/tools/ado_build openRAGE/crates/ado_build
cd openRAGE && cargo build --release -p ado_build
export ADO_BUILD=$PWD/target/release/ado_build

# then, from this repository
cd source/tools
python3 make_coats.py            # art (if you changed the coats)
python3 compress_textures.py     # 54 DDS
python3 make_drawable_xml.py     # mesh -> RDR2Drawable XML
python3 build_stream.py          # -> the seven compiled files, verified
python3 make_ytyp.py             # -> ado_cat2_props.ytyp from the .ydr bounds
python3 finalize_stream.py       # stream table + manifest plan
```

## Why not the other shortcuts

| Shortcut | Why it fails |
| --- | --- |
| Recolour one vanilla texture | gives one look, not twelve |
| GTA V exporter (Blender + Sollumz) | writes GTA V resource versions; RedM will not load them |
| Hand-written `RSC8` bytes | valid size and header still means nothing without the game's skeleton and metadata structures |
| Guessing the outfit indices from the order | a wrong index silently puts the wrong cat in the world, and the pack cannot detect it at runtime |
| Ship the two missing files as placeholders | the pack would install and then break a running server — the exact opposite of what this pack is for |
