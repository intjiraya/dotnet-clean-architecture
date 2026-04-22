# ============================================================
# Clean Architecture (.NET) Project Initializer
# Author: intjiraya
# Repository: https://github.com/intjiraya/dotnet-clean-architecture
#
# Usage:
#   .\create-clean-architecture.ps1 MyApp
#   .\create-clean-architecture.ps1 MyApp -Net 9
#   .\create-clean-architecture.ps1 MyApp -Net net8.0
# ============================================================

param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$ProjectName,

    [string]$Net = "10"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# --------- Normalize TFM ----------
if ($Net -match '^net') {
    $DotnetTFM = $Net
} else {
    $DotnetTFM = "net${Net}.0"
}

# --------- Validation ----------
if (Test-Path $ProjectName) {
    Write-Error "Error: Directory '$ProjectName' already exists."
    exit 1
}

# --------- Derived Names ----------
$DomainProj         = "$ProjectName.Domain"
$ApplicationProj    = "$ProjectName.Application"
$InfrastructureProj = "$ProjectName.Infrastructure"
$ContractsProj      = "$ProjectName.Contracts"
$ApiProj            = "$ProjectName.Api"

$UnitTestsProj        = "$ProjectName.Application.UnitTests"
$IntegrationTestsProj = "$ProjectName.Application.IntegrationTests"

$SlnxFile = "$ProjectName.slnx"

# --------- Absolute paths ----------
$Root     = Join-Path (Get-Location).Path $ProjectName
$SrcRoot  = Join-Path $Root "src"
$TestRoot = Join-Path $Root "tests"

# --------- Create Root Structure ----------
Write-Host "Creating directory structure..."
New-Item -ItemType Directory -Path $SrcRoot  | Out-Null
New-Item -ItemType Directory -Path $TestRoot | Out-Null

Push-Location $Root
try {
    # --------- Initialize Solution ----------
    Write-Host "Creating .slnx solution..."
    dotnet new sln -n $ProjectName --format slnx

    # --------- Create Projects ----------
    Write-Host "Creating projects..."
    Push-Location $SrcRoot
    try {
        dotnet new classlib -n $DomainProj         -f $DotnetTFM
        dotnet new classlib -n $ApplicationProj    -f $DotnetTFM
        dotnet new classlib -n $InfrastructureProj -f $DotnetTFM
        dotnet new classlib -n $ContractsProj      -f $DotnetTFM
        dotnet new webapi   -n $ApiProj            -f $DotnetTFM --no-https --use-controllers
    } finally {
        Pop-Location
    }

    # --------- Add Projects to Solution ----------
    Write-Host "Adding projects to solution..."
    dotnet sln $SlnxFile add `
        "src/$DomainProj/$DomainProj.csproj" `
        "src/$ApplicationProj/$ApplicationProj.csproj" `
        "src/$InfrastructureProj/$InfrastructureProj.csproj" `
        "src/$ContractsProj/$ContractsProj.csproj" `
        "src/$ApiProj/$ApiProj.csproj"

    # --------- Project References ----------
    Write-Host "Configuring project references..."
    dotnet add "src/$ApplicationProj/$ApplicationProj.csproj" reference `
        "src/$DomainProj/$DomainProj.csproj"

    dotnet add "src/$InfrastructureProj/$InfrastructureProj.csproj" reference `
        "src/$ApplicationProj/$ApplicationProj.csproj"

    dotnet add "src/$ApiProj/$ApiProj.csproj" reference `
        "src/$ApplicationProj/$ApplicationProj.csproj" `
        "src/$InfrastructureProj/$InfrastructureProj.csproj"

    # --------- Tests ----------
    Write-Host "Creating test projects..."
    Push-Location $TestRoot
    try {
        dotnet new xunit -n $UnitTestsProj        -f $DotnetTFM
        dotnet new xunit -n $IntegrationTestsProj -f $DotnetTFM

        dotnet add "$UnitTestsProj/$UnitTestsProj.csproj" reference `
            "../src/$ApplicationProj/$ApplicationProj.csproj" `
            "../src/$DomainProj/$DomainProj.csproj"

        dotnet add "$IntegrationTestsProj/$IntegrationTestsProj.csproj" reference `
            "../src/$ApplicationProj/$ApplicationProj.csproj" `
            "../src/$DomainProj/$DomainProj.csproj"
    } finally {
        Pop-Location
    }

    dotnet sln $SlnxFile add `
        "tests/$UnitTestsProj/$UnitTestsProj.csproj" `
        "tests/$IntegrationTestsProj/$IntegrationTestsProj.csproj"

    # --------- Git ----------
    git init
    git checkout -b main
    dotnet new gitignore
    git add .
    git commit -m "Initial Clean Architecture scaffold"
    git checkout -b develop

    Write-Host "Project '$ProjectName' initialized with $DotnetTFM"
} finally {
    Pop-Location
}
