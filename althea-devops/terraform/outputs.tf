# Sorties utiles pour les etapes suivantes du pipeline
output "resource_group_name" {
  description = "Nom du groupe de ressources cree"
  value       = azurerm_resource_group.rg.name
}

output "key_vault_uri" {
  description = "URI du Key Vault"
  value       = azurerm_key_vault.kv.vault_uri
}

output "agw_public_ip" {
  description = "Adresse IP publique de l'Application Gateway"
  value       = azurerm_public_ip.agw.ip_address
}

output "db_fqdn" {
  description = "FQDN du serveur PostgreSQL"
  value       = azurerm_postgresql_flexible_server.db.fqdn
  sensitive   = true
}
