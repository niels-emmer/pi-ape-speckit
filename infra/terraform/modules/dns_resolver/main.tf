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
  description = "Private DNS Resolver name."
}

variable "location" {
  type        = string
  description = "Azure region for the Private DNS Resolver."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group for the Private DNS Resolver."
}

variable "virtual_network_id" {
  type        = string
  description = "Hub virtual network ID."
}

variable "inbound_subnet_id" {
  type        = string
  description = "Subnet ID for the inbound resolver endpoint."
}

variable "outbound_subnet_id" {
  type        = string
  description = "Subnet ID for the outbound resolver endpoint."
  default     = null
}

variable "create_outbound_endpoint" {
  type        = bool
  description = "Whether to create an outbound resolver endpoint."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to resolver resources."
  default     = {}
}

resource "azurerm_private_dns_resolver" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  virtual_network_id  = var.virtual_network_id
  tags                = var.tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "this" {
  name                    = "${var.name}-inbound"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = var.location
  tags                    = var.tags

  ip_configurations {
    private_ip_allocation_method = "Dynamic"
    subnet_id                    = var.inbound_subnet_id
  }
}

resource "azurerm_private_dns_resolver_outbound_endpoint" "this" {
  count                   = var.create_outbound_endpoint ? 1 : 0
  name                    = "${var.name}-outbound"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = var.location
  subnet_id               = var.outbound_subnet_id
  tags                    = var.tags
}

output "resolver_id" {
  value       = azurerm_private_dns_resolver.this.id
  description = "Private DNS Resolver resource ID."
}

output "inbound_endpoint_id" {
  value       = azurerm_private_dns_resolver_inbound_endpoint.this.id
  description = "Inbound endpoint resource ID."
}

output "inbound_ip_configurations" {
  value       = azurerm_private_dns_resolver_inbound_endpoint.this.ip_configurations
  description = "Inbound endpoint IP configuration details."
}

output "outbound_endpoint_id" {
  value       = try(azurerm_private_dns_resolver_outbound_endpoint.this[0].id, null)
  description = "Outbound endpoint resource ID when created."
}
