terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "target_resource_ids" {
  type        = map(string)
  description = "Map of target names to resource IDs for diagnostic settings."
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Log Analytics workspace ID for diagnostics."
}

variable "enabled_log_categories" {
  type        = list(string)
  description = "Diagnostic log categories to enable."
  default     = []
}

variable "metric_categories" {
  type        = list(string)
  description = "Diagnostic metric categories to enable."
  default     = ["AllMetrics"]
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  for_each                       = var.target_resource_ids
  name                           = substr("diag-${replace(each.key, "_", "-")}", 0, 80)
  target_resource_id             = each.value
  log_analytics_workspace_id     = var.log_analytics_workspace_id
  log_analytics_destination_type = "Dedicated"

  dynamic "enabled_log" {
    for_each = var.enabled_log_categories
    content {
      category = enabled_log.value
    }
  }

  dynamic "enabled_metric" {
    for_each = var.metric_categories
    content {
      category = enabled_metric.value
    }
  }
}

output "ids" {
  value       = { for name, setting in azurerm_monitor_diagnostic_setting.this : name => setting.id }
  description = "Diagnostic setting IDs keyed by target name."
}
