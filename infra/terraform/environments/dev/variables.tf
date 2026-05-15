variable "subscription_id" {
  type        = string
  description = "Target Azure subscription ID for this environment."
}

variable "tenant_id" {
  type        = string
  description = "Microsoft Entra tenant ID for this environment."
}

variable "location" {
  type        = string
  description = "Primary Azure region for the environment."
}

variable "platform_tags" {
  type        = map(string)
  description = "Platform tags applied to all managed resources."
  default     = {}
}

variable "hub_config" {
  type = object({
    resource_group_name    = string
    name                   = string
    address_space          = list(string)
    enable_bastion         = bool
    enable_ddos_protection = bool
    ddos_plan_id           = optional(string)
    firewall_policy_name   = string
    firewall_name          = string
    firewall_sku_tier      = string
    firewall_subnet_name   = string
    bastion_name           = string
    bastion_subnet_name    = string
    gateway_subnet_name    = string
    route_table_name       = string
    subnets = map(object({
      address_prefixes  = list(string)
      service_endpoints = optional(list(string), [])
      delegation = optional(object({
        name         = string
        service_name = string
        actions      = optional(list(string), [])
      }))
    }))
  })
  description = "Hub networking configuration."

  validation {
    condition     = var.hub_config.firewall_subnet_name == "AzureFirewallSubnet"
    error_message = "hub_config.firewall_subnet_name must be AzureFirewallSubnet."
  }

  validation {
    condition     = var.hub_config.gateway_subnet_name == "GatewaySubnet"
    error_message = "hub_config.gateway_subnet_name must be GatewaySubnet."
  }

  validation {
    condition     = !var.hub_config.enable_bastion || var.hub_config.bastion_subnet_name == "AzureBastionSubnet"
    error_message = "When Bastion is enabled, hub_config.bastion_subnet_name must be AzureBastionSubnet."
  }

  validation {
    condition     = contains(keys(var.hub_config.subnets), var.hub_config.firewall_subnet_name)
    error_message = "hub_config.firewall_subnet_name must match a key in hub_config.subnets."
  }

  validation {
    condition     = contains(keys(var.hub_config.subnets), var.hub_config.gateway_subnet_name)
    error_message = "hub_config.gateway_subnet_name must match a key in hub_config.subnets."
  }

  validation {
    condition     = !var.hub_config.enable_bastion || contains(keys(var.hub_config.subnets), var.hub_config.bastion_subnet_name)
    error_message = "hub_config.bastion_subnet_name must match a key in hub_config.subnets when Bastion is enabled."
  }
}

variable "dns_config" {
  type = object({
    enable_private_resolver  = bool
    resolver_name            = string
    inbound_subnet_name      = string
    create_outbound_endpoint = bool
    outbound_subnet_name     = optional(string)
    private_dns_zone_names   = list(string)
    link_spokes_to_zones     = bool
  })
  description = "Private DNS resolver and Private DNS zone configuration."

  validation {
    condition     = alltrue([for zone in var.dns_config.private_dns_zone_names : startswith(zone, "privatelink.")])
    error_message = "Each private DNS zone name should start with privatelink."
  }
}

variable "monitoring_config" {
  type = object({
    enable_diagnostics         = bool
    log_analytics_workspace_id = optional(string)
  })
  description = "Diagnostics configuration."
}

variable "policy_config" {
  type = object({
    enable                   = bool
    initiative_name          = string
    initiative_display_name  = string
    assignment_name          = string
    assignment_display_name  = string
    allowed_locations        = list(string)
    required_tags            = list(string)
    allowed_public_ip_names  = optional(list(string), [])
    allowed_locations_effect = optional(string, "Deny")
    required_tags_effect     = optional(string, "Deny")
    public_ip_effect         = optional(string, "Deny")
    diagnostic_effect        = optional(string, "Disabled")
    diagnostic_target_resource_types = optional(list(string), [
      "Microsoft.Network/azureFirewalls",
      "Microsoft.Network/firewallPolicies",
      "Microsoft.Network/bastionHosts",
      "Microsoft.Network/privateDnsResolvers",
      "Microsoft.Network/privateDnsZones",
      "Microsoft.Network/routeTables",
      "Microsoft.Network/virtualNetworks"
    ])
    enforce    = optional(bool, true)
    not_scopes = optional(list(string), [])
  })
  description = "Optional Azure Policy baseline assignment configuration for the target subscription."
  default     = null

  validation {
    condition     = var.policy_config == null || contains(["Audit", "Deny", "Disabled"], try(var.policy_config.allowed_locations_effect, "Deny"))
    error_message = "policy_config.allowed_locations_effect must be Audit, Deny, or Disabled."
  }

  validation {
    condition     = var.policy_config == null || contains(["Audit", "Deny", "Disabled"], try(var.policy_config.required_tags_effect, "Deny"))
    error_message = "policy_config.required_tags_effect must be Audit, Deny, or Disabled."
  }

  validation {
    condition     = var.policy_config == null || contains(["Audit", "Deny", "Disabled"], try(var.policy_config.public_ip_effect, "Deny"))
    error_message = "policy_config.public_ip_effect must be Audit, Deny, or Disabled."
  }

  validation {
    condition     = var.policy_config == null || contains(["AuditIfNotExists", "Disabled"], try(var.policy_config.diagnostic_effect, "Disabled"))
    error_message = "policy_config.diagnostic_effect must be AuditIfNotExists or Disabled."
  }
}

variable "spokes" {
  type = list(object({
    name                       = string
    resource_group_name        = string
    address_space              = list(string)
    enable_centralized_routing = bool
    use_remote_gateway         = bool
    routed_subnet_names        = list(string)
    tags                       = optional(map(string), {})
    subnets = map(object({
      address_prefixes  = list(string)
      service_endpoints = optional(list(string), [])
      delegation = optional(object({
        name         = string
        service_name = string
        actions      = optional(list(string), [])
      }))
    }))
  }))
  description = "Spoke virtual network definitions."

  validation {
    condition = alltrue([
      for spoke in var.spokes : alltrue([
        for subnet_name in spoke.routed_subnet_names : contains(keys(spoke.subnets), subnet_name)
      ])
    ])
    error_message = "Each routed_subnet_name must exist in the corresponding spoke subnet map."
  }
}
