fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'ado_cat_pack_2'
author 'ADO'
description 'ADO Cat Pack 2 - twelve coat presets for the a_c_cat_01 domestic cat (standalone).'
version '2.1.0'

client_script 'client/main.lua'

-- Streamed files (loaded by RedM from stream/ by file stem unless registered):
--   ado_cat2_coats.ytd    12 coat head albedo textures (Option A .ymt set)
--   ado_cat2_cat.ytd      42 full coat textures (Option B set: ab/n/ma/iris/cornea/fur)
--   ado_cat2_bowl.ytd/.ydr, ado_cat2_post.ytd/.ydr, ado_cat2_bed.ytd/.ydr
--                         the three props (compiled; integrated from
--                         hemnhamaamin/ado-cat-pack-2, verified offline)
--   ado_cat2_props.ytyp   prop archetypes - raw XML form, registered below.
--                         If a build does not register the raw form, open it
--                         in CodeX/CodeWalker's YTYP editor and save compiled.
--
-- NOT registered (yet): stream/a_c_cat_01.ymt (PED_METADATA_FILE) - the one
-- remaining compiled asset, plus stream/a_c_cat_01.ydd if the Option B
-- drawables are used. See ado_cat_pack_2_source/meta/MISSING_ASSETS.md.
-- Once a verified compiled .ymt exists, register it like this:
files {
    'stream/ado_cat2_props.ytyp',
    -- 'stream/a_c_cat_01.ymt',
}
data_file 'DLC_ITYP_REQUEST' 'stream/ado_cat2_props.ytyp'
-- data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'
