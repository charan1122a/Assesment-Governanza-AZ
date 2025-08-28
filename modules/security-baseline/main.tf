# ===============================================
# SECURITY BASELINE MODULE
# ===============================================
# Módulo para implementar línea base de seguridad
# siguiendo Well-Architected Framework y mejores prácticas

# ===============================================
# VARIABLES DEL MÓDULO
# ===============================================

variable "management_groups" {
  description = "Management Groups para aplicar configuración de seguridad"
  type        = any
}

variable "enable_defender_for_cloud" {
  description = "Habilitar Microsoft Defender for Cloud"
  type        = bool
  default     = true
}

variable "enable_sentinel" {
  description = "Habilitar Microsoft Sentinel"
  type        = bool
  default     = false
}

variable "enable_key_vault_policies" {
  description = "Habilitar políticas específicas de Key Vault"
  type        = bool
  default     = true
}

variable "compliance_framework" {
  description = "Framework de cumplimiento (WAF, CIS, NIST, etc.)"
  type        = string
  default     = "WAF"
}

variable "default_tags" {
  description = "Tags por defecto"
  type        = map(string)
  default     = {}
}

# ===============================================
# DATA SOURCES
# ===============================================

data "azurerm_client_config" "current" {}

# Obtener suscripciones disponibles
data "azurerm_subscriptions" "available" {}

# ===============================================
# LOCALS PARA CONFIGURACIÓN
# ===============================================

locals {
  # Tags específicos para seguridad
  security_tags = merge(var.default_tags, {
    "SecurityBaseline" = "Enabled"
    "ComplianceFramework" = var.compliance_framework
    "DefenderEnabled" = var.enable_defender_for_cloud
    "ResourceType" = "SecurityBaseline"
  })

  # Configuraciones de seguridad por tipo de compliance
  compliance_configs = {
    WAF = {
      description = "Well-Architected Framework Security Baseline"
      security_contacts = ["security@pragma.com"]
      auto_provisioning = true
      vulnerability_assessment = true
    }
    CIS = {
      description = "CIS Controls Security Baseline"
      security_contacts = ["cis-security@pragma.com"]
      auto_provisioning = true
      vulnerability_assessment = true
    }
    NIST = {
      description = "NIST Cybersecurity Framework Baseline"
      security_contacts = ["nist-compliance@pragma.com"]
      auto_provisioning = true
      vulnerability_assessment = true
    }
  }

  # Configuración específica basada en el framework seleccionado
  current_compliance_config = local.compliance_configs[var.compliance_framework]

  # Definiciones de políticas de seguridad específicas
  security_policy_definitions = {
    # Política para requerir HTTPS en Storage Accounts
    require_https_storage = {
      name         = "pragma-sec-require-https-storage"
      display_name = "PRAGMA - Require HTTPS for Storage Accounts"
      description  = "Esta política requiere que todas las Storage Accounts usen HTTPS"
      mode         = "Indexed"
      policy_type  = "Custom"
      
      policy_rule = jsonencode({
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.Storage/storageAccounts"
            },
            {
              field = "Microsoft.Storage/storageAccounts/supportsHttpsTrafficOnly"
              equals = "false"
            }
          ]
        }
        then = {
          effect = "deny"
        }
      })
      
      parameters = jsonencode({
        effect = {
          type = "String"
          defaultValue = "deny"
          allowedValues = ["audit", "deny", "disabled"]
        }
      })
    }

    # Política para requerir encripción en tránsito
    require_encryption_in_transit = {
      name         = "pragma-sec-encryption-transit"
      display_name = "PRAGMA - Require Encryption in Transit"
      description  = "Requiere encripción en tránsito para servicios críticos"
      mode         = "Indexed"
      policy_type  = "Custom"
      
      policy_rule = jsonencode({
        if = {
          anyOf = [
            {
              allOf = [
                {
                  field = "type"
                  equals = "Microsoft.Sql/servers"
                },
                {
                  field = "Microsoft.Sql/servers/minimalTlsVersion"
                  notEquals = "1.2"
                }
              ]
            },
            {
              allOf = [
                {
                  field = "type"
                  equals = "Microsoft.Web/sites"
                },
                {
                  field = "Microsoft.Web/sites/httpsOnly"
                  equals = "false"
                }
              ]
            }
          ]
        }
        then = {
          effect = "deny"
        }
      })
      
      parameters = jsonencode({})
    }

    # Política para Key Vault security
    key_vault_security = {
      name         = "pragma-sec-keyvault-baseline"
      display_name = "PRAGMA - Key Vault Security Baseline"
      description  = "Implementa configuraciones de seguridad para Key Vault"
      mode         = "Indexed"
      policy_type  = "Custom"
      
      policy_rule = jsonencode({
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.KeyVault/vaults"
            },
            {
              anyOf = [
                {
                  field = "Microsoft.KeyVault/vaults/enableSoftDelete"
                  equals = "false"
                },
                {
                  field = "Microsoft.KeyVault/vaults/enablePurgeProtection"
                  equals = "false"
                }
              ]
            }
          ]
        }
        then = {
          effect = "deny"
        }
      })
      
      parameters = jsonencode({})
    }
  }

  # Iniciativa de seguridad comprehensive
  security_initiative = {
    name         = "pragma-init-security-comprehensive"
    display_name = "PRAGMA - Comprehensive Security Initiative"
    description  = "Iniciativa comprehensiva de seguridad basada en ${var.compliance_framework}"
    category     = "Security"
  }
}

