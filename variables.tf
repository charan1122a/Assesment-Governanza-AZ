# ===============================================
# VARIABLES - CONFIGURACIÓN PARAMETRIZABLE
# ===============================================
# Variables para personalizar la implementación de governance

variable "governance_principal_id" {
  description = "Principal ID para asignaciones RBAC de governance"
  type        = string
  default     = ""
}

variable "enable_policy_assignments" {
  description = "Habilitar asignaciones de políticas globales"
  type        = bool
  default     = true
}

variable "enable_rbac_assignments" {
  description = "Habilitar asignaciones RBAC"
  type        = bool
  default     = true
}

variable "enable_banking_compliance" {
  description = "Habilitar políticas específicas del sector bancario"
  type        = bool
  default     = true
}

# ===============================================
# CONFIGURACIÓN ORGANIZACIONAL
# ===============================================

variable "organization_name" {
  description = "Nombre de la organización para governance y nomenclatura"
  type        = string
  default     = "Banca Global SAS"
  
  validation {
    condition     = length(var.organization_name) >= 2 && length(var.organization_name) <= 50
    error_message = "El nombre de la organización debe tener entre 2 y 50 caracteres."
  }
}

variable "environment" {
  description = "Ambiente de despliegue (dev, test, prod)"
  type        = string
  default     = "dev"
  
  validation {
    condition     = contains(["dev", "test", "uat", "staging", "prod"], var.environment)
    error_message = "El ambiente debe ser uno de: dev, test, uat, staging, prod."
  }
}

variable "primary_region" {
  description = "Región primaria de Azure para recursos"
  type        = string
  default     = "East US 2"
  
  validation {
    condition = contains([
      "East US", "East US 2", "West US", "West US 2", "West US 3",
      "Central US", "North Central US", "South Central US",
      "Canada Central", "Canada East",
      "Brazil South",
      "North Europe", "West Europe",
      "UK South", "UK West",
      "France Central", "Germany West Central",
      "Switzerland North", "Norway East",
      "UAE North", "South Africa North",
      "Australia East", "Australia Southeast",
      "Southeast Asia", "East Asia",
      "Japan East", "Japan West",
      "Korea Central", "Central India"
    ], var.primary_region)
    error_message = "Debe especificar una región válida de Azure."
  }
}

# ===============================================
# CONFIGURACIÓN DE MANAGEMENT GROUPS
# ===============================================

variable "root_management_group_id" {
  description = "ID del Management Group raíz (tenant root group por defecto)"
  type        = string
  default     = null
  
  validation {
    condition     = var.root_management_group_id == null || can(regex("^[a-zA-Z0-9-_.()]{1,90}$", var.root_management_group_id))
    error_message = "El ID del Management Group debe ser válido (alfanumérico, guiones, puntos, paréntesis, hasta 90 caracteres)."
  }
}

variable "enable_management_groups" {
  description = "Habilitar creación de Management Groups"
  type        = bool
  default     = true
}

# ===============================================
# CONFIGURACIÓN DE NOMENCLATURA (CAF)
# ===============================================

variable "naming_prefix" {
  description = "Prefijo para nomenclatura siguiendo Cloud Adoption Framework"
  type        = string
  default     = "pragma"
  
  validation {
    condition     = can(regex("^[a-z0-9]{2,10}$", var.naming_prefix))
    error_message = "El prefijo debe contener solo letras minúsculas y números, entre 2 y 10 caracteres."
  }
}

# ===============================================
# CONFIGURACIÓN DE FINOPS
# ===============================================

variable "cost_center" {
  description = "Centro de costo para gestión financiera (FinOps)"
  type        = string
  default     = "IT-GOVERNANCE"
  
  validation {
    condition     = can(regex("^[A-Z0-9-]{3,20}$", var.cost_center))
    error_message = "El centro de costo debe contener solo letras mayúsculas, números y guiones, entre 3 y 20 caracteres."
  }
}

variable "business_unit" {
  description = "Unidad de negocio responsable"
  type        = string
  default     = "IT"
  
  validation {
    condition     = can(regex("^[A-Z0-9-]{2,20}$", var.business_unit))
    error_message = "La unidad de negocio debe contener solo letras mayúsculas, números y guiones, entre 2 y 20 caracteres."
  }
}

variable "project_name" {
  description = "Nombre del proyecto para tracking de costos"
  type        = string
  default     = "Azure-Governance-Assessment"
}

variable "resource_owner" {
  description = "Propietario de los recursos para accountability"
  type        = string
  default     = "azure-governance-team"
}

# ===============================================
# CONFIGURACIÓN DE POLÍTICAS (POLICY AS CODE)
# ===============================================

variable "enable_security_policies" {
  description = "Habilitar políticas de seguridad Azure Policy"
  type        = bool
  default     = true
}

variable "enable_cost_policies" {
  description = "Habilitar políticas de gestión de costos (FinOps)"
  type        = bool
  default     = true
}

variable "enable_compliance_policies" {
  description = "Habilitar políticas de cumplimiento regulatorio"
  type        = bool
  default     = true
}

variable "policy_enforcement_mode" {
  description = "Modo de enforcement para las políticas (DoNotEnforce, Default)"
  type        = string
  default     = "Default"
  
  validation {
    condition     = contains(["DoNotEnforce", "Default"], var.policy_enforcement_mode)
    error_message = "El modo de enforcement debe ser 'DoNotEnforce' o 'Default'."
  }
}

# ===============================================
# CONFIGURACIÓN DE SEGURIDAD (WELL-ARCHITECTED)
# ===============================================

