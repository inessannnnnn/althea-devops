# ===================================================================
# Variables d'entree - chaque variable est documentee (cf. DCT 6.5)
# ===================================================================

variable "env" {
  description = "Environnement cible (dev, test, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.env)
    error_message = "env doit valoir dev, test ou prod."
  }
}

variable "location" {
  description = "Region Azure (HDS - France Central)"
  type        = string
  default     = "France Central"
}

variable "vnet_cidr" {
  description = "Plage d'adresses du reseau virtuel"
  type        = string
  default     = "10.10.0.0/16"
}

variable "vm_size_back" {
  description = "Taille de la VM applicative back"
  type        = string
  default     = "Standard_D2s_v5"
}

variable "ssh_public_key" {
  description = "Cle SSH publique (injectee depuis Key Vault)"
  type        = string
  sensitive   = true
}

variable "db_admin_password" {
  description = "Mot de passe admin PostgreSQL (injecte depuis Key Vault)"
  type        = string
  sensitive   = true
}

variable "cert_kv_secret_id" {
  description = "Identifiant du secret Key Vault contenant le certificat TLS"
  type        = string
}

variable "tags" {
  description = "Etiquettes communes a toutes les ressources"
  type        = map(string)
  default = {
    projet     = "Althea Systems"
    conformite = "HDS-RGPD"
    gere_par   = "Terraform"
  }
}
