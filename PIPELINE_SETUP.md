# 🚀 Azure DevOps CI/CD Pipeline - Guía de Configuración

## 📋 Visión General

Este pipeline implementa un flujo completo de CI/CD para la solución de governance de Azure, con validaciones de seguridad, compliance bancario y deployment automatizado a múltiples ambientes.

## 🏗️ Arquitectura del Pipeline

```mermaid
graph TD
    A[Código Terraform] --> B[Build Validation]
    B --> C{Branch?}
    C -->|develop/feature| D[Deploy Dev]
    C -->|release/*| E[Deploy Release]
    C -->|main| F[Deploy Production]
    
    B --> B1[Terraform Validate]
    B --> B2[TFLint]
    B --> B3[Checkov Security]
    B --> B4[Format Check]
    
    E --> E1[Manual Approval<br/>Release Team]
    F --> F1[Manual Approval<br/>CTO + Security]
    
    F --> G[Post-Deployment<br/>Validation]
```

## 🛠️ Configuración Inicial

### 1. Crear Service Connections

En Azure DevOps > Project Settings > Service connections, crear:

| Nombre | Tipo | Descripción |
|--------|------|-------------|
| `banca-global-dev` | Azure Resource Manager | Conexión a suscripción de desarrollo |
| `banca-global-release` | Azure Resource Manager | Conexión a suscripción de release |
| `banca-global-production` | Azure Resource Manager | Conexión a suscripción de producción |

```bash
# Comando para crear service connection via CLI (opcional)
az devops service-endpoint azurerm create \
  --azure-rm-service-principal-id <sp-id> \
  --azure-rm-subscription-id <subscription-id> \
  --azure-rm-subscription-name "Banca Global - Production" \
  --name "banca-global-production"
```

### 2. Configurar Variable Groups

#### terraform-dev-secrets
```yaml
Variables:
  devServiceConnection: "banca-global-dev"
  devStorageAccount: "saterraformdev001"
  devContainerName: "tfstate"
  devBackendResourceGroup: "rg-terraform-backend-dev"
  devSubscriptionId: "12345678-1234-1234-1234-123456789012"
  tenantId: "87654321-4321-4321-4321-210987654321"
```

#### terraform-release-secrets
```yaml
Variables:
  releaseServiceConnection: "banca-global-release"
  releaseStorageAccount: "saterraformrelease001"
  releaseContainerName: "tfstate"
  releaseBackendResourceGroup: "rg-terraform-backend-release"
  releaseSubscriptionId: "12345678-1234-1234-1234-123456789013"
```

#### terraform-prod-secrets
```yaml
Variables:
  prodServiceConnection: "banca-global-production"
  prodStorageAccount: "saterraformprod001"
  prodContainerName: "tfstate"
  prodBackendResourceGroup: "rg-terraform-backend-prod"
  prodSubscriptionId: "12345678-1234-1234-1234-123456789014"
```

### 3. Configurar Environments

#### Environment: banca-global-dev
- **Protection Rules**: Ninguna
- **Auto-deployment**: Habilitado
- **Approvers**: No requerido

#### Environment: banca-global-release
- **Protection Rules**: Manual validation
- **Approvers**: 
  - release-team@bancaglobal.com
  - architecture-team@bancaglobal.com
- **Timeout**: 24 horas

#### Environment: banca-global-production
- **Protection Rules**: Manual validation
- **Approvers**: 
  - cto@bancaglobal.com
  - security-team@bancaglobal.com
  - compliance-team@bancaglobal.com
- **Required approvers**: Mínimo 2
- **Timeout**: 72 horas

## 🔧 Configuración del Backend Storage

### Script de Creación de Storage Accounts

```powershell
# Para cada ambiente (dev, release, prod)
$environments = @("dev", "release", "prod")
$location = "East US 2"
$subscriptionIds = @{
    "dev" = "12345678-1234-1234-1234-123456789012"
    "release" = "12345678-1234-1234-1234-123456789013"
    "prod" = "12345678-1234-1234-1234-123456789014"
}

foreach ($env in $environments) {
    # Cambiar a la suscripción correcta
    az account set --subscription $subscriptionIds[$env]
    
    # Crear resource group para backend
    az group create --name "rg-terraform-backend-$env" --location $location
    
    # Crear storage account
    az storage account create \
        --name "saterraform$env$(Get-Random -Minimum 100 -Maximum 999)" \
        --resource-group "rg-terraform-backend-$env" \
        --location $location \
        --sku "Standard_LRS" \
        --kind "StorageV2" \
        --access-tier "Hot" \
        --https-only true \
        --min-tls-version "TLS1_2"
    
    # Crear container
    az storage container create \
        --name "tfstate" \
        --account-name "saterraform$env*" \
        --auth-mode login
}
```

