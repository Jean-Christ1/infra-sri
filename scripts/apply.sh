#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# Run terraform apply for a specific environment
# Author: Armand Amoussou
# Usage: ./scripts/apply.sh <environment>
# Example: ./scripts/apply.sh dev
# -----------------------------------------------------------------------------

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <environment>"
  echo "Available environments: dev, rec, prd"
  exit 1
fi

ENV="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ENV_DIR="${PROJECT_ROOT}/environments/${ENV}"

if [ ! -d "$ENV_DIR" ]; then
  echo "Error: environment directory '${ENV_DIR}' does not exist."
  exit 1
fi

echo "=== Terraform Apply: ${ENV} ==="
echo "WARNING: This will modify real infrastructure."
read -r -p "Are you sure? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
  echo "Aborted."
  exit 0
fi

cd "$ENV_DIR"
terraform init
terraform apply -var-file="terraform.tfvars"
