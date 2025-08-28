# 🏦 Azure Governance Assessment - Banca Global SAS

## 🎯 Descripción del Proyecto

Este repositorio implementa una solución completa de **governance para Azure** para **Banca Global SAS** usando **Terraform** como **Infrastructure as Code (IaC)**, con **CI/CD completo en Azure DevOps**, siguiendo las mejores prácticas de:

- ✅ **Well-Architected Framework (WAF)** de Microsoft
- ✅ **Cloud Adoption Framework (CAF)**
- ✅ **FinOps** (Financial Operations)
- ✅ **GitOps** (Git-based Operations)
- ✅ **Policy as Code** (Azure Policy)
- ✅ **Control de Versiones** por Management Group
- ✅ **CI/CD con Azure DevOps** incluyendo validaciones de seguridad
- ✅ **Pipeline automatizado** con Checkov y TFLint

## 🚀 Pipeline CI/CD - Azure DevOps

### 📊 Stages del Pipeline

```mermaid
graph LR
    A[Build Validation] --> B[Deploy Dev]
    B --> C[Deploy Release]
    C --> D[Deploy Production]
    D --> E[Post-Deployment Validation]
    
    A1[Terraform Format] --> A
    A2[Terraform Validate] --> A
    A3[TFLint] --> A
    A4[Checkov] --> A
```

#### 🔍 **Stage 1: Build Validation & Static Analysis**
- ✅ Terraform Format Check
- ✅ Terraform Validate
- ✅ **TFLint** - Best practices y linting de código
- ✅ **Checkov** - Security compliance scan (PCI-DSS, SOX, Basel III)
- ✅ Resultados publicados como Test Results

#### 🧪 **Stage 2: Deploy Development**
- ✅ Deployment en ambiente de desarrollo
- ✅ Políticas menos restrictivas para testing
- ✅ Automatic deployment desde branch `develop`
- ✅ Terraform Plan & Apply

#### 🎯 **Stage 3: Deploy Release (Pre-Production)**
- ✅ Deployment en ambiente de release/staging
- ✅ **Manual Approval** requerida
- ✅ Políticas intermedias de compliance
- ✅ Deployment desde branch `release/*`

#### 🏭 **Stage 4: Deploy Production**
- ✅ Deployment en ambiente de producción
- ✅ **Manual Approval CTO & Security Team**
- ✅ Políticas máximas de compliance bancario
- ✅ Deployment desde branch `main`
- ✅ Configuration drift detection

#### ✅ **Stage 5: Post-Deployment Validation**
- ✅ Validación de Management Groups
- ✅ Verificación de Policy Compliance
- ✅ Reportes de deployment
- ✅ Notificaciones automáticas

### 🔧 Herramientas de Validación

#### **TFLint Configuration**
```hcl
# Verificaciones habilitadas:
- terraform_deprecated_interpolation
- terraform_unused_declarations  
- terraform_documented_variables
- terraform_naming_convention
- azurerm_resource_missing_tags
```

#### **Checkov Security Scans**
```yaml
# Banking-specific compliance checks:
- PCI-DSS encryption requirements
- Storage account security
- Key Vault protection
- Network security groups
- Banking audit trails
```

### 📁 Estructura de Ambientes

```
environments/
├── dev/
│   └── terraform.tfvars       # Desarrollo - Políticas relajadas
├── release/
│   └── terraform.tfvars       # Release - Políticas intermedias  
└── prod/
    └── terraform.tfvars       # Producción - Máxima compliance
```

## 🏗️ Arquitectura de 5 Niveles de Management Groups - Banca Global SAS

