--[[
    BossFirewall-TrollGuard for FiveM
    Checks Discord User ID against Protect The Developers API on connect.
    If active = true → reject connection (and optionally log/webhook).
    Requires player to have Discord linked (discord: identifier).
]]

local function debugPrint(msg)
    if Config.Debug then
        print(('%s %s'):format(Config.LogPrefix, msg))
    end
end

local function log(msg)
    print(('%s %s'):format(Config.LogPrefix, msg))
end

--- Get Discord ID for a player source
--- Tries Badger_Discord_API first (if available), falls back to identifiers
local function getDiscordId(src)
    -- Prefer native identifier method (most reliable & always available)
    local identifiers = GetPlayerIdentifiers(src)
    if identifiers then
        for _, id in ipairs(identifiers) do
            if string.sub(id, 1, 8) == 'discord:' then
                return string.sub(id, 9) -- strip "discord:"
            end
        end
    end

    -- Fallback / extra attempt via Badger if the export exists and PreferBadgerAPI is on
    if Config.PreferBadgerAPI then
        local ok, result = pcall(function()
            -- Some older versions exposed different helpers; this is a safe attempt
            if GetResourceState('Badger_Discord_API') == 'started' then
                -- Badger mainly uses identifiers under the hood; no dedicated GetDiscordId export in current public version
                -- This block is intentionally light – primary method above is preferred
            end
            return nil
        end)
        if ok and result then
            return result
        end
    end

    return nil
end

--- Send optional Discord webhook notification
local function sendWebhook(playerName, discordId, reason)
    if not Config.Webhook.Enabled or Config.Webhook.URL == '' then return end

    local embed = {
        {
            ['title'] = 'TrollGuard Block',
            ['description'] = ('**Player:** %s\n**Discord ID:** `%s`\n**Reason:** %s'):format(playerName or 'Unknown', discordId or 'N/A', reason or 'Active ban in TrollGuard'),
            ['color'] = Config.Webhook.Color,
            ['footer'] = {
                ['text'] = 'BossFirewall-TrollGuard • ' .. os.date('%Y-%m-%d %H:%M:%S')
            }
        }
    }

    PerformHttpRequest(Config.Webhook.URL, function(err, text, headers) end, 'POST', json.encode({
        username = Config.Webhook.Username,
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

--- Check TrollGuard API for a Discord user ID
--- callback(isActive: boolean|nil, errorMsg: string|nil)
local function checkTrollGuard(discordId, callback)
    if not discordId or discordId == '' then
        callback(nil, 'No Discord ID')
        return
    end

    local url = Config.API_URL .. tostring(discordId)
    debugPrint(('Checking TrollGuard for Discord ID: %s'):format(discordId))

    PerformHttpRequest(url, function(statusCode, responseText, headers)
        if statusCode ~= 200 then
            debugPrint(('TrollGuard API returned status %s'):format(tostring(statusCode)))
            callback(nil, 'API error: HTTP ' .. tostring(statusCode))
            return
        end

        local success, data = pcall(json.decode, responseText)
        if not success or type(data) ~= 'table' then
            debugPrint('Failed to parse TrollGuard response')
            callback(nil, 'Invalid JSON response')
            return
        end

        -- Expected: { "active": true/false, ... }
        local isActive = data.active == true
        debugPrint(('TrollGuard result for %s → active = %s'):format(discordId, tostring(isActive)))
        callback(isActive, nil)
    end, 'GET', '', { ['Content-Type'] = 'application/json' })
end

-- Main connection handler
AddEventHandler('playerConnecting', function(playerName, setKickReason, deferrals)
    local src = source
    deferrals.defer()

    -- Small wait so identifiers are available
    Wait(0)
    deferrals.update('Checking TrollGuard status...')

    local discordId = getDiscordId(src)

    if not discordId then
        -- No Discord linked – decide policy. Most servers require Discord, so we reject.
        log(('Player "%s" (src %s) has no Discord identifier linked. Rejecting.'):format(playerName, src))
        deferrals.done('This server requires a linked Discord account. Please link Discord in FiveM settings and try again.')
        return
    end

    checkTrollGuard(discordId, function(isActive, err)
        if err then
            -- On API failure we allow the player (fail-open). Change to fail-closed if desired.
            log(('TrollGuard check failed for %s (%s): %s – allowing connection'):format(playerName, discordId, err))
            deferrals.done()
            return
        end

        if isActive then
            log(('BLOCKED "%s" (Discord: %s) – TrollGuard active = true'):format(playerName, discordId))
            sendWebhook(playerName, discordId, 'Active ban detected by Protect The Developers')
            deferrals.done(Config.KickMessage)
        else
            debugPrint(('Allowed "%s" (Discord: %s) – TrollGuard active = false'):format(playerName, discordId))
            deferrals.done()
        end
    end)
end)

-- Optional: also check on playerJoining / after spawn if you want a second layer
-- (usually not necessary if playerConnecting works)

log('BossFirewall-TrollGuard loaded. Protecting server with TrollGuard API.')