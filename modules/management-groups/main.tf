variable "management_groups" {
  description = "Configuración de Management Groups con control de versiones"
  type = map(object({
    name                = string
    display_name        = string
    parent_id          = string
    version            = string
    governance_controls = list(string)
  }))
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "East US 2"
}

variable "allowed_locations" {
  description = "Ubicaciones permitidas para recursos"
  type        = list(string)
  default     = ["East US 2", "West US 2"]
}

variable "governance_principal_id" {
  description = "Principal ID para asignaciones RBAC de governance"
  type        = string
  default     = ""
}

variable "enable_policy_assignments" {
  description = "Habilitar asignaciones de políticas"
  type        = bool
  default     = true
}

variable "enable_rbac_assignments" {
  description = "Habilitar asignaciones RBAC"
  type        = bool
  default     = true
}

variable "root_management_group_id" {
  description = "ID del Management Group raíz"
  type        = string
  default     = null
}

data "azurerm_client_config" "current" {}

resource "azurerm_management_group" "level1_root" {
  name         = var.management_groups["management_root"].name
  display_name = var.management_groups["management_root"].display_name
  parent_management_group_id = var.management_groups["management_root"].parent_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_management_group" "level2_banca_global" {
  name         = var.management_groups["banca_global"].name
  display_name = var.management_groups["banca_global"].display_name
  parent_management_group_id = azurerm_management_group.level1_root.id

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [azurerm_management_group.level1_root]
}

resource "azurerm_management_group" "level3" {
  for_each = {
    platform     = var.management_groups["platform"]
    landing_zone = var.management_groups["landing_zone"]
  }

  name         = each.value.name
  display_name = each.value.display_name
  parent_management_group_id = azurerm_management_group.level2_banca_global.id

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [azurerm_management_group.level2_banca_global]
}

resource "azurerm_management_group" "level4" {
  for_each = {
    connectivity = var.management_groups["connectivity"]
    identity     = var.management_groups["identity"]
  }

  name         = each.value.name
  display_name = each.value.display_name
  parent_management_group_id = azurerm_management_group.level3["platform"].id

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [azurerm_management_group.level3]
}

resource "azurerm_management_group" "level5" {
  for_each = {
    security   = var.management_groups["security"]
    develop    = var.management_groups["develop"]
    release    = var.management_groups["release"]
    production = var.management_groups["production"]
  }

  name         = each.value.name
  display_name = each.value.display_name
  parent_management_group_id = azurerm_management_group.level3["landing_zone"].id

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [azurerm_management_group.level3]
}

resource "azurerm_management_group_policy_assignment" "global_policies" {
  for_each = var.enable_policy_assignments ? local.global_policy_assignments : {}
  
  name                 = each.key
  policy_definition_id = each.value.policy_definition_id
  management_group_id  = azurerm_management_group.level1_root.id
  display_name         = each.value.display_name
  description          = each.value.description
  location             = var.location

  dynamic "parameters" {
    for_each = each.value.parameters != null ? [each.value.parameters] : []
    content {
      content = jsonencode(parameters.value)
    }
  }

  dynamic "non_compliance_message" {
    for_each = each.value.non_compliance_message != null ? [each.value.non_compliance_message] : []
    content {
      content = non_compliance_message.value
    }
  }

  depends_on = [azurerm_management_group.level1_root]
}

resource "azurerm_role_assignment" "mg_governance" {
  for_each = var.enable_rbac_assignments ? local.management_group_rbac : {}
  
  scope                = each.value.scope
  role_definition_name = each.value.role_definition_name
  principal_id         = each.value.principal_id
  principal_type       = each.value.principal_type

  depends_on = [
    azurerm_management_group.level1_root,
    azurerm_management_group.level2_banca_global,
    azurerm_management_group.level3,
    azurerm_management_group.level4,
    azurerm_management_group.level5
  ]
}

