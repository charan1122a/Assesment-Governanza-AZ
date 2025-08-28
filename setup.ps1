# ===============================================
# SETUP SCRIPT - Azure Governance Assessment
# ===============================================
# Este script configura el ambiente local para desarrollo

param(
    [Parameter(Mandatory=$false)]
    [string]$Environment = "dev",
    
    [Parameter(Mandatory=$false)]
    [switch]$InstallTools = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$ValidateOnly = $false
)

Write-Host "🚀 Azure Governance Assessment - Setup Script" -ForegroundColor Cyan
Write-Host "Environment: $Environment" -ForegroundColor Yellow

# Función para verificar si un comando existe
function Test-Command {
    param($Command)
    try {
        Get-Command $Command -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

# Instalar herramientas si se solicita
if ($InstallTools) {
    Write-Host "📦 Instalando herramientas requeridas..." -ForegroundColor Green
    
    # Terraform
    if (-not (Test-Command "terraform")) {
        Write-Host "Instalando Terraform..." -ForegroundColor Yellow
        winget install Hashicorp.Terraform
    }
    
    # Azure CLI
    if (-not (Test-Command "az")) {
        Write-Host "Instalando Azure CLI..." -ForegroundColor Yellow
        winget install Microsoft.AzureCli
    }
    
    # TFLint (requiere descarga manual)
    if (-not (Test-Command "tflint")) {
        Write-Host "⚠️  TFLint debe instalarse manualmente desde:" -ForegroundColor Red
        Write-Host "https://github.com/terraform-linters/tflint/releases" -ForegroundColor Blue
    }
    
    # Checkov
    if (-not (Test-Command "checkov")) {
        Write-Host "Instalando Checkov..." -ForegroundColor Yellow
        pip install checkov
    }
}

# Verificar herramientas instaladas
Write-Host "🔍 Verificando herramientas..." -ForegroundColor Green

$tools = @{
    "terraform" = "Terraform"
    "az" = "Azure CLI"
    "tflint" = "TFLint"
    "checkov" = "Checkov"
}

$missingTools = @()

foreach ($tool in $tools.Keys) {
    if (Test-Command $tool) {
        $version = & $tool --version 2>$null | Select-Object -First 1
        Write-Host "✅ $($tools[$tool]): $version" -ForegroundColor Green
    } else {
        Write-Host "❌ $($tools[$tool]): No instalado" -ForegroundColor Red
        $missingTools += $tools[$tool]
    }
}

if ($missingTools.Count -gt 0) {
    Write-Host "⚠️  Herramientas faltantes: $($missingTools -join ', ')" -ForegroundColor Yellow
    Write-Host "Ejecuta con -InstallTools para instalar automáticamente" -ForegroundColor Blue
}

# Verificar login de Azure
Write-Host "🔐 Verificando login de Azure..." -ForegroundColor Green

try {
    $account = az account show 2>$null | ConvertFrom-Json
    if ($account) {
        Write-Host "✅ Conectado a Azure como: $($account.user.name)" -ForegroundColor Green
        Write-Host "   Tenant: $($account.tenantId)" -ForegroundColor Cyan
        Write-Host "   Subscription: $($account.name) ($($account.id))" -ForegroundColor Cyan
    }
} catch {
    Write-Host "❌ No conectado a Azure. Ejecuta: az login" -ForegroundColor Red
    exit 1
}

# Validaciones de Terraform
if (-not $ValidateOnly) {
    Write-Host "🏗️  Inicializando Terraform..." -ForegroundColor Green
    
    # Terraform init (sin backend para desarrollo local)
    terraform init -backend=false
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Terraform init exitoso" -ForegroundColor Green
    } else {
        Write-Host "❌ Error en terraform init" -ForegroundColor Red
        exit 1
    }
    
    # Terraform validate
    Write-Host "✅ Ejecutando terraform validate..." -ForegroundColor Blue
    terraform validate
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Terraform validate exitoso" -ForegroundColor Green
    } else {
        Write-Host "❌ Error en terraform validate" -ForegroundColor Red
        exit 1
    }
    
    # Terraform format check
    Write-Host "📝 Verificando formato de código..." -ForegroundColor Blue
    terraform fmt -check=true -recursive
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Formato de código correcto" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Ejecutando terraform fmt para corregir formato..." -ForegroundColor Yellow
        terraform fmt -recursive
    }
}

# Ejecutar validaciones adicionales si las herramientas están disponibles
if (Test-Command "tflint") {
    Write-Host "🔍 Ejecutando TFLint..." -ForegroundColor Blue
    tflint --init
    tflint --recursive
}

if (Test-Command "checkov") {
    Write-Host "🛡️  Ejecutando Checkov security scan..." -ForegroundColor Blue
    checkov -d . --framework terraform --quiet
}

# Crear plan para el ambiente especificado
if (-not $ValidateOnly) {
    $tfvarsFile = "environments/$Environment/terraform.tfvars"
    
    if (Test-Path $tfvarsFile) {
        Write-Host "📋 Creando plan para ambiente: $Environment" -ForegroundColor Green
        terraform plan -var-file="$tfvarsFile" -out="$Environment.tfplan"
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Plan creado exitosamente: $Environment.tfplan" -ForegroundColor Green
            Write-Host "💡 Para aplicar: terraform apply $Environment.tfplan" -ForegroundColor Blue
        } else {
            Write-Host "❌ Error creando plan para $Environment" -ForegroundColor Red
        }
    } else {
        Write-Host "❌ Archivo no encontrado: $tfvarsFile" -ForegroundColor Red
    }
}

Write-Host "🎉 Setup completado!" -ForegroundColor Cyan
Write-Host "📚 Consulta el README.md para más información sobre el uso" -ForegroundColor Blue
