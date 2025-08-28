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
