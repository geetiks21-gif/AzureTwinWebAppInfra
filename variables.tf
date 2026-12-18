variable "resource_group_name" {
  type        = string
  description = "Resource group that hosts every resource this template creates."
  default     = "demo-twin-webapp-rg"
}

variable "location" {
  type        = string
  description = "Azure region for all resources."
  default     = "Canada Central"
}

variable "environment" {
  type        = string
  description = "Environment tag applied to every resource."
  default     = "demo"
}

variable "owner" {
  type        = string
  description = "Owner tag applied to every resource."
  default     = "demo-team"
}

#---------------------------- Service Plan 1 + Web App 1 ----------------------------

variable "service_plan_one_name" {
  type    = string
  default = "demo-sp-one"
}

variable "service_plan_one_sku" {
  type    = string
  default = "B1"
}

variable "webapp_one_name" {
  type        = string
  description = "Web App name; must be globally unique across all of Azure."
  default     = "demo-webapp-one-change-me"
}

#---------------------------- Service Plan 2 + Web App 2 ----------------------------

variable "service_plan_two_name" {
  type    = string
  default = "demo-sp-two"
}

variable "service_plan_two_sku" {
  type    = string
  default = "B1"
}

variable "webapp_two_name" {
  type        = string
  description = "Web App name; must be globally unique across all of Azure."
  default     = "demo-webapp-two-change-me"
}

#---------------------------- Key Vault ----------------------------

variable "key_vault_name" {
  type        = string
  description = "Key Vault name; must be globally unique across all of Azure."
  default     = "demo-kv-change-me"
}

variable "key_vault_sku" {
  type    = string
  default = "standard"
}

#---------------------------- Whitelisting ----------------------------

variable "whitelisted_ips" {
  description = "CIDR ranges allowed to reach both web apps. Replace the sample ranges with your real ones."
  type = list(object({
    name       = string
    ip_address = string
    priority   = number
  }))
  default = [
    {
      name       = "sample-range-1"
      ip_address = "203.0.113.0/24"
      priority   = 100
    },
    {
      name       = "sample-range-2"
      ip_address = "198.51.100.0/24"
      priority   = 110
    }
  ]
}
