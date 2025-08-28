variable "management_group_ids" {
  description = "IDs de los Management Groups donde aplicar políticas"
  type        = map(string)
}

variable "enable_banking_policies" {
  description = "Habilitar políticas específicas del sector bancario"
  type        = bool
  default     = true
}

variable "allowed_vm_sizes_dev" {
  description = "Tamaños de VM permitidos en desarrollo"
  type        = list(string)
  default     = ["Standard_B2s", "Standard_B2ms", "Standard_DS2_v2"]
}

variable "allowed_vm_sizes_prod" {
  description = "Tamaños de VM permitidos en producción"
  type        = list(string)
  default     = ["Standard_D4s_v3", "Standard_D8s_v3", "Standard_D16s_v3"]
}

data "azurerm_client_config" "current" {}

resource "azurerm_policy_definition" "banca_global_custom" {
  for_each = var.enable_banking_policies ? local.banca_global_policies : {}

  name         = each.key
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Banca Global - ${title(replace(each.key, "_", " "))}"
  description  = each.value.description

  policy_rule = jsonencode(each.value.policy_rule)
  parameters  = jsonencode(each.value.parameters)

  metadata = jsonencode({
    category     = "Banca Global SAS"
    version      = "1.0.0"
    organization = "Banca Global SAS"
    framework    = "Cloud Adoption Framework"
    compliance   = ["PCI-DSS", "SOX", "Basel III"]
  })
}

resource "azurerm_management_group_policy_assignment" "banca_global_assignments" {
  for_each = var.enable_banking_policies ? local.policy_assignments_by_level : {}

  name                 = each.value.name
  policy_definition_id = each.value.policy_definition_id
  management_group_id  = each.value.management_group_id
  display_name         = each.value.display_name
  description          = each.value.description
  location             = "East US 2"

  dynamic "parameters" {
    for_each = each.value.parameters != "" ? [each.value.parameters] : []
    content {
      content = parameters.value
    }
  }

  depends_on = [azurerm_policy_definition.banca_global_custom]
}

resource "azurerm_policy_set_definition" "banca_global_baseline" {
  count = var.enable_banking_policies ? 1 : 0

  name         = "banca_global_security_baseline"
  policy_type  = "Custom"
  display_name = "Banca Global SAS - Línea Base de Seguridad"
  description  = "Conjunto de políticas de seguridad y cumplimiento para Banca Global SAS"

  metadata = jsonencode({
    category     = "Security"
    organization = "Banca Global SAS"
    version      = "1.0.0"
  })

  dynamic "policy_definition_reference" {
    for_each = azurerm_policy_definition.banca_global_custom
    content {
      policy_definition_id = policy_definition_reference.value.id
      parameter_values = jsonencode({})
    }
  }
}

resource "azurerm_management_group_policy_assignment" "baseline_assignment" {
  count = var.enable_banking_policies ? 1 : 0

  name                 = "banca_global_baseline"
  policy_definition_id = azurerm_policy_set_definition.banca_global_baseline[0].id
  management_group_id  = var.management_group_ids["management_root"]
  display_name         = "Banca Global SAS - Línea Base de Seguridad"
  description          = "Aplicación de la línea base de seguridad a toda la organización"
  location             = "East US 2"

  depends_on = [azurerm_policy_set_definition.banca_global_baseline]
}

