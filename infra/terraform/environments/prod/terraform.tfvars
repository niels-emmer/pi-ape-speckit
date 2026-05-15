subscription_id = "00000000-0000-0000-0000-000000000000"
tenant_id       = "00000000-0000-0000-0000-000000000000"
location        = "eastus2"

platform_tags = {
  environment = "prod"
  managed_by  = "platform-engineering"
  workload    = "connectivity"
}

hub_config = {
  resource_group_name    = "rg-prod-connectivity-hub"
  name                   = "vnet-prod-hub"
  address_space          = ["10.100.0.0/16"]
  enable_bastion         = true
  enable_ddos_protection = false
  ddos_plan_id           = null
  firewall_policy_name   = "afwp-prod-hub"
  firewall_name          = "afw-prod-hub"
  firewall_sku_tier      = "Premium"
  firewall_subnet_name   = "AzureFirewallSubnet"
  bastion_name           = "bas-prod-hub"
  bastion_subnet_name    = "AzureBastionSubnet"
  gateway_subnet_name    = "GatewaySubnet"
  route_table_name       = "rt-prod-spokes"
  subnets = {
    AzureFirewallSubnet = {
      address_prefixes = ["10.100.0.0/24"]
    }
    AzureBastionSubnet = {
      address_prefixes = ["10.100.1.0/26"]
    }
    GatewaySubnet = {
      address_prefixes = ["10.100.2.0/27"]
    }
    dns-inbound = {
      address_prefixes = ["10.100.3.0/28"]
      delegation = {
        name         = "dnsresolver-inbound"
        service_name = "Microsoft.Network/dnsResolvers"
        actions      = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
    dns-outbound = {
      address_prefixes = ["10.100.4.0/28"]
      delegation = {
        name         = "dnsresolver-outbound"
        service_name = "Microsoft.Network/dnsResolvers"
        actions      = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
    management = {
      address_prefixes = ["10.100.5.0/24"]
    }
  }
}

dns_config = {
  enable_private_resolver  = true
  resolver_name            = "pdr-prod-hub"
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
  initiative_name          = "platform-baseline-prod"
  initiative_display_name  = "Platform Baseline (prod)"
  assignment_name          = "platform-baseline-prod"
  assignment_display_name  = "Platform Baseline Assignment (prod)"
  allowed_locations        = ["eastus2", "global"]
  required_tags            = ["environment", "managed_by", "workload"]
  allowed_public_ip_names  = ["afw-prod-hub-pip", "bas-prod-hub-pip"]
  allowed_locations_effect = "Deny"
  required_tags_effect     = "Deny"
  public_ip_effect         = "Deny"
  diagnostic_effect        = "Disabled"
  enforce                  = true
}

spokes = [
  {
    name                       = "vnet-prod-corp"
    resource_group_name        = "rg-prod-corp-spoke"
    address_space              = ["10.110.0.0/16"]
    enable_centralized_routing = true
    use_remote_gateway         = false
    routed_subnet_names        = ["workload"]
    tags = {
      landing_zone = "corp"
    }
    subnets = {
      workload = {
        address_prefixes = ["10.110.1.0/24"]
      }
      private-endpoints = {
        address_prefixes = ["10.110.2.0/24"]
      }
    }
  },
  {
    name                       = "vnet-prod-online"
    resource_group_name        = "rg-prod-online-spoke"
    address_space              = ["10.120.0.0/16"]
    enable_centralized_routing = true
    use_remote_gateway         = false
    routed_subnet_names        = ["workload"]
    tags = {
      landing_zone = "online"
    }
    subnets = {
      workload = {
        address_prefixes = ["10.120.1.0/24"]
      }
      private-endpoints = {
        address_prefixes = ["10.120.2.0/24"]
      }
    }
  }
]
