# ===============================================
# OUTPUTS - INFORMACIÓN DE DESPLIEGUE
# ===============================================
# Outputs para facilitar la integración con otros módulos
# y proporcionar información útil post-despliegue

# ===============================================
# INFORMACIÓN ORGANIZACIONAL
# ===============================================

output "organization_info" {
  description = "Información de la organización y configuración"
  value = {
    name            = local.organization.name
    environment     = local.organization.environment
    tenant_id       = local.organization.tenant_id
    subscription_id = local.organization.subscription
    primary_region  = local.organization.region
  }
}

output "naming_convention" {
  description = "Convenciones de nomenclatura aplicadas"
  value = {
    prefix   = local.naming_convention.prefix
    patterns = local.naming_convention.patterns
  }
}

# ===============================================
# MANAGEMENT GROUPS INFORMACIÓN
# ===============================================

output "management_groups" {
  description = "Management Groups creados con su jerarquía para Banca Global SAS"
  value = {
    hierarchy = local.management_groups_hierarchy
    created   = var.enable_management_groups ? module.management_groups.management_groups : {}
    policy_assignments = var.enable_management_groups ? module.management_groups.policy_assignments_status : null
    version_control = var.enable_management_groups ? module.management_groups.management_group_hierarchy.version_control : {}
  }
}

output "management_groups_ids" {
  description = "IDs de los Management Groups para referencia"
  value = var.enable_management_groups ? {
    for key, mg in module.management_groups.management_groups : key => mg.id
  } : {}
}

output "management_groups_structure" {
  description = "Estructura jerárquica de Management Groups (para documentación)"
  value = var.enable_management_groups ? {
    level_1_root = {
      name = format(local.naming_convention.patterns.management_group, "root")
      children = {
        level_2_platform = {
          name = format(local.naming_convention.patterns.management_group, "platform")
          children = {
            level_3_platform_prod    = format(local.naming_convention.patterns.management_group, "platform-prod")
            level_3_platform_nonprod = format(local.naming_convention.patterns.management_group, "platform-nonprod")
          }
        }
        level_2_landing_zones = {
          name = format(local.naming_convention.patterns.management_group, "landingzones")
          children = {
            level_3_corp = {
              name = format(local.naming_convention.patterns.management_group, "corp")
              children = {
                level_4_corp_prod = format(local.naming_convention.patterns.management_group, "corp-prod")
                level_4_corp_dev  = format(local.naming_convention.patterns.management_group, "corp-dev")
              }
            }
            level_3_online = {
              name = format(local.naming_convention.patterns.management_group, "online")
              children = {
                level_4_online_prod = format(local.naming_convention.patterns.management_group, "online-prod")
                level_4_online_dev  = format(local.naming_convention.patterns.management_group, "online-dev")
              }
            }
          }
        }
      }
    }
  } : null
}

# ===============================================
# AZURE POLICIES INFORMACIÓN
# ===============================================

output "policy_assignments" {
  description = "Asignaciones de políticas por Management Group"
  value = var.enable_management_groups ? {
    assignments_count = length(module.azure_policies.policy_assignments)
    assignments_by_mg = local.policy_assignments_by_mg
    enforcement_mode  = var.policy_enforcement_mode
  } : {}
  sensitive = false
}

output "custom_policies" {
  description = "Políticas personalizadas implementadas"
  value = var.enable_management_groups ? {
    security_policies    = var.enable_security_policies
    cost_policies       = var.enable_cost_policies
    compliance_policies = var.enable_compliance_policies
    compliance_framework = var.compliance_framework
  } : {}
}

# ===============================================
# SECURITY BASELINE INFORMACIÓN
# ===============================================

output "security_configuration" {
  description = "Configuración de línea base de seguridad"
  value = {
    defender_for_cloud_enabled = var.enable_defender_for_cloud
    sentinel_enabled          = var.enable_sentinel
    key_vault_policies_enabled = var.enable_key_vault_policies
    compliance_framework      = var.compliance_framework
  }
}

# ===============================================
# FINOPS INFORMACIÓN
# ===============================================

output "finops_configuration" {
  description = "Configuración de FinOps y gestión de costos"
  value = {
    cost_center   = var.cost_center
    business_unit = var.business_unit
    project_name  = var.project_name
    budget_alerts = var.budget_alerts
    cost_policies_enabled = var.enable_cost_policies
  }
}

# ===============================================
# TAGS Y GOVERNANCE
# ===============================================

