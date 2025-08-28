# ===============================================
# AMBIENTE DE DESARROLLO - CONFIGURACIÓN
# ===============================================
# Archivo principal para ambiente de desarrollo

terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.41.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.5.0"
    }
  }

  # Backend configuration específico para DEV
  # backend "azurerm" {
  #   resource_group_name  = "rg-terraform-state-dev"
  #   storage_account_name = "saterraformstatedev"
  #   container_name       = "tfstate"
  #   key                  = "governance-dev.tfstate"
  # }
}

# ===============================================
# PROVIDERS CONFIGURATION
# ===============================================

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true   # Más permisivo en dev
      recover_soft_deleted_key_vaults = false  # Simplificado para dev
    }
    
    resource_group {
      prevent_deletion_if_contains_resources = false  # Más flexible en dev
    }
  }
  
  skip_provider_registration = false
}

provider "azuread" {}

# ===============================================
# MODULE CALLS CON CONFIGURACIÓN DE DESARROLLO
# ===============================================

module "azure_governance" {
  source = "../../"

  # Configuración organizacional
  organization_name = "PRAGMA"
  environment      = "dev"
  primary_region   = "East US 2"

  # Configuración de nomenclatura
  naming_prefix = "pragma"

  # FinOps configuration (más permisivo en dev)
  cost_center   = "IT-DEV"
  business_unit = "IT"
  project_name  = "Azure-Governance-Dev"
  resource_owner = "dev-team"

  # Políticas en modo menos restrictivo
  enable_security_policies    = true
  enable_cost_policies       = true
  enable_compliance_policies  = false
  policy_enforcement_mode    = "DoNotEnforce"

  # Seguridad básica para desarrollo
  enable_defender_for_cloud = true
  enable_sentinel           = false
  enable_key_vault_policies = true
  compliance_framework      = "WAF"

  # Monitoreo optimizado para costos
  enable_monitoring  = true
  enable_logging     = true
  log_retention_days = 7

  # Configuración de desarrollo
  dev_mode                   = true
  skip_policy_remediation    = true
  enable_management_groups   = true
  enable_network_policies    = false

  # Tags más flexibles
  required_tags = [
    "Environment",
    "Owner"
  ]

  # Regiones permitidas más amplias
  allowed_regions = [
    "East US 2",
    "West US 2", 
    "Central US"
  ]

  # Budget alerts ajustados para dev
  budget_alerts = {
    enabled        = true
    amount         = 500
    currency       = "USD"
    time_grain     = "Monthly"
    contact_emails = ["dev-team@pragma.com"]
  }
}

# ===============================================
# OUTPUTS ESPECÍFICOS PARA DEV
# ===============================================

output "dev_management_groups" {
  description = "Management Groups creados en ambiente de desarrollo"
  value       = module.azure_governance.management_groups
}

output "dev_policies" {
  description = "Políticas implementadas en desarrollo"
  value       = module.azure_governance.policy_assignments
}

output "dev_security_config" {
  description = "Configuración de seguridad para desarrollo"
  value       = module.azure_governance.security_configuration
}

output "dev_next_steps" {
  description = "Próximos pasos para ambiente de desarrollo"
  value = [
    "1. Validar políticas en modo audit",
    "2. Asignar suscripciones de desarrollo a MGs apropiados",
    "3. Configurar notificaciones de presupuesto",
    "4. Probar remediation de políticas",
    "5. Documentar excepciones necesarias para dev",
    "6. Configurar CI/CD pipeline para promoción a producción"
  ]
}
