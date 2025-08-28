# 🚀 Guía de Implementación Rápida

## ⚡ Quick Start de 10 Minutos

### 1. 📋 Prerrequisitos (2 min)
```powershell
# Verificar si Terraform está instalado
terraform --version

# Si no está instalado:
winget install Hashicorp.Terraform

# Verificar Azure CLI
az --version

# Si no está instalado:
winget install Microsoft.AzureCli

# Login en Azure
az login
```

### 2. 🔑 Verificar Permisos (1 min)
```powershell
# Verificar que tienes permisos de Management Group Contributor
az role assignment list --assignee $(az account show --query user.name -o tsv) --all | findstr "Management Group Contributor\|Owner"

# Si no tienes permisos, contacta tu administrador de Azure
```

### 3. 📁 Configurar Proyecto (3 min)
```powershell
# Clonar el repositorio
git clone https://github.com/charan1122a/Assesment-Governanza-AZ.git
cd Assesment-Governanza-AZ

# Copiar archivo de variables de ejemplo
copy terraform.tfvars.example terraform.tfvars

# Editar configuración básica
notepad terraform.tfvars
```

**🔧 Editar estos valores mínimos en `terraform.tfvars`:**
```hcl
organization_name = "TU-EMPRESA"          # ⬅️ Cambiar aquí
naming_prefix = "tuempresa"               # ⬅️ Cambiar aquí  
cost_center = "IT-CLOUD"                 # ⬅️ Cambiar aquí
contact_emails = ["admin@tuempresa.com"]  # ⬅️ Cambiar aquí
```

### 4. 🚀 Desplegar (4 min)
```powershell
# Inicializar Terraform
terraform init

# Ver qué se va a crear
terraform plan

# Aplicar configuración (¡PRIMER DESPLIEGUE!)
terraform apply
```

**⚠️ Confirmar con `yes` cuando pregunte**

---

## 🔥 Configuraciones por Escenario

### 🏢 Empresa Nueva en Azure
```hcl
# terraform.tfvars
environment = "dev"
policy_enforcement_mode = "DoNotEnforce"  # Solo auditoría
enable_sentinel = false                   # Ahorrar costos
budget_alerts.amount = 1000              # Presupuesto inicial
compliance_framework = "WAF"             # Básico
```

### 🏦 Empresa con Compliance Estricto
```hcl
# terraform.tfvars
environment = "prod"
policy_enforcement_mode = "Default"       # Enforcement completo
enable_sentinel = true                    # SIEM completo
compliance_framework = "CIS"             # O "NIST", "ISO27001"
log_retention_days = 90                  # Retención extendida
```

### 💰 Control de Costos Agresivo
```hcl
# terraform.tfvars
enable_cost_policies = true
budget_alerts.amount = 500               # Presupuesto bajo
allowed_regions = ["East US 2"]         # Solo una región
log_retention_days = 7                  # Retención mínima
enable_sentinel = false                  # Sin SIEM por costo
```

---

## ⚙️ Comandos Útiles de Troubleshooting

### 🔍 Verificar Estado
```powershell
# Ver recursos creados
terraform show

# Ver outputs importantes
terraform output

# Verificar Management Groups en Azure
az account management-group list --query "[].{Name:displayName, Id:name}" -o table

# Verificar políticas asignadas
az policy assignment list --query "[].{Name:displayName, Scope:scope}" -o table
```

### 🔧 Comandos de Mantenimiento
```powershell
# Actualizar providers
terraform init -upgrade

# Re-aplicar sin cambios
terraform refresh

# Ver plan sin aplicar
terraform plan -no-color > plan.txt

# Destruir todo (¡CUIDADO!)
terraform destroy
```

### 🚨 En Caso de Problemas
```powershell
# Debug completo
$env:TF_LOG="DEBUG"
terraform plan

# Unlock si está bloqueado
terraform force-unlock LOCK_ID

# Reset completo (último recurso)
Remove-Item .terraform -Recurse -Force
terraform init
```

---

## 📊 Validar Implementación

### ✅ Checklist Post-Despliegue

**1. Management Groups creados:**
```powershell
az account management-group list --query "length(@)"
# Debe mostrar > 1
```

**2. Políticas asignadas:**
```powershell
az policy assignment list --query "length(@)"
# Debe mostrar > 0
```

**3. Defender for Cloud habilitado:**
- Ir a: https://portal.azure.com/#view/Microsoft_Azure_Security/SecurityMenuBlade
- Verificar que esté habilitado

**4. Compliance dashboard:**
- Ir a: https://portal.azure.com/#view/Microsoft_Azure_Policy/PolicyMenuBlade/~/Compliance
- Revisar estado de compliance

### 📈 Métricas de Éxito

| Métrica | Objetivo |
|---------|----------|
| Management Groups | 5+ creados |
| Policy Assignments | 3+ asignadas |
| Security Score | > 70% |
| Cost Alerts | Configuradas |
| Compliance | > 80% |

---

## 🎯 Próximos Pasos Recomendados

### 📅 Semana 1: Configuración Base
- [ ] Desplegar en ambiente dev
- [ ] Validar políticas en modo audit
- [ ] Configurar alertas de presupuesto
- [ ] Asignar suscripciones a Management Groups

### 📅 Semana 2: Refinamiento
- [ ] Ajustar políticas según feedback
- [ ] Documentar excepciones necesarias
- [ ] Configurar dashboard de compliance
- [ ] Entrenar equipos en nuevas políticas

### 📅 Semana 3: Producción
- [ ] Desplegar en ambiente prod
- [ ] Cambiar políticas a modo enforcement
- [ ] Configurar monitoring 24/7
- [ ] Establecer procesos de change management

### 📅 Semana 4: Optimización
- [ ] Revisar costos y optimizar
- [ ] Implementar automation adicional
- [ ] Configurar reportes automáticos
- [ ] Documentar runbooks operacionales

---

## 🆘 Soporte y Ayuda

### 🔗 Links Útiles
- **Azure Portal Governance**: https://portal.azure.com/#view/Microsoft_Azure_Governance/GovernanceMenuBlade
- **Policy Compliance**: https://portal.azure.com/#view/Microsoft_Azure_Policy/PolicyMenuBlade/~/Compliance
- **Cost Management**: https://portal.azure.com/#view/Microsoft_Azure_CostManagement/Menu/~/Overview
- **Well-Architected Review**: https://docs.microsoft.com/azure/architecture/framework/

### 📞 Contactos de Emergencia
```
🔴 Problemas Críticos de Producción:
   - Email: platform-team@pragma.com
   - Teams: Azure Governance Team

🟡 Consultas de Políticas:
   - Email: governance@pragma.com
   - Slack: #azure-governance

🟢 Soporte General:
   - GitHub Issues: Este repositorio
   - Documentación: /docs folder
```

### 🐛 Reportar Bugs
1. Ir a: [GitHub Issues](https://github.com/charan1122a/Assesment-Governanza-AZ/issues)
2. Usar template de bug report
3. Incluir logs de Terraform
4. Especificar ambiente (dev/prod)

---

**💡 Tip Final**: Comience siempre en ambiente dev con `policy_enforcement_mode = "DoNotEnforce"` para entender el impacto antes de ir a producción.
