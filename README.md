# Twin Web App Infra Template

A standalone, reusable Terraform template that stands up:

- 2 independent App Service Plans
- 1 Linux Web App per plan
- IP **whitelisting** (`ip_restriction`) on both web apps
- A shared Key Vault with a sample secret
- Key Vault access policies (**keypermission**) granting each web app's managed
  identity read access to the vault
- App settings on each web app **pointing at its sibling's URL**
  (`PEER_SERVICE_URL`), demonstrating the app-setting-based service-to-service
  wiring pattern

Nothing in this template is tied to any company, subscription, or real
credentials — every name/ID is a generic placeholder you must replace before
running it.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) (optional, handy for creating a Service Principal)
- An Azure Service Principal with `Contributor` on the target subscription/resource group

## How to use it (step-by-step)

### Step 1 — Get the folder

Copy this whole `AzureTwinWebAppInfra` folder anywhere you like (your own repo,
a scratch directory, a CI runner, etc). It has no dependency on any other
folder or repo.

### Step 2 — Create an Azure Service Principal (skip if you already have one)

```powershell
az login
az ad sp create-for-rbac --name "twin-webapp-infra-sp" --role Contributor `
  --scopes /subscriptions/<your-subscription-id>
```

This prints `appId`, `password`, and `tenant` — you'll need these in Step 3.

### Step 3 — Configure credentials

```powershell
Copy-Item .env.example .env
notepad .env
```

Fill in the 4 values using the output from Step 2:

```
ARM_SUBSCRIPTION_ID=<your-subscription-id>
ARM_TENANT_ID=<tenant from Step 2>
ARM_CLIENT_ID=<appId from Step 2>
ARM_CLIENT_SECRET=<password from Step 2>
```

`.env` is git-ignored — it never gets committed.

### Step 4 — Configure names and whitelist IPs

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars
```

At minimum, change these to unique values (Azure rejects duplicates globally):
- `webapp_one_name`
- `webapp_two_name`
- `key_vault_name`

Also replace the sample `whitelisted_ips` entries with your real IP/CIDR ranges.

### Step 5 — Launch everything in one go

```powershell
.\Launch-Infra.ps1              # shows the plan, asks for confirmation
.\Launch-Infra.ps1 -AutoApprove # no prompt, applies immediately
```

This runs `terraform init` → `plan` → `apply` back to back, using the
credentials and names from Steps 3–4.

### Step 6 — Verify it worked

```powershell
terraform output
```

You'll see `webapp_one_url`, `webapp_two_url`, `key_vault_name`, and
`resource_group_name`. Open either URL in a browser (expect Azure's default
"your app is running" page since no real code is deployed), or confirm the
peer-URL wiring:

```powershell
az webapp config appsettings list --name <webapp_one_name> `
  --resource-group <resource_group_name> --query "[?name=='PEER_SERVICE_URL']"
```

### Step 7 — Tear everything down

```powershell
.\Destroy-Infra.ps1              # interactive approval
.\Destroy-Infra.ps1 -AutoApprove # no prompt
```

### Troubleshooting

| Symptom                                                        | Fix                                                                 |
|------------------------------------------------------------------|------------------------------------------------------------------------|
| `Error: A resource with the name ... already exists`              | Pick a different `webapp_one_name` / `webapp_two_name` / `key_vault_name` — these must be globally unique across Azure |
| `Error: insufficient quota` / SKU not available in region         | Change `service_plan_one_sku` / `_two_sku` (e.g. to `S1`) or `location` in `terraform.tfvars` |
| `Error: ... AuthorizationFailed`                                   | Your Service Principal needs `Contributor` on the subscription/resource group used — recheck Step 2 |
| `terraform destroy` fails on the Key Vault with a 403 purge error | Shouldn't happen here since `purge_soft_delete_on_destroy = false` is already set in `providers.tf` — if you changed that, revert it |

## Files

| File                       | Purpose                                                               |
|-----------------------------|------------------------------------------------------------------------|
| `providers.tf`              | Terraform/provider config; reads credentials from env, never hardcoded |
| `variables.tf`              | All configurable inputs, with safe generic defaults                    |
| `webapps.tf`                | 2 Service Plans + 2 Web Apps, whitelisting, URL-pointing app settings   |
| `keyvault.tf`               | Shared Key Vault, sample secret, keypermission access policies         |
| `outputs.tf`                | URLs and names you'll need after apply                                 |
| `.env.example` / `.env`     | Azure credentials (`.env` is git-ignored, never commit it)             |
| `terraform.tfvars.example`  | Example names/IPs to customize per deployment                          |
| `Launch-Infra.ps1`          | Loads `.env`, then runs `terraform init` / `plan` / `apply`             |
| `Destroy-Infra.ps1`         | Loads `.env`, then runs `terraform destroy`                            |

## Notes

- State is **local** (`terraform.tfstate` in this folder) by default so the
  template works standalone out of the box. Switch to a remote `azurerm`
  backend in `providers.tf` if you want shared/team state.
- Key Vault purge protection is **disabled** by default here
  (`purge_protection_enabled = false`) so you can freely destroy/recreate
  while testing. Flip it to `true` for any real/production vault — the
  provider's `features { key_vault { purge_soft_delete_on_destroy = false } }`
  setting (already configured in `providers.tf`) means `terraform destroy`
  will still succeed cleanly even then, instead of failing with a 403 trying
  to force-purge a protected vault.
