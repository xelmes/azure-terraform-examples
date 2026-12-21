variable "resource_group_name" {
  description = "Resource group of the zones, usually the hub network resource group."
  type        = string
}

variable "tags" {
  description = "Tags added to the zones and links."
  type        = map(string)
  default     = {}
}

variable "zone_names" {
  description = "Private DNS zones to create. The default covers the most used private link services."
  type        = list(string)
  default = [
    "privatelink.vaultcore.azure.net",          # Key Vault
    "privatelink.blob.core.windows.net",        # Storage blob
    "privatelink.file.core.windows.net",        # Storage file
    "privatelink.queue.core.windows.net",       # Storage queue
    "privatelink.table.core.windows.net",       # Storage table
    "privatelink.dfs.core.windows.net",         # Data Lake Storage Gen2
    "privatelink.database.windows.net",         # Azure SQL
    "privatelink.azurecr.io",                   # Container Registry
    "privatelink.azurewebsites.net",            # App Service and Functions
    "privatelink.documents.azure.com",          # Cosmos DB (NoSQL)
    "privatelink.postgres.database.azure.com",  # PostgreSQL flexible server
    "privatelink.servicebus.windows.net",       # Event Hubs and Service Bus
    "privatelink.monitor.azure.com",            # Azure Monitor private link scope
    "privatelink.oms.opinsights.azure.com",     # Azure Monitor private link scope
    "privatelink.ods.opinsights.azure.com",     # Azure Monitor private link scope
    "privatelink.agentsvc.azure-automation.net" # Azure Monitor private link scope
  ]
}

variable "virtual_network_ids" {
  description = "VNets linked to every zone, as a map of short key to VNet ID. The key is used in the link name."
  type        = map(string)
  default     = {}
}
