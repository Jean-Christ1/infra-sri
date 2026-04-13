#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# Run terraform plan for a specific environment
# Author: Armand Amoussou
# Usage: ./scripts/plan.sh <environment>
# Example: ./scripts/plan.sh dev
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

echo "=== Terraform Plan: ${ENV} ==="

cd "$ENV_DIR"
terraform init -backend=false
terraform plan -var-file="terraform.tfvars"
