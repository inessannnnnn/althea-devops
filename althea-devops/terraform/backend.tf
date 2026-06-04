# Backend distant : le state Terraform est stocke dans un compte de stockage
# Azure avec verrouillage (lock) pour le travail en equipe (cf. DCT 6.2).
# Le state n'est JAMAIS versionne dans Git (voir .gitignore).
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-althea-tfstate"
    storage_account_name = "staltheatfstate"
    container_name       = "tfstate"
    key                  = "althea.terraform.tfstate"
  }
}
