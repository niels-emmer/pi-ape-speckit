locals {
  spokes_by_name = { for spoke in var.spokes : spoke.name => spoke }

  routed_subnet_maps = [
    for spoke_name, spoke in local.spokes_by_name : spoke.enable_centralized_routing ? {
      for subnet_name in spoke.routed_subnet_names :
      "${spoke_name}-${subnet_name}" => module.spoke_network[spoke_name].subnet_ids[subnet_name]
    } : {}
  ]

  routed_subnet_ids = length(local.routed_subnet_maps) == 0 ? {} : merge(local.routed_subnet_maps...)

  dns_linked_vnets = merge(
    { hub = module.hub_network.id },
    var.dns_config.link_spokes_to_zones ? {
      for name, spoke in module.spoke_network : name => spoke.id
    } : {}
  )

  diagnostics_targets = merge(
    {
      hub_vnet = module.hub_network.id
      firewall = module.firewall.id
    },
    var.hub_config.enable_bastion ? {
      bastion = module.bastion[0].id
    } : {},
    var.dns_config.enable_private_resolver ? {
      dns_resolver = module.dns_resolver[0].resolver_id
    } : {},
    {
      for name, spoke in module.spoke_network :
      "spoke-${name}" => spoke.id
    }
  )
}

module "hub_resource_group" {
  source   = "../../modules/resource_group"
  name     = var.hub_config.resource_group_name
  location = var.location
  tags     = var.platform_tags
}

module "spoke_resource_groups" {
  for_each = local.spokes_by_name
  source   = "../../modules/resource_group"
  name     = each.value.resource_group_name
  location = var.location
  tags     = merge(var.platform_tags, try(each.value.tags, {}))
}

module "hub_network" {
  source                 = "../../modules/hub_network"
  name                   = var.hub_config.name
  location               = var.location
  resource_group_name    = module.hub_resource_group.name
  address_space          = var.hub_config.address_space
  enable_ddos_protection = var.hub_config.enable_ddos_protection
  ddos_plan_id           = try(var.hub_config.ddos_plan_id, null)
  subnets                = var.hub_config.subnets
  tags                   = var.platform_tags
}

module "firewall_policy" {
  source              = "../../modules/firewall_policy"
  name                = var.hub_config.firewall_policy_name
  location            = var.location
  resource_group_name = module.hub_resource_group.name
  sku                 = var.hub_config.firewall_sku_tier
  tags                = var.platform_tags
}

module "firewall" {
  source                   = "../../modules/firewall"
  name                     = var.hub_config.firewall_name
  public_ip_name           = "${var.hub_config.firewall_name}-pip"
  location                 = var.location
  resource_group_name      = module.hub_resource_group.name
  firewall_policy_id       = module.firewall_policy.id
  azure_firewall_subnet_id = module.hub_network.subnet_ids[var.hub_config.firewall_subnet_name]
  sku_tier                 = var.hub_config.firewall_sku_tier
  tags                     = var.platform_tags
}

module "bastion" {
  count               = var.hub_config.enable_bastion ? 1 : 0
  source              = "../../modules/bastion"
  name                = var.hub_config.bastion_name
  public_ip_name      = "${var.hub_config.bastion_name}-pip"
  location            = var.location
  resource_group_name = module.hub_resource_group.name
  subnet_id           = module.hub_network.subnet_ids[var.hub_config.bastion_subnet_name]
  tags                = var.platform_tags
}

module "dns_resolver" {
  count                    = var.dns_config.enable_private_resolver ? 1 : 0
  source                   = "../../modules/dns_resolver"
  name                     = var.dns_config.resolver_name
  location                 = var.location
  resource_group_name      = module.hub_resource_group.name
  virtual_network_id       = module.hub_network.id
  inbound_subnet_id        = module.hub_network.subnet_ids[var.dns_config.inbound_subnet_name]
  outbound_subnet_id       = var.dns_config.create_outbound_endpoint ? module.hub_network.subnet_ids[var.dns_config.outbound_subnet_name] : null
  create_outbound_endpoint = var.dns_config.create_outbound_endpoint
  tags                     = var.platform_tags
}

