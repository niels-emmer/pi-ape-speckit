subscription_id = "00000000-0000-0000-0000-000000000000"
tenant_id       = "00000000-0000-0000-0000-000000000000"
location        = "eastus"

platform_tags = {
  environment = "dev"
  managed_by  = "platform-engineering"
  workload    = "connectivity"
}

hub_config = {
  resource_group_name    = "rg-dev-connectivity-hub"
  name                   = "vnet-dev-hub"
  address_space          = ["10.10.0.0/16"]
  enable_bastion         = true
  enable_ddos_protection = false
  ddos_plan_id           = null
  firewall_policy_name   = "afwp-dev-hub"
  firewall_name          = "afw-dev-hub"
  firewall_sku_tier      = "Standard"
  firewall_subnet_name   = "AzureFirewallSubnet"
  bastion_name           = "bas-dev-hub"
  bastion_subnet_name    = "AzureBastionSubnet"
  gateway_subnet_name    = "GatewaySubnet"
  route_table_name       = "rt-dev-spokes"
  subnets = {
    AzureFirewallSubnet = {
      address_prefixes = ["10.10.0.0/24"]
    }
    AzureBastionSubnet = {
      address_prefixes = ["10.10.1.0/26"]
    }
    GatewaySubnet = {
      address_prefixes = ["10.10.2.0/27"]
    }
    dns-inbound = {
      address_prefixes = ["10.10.3.0/28"]
      delegation = {
        name         = "dnsresolver-inbound"
        service_name = "Microsoft.Network/dnsResolvers"
        actions      = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
    dns-outbound = {
      address_prefixes = ["10.10.4.0/28"]
      delegation = {
        name         = "dnsresolver-outbound"
        service_name = "Microsoft.Network/dnsResolvers"
        actions      = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
    management = {
      address_prefixes = ["10.10.5.0/24"]
    }
  }
}

dns_config = {
  enable_private_resolver  = true
  resolver_name            = "pdr-dev-hub"
  inbound_subnet_name      = "dns-inbound"
  create_outbound_endpoint = true
  outbound_subnet_name     = "dns-outbound"
  private_dns_zone_names = [
    "privatelink.blob.core.windows.net",
    "privatelink.file.core.windows.net",
    "privatelink.vaultcore.azure.net"
  ]
  link_spokes_to_zones = true
}

monitoring_config = {
  enable_diagnostics         = false
  log_analytics_workspace_id = null
}

policy_config = {
  enable                   = true
  initiative_name          = "platform-baseline-dev"
  initiative_display_name  = "Platform Baseline (dev)"
  assignment_name          = "platform-baseline-dev"
  assignment_display_name  = "Platform Baseline Assignment (dev)"
  allowed_locations        = ["eastus", "global"]
  required_tags            = ["environment", "managed_by", "workload"]
  allowed_public_ip_names  = ["afw-dev-hub-pip", "bas-dev-hub-pip"]
  allowed_locations_effect = "Deny"
  required_tags_effect     = "Deny"
  public_ip_effect         = "Deny"
  diagnostic_effect        = "Disabled"
  enforce                  = true
}

spokes = [
  {
    name                       = "vnet-dev-shared"
    resource_group_name        = "rg-dev-shared-spoke"
    address_space              = ["10.20.0.0/16"]
    enable_centralized_routing = true
    use_remote_gateway         = false
    routed_subnet_names        = ["workload"]
    tags = {
      landing_zone = "shared"
    }
    subnets = {
      workload = {
        address_prefixes = ["10.20.1.0/24"]
      }
      private-endpoints = {
        address_prefixes = ["10.20.2.0/24"]
      }
    }
  }
]
