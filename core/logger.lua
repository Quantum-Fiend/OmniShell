-- logger.lua
-- Structured logging for OmniShell

local logger = {}

local colors = {
    INFO  = "\27[32m", -- Green
    WARN  = "\27[33m", -- Yellow
    ERROR = "\27[31m", -- Red
    DEBUG = "\27[36m", -- Cyan
    RESET = "\27[0m"
}

local levels = {
    DEBUG = 1,
    INFO  = 2,
    WARN  = 3,
    ERROR = 4
}

local current_level = levels.INFO
local json_mode = false
local secrets = {}

function logger.set_level(level_name)
    if levels[level_name] then current_level = levels[level_name] end
end

function logger.set_json_mode(enable) json_mode = enable end

function logger.add_secret(secret)
    if secret and #secret > 0 then table.insert(secrets, secret) end
end

local function mask_secrets(message)
    if type(message) ~= "string" then return message end
    local masked = message
    for _, secret in ipairs(secrets) do
        masked = masked:gsub(secret, "****")
    end
    return masked
end

local function log(level, message)
    if levels[level] >= current_level then
        local timestamp = os.date("%Y-%m-%d %H:%M:%S")
        local masked_msg = mask_secrets(message)
        
        if json_mode then
            print(string.format('{"timestamp": "%s", "level": "%s", "message": "%s"}', 
                timestamp, level, masked_msg:gsub('"', '\\"')))
        else
            local color = colors[level] or colors.RESET
            print(string.format("%s [%s%s%s] %s", timestamp, color, level, colors.RESET, masked_msg))
        end
    end
end

function logger.info(msg)  log("INFO", msg) end
function logger.warn(msg)  log("WARN", msg) end
function logger.error(msg) log("ERROR", msg) end
function logger.debug(msg) log("DEBUG", msg) end

return logger
