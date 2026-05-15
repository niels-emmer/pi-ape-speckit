terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "local_virtual_network_name" {
  type        = string
  description = "Name of the local virtual network."
}

variable "local_resource_group_name" {
  type        = string
  description = "Resource group name of the local virtual network."
}

variable "local_virtual_network_id" {
  type        = string
  description = "ID of the local virtual network."
}

variable "remote_virtual_network_name" {
  type        = string
  description = "Name of the remote virtual network."
}

variable "remote_resource_group_name" {
  type        = string
  description = "Resource group name of the remote virtual network."
}

variable "remote_virtual_network_id" {
  type        = string
  description = "ID of the remote virtual network."
}

variable "allow_gateway_transit" {
  type        = bool
  description = "Whether the local peering allows gateway transit."
  default     = false
}

variable "use_remote_gateways" {
  type        = bool
  description = "Whether the remote peering uses remote gateways."
  default     = false
}

variable "allow_forwarded_traffic" {
  type        = bool
  description = "Whether forwarded traffic is allowed across the peering."
  default     = true
}

resource "azurerm_virtual_network_peering" "local_to_remote" {
  name                         = "${var.local_virtual_network_name}-to-${var.remote_virtual_network_name}"
  resource_group_name          = var.local_resource_group_name
  virtual_network_name         = var.local_virtual_network_name
  remote_virtual_network_id    = var.remote_virtual_network_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = var.allow_forwarded_traffic
  allow_gateway_transit        = var.allow_gateway_transit
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "remote_to_local" {
  name                         = "${var.remote_virtual_network_name}-to-${var.local_virtual_network_name}"
  resource_group_name          = var.remote_resource_group_name
  virtual_network_name         = var.remote_virtual_network_name
  remote_virtual_network_id    = var.local_virtual_network_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = var.allow_forwarded_traffic
  allow_gateway_transit        = false
  use_remote_gateways          = var.use_remote_gateways
}

output "ids" {
  value = {
    local_to_remote = azurerm_virtual_network_peering.local_to_remote.id
    remote_to_local = azurerm_virtual_network_peering.remote_to_local.id
  }
  description = "IDs for both directions of the peering relationship."
}
