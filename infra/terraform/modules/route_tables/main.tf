terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "route_table_name" {
  type        = string
  description = "Route table name."
}

variable "location" {
  type        = string
  description = "Azure region for the route table."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group that hosts the route table."
}

variable "next_hop_ip_address" {
  type        = string
  description = "Azure Firewall private IP used as next hop."
}

variable "routed_subnet_ids" {
  type        = map(string)
  description = "Subnet IDs that should associate with the route table."
  default     = {}
}

variable "disable_bgp_route_propagation" {
  type        = bool
  description = "Whether to disable BGP route propagation on the route table."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to the route table."
  default     = {}
}

resource "azurerm_route_table" "this" {
  name                          = var.route_table_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  bgp_route_propagation_enabled = !var.disable_bgp_route_propagation
  tags                          = var.tags
}

resource "azurerm_route" "default" {
  name                   = "default-to-firewall"
  resource_group_name    = var.resource_group_name
  route_table_name       = azurerm_route_table.this.name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = var.next_hop_ip_address
}

resource "azurerm_subnet_route_table_association" "this" {
  for_each       = var.routed_subnet_ids
  subnet_id      = each.value
  route_table_id = azurerm_route_table.this.id
}

output "id" {
  value       = azurerm_route_table.this.id
  description = "Route table ID."
}