module "private_dns_zones" {
  count                      = length(var.dns_config.private_dns_zone_names) > 0 ? 1 : 0
  source                     = "../../modules/private_dns_zones"
  resource_group_name        = module.hub_resource_group.name
  zone_names                 = toset(var.dns_config.private_dns_zone_names)
  linked_virtual_network_ids = local.dns_linked_vnets
  tags                       = var.platform_tags
}

module "spoke_network" {
  for_each               = local.spokes_by_name
  source                 = "../../modules/spoke_network"
  name                   = each.value.name
  location               = var.location
  resource_group_name    = module.spoke_resource_groups[each.key].name
  address_space          = each.value.address_space
  enable_ddos_protection = var.hub_config.enable_ddos_protection
  ddos_plan_id           = try(var.hub_config.ddos_plan_id, null)
  subnets                = each.value.subnets
  tags                   = merge(var.platform_tags, try(each.value.tags, {}))
}

module "peerings" {
  for_each                    = local.spokes_by_name
  source                      = "../../modules/vnet_peering"
  local_virtual_network_name  = module.hub_network.name
  local_resource_group_name   = module.hub_resource_group.name
  local_virtual_network_id    = module.hub_network.id
  remote_virtual_network_name = module.spoke_network[each.key].name
  remote_resource_group_name  = module.spoke_resource_groups[each.key].name
  remote_virtual_network_id   = module.spoke_network[each.key].id
  allow_gateway_transit       = true
  use_remote_gateways         = each.value.use_remote_gateway
}

module "route_tables" {
  count                         = length(local.routed_subnet_ids) > 0 ? 1 : 0
  source                        = "../../modules/route_tables"
  route_table_name              = var.hub_config.route_table_name
  location                      = var.location
  resource_group_name           = module.hub_resource_group.name
  next_hop_ip_address           = module.firewall.private_ip_address
  routed_subnet_ids             = local.routed_subnet_ids
  disable_bgp_route_propagation = false
  tags                          = var.platform_tags
}

module "diagnostics" {
  count                      = var.monitoring_config.enable_diagnostics && try(var.monitoring_config.log_analytics_workspace_id, null) != null ? 1 : 0
  source                     = "../../modules/diagnostics"
  target_resource_ids        = local.diagnostics_targets
  log_analytics_workspace_id = var.monitoring_config.log_analytics_workspace_id
}

module "policy_baseline" {
  count                    = var.policy_config != null && var.policy_config.enable ? 1 : 0
  source                   = "../../modules/policy_baseline"
  subscription_id          = var.subscription_id
  location                 = var.location
  initiative_name          = var.policy_config.initiative_name
  initiative_display_name  = var.policy_config.initiative_display_name
  assignment_name          = var.policy_config.assignment_name
  assignment_display_name  = var.policy_config.assignment_display_name
  allowed_locations        = var.policy_config.allowed_locations
  required_tag_keys        = var.policy_config.required_tags
  allowed_public_ip_names  = try(var.policy_config.allowed_public_ip_names, [])
  allowed_locations_effect = try(var.policy_config.allowed_locations_effect, "Deny")
  required_tags_effect     = try(var.policy_config.required_tags_effect, "Deny")
  public_ip_effect         = try(var.policy_config.public_ip_effect, "Deny")
  diagnostic_effect        = try(var.policy_config.diagnostic_effect, "Disabled")
  diagnostic_workspace_id  = try(var.monitoring_config.log_analytics_workspace_id, null)
  diagnostic_target_resource_types = try(var.policy_config.diagnostic_target_resource_types, [
    "Microsoft.Network/azureFirewalls",
    "Microsoft.Network/firewallPolicies",
    "Microsoft.Network/bastionHosts",
    "Microsoft.Network/privateDnsResolvers",
    "Microsoft.Network/privateDnsZones",
    "Microsoft.Network/routeTables",
    "Microsoft.Network/virtualNetworks"
  ])
  enforce    = try(var.policy_config.enforce, true)
  not_scopes = try(var.policy_config.not_scopes, [])
}
