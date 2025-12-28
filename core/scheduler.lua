-- scheduler.lua
-- DAG-based task scheduler for OmniShell

local logger = require("core.logger")
local executor = require("core.executor")
local state = require("core.state")
local scheduler = {}

function scheduler.resolve_dependencies(tasks)
    local sorted = {}
    local visited = {}
    local visiting = {}
    
    local function visit(name)
        if visiting[name] then
            error("Circular dependency detected: " .. name)
        end
        if not visited[name] then
            visiting[name] = true
            local task = tasks[name]
            if task and task.depends_on then
                for _, dep in ipairs(task.depends_on) do
                    visit(dep)
                end
            end
            visiting[name] = false
            visited[name] = true
            table.insert(sorted, name)
        end
    end
    
    for name, _ in pairs(tasks) do
        visit(name)
    end
    
    return sorted
end

local function calculate_hash(task)
    -- Simple hashing for demo: command + shell + env (serialized)
    local env_str = ""
    if task.env then
        for k, v in pairs(task.env) do env_str = env_str .. k .. v end
    end
    return string.format("%x", #task.command + #task.shell + #env_str)
end

function scheduler.run_pipeline(pipeline, options)
    options = options or {}
    logger.info("Starting pipeline execution...")
    
    local tasks = pipeline.tasks or {}
    local order = scheduler.resolve_dependencies(tasks)
    
    if options.explain then
        logger.info("Explain Mode: Execution Order")
        for i, name in ipairs(order) do print(string.format("  %d. %s", i, name)) end
        return true
    end

    for _, name in ipairs(order) do
        local task = tasks[name]
        task.name = name
        
        local task_hash = calculate_hash(task)
        local status_data = state.get_task_status(name)
        
        if status_data.status == "COMPLETED" and status_data.hash == task_hash and not options.force then
            logger.info("Task " .. name .. " unchanged (hash match). Skipping.")
        else
            if options.dry_run then
                logger.warn("[DRY-RUN] Would execute task: " .. name)
            else
                local start_time = os.time()
                state.update_task(name, "RUNNING", { hash = task_hash })
                
                local success = executor.execute(task)
                local duration = os.difftime(os.time(), start_time)
                
                if success then
                    state.update_task(name, "COMPLETED", { hash = task_hash, duration = duration })
                    logger.info("Telemetry: Task " .. name .. " took " .. duration .. "s")
                else
                    state.update_task(name, "FAILED", { hash = task_hash })
                    logger.error("Pipeline failed at: " .. name)
                    return false
                end
            end
        end
    end
    
    logger.info("Pipeline completed successfully.")
    return true
end

return scheduler
