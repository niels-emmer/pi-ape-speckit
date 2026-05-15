# Research: Azure Landing Zone Hub-and-Spoke Reference Study

> **Historical note**
> This document is preserved as the **initial pre-pivot research snapshot** for the feature.
> Its Bicep-oriented validation conclusions were later superseded for implementation direction by:
> - `specs/2026-05-15-core-hub-and-spoke-networking/research/2026-05-15-terraform-opentofu-pivot.md`
> - `specs/2026-05-15-core-hub-and-spoke-networking/TECH.md`
>
> Treat the content below as decision history and supporting evidence for the original branch of analysis,
> **not** as the current IaC or validation standard for this repository.

## Purpose

Establish the initial evidence-based baseline that first shaped **Core Hub-and-Spoke Networking** in an
Azure Landing Zone, with emphasis on shared connectivity services, spoke isolation, DNS/Private Link
patterns, and the validation path that was under consideration at the time.

## Sources

1. Microsoft Learn — Hub-spoke network topology in Azure  
   https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/hub-spoke-network-topology
2. Microsoft Learn — Overview of network topology and connectivity for Azure Landing Zones  
   https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/design-area/network-topology-and-connectivity
3. Microsoft Learn — Private Link and DNS integration at scale  
   https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/private-link-and-dns-integration-at-scale
4. Microsoft Learn — Virtual network connectivity options and spoke-to-spoke communication  
   https://learn.microsoft.com/en-us/azure/architecture/networking/guide/spoke-to-spoke-networking
5. Microsoft Learn — Use Bicep to deploy resources to subscription  
   https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/deploy-to-subscription
6. Microsoft Learn — `az deployment sub validate`  
   https://learn.microsoft.com/en-us/cli/azure/deployment/sub
7. Azure ALZ-Bicep — Hub-and-spoke deployment flow and orchestration guidance  
   https://github.com/Azure/ALZ-Bicep/wiki/DeploymentFlowHS
8. Azure Bicep Landing Zone Vending — Hub-and-spoke example  
   https://github.com/Azure/bicep-lz-vending/wiki/Example-1-Hub-and-Spoke

## Key observations

### 1. Traditional hub-and-spoke is still a valid Azure Landing Zone baseline

Azure Landing Zones document two primary connectivity patterns: **traditional hub-and-spoke** and
**Virtual WAN**. For a first platform baseline, traditional hub-and-spoke is appropriate when the
organization wants explicit control of hub services, routing, and peering without introducing the
operational model of Virtual WAN.

### 2. Shared platform services belong in the connectivity subscription

CAF guidance places shared services such as Azure Firewall, virtual network gateways, and private DNS
services in a dedicated **connectivity** subscription or management group area. This strongly supports a
platform-owned hub that workload spokes consume rather than reimplement.

### 3. Spoke-to-spoke communication should traverse a hub security boundary when required

Microsoft guidance calls out Azure Firewall or another NVA in the hub when spoke-to-spoke traffic must
be controlled. Direct spoke-to-spoke peering is not the preferred baseline for segmented landing zones.
A routed hub model better supports segmentation, inspection, and future hybrid connectivity.

### 4. Central DNS is critical once Private Link is introduced

CAF guidance for Private Link at scale assumes central hosting of private DNS zones and centralized name
resolution in hub-and-spoke environments. Application teams typically do not own central DNS zones, so
the platform baseline must make DNS linking and forwarding part of the shared hub design.

### 5. Bicep subscription deployments align with the requested validation gate

Microsoft documents subscription-scope Bicep deployments and supports validation via:

```bash
az deployment sub validate --location <region> --template-file <template> --parameters @<params>
```

That makes subscription-scoped Bicep a strong fit for a platform baseline that creates resource groups
and then composes network resources across them.

### 6. Existing ALZ examples favor modular orchestration

ALZ-Bicep guidance separates hub networking, spoke networking, and peering into reusable modules and
orchestration layers. The pattern is consistent with a repository layout that has one subscription-scope
entrypoint and small, testable Bicep modules beneath it.

## Conclusions

1. **Choose traditional hub-and-spoke** for v1, not Virtual WAN.
2. **Use Bicep as the primary IaC language** because the requested completion gate is `az deployment sub validate`.
3. **Model the hub as a shared-services boundary** containing Azure Firewall, Azure Bastion, private DNS
   resolver endpoints, route tables, and optional DDoS association.
4. **Model spokes as parameterized, repeatable units** that can be added without redesigning the hub.
5. **Centralize DNS and Private Link support in the hub** rather than embedding DNS ownership in each spoke.
6. **Keep hybrid connectivity extensible but optional** in v1; reserve the gateway path without forcing
   ExpressRoute or VPN resources into the initial rollout.

## Impact on specs

At the time of this research snapshot, the intended impact was:

- `PRODUCT.md` should describe a platform-owned hub, parameterized spokes, central routing, central DNS,
  optional DDoS association, and safe incremental spoke onboarding.
- `TECH.md` should choose subscription-scoped Bicep, define a modular `infra/` layout, and make Azure
  Resource Manager deployment history the authoritative state mechanism for v1.
- Validation should explicitly include `az deployment sub validate`.

Those implementation-direction conclusions were later superseded by the Terraform/OpenTofu pivot research
and the current checked-in `TECH.md`.

## Remaining uncertainty

- Whether v1 should deploy a gateway resource or only reserve `GatewaySubnet` for future hybrid
  connectivity.
- The exact set of Private DNS zones to include in the first release.
- Whether diagnostics should target an existing Log Analytics workspace or create one in a later platform slice.
