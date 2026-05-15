variable "location" {
  type        = string
  description = "Azure region for the remote state storage account."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name for the remote state backend."
}

variable "storage_account_name" {
  type        = string
  description = "Globally unique storage account name for remote state."
}

variable "container_name" {
  type        = string
  description = "Blob container name that stores state files."
  default     = "tfstate"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to backend resources."
  default     = {}
}