locals {
  management_group_versions = {
    management_root = var.management_groups["management_root"].version
    banca_global   = var.management_groups["banca_global"].version
    platform       = var.management_groups["platform"].version
    landing_zone   = var.management_groups["landing_zone"].version
    connectivity   = var.management_groups["connectivity"].version
    identity       = var.management_groups["identity"].version
    security       = var.management_groups["security"].version
    develop        = var.management_groups["develop"].version
    release        = var.management_groups["release"].version
    production     = var.management_groups["production"].version
  }

  governance_controls_mapping = {
    for mg_key, mg_value in var.management_groups : mg_key => {
      version = mg_value.version
      controls = mg_value.governance_controls
      last_updated = timestamp()
      change_history = {
        created_by = "terraform"
        created_at = timestamp()
        version_control = "git"
      }
    }
  }

  global_policy_assignments = {
    allowed_locations = {
      policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
      display_name = "Banca Global - Ubicaciones Permitidas"
      description = "Política que restringe las ubicaciones donde se pueden desplegar recursos en Banca Global SAS."
      parameters = {
        listOfAllowedLocations = {
          value = var.allowed_locations
        }
      }
      non_compliance_message = "Los recursos deben desplegarse únicamente en ubicaciones aprobadas por Banca Global SAS."
    }

    require_tag_environment = {
      policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b590-94f262ecfa99"
      display_name = "Banca Global - Tag Ambiente Requerido"
      description = "Requiere la etiqueta Environment en todos los recursos para seguimiento y governance."
      parameters = {
        tagName = {
          value = "Environment"
        }
      }
      non_compliance_message = "Todos los recursos deben tener la etiqueta Environment para clasificación adecuada."
    }

    require_tag_cost_center = {
      policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b590-94f262ecfa99"
      display_name = "Banca Global - Centro de Costos Requerido"
      description = "Requiere la etiqueta CostCenter para control financiero y FinOps."
      parameters = {
        tagName = {
          value = "CostCenter"
        }
      }
      non_compliance_message = "Todos los recursos deben incluir un centro de costos para seguimiento financiero."
    }

    banking_compliance_baseline = {
      policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/06a78e20-9358-41c9-923c-fb736d382a4d"
      display_name = "Banca Global - Línea Base de Cumplimiento Bancario"
      description = "Establece la línea base de seguridad y cumplimiento requerida para el sector bancario."
      parameters = null
      non_compliance_message = "Los recursos deben cumplir con los estándares de seguridad bancaria establecidos."
    }
  }

  management_group_rbac = var.governance_principal_id != "" ? {
    mg_governance_reader = {
      scope                = azurerm_management_group.level1_root.id
      role_definition_name = "Management Group Reader"
      principal_id         = var.governance_principal_id
      principal_type       = "ServicePrincipal"
    }

    mg_policy_contributor = {
      scope                = azurerm_management_group.level1_root.id
      role_definition_name = "Resource Policy Contributor"
      principal_id         = var.governance_principal_id
      principal_type       = "ServicePrincipal"
    }

    mg_security_admin = {
      scope                = azurerm_management_group.level5["security"].id
      role_definition_name = "Security Admin"
      principal_id         = var.governance_principal_id
      principal_type       = "ServicePrincipal"
    }
  } : {}
}

output "management_groups" {
  description = "Management Groups creados con información de versión"
  value = {
    level1 = {
      management_root = {
        id = azurerm_management_group.level1_root.id
        name = azurerm_management_group.level1_root.name
        display_name = azurerm_management_group.level1_root.display_name
        version = var.management_groups["management_root"].version
        governance_controls = var.management_groups["management_root"].governance_controls
      }
    }
    level2 = {
      banca_global = {
        id = azurerm_management_group.level2_banca_global.id
        name = azurerm_management_group.level2_banca_global.name
        display_name = azurerm_management_group.level2_banca_global.display_name
        version = var.management_groups["banca_global"].version
        governance_controls = var.management_groups["banca_global"].governance_controls
      }
    }
    level3 = {
      for key, mg in azurerm_management_group.level3 : key => {
        id = mg.id
        name = mg.name
        display_name = mg.display_name
        version = var.management_groups[key].version
        governance_controls = var.management_groups[key].governance_controls
      }
    }
    level4 = {
      for key, mg in azurerm_management_group.level4 : key => {
        id = mg.id
        name = mg.name
        display_name = mg.display_name
        version = var.management_groups[key].version
        governance_controls = var.management_groups[key].governance_controls
      }
    }
    level5 = {
      for key, mg in azurerm_management_group.level5 : key => {
        id = mg.id
        name = mg.name
        display_name = mg.display_name
        version = var.management_groups[key].version
        governance_controls = var.management_groups[key].governance_controls
      }
    }
  }
}

output "management_group_hierarchy" {
  description = "Jerarquía completa de Banca Global SAS"
  value = {
    organization = "Banca Global SAS"
    hierarchy_structure = {
      "Nivel 1 - Management Root Group" = azurerm_management_group.level1_root.display_name
      "Nivel 2 - Banca Global SAS" = azurerm_management_group.level2_banca_global.display_name
      "Nivel 3 - Platform y Landing Zone" = [for mg in azurerm_management_group.level3 : mg.display_name]
      "Nivel 4 - Connectivity e Identity" = [for mg in azurerm_management_group.level4 : mg.display_name]
      "Nivel 5 - Security, Develop, Release, Producción" = [for mg in azurerm_management_group.level5 : mg.display_name]
    }
    version_control = local.management_group_versions
    governance_summary = local.governance_controls_mapping
  }
}

output "policy_assignments_status" {
  description = "Estado de las asignaciones de políticas globales"
  value = var.enable_policy_assignments ? {
    total_policies_assigned = length(local.global_policy_assignments)
    applied_at_level = "Management Root Group"
    policy_scope = azurerm_management_group.level1_root.id
    policies_list = keys(local.global_policy_assignments)
  } : null
}