# ===============================================
# RESOURCE GROUP PARA RECURSOS DE SEGURIDAD
# ===============================================

resource "azurerm_resource_group" "security_baseline" {
  name     = "rg-security-baseline"
  location = "East US 2"

  tags = merge(local.security_tags, {
    "Purpose" = "SecurityBaseline"
  })
}

# ===============================================
# LOG ANALYTICS WORKSPACE PARA SECURITY
# ===============================================

resource "azurerm_log_analytics_workspace" "security" {
  name                = "law-security-baseline"
  location            = azurerm_resource_group.security_baseline.location
  resource_group_name = azurerm_resource_group.security_baseline.name
  sku                 = "PerGB2018"
  retention_in_days   = 90  # Retención extendida para logs de seguridad

  tags = merge(local.security_tags, {
    "Purpose" = "SecurityLogging"
  })
}

# ===============================================
# MICROSOFT DEFENDER FOR CLOUD CONFIGURATION
# ===============================================

# Configuración de Security Center (Defender for Cloud)
resource "azurerm_security_center_workspace" "main" {
  count = var.enable_defender_for_cloud ? 1 : 0

  scope        = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  workspace_id = azurerm_log_analytics_workspace.security.id
}

# Auto-provisioning de agente de monitoreo
resource "azurerm_security_center_auto_provisioning" "main" {
  count = var.enable_defender_for_cloud ? 1 : 0

  auto_provision = "On"
}

# Configuración de contactos de seguridad
resource "azurerm_security_center_contact" "main" {
  count = var.enable_defender_for_cloud ? 1 : 0

  name                = "default1"
  email               = local.current_compliance_config.security_contacts[0]
  phone               = "+1-555-0123"  # Actualizar con número real
  alert_notifications = true
  alerts_to_admins    = true
}

# Configuración de Defender plans
resource "azurerm_security_center_subscription_pricing" "vm" {
  count = var.enable_defender_for_cloud ? 1 : 0

  tier          = "Standard"
  resource_type = "VirtualMachines"

  extension {
    name = "MdeDesignatedSubscription"
    additional_extension_properties = {
      "EnableMdeDesignatedSubscription" = "true"
    }
  }
}

resource "azurerm_security_center_subscription_pricing" "storage" {
  count = var.enable_defender_for_cloud ? 1 : 0

  tier          = "Standard"
  resource_type = "StorageAccounts"
  subplan       = "DefenderForStorageV2"
}

resource "azurerm_security_center_subscription_pricing" "sql" {
  count = var.enable_defender_for_cloud ? 1 : 0

  tier          = "Standard"
  resource_type = "SqlServers"
}

