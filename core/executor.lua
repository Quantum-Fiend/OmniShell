-- executor.lua
-- Cross-shell execution engine for OmniShell

local logger = require("core.logger")
local executor = {}

function executor.execute(task)
    local retries = task.retry or 0
    local attempt = 0
    local success = false
    
    -- Handle secrets if provided
    if task.env then
        for k, v in pairs(task.env) do
            if k:find("KEY") or k:find("SECRET") or k:find("TOKEN") then
                logger.add_secret(v)
            end
        end
    end

    while attempt <= retries do
        if attempt > 0 then
            logger.warn("Retrying task: " .. task.name .. " (Attempt " .. attempt .. "/" .. retries .. ")")
            if task.retry_delay then os.execute("timeout " .. task.retry_delay .. " >nul 2>&1") end
        end

        logger.info("Executing task: " .. task.name .. " (Shell: " .. (task.shell or "default") .. ")")
        
        local command = task.command
        local shell = task.shell or "powershell"
        local env_prefix = ""
        
        -- Environment variable injection (Windows style for now)
        if task.env then
            for k, v in pairs(task.env) do
                env_prefix = env_prefix .. string.format("$env:%s='%s'; ", k, v)
            end
        end

        local full_command
        if shell == "powershell" or shell == "pwsh" then
            full_command = string.format("powershell -Command \"%s %s\"", env_prefix, command)
        elseif shell == "bash" then
            full_command = string.format("bash -c \"%s\"", command)
        else
            full_command = command
        end
        
        -- CWD support
        if task.cwd then
            full_command = string.format("cd /d \"%s\" && %s", task.cwd, full_command)
        end

        logger.debug("Running: " .. full_command)
        local exit_success, exit_type, code = os.execute(full_command)
        
        if exit_success then
            logger.info("Task " .. task.name .. " completed successfully.")
            success = true
            break
        else
            logger.error("Task " .. task.name .. " failed with code: " .. (code or "unknown"))
            attempt = attempt + 1
        end
    end
    
    return success
end

return executor
