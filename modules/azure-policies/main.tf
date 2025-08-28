# ===============================================
# AZURE POLICIES MODULE - POLICY AS CODE
# ===============================================
# Módulo reutilizable para implementar Azure Policies
# siguiendo principios de Policy as Code y governance

# ===============================================
# VARIABLES DEL MÓDULO
# ===============================================

variable "management_groups" {
  description = "Management Groups donde aplicar las políticas"
  type        = any
}

variable "policy_assignments_mapping" {
  description = "Mapeo de asignaciones de políticas por Management Group"
  type        = map(list(string))
  default     = {}
}

variable "enable_security_policies" {
  description = "Habilitar políticas de seguridad"
  type        = bool
  default     = true
}

variable "enable_cost_policies" {
  description = "Habilitar políticas de gestión de costos (FinOps)"
  type        = bool
  default     = true
}

variable "enable_compliance_policies" {
  description = "Habilitar políticas de cumplimiento"
  type        = bool
  default     = true
}

variable "cost_center" {
  description = "Centro de costo para FinOps"
  type        = string
  default     = "IT-GOVERNANCE"
}

variable "business_unit" {
  description = "Unidad de negocio"
  type        = string
  default     = "IT"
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

# Obtener políticas built-in de Azure
data "azurerm_policy_definition" "builtin_policies" {
  for_each = local.builtin_policies_to_use

  display_name = each.value.display_name
}

# ===============================================
# LOCALS PARA CONFIGURACIÓN DE POLÍTICAS
# ===============================================

locals {
  # Tags obligatorios para governance
  governance_tags = merge(var.default_tags, {
    "ResourceType" = "AzurePolicy"
    "PolicyType"   = "Governance"
  })

  # Políticas built-in de Azure que vamos a usar
  builtin_policies_to_use = {
    # Políticas de Seguridad
    require_https_storage = {
      display_name = "Secure transfer to storage accounts should be enabled"
      category     = "security"
    }
    
    require_encryption_at_rest = {
      display_name = "Virtual machines should encrypt temp disks, caches, and data flows between Compute and Storage resources"
      category     = "security"
    }
    
    disable_public_access_storage = {
      display_name = "Storage accounts should restrict network access"
      category     = "security"
    }

    # Políticas de Costos (FinOps)
    allowed_vm_sizes = {
      display_name = "Allowed virtual machine size SKUs"
      category     = "cost"
    }
    
    require_tags = {
      display_name = "Require a tag and its value on resources"
      category     = "governance"
    }

    # Políticas de Cumplimiento
    audit_diagnostic_settings = {
      display_name = "Audit diagnostic setting"
      category     = "compliance"
    }
  }

  # Definiciones de políticas personalizadas
  custom_policy_definitions = {
    # Política personalizada para nomenclatura CAF
    caf_naming_convention = {
      name         = "pragma-pol-caf-naming"
      display_name = "PRAGMA - Enforce CAF Naming Convention"
      description  = "Esta política enforza convenciones de nomenclatura según Cloud Adoption Framework"
      mode         = "All"
      policy_type  = "Custom"
      
      policy_rule = jsonencode({
        if = {
          allOf = [
            {
              field  = "type"
              equals = "Microsoft.Resources/resourceGroups"
            },
            {
              not = {
                field = "name"
                like  = "pragma-rg-*"
              }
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

    # Política para etiquetado obligatorio (FinOps)
    finops_required_tags = {
      name         = "pragma-pol-finops-tags"
      display_name = "PRAGMA - Require FinOps Tags"
      description  = "Esta política requiere tags específicos para gestión financiera (FinOps)"
      mode         = "Indexed"
      policy_type  = "Custom"
      
      policy_rule = jsonencode({
        if = {
          anyOf = [
            {
              field   = "tags['CostCenter']"
              exists  = "false"
            },
            {
              field   = "tags['BusinessUnit']"
              exists  = "false"
            },
            {
              field   = "tags['Environment']"
              exists  = "false"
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

    # Política de control de costos por región
    cost_control_regions = {
      name         = "pragma-pol-allowed-regions"
      display_name = "PRAGMA - Allowed Regions for Cost Control"
      description  = "Limita despliegue a regiones específicas para control de costos"
      mode         = "Indexed"
      policy_type  = "Custom"
      
      policy_rule = jsonencode({
        if = {
          not = {
            field = "location"
            in    = ["eastus2", "westus2", "centralus"]
          }
        }
        then = {
          effect = "deny"
        }
      })
      
      parameters = jsonencode({
        allowedLocations = {
          type = "Array"
          defaultValue = ["eastus2", "westus2", "centralus"]
        }
      })
    }
  }

  # Iniciativas (Policy Sets) personalizadas
  custom_initiatives = {
    security_baseline = {
      name         = "pragma-init-security-baseline"
      display_name = "PRAGMA - Security Baseline Initiative"
      description  = "Iniciativa de línea base de seguridad siguiendo Well-Architected Framework"
      category     = "Security"
      
      policy_definitions = [
        {
          policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"  # Secure transfer to storage accounts
          parameters = jsonencode({})
        },
        {
          policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0961003e-5a0a-4549-abde-af6a37f2724d"  # Virtual machines should encrypt temp disks
          parameters = jsonencode({})
        }
      ]
    }
    
    finops_governance = {
      name         = "pragma-init-finops"
      display_name = "PRAGMA - FinOps Governance Initiative"
      description  = "Iniciativa para gestión financiera y optimización de costos"
      category     = "Cost Management"
      
      policy_definitions = [
        {
          policy_definition_id = azurerm_policy_definition.custom["finops_required_tags"].id
          parameters = jsonencode({})
        },
        {
          policy_definition_id = azurerm_policy_definition.custom["cost_control_regions"].id
          parameters = jsonencode({})
        }
      ]
    }
  }
}

# ===============================================
# POLICY DEFINITIONS PERSONALIZADAS
# ===============================================

resource "azurerm_policy_definition" "custom" {
  for_each = var.enable_security_policies || var.enable_cost_policies ? local.custom_policy_definitions : {}

  name         = each.value.name
  policy_type  = each.value.policy_type
  mode         = each.value.mode
  display_name = each.value.display_name
  description  = each.value.description

  policy_rule = each.value.policy_rule
  parameters  = each.value.parameters

  metadata = jsonencode({
    category = "PRAGMA Governance"
    version  = "1.0.0"
    source   = "Terraform"
  })
}

# ===============================================
# POLICY SET DEFINITIONS (INITIATIVES)
# ===============================================

resource "azurerm_policy_set_definition" "custom_initiatives" {
  for_each = var.enable_security_policies || var.enable_cost_policies ? local.custom_initiatives : {}

  name         = each.value.name
  policy_type  = "Custom"
  display_name = each.value.display_name
  description  = each.value.description

  dynamic "policy_definition_reference" {
    for_each = each.value.policy_definitions
    content {
      policy_definition_id = policy_definition_reference.value.policy_definition_id
      parameter_values     = policy_definition_reference.value.parameters
    }
  }

  metadata = jsonencode({
    category = each.value.category
    version  = "1.0.0"
    source   = "Terraform"
  })

  depends_on = [
    azurerm_policy_definition.custom
  ]
}

# ===============================================
# POLICY ASSIGNMENTS - ROOT MANAGEMENT GROUP
# ===============================================

# Asignación de iniciativa de seguridad en Root MG
resource "azurerm_management_group_policy_assignment" "security_baseline_root" {
  count = var.enable_security_policies ? 1 : 0

  name                 = "assign-security-baseline"
  display_name         = "PRAGMA - Security Baseline Assignment"
  description          = "Asignación de políticas de seguridad en Management Group raíz"
  management_group_id  = var.management_groups["root"].id
  policy_definition_id = azurerm_policy_set_definition.custom_initiatives["security_baseline"].id

  parameters = jsonencode({
    effect = {
      value = "audit"  # Modo audit para comenzar, cambiar a "deny" después de testing
    }
  })

  # Configuración de identidad para remediation
  identity {
    type = "SystemAssigned"
  }

  location = "East US 2"

  depends_on = [
    azurerm_policy_set_definition.custom_initiatives
  ]
}

# Asignación de iniciativa FinOps en Root MG
resource "azurerm_management_group_policy_assignment" "finops_root" {
  count = var.enable_cost_policies ? 1 : 0

  name                 = "assign-finops-governance"
  display_name         = "PRAGMA - FinOps Governance Assignment"
  description          = "Asignación de políticas de gestión financiera"
  management_group_id  = var.management_groups["root"].id
  policy_definition_id = azurerm_policy_set_definition.custom_initiatives["finops_governance"].id

  parameters = jsonencode({
    effect = {
      value = "audit"
    }
  })

  identity {
    type = "SystemAssigned"
  }

  location = "East US 2"

  depends_on = [
    azurerm_policy_set_definition.custom_initiatives
  ]
}

# ===============================================
# POLICY ASSIGNMENTS - PLATFORM MANAGEMENT GROUPS
# ===============================================

# Política de nomenclatura CAF para Platform MGs
resource "azurerm_management_group_policy_assignment" "caf_naming_platform" {
  count = var.enable_security_policies && length(var.management_groups) > 0 ? 1 : 0

  name                 = "assign-caf-naming"
  display_name         = "PRAGMA - CAF Naming Convention"
  description          = "Enforce Cloud Adoption Framework naming conventions"
  management_group_id  = var.management_groups["platform"].id
  policy_definition_id = azurerm_policy_definition.custom["caf_naming_convention"].id

  parameters = jsonencode({
    effect = {
      value = "audit"
    }
  })

  depends_on = [
    azurerm_policy_definition.custom
  ]
}

# ===============================================
# POLICY ASSIGNMENTS - LANDING ZONES
# ===============================================

# Tags obligatorios para Landing Zones
resource "azurerm_management_group_policy_assignment" "required_tags_lz" {
  count = var.enable_cost_policies && length(var.management_groups) > 0 ? 1 : 0

  name                 = "assign-required-tags"
  display_name         = "PRAGMA - Required Tags for Landing Zones"
  description          = "Enforce required tags for cost management in Landing Zones"
  management_group_id  = var.management_groups["landing_zones"].id
  policy_definition_id = azurerm_policy_definition.custom["finops_required_tags"].id

  parameters = jsonencode({
    effect = {
      value = "audit"
    }
  })

  depends_on = [
    azurerm_policy_definition.custom
  ]
}

# ===============================================
# EXEMPTIONS PARA CASOS ESPECIALES
# ===============================================

# Ejemplo de exención para recursos críticos de sistema
resource "azurerm_management_group_policy_exemption" "system_critical_exemption" {
  count = var.enable_security_policies ? 1 : 0

  name                 = "system-critical-exemption"
  management_group_id  = var.management_groups["platform"].id
  policy_assignment_id = azurerm_management_group_policy_assignment.security_baseline_root[0].id
  exemption_category   = "Waiver"
  display_name         = "System Critical Resources Exemption"
  description          = "Exención temporal para recursos críticos del sistema"

  # Fecha de expiración (ejemplo: 6 meses)
  expires_on = timeadd(timestamp(), "4380h")  # 6 meses en horas
}

# ===============================================
# MONITORING Y COMPLIANCE
# ===============================================

# Crear alertas para compliance de políticas (ejemplo con Logic App webhook)
resource "azurerm_monitor_action_group" "policy_compliance" {
  count = var.enable_security_policies ? 1 : 0

  name                = "ag-policy-compliance"
  resource_group_name = "rg-mgmt-groups-monitoring"  # Debe existir
  short_name          = "polcomp"
  location            = "global"

  email_receiver {
    name          = "governance-team"
    email_address = "governance@pragma.com"
  }

  tags = local.governance_tags
}

# ===============================================
# OUTPUTS DEL MÓDULO
# ===============================================

output "policy_definitions" {
  description = "Policy definitions personalizadas creadas"
  value = {
    custom_policies = azurerm_policy_definition.custom
    initiatives     = azurerm_policy_set_definition.custom_initiatives
  }
}

output "policy_assignments" {
  description = "Policy assignments creadas"
  value = {
    security_baseline = var.enable_security_policies ? azurerm_management_group_policy_assignment.security_baseline_root : []
    finops_governance = var.enable_cost_policies ? azurerm_management_group_policy_assignment.finops_root : []
    caf_naming       = var.enable_security_policies ? azurerm_management_group_policy_assignment.caf_naming_platform : []
    required_tags    = var.enable_cost_policies ? azurerm_management_group_policy_assignment.required_tags_lz : []
  }
}

output "policy_summary" {
  description = "Resumen de políticas implementadas"
  value = {
    total_custom_policies = length(azurerm_policy_definition.custom)
    total_initiatives     = length(azurerm_policy_set_definition.custom_initiatives)
    security_enabled      = var.enable_security_policies
    cost_policies_enabled = var.enable_cost_policies
    compliance_enabled    = var.enable_compliance_policies
  }
}
