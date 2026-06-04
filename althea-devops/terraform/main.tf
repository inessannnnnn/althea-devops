# ===================================================================
# Infrastructure Althea Systems - Azure (France Central)
# 7 ressources principales (cf. DCT chap. 6)
# Failles Trivy AVD-AZU-0013 / AVD-AZU-0014 corrigees sur le Key Vault
# ===================================================================

provider "azurerm" {
  features {}
}

data "azurerm_client_config" "current" {}

# 1 - Groupe de ressources ------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = "rg-althea-${var.env}"
  location = var.location
  tags     = var.tags
}

# 2 - Reseau virtuel + sous-reseau ----------------------------------
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-althea-${var.env}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "app" {
  name                 = "snet-app"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [cidrsubnet(var.vnet_cidr, 8, 1)]
}

# 3 - Groupe de securite reseau (deny par defaut) -------------------
resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-app-${var.env}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  tags                = var.tags

  # HTTPS entrant uniquement, via l'Application Gateway
  security_rule {
    name                       = "allow-https-in"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# 4 - VM applicative (back) -----------------------------------------
resource "azurerm_network_interface" "back" {
  name                = "nic-back-${var.env}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.app.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "back" {
  name                  = "vm-back-${var.env}"
  resource_group_name   = azurerm_resource_group.rg.name
  location              = var.location
  size                  = var.vm_size_back
  zone                  = "1"
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.back.id]
  tags                  = var.tags

  # Cle SSH publique injectee depuis Key Vault - jamais en clair dans le code
  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

# 5 - Base de donnees managee (PostgreSQL Flexible Server) ----------
resource "azurerm_postgresql_flexible_server" "db" {
  name                = "pg-althea-${var.env}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  version             = "16"
  sku_name            = "B_Standard_B2ms"
  storage_mb          = 131072

  administrator_login    = "altheaadmin"
  administrator_password = var.db_admin_password # provisionne via Key Vault
  zone                   = "1"

  # Sauvegarde geo-redondante (objectif RPO <= 30 min, cf. DCT chap. 18)
  backup_retention_days        = 14
  geo_redundant_backup_enabled = true
  tags                         = var.tags
}

# 6 - Key Vault (failles Trivy corrigees) ---------------------------
resource "azurerm_key_vault" "kv" {
  name                     = "kv-althea-${var.env}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = var.location
  sku_name                 = "standard"
  tenant_id                = data.azurerm_client_config.current.tenant_id
  purge_protection_enabled = true # correctif AVD-AZU-0013
  soft_delete_retention_days = 90

  network_acls {
    default_action = "Deny" # correctif AVD-AZU-0014
    bypass         = "AzureServices"
  }
  tags = var.tags
}

# 7 - Application Gateway + WAF -------------------------------------
resource "azurerm_public_ip" "agw" {
  name                = "pip-agw-${var.env}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_application_gateway" "agw" {
  name                = "agw-althea-${var.env}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  tags                = var.tags

  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 2
  }

  waf_configuration {
    enabled          = true
    firewall_mode    = "Prevention"
    rule_set_type    = "OWASP"
    rule_set_version = "3.2"
  }

  gateway_ip_configuration {
    name      = "gw-ipconfig"
    subnet_id = azurerm_subnet.app.id
  }

  frontend_port {
    name = "https"
    port = 443
  }

  frontend_ip_configuration {
    name                 = "frontend-ip"
    public_ip_address_id = azurerm_public_ip.agw.id
  }

  backend_address_pool {
    name = "back-pool"
  }

  backend_http_settings {
    name                  = "https-settings"
    cookie_based_affinity = "Disabled"
    port                  = 443
    protocol              = "Https"
    request_timeout       = 30
  }

  http_listener {
    name                           = "https-listener"
    frontend_ip_configuration_name = "frontend-ip"
    frontend_port_name             = "https"
    protocol                       = "Https"
    ssl_certificate_name           = "althea-cert"
  }

  request_routing_rule {
    name                       = "rule-https"
    rule_type                  = "Basic"
    priority                   = 100
    http_listener_name         = "https-listener"
    backend_address_pool_name  = "back-pool"
    backend_http_settings_name = "https-settings"
  }

  ssl_certificate {
    name                = "althea-cert"
    key_vault_secret_id = var.cert_kv_secret_id
  }
}