resource "azurerm_security_center_subscription_pricing" "containers" {
  count = var.enable_defender_for_cloud ? 1 : 0

  tier          = "Standard"
  resource_type = "Containers"
}

# ===============================================
# MICROSOFT SENTINEL (SIEM)
# ===============================================

resource "azurerm_sentinel_log_analytics_workspace_onboarding" "main" {
  count = var.enable_sentinel ? 1 : 0

  workspace_id                 = azurerm_log_analytics_workspace.security.id
  customer_managed_key_enabled = false
}

# Connector para Azure Activity Logs
resource "azurerm_sentinel_data_connector_azure_active_directory" "main" {
  count = var.enable_sentinel ? 1 : 0

  name                       = "azure-ad-connector"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.security.id
}

# Regla de detección básica
resource "azurerm_sentinel_alert_rule_scheduled" "failed_logins" {
  count = var.enable_sentinel ? 1 : 0

  name                       = "Multiple Failed Login Attempts"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.security.id
  display_name              = "Multiple Failed Login Attempts"
  description               = "Detecta múltiples intentos de login fallidos"
  severity                  = "Medium"
  enabled                   = true

  query_frequency = "PT1H"
  query_period    = "PT1H"
  trigger_operator = "GreaterThan"
  trigger_threshold = 5

  query = <<QUERY
SigninLogs
| where ResultType != "0"
| summarize FailedAttempts = count() by UserPrincipalName, bin(TimeGenerated, 1h)
| where FailedAttempts > 5
QUERY

  depends_on = [
    azurerm_sentinel_log_analytics_workspace_onboarding.main
  ]
}

# ===============================================
# CUSTOM POLICY DEFINITIONS PARA SEGURIDAD
# ===============================================

resource "azurerm_policy_definition" "security_baseline" {
  for_each = var.enable_key_vault_policies ? local.security_policy_definitions : {}

  name         = each.value.name
  policy_type  = each.value.policy_type
  mode         = each.value.mode
  display_name = each.value.display_name
  description  = each.value.description

  policy_rule = each.value.policy_rule
  parameters  = each.value.parameters

  metadata = jsonencode({
    category = "PRAGMA Security"
    version  = "1.0.0"
    compliance_framework = var.compliance_framework
  })
}

# ===============================================
# SECURITY INITIATIVE (POLICY SET)
# ===============================================

resource "azurerm_policy_set_definition" "security_baseline" {
  count = var.enable_key_vault_policies ? 1 : 0

  name         = local.security_initiative.name
  policy_type  = "Custom"
  display_name = local.security_initiative.display_name
  description  = local.security_initiative.description

  # Referencias a políticas personalizadas
  dynamic "policy_definition_reference" {
    for_each = azurerm_policy_definition.security_baseline
    content {
      policy_definition_id = policy_definition_reference.value.id
      parameter_values     = jsonencode({})
    }
  }

  # Referencias a políticas built-in relevantes
  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"  # Secure transfer to storage accounts
    parameter_values     = jsonencode({})
  }

  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0961003e-5a0a-4549-abde-af6a37f2724d"  # VM disk encryption
    parameter_values     = jsonencode({})
  }

  metadata = jsonencode({
    category = local.security_initiative.category
    version  = "1.0.0"
    compliance_framework = var.compliance_framework
  })

  depends_on = [
    azurerm_policy_definition.security_baseline
  ]
}

# ===============================================
# POLICY ASSIGNMENT DE SECURITY BASELINE
# ===============================================

resource "azurerm_management_group_policy_assignment" "security_baseline" {
  count = var.enable_key_vault_policies && length(var.management_groups) > 0 ? 1 : 0

  name                 = "assign-security-baseline"
  display_name         = "PRAGMA - Security Baseline Assignment"
  description          = "Asignación de línea base de seguridad en Management Groups"
  management_group_id  = var.management_groups["root"].id
  policy_definition_id = azurerm_policy_set_definition.security_baseline[0].id

  parameters = jsonencode({
    effect = {
      value = "audit"  # Comenzar en modo audit
    }
  })

  # Identidad para remediation tasks
  identity {
    type = "SystemAssigned"
  }

  location = "East US 2"

  depends_on = [
    azurerm_policy_set_definition.security_baseline
  ]
}

