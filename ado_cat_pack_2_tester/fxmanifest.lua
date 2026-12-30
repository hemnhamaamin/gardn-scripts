fx_version 'cerulean'
game 'rdr3'
lua54 'yes'

name 'ado_cat_pack_2_tester'
author 'ADO'
description 'Permission-limited test helper for ado_cat_pack_2 (/adocat). Keep out of the production start path.'
version '2.0.0'

client_script 'client/main.lua'
server_script 'server/main.lua'

dependency 'ado_cat_pack_2'

-- Grant testing access in server.cfg:
--   add_ace group.admin adocat.test allow
--   add_principal identifier.<your-license> group.admin
