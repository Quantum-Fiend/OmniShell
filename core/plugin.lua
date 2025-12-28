-- plugin.lua
-- Plugin lifecycle manager for OmniShell

local logger = require("core.logger")
local plugin_manager = {}

local plugins = {}

function plugin_manager.register(name, plugin)
    logger.debug("Registering plugin: " .. name)
    plugins[name] = plugin
end

function plugin_manager.load_all()
    -- In a real implementation, we would scan the plugins/ directory
    -- and require() each lua plugin or execute node/python scripts.
    logger.info("Loading plugins...")
end

function plugin_manager.execute_hook(hook_name, ...)
    for name, p in pairs(plugins) do
        if p[hook_name] then
            p[hook_name](...)
        end
    end
end

return plugin_manager