# ===============================================
# REMEDIATION TASKS
# ===============================================

# Remediation task para políticas de seguridad
resource "azurerm_policy_remediation" "security_baseline" {
  count = var.enable_key_vault_policies && length(var.management_groups) > 0 ? 1 : 0

  name                 = "remediate-security-baseline"
  scope                = var.management_groups["root"].id
  policy_assignment_id = azurerm_management_group_policy_assignment.security_baseline[0].id

  # Configuración de remediation
  resource_discovery_mode = "ReEvaluateCompliance"
  location_filters        = ["East US 2", "West US 2"]

  depends_on = [
    azurerm_management_group_policy_assignment.security_baseline
  ]
}

# ===============================================
# MONITORING Y ALERTAS DE SEGURIDAD
# ===============================================

# Action Group para alertas de seguridad
resource "azurerm_monitor_action_group" "security_alerts" {
  name                = "ag-security-alerts"
  resource_group_name = azurerm_resource_group.security_baseline.name
  short_name          = "secalert"
  location            = "global"

  email_receiver {
    name          = "security-team"
    email_address = local.current_compliance_config.security_contacts[0]
  }

  webhook_receiver {
    name        = "security-webhook"
    service_uri = "https://pragma.webhook.office.com/webhookb2/..."  # Placeholder
  }

  tags = local.security_tags
}

# Alerta para compliance de políticas de seguridad
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "security_policy_violations" {
  name                = "security-policy-violations"
  resource_group_name = azurerm_resource_group.security_baseline.name
  location            = azurerm_resource_group.security_baseline.location

  evaluation_frequency = "PT15M"
  window_duration      = "PT15M"
  scopes              = [azurerm_log_analytics_workspace.security.id]
  severity            = 2
  description         = "Alerta cuando se detectan violaciones de políticas de seguridad"

  criteria {
    query                   = <<-QUERY
      AzureActivity
      | where CategoryValue == "Policy"
      | where ActivityStatusValue == "Failed"
      | where OperationNameValue contains "Microsoft.Authorization/policies"
      | summarize count() by bin(TimeGenerated, 15m)
      | where count_ > 0
    QUERY
    time_aggregation_method = "Count"
    threshold               = 0
    operator                = "GreaterThan"
  }

  action {
    action_groups = [azurerm_monitor_action_group.security_alerts.id]
  }

  tags = local.security_tags
}

# ===============================================
# OUTPUTS DEL MÓDULO
# ===============================================

output "security_configuration" {
  description = "Configuración de seguridad implementada"
  value = {
    resource_group_id           = azurerm_resource_group.security_baseline.id
    log_analytics_workspace_id  = azurerm_log_analytics_workspace.security.id
    defender_enabled           = var.enable_defender_for_cloud
    sentinel_enabled           = var.enable_sentinel
    compliance_framework       = var.compliance_framework
    security_policies_count    = length(azurerm_policy_definition.security_baseline)
  }
}

output "security_workspace" {
  description = "Información del workspace de seguridad"
  value = {
    workspace_id   = azurerm_log_analytics_workspace.security.workspace_id
    workspace_name = azurerm_log_analytics_workspace.security.name
    location       = azurerm_log_analytics_workspace.security.location
  }
}

output "policy_assignments" {
  description = "Asignaciones de políticas de seguridad"
  value = var.enable_key_vault_policies && length(var.management_groups) > 0 ? {
    security_baseline_assignment = azurerm_management_group_policy_assignment.security_baseline[0]
    remediation_task            = azurerm_policy_remediation.security_baseline[0]
  } : {}
}

output "monitoring_configuration" {
  description = "Configuración de monitoreo de seguridad"
  value = {
    action_group_id = azurerm_monitor_action_group.security_alerts.id
    alert_rule_id   = azurerm_monitor_scheduled_query_rules_alert_v2.security_policy_violations.id
    security_contacts = local.current_compliance_config.security_contacts
  }
}
