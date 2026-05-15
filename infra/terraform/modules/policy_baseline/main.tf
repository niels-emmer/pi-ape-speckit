terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "subscription_id" {
  type        = string
  description = "Target Azure subscription ID where the policy baseline is assigned."
}

variable "location" {
  type        = string
  description = "Azure region for policy assignment metadata when needed."
}

variable "initiative_name" {
  type        = string
  description = "Name of the custom Azure Policy initiative."
}

variable "initiative_display_name" {
  type        = string
  description = "Display name of the custom Azure Policy initiative."
}

variable "assignment_name" {
  type        = string
  description = "Name of the subscription-level policy assignment."
}

variable "assignment_display_name" {
  type        = string
  description = "Display name of the subscription-level policy assignment."
}

variable "allowed_locations" {
  type        = list(string)
  description = "Azure locations allowed by the policy baseline."
}

variable "required_tag_keys" {
  type        = list(string)
  description = "Tag keys required on resources and resource groups."
  default     = []
}

variable "allowed_public_ip_names" {
  type        = list(string)
  description = "Approved public IP resource names that are exempt from the public IP guardrail."
  default     = []
}

variable "allowed_locations_effect" {
  type        = string
  description = "Effect for the allowed locations control."
  default     = "Deny"

  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.allowed_locations_effect)
    error_message = "allowed_locations_effect must be Audit, Deny, or Disabled."
  }
}

variable "required_tags_effect" {
  type        = string
  description = "Effect for required tag controls on resources and resource groups."
  default     = "Deny"

  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.required_tags_effect)
    error_message = "required_tags_effect must be Audit, Deny, or Disabled."
  }
}

variable "public_ip_effect" {
  type        = string
  description = "Effect for the unapproved public IP control."
  default     = "Deny"

  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.public_ip_effect)
    error_message = "public_ip_effect must be Audit, Deny, or Disabled."
  }
}

variable "diagnostic_effect" {
  type        = string
  description = "Effect for the diagnostic settings audit control."
  default     = "Disabled"

  validation {
    condition     = contains(["AuditIfNotExists", "Disabled"], var.diagnostic_effect)
    error_message = "diagnostic_effect must be AuditIfNotExists or Disabled."
  }
}

variable "diagnostic_workspace_id" {
  type        = string
  description = "Log Analytics workspace resource ID used by the diagnostic settings audit control."
  default     = null
}

variable "diagnostic_target_resource_types" {
  type        = list(string)
  description = "Azure resource types that should be audited for diagnostic settings."
  default = [
    "Microsoft.Network/azureFirewalls",
    "Microsoft.Network/firewallPolicies",
    "Microsoft.Network/bastionHosts",
    "Microsoft.Network/privateDnsResolvers",
    "Microsoft.Network/privateDnsZones",
    "Microsoft.Network/routeTables",
    "Microsoft.Network/virtualNetworks"
  ]
}

variable "enforce" {
  type        = bool
  description = "Whether the policy assignment is enforced."
  default     = true
}

variable "not_scopes" {
  type        = list(string)
  description = "Resource scopes excluded from the initiative assignment."
  default     = []
}

locals {
  subscription_resource_id = "/subscriptions/${var.subscription_id}"
  required_tag_map         = { for tag in distinct(var.required_tag_keys) : tag => tag }
  include_diagnostics      = var.diagnostic_workspace_id != null && var.diagnostic_effect != "Disabled" && length(var.diagnostic_target_resource_types) > 0
}

resource "azurerm_policy_definition" "allowed_locations" {
  name         = "platform-allowed-locations"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Platform allowed Azure locations"
  description  = "Restricts deployments to the approved Azure regions for the platform baseline."

  metadata = jsonencode({
    category = "General"
    source   = "Terraform"
  })

  parameters = jsonencode({
    allowedLocations = {
      type = "Array"
      metadata = {
        description = "The list of locations that can be specified when deploying resources."
        displayName = "Allowed locations"
        strongType  = "location"
      }
    }
    effect = {
      type = "String"
      metadata = {
        description = "Audit, Deny, or Disable the control."
        displayName = "Effect"
      }
      allowedValues = ["Audit", "Deny", "Disabled"]
      defaultValue  = "Deny"
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        {
          field = "location"
          notIn = "[parameters('allowedLocations')]"
        },
        {
          field     = "location"
          notEquals = "global"
        },
        {
          field     = "type"
          notEquals = "Microsoft.AzureActiveDirectory/b2cDirectories"
        }
      ]
    }
    then = {
      effect = "[parameters('effect')]"
    }
  })
}

