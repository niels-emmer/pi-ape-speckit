# Product Spec: Core Hub-and-Spoke Networking

## Summary

This spec defines the foundational Azure Landing Zone networking baseline for a platform-owned
connectivity subscription. The feature provides one central hub virtual network with shared network
services plus parameterized workload spokes that can be onboarded consistently without each landing zone
rebuilding shared connectivity, routing, and DNS patterns.

## Problem

Without a reusable hub-and-spoke baseline, each Azure landing zone team must independently decide how to
handle egress, private name resolution, peering, and workload isolation. That increases security drift,
slows onboarding, and makes hybrid/private connectivity difficult to scale.

## Goals / Non-goals

### Goals

- Provide a secure, repeatable hub network for shared connectivity services.
- Provide parameterized spoke networks that can be added per workload or environment.
- Centralize routing, egress control, and private DNS integration.
- Keep the baseline compatible with future hybrid connectivity and Private Link adoption.
- Allow lower environments to deploy a reduced-cost variant without redesigning the topology.

### Non-goals

- Multi-region networking or global transit.
- Azure Virtual WAN in the first release.
- Deployment of workload applications, private endpoints, or PaaS instances into spokes.
- Full application-specific firewall rule management for every landing zone team.
- ExpressRoute/VPN circuit provisioning in the first release.

## Assumptions

- A dedicated Azure subscription exists for connectivity resources.
- Traditional hub-and-spoke is the approved v1 topology.
- Azure Firewall is the shared network security boundary for routed traffic in v1.
- Spokes are owned by workload teams but consume centrally managed hub services.

## Behavior

1. The platform team can deploy the baseline to a designated connectivity subscription and region using a
   single approved parameter file, and the deployment creates only the hub, shared networking services,
   and explicitly declared spokes.
2. The baseline creates exactly one hub virtual network per deployment with dedicated subnets for shared
   platform services, including Azure Firewall, Azure Bastion, Private DNS Resolver endpoints, and a
   reserved `GatewaySubnet` sized for future hybrid connectivity. The first release does not deploy VPN
   Gateway or ExpressRoute Gateway resources.
3. The baseline accepts zero or more spoke definitions. Each declared spoke results in a workload virtual
   network with its own address space, deterministic name, tags, and workload subnets.
4. Every declared spoke is peered bidirectionally with the hub. The baseline does not create direct
   spoke-to-spoke peerings.
5. When a spoke is configured for centralized routing, its default outbound traffic and routed
   spoke-to-spoke traffic traverse the hub security boundary instead of bypassing directly to the
   internet or to another spoke.
6. The hub provides centralized DNS resolution services for spokes, including support for a curated,
   centrally managed, parameter-driven set of Private DNS zones and virtual network links used by Azure
   Private Link patterns.
7. The baseline preserves workload isolation: shared network services are deployed in the hub, while
   workload resources remain in spokes.
8. The baseline allows future hybrid connectivity by preserving the gateway path in the hub design and by
   supporting spoke use of remote gateways when hybrid connectivity is later enabled.
9. The baseline can optionally associate a DDoS Network Protection plan with hub and spoke virtual
   networks. Lower environments may omit this association without blocking deployment of the rest of the
   topology.
10. All deployed networking resources apply the required platform tags. When a monitoring destination is
    provided, the networking resources also emit diagnostic data to that destination.
11. Adding a new spoke by parameter change must not require destructive replacement of the hub or of
    previously deployed spokes.
12. The deployment produces outputs that downstream landing zone infrastructure can consume, including hub
    resource identifiers, spoke identifiers, route table identifiers, firewall private IP information, and
    DNS-related identifiers needed for future composition.
13. The deployment must fail validation before execution when required values are missing or when the
    declared topology violates Azure networking constraints such as invalid reserved subnet use or
    overlapping address spaces that would prevent peering.

## Open questions

- Which exact Private DNS zones should make up the initial curated starter set for the first platform
  baseline?
