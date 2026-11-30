fx_version 'cerulean'
game 'gta5'

author 'Converted from BossFirewall for FiveM'
description 'TrollGuard Firewall - Blocks banned Discord users via Badger_Discord_API / player identifiers'
version '1.0.0'

server_scripts {
    'config.lua',
    'server.lua'
}

dependencies {
    'Badger_Discord_API' -- Optional but recommended; falls back to GetPlayerIdentifiers if not present
}