resource "azurerm_policy_definition" "required_tag_resource" {
  name         = "platform-required-tag-resource"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Platform required tag on resources"
  description  = "Requires approved platform tags on taggable Azure resources."

  metadata = jsonencode({
    category = "Tags"
    source   = "Terraform"
  })

  parameters = jsonencode({
    tagName = {
      type = "String"
      metadata = {
        description = "The required tag name."
        displayName = "Tag name"
      }
    }
    effect = {
      type = "String"
      metadata = {
        description = "Audit, Deny, or Disable the control."
        displayName = "Effect"
      }
      allowedValues = ["Audit", "Deny", "Disabled"]
      defaultValue  = "Deny"
    }
  })

  policy_rule = jsonencode({
    if = {
      field  = "[concat('tags[', parameters('tagName'), ']')]"
      exists = "false"
    }
    then = {
      effect = "[parameters('effect')]"
    }
  })
}

resource "azurerm_policy_definition" "required_tag_resource_group" {
  name         = "platform-required-tag-resource-group"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Platform required tag on resource groups"
  description  = "Requires approved platform tags on Azure resource groups."

  metadata = jsonencode({
    category = "Tags"
    source   = "Terraform"
  })

  parameters = jsonencode({
    tagName = {
      type = "String"
      metadata = {
        description = "The required tag name."
        displayName = "Tag name"
      }
    }
    effect = {
      type = "String"
      metadata = {
        description = "Audit, Deny, or Disable the control."
        displayName = "Effect"
      }
      allowedValues = ["Audit", "Deny", "Disabled"]
      defaultValue  = "Deny"
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        {
          field  = "type"
          equals = "Microsoft.Resources/subscriptions/resourceGroups"
        },
        {
          field  = "[concat('tags[', parameters('tagName'), ']')]"
          exists = "false"
        }
      ]
    }
    then = {
      effect = "[parameters('effect')]"
    }
  })
}

resource "azurerm_policy_definition" "approved_public_ip_names" {
  name         = "platform-approved-public-ip-names"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Platform approved public IP names only"
  description  = "Denies or audits public IP resources unless their names are explicitly approved by the platform baseline."

  metadata = jsonencode({
    category = "Network"
    source   = "Terraform"
  })

  parameters = jsonencode({
    allowedPublicIpNames = {
      type = "Array"
      metadata = {
        description = "Approved public IP resource names."
        displayName = "Allowed public IP names"
      }
    }
    effect = {
      type = "String"
      metadata = {
        description = "Audit, Deny, or Disable the control."
        displayName = "Effect"
      }
      allowedValues = ["Audit", "Deny", "Disabled"]
      defaultValue  = "Deny"
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        {
          field  = "type"
          equals = "Microsoft.Network/publicIPAddresses"
        },
        {
          field = "name"
          notIn = "[parameters('allowedPublicIpNames')]"
        }
      ]
    }
    then = {
      effect = "[parameters('effect')]"
    }
  })
}

resource "azurerm_policy_definition" "diagnostic_settings" {
  count        = local.include_diagnostics ? 1 : 0
  name         = "platform-audit-network-diagnostics"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Platform audit diagnostics on shared network resources"
  description  = "Audits selected network resources when they are missing diagnostic settings to the approved Log Analytics workspace."

  metadata = jsonencode({
    category = "Monitoring"
    source   = "Terraform"
  })

  parameters = jsonencode({
    logAnalyticsWorkspaceId = {
      type = "String"
      metadata = {
        description = "Approved Log Analytics workspace resource ID."
        displayName = "Log Analytics workspace ID"
      }
    }
    targetResourceTypes = {
      type = "Array"
      metadata = {
        description = "Resource types that must emit diagnostics."
        displayName = "Target resource types"
      }
    }
    effect = {
      type = "String"
      metadata = {
        description = "AuditIfNotExists or Disabled."
        displayName = "Effect"
      }
      allowedValues = ["AuditIfNotExists", "Disabled"]
      defaultValue  = "AuditIfNotExists"
    }
  })

  policy_rule = jsonencode({
    if = {
      field = "type"
      in    = "[parameters('targetResourceTypes')]"
    }
    then = {
      effect = "[parameters('effect')]"
      details = {
        type = "Microsoft.Insights/diagnosticSettings"
        existenceCondition = {
          field  = "Microsoft.Insights/diagnosticSettings/workspaceId"
          equals = "[parameters('logAnalyticsWorkspaceId')]"
        }
      }
    }
  })
}