locals {
  banca_global_policies = {
    banking_security_baseline = {
      description = "Línea base de seguridad específica para el sector bancario"
      policy_rule = {
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.Compute/virtualMachines"
            }
          ]
        }
        then = {
          effect = "auditIfNotExists"
          details = {
            type = "Microsoft.Security/assessments"
            name = "4fb67663-9ab9-475d-b026-8c544cced439"
          }
        }
      }
      parameters = {}
    }

    banking_encryption_at_rest = {
      description = "Requiere encripción en reposo para todos los recursos de almacenamiento - Cumplimiento Bancario"
      policy_rule = {
        if = {
          anyOf = [
            {
              allOf = [
                {
                  field = "type"
                  equals = "Microsoft.Storage/storageAccounts"
                },
                {
                  anyOf = [
                    {
                      field = "Microsoft.Storage/storageAccounts/encryption.services.blob.enabled"
                      notEquals = "true"
                    },
                    {
                      field = "Microsoft.Storage/storageAccounts/encryption.services.file.enabled"
                      notEquals = "true"
                    }
                  ]
                }
              ]
            },
            {
              allOf = [
                {
                  field = "type"
                  equals = "Microsoft.Sql/servers/databases"
                },
                {
                  field = "Microsoft.Sql/servers/databases/transparentDataEncryption.status"
                  notEquals = "Enabled"
                }
              ]
            }
          ]
        }
        then = {
          effect = "deny"
        }
      }
      parameters = {}
    }

    connectivity_network_security = {
      description = "Políticas de seguridad de red para el Management Group de Connectivity"
      policy_rule = {
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.Network/networkSecurityGroups"
            },
            {
              count = {
                field = "Microsoft.Network/networkSecurityGroups/securityRules[*]"
                where = {
                  allOf = [
                    {
                      field = "Microsoft.Network/networkSecurityGroups/securityRules[*].access"
                      equals = "Allow"
                    },
                    {
                      field = "Microsoft.Network/networkSecurityGroups/securityRules[*].sourceAddressPrefix"
                      equals = "*"
                    },
                    {
                      field = "Microsoft.Network/networkSecurityGroups/securityRules[*].destinationPortRange"
                      in = ["22", "3389", "1433", "3306"]
                    }
                  ]
                }
              }
              greater = 0
            }
          ]
        }
        then = {
          effect = "deny"
        }
      }
      parameters = {}
    }

    identity_rbac_governance = {
      description = "Governance de RBAC para el Management Group de Identity"
      policy_rule = {
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.Authorization/roleAssignments"
            },
            {
              field = "Microsoft.Authorization/roleAssignments/roleDefinitionId"
              contains = "/subscriptions/"
            }
          ]
        }
        then = {
          effect = "audit"
        }
      }
      parameters = {}
    }

    security_defender_enabled = {
      description = "Requiere Microsoft Defender habilitado en el Management Group de Security"
      policy_rule = {
        if = {
          field = "type"
          equals = "Microsoft.Resources/subscriptions"
        }
        then = {
          effect = "deployIfNotExists"
          details = {
            type = "Microsoft.Security/pricings"
            deploymentScope = "subscription"
            existenceScope = "subscription"
            roleDefinitionIds = [
              "/providers/Microsoft.Authorization/roleDefinitions/fb1c8493-542b-48eb-b624-b4c8fea62acd"
            ]
            deployment = {
              properties = {
                mode = "incremental"
                template = {
                  "$schema" = "https://schema.management.azure.com/schemas/2018-05-01/subscriptionDeploymentTemplate.json#"
                  contentVersion = "1.0.0.0"
                  resources = [
                    {
                      type = "Microsoft.Security/pricings"
                      apiVersion = "2018-06-01"
                      name = "VirtualMachines"
                      properties = {
                        pricingTier = "Standard"
                      }
                    }
                  ]
                }
              }
            }
          }
        }
      }
      parameters = {}
    }

    development_cost_control = {
      description = "Control de costos para ambiente de desarrollo - FinOps"
      policy_rule = {
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.Compute/virtualMachines"
            },
            {
              field = "Microsoft.Compute/virtualMachines/hardwareProfile.vmSize"
              notIn = var.allowed_vm_sizes_dev
            }
          ]
        }
        then = {
          effect = "deny"
        }
      }
      parameters = {}
    }

    production_backup_required = {
      description = "Requiere configuración de backup para recursos críticos en producción"
      policy_rule = {
        if = {
          anyOf = [
            {
              field = "type"
              equals = "Microsoft.Compute/virtualMachines"
            },
            {
              field = "type"
              equals = "Microsoft.Sql/servers/databases"
            }
          ]
        }
        then = {
          effect = "auditIfNotExists"
          details = {
            type = "Microsoft.RecoveryServices/backupprotecteditems"
          }
        }
      }
      parameters = {}
    }

    release_approval_workflow = {
      description = "Requiere workflow de aprobación para despliegues en Release"
      policy_rule = {
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.Resources/deployments"
            },
            {
              field = "Microsoft.Resources/deployments/properties.mode"
              equals = "Complete"
            }
          ]
        }
        then = {
          effect = "audit"
        }
      }
      parameters = {}
    }

    financial_data_protection = {
      description = "Protección especial para datos financieros - Cumplimiento PCI-DSS"
      policy_rule = {
        if = {
          allOf = [
            {
              field = "type"
              equals = "Microsoft.Storage/storageAccounts"
            },
            {
              anyOf = [
                {
                  field = "tags['DataClassification']"
                  equals = "Financial"
                },
                {
                  field = "tags['DataClassification']"
                  equals = "PCI"
                }
              ]
            }
          ]
        }
        then = {
          effect = "deployIfNotExists"
          details = {
            type = "Microsoft.Storage/storageAccounts/encryptionScopes"
            deploymentScope = "resourceGroup"
            roleDefinitionIds = [
              "/providers/Microsoft.Authorization/roleDefinitions/17d1049b-9a84-46fb-8f53-869881c3d3ab"
            ]
            deployment = {
              properties = {
                mode = "incremental"
                template = {
                  "$schema" = "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#"
                  contentVersion = "1.0.0.0"
                  resources = [
                    {
                      type = "Microsoft.Storage/storageAccounts/encryptionScopes"
                      apiVersion = "2021-02-01"
                      name = "[concat(parameters('storageAccountName'), '/financial-data-scope')]"
                      properties = {
                        source = "Microsoft.KeyVault"
                        state = "Enabled"
                      }
                    }
                  ]
                }
              }
            }
          }
        }
      }
      parameters = {}
    }
  }

  policy_assignments_by_level = {
    banking_security_baseline = {
      name = "banking_security_baseline"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["banking_security_baseline"].id
      management_group_id = var.management_group_ids["management_root"]
      display_name = "Banca Global - Línea Base de Seguridad Bancaria"
      description = "Línea base de seguridad específica para el sector bancario"
      parameters = ""
    }

    banking_encryption_at_rest = {
      name = "banking_encryption_at_rest"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["banking_encryption_at_rest"].id
      management_group_id = var.management_group_ids["banca_global"]
      display_name = "Banca Global - Encripción en Reposo Requerida"
      description = "Requiere encripción en reposo para cumplimiento bancario"
      parameters = ""
    }

    connectivity_network_security = {
      name = "connectivity_network_security"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["connectivity_network_security"].id
      management_group_id = var.management_group_ids["connectivity"]
      display_name = "Banca Global - Seguridad de Red para Connectivity"
      description = "Políticas de seguridad de red para el MG de Connectivity"
      parameters = ""
    }

    identity_rbac_governance = {
      name = "identity_rbac_governance"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["identity_rbac_governance"].id
      management_group_id = var.management_group_ids["identity"]
      display_name = "Banca Global - Governance de RBAC para Identity"
      description = "Governance de RBAC para el MG de Identity"
      parameters = ""
    }

    security_defender_enabled = {
      name = "security_defender_enabled"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["security_defender_enabled"].id
      management_group_id = var.management_group_ids["security"]
      display_name = "Banca Global - Microsoft Defender Requerido"
      description = "Requiere Microsoft Defender en el MG de Security"
      parameters = ""
    }

    development_cost_control = {
      name = "development_cost_control"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["development_cost_control"].id
      management_group_id = var.management_group_ids["develop"]
      display_name = "Banca Global - Control de Costos en Desarrollo"
      description = "Control de costos para ambiente de desarrollo"
      parameters = ""
    }

    production_backup_required = {
      name = "production_backup_required"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["production_backup_required"].id
      management_group_id = var.management_group_ids["production"]
      display_name = "Banca Global - Backup Requerido en Producción"
      description = "Requiere backup para recursos críticos en producción"
      parameters = ""
    }

    release_approval_workflow = {
      name = "release_approval_workflow"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["release_approval_workflow"].id
      management_group_id = var.management_group_ids["release"]
      display_name = "Banca Global - Workflow de Aprobación para Release"
      description = "Requiere workflow de aprobación en Release"
      parameters = ""
    }

    financial_data_protection = {
      name = "financial_data_protection"
      policy_definition_id = azurerm_policy_definition.banca_global_custom["financial_data_protection"].id
      management_group_id = var.management_group_ids["banca_global"]
      display_name = "Banca Global - Protección de Datos Financieros"
      description = "Protección especial para datos financieros"
      parameters = ""
    }
  }
}

output "policy_definitions" {
  description = "Definiciones de políticas creadas para Banca Global SAS"
  value = var.enable_banking_policies ? {
    for key, policy in azurerm_policy_definition.banca_global_custom : key => {
      id = policy.id
      name = policy.name
      display_name = policy.display_name
      description = policy.description
    }
  } : {}
}

output "policy_assignments" {
  description = "Asignaciones de políticas por Management Group"
  value = var.enable_banking_policies ? {
    for key, assignment in azurerm_management_group_policy_assignment.banca_global_assignments : key => {
      id = assignment.id
      name = assignment.name
      management_group_id = assignment.management_group_id
      display_name = assignment.display_name
    }
  } : {}
}

output "policy_baseline" {
  description = "Información de la línea base de políticas"
  value = var.enable_banking_policies ? {
    policy_set_id = azurerm_policy_set_definition.banca_global_baseline[0].id
    assignment_id = azurerm_management_group_policy_assignment.baseline_assignment[0].id
    total_policies = length(local.banca_global_policies)
    organization = "Banca Global SAS"
    version = "1.0.0"
  } : null
}
