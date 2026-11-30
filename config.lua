Config = {}

-- API endpoint for Protect The Developers
Config.API_URL = 'https://trollguard.boss.software/api/checkuser/'

-- Message shown to the player when they are blocked
Config.KickMessage = 'You are permanently banned from this server by TrollGuard.\nDiscord ID flagged as active threat.'

-- Console / log prefix
Config.LogPrefix = '[BossFirewall-TrollGuard]'

-- If true, will attempt to use exports from Badger_Discord_API when available
Config.PreferBadgerAPI = true

-- Debug prints (set to false in production)
Config.Debug = false

-- Optional: Discord webhook for notifications when someone is blocked
Config.Webhook = {
    Enabled = false,
    URL = '', -- Paste your Discord webhook URL here
    Username = 'Boss Firewall TrollGuard',
    Color = 16711680 -- Red
}