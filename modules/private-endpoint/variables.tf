variable "name" {
  description = "Base name. The endpoint is named pe-<name> and its connection psc-<name>."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the private endpoint."
  type        = string
}

variable "location" {
  description = "Azure region of the private endpoint. It must match the region of the subnet."
  type        = string
}

variable "tags" {
  description = "Tags added to the private endpoint."
  type        = map(string)
  default     = {}
}

variable "target_resource_id" {
  description = "ID of the resource to reach privately (storage account, database, and so on)."
  type        = string
}

variable "subresource_name" {
  description = "Sub-resource of the target, for example blob, vault, sqlServer, registry or sites."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet that hosts the private endpoint."
  type        = string
}

variable "private_dns_zone_ids" {
  description = "Private DNS zones where the endpoint registers its IP. Leave empty to manage DNS elsewhere."
  type        = list(string)
  default     = []
}
