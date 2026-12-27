-- Server-only delivery settings.  No credentials are stored in the public
-- config.lua.  Leave these values empty to disable network delivery; logs are
-- still available through the Log/LogError exports and /logstatus.
Config.Server = {
    -- Optional Garden Bot endpoint.  The token is sent only to this endpoint.
    BotUrl = '',
    BotToken = '',
    -- Optional Discord-compatible webhook URLs.  Add only URLs you control.
    Webhooks = {},
}
