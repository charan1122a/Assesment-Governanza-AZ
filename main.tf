# ===============================================
# AZURE GOVERNANCE - TERRAFORM CONFIGURATION
# ===============================================
# Este archivo principal orquesta la implementación de governance
# siguiendo las mejores prácticas de Well-Architected Framework,
# FinOps, GitOps y Cloud Adoption Framework (CAF)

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

  # Backend configuration for GitOps (descomentar para uso en pipeline)
  # backend "azurerm" {
  #   resource_group_name  = "rg-terraform-state"
  #   storage_account_name = "saterraformstate"
  #   container_name       = "tfstate"
  #   key                  = "governance.tfstate"
  # }
}

# ===============================================
# PROVIDER CONFIGURATIONS
# ===============================================

provider "azurerm" {
  features {
    # Configuraciones de seguridad para recursos críticos
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
    
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
    
    subscription {
      prevent_cancellation_on_destroy = true
    }
  }
  
  # Configuración de retry para alta disponibilidad
  skip_provider_registration = false
}

provider "azuread" {
  # Azure AD provider configuration
}

# ===============================================
# DATA SOURCES - INFORMACIÓN CONTEXTUAL
# ===============================================

# Obtener información del tenant actual
data "azuread_client_config" "current" {}

# Obtener información de la suscripción actual
data "azurerm_client_config" "current" {}

# Obtener información del Management Group raíz
data "azurerm_management_group" "root" {
  name = var.root_management_group_id
}

# ===============================================
# LOCALS - CONFIGURACIÓN CENTRALIZADA
# ===============================================

locals {
  # Configuración de la organización siguiendo CAF
  organization = {
    name         = var.organization_name
    environment  = var.environment
    region       = var.primary_region
    tenant_id    = data.azuread_client_config.current.tenant_id
    subscription = data.azurerm_client_config.current.subscription_id
  }

  # Convenciones de nomenclatura siguiendo CAF
  naming_convention = {
    separator = "-"
    prefix    = var.naming_prefix
    
    # Patrones de nombres por tipo de recurso
    patterns = {
      management_group     = "${var.naming_prefix}${local.naming_convention.separator}mg${local.naming_convention.separator}%s"
      policy_definition   = "${var.naming_prefix}${local.naming_convention.separator}pol${local.naming_convention.separator}%s"
      policy_assignment   = "${var.naming_prefix}${local.naming_convention.separator}assign${local.naming_convention.separator}%s"
      initiative         = "${var.naming_prefix}${local.naming_convention.separator}init${local.naming_convention.separator}%s"
      resource_group     = "${var.naming_prefix}${local.naming_convention.separator}rg${local.naming_convention.separator}%s"
    }
  }

  management_groups_hierarchy = {
    # Nivel 1: Management Root Group
    management_root = {
      name         = format(local.naming_convention.patterns.management_group, "mgmt-root")
      display_name = "Management Root Group"
      parent_id    = var.root_management_group_id
      version      = "1.0.0"
      governance_controls = ["root_policies", "global_governance"]
    }
    
    # Nivel 2: Banca Global SAS
    banca_global = {
      name         = format(local.naming_convention.patterns.management_group, "banca-global")
      display_name = "Banca Global SAS"
      parent_id    = format(local.naming_convention.patterns.management_group, "mgmt-root")
      version      = "1.0.0"
      governance_controls = ["organizational_policies", "compliance_baseline"]
    }
    
    # Nivel 3: Platform y Landing Zone
    platform = {
      name         = format(local.naming_convention.patterns.management_group, "platform")
      display_name = "Platform"
      parent_id    = format(local.naming_convention.patterns.management_group, "banca-global")
      version      = "1.0.0"
      governance_controls = ["platform_policies", "infrastructure_governance"]
    }
    
    landing_zone = {
      name         = format(local.naming_convention.patterns.management_group, "landing-zone")
      display_name = "Landing Zone"
      parent_id    = format(local.naming_convention.patterns.management_group, "banca-global")
      version      = "1.0.0"
      governance_controls = ["workload_policies", "application_governance"]
    }
    
    # Nivel 4: Connectivity e Identity
    connectivity = {
      name         = format(local.naming_convention.patterns.management_group, "connectivity")
      display_name = "Connectivity"
      parent_id    = format(local.naming_convention.patterns.management_group, "platform")
      version      = "1.0.0"
      governance_controls = ["network_policies", "connectivity_governance"]
    }
    
    identity = {
      name         = format(local.naming_convention.patterns.management_group, "identity")
      display_name = "Identity"
      parent_id    = format(local.naming_convention.patterns.management_group, "platform")
      version      = "1.0.0"
      governance_controls = ["identity_policies", "access_governance"]
    }
    
    # Nivel 5: Security, Develop, Release, Producción
    security = {
      name         = format(local.naming_convention.patterns.management_group, "security")
      display_name = "Security"
      parent_id    = format(local.naming_convention.patterns.management_group, "landing-zone")
      version      = "1.0.0"
      governance_controls = ["security_policies", "compliance_monitoring"]
    }
    
    develop = {
      name         = format(local.naming_convention.patterns.management_group, "develop")
      display_name = "Develop"
      parent_id    = format(local.naming_convention.patterns.management_group, "landing-zone")
      version      = "1.0.0"
      governance_controls = ["dev_policies", "innovation_governance"]
    }
    
    release = {
      name         = format(local.naming_convention.patterns.management_group, "release")
      display_name = "Release"
      parent_id    = format(local.naming_convention.patterns.management_group, "landing-zone")
      version      = "1.0.0"
      governance_controls = ["release_policies", "deployment_governance"]
    }
    
    production = {
      name         = format(local.naming_convention.patterns.management_group, "production")
      display_name = "Producción"
      parent_id    = format(local.naming_convention.patterns.management_group, "landing-zone")
      version      = "1.0.0"
      governance_controls = ["production_policies", "operational_governance"]
    }
  }

  # Tags estándar siguiendo Well-Architected Framework y FinOps
  default_tags = {
    # Governance tags
    "Environment"        = var.environment
    "Organization"       = var.organization_name
    "ManagedBy"         = "Terraform"
    "Repository"        = "Assesment-Governanza-AZ"
    
    # FinOps tags for cost management
    "CostCenter"        = var.cost_center
    "BusinessUnit"      = var.business_unit
    "Project"           = var.project_name
    "Owner"             = var.resource_owner
    
    # Well-Architected Framework tags
    "Reliability"       = "Standard"
    "Security"          = "Enforced"
    "Performance"       = "Optimized"
    "CostOptimization" = "Enabled"
    "Sustainability"    = "Tracked"
    
    # CAF tags
    "DeploymentType"    = "IaC"
    "Framework"         = "CAF"
    "Compliance"        = var.compliance_framework
    
    # Automation tags
    "CreatedDate"       = formatdate("YYYY-MM-DD", timestamp())
    "CreatedBy"         = "terraform"
    "LastModified"      = formatdate("YYYY-MM-DD", timestamp())
  }

  # Configuración de políticas por nivel de Management Group
  policy_assignments_by_mg = {
    root = [
      "security_baseline",
      "tag_governance",
      "cost_management",
      "compliance_monitoring"
    ]
    
    platform = [
      "platform_security",
      "network_governance",
      "identity_management"
    ]
    
    landing_zones = [
      "workload_security",
      "data_protection",
      "monitoring_governance"
    ]
    
    production = [
      "production_security",
      "backup_governance",
      "dr_governance"
    ]
    
    development = [
      "development_governance",
      "testing_policies"
    ]
  }
}

