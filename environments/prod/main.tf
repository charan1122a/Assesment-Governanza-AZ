# ===============================================
# AMBIENTE DE PRODUCCIÓN - CONFIGURACIÓN
# ===============================================
# Archivo principal para ambiente de producción con políticas estrictas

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

  # Backend configuration OBLIGATORIO para PROD
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state-prod"
    storage_account_name = "saterraformstateprod"
    container_name       = "tfstate"
    key                  = "governance-prod.tfstate"
  }
}

# ===============================================
# PROVIDERS CONFIGURATION (STRICT PARA PROD)
# ===============================================

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false  # NUNCA eliminar en prod
      recover_soft_deleted_key_vaults = true   # Siempre recuperar
    }
    
    resource_group {
      prevent_deletion_if_contains_resources = true  # Protección estricta
    }
    
    subscription {
      prevent_cancellation_on_destroy = true  # Protección máxima
    }
  }
}

provider "azuread" {}

# ===============================================
# MODULE CALLS CON CONFIGURACIÓN DE PRODUCCIÓN
# ===============================================

module "azure_governance" {
  source = "../../"

  # Configuración organizacional
  organization_name = "PRAGMA"
  environment      = "prod"
  primary_region   = "East US 2"

  # Configuración de nomenclatura estricta
  naming_prefix = "pragma"

  # FinOps configuration (estricto en prod)
  cost_center   = "IT-PROD"
  business_unit = "IT"
  project_name  = "Azure-Governance-Production"
  resource_owner = "platform-team"

  # Políticas TODAS habilitadas y en modo ENFORCEMENT
  enable_security_policies    = true
  enable_cost_policies       = true
  enable_compliance_policies  = true
  policy_enforcement_mode    = "Default"  # DENY enforcement en prod

  # Seguridad COMPLETA para producción
  enable_defender_for_cloud = true
  enable_sentinel           = true   # SIEM completo en prod
  enable_key_vault_policies = true
  compliance_framework      = "WAF"  # Puede cambiar a CIS/NIST según requirements

  # Monitoreo y logging extendido
  enable_monitoring  = true
  enable_logging     = true
  log_retention_days = 90  # Retención extendida para compliance

  # Configuración de producción
  dev_mode                   = false  # NO dev mode en prod
  skip_policy_remediation    = false  # Remediation activa
  enable_management_groups   = true
  enable_network_policies    = true   # Control de red estricto

  # Tags OBLIGATORIOS completos
  required_tags = [
    "Environment",
    "CostCenter",
    "BusinessUnit",
    "Owner",
    "Project",
    "Compliance"
  ]

  # Regiones restringidas para control de costos
  allowed_regions = [
    "East US 2",
    "West US 2"
  ]

  # Budget alerts agresivos para prod
  budget_alerts = {
    enabled        = true
    amount         = 10000  # Budget mayor para prod
    currency       = "USD"
    time_grain     = "Monthly"
    contact_emails = [
      "finops@pragma.com",
      "platform-team@pragma.com",
      "security@pragma.com"
    ]
  }

  # Tags de herencia OBLIGATORIOS
  tag_inheritance = true
}

# ===============================================
# CONFIGURACIÓN ADICIONAL DE PRODUCCIÓN
# ===============================================

# Backup de configuración de Terraform State
resource "azurerm_storage_account" "terraform_state_backup" {
  name                     = "saterraformbackupprod"
  resource_group_name      = "rg-terraform-state-prod"
  location                 = "West US 2"  # Región diferente para DR
  account_tier             = "Standard"
  account_replication_type = "GRS"  # Geo-redundant para backup

  # Seguridad estricta
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = false

  # Network rules estrictas
  network_rules {
    default_action = "Deny"
    ip_rules       = ["203.0.113.0/24"]  # Solo IPs corporativas
  }

  tags = {
    Environment        = "prod"
    Purpose           = "TerraformStateBackup"
    CriticalityLevel  = "High"
    BackupEnabled     = "true"
  }
}

# Policy Assignment específico para PRODUCCIÓN
resource "azurerm_policy_assignment" "prod_strict_policies" {
  name                 = "prod-strict-governance"
  scope               = "/subscriptions/${module.azure_governance.organization_info.subscription_id}"
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/89c6cddc-1c73-4ac1-b19c-54d1a15a42f2"  # CIS Microsoft Azure Foundations Benchmark

  display_name = "PRAGMA Production - Strict Governance"
  description  = "Políticas estrictas de governance para ambiente de producción"

  # Enforcement ESTRICTO
  enforcement_mode = "Default"

  # Parámetros específicos para prod
  parameters = jsonencode({
    effect = {
      value = "deny"  # DENY por defecto en prod
    }
  })

  # Identidad para remediation automática
  identity {
    type = "SystemAssigned"
  }

  location = "East US 2"
}

# Configuración de notificaciones críticas para PROD
resource "azurerm_monitor_action_group" "prod_critical_alerts" {
  name                = "ag-prod-critical"
  resource_group_name = "rg-governance-prod"
  short_name          = "prodcrit"
  location            = "global"

  # Múltiples canales de notificación para prod
  email_receiver {
    name          = "platform-team"
    email_address = "platform-team@pragma.com"
  }

  email_receiver {
    name          = "security-team"
    email_address = "security@pragma.com"
  }

  sms_receiver {
    name         = "on-call-engineer"
    country_code = "1"
    phone_number = "5551234567"
  }

  webhook_receiver {
    name        = "teams-webhook"
    service_uri = "https://pragma.webhook.office.com/webhookb2/prod-alerts"
  }

  tags = {
    Environment     = "prod"
    CriticalityLevel = "High"
    Purpose         = "ProductionAlerts"
  }
}

# ===============================================
# OUTPUTS ESPECÍFICOS PARA PRODUCCIÓN
# ===============================================

output "prod_management_groups" {
  description = "Management Groups de producción"
  value       = module.azure_governance.management_groups
  sensitive   = false
}

output "prod_security_config" {
  description = "Configuración de seguridad de producción"
  value       = module.azure_governance.security_configuration
  sensitive   = false
}

output "prod_compliance_summary" {
  description = "Resumen de compliance para producción"
  value = {
    compliance_framework = "WAF"
    all_policies_enabled = true
    enforcement_mode     = "Default"
    security_baseline    = "Enabled"
    monitoring_level     = "Comprehensive"
  }
}

output "prod_critical_contacts" {
  description = "Contactos críticos para producción"
  value = {
    platform_team = "platform-team@pragma.com"
    security_team  = "security@pragma.com"
    finops_team   = "finops@pragma.com"
  }
  sensitive = true
}

output "prod_next_steps" {
  description = "Próximos pasos CRÍTICOS para producción"
  value = [
    "🔴 CRÍTICO: Validar todas las políticas están en modo DENY",
    "🔴 CRÍTICO: Configurar backup del Terraform State",
    "🔴 CRÍTICO: Establecer proceso de change management",
    "🔴 CRÍTICO: Configurar alertas de compliance 24/7",
    "🔴 CRÍTICO: Documentar procedimientos de emergency access",
    "🟡 IMPORTANTE: Establecer schedule de revisión semanal de políticas",
    "🟡 IMPORTANTE: Configurar dashboards de compliance en tiempo real",
    "🟡 IMPORTANTE: Capacitar equipos en nuevas políticas de prod",
    "🟢 RECOMENDADO: Implementar automation para remediation",
    "🟢 RECOMENDADO: Configurar integration con ITSM tool"
  ]
}
