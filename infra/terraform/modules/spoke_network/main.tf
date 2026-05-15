terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "name" {
  type        = string
  description = "Spoke virtual network name."
}

variable "location" {
  type        = string
  description = "Azure region for the spoke virtual network."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group that hosts the spoke virtual network."
}

variable "address_space" {
  type        = list(string)
  description = "Address space for the spoke virtual network."
}

variable "enable_ddos_protection" {
  type        = bool
  description = "Whether to associate a DDoS protection plan with the spoke VNet."
  default     = false
}

variable "ddos_plan_id" {
  type        = string
  description = "Existing DDoS protection plan ID."
  default     = null
}

variable "subnets" {
  type = map(object({
    address_prefixes  = list(string)
    service_endpoints = optional(list(string), [])
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = optional(list(string), [])
    }))
  }))
  description = "Subnet definitions keyed by subnet name."
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to the spoke virtual network."
  default     = {}
}

resource "azurerm_virtual_network" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags

  dynamic "ddos_protection_plan" {
    for_each = var.enable_ddos_protection && var.ddos_plan_id != null ? [var.ddos_plan_id] : []
    content {
      id     = ddos_protection_plan.value
      enable = true
    }
  }
}

resource "azurerm_subnet" "this" {
  for_each             = var.subnets
  name                 = each.key
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = each.value.address_prefixes
  service_endpoints    = try(each.value.service_endpoints, [])

  dynamic "delegation" {
    for_each = try(each.value.delegation, null) == null ? [] : [each.value.delegation]
    content {
      name = delegation.value.name

      service_delegation {
        name    = delegation.value.service_name
        actions = try(delegation.value.actions, [])
      }
    }
  }
}

output "id" {
  value       = azurerm_virtual_network.this.id
  description = "Spoke virtual network ID."
}

output "name" {
  value       = azurerm_virtual_network.this.name
  description = "Spoke virtual network name."
}

output "subnet_ids" {
  value       = { for name, subnet in azurerm_subnet.this : name => subnet.id }
  description = "Spoke subnet IDs keyed by subnet name."
}
