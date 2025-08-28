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
    organization = "Banca Global SAS"
  } : null
}

output "management_groups_by_level" {
  description = "Management Groups organizados por nivel para facilitar referencias"
  value = {
    level1 = {
      management_root = azurerm_management_group.level1_root
    }
    level2 = {
      banca_global = azurerm_management_group.level2_banca_global
    }
    level3 = azurerm_management_group.level3
    level4 = azurerm_management_group.level4
    level5 = azurerm_management_group.level5
  }
}

output "governance_controls_summary" {
  description = "Resumen de controles de governance por Management Group"
  value = {
    version_control_enabled = true
    total_management_groups = 10
    controls_by_level = {
      level1 = {
        management_root = var.management_groups["management_root"].governance_controls
      }
      level2 = {
        banca_global = var.management_groups["banca_global"].governance_controls  
      }
      level3 = {
        platform = var.management_groups["platform"].governance_controls
        landing_zone = var.management_groups["landing_zone"].governance_controls
      }
      level4 = {
        connectivity = var.management_groups["connectivity"].governance_controls
        identity = var.management_groups["identity"].governance_controls
      }
      level5 = {
        security = var.management_groups["security"].governance_controls
        develop = var.management_groups["develop"].governance_controls
        release = var.management_groups["release"].governance_controls
        production = var.management_groups["production"].governance_controls
      }
    }
    last_updated = timestamp()
  }
}
