#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# Run terraform destroy for a specific environment
# Author: Armand Amoussou
# Usage: ./scripts/destroy.sh <environment>
# Example: ./scripts/destroy.sh dev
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

echo "=== Terraform Destroy: ${ENV} ==="
echo "DANGER: This will DESTROY all managed infrastructure in ${ENV}."
read -r -p "Type the environment name to confirm: " CONFIRM

if [ "$CONFIRM" != "$ENV" ]; then
  echo "Confirmation failed. Aborted."
  exit 1
fi

cd "$ENV_DIR"
terraform init
terraform destroy -var-file="terraform.tfvars"
