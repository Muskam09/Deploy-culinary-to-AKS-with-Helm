variable "subscription_id" {
  type        = string
  description = "Id of the subscription"
}

variable "tenant_id" {
  type        = string
  description = "ID of the tenant"
}

variable "client_id" {
  type        = string
  description = "Service Principal ID"
}

variable "client_secret" {
  type        = string
  description = "Service Principal secret"
}

variable "resource_group_name" {
  description = "The name of the resource group"
}

variable "location" {
  description = "The name of the resource group"
  default     = "northeurope"
}

variable "cluster_name" {
  description = "value"
  type        = string
}

variable "node_count" {
  type        = number
  default     = 2
  description = "The initial quantity of nodes for the node pool"
}


variable "azurerm_container_registry_name" {
  type        = string
  description = "The name of the resource group"
}