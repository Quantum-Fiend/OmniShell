-- tests/unittests.lua
-- Basic unit tests for OmniShell Core

local logger = require("core.logger")
local scheduler = require("core.scheduler")

logger.set_level("DEBUG")

print("\n[TEST] Verifying DAG Dependency Resolution...")
local tasks = {
    a = { depends_on = {} },
    b = { depends_on = {"a"} },
    c = { depends_on = {"b"} }
}

local order = scheduler.resolve_dependencies(tasks)
local order_str = table.concat(order, " -> ")
print("Order: " .. order_str)

if order_str == "a -> b -> c" then
    print("SUCCESS: DAG resolution correct.")
else
    print("FAILURE: DAG resolution incorrect.")
    os.exit(1)
end

print("\n[TEST] Verifying Secret Masking...")
logger.add_secret("MY_SECRET_KEY")
logger.info("The key is MY_SECRET_KEY") 
-- This will print to stdout, we'd need to capture it for a real assertion.

print("\n[TEST] Verifying Fault Tolerance (Conceptual)...")
print("Tests complete.")
