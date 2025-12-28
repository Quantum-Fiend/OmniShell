#!/usr/bin/env node
/**
 * aegisflow.js
 * Interactive CLI for OmniShell (AegisFlow).
 * This script coordinates the Lua core and provides a modern terminal interface.
 */

const { execSync, spawn } = require('child_process');
const fs = require('fs');
const path = require('path');
const readline = require('readline');

const PROJECT_ROOT = path.resolve(__dirname, '..');
const LUA_CORE_DIR = path.join(PROJECT_ROOT, 'core');

// Simple ANSI colors for CLI
const colors = {
    reset: "\x1b[0m",
    bright: "\x1b[1m",
    green: "\x1b[32m",
    cyan: "\x1b[36m",
    yellow: "\x1b[33m",
    blue: "\x1b[34m",
    magenta: "\x1b[35m"
};

function banner() {
    console.log(`${colors.cyan}${colors.bright}
   ___               _  _____ __          ____
  / _ \\ _ __ ___  _ __ (_)/ ___| |__   ___| |  |
 | | | | '_ \` _ \\| '_ \\| |\\___ \\| '_ \\ / _ \\ |  |
 | |_| | | | | | | | | | | ___) | | | |  __/ |  |
  \\___/|_| |_| |_|_| |_|_||____/|_| |_|\\___|_|  |
                                                
${colors.reset}  ${colors.magenta}AegisFlow - Multi-Shell Orchestration Engine v1.0.0${colors.reset}\n`);
}

async function runPipeline(workflowFile, options = {}) {
    console.log(`${colors.blue}>>> Reading pipeline: ${workflowFile}${colors.reset}`);

    // Pass options to Lua
    const optionsLua = `{
        dry_run = ${options.dryRun || false},
        explain = ${options.explain || false},
        force = ${options.force || false}
    }`;

    const luaScript = `
        package.path = package.path .. ';${LUA_CORE_DIR.replace(/\\/g, '/')}/?.lua'
        local scheduler = require("scheduler")
        local logger = require("logger")
        
        if ${options.json || false} then logger.set_json_mode(true) end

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
        
        scheduler.run_pipeline(pipeline, ${optionsLua})
    `;

    const tmpScript = path.join(PROJECT_ROOT, 'temp_run.lua');
    fs.writeFileSync(tmpScript, luaScript);

    const child = spawn('lua', [tmpScript], { stdio: 'inherit' });

    child.on('close', (code) => {
        fs.unlinkSync(tmpScript);
        if (code === 0) {
            console.log(`\n${colors.green}✔ Pipeline completed successfully!${colors.reset}`);
        } else {
            console.log(`\n${colors.red}✘ Pipeline failed with exit code ${code}${colors.reset}`);
        }
    });
}

function showHelp() {
    console.log(`Usage: 
  omnishell run [file] [flags]     Execute a pipeline
  
Flags:
  --dry-run                        Show what would happen without executing
  --explain                        Show the task execution order (DAG)
  --json                           Output logs in JSON format
  --force                          Force execution ignoring cache
  --help                           Show this help
`);
}

const args = process.argv.slice(2);
const options = {
    dryRun: args.includes('--dry-run'),
    explain: args.includes('--explain'),
    json: args.includes('--json'),
    force: args.includes('--force')
};

banner();

if (args[0] === 'run') {
    const workflow = args.find(a => a.endsWith('.yaml')) || 'pipelines/workflow.yaml';
    runPipeline(workflow, options);
} else {
    showHelp();
}