```
Tenant Root Group
└── 📁 Management Root Group (Nivel 1) [v1.0.0]
    └── 📁 Banca Global SAS (Nivel 2) [v1.0.0]
        ├── 📁 Platform (Nivel 3) [v1.0.0]
        │   ├── 📁 Connectivity (Nivel 4) [v1.0.0]
            ├── 📁 Security (Nivel 5) [v1.0.0]        
        │   └── 📁 Identity (Nivel 4) [v1.0.0]
        └── 📁 Landing Zone (Nivel 3) [v1.0.0]
            ├── 📁 Develop (Nivel 5) [v1.0.0]
            ├── 📁 Release (Nivel 5) [v1.0.0]
            └── 📁 Producción (Nivel 5) [v1.0.0]
```

## 📋 Características Principales

### 🔐 **Security Baseline (Well-Architected)**
- Microsoft Defender for Cloud habilitado en toda la organización
- Microsoft Sentinel (SIEM) para ambientes críticos bancarios
- Políticas de encripción obligatoria para cumplimiento bancario
- Key Vault con soft delete y purge protection
- Baseline de seguridad personalizable para sector financiero (WAF/CIS/NIST/PCI-DSS)

### 💰 **FinOps Integration**
- Tags obligatorios para cost tracking (Environment, CostCenter)
- Políticas de control de SKUs de VMs optimizadas para cargas bancarias
- Alertas de presupuesto configurables por centro de costos
- Control de regiones para optimización de costos y compliance
- Reportes de cost allocation por Management Group y departamento

### 🔄 **GitOps Ready**
- Backend de Terraform configurado para trabajo en equipo bancario
- Estructura modular para facilitar CI/CD en entornos regulados
- Configuraciones por ambiente (develop/release/production)
- Separación de responsabilidades por módulos y controles de governance
- Control de versiones integrado por Management Group

### 📜 **Policy as Code**
- Políticas personalizadas en JSON
- Iniciativas (Policy Sets) agrupadas
- Assignments automáticos por Management Group
- Exemptions gestionadas por código
- Remediation tasks automatizadas

### 🏷️ **CAF Naming Convention**
- Nomenclatura estándar para todos los recursos
- Prefijos organizacionales configurables
- Separación por ambiente y función
- Tags de governance automáticos

## 🚀 Quick Start (Para Dummies)

### Prerrequisitos
```powershell
# 1. Instalar Terraform
winget install Hashicorp.Terraform

# 2. Instalar Azure CLI
winget install Microsoft.AzureCli

# 3. Login en Azure
az login

# 4. Verificar permisos (necesita Owner o Management Group Contributor)
az role assignment list --assignee $(az account show --query user.name -o tsv) --all
```

### Despliegue Básico (Desarrollo)
```powershell
# 1. Clonar el repositorio
git clone https://github.com/charan1122a/Assesment-Governanza-AZ.git
cd Assesment-Governanza-AZ

# 2. Inicializar Terraform
terraform init

# 3. Revisar plan de despliegue
terraform plan -var-file="environments/dev/terraform.tfvars"

# 4. Aplicar configuración (modo desarrollo)
terraform apply -var-file="environments/dev/terraform.tfvars" -auto-approve
```

### Despliegue para Producción
```powershell
# ⚠️ IMPORTANTE: Configurar backend primero para trabajo en equipo
cd environments/prod

# 1. Inicializar con backend remoto
terraform init

# 2. Plan detallado para review
terraform plan -out=prod.tfplan

# 3. Aplicar SOLO después de approval
terraform apply prod.tfplan
```

## 📁 Estructura del Proyecto

```
📁 Assesment-Governanza-AZ/
├── 📄 main.tf                    # Configuración principal
├── 📄 variables.tf               # Variables parametrizables
├── 📄 outputs.tf                 # Outputs informativos
├── � azure-pipelines.yml        # Pipeline CI/CD Azure DevOps
├── 📄 .tflint.hcl               # Configuración TFLint
├── 📄 .checkov.yml              # Configuración Checkov
├── �📁 modules/                   # Módulos reutilizables
│   ├── 📁 management-groups/     # Módulo de MGs con 5 niveles
│   ├── 📁 azure-policies/        # Policy as Code
│   └── 📁 security-baseline/     # Well-Architected Security
├── 📁 environments/              # Configuraciones por ambiente
│   ├── 📁 dev/                   # Desarrollo (menos restrictivo)
│   ├── 📁 release/               # Release/Staging (intermedio)
│   └── 📁 prod/                  # Producción (máxima seguridad)
├── 📁 policies/                  # Políticas JSON personalizadas
└── 📁 docs/                      # Documentación adicional
```

