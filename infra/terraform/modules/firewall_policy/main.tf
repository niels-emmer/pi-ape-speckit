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
  description = "Azure Firewall Policy name."
}

variable "location" {
  type        = string
  description = "Azure region for the firewall policy."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group for the firewall policy."
}

variable "sku" {
  type        = string
  description = "Firewall policy SKU tier."
  default     = "Standard"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to the firewall policy."
  default     = {}
}

resource "azurerm_firewall_policy" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku
  tags                = var.tags
}

output "id" {
  value       = azurerm_firewall_policy.this.id
  description = "Firewall policy ID."
}
