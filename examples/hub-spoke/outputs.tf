output "names" {
  description = "Names given by the naming module to the spoke resources."
  value       = module.naming.names
}

output "firewall_private_ip" {
  description = "Private IP of the hub firewall."
  value       = module.hub.firewall_private_ip
}

output "app_default_hostname" {
  description = "Host name of the web app, reachable only from the private network."
  value       = module.app.default_hostname
}

output "key_vault_uri" {
  description = "URI of the Key Vault."
  value       = module.key_vault.vault_uri
}

output "vm_private_ip" {
  description = "Private IP of the VM."
  value       = module.vm.private_ip_address
}