## 🚀 Configuración CI/CD - Azure DevOps

### 📋 Prerrequisitos del Pipeline

#### 1. Variable Groups Requeridos
```yaml
# En Azure DevOps > Pipelines > Library
terraform-dev-secrets:
  - devServiceConnection
  - devStorageAccount
  - devContainerName
  - devBackendResourceGroup
  - devSubscriptionId
  - tenantId

terraform-release-secrets:
  - releaseServiceConnection
  - releaseStorageAccount
  - releaseContainerName
  - releaseBackendResourceGroup
  - releaseSubscriptionId

terraform-prod-secrets:
  - prodServiceConnection
  - prodStorageAccount
  - prodContainerName
  - prodBackendResourceGroup
  - prodSubscriptionId
```

#### 2. Service Connections
```bash
# Crear Service Connections en Azure DevOps para cada ambiente:
- banca-global-dev       # Conexión a suscripción de desarrollo
- banca-global-release   # Conexión a suscripción de release
- banca-global-production # Conexión a suscripción de producción
```

#### 3. Environments con Approvals
```yaml
# Configurar Environments en Azure DevOps:
banca-global-dev:        # Sin approval
banca-global-release:    # Manual approval (Release Team)
banca-global-production: # Manual approval (CTO + Security Team)
```

### 🔄 Branching Strategy

```mermaid
gitGraph
    commit
    branch develop
    checkout develop
    commit id: "Feature work"
    commit id: "Auto-deploy to dev"
    
    checkout main
    merge develop
    commit id: "Release candidate"
    
    branch release/v1.0.0
    checkout release/v1.0.0
    commit id: "Deploy to release"
    
    checkout main
    merge release/v1.0.0
    commit id: "Deploy to production"
```

### 🎯 Triggers y Condiciones

| Branch Pattern | Trigger | Deploy To | Approval Required |
|---------------|---------|-----------|-------------------|
| `develop` | Auto | Development | ❌ No |
| `feature/*` | Auto | Development | ❌ No |
| `release/*` | Auto | Release | ✅ Release Team |
| `main` | Auto | Production | ✅ CTO + Security |
| `PR to main` | Auto | Build Validation Only | ❌ No |

### 🛠️ Comandos para Setup Local

#### Instalar Herramientas de Validación
```powershell
# Instalar TFLint
curl -s https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash

# Instalar Checkov
pip install checkov

# Verificar instalación
tflint --version
checkov --version
```

#### Ejecutar Validaciones Localmente
```powershell
# Formato de código
terraform fmt -recursive

# Validación de Terraform
terraform init -backend=false
terraform validate

# TFLint análisis
tflint --init
tflint --recursive

# Checkov security scan
checkov -d . --framework terraform
```

### 🔐 Security Scan Results

El pipeline genera reportes de:
- **TFLint**: Best practices de Terraform y Azure
- **Checkov**: 50+ security checks específicos para banking
- **Test Results**: Integración con Azure DevOps Test Results

### 📊 Artifacts Generados

Cada deployment genera:
- `terraform-plan-{env}`: Terraform plan files
- `terraform-output-{env}.json`: Outputs del deployment
- `tflint-results.xml`: Resultados de linting
- `checkov-results.xml`: Resultados de security scan

## ⚙️ Configuración por Variables