output "governance_tags" {
  description = "Tags estándar aplicados para governance"
  value = {
    default_tags  = local.default_tags
    required_tags = var.required_tags
    tag_inheritance_enabled = var.tag_inheritance
  }
  sensitive = false
}

# ===============================================
# CONFIGURACIÓN DE MONITOREO
# ===============================================

output "monitoring_configuration" {
  description = "Configuración de monitoreo y logging"
  value = {
    monitoring_enabled    = var.enable_monitoring
    logging_enabled      = var.enable_logging
    log_retention_days   = var.log_retention_days
  }
}

# ===============================================
# INFORMACIÓN DE DESPLIEGUE
# ===============================================

output "deployment_summary" {
  description = "Resumen del despliegue para documentación"
  value = {
    # Información básica
    deployed_at     = formatdate("YYYY-MM-DD hh:mm:ss ZZZ", timestamp())
    terraform_version = "~> 1.5.0"
    azurerm_version   = "~> 4.41.0"
    azuread_version   = "~> 3.5.0"
    
    # Componentes desplegados
    management_groups_enabled = var.enable_management_groups
    policies_enabled         = var.enable_security_policies || var.enable_cost_policies || var.enable_compliance_policies
    security_baseline_enabled = var.enable_defender_for_cloud || var.enable_key_vault_policies
    
    # Configuración de ambiente
    environment = var.environment
    region     = var.primary_region
    
    # Well-Architected Framework pillars status
    reliability_optimized     = true
    security_enforced        = var.enable_security_policies
    performance_efficiency   = var.enable_monitoring
    cost_optimization       = var.enable_cost_policies
    operational_excellence  = var.enable_logging
  }
}

# ===============================================
# NEXT STEPS RECOMENDADOS
# ===============================================

output "next_steps" {
  description = "Próximos pasos recomendados después del despliegue"
  value = [
    "1. Revisar las políticas asignadas en Azure Portal",
    "2. Configurar alertas de presupuesto según FinOps",
    "3. Asignar suscripciones a los Management Groups apropiados",
    "4. Revisar compliance dashboard en Microsoft Defender for Cloud",
    "5. Configurar Log Analytics workspace para monitoring centralizado",
    "6. Establecer procesos de GitOps para futuras actualizaciones",
    "7. Documentar excepciones de políticas si son necesarias",
    "8. Configurar notificaciones para eventos de governance",
    "9. Establecer schedule regular de revisión de políticas",
    "10. Capacitar equipos en las nuevas políticas implementadas"
  ]
}

# ===============================================
# LINKS ÚTILES
# ===============================================

output "useful_links" {
  description = "Enlaces útiles para gestión post-despliegue"
  value = {
    azure_portal_governance = "https://portal.azure.com/#view/Microsoft_Azure_Governance/GovernanceMenuBlade"
    policy_compliance      = "https://portal.azure.com/#view/Microsoft_Azure_Policy/PolicyMenuBlade/~/Compliance"
    cost_management        = "https://portal.azure.com/#view/Microsoft_Azure_CostManagement/Menu/~/Overview"
    management_groups      = "https://portal.azure.com/#view/Microsoft_Azure_ManagementGroups/HierarchyBlade"
    defender_for_cloud     = "https://portal.azure.com/#view/Microsoft_Azure_Security/SecurityMenuBlade/~/Overview"
    
    # Documentación
    well_architected_framework = "https://docs.microsoft.com/en-us/azure/architecture/framework/"
    cloud_adoption_framework   = "https://docs.microsoft.com/en-us/azure/cloud-adoption-framework/"
    azure_policy_docs         = "https://docs.microsoft.com/en-us/azure/governance/policy/"
    finops_documentation       = "https://docs.microsoft.com/en-us/azure/cost-management-billing/finops/"
  }
}

# ===============================================
# TROUBLESHOOTING INFORMACIÓN
# ===============================================

output "troubleshooting_info" {
  description = "Información para troubleshooting común"
  value = {
    tenant_id             = data.azuread_client_config.current.tenant_id
    subscription_id       = data.azurerm_client_config.current.subscription_id
    terraform_backend_info = "Configure backend en main.tf para uso en pipeline"
    common_issues = [
      "Verificar permisos de Management Group Contributor",
      "Confirmar que la suscripción no tiene políticas conflictivas",
      "Revisar límites de Azure Policy por suscripción",
      "Validar que las regiones especificadas están disponibles"
    ]
  }
  sensitive = false
}