resource "azurerm_policy_set_definition" "this" {
  name         = var.initiative_name
  policy_type  = "Custom"
  display_name = var.initiative_display_name
  description  = "Repository-managed Azure Policy baseline for shared Azure platform environments."

  metadata = jsonencode({
    category = "Platform"
    source   = "Terraform"
  })

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.allowed_locations.id
    reference_id         = "allowed-locations"
    parameter_values = jsonencode({
      allowedLocations = {
        value = var.allowed_locations
      }
      effect = {
        value = var.allowed_locations_effect
      }
    })
  }

  dynamic "policy_definition_reference" {
    for_each = local.required_tag_map
    content {
      policy_definition_id = azurerm_policy_definition.required_tag_resource.id
      reference_id         = "resource-tag-${substr(sha1(policy_definition_reference.value), 0, 8)}"
      parameter_values = jsonencode({
        tagName = {
          value = policy_definition_reference.value
        }
        effect = {
          value = var.required_tags_effect
        }
      })
    }
  }

  dynamic "policy_definition_reference" {
    for_each = local.required_tag_map
    content {
      policy_definition_id = azurerm_policy_definition.required_tag_resource_group.id
      reference_id         = "rg-tag-${substr(sha1(policy_definition_reference.value), 0, 8)}"
      parameter_values = jsonencode({
        tagName = {
          value = policy_definition_reference.value
        }
        effect = {
          value = var.required_tags_effect
        }
      })
    }
  }

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.approved_public_ip_names.id
    reference_id         = "approved-public-ip-names"
    parameter_values = jsonencode({
      allowedPublicIpNames = {
        value = var.allowed_public_ip_names
      }
      effect = {
        value = var.public_ip_effect
      }
    })
  }

  dynamic "policy_definition_reference" {
    for_each = local.include_diagnostics ? [1] : []
    content {
      policy_definition_id = azurerm_policy_definition.diagnostic_settings[0].id
      reference_id         = "diagnostic-settings"
      parameter_values = jsonencode({
        logAnalyticsWorkspaceId = {
          value = var.diagnostic_workspace_id
        }
        targetResourceTypes = {
          value = var.diagnostic_target_resource_types
        }
        effect = {
          value = var.diagnostic_effect
        }
      })
    }
  }
}

resource "azurerm_subscription_policy_assignment" "this" {
  name                 = var.assignment_name
  display_name         = var.assignment_display_name
  description          = "Assigns the repository-managed Azure Policy baseline to the subscription."
  policy_definition_id = azurerm_policy_set_definition.this.id
  subscription_id      = local.subscription_resource_id
  enforce              = var.enforce
  not_scopes           = var.not_scopes

  metadata = jsonencode({
    assignedBy = "Terraform"
    category   = "Platform"
  })
}

output "initiative_id" {
  value       = azurerm_policy_set_definition.this.id
  description = "Resource ID of the custom Azure Policy initiative."
}

output "assignment_id" {
  value       = azurerm_subscription_policy_assignment.this.id
  description = "Resource ID of the subscription-level policy assignment."
}

output "policy_definition_ids" {
  value = {
    allowed_locations     = azurerm_policy_definition.allowed_locations.id
    required_tag_resource = azurerm_policy_definition.required_tag_resource.id
    required_tag_rg       = azurerm_policy_definition.required_tag_resource_group.id
    approved_public_ip    = azurerm_policy_definition.approved_public_ip_names.id
    diagnostic_settings   = try(azurerm_policy_definition.diagnostic_settings[0].id, null)
  }
  description = "Resource IDs of the custom policy definitions used by the baseline."
}