### Variables Principales
| Variable | Descripción | Default | Ambiente |
|----------|-------------|---------|----------|
| `organization_name` | Nombre de la organización | `"PRAGMA"` | Todos |
| `environment` | Ambiente de despliegue | `"dev"` | Por ambiente |
| `enable_security_policies` | Habilitar políticas de seguridad | `true` | Todos |
| `enable_cost_policies` | Habilitar FinOps policies | `true` | Todos |
| `compliance_framework` | Framework de cumplimiento | `"WAF"` | Configurable |
| `policy_enforcement_mode` | Modo de enforcement | `"DoNotEnforce"` (dev), `"Default"` (prod) | Por ambiente |

### Ejemplo de Personalización
```hcl
# terraform.tfvars
organization_name = "MI-EMPRESA"
environment = "prod"
naming_prefix = "miempresa"
cost_center = "IT-CLOUD"
compliance_framework = "CIS"  # o "NIST", "ISO27001"

# FinOps configuration
budget_alerts = {
  enabled = true
  amount = 5000
  currency = "USD"
  contact_emails = ["finops@miempresa.com"]
}

# Regiones permitidas para control de costos
allowed_regions = ["East US 2", "West Europe"]
```

## 🔧 Módulos Explicados

### 1. **Management Groups Module** (`modules/management-groups/`)
- **Propósito**: Crear jerarquía de 5 niveles para governance
- **Características**:
  - Creación secuencial respetando dependencias
  - RBAC automático para governance team
  - Monitoring workspace opcional
  - Configuración condicional

### 2. **Azure Policies Module** (`modules/azure-policies/`)
- **Propósito**: Implementar Policy as Code
- **Características**:
  - Políticas personalizadas en JSON
  - Iniciativas agrupadas por función
  - Assignments automáticos por MG
  - Exemptions controladas
  - Built-in policies + Custom policies

### 3. **Security Baseline Module** (`modules/security-baseline/`)
- **Propósito**: Implementar línea base de seguridad WAF
- **Características**:
  - Microsoft Defender for Cloud
  - Microsoft Sentinel (opcional)
  - Key Vault security policies
  - Security monitoring y alertas
  - Compliance reporting

## 🔒 Políticas Implementadas

### Políticas de Seguridad
- ✅ **HTTPS obligatorio** en Storage Accounts
- ✅ **Encripción en tránsito** para SQL y Web Apps
- ✅ **Key Vault protections** (soft delete + purge protection)
- ✅ **VM disk encryption** obligatorio
- ✅ **Network security** baseline

### Políticas de FinOps
- ✅ **Tags obligatorios** para cost tracking
- ✅ **SKUs de VM permitidos** para control de costos
- ✅ **Regiones restringidas** para optimización
- ✅ **Alertas de presupuesto** automáticas
- ✅ **Resource groups naming** según CAF

### Políticas de Compliance
- ✅ **Audit logging** obligatorio
- ✅ **Diagnostic settings** enforcement
- ✅ **Backup policies** para recursos críticos
- ✅ **Data classification** requirements

## 🏃‍♂️ Escenarios de Uso

### Escenario 1: Desarrollo Local
```powershell
# Setup inicial con herramientas
.\setup.ps1 -InstallTools -Environment dev

# Validar código antes de commit
terraform fmt -recursive
tflint --recursive
checkov -d . --framework terraform
```

### Escenario 2: Pipeline CI/CD Completo
```bash
# 1. Feature development
git checkout -b feature/new-banking-policy
git push origin feature/new-banking-policy
# → Trigger: Build validation automática

# 2. Deploy to Development
git checkout develop
git merge feature/new-banking-policy
git push origin develop
# → Trigger: Auto-deploy a Dev environment

# 3. Release candidate
git checkout -b release/v1.2.0
git push origin release/v1.2.0
# → Trigger: Deploy a Release (con manual approval)

# 4. Production deployment
git checkout main
git merge release/v1.2.0
git push origin main
# → Trigger: Deploy a Production (con CTO approval)
```

### Escenario 3: Empresa Nueva en Azure
```bash
# Configuración inicial básica vía pipeline
# Modificar environments/dev/terraform.tfvars
governance_principal_id = "your-dev-principal-id"
enable_banking_compliance = true
# Push cambios → Auto-deploy a development
```

