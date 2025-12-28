
        package.path = package.path .. ';C:/Users/tusha/OneDrive/Desktop/OmniShell/core/?.lua'
        local scheduler = require("scheduler")
        local logger = require("logger")
        
        if true then logger.set_json_mode(true) end

        -- Mock pipeline for demonstration - in production, this is loaded from YAML
        local pipeline = {
            tasks = {
                setup = { 
                    shell = "powershell", 
                    command = "Write-Host 'Setting up with secrets...'",
                    retry = 1,
                    env = { SERVICE_KEY = "SECRET123" }
                },
                analyze = { 
                    shell = "python", 
                    command = "print('Analyzing...')", 
                    depends_on = {"setup"},
                    cwd = "."
                },
                build = { 
                    shell = "powershell", 
                    command = "Write-Host 'Building...'", 
                    depends_on = {"analyze"} 
                }
            }
        }
        
        scheduler.run_pipeline(pipeline, {
        dry_run = true,
        explain = false,
        force = false
    })
    