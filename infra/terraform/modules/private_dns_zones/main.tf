terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "resource_group_name" {
  type        = string
  description = "Resource group that hosts the Private DNS zones."
}

variable "zone_names" {
  type        = set(string)
  description = "Set of Private DNS zone names to create."
}

variable "linked_virtual_network_ids" {
  type        = map(string)
  description = "Map of virtual network link names to virtual network IDs."
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to Private DNS zones."
  default     = {}
}

resource "azurerm_private_dns_zone" "this" {
  for_each            = var.zone_names
  name                = each.value
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

locals {
  link_pairs = {
    for pair in setproduct(tolist(var.zone_names), keys(var.linked_virtual_network_ids)) :
    "${pair[0]}::${pair[1]}" => {
      zone_name = pair[0]
      link_name = pair[1]
      vnet_id   = var.linked_virtual_network_ids[pair[1]]
    }
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each              = local.link_pairs
  name                  = substr("link-${replace(each.value.link_name, "_", "-")}", 0, 80)
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this[each.value.zone_name].name
  virtual_network_id    = each.value.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

output "zone_ids" {
  value       = { for name, zone in azurerm_private_dns_zone.this : name => zone.id }
  description = "Private DNS zone IDs keyed by zone name."
}
