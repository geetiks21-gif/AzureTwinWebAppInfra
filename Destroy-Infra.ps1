<#
.SYNOPSIS
  Loads .env, then destroys everything this template created.

.PARAMETER AutoApprove
  Skip the interactive "yes" prompt on destroy.
#>

param(
    [switch]$AutoApprove
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$envFile = Join-Path $root ".env"
if (-not (Test-Path $envFile)) {
    throw "Missing .env file. Copy .env.example to .env and fill in your credentials first."
}

Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
    $name, $value = $_ -split '=', 2
    [System.Environment]::SetEnvironmentVariable($name.Trim(), $value.Trim())
}

Write-Host "Running terraform destroy ..." -ForegroundColor Cyan
if ($AutoApprove) {
    terraform destroy -input=false -auto-approve
} else {
    terraform destroy -input=false
}
if ($LASTEXITCODE -ne 0) { throw "terraform destroy failed" }

Write-Host "Done." -ForegroundColor Green
