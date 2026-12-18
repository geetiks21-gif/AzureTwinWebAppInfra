<#
.SYNOPSIS
  Loads .env, then runs terraform init/plan/apply for the twin web app template.

.DESCRIPTION
  Run this from the AzureTwinWebAppInfra folder (or anywhere - it resolves its own
  location) after you have:
    1. Copied .env.example to .env and filled in your Service Principal credentials.
    2. Copied terraform.tfvars.example to terraform.tfvars and set unique names.

.PARAMETER AutoApprove
  Skip the interactive "yes" prompt on apply.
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

Write-Host "Loading credentials from .env ..." -ForegroundColor Cyan
Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
    $name, $value = $_ -split '=', 2
    [System.Environment]::SetEnvironmentVariable($name.Trim(), $value.Trim())
}

if (-not (Test-Path "terraform.tfvars")) {
    Write-Warning "terraform.tfvars not found - using built-in generic defaults. Copy terraform.tfvars.example to terraform.tfvars to customize names/IPs."
}

Write-Host "Running terraform init ..." -ForegroundColor Cyan
terraform init -input=false
if ($LASTEXITCODE -ne 0) { throw "terraform init failed" }

Write-Host "Running terraform plan ..." -ForegroundColor Cyan
terraform plan -input=false -out infra.tfplan
if ($LASTEXITCODE -ne 0) { throw "terraform plan failed" }

Write-Host "Running terraform apply ..." -ForegroundColor Cyan
if ($AutoApprove) {
    terraform apply -input=false -auto-approve infra.tfplan
} else {
    terraform apply -input=false infra.tfplan
}
if ($LASTEXITCODE -ne 0) { throw "terraform apply failed" }

Write-Host "Done. Run 'terraform output' to see the web app URLs." -ForegroundColor Green