# ===============================================
# MODULE IMPLEMENTATIONS
# ===============================================

# Módulo para crear la jerarquía de Management Groups
module "management_groups" {
  source = "./modules/management-groups"
  
  management_groups         = local.management_groups_hierarchy
  location                 = var.location
  allowed_locations        = var.allowed_locations
  governance_principal_id  = var.governance_principal_id
  enable_policy_assignments = var.enable_policy_assignments
  enable_rbac_assignments  = var.enable_rbac_assignments
  root_management_group_id = var.root_management_group_id
}

# Módulo para implementar Azure Policies (Policy as Code)
module "azure_policies" {
  source = "./modules/azure-policies"
  
  management_groups = module.management_groups.management_groups
  
  management_group_ids = {
    management_root = module.management_groups.management_groups.level1.management_root.id
    banca_global   = module.management_groups.management_groups.level2.banca_global.id
    platform       = module.management_groups.management_groups.level3.platform.id
    landing_zone   = module.management_groups.management_groups.level3.landing_zone.id
    connectivity   = module.management_groups.management_groups.level4.connectivity.id
    identity       = module.management_groups.management_groups.level4.identity.id
    security       = module.management_groups.management_groups.level5.security.id
    develop        = module.management_groups.management_groups.level5.develop.id
    release        = module.management_groups.management_groups.level5.release.id
    production     = module.management_groups.management_groups.level5.production.id
  }

  enable_banking_policies = var.enable_banking_compliance
  allowed_vm_sizes_dev   = var.finops_config.allowed_vm_sizes_dev
  allowed_vm_sizes_prod  = var.finops_config.allowed_vm_sizes_prod
}

module "security_baseline" {
  source = "./modules/security-baseline"
  
  # Configuración de seguridad
  management_groups          = module.management_groups.management_groups
  enable_defender_for_cloud  = var.enable_defender_for_cloud
  enable_sentinel           = var.enable_sentinel
  enable_key_vault_policies = var.enable_key_vault_policies
  
  # Configuración de cumplimiento
  compliance_framework = var.compliance_framework
  
  # Tags
  default_tags = local.default_tags
  
  depends_on = [
    module.management_groups,
    module.azure_policies
  ]
}
