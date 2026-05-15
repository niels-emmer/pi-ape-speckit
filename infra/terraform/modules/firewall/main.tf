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
  description = "Azure Firewall name."
}

variable "public_ip_name" {
  type        = string
  description = "Public IP name for Azure Firewall."
}

variable "location" {
  type        = string
  description = "Azure region for Azure Firewall."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group for Azure Firewall."
}

variable "firewall_policy_id" {
  type        = string
  description = "Azure Firewall Policy resource ID."
}

variable "azure_firewall_subnet_id" {
  type        = string
  description = "Subnet ID for AzureFirewallSubnet."
}

variable "sku_tier" {
  type        = string
  description = "Firewall SKU tier."
  default     = "Standard"
}

variable "zones" {
  type        = list(string)
  description = "Availability zones for firewall resources."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to firewall resources."
  default     = {}
}

resource "azurerm_public_ip" "this" {
  name                = var.public_ip_name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.zones
  tags                = var.tags
}

resource "azurerm_firewall" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  firewall_policy_id  = var.firewall_policy_id
  sku_name            = "AZFW_VNet"
  sku_tier            = var.sku_tier
  zones               = var.zones
  tags                = var.tags

  ip_configuration {
    name                 = "primary"
    subnet_id            = var.azure_firewall_subnet_id
    public_ip_address_id = azurerm_public_ip.this.id
  }
}

output "id" {
  value       = azurerm_firewall.this.id
  description = "Azure Firewall resource ID."
}

output "private_ip_address" {
  value       = try(azurerm_firewall.this.ip_configuration[0].private_ip_address, null)
  description = "Private IP address assigned to Azure Firewall."
}