variable "enable_defender_for_cloud" {
  description = "Habilitar Microsoft Defender for Cloud"
  type        = bool
  default     = true
}

variable "enable_sentinel" {
  description = "Habilitar Microsoft Sentinel para SIEM"
  type        = bool
  default     = false
}

variable "enable_key_vault_policies" {
  description = "Habilitar políticas específicas de Key Vault"
  type        = bool
  default     = true
}

variable "compliance_framework" {
  description = "Framework de cumplimiento a implementar"
  type        = string
  default     = "WAF"
  
  validation {
    condition = contains([
      "WAF",           # Well-Architected Framework
      "CIS",           # Center for Internet Security
      "NIST",          # National Institute of Standards and Technology
      "ISO27001",      # ISO 27001
      "SOC2",          # SOC 2
      "PCI-DSS",       # Payment Card Industry Data Security Standard
      "HIPAA",         # Health Insurance Portability and Accountability Act
      "GDPR"           # General Data Protection Regulation
    ], var.compliance_framework)
    error_message = "Debe especificar un framework de cumplimiento válido."
  }
}

# ===============================================
# CONFIGURACIÓN DE MONITOREO
# ===============================================

variable "enable_monitoring" {
  description = "Habilitar Azure Monitor y Log Analytics"
  type        = bool
  default     = true
}

variable "enable_logging" {
  description = "Habilitar logging centralizado"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Días de retención para logs (FinOps optimization)"
  type        = number
  default     = 30
  
  validation {
    condition     = var.log_retention_days >= 7 && var.log_retention_days <= 365
    error_message = "Los días de retención deben estar entre 7 y 365 días."
  }
}

# ===============================================
# CONFIGURACIÓN AVANZADA
# ===============================================

variable "custom_policy_definitions" {
  description = "Definiciones de políticas personalizadas adicionales"
  type = map(object({
    display_name = string
    description  = string
    policy_type  = string
    mode         = string
    policy_rule  = string
    parameters   = string
  }))
  default = {}
}

variable "exemption_scopes" {
  description = "Scopes para exenciones de políticas específicas"
  type = map(object({
    scope                = string
    policy_assignment_id = string
    exemption_category   = string
    expires_on          = string
  }))
  default = {}
}

variable "budget_alerts" {
  description = "Configuración de alertas de presupuesto (FinOps)"
  type = object({
    enabled = bool
    amount  = number
    currency = string
    time_grain = string
    contact_emails = list(string)
  })
  default = {
    enabled = true
    amount  = 1000
    currency = "USD"
    time_grain = "Monthly"
    contact_emails = ["admin@pragma.com"]
  }
}

# ===============================================
# CONFIGURACIÓN DE TAGS OBLIGATORIOS
# ===============================================

variable "required_tags" {
  description = "Tags obligatorios para todos los recursos (governance)"
  type        = list(string)
  default = [
    "Environment",
    "CostCenter",
    "BusinessUnit",
    "Owner",
    "Project"
  ]
}

variable "tag_inheritance" {
  description = "Habilitar herencia de tags desde Management Groups"
  type        = bool
  default     = true
}

# ===============================================
# CONFIGURACIÓN DE REDES (PARA FUTURAS EXPANSIONES)
# ===============================================

variable "enable_network_policies" {
  description = "Habilitar políticas de red y conectividad"
  type        = bool
  default     = false
}

variable "allowed_regions" {
  description = "Regiones permitidas para despliegue de recursos"
  type        = list(string)
  default     = ["East US 2", "West US 2", "Central US"]
}

# ===============================================
# CONFIGURACIÓN DE DESARROLLO Y TESTING
# ===============================================

variable "dev_mode" {
  description = "Modo de desarrollo (menos restrictivo para testing)"
  type        = bool
  default     = false
}

variable "skip_policy_remediation" {
  description = "Omitir tareas de remediación automática en desarrollo"
  type        = bool
  default     = false
}

# ===============================================
# VARIABLES ADICIONALES PARA AZURE DEVOPS PIPELINE
# ===============================================

variable "location" {
  description = "Región de Azure para recursos"
  type        = string
  default     = "East US 2"
  
  validation {
    condition = contains([
      "East US", "East US 2", "West US", "West US 2", "West US 3",
      "Central US", "North Central US", "South Central US",
      "Canada Central", "Canada East",
      "Brazil South",
      "North Europe", "West Europe",
      "UK South", "UK West",
      "France Central", "Germany West Central",
      "Switzerland North", "Norway East",
      "UAE North", "South Africa North",
      "Australia East", "Australia Southeast",
      "Southeast Asia", "East Asia",
      "Japan East", "Japan West",
      "Korea Central", "Central India"
    ], var.location)
    error_message = "Debe especificar una región válida de Azure."
  }
}

variable "allowed_locations" {
  description = "Lista de regiones permitidas para despliegue"
  type        = list(string)
  default     = ["East US 2", "West US 2", "Central US"]
}

variable "enable_rbac_assignments" {
  description = "Habilitar asignaciones RBAC"
  type        = bool
  default     = true
}

variable "finops_config" {
  description = "Configuración de FinOps para optimización de costos"
  type = object({
    allowed_vm_sizes_dev  = list(string)
    allowed_vm_sizes_prod = list(string)
  })
  default = {
    allowed_vm_sizes_dev  = ["Standard_B1s", "Standard_B2s", "Standard_D2s_v3"]
    allowed_vm_sizes_prod = ["Standard_D4s_v3", "Standard_D8s_v3", "Standard_E4s_v3"]
  }
}
