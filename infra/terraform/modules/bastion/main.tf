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
  description = "Azure Bastion name."
}

variable "public_ip_name" {
  type        = string
  description = "Public IP name for Azure Bastion."
}

variable "location" {
  type        = string
  description = "Azure region for Azure Bastion."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group for Azure Bastion."
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for AzureBastionSubnet."
}

variable "sku" {
  type        = string
  description = "Azure Bastion SKU."
  default     = "Standard"
}

variable "zones" {
  type        = list(string)
  description = "Availability zones for the Bastion public IP."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to Bastion resources."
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

resource "azurerm_bastion_host" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku
  tags                = var.tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.subnet_id
    public_ip_address_id = azurerm_public_ip.this.id
  }
}

output "id" {
  value       = azurerm_bastion_host.this.id
  description = "Azure Bastion resource ID."
}