### Escenario 4: Compliance Bancario Estricto
```bash
# Configurar environments/prod/terraform.tfvars para compliance
# Pipeline ejecutará:
# - Checkov security scan (50+ banking checks)
# - TFLint best practices
# - Manual approval CTO + Security Team
# - Post-deployment compliance validation
```

## 🎛️ Configuración Avanzada

### Setup Completo Azure DevOps

1. **Configurar Service Connections**
   ```bash
   # Ver PIPELINE_SETUP.md para instrucciones detalladas
   ```

2. **Variable Groups requeridos**:
   - `terraform-dev-secrets`
   - `terraform-release-secrets`  
   - `terraform-prod-secrets`

3. **Environments con Approvals**:
   - `banca-global-dev` (sin approval)
   - `banca-global-release` (Release Team approval)
   - `banca-global-production` (CTO + Security approval)

### Validaciones Locales Pre-Commit

```powershell
# Ejecutar todas las validaciones
.\setup.ps1 -Environment dev -ValidateOnly

# Validaciones individuales
terraform fmt -check=true -recursive  # Formato
terraform validate                     # Sintaxis
tflint --recursive                    # Best practices
checkov -d . --framework terraform   # Security scan
```

## 📊 Monitoreo y Reportes del Pipeline

### Test Results Automáticos
- ✅ **TFLint Results**: Best practices y linting
- ✅ **Checkov Results**: 50+ security checks bancarios
- ✅ **Terraform Validation**: Sintaxis y referencias

### Artifacts Generados
- 📦 `terraform-plan-{env}`: Plan files por ambiente
- 📊 `terraform-output-{env}.json`: Outputs del deployment
- 📋 `tflint-results.xml`: Reportes de calidad de código
- 🛡️ `checkov-results.xml`: Reportes de security compliance

### Notificaciones Automáticas
- 📧 Manual approval requests (Release/Production)
- 🚨 Security scan failures
- ✅ Deployment success/failure
- 📈 Post-deployment validation results

### Custom Policies
```hcl
# Agregar política personalizada
custom_policy_definitions = {
  my_custom_policy = {
    display_name = "Mi Política Personalizada"
    description = "Descripción de la política"
    policy_rule = jsonencode({
      # Tu lógica de política aquí
    })
  }
}
```

### Exemptions Controladas
```hcl
# Exenciones temporales
exemption_scopes = {
  legacy_system_exemption = {
    scope = "/subscriptions/xxx/resourceGroups/legacy"
    policy_assignment_id = "assignment-id"
    exemption_category = "Waiver"
    expires_on = "2025-12-31T23:59:59Z"
  }
}
```

## 📊 Monitoring y Compliance

### Dashboards Automáticos
- **Policy Compliance**: `/portal/#view/Microsoft_Azure_Policy/PolicyMenuBlade/~/Compliance`
- **Cost Management**: Portal de Azure → Cost Management
- **Security Center**: Microsoft Defender for Cloud
- **Management Groups**: Portal → Management Groups

### Alertas Configuradas
- 🔔 **Policy violations** → Equipos de governance
- 🔔 **Budget overruns** → FinOps team
- 🔔 **Security incidents** → Security team
- 🔔 **Compliance issues** → Management

## 🔄 CI/CD Integration (GitOps)

### GitHub Actions Example
```yaml
name: Terraform Governance
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  terraform:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - uses: hashicorp/setup-terraform@v2
    - name: Terraform Plan
      run: terraform plan -var-file="environments/prod/terraform.tfvars"
    - name: Terraform Apply
      if: github.ref == 'refs/heads/main'
      run: terraform apply -auto-approve
```

