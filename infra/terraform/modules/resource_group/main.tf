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
  description = "Resource group name."
}

variable "location" {
  type        = string
  description = "Azure region for the resource group."
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to the resource group."
  default     = {}
}

resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.tags
}

output "id" {
  value       = azurerm_resource_group.this.id
  description = "Resource group ID."
}

output "name" {
  value       = azurerm_resource_group.this.name
  description = "Resource group name."
}

output "location" {
  value       = azurerm_resource_group.this.location
  description = "Resource group location."
}
