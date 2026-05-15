output "hub_virtual_network_id" {
  value       = module.hub_network.id
  description = "Hub virtual network ID."
}

output "hub_resource_group_name" {
  value       = module.hub_resource_group.name
  description = "Hub resource group name."
}

output "firewall_private_ip_address" {
  value       = module.firewall.private_ip_address
  description = "Private IP address of the Azure Firewall instance."
}

output "spoke_virtual_network_ids" {
  value       = { for name, spoke in module.spoke_network : name => spoke.id }
  description = "Spoke virtual network IDs keyed by spoke name."
}

output "peering_ids" {
  value       = { for name, peering in module.peerings : name => peering.ids }
  description = "Peering resource IDs keyed by spoke name."
}

output "route_table_id" {
  value       = try(module.route_tables[0].id, null)
  description = "Centralized routing table ID when created."
}

output "private_dns_zone_ids" {
  value       = try(module.private_dns_zones[0].zone_ids, {})
  description = "Private DNS zone IDs keyed by zone name."
}

output "dns_resolver_id" {
  value       = try(module.dns_resolver[0].resolver_id, null)
  description = "Private DNS Resolver ID when created."
}

output "policy_baseline_initiative_id" {
  value       = try(module.policy_baseline[0].initiative_id, null)
  description = "Azure Policy initiative ID when the policy baseline is enabled."
}

output "policy_baseline_assignment_id" {
  value       = try(module.policy_baseline[0].assignment_id, null)
  description = "Azure Policy assignment ID when the policy baseline is enabled."
}
