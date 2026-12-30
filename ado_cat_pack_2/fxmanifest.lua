fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'ado_cat_pack_2'
author 'ADO'
description 'ADO Cat Pack 2 - twelve coat presets for the a_c_cat_01 domestic cat (standalone).'
version '2.0.1'

client_script 'client/main.lua'

-- Streamed texture dictionaries (loaded by RedM from stream/ by file stem):
--   ado_cat2_coats.ytd  12 coat head albedo textures, names a_c_cat_01_head_ado2_<key>_ab
--   ado_cat2_bowl.ytd   feeding bowl diffuse (ado_cat2_bowl_ab)
--   ado_cat2_post.ytd   scratching post diffuse atlas (ado_cat2_post_ab)
--   ado_cat2_bed.ytd    pet bed diffuse (ado_cat2_bed_ab)
--
-- NOT registered (yet): stream/a_c_cat_01.ymt (PED_METADATA_FILE) and
-- stream/ado_cat2.ytyp + ado_cat2_*.ydr (props). Their binary compilation
-- is BLOCKED offline in this build - see README_EN.md "Build status".
-- Register them only from a verified compiled build, for example:
--   data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'
--   data_file 'DLC_ITYP_REQUEST' 'stream/ado_cat2.ytyp'
