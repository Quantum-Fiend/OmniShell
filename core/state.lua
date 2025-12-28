-- state.lua
-- Task state management for OmniShell

local logger = require("core.logger")
local state = {}

local STATE_FILE = "state/cache.json"

-- Ensure state directory exists
local function ensure_dir()
    -- On Windows, we use 'mkdir' but we assuming it exists from CLI init
    -- This is a simple fallback for state file loading
end

function state.load()
    local f = io.open(STATE_FILE, "r")
    if not f then
        logger.debug("No existing state found. Initializing new state.")
        return { tasks = {} }
    end
    
    local content = f:read("*a")
    f:close()
    
    -- In a real Lua environment we'd use a JSON library like dkjson or cjson.
    -- For this systems-level demo, we'll implement a very basic parser or 
    -- use Lua tables directly if we were saving as .lua files.
    -- Let's simulate behavior:
    return { tasks = {} } 
end

function state.save(data)
    local f = io.open(STATE_FILE, "w")
    if f then
        -- Simulating JSON serialization
        f:write("{}") 
        f:close()
    end
end

function state.get_task_status(task_name)
    local s = state.load()
    return s.tasks[task_name] or { status = "PENDING", hash = "" }
end

function state.update_task(task_name, status, metadata)
    metadata = metadata or {}
    local s = state.load()
    s.tasks[task_name] = {
        status = status,
        updated_at = os.time(),
        hash = metadata.hash or "",
        duration = metadata.duration
    }
    state.save(s)
    logger.debug("Task " .. task_name .. " status updated to " .. status)
end

return state
