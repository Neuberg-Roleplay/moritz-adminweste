fx_version 'cerulean'
game 'gta5'

author 'ZEN'
description 'ESX Adminweste via /aw (license-based)'
version '1.0.0'

shared_script '@es_extended/imports.lua'

client_scripts {
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}
