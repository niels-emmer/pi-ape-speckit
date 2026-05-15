# Research: Hybrid Gateway and Private DNS Decision Study

## Purpose

Reduce two unresolved design decisions in the **Core Hub-and-Spoke Networking** spec:

1. whether v1 should deploy actual VPN/ExpressRoute gateways or only preserve the gateway path
2. how much Private DNS zone inventory should ship in the first platform baseline

This research supports technical design and spec hardening before implementation.

## Sources and methods

### Microsoft guidance reviewed

- Azure VPN Gateway configuration settings  
  https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-about-vpn-gateway-settings
- Configure VPN gateway transit for virtual network peering  
  https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-peering-gateway-transit
- Private Link and DNS integration at scale  
  https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/private-link-and-dns-integration-at-scale
- Azure Private Endpoint DNS integration scenarios  
  https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-dns-integration
- Azure Private Endpoint private DNS zone values  
  https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-dns
- Azure DNS Private Resolver architecture guidance  
  https://learn.microsoft.com/en-us/azure/dns/private-resolver-architecture
- Azure Landing Zones starter Terraform scenario: hub-and-spoke with Azure Firewall  
  https://azure.github.io/Azure-Landing-Zones/accelerator/starter-terraform/scenarios/single-region-hub-and-spoke-vnet-with-azure-firewall/

### Existing local inputs reviewed

- `specs/2026-05-15-core-hub-and-spoke-networking/PRODUCT.md`
- `specs/2026-05-15-core-hub-and-spoke-networking/TECH.md`
- prior research report for the same spec

## Findings

### 1. Deploying a gateway is materially different from reserving the path

Azure documents that a virtual network gateway:

- must live in a subnet named `GatewaySubnet`
- should typically have a subnet size of `/27` or larger for modern SKUs and future flexibility
- takes **45 minutes or more** to deploy depending on SKU

This means that adding a real VPN or ExpressRoute gateway is not a small toggle. It has real cost,
quota, deployment-time, and routing consequences.

### 2. Gateway transit can be designed now without forcing the gateway resource into v1

Azure gateway transit is a peering property. Spokes can later use a hub gateway when peering is created
with the appropriate `allowGatewayTransit` and `useRemoteGateways` settings. That means the design can
preserve the hybrid path today even if the actual gateway resource is introduced in a later spec.

### 3. The v1 platform baseline is safer if hybrid connectivity is optional rather than assumed

The current spec's non-goals already exclude ExpressRoute/VPN circuit provisioning. Research did not find
evidence that a first hub-and-spoke baseline must create the gateway resource before an on-premises or
cross-network connectivity requirement exists. The stronger evidence is that the platform should reserve
space and peering intent so later hybrid onboarding does not require hub redesign.

### 4. Private DNS should be centralized, but not every possible Azure zone should be precreated

CAF guidance strongly favors central hosting of Private DNS zones in the hub-side connectivity area. The
hub should own the zones, resolver, and linking model because workload teams usually do not have access
to central DNS management.

However, Microsoft also warns against blindly overriding public namespaces and points operators to the
service-specific `privatelink.*` zone names that correspond to actual private endpoints. This argues
against creating an exhaustive inventory of all possible Azure Private Link zones in v1.

### 5. Resolver architecture should be hub-centric and parameter-driven

Azure Private Resolver guidance shows hub-and-spoke patterns where:

- private zones are linked to the hub
- the resolver sits in the hub
- spokes either use hub DNS directly or use forwarding/ruleset linkage to the hub resolver

The ALZ starter scenario reinforces the same pattern:

- Azure Firewall acts as DNS proxy
- Azure Firewall forwards to the Private DNS resolver
- Private Link DNS zones are linked in the hub-side topology

### 6. A curated starter zone set is more supportable than an exhaustive zone catalog

The Azure Private Endpoint DNS zone values reference is broad because it covers many Azure services and
clouds. A networking baseline should avoid hardcoding the full matrix. A better v1 shape is:

- deploy the resolver and hub DNS plumbing
- accept a parameterized list of private DNS zones
- ship a curated default starter set only for platform services the organization expects immediately
- allow later specs to expand the zone list without redesigning the module layout

## Conclusions

### Recommendation 1: Do not deploy VPN/ExpressRoute gateways in v1 by default

Recommended v1 position:

- create and reserve `GatewaySubnet`
- size it for future compatibility rather than minimum present-day need
- implement hub/spoke peering properties so later hybrid connectivity can use remote gateways
- defer actual VPN gateway and ExpressRoute gateway resources to a later, dedicated hybrid-connectivity
  spec unless the organization already has a near-term dependency

Why this is the best current default:

- aligns with current non-goals
- reduces cost and quota pressure in the first delivery
- avoids forcing long-running gateway deployment into the baseline path
- preserves future compatibility without redesigning the hub

### Recommendation 2: Make Private DNS zones explicit and parameter-driven in v1

Recommended v1 position:

- centralize Azure DNS Private Resolver and zone ownership in the hub
- do not create every published `privatelink.*` zone by default
- define a starter allowlist in the environment parameter file
- keep the Bicep module capable of deploying any supported zone from that list later

A strong default is to keep the shipped zone set intentionally small and tied to actual platform
requirements rather than hypothetical future services.

## Impact on current specs

If these recommendations are accepted:

- `PRODUCT.md` should state that v1 reserves but does not necessarily deploy VPN/ExpressRoute gateways
- `TECH.md` should specify the future-proof `GatewaySubnet` sizing rule and separate hybrid gateway
  resources into a later spec unless explicitly enabled
- `PRODUCT.md` and `TECH.md` should describe Private DNS zones as a curated, parameter-driven list rather
  than an exhaustive built-in catalog

## Remaining uncertainty

- Whether your organization already has a hard day-one hybrid connectivity requirement that overrides the
  reserve-only gateway recommendation
- Which exact initial Private DNS zones belong in the first environment parameter files
