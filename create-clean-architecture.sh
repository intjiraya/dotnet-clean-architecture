#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Clean Architecture (.NET) Project Initializer
# Author: intjiraya
# Repository: https://github.com/intjiraya/dotnet-clean-architecture
#
# Usage:
#   ./create-clean-architecture.sh MyApp
#   ./create-clean-architecture.sh MyApp --net 9
#   ./create-clean-architecture.sh MyApp --net net8.0
# ============================================================

# --------- Defaults ----------
NET_VERSION="10"

# --------- Argument Parsing ----------
if [ $# -lt 1 ]; then
  echo "❌ Error: Project name argument is required."
  echo "Usage: ./create-clean-architecture.sh MyApp [--net <version>]"
  exit 1
fi

PROJECT_NAME="$1"
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    --net)
      NET_VERSION="$2"
      shift 2
      ;;
    *)
      echo "❌ Unknown option: $1"
      exit 1
      ;;
  esac
done

# --------- Normalize TFM ----------
if [[ "$NET_VERSION" =~ ^net ]]; then
  DOTNET_TFM="$NET_VERSION"
else
  DOTNET_TFM="net${NET_VERSION}.0"
fi

# --------- Validation ----------
if [ -d "$PROJECT_NAME" ]; then
  echo "❌ Error: Directory '$PROJECT_NAME' already exists."
  exit 1
fi

# --------- Derived Names ----------
SRC_DIR="src"
TESTS_DIR="tests"

DOMAIN_PROJ="$PROJECT_NAME.Domain"
APPLICATION_PROJ="$PROJECT_NAME.Application"
INFRASTRUCTURE_PROJ="$PROJECT_NAME.Infrastructure"
CONTRACTS_PROJ="$PROJECT_NAME.Contracts"
API_PROJ="$PROJECT_NAME.Api"

UNIT_TESTS_PROJ="$PROJECT_NAME.Application.UnitTests"
INTEGRATION_TESTS_PROJ="$PROJECT_NAME.Application.IntegrationTests"

SLNX_FILE="$PROJECT_NAME.slnx"

# --------- Create Root Structure ----------
echo "📁 Creating directory structure..."
mkdir -p "$PROJECT_NAME/$SRC_DIR" "$PROJECT_NAME/$TESTS_DIR"
cd "$PROJECT_NAME"

# --------- Initialize Solution ----------
echo "🧩 Creating .slnx solution..."
dotnet new sln -n "$PROJECT_NAME" --format slnx

# --------- Create Projects ----------
echo "🚧 Creating projects..."
cd "$SRC_DIR"

dotnet new classlib -n "$DOMAIN_PROJ" -f "$DOTNET_TFM"
dotnet new classlib -n "$APPLICATION_PROJ" -f "$DOTNET_TFM"
dotnet new classlib -n "$INFRASTRUCTURE_PROJ" -f "$DOTNET_TFM"
dotnet new classlib -n "$CONTRACTS_PROJ" -f "$DOTNET_TFM"
dotnet new webapi   -n "$API_PROJ" -f "$DOTNET_TFM" --no-https --use-controllers

# --------- Add Projects to Solution ----------
echo "🔗 Adding projects to solution..."
cd ..

dotnet sln "$SLNX_FILE" add \
  src/$DOMAIN_PROJ/$DOMAIN_PROJ.csproj \
  src/$APPLICATION_PROJ/$APPLICATION_PROJ.csproj \
  src/$INFRASTRUCTURE_PROJ/$INFRASTRUCTURE_PROJ.csproj \
  src/$CONTRACTS_PROJ/$CONTRACTS_PROJ.csproj \
  src/$API_PROJ/$API_PROJ.csproj

# --------- Project References ----------
echo "🧱 Configuring project references..."

dotnet add src/$APPLICATION_PROJ/$APPLICATION_PROJ.csproj reference \
  src/$DOMAIN_PROJ/$DOMAIN_PROJ.csproj

dotnet add src/$INFRASTRUCTURE_PROJ/$INFRASTRUCTURE_PROJ.csproj reference \
  src/$APPLICATION_PROJ/$APPLICATION_PROJ.csproj

dotnet add src/$API_PROJ/$API_PROJ.csproj reference \
  src/$APPLICATION_PROJ/$APPLICATION_PROJ.csproj \
  src/$INFRASTRUCTURE_PROJ/$INFRASTRUCTURE_PROJ.csproj

# --------- Tests ----------
echo "🧪 Creating test projects..."
cd "$TESTS_DIR"

dotnet new xunit -n "$UNIT_TESTS_PROJ" -f "$DOTNET_TFM"
dotnet new xunit -n "$INTEGRATION_TESTS_PROJ" -f "$DOTNET_TFM"

dotnet add $UNIT_TESTS_PROJ/$UNIT_TESTS_PROJ.csproj reference \
  ../src/$APPLICATION_PROJ/$APPLICATION_PROJ.csproj \
  ../src/$DOMAIN_PROJ/$DOMAIN_PROJ.csproj

dotnet add $INTEGRATION_TESTS_PROJ/$INTEGRATION_TESTS_PROJ.csproj reference \
  ../src/$APPLICATION_PROJ/$APPLICATION_PROJ.csproj \
  ../src/$DOMAIN_PROJ/$DOMAIN_PROJ.csproj

cd ..

dotnet sln "$SLNX_FILE" add \
  tests/$UNIT_TESTS_PROJ/$UNIT_TESTS_PROJ.csproj \
  tests/$INTEGRATION_TESTS_PROJ/$INTEGRATION_TESTS_PROJ.csproj

# --------- Git ----------
git init
git checkout -b main
dotnet new gitignore
git add .
git commit -m "Initial Clean Architecture scaffold"
git checkout -b develop

echo "✅ Project '$PROJECT_NAME' initialized with $DOTNET_TFM"

