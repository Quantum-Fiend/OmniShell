# PowerShell adapter for AegisFlow
# Handles object serialization and error propagation

param (
    [string]$Command
)

Write-Host "[PowerShell Adapter] Executing: $Command" -ForegroundColor Cyan
Invoke-Expression $Command
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
