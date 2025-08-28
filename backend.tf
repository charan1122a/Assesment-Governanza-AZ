# ===============================================
# TERRAFORM BACKEND CONFIGURATION
# ===============================================
# Configuración del backend remoto para Azure DevOps CI/CD
# Utilizar con terraform init -backend-config

terraform {
  backend "azurerm" {
    # Los valores se pasan como parámetros en el pipeline
    # resource_group_name  = "rg-terraform-backend"
    # storage_account_name = "saterraformbackend"
    # container_name       = "tfstate" 
    # key                  = "governance/terraform.tfstate"
  }
}

# Configuración para diferentes ambientes:
# 
# DESARROLLO:
# terraform init \
#   -backend-config="resource_group_name=rg-tfstate-dev" \
#   -backend-config="storage_account_name=saterraformdev" \
#   -backend-config="container_name=tfstate" \
#   -backend-config="key=dev/terraform.tfstate"
#
# RELEASE:
# terraform init \
#   -backend-config="resource_group_name=rg-tfstate-release" \
#   -backend-config="storage_account_name=saterraformrelease" \
#   -backend-config="container_name=tfstate" \
#   -backend-config="key=release/terraform.tfstate"
#
# PRODUCCIÓN:
# terraform init \
#   -backend-config="resource_group_name=rg-tfstate-prod" \
#   -backend-config="storage_account_name=saterraformprod" \
#   -backend-config="container_name=tfstate" \
#   -backend-config="key=prod/terraform.tfstate"