## 📊 Validaciones de Seguridad

### TFLint Rules (.tflint.hcl)

Las reglas de TFLint incluyen:
- ✅ Verificación de sintaxis de Terraform
- ✅ Detección de variables no utilizadas
- ✅ Validación de convenciones de nomenclatura
- ✅ Verificación de módulos deprecados
- ✅ Rules específicas de Azure (azurerm plugin)

### Checkov Security Checks (.checkov.yml)

Banking-specific security checks:
- ✅ **CKV_AZURE_1**: Storage account encryption
- ✅ **CKV_AZURE_3**: HTTPS-only storage accounts
- ✅ **CKV_AZURE_109**: Key Vault purge protection
- ✅ **CKV_AZURE_110**: Key Vault soft delete
- ✅ **CKV_AZURE_37**: Azure Monitor log profiles

## 🎯 Branching Strategy y Triggers

### Triggers Automáticos

| Trigger | Branch Pattern | Deploy To | Approval |
|---------|---------------|-----------|----------|
| CI | `develop` | Development | ❌ |
| CI | `feature/*` | Development | ❌ |
| CI | `release/*` | Release | ✅ Manual |
| CI | `main` | Production | ✅ Manual |
| PR | `* → main` | Validation Only | ❌ |

### Ejemplo de Flujo de Trabajo

```bash
# 1. Crear feature branch
git checkout -b feature/new-banking-policy
git push origin feature/new-banking-policy

# 2. Crear Pull Request → Trigger validation
# Pipeline ejecuta: Build Validation Stage únicamente

# 3. Merge a develop → Auto-deploy a Dev
git checkout develop
git merge feature/new-banking-policy
git push origin develop

# 4. Crear release branch → Deploy a Release (con approval)
git checkout -b release/v1.2.0
git push origin release/v1.2.0

# 5. Merge a main → Deploy a Production (con approval)
git checkout main
git merge release/v1.2.0
git push origin main
```

## 📈 Monitoreo y Reportes

### Test Results

El pipeline publica automáticamente:
- **TFLint Results**: Como JUnit XML
- **Checkov Results**: Como JUnit XML
- **Terraform Validation**: En logs del pipeline

### Artifacts

Cada deployment genera:
- `terraform-plan-{env}`: Plan files
- `terraform-output-{env}.json`: Deployment outputs
- Test result files (XML)

### Notificaciones

Configurar en Azure DevOps > Project Settings > Notifications:
- ✅ Deployment failures
- ✅ Manual approval requests
- ✅ Security scan failures
- ✅ Production deployments

## 🚨 Troubleshooting

### Errores Comunes

#### Error: "Backend not found"
```bash
# Solución: Verificar que el storage account existe
az storage account show --name <storage-account-name> --resource-group <rg-name>
```

#### Error: "Permission denied"
```bash
# Solución: Verificar permisos del service principal
az role assignment list --assignee <service-principal-id> --scope <scope>
```

#### Error: "TFLint failed"
```bash
# Solución: Ejecutar localmente para debug
tflint --init
tflint --recursive --enable-rule=terraform_unused_declarations
```

#### Error: "Checkov security failures"
```bash
# Solución: Revisar y resolver findings
checkov -d . --framework terraform --check CKV_AZURE_1
```

### Scripts de Debug

```powershell
# Script para validar configuración local
.\setup.ps1 -Environment dev -ValidateOnly

# Script para ejecutar todas las validaciones
.\setup.ps1 -Environment dev -InstallTools
```

## 📞 Contactos y Soporte

- **DevOps Team**: devops@bancaglobal.com
- **Security Team**: security@bancaglobal.com
- **Architecture Team**: architecture@bancaglobal.com
- **CTO Office**: cto@bancaglobal.com
