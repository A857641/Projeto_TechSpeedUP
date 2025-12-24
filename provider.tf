#Provider azure
provider "azurerm" {
  tenant_id       = var.tenantid
  subscription_id = var.subscriptionid
  features {}
  skip_provider_registration = true
}

#Terraform version and workspaces
terraform {
  required_version = "~> 1.9.8"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=3.85.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "=2.47.0"
    }

    github = {
      source  = "integrations/github"
      version = "~> 5.0" # Ajuste a versão conforme compatível
    }

  }

  backend "azurerm" {
    storage_account_name = "gabrielstate"
    container_name       = "terraform"
    key                  = "terraform.tfstate"
    resource_group_name  = "rg-state-terraform-gabriel"
  }

}

provider "github" {
  token = var.github_token
  owner = var.github_owner
}