### Azure DevOps Pipeline
```yaml
trigger:
  branches:
    include:
    - main

pool:
  vmImage: 'ubuntu-latest'

stages:
- stage: Plan
  jobs:
  - job: TerraformPlan
    steps:
    - task: TerraformInstaller@0
    - task: TerraformTaskV3@3
      inputs:
        command: 'plan'
        environmentServiceNameAzureRM: 'Azure-Connection'
```

## 🆘 Troubleshooting

### Problemas Comunes

#### 1. **Error de Permisos**
```bash
# Verificar permisos actuales
az role assignment list --assignee $(az account show --query user.name -o tsv)

# Necesitas: "Management Group Contributor" o "Owner"
```

#### 2. **Backend State Lock**
```bash
# Desbloquear state si está stuck
terraform force-unlock LOCK_ID
```

#### 3. **Policy Assignment Failures**
```bash
# Verificar límites de Azure Policy
az policy state list --management-group "your-mg-id" --query "length(@)"

# Límite: 500 policy assignments por Management Group
```

#### 4. **Resource Provider Not Registered**
```bash
# Registrar providers necesarios
az provider register --namespace Microsoft.Authorization
az provider register --namespace Microsoft.PolicyInsights
az provider register --namespace Microsoft.Security
```

### Logs Útiles
```bash
# Terraform debug
export TF_LOG=DEBUG
terraform plan

# Azure CLI debug
az policy assignment list --debug

# Policy compliance state
az policy state list --management-group "mg-name"
```

## 📚 Recursos Adicionales

### Documentación Oficial
- [Azure Well-Architected Framework](https://docs.microsoft.com/azure/architecture/framework/)
- [Cloud Adoption Framework](https://docs.microsoft.com/azure/cloud-adoption-framework/)
- [Azure Policy Documentation](https://docs.microsoft.com/azure/governance/policy/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

### Training y Certificaciones
- **AZ-104**: Azure Administrator Associate
- **AZ-305**: Azure Solutions Architect Expert
- **AZ-400**: DevOps Engineer Expert

### Community y Soporte
- [Azure Governance Community](https://techcommunity.microsoft.com/t5/azure-governance/ct-p/AzureGovernance)
- [Terraform Azure Examples](https://github.com/hashicorp/terraform-provider-azurerm/tree/main/examples)
- [FinOps Foundation](https://www.finops.org/)

## 🤝 Contribuciones

Este proyecto sigue las mejores prácticas de desarrollo:

1. **Fork** el repositorio
2. **Create** una feature branch (`git checkout -b feature/nueva-politica`)
3. **Commit** los cambios (`git commit -am 'Add: Nueva política de seguridad'`)
4. **Push** a la branch (`git push origin feature/nueva-politica`)
5. **Create** un Pull Request

### Guidelines de Contribución
- Seguir convenciones de nomenclatura CAF
- Documentar todas las políticas nuevas
- Incluir tests para módulos
- Actualizar changelog
- Seguir Semantic Versioning

## 📝 Changelog

### v1.0.0 (Initial Release)
- ✅ Implementación inicial de 5 niveles de Management Groups
- ✅ Módulos reutilizables para governance
- ✅ Policy as Code con Azure Policy
- ✅ Security baseline siguiendo WAF
- ✅ FinOps integration completa
- ✅ GitOps ready structure
- ✅ Documentación comprehensiva

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo [LICENSE](LICENSE) para más detalles.

## 👥 Autores

- **PRAGMA Assessment Team** - *Implementación inicial* - [GitHub](https://github.com/charan1122a)

## 🙏 Agradecimientos

- Microsoft Azure Team por Well-Architected Framework
- HashiCorp por Terraform
- FinOps Foundation por mejores prácticas de cost management
- Community de Azure Governance por feedback y mejoras

---

> **💡 Tip**: Para configuraciones enterprise, considera implementar Azure Blueprints junto con esta solución para deployment automático de landing zones completas.

---

**🔥 ¿Necesitas ayuda?** Abre un [Issue](https://github.com/charan1122a/Assesment-Governanza-AZ/issues) o contacta al equipo de PRAGMA.
